# INFOMAN1 Week 16 — F4 Checkpoint

**Student:** Tylier Dolipas  
**Project:** Campus Library Loan System (INFOMAN1 only)  
**Repository:** https://github.com/lamtylier/infoman1

## 1. Where things are

| Item | Location |
|---|---|
| Application (Spring Boot) | `infoman1/app/`, branch `main` |
| Schema, seed, views | `infoman1/week13/` (`schema.sql`, `seed.sql`, `views.sql`, which was fixed this week) |
| Transaction scenarios | `infoman1/week14/transactions.sql` |
| Account template | `infoman1/week15/access_control.sql` |
| This week | `infoman1/week16/`: `test_matrix.md`, `verification.sql`, `run_api_tests.ps1`, `test_commands.md`, `defects.md`, `lecture.md`, `evidence/` |

## 2. Environment

| Item | Value |
|---|---|
| MySQL | 8.0.46 on 127.0.0.1, port 3307 |
| Java / Spring Boot | JDK 25, Spring Boot 4.1.2 |
| App account | `library_app`@`localhost` (table-level grants only, `ddl-auto=validate`) |
| Report account | `library_report`@`localhost` (SELECT on `book_availability` only) |
| Test database | `campus_library_f4_test`, rebuilt from the week 13 files before the run |

## 3. How to reproduce

1. As root, drop and recreate `campus_library_f4_test`, then load `week13/schema.sql`, `seed.sql` and `views.sql`.
2. As root, grant `library_app` its table-level grants on the test database (SELECT on `category`, all four on `book` and `member`, SELECT and INSERT on `loan`) and grant `library_report` SELECT on `book_availability`.
3. Start the app with `DB_HOST=127.0.0.1`, `DB_PORT=3307`, `DB_NAME=campus_library_f4_test`, `DB_USER=library_app`, and `DB_PASSWORD` loaded from a private file outside the repository. Check that the startup log shows `.../campus_library_f4_test`.
4. In a second terminal run `week16/run_api_tests.ps1` (it logs to `evidence/api_test_run.txt`). It covers T01 to T18.
5. Run T19 as `library_report`, section C and the `EXPLAIN` from `verification.sql` as root.

No password is in any script or log.

## 4. Feature-complete requirement checklist

| Req | Requirement | Status | Evidence |
|---|---|---|---|
| R1 | Add a book with a category, plus update and delete | Done through the app and API | T01, T03, T04, T05, T07, T11 |
| R2 | Register a member with a unique email | Done | T12 |
| R3 | List books with category and availability | Done (API and view) | T02, T13, T14 |
| R4 | List loans with member and book | Done (`GET /api/loans`, view `loan_details`) | `api_test_run.txt` (T15, T16) |
| R5 | Copies stay between 0 and total | Done in the app and in MySQL | T06, T10, final invariant |
| R6 | A loan cannot point to a missing book or member | Done in the app and in MySQL | T08, T09 |
| TX | Borrowing is atomic with rollback | Done | T15, T16, T17 |
| AC | Restricted app and report accounts | Done | T18, T19 |

## 5. Results

19 of 19 matrix tests passed (see `test_matrix.md`). The invariant "available copies = total copies minus active loans" held in every row after the whole run. The report values were checked against numbers worked out by hand, and the view matches its base tables (section C returned two empty results).

## 6. Defects

Three defects were found and fixed (see `defects.md`): the `views.sql` syntax error, the test helper that hid the error body, and a wrong expected value in T17. No test failed against the application itself.

## 7. Remaining limitations

- There is no login for end users, so anyone who can open the page can use every function. Roles are not implemented (the INFOMAN1-only track does not require them).
- Returning a book is not implemented, so `library_app` has no UPDATE or DELETE on `loan`.
- The demo option `simulateFailure` is still in `BorrowService` and must be removed or locked before the final release.
- The `EXPLAIN` was run on a few rows only, so it shows the plan and says nothing about speed at scale. No index was added.
- The application has only been run on my own machine, and the real `campus_library` database is not the test database used here.

## 8. Change log

| When | Change |
|---|---|
| Before 8 Dec 2026 | Found that `week13/views.sql` failed on a fresh database and fixed it (D1) |
| 8 Dec 2026 | Reset the test database, ran `run_api_tests.ps1`, T19, section C and the `EXPLAIN` |
| 8 Dec 2026 | Wrote the test matrix, defects, lecture and this checkpoint |