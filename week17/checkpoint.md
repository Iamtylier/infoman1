# Week 17 F5 — Final Release Checkpoint

## 1\. Release identification

|Field|Value to confirm before submission|
|-|-|
|Project|Campus Library Loan System|
|INFOMAN1 project folder|`infoman1/week17/`|
|Application folder|`infoman1/app/`|
|Final repository URL|https://github.com/Iamtylier/infoman1.git|
|Branch|**main**|
|Database release|`week17/release/`|
|Source database used for rehearsal|`campus\_library\_release`|
|Restore target used for rehearsal|`campus\_library\_restore\_clean`|
|Matching WEBDEV2 release| **“INFOMAN1-only”**|

Do not leave the TODO fields in the submitted version. Enter the real repository URL, branch, and course relationship.

## 2\. Requirement matrix

|Requirement|Release evidence / status|
|-|-|
|Reviewed schema and fictional seed data|`release/schema.sql`, `release/seed.sql`|
|Views and sanitized privilege setup|`release/views.sql`, `release/access\_control.sql`|
|Execution order|`00\_order.md`|
|Clean setup and configuration guide|`setup.md`|
|Backup artifact|`release/backup.sql`|
|Backup/restore report|`restore\_report.md`|
|UAT scenarios and outcomes|`uat.md`, `evidence/uat\_run.txt`|
|Architecture and technical rationale|`lecture.md`|
|Final checkpoint and Week 18 outline|`checkpoint.md`|
|Restore data verification|`evidence/restore\_verification\_clean.png`, `evidence/restore\_api\_verification.txt`|
|Restored app connection|`evidence/restore\_startup\_log.png`, `evidence/restore\_app\_interface.png`|
|Constraints|`evidence/restore\_check\_constraint.png`, `evidence/restore\_foreign\_key.png`, `evidence/restore\_unique\_constraint.png`|
|Permissions|`evidence/show\_grants.png`, `evidence/access\_control.png`, `evidence/user\_accounts.png`|
|UAT|`evidence/uat\_run.png`, `evidence/uat\_run.txt`, `evidence/uat\_final\_results.png`|

## 3\. Acceptance checklist

* \[x] Release SQL files are present.
* \[x] Execution order and setup instructions are present.
* \[x] Backup was restored into a different, newly created database.
* \[x] Source and restored table counts match: category 4, member 4, book 5, loan 5.
* \[x] Row-by-row and view comparisons reported zero differences.
* \[x] Check, foreign-key, and unique constraints were tested on the restore target.
* \[x] Runtime account was tested without schema-creation privileges.
* \[x] Restored application started on port 8081 against `campus\_library\_restore\_clean`.
* \[x] Restored books and loans API returned five records each.
* \[x] UAT results and known limitations are documented.
* \[ ] Confirm repository URL, branch, and matching WEBDEV2 release / INFOMAN1-only status.
* \[ ] Review the four Markdown documents and remove all remaining TODOs.
* \[ ] Confirm the GitHub `week17/` folder contains the final committed versions.

## 4\. Known limitations

* No user login is implemented.
* Returning a book is not implemented.
* The simulated-failure control exists to demonstrate rollback.
* UAT was self-tested by the project maintainer; no independent tester is recorded.

## 5\. Week 18 defense recording outline

1. **Project requirements and architecture** — explain the library workflow, browser/backend/database data flow, and main entities.
2. **ERD and normalization** — show the relationships among category, book, member, and loan; explain keys and constraints.
3. **CRUD demonstration** — create or update a record and show validation and delete-policy behavior.
4. **Joined report/view** — demonstrate `loan\_details` and `book\_availability` or the category report.
5. **Successful transaction** — borrow an available book and show the loan and availability update.
6. **Failed transaction and rollback** — demonstrate or explain the forced failure and show that the loan and inventory changes rolled back.
7. **Least privilege** — show the runtime account grants and the rejected DDL attempt.
8. **Backup and restore** — identify source and target databases, show matching counts and view checks, then show the restored app JDBC URL and API results.
9. **Known limitations** — honestly identify the missing login and return-book workflows.

## 6\. Submission reminder

Submit the GitHub link to the `week17/` folder in the Moodle assignment. Preserve earlier project folders. Do not publish passwords or other secrets. The Week 18 recording is a separate later deliverable; this checkpoint contains only its outline.

