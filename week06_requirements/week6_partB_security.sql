REM ====================================================================
REM  Smart Retail Management System - Week 6, Part B (2 of 2)
REM  Security demo: user, privileges, role, view, REVOKE
REM
REM  Prerequisite: week6_partA_environment.sql has created PRODUCT_DEMO
REM  in your schema. You also need a DBA account (for example SYSTEM) to
REM  create the user and the role. Ask your lab administrator for it.
REM
REM  Run as your normal user:   SQL> @week6_partB_security.sql
REM  Output file: week6_security.lst
REM ====================================================================
SET ECHO OFF
SET VERIFY OFF
SET FEEDBACK ON
SET LINESIZE 120
SET PAGESIZE 30

ACCEPT owner     PROMPT 'Your user name (owner of PRODUCT_DEMO): '
ACCEPT owner_pw  PROMPT 'Your password: ' HIDE
ACCEPT dba_user  PROMPT 'DBA user name (for example SYSTEM): '
ACCEPT dba_pw    PROMPT 'DBA password: ' HIDE

SPOOL week6_security.lst

PROMPT === Step 1 (as DBA): create the cashier user and a role ===
CONNECT &dba_user/&dba_pw
SET ECHO ON
SHOW USER
DROP USER cashier1 CASCADE;
DROP ROLE cashier_role;
CREATE USER cashier1 IDENTIFIED BY cash123;
GRANT CREATE SESSION TO cashier1;
CREATE ROLE cashier_role;
SET ECHO OFF

PROMPT === Step 2 (as owner): give the cashier SELECT only on PRODUCT_DEMO ===
CONNECT &owner/&owner_pw
SET ECHO ON
SHOW USER
GRANT SELECT ON product_demo TO cashier1;
SET ECHO OFF

PROMPT === Step 3 (as cashier1): SELECT works, INSERT/UPDATE/DELETE fail ===
CONNECT cashier1/cash123
SET ECHO ON
SHOW USER
SELECT * FROM &owner..product_demo;
INSERT INTO &owner..product_demo VALUES (999, 'Test Item', 10, 5);
UPDATE &owner..product_demo SET unit_price = 1 WHERE product_id = 101;
DELETE FROM &owner..product_demo WHERE product_id = 101;
SET ECHO OFF

PROMPT === Step 4 (as owner): a VIEW that hides the stock column, then REVOKE ===
CONNECT &owner/&owner_pw
SET ECHO ON
CREATE OR REPLACE VIEW product_public AS
  SELECT product_id, product_name, unit_price FROM product_demo;
GRANT SELECT ON product_public TO cashier1;
REVOKE SELECT ON product_demo FROM cashier1;
SET ECHO OFF

PROMPT === Step 5 (as cashier1): the table is now hidden, the view still works ===
CONNECT cashier1/cash123
SET ECHO ON
SELECT * FROM &owner..product_demo;
SELECT * FROM &owner..product_public;
SET ECHO OFF

PROMPT === Step 6 (as owner and DBA): grant through a role ===
CONNECT &owner/&owner_pw
SET ECHO ON
GRANT SELECT ON product_demo TO cashier_role;
SET ECHO OFF
CONNECT &dba_user/&dba_pw
SET ECHO ON
GRANT cashier_role TO cashier1;
SET ECHO OFF
CONNECT cashier1/cash123
SET ECHO ON
SELECT COUNT(*) FROM &owner..product_demo;
SET ECHO OFF

PROMPT === Cleanup (as DBA): remove the demo user and role ===
CONNECT &dba_user/&dba_pw
SET ECHO ON
DROP USER cashier1 CASCADE;
DROP ROLE cashier_role;
SET ECHO OFF
CONNECT &owner/&owner_pw
DROP VIEW product_public;

SPOOL OFF
