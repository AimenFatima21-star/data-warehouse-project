# Data Warehouse Project

**A Production-Grade Reference Implementation for Enterprise Data Warehousing and Analytics**

[![PostgreSQL](https://img.shields.io/badge/PostgreSQL-13%2B-4169E1?logo=postgresql&logoColor=white)](https://www.postgresql.org/)
[![SQL](https://img.shields.io/badge/SQL-Advanced%20Analytics-CC2927?logo=mysql&logoColor=white)](https://en.wikipedia.org/wiki/SQL)
[![Star Schema](https://img.shields.io/badge/Schema-Star%20Schema-blue.svg)](https://en.wikipedia.org/wiki/Star_schema)
[![High Availability](https://img.shields.io/badge/HA-Replication-success.svg)]()
[![ETL](https://img.shields.io/badge/ETL-Incremental-orange.svg)]()
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](https://opensource.org/licenses/MIT)
[![PRs Welcome](https://img.shields.io/badge/PRs-welcome-brightgreen.svg)](http://makeapullrequest.com)
[![Maintained](https://img.shields.io/badge/Maintained-Yes-success.svg)]()

---

## Preface

In the discipline of modern data engineering, the difference between a reporting database and a true enterprise data warehouse lies in the rigor of its architectural design, the reliability of its data pipelines, and the speed of its analytical queries. **Data Warehouse Project** stands as a testament to that principle: a comprehensive, production-grade implementation that demonstrates how transactional data can be modeled, loaded, replicated, and queried at scale.

This repository is intended for data engineers, architects, and analysts who wish to examine a complete, end-to-end data warehousing workflow—from ETL design to high-availability configuration and advanced analytical querying.

---

## Table of Contents

1. [Project Overview](#project-overview)
2. [Architecture](#architecture)
3. [Key Features](#key-features)
4. [How to Run](#how-to-run)
5. [Performance Metrics](#performance-metrics)
6. [Contributing](#contributing)
7. [License](#license)

---

## Project Overview

This project delivers a fully functional data warehouse built on PostgreSQL, designed to consolidate disparate operational data into a single, query-optimized analytical store. It was built to demonstrate the end-to-end lifecycle of an enterprise data warehouse: schema design, ETL pipeline construction, high-availability replication, and advanced analytical querying.

The objective is not merely to store data, but to make it **fast to query, reliable to replicate, and efficient to load incrementally**—mirroring the concerns of production data platforms.

---

## Architecture

### Star Schema Design

The warehouse follows a classic **Star Schema** topology, optimized for analytical read performance and intuitive querying:

- **Fact Tables** — Central tables capturing measurable business events (e.g., `fact_sales`, `fact_shipments`), containing foreign keys to dimensions and additive numeric measures.
- **Dimension Tables** — Denormalized reference tables (e.g., `dim_customer`, `dim_product`, `dim_date`, `dim_location`) providing descriptive context for facts.
- **Surrogate Keys** — Each dimension uses integer surrogate keys for performant joins and slowly changing dimension (SCD) tracking.
- **Slowly Changing Dimensions (SCD Type 2)** — Historical attribute changes are preserved with validity date ranges.

### Technology Stack

| Layer | Technology | Purpose |
|---|---|---|
| **Database** | PostgreSQL 13+ | Core data warehouse engine |
| **Schema Design** | Star Schema | Dimensional modeling for analytics |
| **ETL** | SQL & PL/pgSQL | Incremental data loading procedures |
| **Replication** | PostgreSQL Streaming Replication | High availability and read scaling |
| **Analytics** | SQL Window Functions | Advanced analytical querying |

---

## Key Features

### 1. Incremental Loading Implementation
The ETL pipeline performs **incremental loads** rather than full refreshes, dramatically reducing processing time and resource consumption. It uses watermark-based extraction (high-water marks on timestamp columns) and upsert logic (`INSERT ... ON CONFLICT`) to maintain data currency without truncation.

### 2. High Availability Replication
A **streaming replication** topology ensures data durability and read scalability:
- A primary node handles writes and ETL loads.
- Standby replicas receive continuous WAL streaming.
- Read queries can be offloaded to replicas, reducing primary load.
- Failover readiness is validated and documented.

### 3. Advanced Analytics with Window Functions
The warehouse exposes powerful analytical capabilities through SQL window functions, including:
- Running totals and cumulative aggregates (`SUM() OVER (...)`)
- Period-over-period comparisons (`LAG()`, `LEAD()`)
- Ranked top-N analysis (`RANK()`, `DENSE_RANK()`)
- Moving averages and rolling metrics
- Percentage-of-total contributions

---

## How to Run

### Prerequisites
- PostgreSQL 13 or later
- `psql` command-line client
- Sufficient disk space for data and WAL archives
- (For replication) Two or more PostgreSQL instances with network connectivity

### Step-by-Step Setup

**Step 1 — Clone the repository**

```bash
git clone https://github.com/<your-org>/data-warehouse-project.git
cd data-warehouse-project
