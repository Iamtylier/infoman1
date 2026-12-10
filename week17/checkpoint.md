# Week 17 F5 — Final Release Checkpoint

## 1. Release identification

| Field | Value to confirm before submission |
|---|---|
| Project | Campus Library Loan System |
| INFOMAN1 project folder | `infoman1/week17/` |
| Application folder | `infoman1/app/` |
| Final repository URL | **TODO: paste the actual GitHub repository URL and `week17` path** |
| Branch | **TODO: confirm the submitted branch (for example, `main`)** |
| Database release | `week17/release/` |
| Source database used for rehearsal | `campus_library_release` |
| Restore target used for rehearsal | `campus_library_restore_clean` |
| Matching WEBDEV2 release | **TODO: state whether this is a dual-course project and identify the WEBDEV2 `week17` path, or state “INFOMAN1-only”** |

Do not leave the TODO fields in the submitted version. Enter the real repository URL, branch, and course relationship.

## 2. Requirement matrix

| Requirement | Release evidence / status |
|---|---|
| Reviewed schema and fictional seed data | `release/schema.sql`, `release/seed.sql` |
| Views and sanitized privilege setup | `release/views.sql`, `release/access_control.sql` |
| Execution order | `00_order.md` |
| Clean setup and configuration guide | `setup.md` |
| Backup artifact | `release/backup.sql` |
| Backup/restore report | `restore_report.md` |
| UAT scenarios and outcomes | `uat.md`, `evidence/uat_run.txt` |
| Architecture and technical rationale | `lecture.md` |
| Final checkpoint and Week 18 outline | `checkpoint.md` |
| Restore data verification | `evidence/restore_verification_clean.png`, `evidence/restore_api_verification.txt` |
| Restored app connection | `evidence/restore_startup_log.png`, `evidence/restore_app_interface.png` |
| Constraints | `evidence/restore_check_constraint.png`, `evidence/restore_foreign_key.png`, `evidence/restore_unique_constraint.png` |
| Permissions | `evidence/show_grants.png`, `evidence/access_control.png`, `evidence/user_accounts.png` |
| UAT | `evidence/uat_run.png`, `evidence/uat_run.txt`, `evidence/uat_final_results.png` |

## 3. Acceptance checklist

- [x] Release SQL files are present.
- [x] Execution order and setup instructions are present.
- [x] Backup was restored into a different, newly created database.
- [x] Source and restored table counts match: category 4, member 4, book 5, loan 5.
- [x] Row-by-row and view comparisons reported zero differences.
- [x] Check, foreign-key, and unique constraints were tested on the restore target.
- [x] Runtime account was tested without schema-creation privileges.
- [x] Restored application started on port 8081 against `campus_library_restore_clean`.
- [x] Restored books and loans API returned five records each.
- [x] UAT results and known limitations are documented.
- [ ] Confirm repository URL, branch, and matching WEBDEV2 release / INFOMAN1-only status.
- [ ] Review the four Markdown documents and remove all remaining TODOs.
- [ ] Confirm the GitHub `week17/` folder contains the final committed versions.

## 4. Known limitations

- No user login is implemented.
- Returning a book is not implemented.
- The simulated-failure control exists to demonstrate rollback.
- UAT was self-tested by the project maintainer; no independent tester is recorded.

## 5. Week 18 defense recording outline

1. **Project requirements and architecture** — explain the library workflow, browser/backend/database data flow, and main entities.
2. **ERD and normalization** — show the relationships among category, book, member, and loan; explain keys and constraints.
3. **CRUD demonstration** — create or update a record and show validation and delete-policy behavior.
4. **Joined report/view** — demonstrate `loan_details` and `book_availability` or the category report.
5. **Successful transaction** — borrow an available book and show the loan and availability update.
6. **Failed transaction and rollback** — demonstrate or explain the forced failure and show that the loan and inventory changes rolled back.
7. **Least privilege** — show the runtime account grants and the rejected DDL attempt.
8. **Backup and restore** — identify source and target databases, show matching counts and view checks, then show the restored app JDBC URL and API results.
9. **Known limitations** — honestly identify the missing login and return-book workflows.

## 6. Submission reminder

Submit the GitHub link to the `week17/` folder in the Moodle assignment. Preserve earlier project folders. Do not publish passwords or other secrets. The Week 18 recording is a separate later deliverable; this checkpoint contains only its outline.
