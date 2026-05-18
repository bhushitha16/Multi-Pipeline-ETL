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

        host = parts[1]

        resource_path = parts[5]

        bytes_transferred = int(parts[8])

        if resource_path == "" or resource_path == "NULL":
            continue

        print(
            f"{resource_path}\t{host}\t{bytes_transferred}"
        )

    except:
        continue