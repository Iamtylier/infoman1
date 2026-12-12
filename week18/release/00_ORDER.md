# Release execution order

Run these steps as the database maintainer (root).

## Fresh installation

1. Create a new, empty project database.
2. Run `schema.sql` to create the tables and constraints.
3. Run `seed.sql` to insert the initial data.
4. Run `views.sql` to create the reporting views.
5. Review `access_control.sql`, replace the database-name placeholder, and apply the grants for the application account.
6. Configure the application environment variables and start the Spring Boot application.
7. Run the smoke tests and acceptance tests.

## Backup and restore

1. Create a backup using the documented `mysqldump` command in `setup.md`.
2. Create a separate, empty restore database.
3. Restore the backup into that database.
4. Run `verify_restore.sql` against the restored database.
5. Reapply the required account grants using `access_control.sql`.
6. Start a separately configured application instance against the restore database and verify its API.

Never restore over the original database during the verification process.
