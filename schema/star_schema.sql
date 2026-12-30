-- Star-Schema DDL for Banking Fraud, AML Compliance & Alert Operations

CREATE TABLE dim_date (
    date DATE PRIMARY KEY,
    year_month VARCHAR(7) NOT NULL,
    year INT NOT NULL,
    month_num INT NOT NULL,
    quarter VARCHAR(6) NOT NULL
);

CREATE TABLE dim_customers (
    customer_id VARCHAR(20) PRIMARY KEY,
    customer_segment VARCHAR(20) NOT NULL, -- Corporate, SME, Retail, Premium
    kyc_risk_tier VARCHAR(10) NOT NULL     -- High, Medium, Low
);

CREATE TABLE dim_branch (
    branch_location VARCHAR(50) PRIMARY KEY,
    branch_id VARCHAR(15) NOT NULL,
    region VARCHAR(30) NOT NULL
);

CREATE TABLE dim_analysts (
    analyst_id VARCHAR(10) PRIMARY KEY,
    analyst_name VARCHAR(50) NOT NULL,
    team VARCHAR(30) NOT NULL
);

CREATE TABLE fact_transactions (
    transaction_id VARCHAR(20) PRIMARY KEY,
    transaction_date DATE NOT NULL REFERENCES dim_date(date),
    customer_id VARCHAR(20) NOT NULL REFERENCES dim_customers(customer_id),
    branch_location VARCHAR(50) NOT NULL REFERENCES dim_branch(branch_location),
    channel VARCHAR(30) NOT NULL,
    amount_usd DECIMAL(18,2) NOT NULL,
    is_fraud TINYINT NOT NULL,
    fraud_type VARCHAR(40),
    gross_fraud_exposure_usd DECIMAL(18,2) NOT NULL DEFAULT 0,
    amount_recovered_usd DECIMAL(18,2) NOT NULL DEFAULT 0,
    is_sim_swap TINYINT NOT NULL DEFAULT 0,
    is_new_device TINYINT NOT NULL DEFAULT 0,
    is_new_beneficiary TINYINT NOT NULL DEFAULT 0,
    is_cash_withdrawal TINYINT NOT NULL DEFAULT 0,
    is_ctr_reportable TINYINT NOT NULL DEFAULT 0,
    is_ctr_submitted TINYINT NOT NULL DEFAULT 0,
    is_str_filed TINYINT NOT NULL DEFAULT 0,
    str_48h_sla_met TINYINT NOT NULL DEFAULT 0,
    is_structuring_suspect TINYINT NOT NULL DEFAULT 0,
    is_sanctions_hit TINYINT NOT NULL DEFAULT 0,
    is_pep_high_risk TINYINT NOT NULL DEFAULT 0
);

CREATE TABLE fact_alerts (
    alert_id VARCHAR(20) PRIMARY KEY,
    transaction_id VARCHAR(20) NOT NULL REFERENCES fact_transactions(transaction_id),
    analyst_id VARCHAR(10) NOT NULL REFERENCES dim_analysts(analyst_id),
    rule_triggered VARCHAR(40) NOT NULL,
    alert_source VARCHAR(30) NOT NULL,
    alert_status VARCHAR(30) NOT NULL,
    alert_txn_volume_usd DECIMAL(18,2) NOT NULL,
    resolution_time_mins DECIMAL(10,2) NOT NULL,
    alert_sla_met TINYINT NOT NULL DEFAULT 0
);
