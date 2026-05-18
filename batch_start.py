#!/usr/bin/env python3

import sys
import psycopg2


# ==========================================
# Usage
# python3 batch_start.py HIVE 1000000
# python3 batch_start.py PIG 1000000
# python3 batch_start.py MAPREDUCE 1000000
# python3 batch_start.py MONGODB 1000000
# ==========================================

if len(sys.argv) != 3:

    print(
        "Usage: python3 batch_start.py "
        "<PIPELINE_NAME> <BATCH_SIZE>"
    )

    sys.exit(1)


pipeline_name = sys.argv[1].upper()

batch_size = int(sys.argv[2])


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
# Insert Run Metadata
# ==========================================

cur.execute(
    """
    INSERT INTO etl_run_metadata (

        pipeline_name,

        batch_size,

        status

    )

    VALUES (%s, %s, %s)

    RETURNING run_id
    """,

    (
        pipeline_name,

        batch_size,

        'RUNNING'
    )
)


run_id = cur.fetchone()[0]


conn.commit()


cur.close()

conn.close()


# ==========================================
# Print ONLY run_id
# Shell scripts capture this value
# ==========================================

print(run_id)