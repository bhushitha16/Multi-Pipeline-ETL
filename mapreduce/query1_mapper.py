#!/usr/bin/env python3

import sys

# ==========================================
# Input Format
# batch_id host log_date log_hour method
# resource_path protocol_version
# status_code bytes_transferred
# ==========================================

for line in sys.stdin:

    parts = line.rstrip('\n').split('\t')

    if len(parts) != 9:
        continue

    try:

        log_date = parts[2]

        status_code = parts[7]

        bytes_transferred = int(parts[8])

        if status_code == "NULL":
            continue

        key = f"{log_date}\t{status_code}"

        print(f"{key}\t1\t{bytes_transferred}")

    except:
        continue