# Week 16 (F4): commands for T01 to T19

Run the app against the test database first (`$env:DB_NAME = "campus_library_f4_test"`).
API tests: run in a SECOND PowerShell terminal (the app terminal stays busy).
SQL checks: run in the root MySQL client, after `USE campus_library_f4_test;`.
Run in order T01 to T19, starting from a freshly loaded test database. Book ids can differ from the examples (an earlier add and delete uses up an id), so always use `$bookId` from T01, never a fixed number.

## Setup for the API tests (second PowerShell terminal, once)

```powershell
$base = "http://localhost:8080"
function Try-Call($Method, $Uri, $Body = $null) {
  try {
    if ($Body) { $r = Invoke-RestMethod -Method $Method -Uri $Uri -ContentType "application/json" -Body $Body }
    else { $r = Invoke-RestMethod -Method $Method -Uri $Uri }
    if ($null -eq $r) { "OK (no content)" } else { $r }
  } catch {
    "HTTP " + [int]$_.Exception.Response.StatusCode
    $_.ErrorDetails.Message
  }
}
```

## T01 create a book

```powershell
$body = @{ categoryId = 1; title = "Test Book F4"; author = "Test Author"; isbn = "978-1-33333-333-1"; totalCopies = 2 } | ConvertTo-Json
$created = Try-Call Post "$base/api/books" $body
$created
$bookId = $created.id
```
```sql
SELECT id, title, isbn, total_copies, available_copies FROM book;   -- expect 6 books; new row total 2, available 2
```

## T02 list and detail

```powershell
Try-Call Get "$base/api/books" | Select-Object id, title, category, availableCopies | Format-Table
Try-Call Get "$base/api/books/1"
```
Expect 6 books with category names; book 1 is "Intro to Relational Databases" with 2 available.

## T03 update

```powershell
$body = @{ categoryId = 1; title = "Test Book F4"; author = "Test Author"; isbn = "978-1-33333-333-1"; totalCopies = 3 } | ConvertTo-Json
Try-Call Put "$base/api/books/$bookId" $body
```
```sql
SELECT id, total_copies, available_copies FROM book WHERE isbn = '978-1-33333-333-1';   -- expect 3 and 3
```

## T04 delete a book with no loans

```powershell
Try-Call Delete "$base/api/books/$bookId"
```
```sql
SELECT COUNT(*) AS books FROM book;   -- expect 5
```

## T05 empty title

```powershell
$body = @{ categoryId = 1; title = ""; author = "X"; isbn = "978-1-44444-444-1"; totalCopies = 1 } | ConvertTo-Json
Try-Call Post "$base/api/books" $body
```
Expect HTTP 400 "Title is required...". SQL: `SELECT COUNT(*) FROM book;` stays 5.

## T06 negative copies

```powershell
$body = @{ categoryId = 1; title = "Negative"; author = "X"; isbn = "978-1-44444-444-2"; totalCopies = -1 } | ConvertTo-Json
Try-Call Post "$base/api/books" $body
```
Expect HTTP 400 "...cannot be negative." SQL: still 5 books.

## T07 duplicate ISBN

```powershell
$body = @{ categoryId = 1; title = "Duplicate"; author = "X"; isbn = "978-1-00000-001-1"; totalCopies = 1 } | ConvertTo-Json
Try-Call Post "$base/api/books" $body
```
Expect HTTP 409 "A book with ISBN ... already exists." SQL: `SELECT id, title FROM book WHERE isbn = '978-1-00000-001-1';` still book 1, and still 5 books.

## T08 loan for a missing member

```powershell
Try-Call Post "$base/api/loans?bookId=1&memberId=999"
```
Expect HTTP 404 "Member 999 was not found."
```sql
SELECT (SELECT COUNT(*) FROM loan) AS loans, (SELECT available_copies FROM book WHERE id = 1) AS book1_available;   -- expect 5 and 2
```

## T09 invalid foreign key in MySQL

```sql
INSERT INTO book (category_id, title, author, isbn, total_copies, available_copies)
VALUES (999, 'Ghost Book', 'Nobody', '978-1-99999-999-9', 1, 1);   -- expect ERROR 1452
```

## T10 CHECK rule in MySQL

