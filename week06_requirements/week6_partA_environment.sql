REM ====================================================================
REM  Smart Retail Management System - Week 6, Part A
REM  Oracle9i environment: SQL*Plus commands, errors, help, spooling
REM
REM  How to run:
REM    1. Start SQL*Plus:   sqlplus your_user/your_password
REM    2. Run this file:    SQL> @week6_partA_environment.sql
REM  The output is written to week6.lst (the spool file to submit).
REM  Commands that need a keyboard (EDIT, HELP, the editor setting) are
REM  listed at the end as comments: type them yourself and take screenshots.
REM ====================================================================
SET ECHO ON
SET FEEDBACK ON
SET VERIFY OFF
SET LINESIZE 120
SET PAGESIZE 30
SPOOL week6.lst

PROMPT === 1. Who am I? ===
SHOW USER

PROMPT === 2. Practice table (ORA-00942 on the first DROP is expected) ===
DROP TABLE product_demo;
CREATE TABLE product_demo (
  product_id    NUMBER(5)     PRIMARY KEY,
  product_name  VARCHAR2(30)  NOT NULL,
  unit_price    NUMBER(8,2)   CHECK (unit_price > 0),
  stock_qty     NUMBER(5)     DEFAULT 0
);
INSERT INTO product_demo VALUES (101, 'Basmati Rice 5kg',  620, 40);
INSERT INTO product_demo VALUES (102, 'Sunflower Oil 1L',  150, 25);
INSERT INTO product_demo VALUES (103, 'Tea 250g',          110, 60);
INSERT INTO product_demo VALUES (104, 'Notebook A4',        45, 15);
COMMIT;

PROMPT === 3. DESCRIBE and the table list ===
DESCRIBE product_demo
SELECT * FROM tab;

PROMPT === 4. SET and SHOW ===
SET LINESIZE 120
SET PAGESIZE 30
SHOW LINESIZE
SHOW PAGESIZE

PROMPT === 5. COLUMN ... FORMAT ===
COLUMN product_name FORMAT A20 HEADING 'Product'
COLUMN unit_price   FORMAT 9,999.99 HEADING 'Price (Rs)'
SELECT * FROM product_demo;

PROMPT === 6. Buffer commands: LIST, CHANGE, RUN, /, SAVE, GET, START ===
SELECT product_name, unit_price
FROM   product_demo
WHERE  unit_price > 100
/
LIST
LIST 3
CHANGE /100/200/
LIST
RUN
/
SAVE price_query.sql REPLACE
GET price_query.sql
START price_query.sql
@price_query.sql

PROMPT === 7. Errors on purpose ===
SELECT * FROM nosuchtable;
SELECT product_nam FROM product_demo;
SELEC * FROM product_demo;
INSERT INTO product_demo VALUES (101, 'Duplicate Key', 10, 1);
INSERT INTO product_demo VALUES (105, 'Bad Price', 0, 1);

PROMPT === 8. Help (works only if the SQL*Plus help tables are installed) ===
HELP INDEX
HELP SELECT

PROMPT === 9. Editor variable ===
DEFINE _EDITOR
COLUMN product_name CLEAR
COLUMN unit_price   CLEAR

SPOOL OFF
REM  The spool file week6.lst is now closed. Check that it is not empty.

REM --------------------------------------------------------------------
REM  Type these yourself (they need the keyboard / a window) and take a
REM  screenshot of each:
REM    CLEAR SCREEN
REM    DEFINE _EDITOR = notepad
REM    EDIT price_query.sql            (edit, save, close the editor, then type /)
REM    HELP INDEX
REM    HELP SELECT
REM --------------------------------------------------------------------
