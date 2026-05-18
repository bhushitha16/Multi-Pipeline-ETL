# Multi-Pipeline ETL and Reporting Framework for NASA Web Log Analytics

## Overview

This project implements a comparative ETL and analytics framework for processing NASA HTTP Web Server Logs using four different big-data processing technologies:

- Apache Pig
- Hadoop MapReduce
- MongoDB
- Apache Hive

The objective of the project is to compare how different big-data processing paradigms handle the same semi-structured log analytics workload while preserving:

- Identical ETL logic
- Identical batching strategy
- Identical analytical queries
- Centralized metadata tracking and reporting

The system performs:

- Parsing and cleaning of NASA HTTP logs
- Batch-based ETL execution
- Execution of analytical queries
- Runtime and metadata collection
- Loading aggregated results into PostgreSQL
- Comparative reporting across pipelines

---

## Dataset

The project uses the official NASA HTTP Web Server Logs dataset:

- `NASA_access_log_Jul95`
- `NASA_access_log_Aug95`

### Dataset Source

https://ita.ee.lbl.gov/html/contrib/NASA-HTTP.html

---

## Technologies Used

| Component       | Technology                           |
| --------------- | ------------------------------------ |
| Data Processing | Pig, Hive, Hadoop MapReduce, MongoDB |
| Database        | PostgreSQL                           |
| Scripting       | Bash, Python                         |
| Environment     | WSL Ubuntu                           |
| Languages       | Python, Java, JavaScript, Shell      |

---

# Project Structure

```text
project/
│
├── data/
│   ├── NASA_access_log_Aug95
│   └── NASA_access_log_Jul95
│
├── hive/
│   ├── query1.hql
│   ├── query2.hql
│   ├── query3.hql
│   ├── run_hive.sh
│   └── setup.hql
│
├── mapreduce/
│   ├── filter_batch.py
│   ├── parser.py
│   ├── query1_mapper.py
│   ├── query1_reducer.py
│   ├── query2_mapper.py
│   ├── query2_reducer.py
│   ├── query3_mapper.py
│   ├── query3_reducer.py
│   └── run_mapreduce.sh
│
├── mongodb/
│   ├── batch_queries.js
│   ├── load_logs.py
│   ├── query1.js
│   ├── query2.js
│   ├── query3.js
│   └── run_mongo.sh
│
├── pig/
│   ├── parser.pig
│   ├── query1.pig
│   ├── query2.pig
│   ├── query3.pig
│   └── run_pig.sh
│
├── output/
│
├── batch_start.py
├── batch_end.py
├── load_results.py
├── reporting.py
├── schema.sql
├── main.sh
│
├── NoSQL26_ET_project_statement.pdf
├── Project_evaluation_guidelines_2026.pdf
│
└── README.md
```

---

# File Descriptions

## Root Directory Files

| File              | Description                                                                  |
| ----------------- | ---------------------------------------------------------------------------- |
| `main.sh`         | Main controller script used to select pipeline, queries, and batch size      |
| `batch_start.py`  | Initializes ETL run metadata and inserts RUNNING status into PostgreSQL      |
| `batch_end.py`    | Updates runtime statistics and marks ETL runs as SUCCESS                     |
| `load_results.py` | Loads query outputs and metadata into PostgreSQL                             |
| `reporting.py`    | Generates runtime reports, metadata summaries, and query result verification |
| `schema.sql`      | PostgreSQL schema creation script for all metadata and result tables         |

---

## Hive Directory

| File          | Description                                          |
| ------------- | ---------------------------------------------------- |
| `setup.hql`   | Creates Hive tables and initializes Hive environment |
| `query1.hql`  | Hive implementation of Query 1                       |
| `query2.hql`  | Hive implementation of Query 2                       |
| `query3.hql`  | Hive implementation of Query 3                       |
| `run_hive.sh` | Executes complete Hive ETL pipeline                  |

---

## Pig Directory

| File         | Description                         |
| ------------ | ----------------------------------- |
| `parser.pig` | Parses and structures raw NASA logs |
| `query1.pig` | Pig implementation of Query 1       |
| `query2.pig` | Pig implementation of Query 2       |
| `query3.pig` | Pig implementation of Query 3       |
| `run_pig.sh` | Executes complete Pig ETL pipeline  |

---

## MapReduce Directory

| File                | Description                                         |
| ------------------- | --------------------------------------------------- |
| `parser.py`         | Parses raw log records into structured fields       |
| `filter_batch.py`   | Filters records batch-wise for MapReduce processing |
| `query1_mapper.py`  | Mapper for Query 1                                  |
| `query1_reducer.py` | Reducer for Query 1                                 |
| `query2_mapper.py`  | Mapper for Query 2                                  |
| `query2_reducer.py` | Reducer for Query 2                                 |
| `query3_mapper.py`  | Mapper for Query 3                                  |
| `query3_reducer.py` | Reducer for Query 3                                 |
| `run_mapreduce.sh`  | Executes MapReduce ETL workflow                     |

---

## MongoDB Directory

| File               | Description                                |
| ------------------ | ------------------------------------------ |
| `load_logs.py`     | Loads parsed logs into MongoDB collections |
| `batch_queries.js` | Executes batch-based MongoDB aggregations  |
| `query1.js`        | MongoDB aggregation for Query 1            |
| `query2.js`        | MongoDB aggregation for Query 2            |
| `query3.js`        | MongoDB aggregation for Query 3            |
| `run_mongo.sh`     | Executes MongoDB ETL pipeline              |

