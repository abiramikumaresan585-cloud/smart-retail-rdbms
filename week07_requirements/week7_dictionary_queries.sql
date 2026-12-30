REM ====================================================================
REM  Smart Retail Management System - Week 7
REM  Data dictionary queries: what did we create?
REM  Run after create_tables.sql:  SQL> @week7_dictionary_queries.sql
REM  Output: week7_dictionary.lst
REM ====================================================================
SET ECHO ON
SET FEEDBACK ON
SET VERIFY OFF
SET LINESIZE 120
SET PAGESIZE 100
SET LONG 200
SPOOL week7_dictionary.lst

PROMPT ===== 1. Tables (expected: 13) =====
SELECT table_name, temporary FROM user_tables ORDER BY table_name;

PROMPT ===== 2. Constraints by type (P=13, R=15, U=5, C=62: 43 NOT NULL + 19 CHECK) =====
SELECT constraint_type, COUNT(*) AS how_many
FROM   user_constraints
GROUP  BY constraint_type
ORDER  BY constraint_type;

PROMPT ===== 3. Primary keys =====
COLUMN column_name FORMAT A20
COLUMN constraint_name FORMAT A24
COLUMN table_name FORMAT A16
SELECT c.table_name, c.constraint_name, cc.column_name, cc.position
FROM   user_constraints c, user_cons_columns cc
WHERE  c.constraint_name = cc.constraint_name
AND    c.constraint_type = 'P'
ORDER  BY c.table_name, cc.position;

PROMPT ===== 4. Foreign keys and the table each one points to (expected: 15) =====
COLUMN references_table FORMAT A16
COLUMN delete_rule FORMAT A10
SELECT c.table_name, c.constraint_name, r.table_name AS references_table, c.delete_rule
FROM   user_constraints c, user_constraints r
WHERE  c.constraint_type = 'R'
AND    c.r_constraint_name = r.constraint_name
ORDER  BY c.table_name, c.constraint_name;

PROMPT ===== 5. Unique constraints and CHECK rules =====
COLUMN search_condition FORMAT A55
SELECT table_name, constraint_name, constraint_type, search_condition
FROM   user_constraints
WHERE  constraint_type = 'U'
OR     (constraint_type = 'C' AND constraint_name LIKE 'CK%')
ORDER  BY table_name, constraint_name;

PROMPT ===== 6. Columns and data types of PRODUCT =====
COLUMN data_type FORMAT A12
SELECT column_name, data_type, data_length, data_precision, data_scale, nullable, data_default
FROM   user_tab_columns
WHERE  table_name = 'PRODUCT'
ORDER  BY column_id;

PROMPT ===== 7. Sequences and indexes =====
SELECT sequence_name, min_value, increment_by, last_number FROM user_sequences ORDER BY sequence_name;
COLUMN index_name FORMAT A24
SELECT index_name, table_name, uniqueness FROM user_indexes ORDER BY table_name, index_name;

PROMPT ===== 8. Table comments =====
COLUMN comments FORMAT A60
SELECT table_name, comments FROM user_tab_comments WHERE comments IS NOT NULL ORDER BY table_name;

SPOOL OFF
