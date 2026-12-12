# INFOMAN1 Week 18: Final Lecture Document

**Student:** Tylier Dolipas (individual work)  
**Project:** Campus Library Loan System  
**Video:** see `submission.md` for the link. Timestamps below refer to the video chapters.

## 1. Final design and normalization rationale (video `[mm:ss]`)

The system has four tables: `category`, `member`, `book` and `loan`. The ERD is `week13/erd.mermaid`. One category has many books, one book has many loans, and one member has many loans. `loan.returned_on` can be NULL, which means the book is still out. Everything else is required.

I normalized to third normal form because each fact should live in one place. The book id decides a book's title, author, ISBN, category and copy counts, so they are stored once in `book`. A member's name and email are stored once in `member`. If every loan repeated the member's name, renaming a member would mean updating many rows, and missing one would leave two names for one person (an update anomaly). `book.category_id` repeats on many rows, but it is only a link to the category, so it is not redundancy.

MySQL enforces the rules itself: NOT NULL, UNIQUE on ISBN and email, foreign keys, and two CHECK constraints that keep available copies between zero and the total (`SHOW CREATE TABLE book` shows them). I tested the same rule in two layers: the app refuses negative copies with a message (test T06 in `week18/test_matrix.md`), and MySQL separately refuses more available copies than total (T10).

The deletion policy is deliberate: a book or member with loan records cannot be deleted, because the loans are history (T11). I did not turn off any foreign key check.

## 2. Report interpretation (video `[mm:ss]`)

The report counts active loans per category. From the seed data I worked out the expected result by hand: Computing 2 (loans 1 and 2 are active), Fiction 0 (its only loan was returned), Science 1, History 0. The query returned exactly that (`week18/evidence/api_test_run.txt`, T14).

The join is one category to many books, and one book to many loans, so a category can produce several rows. A `LEFT JOIN` keeps a category with no loans as one row with NULLs. That is why `COUNT(*)` gave 2, 1, 1, 1 (wrong), and `COUNT(l.id)` gave 2, 0, 1, 0 (right), because it ignores NULL. A zero is a correct answer here, and the categories are still listed, so the join is not broken. I also showed that putting the filter in `WHERE` instead of `ON` removes the categories with no matching loan, because their date is NULL.

The views `loan_details` and `book_availability` are saved queries. They store no data and always show the current tables, which I showed by renaming a member on the page and seeing the view change (video `[mm:ss]`).

## 3. Transactions, ACID and concurrency (video `[mm:ss]`)

Borrowing a book changes two records: the book's `available_copies` goes down by one, and a `loan` row is added. The invariant is that available copies never go negative, and every decrement has a matching loan.

- **Atomicity:** both changes happen inside one transaction (`BorrowService.borrow`, annotated `@Transactional`). A runtime exception leaving the method rolls both back. I tested this with the "simulate failure" option, which throws after both writes. Book 3 stayed at 1 and the loans stayed at 6 (`week18/evidence/api_test_run.txt`, T16), and the next loan id skipped a number, which proves the row was written and then undone.
- **Consistency:** the CHECK constraints and foreign keys stop any state that breaks the rules, and after the whole test run available copies still equaled total copies minus active loans.
- **Isolation:** the decrement is one conditional UPDATE, `WHERE available_copies > 0`. MySQL applies it atomically, so two people borrowing the last copy at the same time cannot both succeed. The method checks that exactly one row changed, and refuses if none did.
- **Durability:** after the commit, a second MySQL window showed the new loan, and data survives an application restart because it is stored in InnoDB tables.

For the SQL evidence (`week14/transactions.sql`), a failed statement inside a transaction does not undo the earlier ones, so the application must roll back itself. A savepoint is a position inside one transaction: `ROLLBACK TO SAVEPOINT` undid only the loan insert and kept the decrement, and the full `ROLLBACK` then undid everything and ended the transaction.

## 4. Privileges, integration and recovery (video `[mm:ss]`)

There are three identities: `root` (the maintainer, never used by the app), `library_app` (the runtime account) and `library_report` (read-only). The people who use the page are not MySQL accounts. Application rules decide what a person can do, and MySQL privileges limit what the backend connection can run.

`library_app` has table-level rights only: SELECT on `category`, all four on `book` and `member`, and SELECT and INSERT on `loan`, because no code updates or deletes a loan. It has no CREATE, ALTER or DROP, and the denied `CREATE TABLE` proves it. The app runs with `ddl-auto=validate`, so Hibernate checks the schema and never changes it. `library_report` reads only the view `book_availability`. The view runs with its creator's rights (`SQL SECURITY DEFINER`), so the report user sees only the approved columns, and reading the base table or inserting is denied. Revoking the SELECT made the same read fail, and granting it back restored it. Both accounts are limited to `localhost`, since `'library_app'@'localhost'` and `'library_app'@'%'` are different accounts. Passwords come from environment variables, and none is in the repository.

For recovery, I backed up with `mysqldump` using a read-only account and `--single-transaction`, and restored into a new empty database without touching the original. Counts and a row-by-row comparison matched, the views matched, the constraints came back, and the app on a second port connected to the restore target (`week18/evidence/restore_verification_clean.png`). Grants are not in a dump, so I applied them again from the template.

## 5. Individual contribution and one diagnosis (video `[mm:ss]`)

This is individual work. I built and ran the project: I created the databases, loaded the scripts, started the application, ran the test matrix and the restore rehearsal, and wrote up the results.

**One diagnosis: the views script that failed on a fresh database.** When I built a clean test database from the repository files, loading `week13/views.sql` failed with a syntax error near `.author`. The visible failure appeared in the privilege layer: the grant for the report account failed because `book_availability` did not exist, and the report test failed with "table doesn't exist". I traced it down: the grant failed because the view was missing, the view was missing because the script failed, and the script had a syntax error that I had never noticed because my original database was built from SQL pasted into the client, not from the file. I fixed it in the script, reloaded it, and reran the whole matrix (19 of 19 passed), so the fix did not break anything else. I did not weaken a permission to get past it.

## Known limitations

No end-user login, no return-a-book feature, the simulate-failure box is a demo hook, and the tests and `EXPLAIN` use a small fictional dataset. The full list is in `submission.md`.
