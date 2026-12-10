# Week 17 F5 — Backup and Restore Report

## 1. Purpose

This report records the backup and restore rehearsal for the Campus Library Loan System. The rehearsal used fictional project data and restored into a separate, newly created database. The source database was not overwritten.

## 2. Source and target

| Item | Value |
|---|---|
| Source database | `campus_library_release` |
| Restore target | `campus_library_restore_clean` |
| MySQL host and port | `127.0.0.1:3307` |
| MySQL version | `8.0.46` |
| Backup file | `week17/release/backup.sql` |
| Application runtime account | `library_app` |
| Restored application port | `8081` |

The target database was created empty before the dump was imported.

## 3. Tools and configuration

| Tool | Observed version / configuration |
|---|---|
| MySQL Community Server | 8.0.46 |
| MySQL client tools | 8.0.x (as documented in `setup.md`) |
| Java | 25.0.2 |
| Spring Boot | 4.1.2 |
| Maven | Project Maven wrapper |
| Shell | Windows PowerShell |

Passwords were read locally from files outside the repository and supplied through environment variables or the interactive MySQL prompt. No password is included in this report.

## 4. Backup procedure

The backup was generated from `campus_library_release` with the backup account using a single-transaction InnoDB snapshot. The command used was:

```powershell
$env:MYSQL_PWD = (Get-Content "$env:USERPROFILE\Documents\library_backup_password.txt" -Raw).Trim()
mysqldump -h 127.0.0.1 -P 3307 -u library_backup --single-transaction --no-tablespaces --skip-triggers --skip-add-locks --result-file=week17\release\backup.sql campus_library_release
Remove-Item Env:MYSQL_PWD
```

The dump was inspected for `CREATE DATABASE` and top-level `USE` statements. It was generated without the `--databases` option and was intended for import into a separately created target.

Before the source cleanup, a safety copy was saved as `evidence/release_before_cleanup.sql`. Duplicate loan rows were then removed from the release source. The refreshed release backup contains five loan rows, IDs 1–5.

## 5. Restore procedure

The maintainer created the empty target database `campus_library_restore_clean` and imported `release/backup.sql` into it. The restore target was not the source database.

The restore verification SQL was run using a temporary copy with the target database reference changed to `campus_library_restore_clean`. The repository's generic release files were kept separate from the target-specific temporary execution file.

After import, the access-control template was processed by replacing `<DB_NAME>` with `campus_library_restore_clean`, then executed as the maintainer. Grants were re-applied because ordinary database dumps do not recreate MySQL account grants.

## 6. Data and view verification

| Object | Source rows | Restored rows | Result |
|---|---:|---:|---|
| `category` | 4 | 4 | Match |
| `member` | 4 | 4 | Match |
| `book` | 5 | 5 | Match |
| `loan` | 5 | 5 | Match |

Row-by-row comparison in both directions reported zero differences for `category`, `member`, `book`, and `loan`.

View comparisons in both directions reported zero differences for:

- `book_availability`
- `loan_details`

Selected book records, including IDs 1 and 4, matched between source and target.

## 7. Constraint verification

The restored database was checked for key constraints:

| Test | Observed result |
|---|---|
| Insert book with available copies greater than total copies | Rejected with MySQL error 3819 (CHECK constraint) |
| Insert book with nonexistent category ID | Rejected with MySQL error 1452 (foreign-key constraint) |
| Insert duplicate ISBN | Rejected with MySQL error 1062 (unique constraint) |

The restored `book` table definition showed its primary key, unique ISBN, category foreign key, check constraints, and InnoDB engine.

## 8. Account and privilege verification

The access-control script was applied to `campus_library_restore_clean`. The `library_app` account was tested against the restored database and successfully queried both `book_availability` and `loan_details`, returning five books and five loans.

The application account was also tested in the UAT run and could not create a table (MySQL error 1142). This confirms that the runtime account was not granted unrestricted schema-administration rights.

## 9. Restored application verification

The Spring Boot application was started as a separate instance on port `8081`, configured with:

- `DB_HOST=127.0.0.1`
- `DB_PORT=3307`
- `DB_NAME=campus_library_restore_clean`
- `DB_USER=library_app`
- `SERVER_PORT=8081`

The startup log showed:

```text
Database JDBC URL [jdbc:mysql://127.0.0.1:3307/campus_library_restore_clean]
Tomcat started on port 8081 (http)
Started DemoApplication
```

The restored API returned five books and five loans. The evidence file `evidence/restore_api_verification.txt` lists the returned book and loan records. The browser evidence is `evidence/restore_app_interface.png`, and the startup screenshot is `evidence/restore_startup_log.png`.

## 10. Evidence paths

- `evidence/backup_created_clean.png`
- `evidence/backup_inspection.png`
- `evidence/backup_restore.png`
- `evidence/restore_verification_clean.png`
- `evidence/restore_verification1.png`
- `evidence/restore_verification2.png`
- `evidence/restore_check_constraint.png`
- `evidence/restore_foreign_key.png`
- `evidence/restore_unique_constraint.png`
- `evidence/show_grants.png`
- `evidence/restore_app_interface.png`
- `evidence/restore_api_verification.txt`
- `evidence/restore_startup_log.png`

## 11. Portability note

The restored views were created with `DEFINER=root@localhost SQL SECURITY DEFINER`. This was valid on the same MySQL server used for the rehearsal. A restore to another server requires the maintainer to ensure that the definer exists or to recreate the views using the documented portability procedure in `setup.md`.