```sql
INSERT INTO book (category_id, title, author, isbn, total_copies, available_copies)
VALUES (1, 'Too Many Copies', 'Nobody', '978-1-99999-998-2', 1, 5);   -- expect ERROR 3819
```

## T11 delete rule (book has loans)

```powershell
Try-Call Delete "$base/api/books/1"
```
Expect HTTP 409 "Book 1 has loan records and cannot be deleted."
```sql
SELECT id, title FROM book WHERE id = 1;   -- still there
```

## T12 duplicate member email

```powershell
$body = @{ fullName = "Another Maria"; email = "maria.santos@example.com" } | ConvertTo-Json
Try-Call Post "$base/api/members" $body
```
Expect HTTP 409 "A member with email ... already exists." SQL: `SELECT COUNT(*) FROM member;` stays 4.

## T13 missing record

```powershell
Try-Call Get "$base/api/books/999"
```
Expect HTTP 404 `NOT_FOUND` "Book 999 was not found."

## T14 reports (run BEFORE T15, in the root client)

```sql
-- B: active loans per category. Expect Computing 2, Fiction 0, Science 1, History 0 (COUNT(*) column: 2, 1, 1, 1)
SELECT c.id, c.name, COUNT(l.id) AS active_loans, COUNT(*) AS rows_including_empty
FROM category c
LEFT JOIN book b ON b.category_id = c.id
LEFT JOIN loan l ON l.book_id = b.id AND l.returned_on IS NULL
GROUP BY c.id, c.name
ORDER BY c.id;

-- D: invariant. Every difference must be 0
SELECT b.id, b.total_copies, b.available_copies, COUNT(l.id) AS active_loans,
       b.available_copies - (b.total_copies - COUNT(l.id)) AS difference
FROM book b
LEFT JOIN loan l ON l.book_id = b.id AND l.returned_on IS NULL
GROUP BY b.id, b.total_copies, b.available_copies
ORDER BY b.id;
```
Also run section C (the two EXCEPT queries, both must return no rows) and the due-date WHERE-versus-ON pair from `verification.sql`.

## T15 successful borrow

```powershell
Try-Call Post "$base/api/loans?bookId=3&memberId=2"
```
```sql
SELECT id, available_copies FROM book WHERE id = 3;   -- expect 1 (was 2)
SELECT COUNT(*) AS loans FROM loan;                   -- expect 6 (was 5)
```
Check the same two queries from a SECOND MySQL window to show the commit is visible.

## T16 rollback after the first write

```powershell
Try-Call Post "$base/api/loans?bookId=3&memberId=2&simulateFailure=true"
```
Expect HTTP 500 with `SIMULATED_FAILURE`.
```sql
SELECT id, available_copies FROM book WHERE id = 3;   -- still 1
SELECT COUNT(*) AS loans FROM loan;                   -- still 6
```
Optional proof that the loan was really written and then rolled back: borrow book 2 afterwards (`Try-Call Post "$base/api/loans?bookId=2&memberId=2"`). The new loan id skips one number (for example 8 after loan 6), because the rolled-back insert used up an id.

## T17 no copies left

```powershell
Try-Call Post "$base/api/loans?bookId=4&memberId=2"
```
Expect HTTP 409 "No copies of ... are available."
```sql
SELECT id, available_copies FROM book WHERE id = 4;   -- still 0
SELECT COUNT(*) AS loans FROM loan;                   -- unchanged
```

## T18 runtime account cannot change the schema (plain PowerShell, password at the prompt)

```powershell
mysql -h 127.0.0.1 -P 3307 -u library_app -p -t --force -e "SELECT USER(), CURRENT_USER(); CREATE TABLE campus_library_priv_test.denied_test (id INT);"
```
Expect `library_app@localhost` and `ERROR 1142 CREATE command denied`.

## T19 report account (plain PowerShell, password at the prompt)

```powershell
mysql -h 127.0.0.1 -P 3307 -u library_report -p -t --force -e "SELECT USER(), CURRENT_USER(); SELECT COUNT(*) AS view_rows FROM campus_library_f4_test.book_availability; SELECT * FROM campus_library_f4_test.book;"
```
Expect `library_report@localhost`, a count of 5 (T01 added a book and T04 deleted it), then `ERROR 1142 SELECT command denied ... for table 'book'`.
