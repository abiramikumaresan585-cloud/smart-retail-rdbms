REM ====================================================================
REM  Smart Retail Management System - Week 7
REM  create_tables.sql : tables, constraints, indexes, sequences (Oracle9i)
REM
REM  Run:    SQL> @create_tables.sql
REM  Output: week7_create.lst  (spool file to submit)
REM  Order:  parent tables first, so every foreign key finds its parent.
REM  Undo:   @drop_tables.sql
REM ====================================================================
SET ECHO ON
SET FEEDBACK ON
SET VERIFY OFF
SET LINESIZE 120
SET PAGESIZE 60
SPOOL week7_create.lst

REM ------------------------------------------------------------------
REM  1. POSTAL_AREA : pincode determines city (3NF fix from Week 5)
REM ------------------------------------------------------------------
CREATE TABLE postal_area (
  pincode   CHAR(6)
            CONSTRAINT pk_postal_area PRIMARY KEY
            CONSTRAINT ck_postal_pincode CHECK (TRANSLATE(pincode, 'x0123456789', 'x') IS NULL),
  city      VARCHAR2(40)
            CONSTRAINT nn_postal_city NOT NULL
);

REM ------------------------------------------------------------------
REM  2. PERSON : super-class of CUSTOMER and EMPLOYEE (ISA)
REM ------------------------------------------------------------------
CREATE TABLE person (
  person_id NUMBER(8)
            CONSTRAINT pk_person PRIMARY KEY,
  name      VARCHAR2(60)
            CONSTRAINT nn_person_name NOT NULL,
  phone     VARCHAR2(15)
            CONSTRAINT nn_person_phone NOT NULL
            CONSTRAINT uq_person_phone UNIQUE,
  email     VARCHAR2(80)
            CONSTRAINT ck_person_email CHECK (email LIKE '%@%'),
  street    VARCHAR2(80),
  pincode   CHAR(6)
            CONSTRAINT fk_person_postal REFERENCES postal_area (pincode)
);

REM ------------------------------------------------------------------
REM  3. CUSTOMER and 4. EMPLOYEE : children of PERSON (same key value)
REM ------------------------------------------------------------------
CREATE TABLE customer (
  customer_id       NUMBER(8)
                    CONSTRAINT pk_customer PRIMARY KEY
                    CONSTRAINT fk_customer_person REFERENCES person (person_id),
  registration_date DATE DEFAULT SYSDATE
                    CONSTRAINT nn_customer_regdate NOT NULL
);

CREATE TABLE employee (
  employee_id NUMBER(8)
              CONSTRAINT pk_employee PRIMARY KEY
              CONSTRAINT fk_employee_person REFERENCES person (person_id),
  role        VARCHAR2(12)
              CONSTRAINT nn_employee_role NOT NULL
              CONSTRAINT ck_employee_role CHECK (role IN ('CASHIER', 'STOCK_CLERK', 'MANAGER')),
  hire_date   DATE
              CONSTRAINT nn_employee_hiredate NOT NULL,
  salary      NUMBER(9,2)
              CONSTRAINT nn_employee_salary NOT NULL
              CONSTRAINT ck_employee_salary CHECK (salary > 0)
);

REM ------------------------------------------------------------------
REM  5. CATEGORY and 6. SUPPLIER (+ 7. SUPPLIER_PHONE, multivalued phone)
REM ------------------------------------------------------------------
CREATE TABLE category (
  category_id   NUMBER(4)
                CONSTRAINT pk_category PRIMARY KEY,
  category_name VARCHAR2(40)
                CONSTRAINT nn_category_name NOT NULL
                CONSTRAINT uq_category_name UNIQUE,
  description   VARCHAR2(200)
);

CREATE TABLE supplier (
  supplier_id    NUMBER(5)
                 CONSTRAINT pk_supplier PRIMARY KEY,
  supplier_name  VARCHAR2(60)
                 CONSTRAINT nn_supplier_name NOT NULL
                 CONSTRAINT uq_supplier_name UNIQUE,
  contact_person VARCHAR2(60),
  email          VARCHAR2(80)
                 CONSTRAINT ck_supplier_email CHECK (email LIKE '%@%'),
  address        VARCHAR2(150)
                 CONSTRAINT nn_supplier_address NOT NULL
);

