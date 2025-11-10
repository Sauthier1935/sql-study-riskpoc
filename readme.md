# SQL Study Project — RiskPOC Database

## Overview

This repository contains a complete **SQL study environment** built for learning and practicing analytical SQL using a **synthetic financial dataset**.

It simulates real-world data pipelines — from database creation to data seeding — and contains **25 exercises** that progress from beginner to advanced topics, all executed in **Azure Data Studio** over a **Dockerized SQL Server** instance.

---

## Environment Setup

### 1. Requirements

- **Docker Desktop**
- **Azure Data Studio** (or SSMS)
- **Git** *(optional for version control)*

---

### 2. Start a SQL Server container

```bash
docker run -e "ACCEPT_EULA=Y" -e "SA_PASSWORD=YourStrong!Passw0rd" ^
   -p 1433:1433 --name sqlserver2022 -d mcr.microsoft.com/mssql/server:2022-latest
```

This command creates a local SQL Server instance accessible via:
```bash
Server: localhost,1433  
User: sa  
Password: YourStrong!Passw0rd
```

---

### 3. Connect in Azure Data Studio

- Open Azure Data Studio
- Click New Connection
- Use these parameters:
    - Connection type: Microsoft SQL Server
    - Server: localhost,1433
    - Authentication: SQL Login
    - Username: sa 
    - Password: YourStrong!Passw0rd
- Click Connect

Database Initialization

1. Create tables
Run:
```bash
tables.sql
```

This script creates all base tables in schema dbo, including:
    - customers
    - credit_limits
    - holidays
    - fx_rates
    - transactions

Each table was designed to reflect realistic financial structures, including references and constraints.

2. Seed the database
Run:
```bash
seed.sql
```

This script:

    - Populates thousands of synthetic customers
    - Generates millions of transactions across multiple countries
    - Adds daily FX rates and dynamic credit limits
    - Ensures statistical variety (currency, country, amounts, channels, etc.)

The seeding process uses random deterministic functions (CHECKSUM, NEWID, etc.) for consistent reproducibility.

---

### 4. Study Exercises

Each SQL file (from 01_joins.sql to 25_scale_numeric_data.sql) is an independent exercise with a real-world problem, a query solution, and an explanation.

###	File	Topic	Description
| #  | File                                | Topic                           | Description                                       |
| -- | ----------------------------------- | ------------------------------- | ------------------------------------------------- |
| 01 | `01_joins.sql`                      | Table relationships             | Compare INNER, LEFT, and RIGHT joins              |
| 02 | `02_median_vs_mean.sql`             | Central tendency                | Compare median vs average on transaction amounts  |
| 03 | `03_duplicate_rows.sql`             | Data integrity                  | Identify duplicate rows                           |
| 05 | `05_window_functions.sql`           | Window functions                | Use `RANK()`, `DENSE_RANK()`, `LAG()`, etc.       |
| 07 | `07_second_highest_val.sql`         | Ranking logic                   | Extract the second-highest transaction            |
| 09 | `09_users_with_5+_transactions.sql` | Aggregation                     | Find users with at least 5 transactions per month |
| 10 | `10_detect_outliers.sql`            | Anomaly detection               | Identify extreme transaction values via Z-score   |
| 12 | `12_rank_users_byspend.sql`         | Ranking                         | Rank customers by total spend descending          |
| 16 | `16_cumulative_sum.sql`             | Running totals                  | Compute cumulative transaction amounts            |
| 18 | `18_remove_duplicates.sql`          | Deduplication                   | Use `ROW_NUMBER()` to keep latest records         |
| 22 | `22_delete_duplicate_rows.sql`      | Deduplication (no window funcs) | Use self-joins and `EXISTS` for safe deletion     |
| 24 | `24_clean_formats.sql`              | Data cleaning                   | Fix inconsistent date and text formats            |
| 25 | `25_scale_numeric_data.sql`         | Data normalization              | Rescale numeric columns between 0–1               |

Each file follows the same format:

    - Problem statement
    - Query solution
    - Explanation

| Tool                  | Purpose                                     |
| --------------------- | ------------------------------------------- |
| **Docker**            | Hosts SQL Server in a local container       |
| **Azure Data Studio** | Executes SQL scripts and visualizes results |
| **T-SQL**             | Query language for all exercises            |
| **Git + GitHub**      | Version control and documentation           |

---

### 5. Project Structure

riskpoc/\
│\
├── sql-study/\
│   ├── 01_joins.sql\
│   ├── 02_median_vs_mean.sql\
│   ├── (etc...)\
│   ├── 25_scale_numeric_data.sql\
│   ├── seed.sql\
│   ├── tables.sql\
│   └── README.md\
│\
└── docker-compose.yml (optional)

---

Author Notes

This repository was built as a personal SQL learning environment — a sandbox to explore queries, data modeling, and analytics through real-world inspired datasets.
The focus is clarity, practicality, and reproducibility.




