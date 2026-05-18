#!/usr/bin/env python3

import re
import sys
import math

# ==========================================
# Usage
# python3 parser.py <BATCH_SIZE>
# ==========================================

if len(sys.argv) != 2:

    print("Usage: python3 parser.py <BATCH_SIZE>")

    sys.exit(1)

BATCH_SIZE = int(sys.argv[1])

# ==========================================
# Regex
# ==========================================

pattern = re.compile(

    r'^(\S+) \S+ \S+ '

    r'\[([^:]+):([0-9]{2}):[0-9]{2}:[0-9]{2} [^\]]+\] '

    r'"([A-Z]+) ([^ ]+) ([^"]+)" '

    r'([0-9]{3}) (\S+)$'
)

# ==========================================
# Counters
# ==========================================

malformed = 0

record_number = 0

# ==========================================
# Parse Input
# ==========================================

for line in sys.stdin:

    line = line.rstrip('\n')

    match = pattern.match(line)

    # --------------------------------------
    # Regex validation
    # --------------------------------------

    if not match:

        malformed += 1

        continue

    try:

        host = match.group(1)

        log_date = match.group(2)

        log_hour = match.group(3)

        method = match.group(4)

        resource_path = match.group(5)

        protocol_version = match.group(6)

        status_code = int(match.group(7))

        bytes_raw = match.group(8)

        # --------------------------------------
        # Strict validation
        # --------------------------------------

        if (
            not host
            or not log_date
            or not log_hour
            or not method
            or not resource_path
            or not protocol_version
        ):

            malformed += 1

            continue

        # Date validation
        if not re.match(r'^\d{2}/\w{3}/\d{4}$', log_date):

            malformed += 1

            continue

        # Hour validation
        if not re.match(r'^\d{2}$', log_hour):

            malformed += 1

            continue

        # HTTP status validation
        if status_code < 100 or status_code > 599:

            malformed += 1

            continue

        # Bytes handling
        if bytes_raw == '-':

            bytes_transferred = 0

        else:

            bytes_transferred = int(bytes_raw)

            if bytes_transferred < 0:

                malformed += 1

                continue

        # --------------------------------------
        # Batch calculation
        # --------------------------------------

        record_number += 1

        batch_id = math.ceil(
            record_number / BATCH_SIZE
        )

        # --------------------------------------
        # Output valid record
        # --------------------------------------

        print(

            f"{batch_id}\t"

            f"{host}\t"

            f"{log_date}\t"

            f"{log_hour}\t"

            f"{method}\t"

            f"{resource_path}\t"

            f"{protocol_version}\t"

            f"{status_code}\t"

            f"{bytes_transferred}"
        )

    except:

        malformed += 1

# ==========================================
# STDERR Metadata
# ==========================================

print(
    f"Malformed records skipped: {malformed}",
    file=sys.stderr
)

print(
    f"Parsed records: {record_number}",
    file=sys.stderr
)

print(
    f"Total batches: {math.ceil(record_number / BATCH_SIZE)}",
    file=sys.stderr
)