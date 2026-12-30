REM ====================================================================
REM  Smart Retail Management System - Week 6, Part B (1 of 2)
REM  Transactions: COMMIT, ROLLBACK, SAVEPOINT, a sale as one unit of work
REM
REM  Run as your normal user:   SQL> @week6_partB_transactions.sql
REM  Output file: week6_transactions.lst
REM ====================================================================
SET ECHO ON
SET FEEDBACK ON
SET VERIFY OFF
SET LINESIZE 120
SET PAGESIZE 30
SPOOL week6_transactions.lst

PROMPT === Setup (ORA-00942 on the first DROP is expected) ===
DROP TABLE payment_demo;
DROP TABLE stock_demo;
CREATE TABLE stock_demo (
  product_id    NUMBER(5)     PRIMARY KEY,
  product_name  VARCHAR2(30)  NOT NULL,
  stock_qty     NUMBER(5)     CHECK (stock_qty >= 0)
);
CREATE TABLE payment_demo (
  payment_id    NUMBER(6)     PRIMARY KEY,
  order_ref     VARCHAR2(10)  NOT NULL,
  amount        NUMBER(8,2)   CHECK (amount > 0),
  payment_mode  VARCHAR2(10)  CHECK (payment_mode IN ('CASH','CARD','UPI'))
);
INSERT INTO stock_demo VALUES (101, 'Basmati Rice 5kg', 40);
INSERT INTO stock_demo VALUES (102, 'Sunflower Oil 1L', 25);
INSERT INTO stock_demo VALUES (103, 'Tea 250g',         60);
COMMIT;
SHOW AUTOCOMMIT
SELECT * FROM stock_demo;

PROMPT === Demo 1: COMMIT makes a change permanent ===
UPDATE stock_demo SET stock_qty = stock_qty - 2 WHERE product_id = 101;
SELECT * FROM stock_demo;
COMMIT;

PROMPT === Demo 2: ROLLBACK undoes everything since the last COMMIT ===
UPDATE stock_demo SET stock_qty = 0;
SELECT * FROM stock_demo;
ROLLBACK;
SELECT * FROM stock_demo;

PROMPT === Demo 3: SAVEPOINT and partial rollback ===
UPDATE stock_demo SET stock_qty = stock_qty - 5 WHERE product_id = 102;
SAVEPOINT after_oil;
UPDATE stock_demo SET stock_qty = stock_qty - 10 WHERE product_id = 103;
SAVEPOINT after_tea;
DELETE FROM stock_demo WHERE product_id = 101;
SELECT * FROM stock_demo;
ROLLBACK TO SAVEPOINT after_tea;
SELECT * FROM stock_demo;
ROLLBACK TO SAVEPOINT after_oil;
SELECT * FROM stock_demo;
COMMIT;

PROMPT === Demo 4a: a sale succeeds - stock and payment saved together ===
UPDATE stock_demo SET stock_qty = stock_qty - 2 WHERE product_id = 101;
INSERT INTO payment_demo VALUES (1, 'ORD-1001', 1240, 'UPI');
COMMIT;
SELECT * FROM stock_demo;
SELECT * FROM payment_demo;

PROMPT === Demo 4b: the payment fails, so the stock change is rolled back too ===
UPDATE stock_demo SET stock_qty = stock_qty - 3 WHERE product_id = 101;
INSERT INTO payment_demo VALUES (1, 'ORD-1002', 1860, 'CASH');
PROMPT The INSERT failed with ORA-00001 (duplicate payment_id). Undo the whole sale:
ROLLBACK;
SELECT * FROM stock_demo;
SELECT * FROM payment_demo;

PROMPT === Demo 5: DDL commits automatically ===
UPDATE stock_demo SET stock_qty = stock_qty - 1 WHERE product_id = 103;
CREATE TABLE tmp_x (a NUMBER);
ROLLBACK;
PROMPT The ROLLBACK cannot undo the update, because CREATE TABLE committed it:
SELECT * FROM stock_demo;
DROP TABLE tmp_x;

SPOOL OFF

REM --------------------------------------------------------------------
REM  OPTIONAL two-window isolation demo (open two SQL*Plus windows, same user):
REM    Window 1:  UPDATE stock_demo SET stock_qty = 1 WHERE product_id = 102;   (no COMMIT)
REM    Window 2:  SELECT * FROM stock_demo;          shows the OLD value (no dirty read)
REM    Window 2:  UPDATE stock_demo SET stock_qty = 2 WHERE product_id = 102;   waits (row lock)
REM    Window 1:  COMMIT;                            Window 2's update now completes
REM    Window 2:  COMMIT;
REM  Cleanup when finished:  DROP TABLE payment_demo;  DROP TABLE stock_demo;
REM --------------------------------------------------------------------
