# INFOMAN1 Week 16 — F4 Test Matrix

**Project:** Campus Library Loan System  
**Tested source:** `infoman1/app/`, branch `main`, commit: `<run: git rev-parse --short HEAD>`  
**Test database:** `campus_library_f4_test` (fictional seed data, loaded fresh from `week13/schema.sql`, `seed.sql`, `views.sql`)  
**MySQL:** 8.0.46 on 127.0.0.1:3307  
**Accounts:** app runs as `library_app`; privilege tests use `library_report` and `library_app` sessions

How to read it: the **Expected** column was written before running. Fill **Actual**, **Result** (Pass or Fail) and **Evidence** while you run each test. Do not edit Expected afterwards. Run in this order, starting from a freshly loaded test database.

Requirements: R1 add a book with a category, R2 register a member with a unique email, R3 list books with category and availability, R4 list loans with member and book, R5 copies stay between 0 and total, R6 a loan cannot point to a missing book or member, TX borrowing is atomic (F2), AC access control (F3).

| ID | Req | Precondition | Input | Expected | Actual | Result | Evidence |
|---|---|---|---|---|---|---|---|
| T01 | R1 | Fresh seed (5 books) | Page: add book `Test Book F4`, Computing, ISBN `978-1-33333-333-1`, 2 copies | Message "Book added"; reload shows it; SQL: 6 books, new row has total 2 and available 2 | | | |
| T02 | R3 | After T01 | `GET /api/books` and `GET /api/books/1` | List has 6 books with category names; book 1 is "Intro to Relational Databases" with 2 available | | | |
| T03 | R1 | After T01 | Edit `Test Book F4`: total copies 3 | "Book updated"; SQL: total 3, available 3 | | | |
| T04 | R1 | After T03 | Delete `Test Book F4` | Row disappears; SQL: back to 5 books | | | |
| T05 | R1 | Fresh seed | Add a book with an empty title | Message "Title is required..."; SQL: no new row | | | |
| T06 | R5 | Fresh seed | Add a book with total copies `-1` | Message "...cannot be negative."; SQL: no new row | | | |
| T07 | R1 | Fresh seed | Add a book with ISBN `978-1-00000-001-1` | Message "A book with ISBN ... already exists."; SQL: original book 1 unchanged, still 5 books | | | |
| T08 | R6 | Fresh seed | PowerShell: `Invoke-RestMethod -Method Post -Uri "http://localhost:8080/api/loans?bookId=1&memberId=999"` | HTTP 404 "Member 999 was not found."; SQL: loans still 5, book 1 available still 2 | | | |
| T09 | R6 | Fresh seed | MySQL: `INSERT INTO book (category_id, ...) VALUES (999, ...)` (E2 in `verification.sql`) | `ERROR 1452` foreign key fails | | | |
| T10 | R5 | Fresh seed | MySQL: insert a book with 1 total and 5 available (E3) | `ERROR 3819` check constraint `chk_book_available` violated | | | |
| T11 | R1 | Fresh seed | Page: delete book 1 (it has loans) | Message "Book 1 has loan records and cannot be deleted."; SQL: book 1 still there | | | |
| T12 | R2 | Fresh seed | Page: add a member with email `maria.santos@example.com` | Message "A member with email ... already exists."; SQL: still 4 members | | | |
| T13 | R3 | Fresh seed | Browser: `GET /api/books/999` | HTTP 404 JSON `NOT_FOUND` "Book 999 was not found." | | | |
| T14 | R3 R4 | Fresh seed, before any borrow test | Run sections B, C and D of `verification.sql` | B: active loans Computing 2, Fiction 0, Science 1, History 0 (COUNT(*) would wrongly give 2,1,1,1). Due-date report: the ON version keeps all 4 categories (2, 0, 1, 0), the WHERE version drops Fiction and History. C: no rows. D: every difference is 0 | | | |
| T15 | TX | Fresh seed | Page: borrow book 3 for any member, failure box off | Loan 6 created; SQL: book 3 available 2 to 1, loans 5 to 6, seen from a second MySQL window | | | |
| T16 | TX | After T15 | Page: borrow book 3 with "Simulate failure" ticked | Simulated-failure message; SQL: book 3 still 1, loans still 6; the next successful loan id skips one number (for example 8 after 6), because the rolled-back insert used up an id | | | |
| T17 | TX | After T16 | Page: borrow book 4 (0 available) | Message "No copies ... are available."; SQL: book 4 still 0, loans still 6 | | | |
| T18 | AC | Priv-test database exists | As `library_app`: `CREATE TABLE campus_library_priv_test.denied_test (id INT)` | `ERROR 1142 CREATE command denied` | | | |
| T19 | AC | f4 test database granted to `library_report` | As `library_report`: `SELECT * FROM campus_library_f4_test.book` | `ERROR 1142 SELECT command denied`; and `SELECT * FROM campus_library_f4_test.book_availability` returns rows | | | |

## Fill in after running

- Pass count: ___ of 19
- Failures found (each one also goes in `defects.md`): ___