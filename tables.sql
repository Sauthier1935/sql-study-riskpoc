USE RiskPOC;
GO

-- Required SET options for computed columns (and filtered indexes / indexed views)
SET ANSI_NULLS ON;
SET ANSI_PADDING ON;
SET ANSI_WARNINGS ON;
SET ARITHABORT ON;
SET CONCAT_NULL_YIELDS_NULL ON;
SET QUOTED_IDENTIFIER ON;
SET NUMERIC_ROUNDABORT OFF;
GO

-- Clean creates
IF OBJECT_ID('dbo.credit_limits','U') IS NOT NULL DROP TABLE dbo.credit_limits;
IF OBJECT_ID('dbo.customers','U')     IS NOT NULL DROP TABLE dbo.customers;
IF OBJECT_ID('dbo.holidays','U')      IS NOT NULL DROP TABLE dbo.holidays;
IF OBJECT_ID('dbo.fx_rates','U')      IS NOT NULL DROP TABLE dbo.fx_rates;
IF OBJECT_ID('dbo.transactions','U')  IS NOT NULL DROP TABLE dbo.transactions;
GO

CREATE TABLE dbo.customers (
  customer_id  VARCHAR(8)    PRIMARY KEY,
  full_name    VARCHAR(100)  NOT NULL,
  segment      VARCHAR(20)   NOT NULL,
  signup_date  DATE          NOT NULL,
  country      VARCHAR(2)    NOT NULL
);
GO

CREATE TABLE dbo.credit_limits (
  customer_id   VARCHAR(8)     NOT NULL,
  total_limit   DECIMAL(18,2)  NOT NULL,
  cash_limit    DECIMAL(18,2)  NOT NULL,
  ref_date      DATE           NOT NULL,
  CONSTRAINT PK_credit_limits PRIMARY KEY (customer_id, ref_date),
  CONSTRAINT FK_credit_limits_customers
      FOREIGN KEY (customer_id) REFERENCES dbo.customers(customer_id)
);
GO

CREATE TABLE dbo.holidays (
  country VARCHAR(2)  NOT NULL,
  date_   DATE        NOT NULL,
  name    VARCHAR(80) NOT NULL,
  CONSTRAINT PK_holidays PRIMARY KEY (country, date_)
);
GO

CREATE TABLE dbo.fx_rates (
  date_     DATE        NOT NULL,
  currency  VARCHAR(3)  NOT NULL,
  gbp_rate  DECIMAL(18,6) NOT NULL,
  CONSTRAINT PK_fx_rates PRIMARY KEY (date_, currency)
);
GO

CREATE TABLE dbo.transactions (
  transaction_id VARCHAR(24)   PRIMARY KEY,
  customer_id    VARCHAR(8)    NOT NULL,
  ts             DATETIME2     NOT NULL,
  currency       VARCHAR(3)    NOT NULL,
  amount         DECIMAL(18,2) NOT NULL,
  mcc            VARCHAR(4)    NOT NULL,
  country        VARCHAR(2)    NOT NULL,
  channel        VARCHAR(20)   NOT NULL,
  ref_date       AS CAST(ts AS DATE) PERSISTED
);
GO
