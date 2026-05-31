# Sales Performance & Pipeline Analytics Case Study (SQL)

## 📊 Project Overview

This project is a SQL-based business intelligence case study focused on analysing sales performance, revenue generation, and pipeline health using a Salesforce-style dataset.

The goal was to simulate a real-world BI request from a Sales leadership team and deliver insights that support decision-making for both historical performance (Q1) and future pipeline outlook (Q2).

The analysis includes:
- Data cleaning and validation
- KPI definition and calculation
- Revenue and churn analysis
- Sales performance breakdown by team and owner
- Pipeline forecasting using weighted probabilities

---

## 🎯 Business Objective

The analysis was designed to answer the following key business questions:

### Q1 Performance Analysis
- What is the total Gross Delta ARR, Churn, and Net Delta ARR?
- How does Net Delta ARR break down by team?
- Which deal types contribute most to revenue?
- What is the win rate by team?
- Who are the top-performing sales owners?
- What is the contribution of top owners within each team?

### Pipeline Outlook
- What is the total open pipeline by deal stage?
- What is the weighted pipeline forecast by quarter?

---

## 🧹 Data Cleaning & Preparation

Before analysis, the dataset was cleaned and validated to ensure accuracy:

- Removed duplicate records using `ROW_NUMBER() OVER (PARTITION BY ...)`
- Handled missing values in key fields (close_date, opp_stage, delta_arr_usd_opp)
- Standardised categorical fields using `TRIM()` and `UPPER()`
- Validated numeric ranges (probability, ARR values)
- Ensured consistent deal status classification

---

## 📐 Key Metrics Defined

### Gross Delta ARR
Total positive ARR generated from successful deals (Closed Won).

### Churn
ARR lost from renewal deals marked as Closed Lost.

### Net Delta ARR
Overall change in ARR:
> Gross Delta ARR + Churn

### Win Rate
> Closed Won deals ÷ Total Closed deals

### Open Pipeline
All deals not yet closed (excluding Closed Won and Closed Lost).

### Weighted Pipeline
Pipeline adjusted by probability:
> ARR × Probability (%)

---

## 🛠️ Tools & Technologies

- SQL (BigQuery syntax)
- Data cleaning & transformation
- Window functions
- Common Table Expressions (CTEs)
- Aggregation & KPI calculations

---

## 📊 Analysis Highlights

- Built end-to-end KPI reporting logic for sales performance
- Identified revenue contribution by team and deal type
- Measured sales effectiveness using win rate analysis
- Evaluated top-performing sales owners and their contribution to team revenue
- Created forward-looking pipeline forecasts using probability-weighted ARR

---

## 🧠 Key SQL Techniques Used

- `CTEs (WITH clauses)`
- `ROW_NUMBER() OVER (PARTITION BY ...)`
- `CASE WHEN` conditional aggregation
- `SAFE_DIVIDE` for safe calculations
- `GROUP BY` aggregations
- Date filtering for quarterly analysis
- String standardisation (`TRIM`, `UPPER`)

---

## 📈 Outcome

This project demonstrates the ability to:
- Translate raw data into business KPIs
- Build structured analytical logic using SQL
- Perform data cleaning and validation
- Deliver insights aligned with executive-level decision making
- Work with sales and revenue data in a business context

---
