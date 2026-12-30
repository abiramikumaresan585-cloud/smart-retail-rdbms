REM ====================================================================
REM  Smart Retail Management System - Week 7
REM  DDL demonstrations: ALTER, RENAME, TRUNCATE, DROP, GLOBAL TEMPORARY TABLE
REM
REM  Run after create_tables.sql:   SQL> @week7_ddl_demos.sql
REM  Output: week7_ddl_demos.lst
REM  Only temporary copies are changed; the project tables are not touched,
REM  except TRUNCATE TABLE audit_log, which is empty at this point.
REM  Each DROP at the start of a section gives ORA-00942 on the first run.
REM ====================================================================
SET ECHO ON
SET FEEDBACK ON
SET VERIFY OFF
SET LINESIZE 120
SET PAGESIZE 60
SPOOL week7_ddl_demos.lst

PROMPT ===== A. Temporary copy of PRODUCT (CREATE TABLE ... AS SELECT) =====
DROP TABLE product_copy;
DROP TABLE product_old;
CREATE TABLE product_copy AS SELECT * FROM product;
DESCRIBE product_copy
REM  The copy has the columns, NOT NULL rules and rows, but no PRIMARY KEY,
REM  FOREIGN KEY, UNIQUE or CHECK constraints and no DEFAULT values.
INSERT INTO product_copy (product_id, sku, product_name, category_id, supplier_id,
                          unit_price, stock_qty, reorder_level, status)
VALUES (1, 'DEMO-001', 'Demo Rice 1kg',  1, 1,  80, 50, 10, 'ACTIVE');
INSERT INTO product_copy (product_id, sku, product_name, category_id, supplier_id,
                          unit_price, stock_qty, reorder_level, status)
VALUES (2, 'DEMO-002', 'Demo Oil 1L',    1, 1, 150, 30, 10, 'ACTIVE');
INSERT INTO product_copy (product_id, sku, product_name, category_id, supplier_id,
                          unit_price, stock_qty, reorder_level, status)
VALUES (3, 'DEMO-003', 'Demo Tea 250g',  2, 1, 110, 20, 10, 'ACTIVE');
COMMIT;
SELECT product_id, sku, product_name, unit_price FROM product_copy;

PROMPT ===== B. ALTER TABLE: ADD, MODIFY, constraints, DROP COLUMN, RENAME COLUMN =====
ALTER TABLE product_copy ADD (barcode VARCHAR2(13));
ALTER TABLE product_copy ADD (discontinued_on DATE);
DESCRIBE product_copy
ALTER TABLE product_copy MODIFY (barcode VARCHAR2(20));
ALTER TABLE product_copy MODIFY (reorder_level DEFAULT 20);
ALTER TABLE product_copy ADD CONSTRAINT pk_product_copy PRIMARY KEY (product_id);
ALTER TABLE product_copy ADD CONSTRAINT uq_copy_sku UNIQUE (sku);
ALTER TABLE product_copy ADD CONSTRAINT ck_copy_price CHECK (unit_price > 0);
ALTER TABLE product_copy DISABLE CONSTRAINT ck_copy_price;
ALTER TABLE product_copy ENABLE CONSTRAINT ck_copy_price;
SELECT constraint_name, constraint_type, status FROM user_constraints
WHERE  table_name = 'PRODUCT_COPY' ORDER BY constraint_name;
ALTER TABLE product_copy DROP CONSTRAINT uq_copy_sku;
ALTER TABLE product_copy DROP COLUMN discontinued_on;
REM  RENAME COLUMN needs Oracle9i Release 2 or later:
ALTER TABLE product_copy RENAME COLUMN barcode TO ean_code;
DESCRIBE product_copy

PROMPT ===== C. RENAME a table =====
RENAME product_copy TO product_old;
SELECT table_name FROM user_tables WHERE table_name LIKE 'PRODUCT%' ORDER BY table_name;
REM  Same result with: ALTER TABLE product_old RENAME TO product_copy;