CREATE TABLE supplier_phone (
  supplier_id NUMBER(5)
              CONSTRAINT nn_sphone_supplier NOT NULL
              CONSTRAINT fk_sphone_supplier REFERENCES supplier (supplier_id) ON DELETE CASCADE,
  phone       VARCHAR2(15)
              CONSTRAINT nn_sphone_phone NOT NULL,
  CONSTRAINT pk_supplier_phone PRIMARY KEY (supplier_id, phone)
);

REM ------------------------------------------------------------------
REM  8. PRODUCT
REM ------------------------------------------------------------------
CREATE TABLE product (
  product_id    NUMBER(6)
                CONSTRAINT pk_product PRIMARY KEY,
  sku           VARCHAR2(20)
                CONSTRAINT nn_product_sku NOT NULL
                CONSTRAINT uq_product_sku UNIQUE,
  product_name  VARCHAR2(60)
                CONSTRAINT nn_product_name NOT NULL,
  category_id   NUMBER(4)
                CONSTRAINT nn_product_category NOT NULL
                CONSTRAINT fk_product_category REFERENCES category (category_id),
  supplier_id   NUMBER(5)
                CONSTRAINT nn_product_supplier NOT NULL
                CONSTRAINT fk_product_supplier REFERENCES supplier (supplier_id),
  unit_price    NUMBER(8,2)
                CONSTRAINT nn_product_price NOT NULL
                CONSTRAINT ck_product_price CHECK (unit_price > 0),
  stock_qty     NUMBER(6) DEFAULT 0
                CONSTRAINT nn_product_stock NOT NULL
                CONSTRAINT ck_product_stock CHECK (stock_qty >= 0),
  reorder_level NUMBER(4) DEFAULT 10
                CONSTRAINT ck_product_reorder CHECK (reorder_level >= 0),
  status        VARCHAR2(10) DEFAULT 'ACTIVE'
                CONSTRAINT nn_product_status NOT NULL
                CONSTRAINT ck_product_status CHECK (status IN ('ACTIVE', 'INACTIVE'))
);

REM ------------------------------------------------------------------
REM  9. PURCHASE : goods received from a supplier (ternary relationship)
REM ------------------------------------------------------------------
CREATE TABLE purchase (
  purchase_id   NUMBER(8)
                CONSTRAINT pk_purchase PRIMARY KEY,
  supplier_id   NUMBER(5)
                CONSTRAINT nn_purchase_supplier NOT NULL
                CONSTRAINT fk_purchase_supplier REFERENCES supplier (supplier_id),
  product_id    NUMBER(6)
                CONSTRAINT nn_purchase_product NOT NULL
                CONSTRAINT fk_purchase_product REFERENCES product (product_id),
  employee_id   NUMBER(8)
                CONSTRAINT nn_purchase_employee NOT NULL
                CONSTRAINT fk_purchase_employee REFERENCES employee (employee_id),
  purchase_date DATE DEFAULT SYSDATE
                CONSTRAINT nn_purchase_date NOT NULL,
  qty_received  NUMBER(6)
                CONSTRAINT nn_purchase_qty NOT NULL
                CONSTRAINT ck_purchase_qty CHECK (qty_received > 0),
  cost_price    NUMBER(8,2)
                CONSTRAINT nn_purchase_cost NOT NULL
                CONSTRAINT ck_purchase_cost CHECK (cost_price > 0)
);

