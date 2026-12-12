# Week 17 (F5): user acceptance run. Same checks as the week 16 matrix, against the database given by -Db.
# Covers T01 to T08, T09, T10, T11 to T13, T14 (report queries), T15 to T17 and T18.
# T19 (report account) and the view-equals-tables check (section C of verification.sql) are run by hand.
#
# PREREQUISITES
#   - A freshly loaded test database campus_library_f4_test (schema.sql, seed.sql, views.sql from week13)
#     with the grants for library_app, as described in checkpoint.md.
#   - The app is running against that database (DB_NAME=campus_library_f4_test) in another terminal.
#   - The library_app password is in %USERPROFILE%\Documents\library_app_password.txt (outside the repository).
#
# USAGE (second terminal):
#   Set-ExecutionPolicy -Scope Process -ExecutionPolicy Bypass
#   New-Item -ItemType Directory -Force week18\evidence | Out-Null
#   & .\week18\run_uat.ps1 -Db campus_library_restore_check *>&1 | Tee-Object -FilePath week18\evidence\uat_run.txt
#
# The script contains no password. The SQL checks run as library_app (SELECT on all tables, INSERT on book and loan).

param([string]$Base = "http://localhost:8080", [string]$Db = "campus_library_restore_check")

$PwFile = Join-Path $env:USERPROFILE "Documents\library_app_password.txt"
$env:MYSQL_PWD = (Get-Content $PwFile -Raw).Trim()

function Sql($Query) {
    & mysql -h 127.0.0.1 -P 3307 -u library_app -t -D $Db -e $Query 2>&1 | ForEach-Object { $_.ToString() }
}

function Try-Call($Method, $Uri, $Body = $null) {
    try {
        if ($Body) { $r = Invoke-RestMethod -Method $Method -Uri $Uri -ContentType "application/json" -Body $Body }
        else { $r = Invoke-RestMethod -Method $Method -Uri $Uri }
        if ($null -eq $r) { "OK (no content)" } else { $r }
    } catch {
        if ($_.Exception.Response) {
            "HTTP " + [int]$_.Exception.Response.StatusCode
            $msg = $_.ErrorDetails.Message
            if (-not $msg) {
                try {
                    $stream = $_.Exception.Response.GetResponseStream()
                    $msg = (New-Object System.IO.StreamReader($stream)).ReadToEnd()
                } catch { $msg = "(no message body available)" }
            }
            $msg
        } else {
            "No response from the server: " + $_.Exception.Message
        }
    }
}

function Show($Value) { ($Value | Out-String).TrimEnd() | Write-Host }
function Head($Text) { Write-Host ""; Write-Host "=== $Text ===" }

Write-Host "Test run started: $(Get-Date -Format 'yyyy-MM-dd HH:mm:ss')"
Write-Host "Target database: $Db   App: $Base"

Head "PRECONDITION: starting data (fresh seed = 5 books, 5 loans, 4 members; available 2,1,2,0,2)"
Sql "SELECT (SELECT COUNT(*) FROM book) AS books, (SELECT COUNT(*) FROM loan) AS loans, (SELECT COUNT(*) FROM member) AS members; SELECT id, available_copies FROM book ORDER BY id;"

Head "T01 create a book"
$body = @{ categoryId = 1; title = "Test Book F4"; author = "Test Author"; isbn = "978-1-33333-333-1"; totalCopies = 2 } | ConvertTo-Json
$created = Try-Call Post "$Base/api/books" $body
Show $created
$bookId = $created.id
Write-Host "bookId = $bookId"
Sql "SELECT id, title, isbn, total_copies, available_copies FROM book ORDER BY id;"

Head "T02 list and detail"
Show (Try-Call Get "$Base/api/books" | Select-Object id, title, category, availableCopies | Format-Table)
Show (Try-Call Get "$Base/api/books/1")

Head "T03 update the test book (total copies 3)"
$body = @{ categoryId = 1; title = "Test Book F4"; author = "Test Author"; isbn = "978-1-33333-333-1"; totalCopies = 3 } | ConvertTo-Json
Show (Try-Call Put "$Base/api/books/$bookId" $body)
Sql "SELECT id, total_copies, available_copies FROM book WHERE isbn = '978-1-33333-333-1';"

Head "T04 delete the test book (no loans)"
Show (Try-Call Delete "$Base/api/books/$bookId")
Sql "SELECT COUNT(*) AS books FROM book;"

Head "T05 empty title"
$body = @{ categoryId = 1; title = ""; author = "X"; isbn = "978-1-44444-444-1"; totalCopies = 1 } | ConvertTo-Json
Show (Try-Call Post "$Base/api/books" $body)
Sql "SELECT COUNT(*) AS books FROM book;"

Head "T06 negative copies"
$body = @{ categoryId = 1; title = "Negative"; author = "X"; isbn = "978-1-44444-444-2"; totalCopies = -1 } | ConvertTo-Json
Show (Try-Call Post "$Base/api/books" $body)
Sql "SELECT COUNT(*) AS books FROM book;"

