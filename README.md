# Banking Fraud, AML Compliance & Alert Operations — Power BI Suite

An interactive 3-page **Power BI executive, regulatory compliance, and fraud operations dashboard** monitoring **$611.66M** in banking transaction volume, **$43.56M** in gross fraud exposure (**33.25% recovery rate**), **27,750** triaged alerts, and **91.12% 48-hour STR SLA compliance**.

> **Note:** Built on synthetic banking, AML, and alert operations data for portfolio demonstration. No real customer PII or confidential bank records are included.

---

## Table of Contents

1. [Executive Summary](#executive-summary)
2. [Dashboard Showcase (3 Interactive Pages)](#dashboard-showcase-3-interactive-pages)
   - [Page 1: Executive Fraud & Financial Impact](#page-1-executive-fraud--financial-impact)
   - [Page 2: AML Compliance & Regulatory Reporting (CTR / STR / PEP / Sanctions)](#page-2-aml-compliance--regulatory-reporting-ctr--str--pep--sanctions)
   - [Page 3: Alert Operations, Analyst SLA & Recovery Funnel](#page-3-alert-operations-analyst-sla--recovery-funnel)
3. [Star-Schema Data Model & Relationships](#star-schema-data-model--relationships)
4. [Ready-to-Paste DAX Measures](#ready-to-paste-dax-measures)
5. [Repository Structure](#repository-structure)
6. [How to Use](#how-to-use)
7. [Related Repository & Author](#related-repository--author)

---

## Executive Summary

| Domain | Headline KPIs |
| :--- | :--- |
| **Financial Fraud Impact** | **$611.66M** total volume \| **$43.56M** gross exposure \| **$14.48M** recovered (**33.25%**) \| **$29.08M** net loss \| **1.20%** fraud rate |
| **Behavioural Drivers** | **8K** New Beneficiary fraud txns \| **6K** New Device fraud txns \| **3K** SIM-Swap fraud txns |
| **AML & Regulatory Reporting** | **2,061** CTR reportable txns \| **9K** STRs filed \| **91.12%** 48h STR SLA (above **90%** target) \| **2,836** structuring \| **216** sanctions hits \| **11K** PEP high-risk txns |
| **Alert Operations & Triage** | **27,750** total alerts \| **48.78%** precision \| **41.45%** false-positive rate \| **622.97 min** avg resolution \| **56.85%** alert SLA |

---

## Dashboard Showcase (3 Interactive Pages)

### Page 1: Executive Fraud & Financial Impact
Tracks monthly gross fraud exposure vs. recoveries, behavioural triggers (SIM-swap, new device, new beneficiary), fraud typologies (*Account Takeover*, *SIM Swap Takeover*, *Social Engineering*, *Insider Teller Fraud*), and exposure across customer segments (*Corporate*, *SME*, *Retail*, *Premium*), KYC tiers (*High*, *Medium*, *Low*), and channels (*Mobile Banking*, *Online Banking*, *Branch*, *ATM*).

![Executive Fraud & Financial Impact Dashboard](screenshots/01_executive_fraud_impact.png)

### Page 2: AML Compliance & Regulatory Reporting (CTR / STR / PEP / Sanctions)
Monitors monthly CTR & STR submissions against a **90.00% 48-hour SLA target** (**91.12% achieved**), cash & structuring activity across Kenyan branches (*Nairobi City*, *Mombasa*, *Kiambu*, *Nakuru*, *Uasin Gishu*), segment-level PEP/Structuring/Sanctions exposure, and an analyst-level **AML & Regulatory Alert Audit Queue**.

![AML Compliance & Regulatory Reporting Dashboard](screenshots/02_aml_compliance_reporting.png)

### Page 3: Alert Operations, Analyst SLA & Recovery Funnel
Measures end-to-end financial conversion from **$43.56M gross exposure** down to **$38.11M confirmed fraud** and **$14.48M recovered (33.2%)**, compares false-positive load across detection rules (*Velocity / Behaviour*, *Unusual Amount*, *New Device*, *New Beneficiary*, *Structuring Pattern*, *Recent SIM Swap*, *CTR Threshold*) and alert sources (*Rule Engine*, *ML Model*, *Customer Complaint*, *Staff Referral*), and tracks per-analyst SLA workload (`AN01`–`AN69`).

![Alert Operations, Analyst SLA & Recovery Funnel Dashboard](screenshots/03_alert_operations_sla.png)

---

## Star-Schema Data Model & Relationships

### Entity-Relationship Diagram

    +---------------------+         +---------------------+         +---------------------+
    |     dim_date        |         |   dim_customers     |         |    dim_branch       |
    +---------------------+         +---------------------+         +---------------------+
    | PK date             |         | PK customer_id      |         | PK branch_id        |
    |    year_month       |         |    customer_segment |         |    branch_location  |
    |    year             |         |    kyc_risk_tier    |         |    region           |
    +----------+----------+         +----------+----------+         +----------+----------+
               | 1                             | 1                             | 1
               |                               |                               |
               | *                             | *                             | *
    +----------+-------------------------------+-------------------------------+----------+
    |                                 fact_transactions                                   |
    +-------------------------------------------------------------------------------------+
    | PK transaction_id | FK date | FK customer_id | FK branch_id | channel | amount_usd  |
    | is_fraud | fraud_type | gross_fraud_exposure_usd | amount_recovered_usd             |
    | is_sim_swap | is_new_device | is_new_beneficiary | is_cash_withdrawal               |
    | is_ctr_reportable | is_ctr_submitted | is_str_filed | str_48h_sla_met              |
    | is_structuring_suspect | is_sanctions_hit | is_pep_high_risk                        |
    +------------------------------------------+------------------------------------------+
                                               | 1
                                               |
                                               | *
    +------------------------------------------+------------------------------------------+
    |                                    fact_alerts                                      |
    +-------------------------------------------------------------------------------------+
    | PK alert_id | FK transaction_id | FK analyst_id | rule_triggered | alert_source     |
    | alert_status | alert_txn_volume_usd | resolution_time_mins | alert_sla_met          |
    +------------------------------------------+------------------------------------------+
                                               | *
                                               |
                                               | 1
                                    +----------+----------+
                                    |    dim_analysts     |
                                    +---------------------+
                                    | PK analyst_id       |
                                    |    analyst_name     |
                                    +---------------------+

### Active Relationships (`1:*` Single-Direction)

| From Table (One Side) | To Table (Many Side) | Join Key | Cardinality | Cross-Filter |
| :--- | :--- | :--- | :---: | :---: |
| `dim_date` | `fact_transactions` | `date` -> `transaction_date` | `1 : *` | Single |
| `dim_customers` | `fact_transactions` | `customer_id` -> `customer_id` | `1 : *` | Single |
| `dim_branch` | `fact_transactions` | `branch_location` -> `branch_location` | `1 : *` | Single |
| `fact_transactions` | `fact_alerts` | `transaction_id` -> `transaction_id` | `1 : *` | Single |
| `dim_analysts` | `fact_alerts` | `analyst_id` -> `analyst_id` | `1 : *` | Single |

### Synced Global Slicers (All 3 Pages)
- **Month:** `dim_date[year_month]`
- **Segment:** `dim_customers[customer_segment]`
- **KYC Tier:** `dim_customers[kyc_risk_tier]`
- **Channel:** `fact_transactions[channel]`
- **Branch:** `dim_branch[branch_location]`

---

## Ready-to-Paste DAX Measures

### Page 1: Executive Fraud & Financial Impact

    Total Volume (USD) =
    SUM(fact_transactions[amount_usd])

    Total Transactions =
    COUNTROWS(fact_transactions)

    Confirmed Fraud Txns =
    CALCULATE(COUNTROWS(fact_transactions), fact_transactions[is_fraud] = 1)

    Fraud Rate % =
    DIVIDE([Confirmed Fraud Txns], [Total Transactions], 0)

    Gross Fraud Exposure (USD) =
    SUM(fact_transactions[gross_fraud_exposure_usd])

    Fraud Exposure % =
    DIVIDE([Gross Fraud Exposure (USD)], [Total Volume (USD)], 0)

    Amount Recovered (USD) =
    SUM(fact_transactions[amount_recovered_usd])

    Net Fraud Loss (USD) =
    [Gross Fraud Exposure (USD)] - [Amount Recovered (USD)]

    Recovery Rate % =
    DIVIDE([Amount Recovered (USD)], [Gross Fraud Exposure (USD)], 0)

    SIM-Swap Fraud Txns =
    CALCULATE(COUNTROWS(fact_transactions), fact_transactions[is_fraud] = 1, fact_transactions[is_sim_swap] = 1)

    New Device Fraud Txns =
    CALCULATE(COUNTROWS(fact_transactions), fact_transactions[is_fraud] = 1, fact_transactions[is_new_device] = 1)

    New Beneficiary Fraud Txns =
    CALCULATE(COUNTROWS(fact_transactions), fact_transactions[is_fraud] = 1, fact_transactions[is_new_beneficiary] = 1)

### Page 2: AML Compliance & Regulatory Reporting

    Cash Withdrawal Txns =
    CALCULATE(COUNTROWS(fact_transactions), fact_transactions[is_cash_withdrawal] = 1)

    CTR Reportable Txns =
    CALCULATE(COUNTROWS(fact_transactions), fact_transactions[is_ctr_reportable] = 1)

    CTR Submitted Count =
    CALCULATE(COUNTROWS(fact_transactions), fact_transactions[is_ctr_submitted] = 1)

    STR Filed Count =
    CALCULATE(COUNTROWS(fact_transactions), fact_transactions[is_str_filed] = 1)

    STR 48h SLA Compliance % =
    DIVIDE(
        CALCULATE(COUNTROWS(fact_transactions), fact_transactions[is_str_filed] = 1, fact_transactions[str_48h_sla_met] = 1),
        [STR Filed Count],
        0
    )

    STR 48h SLA Target =
    0.90

    Structuring Suspect Txns =
    CALCULATE(COUNTROWS(fact_transactions), fact_transactions[is_structuring_suspect] = 1)

    Sanctions Hit Txns =
    CALCULATE(COUNTROWS(fact_transactions), fact_transactions[is_sanctions_hit] = 1)

    PEP High-Risk Txns =
    CALCULATE(COUNTROWS(fact_transactions), fact_transactions[is_pep_high_risk] = 1)

### Page 3: Alert Operations, Analyst SLA & Recovery Funnel

    Total Alerts =
    COUNTROWS(fact_alerts)

    Confirmed Fraud Alerts =
    CALCULATE(COUNTROWS(fact_alerts), fact_alerts[alert_status] = "Confirmed Fraud")

    False Positives =
    CALCULATE(COUNTROWS(fact_alerts), fact_alerts[alert_status] = "False Positive")

    Alert Precision % =
    DIVIDE([Confirmed Fraud Alerts], [Total Alerts], 0)

    False Positive Rate % =
    DIVIDE([False Positives], [Total Alerts], 0)

    Avg Resolution Time (Mins) =
    AVERAGE(fact_alerts[resolution_time_mins])

    Alert SLA Compliance % =
    DIVIDE(
        CALCULATE(COUNTROWS(fact_alerts), fact_alerts[alert_sla_met] = 1),
        [Total Alerts],
        0
    )

    Alerted Fraud Exposure (USD) =
    CALCULATE(
        [Gross Fraud Exposure (USD)],
        FILTER(fact_transactions, COUNTROWS(RELATEDTABLE(fact_alerts)) > 0)
    )

    Proactive Alerted Exposure (USD) =
    CALCULATE(
        [Gross Fraud Exposure (USD)],
        FILTER(fact_alerts, fact_alerts[alert_source] IN {"Rule Engine", "ML Model"})
    )

    Confirmed Fraud Exposure (USD) =
    CALCULATE(
        [Gross Fraud Exposure (USD)],
        FILTER(fact_alerts, fact_alerts[alert_status] = "Confirmed Fraud")
    )

    Alert Txn Volume (USD) =
    SUM(fact_alerts[alert_txn_volume_usd])

---

## Repository Structure

    ├── screenshots/
    │   ├── 01_executive_fraud_impact.png
    │   ├── 02_aml_compliance_reporting.png
    │   └── 03_alert_operations_sla.png
    ├── powerbi/
    │   └── fraud_aml_monitoring.pbix          # Power BI Desktop workbook (or .pbip project folder)
    ├── data/                                  # Star schema CSV tables used by Power BI
    └── README.md

---

## How to Use

1. Clone or download this repository.
2. Open `powerbi/fraud_aml_monitoring.pbix` in **Power BI Desktop**.
3. If prompted for data sources, update the folder path via **Transform data -> Data source settings** to point to your local `data/` directory and click **Refresh**.

---

## Related Repository & Author

- **Python ML & Statistical Monitoring Pipeline:** [Fraud-Analytics-ML-Pipeline](https://github.com/samue-prog/Fraud-Analytics-ML-Pipeline)
- **Author:** Moturi Samwel Mauti, CFE | Financial Crime & Fraud Analytics Specialist | Nairobi, Kenya
