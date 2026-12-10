-- Compares the backup SOURCE database with the restore TARGET database.
-- Names used in the rehearsal: source = campus_library_release, target = campus_library_restore_check.
-- Run as the maintainer (root) right after the restore and BEFORE running any application workflow on the target.

-- 1. Row counts must match
SELECT 'category' AS tbl, (SELECT COUNT(*) FROM campus_library_release.category) AS source_rows, (SELECT COUNT(*) FROM campus_library_restore_check.category) AS target_rows
UNION ALL SELECT 'member',  (SELECT COUNT(*) FROM campus_library_release.member),  (SELECT COUNT(*) FROM campus_library_restore_check.member)
UNION ALL SELECT 'book',    (SELECT COUNT(*) FROM campus_library_release.book),    (SELECT COUNT(*) FROM campus_library_restore_check.book)
UNION ALL SELECT 'loan',    (SELECT COUNT(*) FROM campus_library_release.loan),    (SELECT COUNT(*) FROM campus_library_restore_check.loan);

-- 2. Row-by-row difference in both directions: every count must be 0
SELECT 'category: only in source' AS check_name, COUNT(*) AS differences FROM (SELECT * FROM campus_library_release.category EXCEPT SELECT * FROM campus_library_restore_check.category) d
UNION ALL SELECT 'category: only in target', COUNT(*) FROM (SELECT * FROM campus_library_restore_check.category EXCEPT SELECT * FROM campus_library_release.category) d
UNION ALL SELECT 'member: only in source', COUNT(*) FROM (SELECT * FROM campus_library_release.member EXCEPT SELECT * FROM campus_library_restore_check.member) d
UNION ALL SELECT 'member: only in target', COUNT(*) FROM (SELECT * FROM campus_library_restore_check.member EXCEPT SELECT * FROM campus_library_release.member) d
UNION ALL SELECT 'book: only in source', COUNT(*) FROM (SELECT * FROM campus_library_release.book EXCEPT SELECT * FROM campus_library_restore_check.book) d
UNION ALL SELECT 'book: only in target', COUNT(*) FROM (SELECT * FROM campus_library_restore_check.book EXCEPT SELECT * FROM campus_library_release.book) d
UNION ALL SELECT 'loan: only in source', COUNT(*) FROM (SELECT * FROM campus_library_release.loan EXCEPT SELECT * FROM campus_library_restore_check.loan) d
UNION ALL SELECT 'loan: only in target', COUNT(*) FROM (SELECT * FROM campus_library_restore_check.loan EXCEPT SELECT * FROM campus_library_release.loan) d;

-- 3. The views return the same results (every count must be 0)
SELECT 'book_availability: only in source' AS check_name, COUNT(*) AS differences FROM (SELECT * FROM campus_library_release.book_availability EXCEPT SELECT * FROM campus_library_restore_check.book_availability) d
UNION ALL SELECT 'book_availability: only in target', COUNT(*) FROM (SELECT * FROM campus_library_restore_check.book_availability EXCEPT SELECT * FROM campus_library_release.book_availability) d
UNION ALL SELECT 'loan_details: only in source', COUNT(*) FROM (SELECT * FROM campus_library_release.loan_details EXCEPT SELECT * FROM campus_library_restore_check.loan_details) d
UNION ALL SELECT 'loan_details: only in target', COUNT(*) FROM (SELECT * FROM campus_library_restore_check.loan_details EXCEPT SELECT * FROM campus_library_release.loan_details) d;

-- 4. Selected business rows (same values expected on both sides)
SELECT 'source' AS side, id, title, total_copies, available_copies FROM campus_library_release.book WHERE id IN (1, 4)
UNION ALL SELECT 'target', id, title, total_copies, available_copies FROM campus_library_restore_check.book WHERE id IN (1, 4);

-- 5. Constraints came back with the tables (run these by hand, one at a time, in the target; each must fail)
-- SHOW CREATE TABLE campus_library_restore_check.book\G
-- INSERT INTO campus_library_restore_check.category (name) VALUES ('Computing');                       -- expect ERROR 1062
-- INSERT INTO campus_library_restore_check.book (category_id, title, author, isbn, total_copies, available_copies)
--   VALUES (1, 'Too Many Copies', 'Nobody', '978-1-99999-998-2', 1, 5);                                -- expect ERROR 3819
-- INSERT INTO campus_library_restore_check.book (category_id, title, author, isbn, total_copies, available_copies)
--   VALUES (999, 'Ghost Book', 'Nobody', '978-1-99999-999-9', 1, 1);                                   -- expect ERROR 1452C:/Users/PC/infoman1/week17/release/verify_restore.sql;
