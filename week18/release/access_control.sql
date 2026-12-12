-- Release privilege setup for the Campus Library Loan System. SANITIZED: contains no passwords.
--
-- HOW TO USE (as the maintainer, root, after schema.sql, seed.sql and views.sql):
--   1. Replace <DB_NAME> with the project database name (one PowerShell line is in setup.md).
--   2. Create the three accounts ONCE, typing or loading each password locally (never in a file in Git):
--        CREATE USER IF NOT EXISTS 'library_app'@'localhost'    IDENTIFIED BY '<APP_PASSWORD>';
--        CREATE USER IF NOT EXISTS 'library_report'@'localhost' IDENTIFIED BY '<REPORT_PASSWORD>';
--        CREATE USER IF NOT EXISTS 'library_backup'@'localhost' IDENTIFIED BY '<BACKUP_PASSWORD>';
--      CREATE USER IF NOT EXISTS leaves an existing account untouched. Nothing here drops or overwrites an account.
--   3. Run the GRANT statements below.
--
-- WHAT EACH ACCOUNT MAY DO
--   library_app     the application: table-level data access only, no CREATE, ALTER or DROP
--   library_report  read-only: one view
--   library_backup  backup tool: read data and view definitions only
--   root            the maintainer: creates the schema and restores backups. It is never used by the application.

GRANT SELECT ON <DB_NAME>.category TO 'library_app'@'localhost';
GRANT SELECT, INSERT, UPDATE, DELETE ON <DB_NAME>.book TO 'library_app'@'localhost';
GRANT SELECT, INSERT, UPDATE, DELETE ON <DB_NAME>.member TO 'library_app'@'localhost';
GRANT SELECT, INSERT ON <DB_NAME>.loan TO 'library_app'@'localhost';
GRANT SELECT ON <DB_NAME>.book_availability TO 'library_app'@'localhost';
GRANT SELECT ON <DB_NAME>.loan_details TO 'library_app'@'localhost';

GRANT SELECT ON <DB_NAME>.book_availability TO 'library_report'@'localhost';

GRANT SELECT, SHOW VIEW ON <DB_NAME>.* TO 'library_backup'@'localhost';

SHOW GRANTS FOR 'library_app'@'localhost';
SHOW GRANTS FOR 'library_report'@'localhost';
SHOW GRANTS FOR 'library_backup'@'localhost';
