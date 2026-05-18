#!/usr/bin/env python3

import csv
import json
import sys
import time
import psycopg2


# ==========================================
# PostgreSQL Configuration
# ==========================================

DB_CONFIG = {

    "host": "localhost",

    "database": "nasa_logs",

    "user": "postgres",

    "password": "Ikpop1611B$"
}


# ==========================================
# Command Line Arguments
#
# python3 load_results.py \
#     PIPELINE \
#     QUERY_NAME \
#     FILE_PATH \
#     BATCH_ID \
#     RUN_ID
# ==========================================

if len(sys.argv) != 6:

    print(
        "Usage: python3 load_results.py "
        "<PIPELINE> "
        "<QUERY_NAME> "
        "<FILE_PATH> "
        "<BATCH_ID> "
        "<RUN_ID>"
    )

    sys.exit(1)


pipeline = sys.argv[1].upper()

query_name = sys.argv[2]

file_path = sys.argv[3]

batch_id = int(sys.argv[4])

run_id = int(sys.argv[5])


# ==========================================
# PostgreSQL Connection
# ==========================================

conn = psycopg2.connect(**DB_CONFIG)

cur = conn.cursor()


# ==========================================
# Query Runtime Tracking
# ==========================================

query_start_time = time.time()

records_processed = 0


# ==========================================
# QUERY 1
# ==========================================

if query_name == "query1":

    with open(file_path, 'r') as f:

        # ==========================================
        # MongoDB JSON Loading
        # ==========================================

        if pipeline == "MONGODB":

            for line in f:

                line = line.strip()

                if not line:
                    continue

                doc = json.loads(line)

                cur.execute(
                    """
                    INSERT INTO query1_results (

                        run_id,

                        pipeline_name,

                        batch_id,

                        query_name,

                        log_date,

                        status_code,

                        request_count,

                        total_bytes

                    )

                    VALUES (%s,%s,%s,%s,%s,%s,%s,%s)
                    """,

                    (
                        run_id,

                        pipeline,

                        batch_id,

                        query_name,

                        doc["_id"]["log_date"],

                        int(doc["_id"]["status_code"]),

                        int(doc["request_count"]),

                        int(doc["total_bytes"])
                    )
                )

                records_processed += 1


        # ==========================================
        # CSV / TSV Loading
        # ==========================================

        else:

            if pipeline in ("PIG", "HIVE"):

                reader = csv.reader(
                    f,
                    delimiter='\t'
                )

            else:

                reader = csv.reader(f)


            for row in reader:

                row = [x.strip() for x in row]

                if len(row) < 4:
                    continue

                if row[0] == '':
                    continue

                cur.execute(
                    """
                    INSERT INTO query1_results (

                        run_id,

                        pipeline_name,

                        batch_id,

                        query_name,

                        log_date,

                        status_code,

                        request_count,

                        total_bytes

                    )

                    VALUES (%s,%s,%s,%s,%s,%s,%s,%s)
                    """,

                    (
                        run_id,

                        pipeline,

                        batch_id,

                        query_name,

                        row[0],

                        int(row[1]),

                        int(row[2]),

                        int(row[3])
                    )
                )

                records_processed += 1


# ==========================================
# QUERY 2
# ==========================================