Head "T07 duplicate ISBN"
$body = @{ categoryId = 1; title = "Duplicate"; author = "X"; isbn = "978-1-00000-001-1"; totalCopies = 1 } | ConvertTo-Json
Show (Try-Call Post "$Base/api/books" $body)
Sql "SELECT id, title FROM book WHERE isbn = '978-1-00000-001-1'; SELECT COUNT(*) AS books FROM book;"

Head "T08 loan for a missing member"
Show (Try-Call Post "$Base/api/loans?bookId=1&memberId=999")
Sql "SELECT (SELECT COUNT(*) FROM loan) AS loans, (SELECT available_copies FROM book WHERE id = 1) AS book1_available;"

Head "T09 invalid foreign key in MySQL (expect ERROR 1452)"
Sql "INSERT INTO book (category_id, title, author, isbn, total_copies, available_copies) VALUES (999, 'Ghost Book', 'Nobody', '978-1-99999-999-9', 1, 1);"

Head "T10 CHECK rule in MySQL (expect ERROR 3819)"
Sql "INSERT INTO book (category_id, title, author, isbn, total_copies, available_copies) VALUES (1, 'Too Many Copies', 'Nobody', '978-1-99999-998-2', 1, 5);"

Head "T11 delete rule: book 1 has loans"
Show (Try-Call Delete "$Base/api/books/1")
Sql "SELECT id, title FROM book WHERE id = 1;"

Head "T12 duplicate member email"
$body = @{ fullName = "Another Maria"; email = "maria.santos@example.com" } | ConvertTo-Json
Show (Try-Call Post "$Base/api/members" $body)
Sql "SELECT COUNT(*) AS members FROM member;"

Head "T13 missing record"
Show (Try-Call Get "$Base/api/books/999")

Head "T14 reports (before any borrow test)"
Write-Host "Active loans per category. Expect Computing 2, Fiction 0, Science 1, History 0 (COUNT(*) column 2, 1, 1, 1)"
Sql "SELECT c.id, c.name, COUNT(l.id) AS active_loans, COUNT(*) AS rows_including_empty FROM category c LEFT JOIN book b ON b.category_id = c.id LEFT JOIN loan l ON l.book_id = b.id AND l.returned_on IS NULL GROUP BY c.id, c.name ORDER BY c.id;"
Write-Host "Loans due on or after 2026-11-10, filter in ON. Expect Computing 2, Fiction 0, Science 1, History 0"
Sql "SELECT c.id, c.name, COUNT(l.id) AS loans_due FROM category c LEFT JOIN book b ON b.category_id = c.id LEFT JOIN loan l ON l.book_id = b.id AND l.due_on >= '2026-11-10' GROUP BY c.id, c.name ORDER BY c.id;"
Write-Host "Same filter in WHERE. Expect only Computing 2 and Science 1 (Fiction and History disappear)"
Sql "SELECT c.id, c.name, COUNT(l.id) AS loans_due FROM category c LEFT JOIN book b ON b.category_id = c.id LEFT JOIN loan l ON l.book_id = b.id WHERE l.due_on >= '2026-11-10' GROUP BY c.id, c.name ORDER BY c.id;"
Write-Host "Invariant: every difference must be 0"
Sql "SELECT b.id, b.total_copies, b.available_copies, COUNT(l.id) AS active_loans, b.available_copies - (b.total_copies - COUNT(l.id)) AS difference FROM book b LEFT JOIN loan l ON l.book_id = b.id AND l.returned_on IS NULL GROUP BY b.id, b.total_copies, b.available_copies ORDER BY b.id;"

Head "T15 successful borrow: book 3, member 2"
Show (Try-Call Post "$Base/api/loans?bookId=3&memberId=2")
Sql "SELECT id, available_copies FROM book WHERE id = 3; SELECT COUNT(*) AS loans FROM loan;"

Head "T16 forced failure after the first write"
Show (Try-Call Post "$Base/api/loans?bookId=3&memberId=2&simulateFailure=true")
Sql "SELECT id, available_copies FROM book WHERE id = 3; SELECT COUNT(*) AS loans FROM loan;"
Write-Host "Next successful loan, to show the id gap left by the rolled-back insert"
Show (Try-Call Post "$Base/api/loans?bookId=2&memberId=2")
Sql "SELECT id, book_id, member_id FROM loan ORDER BY id;"

Head "T17 no copies left: book 4"
Show (Try-Call Post "$Base/api/loans?bookId=4&memberId=2")
Sql "SELECT id, available_copies FROM book WHERE id = 4; SELECT COUNT(*) AS loans FROM loan;"

Head "T18 runtime account cannot change the schema (expect ERROR 1142)"
Sql "SELECT USER(), CURRENT_USER(); CREATE TABLE campus_library_priv_test.denied_test (id INT);"

Head "FINAL invariant check"
Sql "SELECT b.id, b.total_copies, b.available_copies, COUNT(l.id) AS active_loans, b.available_copies - (b.total_copies - COUNT(l.id)) AS difference FROM book b LEFT JOIN loan l ON l.book_id = b.id AND l.returned_on IS NULL GROUP BY b.id, b.total_copies, b.available_copies ORDER BY b.id;"

Remove-Item Env:MYSQL_PWD
Write-Host ""
Write-Host "Test run finished: $(Get-Date -Format 'yyyy-MM-dd HH:mm:ss')"
