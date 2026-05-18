#!/usr/bin/env python3

import re
import math
import sys

from pymongo import MongoClient

# ==========================================
# Usage
# python3 load_logs.py <BATCH_SIZE>
# ==========================================

if len(sys.argv) != 2:

    print("Usage: python3 load_logs.py <BATCH_SIZE>")

    sys.exit(1)

BATCH_SIZE = int(sys.argv[1])

# ==========================================
# MongoDB Connection
# ==========================================

client = MongoClient("mongodb://localhost:27017/")

db = client["nasa_logs"]

parsed_collection = db["parsed_logs"]

malformed_collection = db["malformed_logs"]

# ==========================================
# Clear Existing Collections
# ==========================================

parsed_collection.delete_many({})

malformed_collection.delete_many({})

# ==========================================
# Log Regex
# ==========================================

LOG_PATTERN = re.compile(

    r'^(\S+) \S+ \S+ '

    r'\[([^:]+):([0-9]{2}):[0-9]{2}:[0-9]{2} [^\]]+\] '

    r'"([A-Z]+) ([^ ]+) ([^"]+)" '

    r'([0-9]{3}) (\S+)$'
)

# ==========================================
# Input Files
# ==========================================

files = [

    "../data/NASA_access_log_Jul95",

    "../data/NASA_access_log_Aug95"
]

parsed_docs = []

malformed_docs = []

record_number = 0

# ==========================================
# Parse Files
# ==========================================

for filename in files:

    with open(filename, 'r', encoding='latin-1') as f:

        for line in f:

            line = line.strip()

            match = LOG_PATTERN.match(line)

            # ==========================================
            # Regex Validation
            # ==========================================

            if not match:

                malformed_docs.append({
                    "raw_line": line
                })

                continue

            (
                host,
                log_date,
                log_hour,
                method,
                resource_path,
                protocol_version,
                status_code,
                bytes_transferred
            ) = match.groups()

            try:

                # ==========================================
                # Type Conversion
                # ==========================================

                status_code = int(status_code)

                if bytes_transferred == '-':

                    bytes_transferred = 0

                else:

                    bytes_transferred = int(bytes_transferred)

                # ==========================================
                # Strict Validation
                # ==========================================

                if (
                    not host
                    or not log_date
                    or not log_hour
                    or not method
                    or not resource_path
                    or not protocol_version
                ):

                    malformed_docs.append({
                        "raw_line": line
                    })

                    continue

                # Date validation

                if not re.match(
                    r'^\d{2}/\w{3}/\d{4}$',
                    log_date
                ):

                    malformed_docs.append({
                        "raw_line": line
                    })

                    continue

                # Hour validation

                if not re.match(
                    r'^\d{2}$',
                    log_hour
                ):

                    malformed_docs.append({
                        "raw_line": line
                    })

                    continue

                # HTTP status validation

                if (
                    status_code < 100
                    or
                    status_code > 599
                ):

                    malformed_docs.append({
                        "raw_line": line
                    })

                    continue

                # Bytes validation

                if bytes_transferred < 0:

                    malformed_docs.append({
                        "raw_line": line
                    })

                    continue

                # ==========================================
                # Batch Calculation
                # ==========================================

                record_number += 1

                batch_id = math.ceil(
                    record_number / BATCH_SIZE
                )

                # ==========================================
                # Valid Parsed Record
                # ==========================================

                parsed_docs.append({

                    "batch_id": batch_id,

                    "host": host,

                    "log_date": log_date,

                    "log_hour": log_hour,

                    "method": method,

                    "resource_path": resource_path,

                    "protocol_version": protocol_version,

                    "status_code": status_code,

                    "bytes_transferred":
                        bytes_transferred
                })

            except:

                malformed_docs.append({
                    "raw_line": line
                })

# ==========================================
# Insert Parsed Records
# ==========================================

if parsed_docs:

    parsed_collection.insert_many(parsed_docs)

# ==========================================
# Insert Malformed Records
# ==========================================

if malformed_docs:

    malformed_collection.insert_many(
        malformed_docs
    )

# ==========================================
# Create Index
# ==========================================

parsed_collection.create_index(
    "batch_id"
)

# ==========================================
# Summary
# ==========================================

total_batches = math.ceil(
    record_number / BATCH_SIZE
)

print(
    f"Parsed records: {len(parsed_docs)}"
)

print(
    f"Malformed records: {len(malformed_docs)}"
)

print(
    f"Total batches: {total_batches}"
)