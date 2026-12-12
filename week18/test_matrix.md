# INFOMAN1 Week 16 — F4 Test Matrix

**Project:** Campus Library Loan System  
**Tested source:** `infoman1/app/`, branch `main`, commit: `<run: git rev-parse --short HEAD>`  
**Test database:** `campus_library_f4_test` (fictional seed data, reset and loaded fresh from `week13/schema.sql`, `seed.sql`, `views.sql` before the run)  
**MySQL:** 8.0.46 on 127.0.0.1:3307  
**Accounts:** the app runs as `library_app`; the SQL checks in the script run as `library_app`; the privilege tests use `library_app` and `library_report`  
**Run:** `week18/run_api_tests.ps1`, 2026-12-08, full log in `evidence/api_test_run.txt`

The **Expected** column was written before the run. Actual results are copied from the log.

Requirements: R1 add a book with a category, R2 register a member with a unique email, R3 list books with category and availability, R4 list loans with member and book, R5 copies stay between 0 and total, R6 a loan cannot point to a missing book or member, TX borrowing is atomic (F2), AC access control (F3).

| ID | Req | Precondition | Input | Expected | Actual | Result | Evidence |
|---|---|---|---|---|---|---|---|
| T01 | R1 | Fresh seed (5 books) | POST a book: `Test Book F4`, Computing, ISBN `978-1-33333-333-1`, 2 copies | Created; 6 books; new row total 2, available 2 | Response id 6, category "Computing", 2 and 2; SQL shows 6 books with the new row | Pass | `api_test_run.txt` T01 |
| T02 | R3 | After T01 | `GET /api/books` and `GET /api/books/1` | 6 books with category names; book 1 is "Intro to Relational Databases", 2 available | 6 books listed with categories; book 1 returned with 2 available | Pass | T02 |
| T03 | R1 | After T01 | PUT the test book with total copies 3 | Updated; SQL total 3, available 3 | Response total 3, available 3; SQL row 6 shows 3 and 3 | Pass | T03 |
| T04 | R1 | After T03 | DELETE the test book | Row gone; 5 books | Delete accepted; SQL shows 5 books | Pass | T04 |
| T05 | R1 | Fresh seed | POST a book with an empty title | HTTP 400 "Title is required..."; still 5 books | HTTP 400, "Title is required (up to 150 characters)."; 5 books | Pass | T05 |
| T06 | R5 | Fresh seed | POST a book with total copies -1 | HTTP 400 "...cannot be negative."; still 5 books | HTTP 400, "Total copies is required and cannot be negative."; 5 books | Pass | T06 |
| T07 | R1 | Fresh seed | POST a book with ISBN `978-1-00000-001-1` | HTTP 409 "...already exists."; book 1 unchanged; 5 books | HTTP 409, "A book with ISBN 978-1-00000-001-1 already exists."; book 1 unchanged; 5 books | Pass | T07 |
| T08 | R6 | Fresh seed | POST `/api/loans?bookId=1&memberId=999` | HTTP 404 "Member 999 was not found."; loans 5; book 1 available 2 | HTTP 404, "Member 999 was not found."; loans 5; book 1 available 2 | Pass | T08 |
| T09 | R6 | Fresh seed | MySQL: insert a book with `category_id = 999` | `ERROR 1452` | `ERROR 1452 ... fk_book_category` in `campus_library_f4_test.book` | Pass | T09 |
| T10 | R5 | Fresh seed | MySQL: insert a book with 1 total and 5 available | `ERROR 3819` | `ERROR 3819 Check constraint 'chk_book_available' is violated` | Pass | T10 |
| T11 | R1 | Fresh seed | DELETE book 1 (it has loans) | HTTP 409 "...cannot be deleted."; book 1 still there | HTTP 409, "Book 1 has loan records and cannot be deleted."; book 1 present | Pass | T11 |
| T12 | R2 | Fresh seed | POST a member with email `maria.santos@example.com` | HTTP 409 "...already exists."; still 4 members | HTTP 409, "A member with email maria.santos@example.com already exists."; 4 members | Pass | T12 |
| T13 | R3 | Fresh seed | `GET /api/books/999` | HTTP 404 `NOT_FOUND` "Book 999 was not found." | HTTP 404, `NOT_FOUND`, "Book 999 was not found." | Pass | T13 |
| T14 | R3 R4 | Fresh seed, before any borrow | Report queries (active loans per category, the due-date pair, the invariant) and section C | Active loans Computing 2, Fiction 0, Science 1, History 0 (COUNT(*) would give 2,1,1,1); the ON version keeps all 4 categories, the WHERE version drops Fiction and History; every invariant difference 0; section C returns no rows | Active loans 2, 0, 1, 0 and COUNT(*) 2, 1, 1, 1; ON version 2, 0, 1, 0; WHERE version only Computing 2 and Science 1; all five invariant differences 0. Section C (manual run): both EXCEPT queries returned an empty set | Pass | T14, `verification.sql` |
| T15 | TX | Fresh seed, before borrows | POST `/api/loans?bookId=3&memberId=2` | Loan created; book 3 available 2 to 1; loans 5 to 6 | Loan id 6 for "The Island Lantern", Juan Dela Cruz, due 2026-12-22; book 3 available 1; loans 6 | Pass | T15 |
| T16 | TX | After T15 | POST the same loan with `simulateFailure=true` | HTTP 500 `SIMULATED_FAILURE`; book 3 still 1; loans still 6; the next successful loan id skips a number | HTTP 500 `SIMULATED_FAILURE` "...transaction was rolled back."; book 3 still 1; loans still 6; the next loan (book 2) got id 8, so id 7 was used by the rolled-back insert | Pass | T16 |
| T17 | TX | After T16 | POST `/api/loans?bookId=4&memberId=2` (book 4 has 0 available) | HTTP 409 "No copies ... are available."; book 4 still 0; loans unchanged | HTTP 409, "No copies of "Backyard Astronomy" are available."; book 4 still 0; loans 7 before and after (6 plus the extra loan 8 created in the T16 id-gap step, so this test changed nothing) | Pass (see D3) | T17 |
| T18 | AC | Priv-test database exists | As `library_app`: `CREATE TABLE campus_library_priv_test.denied_test (id INT)` | `ERROR 1142 CREATE command denied` | Identity `library_app@localhost`; `ERROR 1142 CREATE command denied to user 'library_app'@'localhost' for table 'denied_test'` | Pass | T18 |
| T19 | AC | Views granted to `library_report` | As `library_report`: read the view, then `SELECT * FROM ...book` | View returns 5 rows; `ERROR 1142` on the base table | Identity `library_report@localhost`; `view_rows` 5; `ERROR 1142 SELECT command denied ... for table 'book'` | Pass | `T19_report_denial.txt` |

## Summary

- Pass count: 19 of 19
- Failures found in the system under test: none
- Defects found in the setup, scripts and test design are in `defects.md` (D1 to D3)
