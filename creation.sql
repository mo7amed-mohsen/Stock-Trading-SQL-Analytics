CREATE DATABASE stock_system;
USE stock_system;
-------------------------------------------اسم الشركه وال id
CREATE TABLE Companies (
    company_id INT  PRIMARY KEY,
    company_name NVARCHAR(255) UNIQUE NOT NULL
);
-------------------------------------------نوع العمليه بيع شراء اذر
CREATE TABLE Transaction_Types (
    type_id INT  PRIMARY KEY,
    type_name NVARCHAR(50) UNIQUE
);

------------------------------------------- تاريخ العمليه ورقم الفاتورة بس في عمليات نفس رقم الفاتوره 
CREATE TABLE Transactions (
    transaction_id   INT PRIMARY KEY,
    transaction_date DATE,
    company_id       INT FOREIGN KEY REFERENCES Companies(company_id),
    type_id          INT FOREIGN KEY REFERENCES Transaction_Types(type_id),
    invoice_number   NVARCHAR(50)   -- بدون UNIQUE هنا
);
------------------------------------------- تفاصيل العمليه من بيعنا بقد اي واشترينا بقد اي 
CREATE TABLE Transaction_Details (
    detail_id        INT PRIMARY KEY,
    transaction_id   INT UNIQUE,
    shares           DECIMAL(18,2),
    price            DECIMAL(18,2),
    avg_price        DECIMAL(18,2),

    commission_rate  DECIMAL(5,4) DEFAULT 0.0020,

    total_value      AS (shares * price) PERSISTED,
    commission_value AS (shares * price * 0.0020) PERSISTED,
    net_amount       AS (shares * price * 0.9980) PERSISTED,

    FOREIGN KEY (transaction_id) REFERENCES Transactions(transaction_id)
);

-------------------------------------------ده دائن بقد اي ومدين بقد اي 
CREATE TABLE Accounting (
    accounting_id  INT PRIMARY KEY,
    transaction_id INT UNIQUE FOREIGN KEY REFERENCES Transactions(transaction_id),
    debit          DECIMAL(18,4),
    credit         DECIMAL(18,4),
    balance        DECIMAL(18,4),
    currency       NVARCHAR(10)
);

ALTER TABLE Transaction_Details
DROP COLUMN net_amount;

CREATE VIEW vw_Transaction_Net AS
SELECT 
    td.detail_id,
    td.transaction_id,
    t.company_id,
    t.type_id,
    td.shares,
    td.price,
    td.total_value,
    td.commission_value,

    CASE 
        WHEN t.type_id = 1 THEN td.total_value + td.commission_value -- Buy
        WHEN t.type_id = 2 THEN td.total_value - td.commission_value -- Sell
    END AS net_amount

FROM Transaction_Details td
JOIN Transactions t
    ON td.transaction_id = t.transaction_id;