REM ------------------------------------------------------------------
REM  10. SALES_ORDER (customer_id may be NULL for a walk-in sale)
REM      total_amount is the controlled de-normalization from Week 5
REM ------------------------------------------------------------------
CREATE TABLE sales_order (
  order_id     NUMBER(8)
               CONSTRAINT pk_sales_order PRIMARY KEY,
  order_date   DATE DEFAULT SYSDATE
               CONSTRAINT nn_order_date NOT NULL,
  customer_id  NUMBER(8)
               CONSTRAINT fk_order_customer REFERENCES customer (customer_id),
  employee_id  NUMBER(8)
               CONSTRAINT nn_order_employee NOT NULL
               CONSTRAINT fk_order_employee REFERENCES employee (employee_id),
  discount_pct NUMBER(4,2) DEFAULT 0
               CONSTRAINT nn_order_discount NOT NULL
               CONSTRAINT ck_order_discount CHECK (discount_pct BETWEEN 0 AND 30),
  status       VARCHAR2(10) DEFAULT 'OPEN'
               CONSTRAINT nn_order_status NOT NULL
               CONSTRAINT ck_order_status CHECK (status IN ('OPEN', 'COMPLETED', 'CANCELLED')),
  total_amount NUMBER(12,2) DEFAULT 0
               CONSTRAINT nn_order_total NOT NULL
               CONSTRAINT ck_order_total CHECK (total_amount >= 0)
);

REM ------------------------------------------------------------------
REM  11. ORDER_ITEM : weak entity, deleted together with its order
REM ------------------------------------------------------------------
CREATE TABLE order_item (
  order_id   NUMBER(8)
             CONSTRAINT nn_item_order NOT NULL
             CONSTRAINT fk_item_order REFERENCES sales_order (order_id) ON DELETE CASCADE,
  item_no    NUMBER(3)
             CONSTRAINT nn_item_no NOT NULL,
  product_id NUMBER(6)
             CONSTRAINT nn_item_product NOT NULL
             CONSTRAINT fk_item_product REFERENCES product (product_id),
  quantity   NUMBER(4)
             CONSTRAINT nn_item_qty NOT NULL
             CONSTRAINT ck_item_qty CHECK (quantity > 0),
  unit_price NUMBER(8,2)
             CONSTRAINT nn_item_price NOT NULL
             CONSTRAINT ck_item_price CHECK (unit_price > 0),
  CONSTRAINT pk_order_item PRIMARY KEY (order_id, item_no),
  CONSTRAINT uq_item_order_product UNIQUE (order_id, product_id)
);

REM ------------------------------------------------------------------
REM  12. PAYMENT and 13. AUDIT_LOG
REM ------------------------------------------------------------------
CREATE TABLE payment (
  payment_id   NUMBER(8)
               CONSTRAINT pk_payment PRIMARY KEY,
  order_id     NUMBER(8)
               CONSTRAINT nn_payment_order NOT NULL
               CONSTRAINT fk_payment_order REFERENCES sales_order (order_id),
  payment_date DATE DEFAULT SYSDATE
               CONSTRAINT nn_payment_date NOT NULL,
  amount       NUMBER(10,2)
               CONSTRAINT nn_payment_amount NOT NULL
               CONSTRAINT ck_payment_amount CHECK (amount > 0),
  payment_mode VARCHAR2(5)
               CONSTRAINT nn_payment_mode NOT NULL
               CONSTRAINT ck_payment_mode CHECK (payment_mode IN ('CASH', 'CARD', 'UPI'))
);

CREATE TABLE audit_log (
  log_id      NUMBER(10)
              CONSTRAINT pk_audit_log PRIMARY KEY,
  table_name  VARCHAR2(30)
              CONSTRAINT nn_audit_table NOT NULL,
  operation   VARCHAR2(6)
              CONSTRAINT nn_audit_operation NOT NULL
              CONSTRAINT ck_audit_operation CHECK (operation IN ('INSERT', 'UPDATE', 'DELETE')),
  old_value   VARCHAR2(400),
  new_value   VARCHAR2(400),
  changed_by  VARCHAR2(30) DEFAULT USER
              CONSTRAINT nn_audit_by NOT NULL,
  changed_on  DATE DEFAULT SYSDATE
              CONSTRAINT nn_audit_on NOT NULL,
  purchase_id NUMBER(8)
              CONSTRAINT fk_audit_purchase REFERENCES purchase (purchase_id)
);

