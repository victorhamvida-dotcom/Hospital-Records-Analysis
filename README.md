# 🏥 Hospital Records Analysis

**Data Analyst Portfolio Project**  
**Author:** Hamzat Victor .C.A.  
**Date:** December 2026  
**Database:** `hospital_db` (SQL Server Express · SSMS)  
**Tooling:** SSMS 20+ · Power BI Desktop (DirectQuery) · T-SQL · DAX  
**Data Source:** Synthea Synthetic EHR — Walonoski et al. (2018)

---

## 📑 Table of Contents

1. [Executive Summary](#1-executive-summary)
2. [Business Problem & Objectives](#2-business-problem--objectives)
3. [Analytical Questions](#3-analytical-questions)
4. [Tools & Technologies](#4-tools--technologies)
5. [Data Source & Citation](#5-data-source--citation)
6. [Data Import](#6-data-import)
7. [Data Understanding](#7-data-understanding)
8. [Data Modelling](#8-data-modelling)
9. [Data Quality, Outliers & Consistency](#9-data-quality-outliers--consistency)
10. [Feature Engineering](#10-feature-engineering)
11. [Patient Demographic Analysis (EDA)](#11-patient-demographic-analysis-eda)
12. [Encounter Analysis (EDA)](#12-encounter-analysis-eda)
13. [Insurance & Financial Analysis (EDA)](#13-insurance--financial-analysis-eda)
14. [Procedure Analysis (EDA)](#14-procedure-analysis-eda)
15. [Key Performance Indicators (KPIs)](#15-key-performance-indicators-kpis)
16. [Power BI Dashboard](#16-power-bi-dashboard)
17. [Key Findings & Insights]([#17-key-findings--insights](https://github.com/victorhamvida-dotcom/Hospital-Records-Analysis#17-key-findings--insights))
18. [Business Recommendations](https://github.com/victorhamvida-dotcom/Hospital-Records-Analysis#18-business-recommendations)
19. [Challenges & Solutions](https://github.com/victorhamvida-dotcom/Hospital-Records-Analysis#19-challenges--solutions)
20. [Project Conclusion & Monitoring](https://github.com/victorhamvida-dotcom/Hospital-Records-Analysis#20-project-conclusion--monitoring)
21. [Appendices](https://github.com/victorhamvida-dotcom/Hospital-Records-Analysis#21-appendices)

---

## 1. Executive Summary

This project analyses **synthetic hospital records** from Synthea — loaded into SQL Server (SSMS) and visualized in Power BI via **DirectQuery**. The dataset covers **974 patients**, **27,891 encounters**, **47,701 procedures**, **10 payers**, and **1 organization** (Massachusetts General Hospital).

### Headline Results

| Metric | Value |
|---|---:|
| Total Patients | **974** |
| Total Encounters | **27,891** |
| Total Procedures | **47,701** |
| Total Claim Cost | **$101,514,376** |
| Avg Claim per Encounter | **$3,640** |
| NO_INSURANCE Encounters | **8,807 (31.6%)** |
| Inpatient Avg Duration | **36.8 hours** |
| 65+ Patient Share | **60.3%** |
| Medicaid Coverage | **74.6%** |

---

## 2. Business Problem & Objectives

### Problem Statement
Hospital management needs a consolidated, trustworthy view of its patient dataset to support decisions on **resource planning, cost management, and payer coverage** — without relying on fragmented reports or assumptions.

### Business Objectives

| # | Objective | Success Criteria |
|---|---|---|
| 1 | Profile the patient population | Demographics complete for 974 patients |
| 2 | Understand encounter volume & types | Breakdown by class, year, duration |
| 3 | Quantify cost & coverage | Total claim cost, per-payer coverage |
| 4 | Analyse procedures & diagnoses | Top procedures, cost drivers |
| 5 | Deliver an executive dashboard | 2-page Power BI dashboard |
| 6 | Produce business recommendations | Actionable, evidence-based |

**Analyst Role:** Data Analyst — responsible for data collection, cleaning, modelling, analysis, visualization, and communication.

---

## 3. Analytical Questions

### Objective 1: Encounters Overview
| # | Question |
|---|---|
| 1a | How many total encounters occurred each year? |
| 1b | What % of encounters belonged to each encounter class? |
| 1c | What % of encounters were over 24 hours? |

### Objective 2: Cost & Coverage
| # | Question |
|---|---|
| 2a | How many encounters had zero payer coverage? |
| 2b | Top 10 most frequent procedures + avg base cost? |
| 2c | Top 10 procedures with highest avg base cost? |
| 2d | Avg total claim cost by payer? |

### Objective 3: Patient Behavior
| # | Question |
|---|---|
| 3a | Unique patients admitted each quarter? |
| 3b | Readmissions within 30 days? |
| 3c | Which patients had the most readmissions? |

---

## 4. Tools & Technologies

| Tool | Purpose |
|---|---|
| SQL Server Management Studio (SSMS) | Import, clean, transform, analyse |
| SQL Server Express | Database engine (`hospital_db`) |
| Power BI Desktop | Dashboard (DirectQuery) |
| T-SQL | All database work |
| DAX | Power BI measures |
| Microsoft Excel | Reference (data dictionary) |

**Storage Mode:** DirectQuery — live connection to SQL Server

---

## 5. Data Source & Citation

### Source
**Synthea** — synthetic electronic health record generator (open source)

### Citation
> Walonoski, J., Kramer, M., Nichols, J., Quina, A., Moesel, C., Hall, D., Duffett, C., Dube, K., Gallagher, T., & McLachlan, S. (2018). *Synthea: An approach, method, and software mechanism for generating synthetic patients and the synthetic electronic health care record.* Journal of the American Medical Informatics Association, 25(3), 230–238. https://doi.org/10.1093/jamia/ocx079

### Why Synthetic Data

| Reason | Explanation |
|---|---|
| Privacy | No real patient identifiers |
| Portfolio-safe | Public sharing allowed |
| Reproducible | Anyone can regenerate |
| Scientific | Peer-reviewed methodology |

---

## 6. Data Import

### Files Collected

| # | File | Table | Columns | Rows |
|---|---|---|---:|---:|
| 1 | `patients.csv` | `patients` | 20 | 974 |
| 2 | `encounters.csv` | `encounters` | 14 | 27,891 |
| 3 | `procedures.csv` | `procedures` | 9 | 47,701 |
| 4 | `payers.csv` | `payers` | 7 | 10 |
| 5 | `organizations.csv` | `organizations` | 8 | 1 |
| — | `data_dictionary.csv` | *reference only* | — | — |
| — | `citation.txt` | *reference only* | — | — |

### Import Method
**SSMS → Flat File Import Wizard** — one CSV at a time. Data types set on the **Modify Columns** screen before clicking Next.

### Data Types Used

| Table | Key Type Choices |
|---|---|
| `encounters` | `START`/`STOP` → `datetime2(7)` · `CODE` → `nvarchar(50)` · money → `decimal(18,2)` |
| `patients` | `DEATHDATE` → `date` · `ZIP` → `nvarchar(10)` · `LAT`/`LON` → `decimal(9,6)` |
| `payers` | `ZIP` → `nvarchar(10)` · `PHONE` → `nvarchar(25)` · Allow Nulls on all |
| `procedures` | `START`/`STOP` → `datetime2(7)` · `BASE_COST` → `decimal(18,2)` |
| `organizations` | `ZIP` → `nvarchar(10)` · `LAT`/`LON` → `decimal(9,6)` |

![Schema of the encounters table](https://github.com/victorhamvida-dotcom/Hospital-Records-Analysis/blob/main/01_schema_encounters.png.png)
*Caption: Schema of the encounters table — 14 columns with data types (after import)*

---

## 7. Data Understanding

### Row Counts (Verified via SQL)

| Table | Rows |
|---|---:|
| `patients` | **974** |
| `encounters` | **27,891** |
| `procedures` | **47,701** |
| `payers` | **10** |
| `organizations` | **1** |

### Schema Overview

| Table | Columns |
|---|---|
| `patients` | Id, BIRTHDATE, DEATHDATE, PREFIX, FIRST, LAST, SUFFIX, MAIDEN, MARITAL, RACE, ETHNICITY, GENDER, BIRTHPLACE, ADDRESS, CITY, STATE, COUNTY, ZIP, LAT, LON |
| `encounters` | Id, START, STOP, PATIENT, ORGANIZATION, PAYER, ENCOUNTERCLASS, CODE, DESCRIPTION, BASE_ENCOUNTER_COST, TOTAL_CLAIM_COST, PAYER_COVERAGE, REASONCODE, REASONDESCRIPTION |
| `payers` | Id, NAME, ADDRESS, CITY, STATE_HEADQUARTERED, ZIP, PHONE |
| `procedures` | START, STOP, PATIENT, ENCOUNTER, CODE, DESCRIPTION, BASE_COST, REASONCODE, REASONDESCRIPTION |
| `organizations` | Id, NAME, ADDRESS, CITY, STATE, ZIP, LAT, LON |

![Row counts per table](https://github.com/victorhamvida-dotcom/Hospital-Records-Analysis/blob/main/02_row_counts.png.png)
*Caption: SSMS row counts per table*

---

## 8. Data Modelling

### Primary Keys (4)

| Table | Column | Constraint |
|---|---|---|
| `patients` | `Id` | `PK_id_patients` |
| `encounters` | `Id` | `PK_id_encounters` |
| `payers` | `Id` | `PK_id_payers` |
| `organizations` | `Id` | `PK_id_organizations` |

### Foreign Keys (5)

| Constraint | Parent | Column | References |
|---|---|---|---|
| `FK_Patient_encounters` | `encounters` | `PATIENT` | `patients(Id)` |
| `FK_Payer_encounters` | `encounters` | `PAYER` | `payers(Id)` |
| `FK_Organization_encounters` | `encounters` | `ORGANIZATION` | `organizations(Id)` |
| `FK_Encounters_procedures` | `procedures` | `ENCOUNTER` | `encounters(Id)` |
| `FK_Patients_procedures` | `procedures` | `PATIENT` | `patients(Id)` |

![ER Diagram](https://github.com/victorhamvida-dotcom/Hospital-Records-Analysis/blob/main/03_er_diagram.png.png)
*Caption: SSMS Database Diagram — 5 tables, 4 PKs, 5 FKs*

---

## 9. Data Quality, Outliers & Consistency

### Duplicates — Patients

| Check | Result |
|---|---:|
| Total Rows | 974 |
| Distinct Rows | 974 |
| **Duplicates** | **0** ✅ |

### Missing Values

| Table | Columns Checked | Missing |
|---|---|---:|
| `patients` | BIRTHDATE / GENDER / RACE / ETHNICITY | **0** ✅ |
| `encounters` | START / STOP / PAYER / PATIENT | **0** ✅ |
| `procedures` | START / STOP / CODE / DESCRIPTION | **0** ✅ |
| `payers` | NAME | **0** ✅ |

### Outliers — Financial

| Check | Result |
|---|---:|
| Negative `BASE_ENCOUNTER_COST` | **0** ✅ |
| Negative `TOTAL_CLAIM_COST` | **0** ✅ |
| `PAYER_COVERAGE > TOTAL_CLAIM_COST` | **0** ✅ |
| Negative `BASE_COST` (procedures) | **0** ✅ |

### Consistency — Dates

| Check | Result |
|---|---:|
| `STOP < START` (encounters) | **0** ✅ |
| `DEATHDATE < BIRTHDATE` | **0** ✅ |
| Encounters after death | **68** ⚠️ flagged |

**Decision:** 68 post-death encounters left untouched — possible real-world late billing — documented only.

![Data quality verification](https://github.com/victorhamvida-dotcom/Hospital-Records-Analysis/blob/main/04_data_quality_checks.png.png)
*Caption: SSMS data quality verification results*

---

## 10. Feature Engineering

**3 new columns added to `encounters`:**

| Column | Type | Formula | Rows Populated |
|---|---|---|---:|
| `Patients_Age` | INT | `DATEDIFF(YEAR, patients.BIRTHDATE, encounters.START)` | 27,891 ✅ |
| `Encounter_Duration` | INT | `DATEDIFF(MINUTE, START, STOP)` | 27,891 ✅ |
| `Out_Of_Pocket_Cost` | FLOAT | `ROUND(TOTAL_CLAIM_COST - PAYER_COVERAGE, 2)` | 27,891 ✅ |

> Note: `Encounter_Duration` is stored in **minutes**.

---

## 11. Patient Demographic Analysis (EDA)

### Age Distribution

| Age Group | Patients | % |
|---|---:|---:|
| 0-17 | 0 | 0.0% |
| 18-34 | 39 | 4.0% |
| 35-49 | 176 | 18.1% |
| 50-64 | 172 | 17.7% |
| **65+** | **587** | **60.3%** |
| **Total** | **974** | **100%** |

### Gender Distribution

| Gender | Patients | % |
|---|---:|---:|
| Female | 480 | 49.28% |
| Male | 494 | 50.72% |
| **Total** | **974** | **100%** |

### Race Distribution

| Race | Patients | % |
|---|---:|---:|
| White | 680 | 69.82% |
| Black | 163 | 16.74% |
| Asian | 91 | 9.34% |
| Other | 16 | 1.64% |
| Hawaiian | 13 | 1.33% |
| Native | 11 | 1.13% |
| **Total** | **974** | **100%** |

### Ethnicity

| Ethnicity | Patients | % |
|---|---:|---:|
| Non-Hispanic | 783 | 80.39% |
| Hispanic | 191 | 19.61% |

### Marital Status

| Marital | Patients | % |
|---|---:|---:|
| Married | 784 | 80.49% |
| Single | 189 | 19.40% |
| Unknown (NULL) | 1 | 0.10% |

### Geography — State
**100%** Massachusetts (974/974)

### Geography — County (Top 5)

| County | Patients | % |
|---|---:|---:|
| **Suffolk** | **644** | **66.1%** |
| Norfolk | 155 | 15.9% |
| Middlesex | 125 | 12.8% |
| Plymouth | 49 | 5.0% |
| Essex | 1 | 0.1% |

**ZIP:** 68 distinct ZIPs · Top ZIP = **02151** (41 patients)

![Patient demographics](https://github.com/victorhamvida-dotcom/Hospital-Records-Analysis/blob/main/05_patient_demographics.png.png)
*Caption: SSMS patient demographics query results*

---

## 12. Encounter Analysis (EDA)

### Volume by Year

| Year | Encounters |
|---:|---:|
| 2011 | 1,336 |
| 2012 | 2,106 |
| 2013 | 2,495 |
| **2014** | **3,885** ← peak |
| 2015 | 2,468 |
| 2016 | 2,452 |
| 2017 | 2,359 |
| 2018 | 2,293 |
| 2019 | 2,228 |
| 2020 | 2,519 |
| 2021 | 3,530 |
| 2022 | 220 *(partial)* |
| **Total** | **27,891** ✅ |

### Encounter Class Distribution

| Class | Encounters | % |
|---|---:|---:|
| **ambulatory** | **12,537** | **44.95%** |
| outpatient | 6,300 | 22.59% |
| urgentcare | 3,666 | 13.14% |
| emergency | 2,322 | 8.33% |
| wellness | 1,931 | 6.92% |
| inpatient | 1,135 | 4.07% |

### Average Duration by Class

| Class | Avg Hours | Avg Days |
|---|---:|---:|
| inpatient | **36.83** | ~1.5 |
| ambulatory | 9.47 | <1 |
| outpatient | 5.87 | <1 |
| emergency | 1.53 | <1 |
| wellness | 0.25 | <1 |
| urgentcare | 0.25 | <1 |

### Top 10 Diagnoses by Cost

| # | Diagnosis | Encounters | Avg Cost | Total Cost |
|---:|---|---:|---:|---:|
| 1 | Normal pregnancy | 1,341 | $15,600.80 | **$20,920,672.75** |
| 2 | COVID-19 | 26 | $47,170 | $1,226,413.90 |
| 3 | Malignant neoplasm of breast | 723 | $1,602 | $1,158,205.10 |
| 4 | Chronic CHF | 1,738 | $537 | $933,207.50 |
| 5 | Acute bronchitis | 352 | $1,881 | $662,061.50 |
| 6 | Sepsis | 4 | $161,113 | $644,452.60 |
| 7 | Primary small cell lung | 53 | $11,968 | $634,319.60 |
| 8 | Malignant tumor of colon | 51 | $10,537 | $537,411.10 |
| 9 | Hyperlipidemia | 1,565 | $231 | $361,817.90 |
| 10 | Overlapping malignant neoplasm of colon | 28 | $7,768 | $217,513.20 |

### Top 10 Readmissions (30-day encounter pairs)

| Rank | Patient ID | Readmission Pairs |
|---:|---|---:|
| 1 | `1712d26d-...d7c8` | 14,285 |
| 2 | `3de74169-...14d2` | 9,685 |
| 3 | `5e055638-...29ac` | 8,893 |
| 4 | `5dcb295d-...2830` | 6,841 |
| 5 | `dabb67a9-...8d39` | 3,857 |
| 6 | `c06513da-...7a10` | 2,855 |
| 7 | `f4cde0dc-...1cad` | 2,263 |
| 8 | `9b8ae606-...98bb` | 2,146 |
| 9 | `436a6472-...92f9` | 1,641 |
| 10 | `7c1c8f58-...9ebc` | 1,596 |

> Caveat: counts reflect **qualifying encounter pairs** — not distinct readmission events.

![Encounter analysis](https://github.com/victorhamvida-dotcom/Hospital-Records-Analysis/blob/main/06_encounter_analysis.png.png)
*Caption: SSMS encounter trends, class distribution, top diagnoses*

---

## 13. Insurance & Financial Analysis (EDA)

### Total Claim Cost by Payer

| Payer | Encounters | Total Claim | Avg/Encounter |
|---|---:|---:|---:|
| **NO_INSURANCE** | 8,807 | **$49,259,290.16** | $5,593.20 |
| Medicare | 11,371 | $24,647,228.89 | $2,167.55 |
| Medicaid | 1,443 | $8,954,131.02 | $6,205.22 |
| Humana | 1,084 | $3,543,921.36 | $3,269.30 |
| Blue Cross Blue Shield | 925 | $3,002,166.01 | $3,245.58 |
| Anthem | 704 | $2,982,715.05 | $4,236.81 |
| Aetna | 936 | $2,589,956.10 | $2,767.05 |
| UnitedHealthcare | 900 | $2,563,507.98 | $2,848.34 |
| Cigna Health | 809 | $2,424,532.96 | $2,996.95 |
| Dual Eligible | 912 | $1,546,925.99 | $1,696.19 |

### Coverage % & Out-of-Pocket by Payer

| Payer | Coverage % | Avg Out-of-Pocket |
|---|---:|---:|
| **Medicaid** | **74.55%** | $371.56 |
| Medicare | 62.95% | $477.67 |
| Dual Eligible | 45.90% | $182.26 |
| Blue Cross Blue Shield | 32.02% | $1,002.89 |
| UnitedHealthcare | 2.61% | $2,843.97 |
| Humana | 1.26% | $3,267.50 |
| Aetna | 0.50% | $2,765.15 |
| Cigna Health | 0.20% | $2,995.75 |
| Anthem | 0.00% | $4,236.81 |
| **NO_INSURANCE** | **0.00%** | **$5,593.20** |

### Out-of-Pocket by Age Group

| Age Group | Avg OOP | Coverage % | Encounters |
|---|---:|---:|---:|
| **18-34** | **$4,869** | 21.29% | 2,174 |
| 35-49 | $2,938 | 15.81% | 4,274 |
| 50-64 | $2,110 | 28.22% | 5,407 |
| 65+ | $2,263 | 39.38% | 16,036 |

### Out-of-Pocket by Gender

| Gender | Avg OOP | Coverage % | Encounters |
|---|---:|---:|---:|
| F | $2,150.47 | 31.04% | 14,924 |
| M | $2,955.44 | 33.51% | 12,967 |

![Financial analysis](https://github.com/victorhamvida-dotcom/Hospital-Records-Analysis/blob/main/07_financial_analysis.png.png)
*Caption: SSMS financial analysis results*

---

## 14. Procedure Analysis (EDA)

### Top 10 Most Frequent Procedures

| Rank | Procedure | Count |
|---:|---|---:|
| 1 | Assessment of health and social care needs | **4,596** |
| 2 | Hospice care (regime/therapy) | 4,098 |
| 3 | Depression screening using PHQ-2 | 3,614 |
| 4 | Depression screening (procedure) | 3,614 |
| 5 | Assessment of substance use | 2,906 |
| 6 | Renal dialysis | 2,746 |
| 7 | Assessment using Morse Fall Scale | 2,422 |
| 8 | Assessment of anxiety | 2,288 |
| 9 | Medication Reconciliation | 2,284 |
| 10 | Screening for drug abuse | 1,484 |

### Top 10 Most Expensive Procedures (avg cost, count > 5)

| Rank | Procedure | Avg Cost | Count |
|---:|---|---:|---:|
| 1 | Coronary artery bypass grafting | **$47,085.89** | 9 |
| 2 | Hemodialysis | $29,299.56 | 27 |
| 3 | Electrical cardioversion | $25,903.11 | 1,383 |
| 4 | Partial resection of colon | $25,229.29 | 7 |
| 5 | Percutaneous mechanical thrombectomy | $20,228.04 | 57 |
| 6 | Percutaneous coronary intervention | $19,728.00 | 9 |
| 7 | Surgical manipulation of knee joint | $16,320.08 | 12 |
| 8 | Colonoscopy | $11,841.99 | 424 |
| 9 | Subcutaneous immunotherapy | $11,835.50 | 54 |
| 10 | Combined chemotherapy and radiation therapy | $11,796.39 | 444 |

![Procedure analysis](https://github.com/victorhamvida-dotcom/Hospital-Records-Analysis/blob/main/08_procedure_analysis.png.png)
*Caption: SSMS procedure analysis results*

---

## 15. Key Performance Indicators (KPIs)

| KPI | Value | Verified |
|---|---:|---|
| Total Encounters | **27,891** | ✅ |
| Total Claim Cost | **$101,514,376** | ✅ |
| Total Patients | **974** | ✅ |
| Avg Claim per Encounter | **$3,640** | ✅ |
| NO_INSURANCE Encounters | **8,807** | ✅ |
| Inpatient Avg Duration | **36.8 hours** | ✅ |
| Medicaid Coverage | **74.6%** | ✅ |
| 65+ Patient Share | **60.3%** | ✅ |

---

## 16. Power BI Dashboard

**Configuration:** DirectQuery · Server `localhost\SQLEXPRESS` · Database `hospital_db` · 5 tables · 5 relationships · 2 DAX measures

### Page 1 — Hospital Executive Overview

- **Title:** Hospital Records Analysis : Executive Dashboard
- **6 KPI cards:** 27,891 · $101,514,376 · 974 · $3,640 · 8,807 · 36.8
- **Charts:** Encounters by Class · Claim Cost by Payer · Encounters by Year · Age Group Distribution

![Page 1 — Executive Overview](https://github.com/victorhamvida-dotcom/Hospital-Records-Analysis/blob/main/09_dashboard_page1.png.png)
*Caption: Page 1 — Hospital Executive Overview dashboard*

### Page 2 — Hospital Detailed Analysis

- **Title:** Hospital Records Analysis : Detailed Insights
- **Charts:** Top 10 Diagnoses by Cost · Top 10 Procedures · Coverage % by Payer · Avg Out-of-Pocket by Age
- **3 Slicers:** Year slider · Encounter Class dropdown · Payer dropdown

![Page 2 — Detailed Insights](https://github.com/victorhamvida-dotcom/Hospital-Records-Analysis/blob/main/10_dashboard_page2.png)
*Caption: Page 2 — Hospital Detailed Insights dashboard*

### Power BI Model

![Power BI Model](https://github.com/victorhamvida-dotcom/Hospital-Records-Analysis/blob/main/11_powerbi_model.png.png)
*Caption: Power BI Model view — 5 tables, 5 relationships, DirectQuery*

### DAX Measures

```dax
Coverage % = 
AVERAGEX(
    encounters,
    DIVIDE(encounters[PAYER_COVERAGE], encounters[TOTAL_CLAIM_COST])
)

inpatient Avg Duration Hrs = 
AVERAGE(encounters[Encounter_Duration]) / 60
```

## 17. Key Findings & Insights
```
## 17. Key Findings & Insights
### Finding 1 — Ambulatory Care Dominates
1. 44.95% of encounters are ambulatory
2. With outpatient (22.59%) = 67.5% of all encounters
3. Inpatient is only 4.07%

### Finding 2 — Inpatient Stays Average 36.8 Hours
1. ~1.5 days per admission
2. Wellness and urgentcare average ~15 minutes

### Finding 3 — Normal Pregnancy is Top Cost Diagnosis
1. $20,920,673 total claim cost
2. 1,341 encounters · average $15,601

### Finding 4 — Older Patient Population Drives Volume
1. 60.3% of patients are 65+ (587 of 974)
2. 65+ generates 19,017 encounters = 68% of all

### Finding 5 — Public Payers Cover the Most
1. Medicaid 74.6% · Medicare 63.0%
2. Commercial payers 0–32% in this dataset

### Finding 6 — Uninsured Encounters Are Largest Cost Bucket
1. 8,807 encounters (31.6%) are NO_INSURANCE
2. $49,259,290 total — highest of any payer

### Finding 7 — Wellness Bundles 5.49 Procedures per Visit
1. Wellness average 5.49 procedures/encounter (highest)
2. Urgentcare average 1.01 (lowest)

### Finding 8 — Youngest Adults Pay Highest Out-of-Pocket
1. 18–34: $4,869 average OOP (highest)
2. 65+: $2,263 average OOP
```

## 18. Business Recommendations
```
| # | Recommendation | Rationale |
|---|---|---|
| 1 | Prioritise elderly chronic care | 68% of volume in 65+ |
| 2 | Address NO_INSURANCE burden | 31.6% encounters · $49.3M |
| 3 | Standardise wellness bundles | 5.49 procedures/visit — template for other classes |
| 4 | Review urgentcare cost anomaly | $21,753/procedure — verify pricing logic |
| 5 | Investigate 68 post-death encounters | Data quality flag for billing audit |
| 6 | Check commercial payer coverage | 0–32% — verify generation pattern or real gap |
| 7 | Monitor 18-34 out-of-pocket | Highest OOP — targeted financial assistance |
| 8 | Maternity as top cost centre | $20.9M — dedicated budgeting |

```

## 19. Challenges & Solutions
```
| Challenge | Solution | Lesson |
|---|---|---|
| Flat File Wizard set `Id` as nullable | `ALTER COLUMN ... NOT NULL` before PK | PK columns must be NOT NULL |
| Msg 2714 — FK already exists | Confirmed via `sys.foreign_keys` — skipped duplicate | Always check before re-creating |
| Msg 343 — `ALTER TABLES` (plural) | Fixed to `ALTER TABLE` (singular) | T-SQL keywords are singular |
| Readmission counts huge (14k+) | Documented as "encounter pairs" | Clarify metric definitions |
| 2014-02 anomaly (1,178 encounters) | Flagged in documentation | Investigate volume spikes |
| Power BI currency missing on charts | Data format → Currency per field | Format applies per measure |
| Coverage % 100× too big | Removed `*100` from DAX | `%` format multiplies by 100 |
| Diagnosis costs misread by 10× | Verified via SQL count × avg = sum | Verify critical figures |
| Display units hidden in Card visual | Change "Apply settings to: All" → specific card | New card visual is field-level |
| Slicers duplicated on Page 2 | Moved to clean bottom row | Sync slicers across pages |
```

## 20. Project Conclusion & Monitoring
```
The Hospital Records Analysis delivered:

✅ Complete SQL database (hospital_db) — 5 tables, 4 PKs, 5 FKs

✅ Clean, feature-engineered data — 0 duplicates, 0 nulls, 0 outliers

✅ All 15-step data analysis completed and documented

✅ 2-page Power BI dashboard — 6 KPIs + 8 charts + 3 slicers

✅ 8 business recommendations — grounded in real data

## Monitoring Plan

| Activity | Frequency |
|---|---|
| Power BI Refresh | Manual (Home → Refresh) — DirectQuery reads live |
| Data quality re-check | Monthly — re-run SQL quality scripts |
| KPI tracking | Refresh dashboard; compare to prior period |
| Documentation update | After any schema/data change |

```

## 21. Appendices
``` sql
Appendix A — Key SQL Scripts
Row count check:

sql
SELECT 'patients' AS TableName, COUNT(*) AS [Row_Count] FROM dbo.patients
UNION ALL SELECT 'encounters', COUNT(*) FROM dbo.encounters
UNION ALL SELECT 'payers', COUNT(*) FROM dbo.payers
UNION ALL SELECT 'procedures', COUNT(*) FROM dbo.procedures
UNION ALL SELECT 'organizations', COUNT(*) FROM dbo.organizations;
Feature engineering:

sql
ALTER TABLE dbo.encounters ADD Pateint_Age INT;
EXEC sp_rename 'dbo.encounters.Pateint_Age', 'Patients_Age', 'COLUMN';
UPDATE e SET Patients_Age = DATEDIFF(YEAR, p.BIRTHDATE, e.START)
FROM dbo.encounters e JOIN dbo.patients p ON e.PATIENT = p.Id;

ALTER TABLE dbo.encounters ADD Encounter_Duration INT;
UPDATE dbo.encounters SET Encounter_Duration = DATEDIFF(MINUTE, START, STOP);

ALTER TABLE dbo.encounters ADD Out_Of_Pocket_Cost FLOAT;
UPDATE dbo.encounters SET Out_Of_Pocket_Cost = ROUND(TOTAL_CLAIM_COST - PAYER_COVERAGE, 2);
Total claim cost by payer:

sql
SELECT
    p.NAME AS Payer_Name,
    ROUND(SUM(e.TOTAL_CLAIM_COST), 2) AS Total_Claim_Cost,
    COUNT(e.Id) AS Encounter_Count,
    ROUND(AVG(e.TOTAL_CLAIM_COST), 2) AS Avg_Claim_Per_Encounter
FROM dbo.encounters e
JOIN dbo.payers p ON e.PAYER = p.Id
GROUP BY p.NAME
ORDER BY Total_Claim_Cost DESC;


```
```
Appendix B — Reference Files
citation.txt — Synthea citation

data_dictionary.csv — field descriptions (reference only)

create_hospital_db.sql — MySQL draft (not used to build DB)

hospital_db.sql — actual SQL work file

Hospital_Records_Report.pdf — full report PDF

Hospital_Records_Dashboard.pbix — Power BI file
