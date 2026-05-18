#!/usr/bin/env python3
import sys

current_key = None
request_count = 0
total_bytes = 0

for line in sys.stdin:
    parts = line.rstrip('\n').split('\t')
    if len(parts) != 4:
        continue

    key = '\t'.join(parts[:2])
    count = int(parts[2])
    bytes_val = int(parts[3])

    if current_key != key:
        if current_key is not None:
            log_date, status_code = current_key.split('\t')
            print(f"{log_date},{status_code},{request_count},{total_bytes}")

        current_key = key
        request_count = 0
        total_bytes = 0

    request_count += count
    total_bytes += bytes_val

if current_key is not None:
    log_date, status_code = current_key.split('\t')
    print(f"{log_date},{status_code},{request_count},{total_bytes}")