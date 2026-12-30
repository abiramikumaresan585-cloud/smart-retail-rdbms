REM ====================================================================
REM  Smart Retail Management System - Week 7
REM  drop_tables.sql : removes every project table and sequence
REM
REM  Tables are dropped in the REVERSE order of creation: a parent table
REM  cannot be dropped while a child table still refers to it (ORA-02449).
REM  Dropping a table also drops its indexes, constraints and triggers.
REM  Oracle9i has no recycle bin: a dropped table cannot be recovered.
REM
REM  Run:    SQL> @drop_tables.sql        Output: week7_drop.lst
REM ====================================================================
SET ECHO ON
SET FEEDBACK ON
SET VERIFY OFF
SPOOL week7_drop.lst

DROP TABLE audit_log;
DROP TABLE payment;
DROP TABLE order_item;
DROP TABLE sales_order;
DROP TABLE purchase;
DROP TABLE product;
DROP TABLE supplier_phone;
DROP TABLE supplier;
DROP TABLE category;
DROP TABLE employee;
DROP TABLE customer;
DROP TABLE person;
DROP TABLE postal_area;

DROP SEQUENCE seq_audit;
DROP SEQUENCE seq_payment;
DROP SEQUENCE seq_order;
DROP SEQUENCE seq_purchase;
DROP SEQUENCE seq_product;
DROP SEQUENCE seq_supplier;
DROP SEQUENCE seq_category;
DROP SEQUENCE seq_person;

SELECT table_name FROM user_tables ORDER BY table_name;

SPOOL OFF
