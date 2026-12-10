# Week 17 F5 — Release Architecture and Technical Rationale

## 1. Release overview

The Campus Library Loan System is a local Spring Boot application backed by MySQL. The submitted release separates database ownership from application runtime access:

- The maintainer (`root`) creates the project database, installs the schema and views, provisions accounts, and performs backup restoration.
- The Spring Boot application connects as `library_app`.
- Reporting access is provided through `library_report`.
- Backup reading is performed by `library_backup`.
- The application does not create or modify database objects. Hibernate uses schema validation (`ddl-auto=validate`).

The release bundle is in `release/`. Its installation order is recorded in `00_order.md`.

## 2. Architecture and data flow

The browser loads the application's page from Spring Boot. Browser requests are handled by the backend, which uses the application data-access layer and JPA repositories to read or update MySQL.

The main database objects are:

- `category`
- `member`
- `book`
- `loan`
- `book_availability` view
- `loan_details` view

The relational model uses primary keys and foreign keys to connect books to categories and loans to books and members. Unique constraints protect values such as ISBN and member email. Check constraints protect valid copy counts and other defined business rules.

The `book_availability` view exposes book availability for inventory/reporting. The `loan_details` view joins loan records with book and member information. The application and reports use the database objects rather than maintaining a separate copy of the data.

## 3. Release and schema ownership

A new installation is performed by a maintainer in a new, empty project database:

1. Create the database and select it.
2. Run `release/schema.sql`.
3. Run `release/seed.sql`.
4. Run `release/views.sql`.
5. Run `release/access_control.sql` after the accounts exist.

The seed data is fictional. The scripts do not drop the database or user accounts. The application is configured through environment variables and validates the installed schema; it is not responsible for schema creation or migration.

No schema migration was needed for this release. Future schema changes should be additive, reviewed maintainer-run SQL scripts with stated preconditions and an updated release revision. The application runtime account must not receive DDL privileges.

## 4. Backup consistency and restore strategy

The backup was generated from the synthetic project database `campus_library_release` using `mysqldump` with `--single-transaction`. This provides a consistent snapshot for InnoDB tables when schema-changing DDL is frozen during the backup. It does not protect against concurrent DDL invalidating the assumptions of the backup, so schema changes were frozen for the rehearsal.

The dump was generated without `--databases`, so it does not contain a `CREATE DATABASE` or `USE` statement that could direct the import back to the source database. The dump was inspected for those statements before restoration. The backup account was used to read the database; the application account was not given backup or restore permissions.

The dump was restored as the maintainer into the separate, newly created database `campus_library_restore_clean`. The working source database was not overwritten. Counts, row-by-row comparisons, view results, selected rows, and constraints were checked after restoration. The restored application was then started separately on port `8081` with `DB_NAME=campus_library_restore_clean`.

The restored application log showed the JDBC URL:

`jdbc:mysql://127.0.0.1:3307/campus_library_restore_clean`

The restored API returned five books and five loans.

## 5. Portability and security decisions

- The application uses `library_app`, not `root`.
- `library_app` has the required table/view permissions for application operations but does not have `CREATE`, `ALTER`, or `DROP` privileges.
- `library_report` has read-only access to the reporting view specified by the release grants.
- `library_backup` has the required read and view-inspection privileges for backup work.
- Passwords are stored locally outside the repository in files under the user's Documents folder. They are loaded into environment variables when needed and are not included in the release files.
- The access-control script uses the `<DB_NAME>` placeholder. A local PowerShell substitution creates a target-specific temporary SQL file while leaving the repository template generic.
- The views use `DEFINER=root@localhost SQL SECURITY DEFINER`. This works for the same-server restore performed in this rehearsal. On another server, the maintainer must ensure that the definer account exists or recreate the views from `views.sql` after handling the view definitions appropriately. Administrator credentials must not be embedded in the application or submitted files.

## 6. UAT finding and analysis

The transaction-failure acceptance test deliberately triggered a failure during the borrow workflow. The API returned HTTP 500 with `SIMULATED_FAILURE`. The transaction rolled back: the loan count remained at six and the selected book's available-copy count remained unchanged at one. The next successful loan received ID 8 because the database auto-increment value 7 had been consumed by the rolled-back insert.

This result demonstrates why a transaction must include both the loan insertion and the inventory update. The business data was rolled back together, even though an auto-increment gap remained. An auto-increment gap is expected database behavior and does not mean that the transaction left a partial loan behind.

## 7. Known limitations

- The application has no user login; anyone who can access the page can use its functions.
- Returning a book is not implemented.
- The “Simulate failure” control is a demonstration/testing feature for transaction rollback.
- The system is demonstrated locally; public hosting is not required for this checkpoint.

These limitations are recorded rather than presented as completed features.
