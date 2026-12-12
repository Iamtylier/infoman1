# Campus Library Loan System: setup, release, backup and restore

This guide uses only files from the repository. It contains no real passwords. Replace every `<...>` token locally.

## 1. Requirements

| Item | Version used |
|---|---|
| MySQL Community Server (InnoDB) | 8.0.46 (8.0.16 or newer is required for CHECK constraints) |
| MySQL client tools (`mysql`, `mysqldump`) | 8.0.x |
| JDK | 25 (17 or newer works) |
| Application | Spring Boot 4.1.2 with the Maven wrapper in `app/` (`./mvnw`) |
| Shell | Windows PowerShell |

My MySQL listens on port **3307**. The default is 3306. Use your own port in every command and in `DB_PORT`.

## 2. Accounts

| Account | Purpose |
|---|---|
| `root` (maintainer) | Creates the database and objects and restores backups. Never used by the application |
| `library_app` | The application. Table-level SELECT, INSERT, UPDATE, DELETE as listed in `release/access_control.sql`. No CREATE, ALTER or DROP |
| `library_report` | Read-only, one view |
| `library_backup` | Backups only: SELECT and SHOW VIEW on the project database |

Create each password locally and keep it in a file outside the repository, for example:

```powershell
$chars = [char[]]'abcdefghjkmnpqrstuvwxyzABCDEFGHJKLMNPQRSTUVWXYZ23456789'
$new = -join (1..24 | ForEach-Object { $chars[(Get-Random -Maximum $chars.Length)] })
Set-Content -Path "$env:USERPROFILE\Documents\library_app_password.txt" -Value $new -NoNewline
Remove-Variable new
```

Repeat with `library_report_password.txt` and `library_backup_password.txt`. Then create each account, once, as root. This example is for the app account; the password is read from its file and typed nowhere:

```powershell
$pw = (Get-Content "$env:USERPROFILE\Documents\library_app_password.txt" -Raw).Trim()
mysql -h 127.0.0.1 -P 3307 -u root -p -e "CREATE USER IF NOT EXISTS 'library_app'@'localhost' IDENTIFIED BY '$pw';"
Remove-Variable pw
```

`CREATE USER IF NOT EXISTS` never changes an account that already exists. To rotate an existing password, use `ALTER USER` deliberately.

## 3. Install the database (new, empty project database)

Run as root. The database name is your choice; the examples use `campus_library_release`.

```sql
CREATE DATABASE campus_library_release;
USE campus_library_release;
SOURCE <path>/week18/release/schema.sql;
SOURCE <path>/week18/release/seed.sql;
SOURCE <path>/week18/release/views.sql;
```

Then the grants. `<DB_NAME>` in `access_control.sql` is replaced by one PowerShell line, so the repository file stays generic:

```powershell
(Get-Content week18\release\access_control.sql -Raw) -replace '<DB_NAME>','campus_library_release' | Set-Content "$env:TEMP\access_release.sql"
```
```sql
SOURCE <path of %TEMP%>/access_release.sql;
```

Check: `SHOW TABLES;` lists 6 entries (4 tables, 2 views), and `SELECT COUNT(*) FROM book;` returns 5.

No script drops a database or an account.

## 4. Configure and start the application

The application reads these environment variables (no secret is in any file):

| Variable | Meaning | Default |
|---|---|---|
| `DB_HOST` | MySQL host | `localhost` |
| `DB_PORT` | MySQL port | `3306` |
| `DB_NAME` | Project database | `campus_library` |
| `DB_USER` | Application account | none |
| `DB_PASSWORD` | Its password | none |

Start (in `app/`). Environment variables only last in the terminal where they are set:

```powershell
cd app
$env:DB_HOST = "127.0.0.1"
$env:DB_PORT = "3307"
$env:DB_NAME = "campus_library_release"
$env:DB_USER = "library_app"
$env:DB_PASSWORD = (Get-Content "$env:USERPROFILE\Documents\library_app_password.txt" -Raw).Trim()
./mvnw spring-boot:run
```

The app terminal stays busy while it runs. Use a second terminal for everything else. Look for `Started DemoApplication` and a JDBC URL ending in your database name. The application never creates or changes tables (`ddl-auto=validate`), so the schema must be installed first.

## 5. Smoke test

In a second terminal:

