# Release execution order

Run as the maintainer (root), inside a NEW, EMPTY project database:

1. `CREATE DATABASE <DB_NAME>;`  then  `USE <DB_NAME>;`
2. `schema.sql` (tables, constraints, indexes; parents before children)
3. `seed.sql` (fictional data)
4. `views.sql` (`loan_details`, `book_availability`)
5. `access_control.sql` (grants), after the accounts exist

No script drops a database or an account. `backup.sql` (if present) is a sanitized dump of the seeded state, only for the restore rehearsal described in `../setup.md`.

Application settings come from environment variables (see `../setup.md`). The application never creates or changes tables (`ddl-auto=validate`).