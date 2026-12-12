# Week 17 F5 — User Acceptance Test Report

## 1. Test information

| Field | Value |
|---|---|
| System | Campus Library Loan System |
| Test date | 2026-12-10 |
| Tester | Project maintainer / developer (self-tested) |
| Test environment | Windows PowerShell, MySQL 8.0.46, Spring Boot 4.1.2, Java 25.0.2 |
| UAT script | `week18/run_uat.ps1` |
| UAT evidence | `week18/evidence/uat_run.txt`, `uat_run.png`, `uat_final_results.png` |

The UAT script was executed once. It changes test data, so it should not be rerun against the same database without first preparing a fresh test database.

## 2. Acceptance scenarios and actual outcomes

| Scenario | Expected behavior | Actual outcome |
|---|---|---|
| Create, update, and delete a book | Valid create/update succeeds; deleting the temporary test book restores the original book count | Passed. Test book ID 6 was created, updated, and deleted; book count returned to 5. |
| Required-field and numeric validation | Empty title and negative copy values are rejected | Passed. Both requests returned HTTP 400. |
| Duplicate ISBN and duplicate member email | Duplicate unique values are rejected | Passed. Duplicate ISBN and duplicate member email returned HTTP 409. |
| Missing records and invalid references | Missing records return not found; invalid foreign keys are rejected | Passed. Missing record/member cases returned HTTP 404; invalid foreign key was rejected with MySQL error 1452. |
| Delete policy | A book with loan records cannot be deleted | Passed. The request returned HTTP 409. |
| Report query | Category report returns expected counts and excludes zero categories when filtered | Passed. Computing = 2, Fiction = 0, Science = 1, History = 0; filtered results excluded zero categories. |
| Successful borrow workflow | A valid borrow creates a loan and reduces available copies by one | Passed. Book 3/member 2 created loan ID 6; available copies became 1. |
| Atomic rollback | A forced failure rolls back both loan and inventory changes | Passed. The simulated failure returned HTTP 500 `SIMULATED_FAILURE`; loan count remained 6 and book 3 availability remained 1. The next successful loan received ID 8 because auto-increment ID 7 was consumed by the failed transaction. |
| No-copy policy | Borrowing a book with zero available copies is refused without changing data | Passed. Book 4 returned HTTP 409; availability remained 0 and loan count remained 7. |
| Least privilege | Runtime account cannot create schema objects | Passed. `library_app` received MySQL error 1142 when attempting `CREATE TABLE`. |
| Inventory invariant | Inventory values remain consistent after operations | Passed. Final invariant differences were 0. |

## 3. Findings and fixes

The release source database initially contained duplicate loan rows. A safety backup was made before cleanup. The duplicate rows were removed from `campus_library_release`, leaving five distinct loan records. The release backup was regenerated after cleanup and inspected. The clean backup and restore verification then showed five loans in both source and target.

The transaction rollback test also showed an auto-increment gap: the failed insert consumed ID 7, and the next successful loan received ID 8. The business data was still rolled back correctly; no partial loan or inventory update remained.

## 4. Restore-target smoke test

After the restore rehearsal, a separate application instance was started on port `8081` with `DB_NAME=campus_library_restore_clean`.

Actual results:

- `/api/books` returned five book records.
- `/api/loans` returned five loan records.
- The startup log showed the JDBC URL ending in `campus_library_restore_clean`.
- The restored browser interface loaded the books, members, and loans.

See `evidence/restore_api_verification.txt`, `evidence/restore_app_interface.png`, and `evidence/restore_startup_log.png`.

## 5. Remaining limitations

- There is no user login or role-based UI authentication.
- Returning a book is not implemented.
- The simulated-failure control is for demonstrating transaction rollback.
- UAT was executed by the project maintainer; an independent tester has not been recorded.

## 6. Test conclusion

The recorded UAT scenarios passed their expected checks, including CRUD validation, delete policy, reporting, successful borrowing, transaction rollback, no-copy handling, and restricted runtime privileges. The separate restored database was also verified through the application API. The limitations above remain part of the submitted release.

