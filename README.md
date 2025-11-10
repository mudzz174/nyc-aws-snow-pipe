# 🚀 End-to-End Data Engineering Project (AWS + Snowflake + dbt)

## 🧭 Overview

This project demonstrates a production-grade ETL/ELT pipeline built using AWS, Snowflake, and dbt, following the Medallion Architecture (Bronze → Silver → Gold).
It uses a public NYC Yellow Taxi dataset to simulate realistic data ingestion, transformation, and analytics workflows — all using free-tier AWS and Snowflake accounts.

---

## 🧱 Architecture Diagram
## 1. Batch

S3 (Raw Data) ──► Snowflake External Stage ──► dbt (Bronze → Silver → Gold Models)
            │                                          │
            └────────────► AWS IAM + Storage Integration ──► Secure Data Access

## 2. Streaming

Note: This project also shows streaming data processing using kensis and glue on conceptual basis as these services are not part of AWS's free tier account.

Local Producer (Python)  ───►  Amazon Kinesis Firehose  ───►  S3 (Bronze/raw JSON)
                                                                        │
                                                                        ▼
                                                                AWS Glue ETL Job
                                                                        │
                                                                        ▼
                                                                S3 (Silver)
---

## 🧰 Tech Stack

| Layer | Technology | Purpose |
|--------|-------------|----------|
| **Storage** | AWS S3 | Stores raw taxi trip data (Bronze layer) |
| **Data Warehouse** | Snowflake | Central analytics warehouse |
| **Transformation** | dbt (Data Build Tool) | ELT transformations & orchestration |
| **Orchestration** | AWS CLI / dbt Cloud / Airflow (Optional) | Automation of dbt runs |
| **Security** | IAM + Storage Integration | Secure access between AWS & Snowflake |

---

## 📊 Dataset

**Source:** [NYC Yellow Taxi Trip Records (Public)](https://www.nyc.gov/site/tlc/about/tlc-trip-record-data.page)  
**Format:** CSV  
**Sample Columns:** `vendor_id`, `pickup_datetime`, `dropoff_datetime`, `trip_distance`, `fare_amount`, `passenger_count`

---

## 📂 Project Structure

```
nyc-aws-snow-pipe/
├── infra/
│   ├── policy/
│   │   └── snowflake_role_policy.json
│   └── terraform/
│   │   └── main.tf
├── sample-data/
│   ├── yellow_tripdata_2016-01-sample.csv
│   └── yellow_tripdata_2016-01.csv
├── snowflake/
│   ├── logs/
│   ├── nyc_dbt_pipeline/
│   │   ├── models/
│   │   │   ├── bronze/
│   │   │   │   └── bronze_yellow_taxi.sql
│   │   │   ├── silver/
│   │   │   │   └── silver_clean_taxi.sql
│   │   │   └── gold/
│   │   │       └── gold_daily_summary.sql
│   │   └── dbt_project.yml
│   ├── sql/
│   │   ├── etl_setup.sql
│   │   └── orders_summary.sql
├── src/
│   ├── glue_jobs/
│   │   └── glue_transform.py
│   ├── producers/
│   │   └── producer.py
├── README.md
└── profiles.yml (local)
```

---

## ⚙️ Step-by-Step Implementation

Full setup includes:
1. Creating an S3 bucket for raw data (Bronze Layer)  
2. Configuring Snowflake external stage and file format  
3. Building dbt models for Bronze → Silver → Gold layers  
4. Running dbt transformations and validating results in Snowflake  
5. (Optional) Automating dbt via Airflow or GitHub Actions  

---

## ✅ Expected Output

| trip_date | total_trips | avg_fare | avg_distance |
|------------|--------------|-----------|---------------|
| 2016-01-01 | 8721 | 12.45 | 3.8 |
| 2016-01-02 | 8345 | 11.97 | 4.1 |
| 2016-01-03 | 8950 | 12.63 | 4.0 |

---

## 🧠 Key Learnings

- Built full ETL/ELT pipeline using **AWS + Snowflake + dbt**
- Implemented **Medallion Architecture (Bronze → Silver → Gold)**
- Automated transformations with dbt
- Configured **secure storage integration** between AWS and Snowflake

---

## 👤 Author

**Mudit Tripathi**  
Senior Data Engineer | AWS Certified | Snowflake SnowPro (in progress)  
📧 [LinkedIn / GitHub]