elif query_name == "query2":

    with open(file_path, 'r') as f:

        # ==========================================
        # MongoDB JSON Loading
        # ==========================================

        if pipeline == "MONGODB":

            for line in f:

                line = line.strip()

                if not line:
                    continue

                doc = json.loads(line)

                cur.execute(
                    """
                    INSERT INTO query2_results (

                        run_id,

                        pipeline_name,

                        batch_id,

                        query_name,

                        resource_path,

                        request_count,

                        total_bytes,

                        distinct_host_count

                    )

                    VALUES (%s,%s,%s,%s,%s,%s,%s,%s)
                    """,

                    (
                        run_id,

                        pipeline,

                        batch_id,

                        query_name,

                        doc["_id"],

                        int(doc["request_count"]),

                        int(doc["total_bytes"]),

                        int(doc["distinct_host_count"])
                    )
                )

                records_processed += 1


        # ==========================================
        # CSV / TSV Loading
        # ==========================================

        else:

            if pipeline in ("PIG", "HIVE"):

                reader = csv.reader(
                    f,
                    delimiter='\t'
                )

            else:

                reader = csv.reader(f)


            for row in reader:

                row = [x.strip() for x in row]

                if len(row) < 4:
                    continue

                if row[0] == '':
                    continue

                cur.execute(
                    """
                    INSERT INTO query2_results (

                        run_id,

                        pipeline_name,

                        batch_id,

                        query_name,

                        resource_path,

                        request_count,

                        total_bytes,

                        distinct_host_count

                    )

                    VALUES (%s,%s,%s,%s,%s,%s,%s,%s)
                    """,

                    (
                        run_id,

                        pipeline,

                        batch_id,

                        query_name,

                        row[0],

                        int(row[1]),

                        int(row[2]),

                        int(row[3])
                    )
                )

                records_processed += 1


# ==========================================
# QUERY 3
# ==========================================

elif query_name == "query3":

    with open(file_path, 'r') as f:

        # ==========================================
        # MongoDB JSON Loading
        # ==========================================

        if pipeline == "MONGODB":

            for line in f:

                line = line.strip()

                if not line:
                    continue

                doc = json.loads(line)

                cur.execute(
                    """
                    INSERT INTO query3_results (

                        run_id,

                        pipeline_name,

                        batch_id,

                        query_name,

                        log_date,

                        log_hour,

                        error_request_count,

                        total_request_count,

                        error_rate,

                        distinct_error_hosts

                    )

                    VALUES (%s,%s,%s,%s,%s,%s,%s,%s,%s,%s)
                    """,

                    (
                        run_id,

                        pipeline,

                        batch_id,

                        query_name,

                        doc["_id"]["log_date"],

                        doc["_id"]["log_hour"],

                        int(doc["error_requests"]),

                        int(doc["total_requests"]),

                        float(doc["error_rate"]),

                        int(doc["distinct_error_hosts"])
                    )
                )

                records_processed += 1


        # ==========================================
        # CSV / TSV Loading
        # ==========================================

        else:

            if pipeline in ("PIG", "HIVE"):

                reader = csv.reader(
                    f,
                    delimiter='\t'
                )

            else:

                reader = csv.reader(f)


            for row in reader:

                row = [x.strip() for x in row]

                if len(row) < 6:
                    continue

                if row[0] == '':
                    continue

                cur.execute(
                    """
                    INSERT INTO query3_results (

                        run_id,

                        pipeline_name,

                        batch_id,

                        query_name,

                        log_date,

                        log_hour,

                        error_request_count,

                        total_request_count,

                        error_rate,

                        distinct_error_hosts

                    )

                    VALUES (%s,%s,%s,%s,%s,%s,%s,%s,%s,%s)
                    """,

                    (
                        run_id,

                        pipeline,

                        batch_id,

                        query_name,

                        row[0],

                        row[1],

                        int(row[2]),

                        int(row[3]),

                        float(row[4]),

                        int(row[5])
                    )
                )

                records_processed += 1


# ==========================================
# Query-Level Metadata Logging
# ==========================================

query_end_time = time.time()

runtime_seconds = (
    query_end_time - query_start_time
)


cur.execute(
    """
    INSERT INTO etl_query_metadata (

        run_id,

        pipeline_name,

        query_name,

        batch_id,

        records_processed,

        runtime_seconds

    )

    VALUES (%s,%s,%s,%s,%s,%s)
    """,

    (
        run_id,

        pipeline,

        query_name,

        batch_id,

        records_processed,

        runtime_seconds
    )
)


# ==========================================
# Final Commit
# ==========================================

conn.commit()

cur.close()

conn.close()


print(
    f"Loaded {query_name} "
    f"results into PostgreSQL"
)