PROMPT ===== D. TRUNCATE compared with DELETE =====
DROP TABLE audit_demo;
CREATE TABLE audit_demo AS SELECT * FROM audit_log WHERE 1 = 0;
INSERT INTO audit_demo (log_id, table_name, operation, changed_by, changed_on)
VALUES (1, 'PRODUCT', 'UPDATE', USER, SYSDATE);
INSERT INTO audit_demo (log_id, table_name, operation, changed_by, changed_on)
VALUES (2, 'PRODUCT', 'UPDATE', USER, SYSDATE);
INSERT INTO audit_demo (log_id, table_name, operation, changed_by, changed_on)
VALUES (3, 'PRODUCT', 'DELETE', USER, SYSDATE);
COMMIT;
SELECT COUNT(*) AS rows_before FROM audit_demo;
DELETE FROM audit_demo;
ROLLBACK;
SELECT COUNT(*) AS after_delete_and_rollback FROM audit_demo;
TRUNCATE TABLE audit_demo;
ROLLBACK;
SELECT COUNT(*) AS after_truncate_and_rollback FROM audit_demo;
REM  DELETE can be rolled back; TRUNCATE is DDL, commits at once and cannot be rolled back.
REM  The project table audit_log is empty now, so truncating it is safe:
TRUNCATE TABLE audit_log;

PROMPT ===== E. DROP TABLE and recreate =====
DROP TABLE audit_demo;
CREATE TABLE audit_demo (
  log_id     NUMBER(10) CONSTRAINT pk_audit_demo PRIMARY KEY,
  table_name VARCHAR2(30) CONSTRAINT nn_audit_demo_table NOT NULL
);
DESCRIBE audit_demo
DROP TABLE audit_demo;
DROP TABLE demo_child;
DROP TABLE demo_parent;
CREATE TABLE demo_parent (id NUMBER(3) CONSTRAINT pk_demo_parent PRIMARY KEY);
CREATE TABLE demo_child  (id NUMBER(3) CONSTRAINT pk_demo_child PRIMARY KEY,
                          parent_id NUMBER(3) CONSTRAINT fk_demo_child REFERENCES demo_parent (id));
REM  Dropping the parent first fails (ORA-02449). CASCADE CONSTRAINTS removes the foreign key:
DROP TABLE demo_parent;
DROP TABLE demo_parent CASCADE CONSTRAINTS;
DROP TABLE demo_child;

PROMPT ===== F. GLOBAL TEMPORARY TABLE =====
DROP TABLE tmp_bill_line;
DROP TABLE tmp_cart;
CREATE GLOBAL TEMPORARY TABLE tmp_bill_line (
  product_id  NUMBER(6),
  quantity    NUMBER(4),
  line_amount NUMBER(10,2)
) ON COMMIT DELETE ROWS;
CREATE GLOBAL TEMPORARY TABLE tmp_cart (
  product_id NUMBER(6),
  quantity   NUMBER(4)
) ON COMMIT PRESERVE ROWS;
INSERT INTO tmp_bill_line VALUES (1001, 2, 1240);
INSERT INTO tmp_bill_line VALUES (1002, 1, 150);
INSERT INTO tmp_cart VALUES (1001, 2);
SELECT COUNT(*) AS bill_rows_before_commit FROM tmp_bill_line;
SELECT COUNT(*) AS cart_rows_before_commit FROM tmp_cart;
COMMIT;
SELECT COUNT(*) AS bill_rows_after_commit FROM tmp_bill_line;
SELECT COUNT(*) AS cart_rows_after_commit FROM tmp_cart;
SELECT table_name, temporary, duration FROM user_tables WHERE temporary = 'Y' ORDER BY table_name;
REM  The structure stays; only the rows are private to this session and disappear
REM  at COMMIT (DELETE ROWS) or at the end of the session (PRESERVE ROWS).
TRUNCATE TABLE tmp_cart;
DROP TABLE tmp_cart;
DROP TABLE tmp_bill_line;

PROMPT ===== Cleanup of leftover copies =====
DROP TABLE product_old;
COMMIT;

SPOOL OFF
