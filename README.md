# Power BI Fraud, AML Compliance & Alert Operations Dashboard

Interactive 3-page Power BI Executive, Regulatory, and Operations monitoring suite covering **$611.66M** in total transaction volume, **$43.56M** in gross fraud exposure (**33.25% recovery rate**), **27,750** triaged alerts, and **91.12% 48h STR SLA compliance**.

---

## Dashboard Pages & Screenshots

| Page | Focus Area | Key Metrics Highlighted | Screenshot |
| :--- | :--- | :--- | :---: |
| **1. Executive Fraud & Financial Impact** | Transaction exposure, recovery & behavioural fraud drivers | `$611.66M` volume, `$43.56M` gross fraud, `$14.48M` recovered (`33.25%`), `$29.08M` net loss, `1.20%` fraud rate | `screenshots/01_executive_fraud_impact.png` |
| **2. AML Compliance & Regulatory Reporting** | CTR/STR filings, 48h SLA gauge, structuring, PEP & sanctions | `2,061` CTR reportable txns, `9K` STRs filed, `91.12%` 48h SLA (vs `90%` target), `2,836` structuring, `216` sanctions hits, `11K` PEP txns | `screenshots/02_aml_compliance_reporting.png` |
| **3. Alert Operations, Analyst SLA & Recovery Funnel** | Rule precision, triage efficiency & analyst workload | `27,750` alerts, `48.78%` precision, `41.45%` FPR, `622.97 min` avg resolution, `56.85%` alert SLA | `screenshots/03_alert_operations_sla.png` |

*(Save screenshots of your 3 Power BI report pages inside `powerbi/screenshots/` using the filenames above so they render directly on GitHub.)*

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

### Active Relationships (Single-Direction `1:*`)

| From Table (One Side) | To Table (Many Side) | Join Key | Cardinality | Cross-Filter |
| :--- | :--- | :--- | :---: | :---: |
| `dim_date` | `fact_transactions` | `date` -> `transaction_date` | `1 : *` | Single |
| `dim_customers` | `fact_transactions` | `customer_id` -> `customer_id` | `1 : *` | Single |
| `dim_branch` (`dim_locations`) | `fact_transactions` | `branch_location` -> `branch_location` | `1 : *` | Single |
| `fact_transactions` | `fact_alerts` | `transaction_id` -> `transaction_id` | `1 : *` | Single |
| `dim_analysts` | `fact_alerts` | `analyst_id` -> `analyst_id` | `1 : *` | Single |

### Bridge to Python Pipeline `powerbi/*.csv` Exports

| Power BI Model Table / Column | Python Pipeline CSV (`powerbi/*.csv`) | Notes |
| :--- | :--- | :--- |
| `fact_transactions` | `powerbi/fact_transactions.csv` | Python export uses KES `amount`, `fraud_flag`, `fraud_typology`, `is_new_device` |
| `dim_customers` | `powerbi/dim_customers.csv` | Python export includes `customer_id`, `home_location`, `baseline_avg_amount` |
| `dim_branch` / `dim_locations` | `powerbi/dim_locations.csv` | Maps `location` <-> `location_name` and `region` |
| `dim_date` | `powerbi/dim_date.csv` | Maps `date`, `year`, `month` (`year_month`), `day_of_week` |
| `fact_alerts` | `charts/top_alerts_with_reason_codes.csv` | Scored ML alert queue (`score`, `reason_codes`, `fraud_flag`) |

---

## Ready-to-Paste DAX Measures

Create a dedicated `_Measures` table (`Enter Data` -> blank table `_Measures`) and paste these measures organized by report page.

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
    CALCULATE(
        COUNTROWS(fact_transactions),
        fact_transactions[is_fraud] = 1,
        fact_transactions[is_sim_swap] = 1
    )

    New Device Fraud Txns =
    CALCULATE(
        COUNTROWS(fact_transactions),
        fact_transactions[is_fraud] = 1,
        fact_transactions[is_new_device] = 1
    )

    New Beneficiary Fraud Txns =
    CALCULATE(
        COUNTROWS(fact_transactions),
        fact_transactions[is_fraud] = 1,
        fact_transactions[is_new_beneficiary] = 1
    )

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
        CALCULATE(
            COUNTROWS(fact_transactions),
            fact_transactions[is_str_filed] = 1,
            fact_transactions[str_48h_sla_met] = 1
        ),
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
        FILTER(
            fact_transactions,
            COUNTROWS(RELATEDTABLE(fact_alerts)) > 0
        )
    )

    Proactive Alerted Exposure (USD) =
    CALCULATE(
        [Gross Fraud Exposure (USD)],
        FILTER(
            fact_alerts,
            fact_alerts[alert_source] IN {"Rule Engine", "ML Model"}
        )
    )

    Confirmed Fraud Exposure (USD) =
    CALCULATE(
        [Gross Fraud Exposure (USD)],
        FILTER(
            fact_alerts,
            fact_alerts[alert_status] = "Confirmed Fraud"
        )
    )

    Alert Txn Volume (USD) =
    SUM(fact_alerts[alert_txn_volume_usd])

---

## Global Slicer Configuration

Sync these 5 slicers across all 3 pages (`View` -> `Sync slicers`):
- **Month:** `dim_date[year_month]`
- **Segment:** `dim_customers[customer_segment]`
- **KYC Tier:** `dim_customers[kyc_risk_tier]`
- **Channel:** `fact_transactions[channel]`
- **Branch:** `dim_branch[branch_location]`
