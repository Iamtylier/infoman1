# INFOMAN1 Week 18: Release-readiness audit

This is the separate administrative audit (ongoing assessment 6). It is not a copy of the exam answers.

## 1. Manifest: files and source locations

| Required item | Location | Present |
|---|---|---|
| `submission.md` | `week18/submission.md` | |
| `lecture.md` | `week18/lecture.md` | |
| `setup.md` | `week18/setup.md` | |
| `test_matrix.md` | `week18/test_matrix.md` | |
| `readiness.md` | `week18/readiness.md` | |
| Final schema | `week18/release/schema.sql` | |
| Seed data | `week18/release/seed.sql` | |
| Views | `week18/release/views.sql` | |
| Sanitized privilege template | `week18/release/access_control.sql` | |
| Sanitized backup | `week18/release/backup.sql` | |
| Execution order | `week18/release/00_ORDER.md` | |
| Restore evidence | `week18/evidence/restore_verification_clean.png and restore_api_verification.txt` | |
| Acceptance run evidence | `week18/evidence/uat_run.txt` | |
| Final application | `app/` (branch `main`, commit `<hash>`) | |

## 2. Repository permission check

- Opened `https://github.com/lamtylier/infoman1/tree/main/week18` in a private/signed-out window on `<date>`: `<result>`
- Can the instructor open the repository and the `app/` folder? `<result>`

## 3. Secrets check (run in the repository root; the result must be empty)

```powershell
git grep -n -I -E "IDENTIFIED BY '[^<]"
git ls-files | Select-String -Pattern "password|\.env|run\.log|\.pw"
```

Result: `<paste, or write "nothing found">`

## 4. Video check

| Check | Result |
|---|---|
| Visibility is Unlisted | |
| Plays in a signed-out/private window | |
| Narration is audible throughout | |
| Terminal and code text are readable | |
| No password or secret appears | |
| The URL in `submission.md` is the same as the one submitted | |

## 5. Timestamp and checklist completeness

| Required walkthrough item | Timestamp | Done |
|---|---|---|
| 1. Identity and release | | |
| 2. Data design: ERD, dependency, normalization, deletion policy | | |
| 3. Running application: CRUD for both resources, persistence, rejected input, delete policy | | |
| 4. Report and view: definition, result, reflects a base-data change | | |
| 5. Transactions: success, failure with no partial change, boundary, concurrency, savepoint | | |
| 6. Access control: runtime session, denied schema operation, read-only report, denied write, revoke and restore | | |
| 7. Verification and recovery: tests, one fixed defect, restore target and app, limitations | | |
| 8. Individual technical explanation | | |

## 6. Frozen revision

- Commit shown in the video: `<hash>`
- `git log -1 --format=%h` on the submitted branch: `<hash>`
- No source change was made after recording: `<yes/no>`