---

# ETL Workflow

The ETL workflow remains logically identical across all execution pipelines.

## Workflow Steps

1. Read raw NASA log files
2. Parse semi-structured log entries
3. Handle malformed records
4. Extract structured fields:
   - Host
   - Timestamp
   - Log date
   - Log hour
   - HTTP method
   - Resource path
   - Protocol
   - Status code
   - Bytes transferred
5. Execute analytical queries
6. Store results in PostgreSQL
7. Generate runtime and metadata reports

---

# Analytical Queries

## Query 1 – Daily Traffic Summary

For each log date and status code:

- Total requests
- Total bytes transferred

### Output

```text
log_date, status_code, request_count, total_bytes
```

---

## Query 2 – Top Requested Resources

Top 20 requested resource paths by request count.

### Output

```text
resource_path, request_count, total_bytes, distinct_host_count
```

---

## Query 3 – Hourly Error Analysis

For each log date and hour:

- Error request count
- Total request count
- Error rate
- Distinct error hosts

### Output

```text
log_date, log_hour, error_request_count,
total_request_count, error_rate,
distinct_error_hosts
```

---

# Batching Strategy

The dataset is processed using record-based batching.

## Batch Sizes Tested

- `3500000`
- `1000000`
- `350000`

### Average Batch Size Formula

```text
Total Records Processed / Number of Non-empty Batches
```

---

# PostgreSQL Reporting Schema

## `etl_run_metadata`

Stores:

- Run ID
- Pipeline name
- Batch size
- Average batch size
- Total records processed
- Malformed record count
- Runtime
- Execution timestamp
- Status

---

## `etl_query_metadata`

Stores:

- Run ID
- Query name
- Batch ID
- Records processed

---

## Query Result Tables

- `query1_results`
- `query2_results`
- `query3_results`

These tables store the final aggregated outputs for each query.

---

# Runtime Comparison

| Pipeline  | 3500000 | 1000000 | 350000 |
| --------- | ------- | ------- | ------ |
| MongoDB   | 186s    | 291s    | 335s   |
| MapReduce | 346s    | 426s    | 570s   |
| Pig       | 664s    | 1199s   | 2608s  |
| Hive      | 1784s   | 2056s   | 4330s  |

---

# Observations

- MongoDB achieved the best runtime performance.
- MapReduce performed efficiently for large sequential processing.
- Pig introduced scripting and orchestration overhead.
- Hive showed the highest runtime due to repeated query compilation and local MapReduce execution overhead.
- Larger batch sizes generally reduced runtime overhead.

---

# Setup Instructions

## 1. Install PostgreSQL

```bash
sudo apt install postgresql
```

---

## 2. Install Python Packages

```bash
pip install psycopg2-binary tabulate --break-system-packages
```

---

## 3. Configure Environment Variables

Add the following to `~/.bashrc`

```bash
export JAVA_HOME=/usr/lib/jvm/java-8-openjdk-amd64

export HADOOP_HOME=/mnt/c/hadoop

export PIG_HOME=$HOME/pig
export HIVE_HOME=$HOME/hive

export PATH=$PATH:$JAVA_HOME/bin
export PATH=$PATH:$HADOOP_HOME/bin:$HADOOP_HOME/sbin
export PATH=$PATH:$PIG_HOME/bin
export PATH=$PATH:$HIVE_HOME/bin
```

Reload configuration:

```bash
source ~/.bashrc
```

---

# PostgreSQL Setup

## Create Database

```bash
createdb nasa_logs
```

## Initialize Tables

```bash
psql -d nasa_logs -f schema.sql
```

---

# Running the Project

## 1. Start PostgreSQL

```bash
sudo service postgresql start
```

---

## 2. Grant Execute Permissions

```bash
chmod +x main.sh

chmod +x hive/run_hive.sh
chmod +x pig/run_pig.sh
chmod +x mongodb/run_mongo.sh
chmod +x mapreduce/run_mapreduce.sh
```

---

## 3. Run Main Controller

```bash
bash main.sh
```

The CLI allows:

- Pipeline selection
- Query selection
- Batch size selection
- Execution
- Result loading
- Metadata tracking

---

# Running the Reporting Module

```bash
python3 reporting.py
```

The reporting module displays:

- Runtime comparison
- Batch metadata summary
- Query result verification
- Detailed run metadata

---

# Key Features

- Unified ETL framework
- Four interchangeable execution pipelines
- Batch-based processing
- Runtime comparison
- Metadata tracking
- PostgreSQL reporting layer
- Consistent analytical semantics across pipelines

---

# Challenges Faced

- Hive metastore configuration under WSL
- Hadoop filesystem path inconsistencies
- Batch ordering consistency
- Runtime overhead differences across frameworks
- Managing large-scale local batch processing

---

# Conclusion

This project demonstrates how the same semi-structured log analytics workload can be implemented using multiple big-data execution paradigms while preserving equivalent ETL logic and analytical semantics.

The experimental results show significant differences in runtime behavior, batching overhead, and execution complexity across Pig, MapReduce, MongoDB, and Hive.

MongoDB provided the best performance in the local execution environment, while Hive introduced higher runtime overhead due to repeated query execution and local MapReduce operations.

The framework successfully integrates:

- ETL execution
- Batch processing
- Metadata tracking
- PostgreSQL reporting
- Comparative runtime analysis

into a single unified analytics system.
