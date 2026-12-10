# INFOMAN1 Week 16 — F4 Lecture Document

**Student:** Tylier Dolipas  
**Project:** Campus Library Loan System (individual work)

## 1. Three test choices and why I made them

**Rollback after a real first write (T16).** The risky part of borrowing is a failure after the first change has already happened. So the test forces an error after both writes, using the `simulateFailure` option. A rollback before any write would prove nothing. I checked the result in MySQL and not only in the response: book 3 stayed at 1 available copy, and the loan count stayed at 6. The next successful loan got id 8, not 7. That gap shows the failed loan row was really inserted and then undone, so the transaction did run.

**The same rule checked in two layers (T06 and T10).** The app refuses negative copies with HTTP 400 (T06). MySQL separately refuses a book with more available copies than total, with `ERROR 3819` (T10). The app check gives a friendly message. The database check is the final guardrail if something skips the app. Having both tests shows that the rule does not depend on only one layer.

**Reports with an empty group (T14).** A report that returns nothing can mean "no data" or "broken join". I wrote the expected numbers by hand from the seed data before running the query, so I could tell the difference (see section 2).

I also ran negative tests that check that the data is unchanged afterwards (T05 to T08 and T11, T12), and the privilege tests as named identities (T18 and T19), where I print `USER()` first.

## 2. One report and its expected output

The report is "active loans per category". The seed has these loans: loan 1 book 1 active, loan 2 book 2 active, loan 3 book 4 active, loan 4 book 3 returned, loan 5 book 1 returned. The books are: book 1 and 2 in Computing, book 3 in Fiction, book 4 in Science, book 5 in History.

By hand: Computing has 2 active loans (loans 1 and 2), Fiction 0 (its only loan is returned), Science 1, History 0 (no loans). The query returned exactly 2, 0, 1, 0.

The join is one category to many books, and one book to many loans, so a category can produce several rows. The `LEFT JOIN` keeps a category even when it has no loans. That is why `COUNT(l.id)` and `COUNT(*)` differ: for Fiction and History there is one preserved row with NULL loan columns. `COUNT(l.id)` ignores NULL and gives 0, while `COUNT(*)` counts that row and gives 1. The log shows `COUNT(*)` as 2, 1, 1, 1, which would be wrong to report. A zero here is a correct answer, and I know the join is not broken because the categories with no loans are still listed.

I also tested a trap. With the loan filter (`due_on >= '2026-11-10'`) in `ON`, all four categories appeared (2, 0, 1, 0). With the same filter in `WHERE`, only Computing and Science appeared. Categories with no matching loan have a NULL date, and `WHERE` removes NULL rows after the join, so the `LEFT JOIN` turned into an inner join. Section C also showed that the view `book_availability` returns exactly the same rows as the join on the base tables, both ways (two empty results).

## 3. Cross-layer diagnosis: the view that was never created

**Symptom.** When I built the test database from the repository files, loading `views.sql` failed with `ERROR 1064 ... near '.author'`. Later, the grant for the report account failed with `ERROR 1146 Table 'book_availability' doesn't exist`, and the report-account test could not pass.

**Trace.** The visible failure was in the privilege layer (the grant and the report test). I followed it down: the grant failed because the view did not exist, the view did not exist because loading `views.sql` had failed, and that failure came from a syntax error in the script, at the line MySQL pointed to. The original database had been built from SQL I pasted into the client, so the committed file had never been run from scratch.

**Fix.** I fixed it in the responsible layer, the script `week13/views.sql`. I did not weaken a permission or skip the test.

**Retest and regression.** I reloaded `views.sql` into the test database, confirmed both views existed, and passed T19. Then I reset the database again and ran the whole matrix, which passed 19 of 19, so the fix did not break anything else.

## 4. EXPLAIN, indexes and who owns schema changes

For the active-loans report, `EXPLAIN` showed three rows:
- `category` (table `c`): `type index`, key `name`, about 4 rows, `Using index; Using temporary; Using filesort`. It reads the whole small category table through an index, and the temporary table and sort come from `GROUP BY` and `ORDER BY`.
- `book` (table `b`): `type ref` using `fk_book_category`, about 1 row per category.
- `loan` (table `l`): `type ref` using `fk_loan_book`, about 2 rows per book, `Using where`.

So both joins use indexes that the foreign keys created automatically (`SHOW INDEX FROM loan` lists `fk_loan_book`, `fk_loan_member` and the primary key). Nothing scans a whole joined table. `Using where` on `loan` means the `returned_on IS NULL` condition is checked row by row after the lookup by `book_id`, because `returned_on` is not indexed. On a handful of rows that is the sensible plan, and the whole query would be fast with or without extra indexes.

An index I could consider is `loan (book_id, returned_on)`. It would let MySQL answer "active loans for a book" from the index alone, since InnoDB stores the primary key in secondary indexes. The tradeoff is more storage and a slower write each time a loan is inserted or returned, because the index must be updated too. With 7 rows I cannot show any speedup, so I did not add it. I would add it only if loans grow into thousands and this report runs often.

If I did add it, the change would be an additive script (`CREATE INDEX ...`), run by the maintainer (root) after `schema.sql`, with a note in `checkpoint.md`. The app account has no CREATE or INDEX rights, so the app can never change the schema by itself. No migration was needed this week.