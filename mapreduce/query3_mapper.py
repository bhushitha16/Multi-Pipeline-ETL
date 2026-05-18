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

        log_date = parts[2]

        log_hour = parts[3]

        status_code = int(parts[7])

        is_error = 1 if 400 <= status_code <= 599 else 0

        print(
            f"{log_date}\t{log_hour}\t{is_error}\t{host}"
        )

    except:
        continue