REM ------------------------------------------------------------------
REM  Indexes on foreign key columns (Oracle does not create these itself)
REM  They speed up joins and avoid locking the child table when a parent
REM  row is deleted.
REM ------------------------------------------------------------------
CREATE INDEX idx_person_pincode    ON person (pincode);
CREATE INDEX idx_product_category  ON product (category_id);
CREATE INDEX idx_product_supplier  ON product (supplier_id);
CREATE INDEX idx_purchase_supplier ON purchase (supplier_id);
CREATE INDEX idx_purchase_product  ON purchase (product_id);
CREATE INDEX idx_purchase_employee ON purchase (employee_id);
CREATE INDEX idx_order_customer    ON sales_order (customer_id);
CREATE INDEX idx_order_employee    ON sales_order (employee_id);
CREATE INDEX idx_order_date        ON sales_order (order_date);
CREATE INDEX idx_item_product      ON order_item (product_id);
CREATE INDEX idx_payment_order     ON payment (order_id);
CREATE INDEX idx_audit_purchase    ON audit_log (purchase_id);

REM ------------------------------------------------------------------
REM  Sequences (Oracle9i has no auto-increment column)
REM ------------------------------------------------------------------
CREATE SEQUENCE seq_person   START WITH 1    INCREMENT BY 1 NOCACHE NOCYCLE;
CREATE SEQUENCE seq_category START WITH 1    INCREMENT BY 1 NOCACHE NOCYCLE;
CREATE SEQUENCE seq_supplier START WITH 1    INCREMENT BY 1 NOCACHE NOCYCLE;
CREATE SEQUENCE seq_product  START WITH 1001 INCREMENT BY 1 NOCACHE NOCYCLE;
CREATE SEQUENCE seq_purchase START WITH 5001 INCREMENT BY 1 NOCACHE NOCYCLE;
CREATE SEQUENCE seq_order    START WITH 1001 INCREMENT BY 1 NOCACHE NOCYCLE;
CREATE SEQUENCE seq_payment  START WITH 9001 INCREMENT BY 1 NOCACHE NOCYCLE;
CREATE SEQUENCE seq_audit    START WITH 1    INCREMENT BY 1 NOCACHE NOCYCLE;

REM ------------------------------------------------------------------
REM  Table comments (stored in the data dictionary: USER_TAB_COMMENTS)
REM ------------------------------------------------------------------
COMMENT ON TABLE postal_area   IS 'Pincode to city lookup';
COMMENT ON TABLE person        IS 'Common data of customers and employees (ISA parent)';
COMMENT ON TABLE customer      IS 'Registered customers';
COMMENT ON TABLE employee      IS 'Cashiers, stock clerks and managers';
COMMENT ON TABLE category      IS 'Product categories';
COMMENT ON TABLE supplier      IS 'Suppliers of goods';
COMMENT ON TABLE supplier_phone IS 'Multiple phone numbers of a supplier';
COMMENT ON TABLE product       IS 'Products for sale with price and stock';
COMMENT ON TABLE purchase      IS 'Goods received from suppliers';
COMMENT ON TABLE sales_order   IS 'Customer bills (header)';
COMMENT ON TABLE order_item    IS 'Product lines of a bill';
COMMENT ON TABLE payment       IS 'Payments received against bills';
COMMENT ON TABLE audit_log     IS 'Trail of price and stock changes';

REM ------------------------------------------------------------------
REM  Check every table (one DESCRIBE each)
REM ------------------------------------------------------------------
DESCRIBE postal_area
DESCRIBE person
DESCRIBE customer
DESCRIBE employee
DESCRIBE category
DESCRIBE supplier
DESCRIBE supplier_phone
DESCRIBE product
DESCRIBE purchase
DESCRIBE sales_order
DESCRIBE order_item
DESCRIBE payment
DESCRIBE audit_log

SELECT COUNT(*) AS tables_created FROM user_tables;
SELECT sequence_name FROM user_sequences ORDER BY sequence_name;

SPOOL OFF
