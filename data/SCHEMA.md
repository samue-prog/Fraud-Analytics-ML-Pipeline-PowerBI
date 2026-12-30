# Star-Schema Data Dictionary (`data/`)

This document defines the 6 star-schema CSV tables backing `powerbi/fraud_aml_monitoring.pbix`.

---

## 1. `dim_date.csv`
| Column | Type | Key | Example / Allowed Values |
| :--- | :--- | :---: | :--- |
| `date` | `DATE` | **PK** | `2025-07-01` |
| `year_month` | `VARCHAR(7)` | | `2025-07`, `2026-01` |
| `year` | `INT` | | `2025`, `2026` |
| `month_num` | `INT` | | `1`–`12` |
| `quarter` | `VARCHAR(6)` | | `2025Q3` |

## 2. `dim_customers.csv`
| Column | Type | Key | Example / Allowed Values |
| :--- | :--- | :---: | :--- |
| `customer_id` | `VARCHAR(20)` | **PK** | `CUST00001` |
| `customer_segment` | `VARCHAR(20)` | | `Corporate`, `SME`, `Retail`, `Premium` |
| `kyc_risk_tier` | `VARCHAR(10)` | | `High`, `Medium`, `Low` |

## 3. `dim_branch.csv`
| Column | Type | Key | Example / Allowed Values |
| :--- | :--- | :---: | :--- |
| `branch_id` | `VARCHAR(15)` | | `BR001` |
| `branch_location` | `VARCHAR(50)` | **PK** | `Nairobi City`, `Mombasa`, `Kiambu`, `Nakuru`, `Uasin Gishu` |
| `region` | `VARCHAR(30)` | | `Nairobi Metro`, `Coast`, `Central`, `Rift Valley` |

## 4. `dim_analysts.csv`
| Column | Type | Key | Example / Allowed Values |
| :--- | :--- | :---: | :--- |
| `analyst_id` | `VARCHAR(10)` | **PK** | `AN01`–`AN69` |
| `analyst_name` | `VARCHAR(50)` | | `Analyst 01` |
| `team` | `VARCHAR(30)` | | `Fraud Triage`, `AML / STR Compliance` |

## 5. `fact_transactions.csv`
| Column | Type | Key | Example / Allowed Values |
| :--- | :--- | :---: | :--- |
| `transaction_id` | `VARCHAR(20)` | **PK** | `TXN00000020` |
| `transaction_date` | `DATE` | **FK** | References `dim_date(date)` |
| `customer_id` | `VARCHAR(20)` | **FK** | References `dim_customers(customer_id)` |
| `branch_location` | `VARCHAR(50)` | **FK** | References `dim_branch(branch_location)` |
| `channel` | `VARCHAR(30)` | | `Mobile Banking`, `Online Banking`, `Branch`, `ATM` |
| `amount_usd` | `DECIMAL(18,2)` | | `6732.77` |
| `is_fraud` | `TINYINT` | | `0` or `1` |
| `fraud_type` | `VARCHAR(40)` | | `Account Takeover`, `SIM Swap Takeover`, `Social Engineering`, `Insider Teller Fraud`, `None` |
| `gross_fraud_exposure_usd` | `DECIMAL(18,2)` | | Fraud amount at risk (USD) |
| `amount_recovered_usd` | `DECIMAL(18,2)` | | Recovered fraud amount (USD) |
| `is_sim_swap` | `TINYINT` | | `0` or `1` |
| `is_new_device` | `TINYINT` | | `0` or `1` |
| `is_new_beneficiary` | `TINYINT` | | `0` or `1` |
| `is_cash_withdrawal` | `TINYINT` | | `0` or `1` |
| `is_ctr_reportable` | `TINYINT` | | `0` or `1` |
| `is_ctr_submitted` | `TINYINT` | | `0` or `1` |
| `is_str_filed` | `TINYINT` | | `0` or `1` |
| `str_48h_sla_met` | `TINYINT` | | `0` or `1` |
| `is_structuring_suspect` | `TINYINT` | | `0` or `1` |
| `is_sanctions_hit` | `TINYINT` | | `0` or `1` |
| `is_pep_high_risk` | `TINYINT` | | `0` or `1` |

## 6. `fact_alerts.csv`
| Column | Type | Key | Example / Allowed Values |
| :--- | :--- | :---: | :--- |
| `alert_id` | `VARCHAR(20)` | **PK** | `ALT0000001` |
| `transaction_id` | `VARCHAR(20)` | **FK** | References `fact_transactions(transaction_id)` |
| `analyst_id` | `VARCHAR(10)` | **FK** | References `dim_analysts(analyst_id)` |
| `rule_triggered` | `VARCHAR(40)` | | `Velocity / Behaviour`, `Unusual Amount`, `New Device`, `New Beneficiary`, `Structuring Pattern`, `Recent SIM Swap`, `CTR Threshold` |
| `alert_source` | `VARCHAR(30)` | | `Rule Engine`, `ML Model`, `Customer Complaint`, `Staff Referral` |
| `alert_status` | `VARCHAR(30)` | | `Confirmed Fraud`, `False Positive`, `Closed - CTR Only`, `Under Investigation` |
| `alert_txn_volume_usd` | `DECIMAL(18,2)` | | `6732.77` |
| `resolution_time_mins` | `DECIMAL(10,2)` | | `581.28` |
| `alert_sla_met` | `TINYINT` | | `0` or `1` |