```powershell
Invoke-RestMethod http://localhost:8080/api/books | Select-Object id, title, availableCopies
Invoke-RestMethod http://localhost:8080/api/loans | Select-Object id, bookTitle, memberName
```

Expect 5 books and 5 loans. Then open `http://localhost:8080/` in a browser. The books, members and loans lists should load.

The fuller acceptance run is `week18/run_uat.ps1`, which runs the checks listed in `uat.md`.

## 6. Schema changes (migration strategy)

Schema changes are additive scripts run by the maintainer, in order, after `schema.sql`, each stating its preconditions. The application cannot change the schema, because `library_app` has no CREATE or ALTER right. No migration is needed for this release.

## 7. Backup and restore rehearsal

Rules: use a disposable database with synthetic data as the source, restore into a **new empty** database, never overwrite the working database, and freeze schema changes during the rehearsal.

**Backup** (the password comes from its file, so nothing is typed or shown). `--result-file` is used instead of `>` because Windows PowerShell would write the redirected file in UTF-16, which MySQL cannot read:

```powershell
New-Item -ItemType Directory -Force week18\evidence | Out-Null
$env:MYSQL_PWD = (Get-Content "$env:USERPROFILE\Documents\library_backup_password.txt" -Raw).Trim()
mysqldump -h 127.0.0.1 -P 3307 -u library_backup --single-transaction --no-tablespaces --skip-triggers --skip-add-locks --result-file=week18\release\backup.sql campus_library_release
Remove-Item Env:MYSQL_PWD
```

Because the database name is given without `--databases`, the dump contains no `CREATE DATABASE` or `USE`. Inspect it before use: `Select-String week18\release\backup.sql -Pattern "CREATE DATABASE|^USE "` must find nothing. The views are dumped with `DEFINER=root@localhost`; see section 8.

**Restore** into a new empty database, as the maintainer (root):

```sql
CREATE DATABASE campus_library_restore_check;
USE campus_library_restore_check;
SOURCE <path>/week18/release/backup.sql;
SHOW TABLES;
```

**Verify** with `week18/release/verify_restore.sql` (counts, row-by-row differences, views, selected rows), then re-create the grants for the target with `access_control.sql` (a dump does not carry account grants), and start a separately configured application instance with `DB_NAME=campus_library_restore_check`. The startup log must show the restore target in its JDBC URL, so a demonstration cannot accidentally show the original database.

## 8. Portability decisions

- **Account grants are not in the dump.** They come from `access_control.sql`, run again for the target.
- **View definers.** `book_availability` and `loan_details` are dumped with `DEFINER=root@localhost SQL SECURITY DEFINER`. Restoring them on the same server as root works. On another server, make sure the account `root`@`localhost` exists before restoring the dump. Alternatively, adjust the DEFINER clauses in the dump to use a valid maintainer account on that server.
- **Restore is done by the maintainer.** The backup account can only read, and the application account must not receive backup or restore rights.

## 9. Troubleshooting

| Symptom | Likely cause and fix |
|---|---|
| `Connection refused` at startup | Wrong `DB_PORT` (default 3306, mine is 3307), or the MySQL service is stopped |
| `Access denied for user 'library_app'` | `DB_PASSWORD` does not match the account. Reset it with `ALTER USER` as root from the same value you load, and test with a direct `mysql` login |
| `password NOT set` / variables empty | A new terminal has none of the variables. Set them again in that terminal |
| `ERROR 1064` while loading `views.sql` | The script text was altered. Use the file from `release/` unchanged |
| `ERROR 1146 ... doesn't exist` | A script was not run, or you are in the wrong database. Check `SELECT DATABASE();` |
| `Schema-validation: ...` | The tables do not match the application. Reinstall from `release/schema.sql` |
| `HTTP 0` or no response from the API | The application is not running, or `$base` is not set in the terminal |

## 10. User guide

The page at `http://localhost:8080/` lets you:

- **Books and members:** add, edit and delete. Required fields are checked, and a duplicate ISBN or email is refused with a message.
- **Delete policy:** a book or member that has loan records cannot be deleted. The page says so.
- **Borrow a book:** pick a book and a member. A loan is created for 14 days and the available copies drop by one, in one transaction. If no copy is available, nothing changes.
- **Loans:** the table lists each loan with the book and member names.

Limitations: there is no login, so anyone who can open the page can use every function; returning a book is not implemented; and the "Simulate failure" box exists only to demonstrate that a failed borrow is rolled back.


