#!/usr/bin/env python3

import sys
import psycopg2


# ==========================================
# Usage
#
# python3 batch_end.py \
#     <RUN_ID> \
#     <TOTAL_RECORDS_PROCESSED> \
#     <MALFORMED_RECORD_COUNT> \
#     <TOTAL_BATCHES> \
#     <TOTAL_RUNTIME_SECONDS>
# ==========================================

if len(sys.argv) != 6:

    print(
        "Usage: python3 batch_end.py "
        "<RUN_ID> "
        "<TOTAL_RECORDS_PROCESSED> "
        "<MALFORMED_RECORD_COUNT> "
        "<TOTAL_BATCHES> "
        "<TOTAL_RUNTIME_SECONDS>"
    )

    sys.exit(1)


# ==========================================
# Read Arguments
# ==========================================

run_id = int(sys.argv[1])

records_processed = int(sys.argv[2])

malformed_record_count = int(sys.argv[3])

total_batches = int(sys.argv[4])

total_runtime_seconds = float(sys.argv[5])


# ==========================================
# Compute Average Batch Size
# ==========================================

if total_batches > 0:

    average_batch_size = (
        records_processed / total_batches
    )

else:

    average_batch_size = 0


# ==========================================
# PostgreSQL Connection
# ==========================================

conn = psycopg2.connect(

    dbname="nasa_logs",

    user="postgres",

    password="Ikpop1611B$",

    host="localhost"
)

cur = conn.cursor()


# ==========================================
# Update Run Metadata
# ==========================================

cur.execute(
    """
    UPDATE etl_run_metadata

    SET

        total_records_processed = %s,

        malformed_record_count = %s,

        average_batch_size = %s,

        total_runtime_seconds = %s,

        status = %s

    WHERE run_id = %s
    """,

    (
        records_processed,

        malformed_record_count,

        average_batch_size,

        total_runtime_seconds,

        'SUCCESS',

        run_id
    )
)


conn.commit()


cur.close()

conn.close()


print(
    f"Run {run_id} metadata updated successfully."
)