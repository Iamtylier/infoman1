# INFOMAN1 Week 18: Final Examination Submission

## Identity and release

| Item | Value |
|---|---|
| Student | Tylier Dolipas (individual work, INFOMAN1 only; no other contributors) |
| Project | Campus Library Loan System |
| Repository | https://github.com/lamtylier/infoman1 |
| This folder | `week18/` (https://github.com/lamtylier/infoman1/tree/main/week18) |
| Final application | `app/` in the same repository, branch `main` |
| Final revision (commit) | `<run: git rev-parse --short HEAD>` |
| Stack | Spring Boot 4.1.2, Java 25, MySQL 8.0.46 (port 3307 on my machine) |

## Video

| Item | Value |
|---|---|
| Unlisted YouTube link | `<paste the link>` |
| Recorded on | `<date>` |

### Timestamp index

| Time | Section |
|---|---|
| | 1. Identity and release |
| | 2. Data design (ERD, dependency, normalization, deletion policy) |
| | 3. Running application (CRUD for books and members) |
| | 4. Report and view |
| | 5. Transactions (SQL, application, code path, savepoint) |
| | 6. Access control |
| | 7. Verification, defect and restore |
| | 8. Closing and individual explanation |

## What is in the release

| Milestone | Where |
|---|---|
| F1 design, schema, views, connection | `week13/`, `week18/release/` |
| F2 CRUD, borrow transaction, rollback and savepoint | `app/`, `week14/transactions.sql` |
| F3 restricted accounts, grants, revoke and restore | `week15/`, `week18/release/access_control.sql` |
| F4 test matrix, defects, EXPLAIN | `week16/`, `week18/test_matrix.md` |
| F5 clean install, backup and restore | `week17/`, `week18/setup.md`, `week18/release/` |

Installation and restore steps are in `setup.md`. The final test matrix and restore evidence are in `test_matrix.md` and `evidence/`.

## Known limitations

- There is no login for end users, so anyone who can open the page can use every function. Application roles are not implemented.
- Returning a book is not implemented, so the application account has no UPDATE or DELETE on `loan`.
- The "Simulate failure" option in `BorrowService` is a demo hook for showing rollback. It should be removed or locked in a real release.
- The `EXPLAIN` and the tests use a small fictional dataset, so they show plans and behavior, not performance at scale.
- The system has only been run locally on one machine (no hosting).