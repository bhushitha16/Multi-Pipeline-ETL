#!/usr/bin/env python3
import sys

current_key = None
error_count = 0
total_count = 0
error_hosts = set()

for line in sys.stdin:
    parts = line.rstrip('\n').split('\t')
    if len(parts) != 4:
        continue

    key = '\t'.join(parts[:2])
    is_error = int(parts[2])
    host = parts[3]

    if current_key != key:
        if current_key is not None:
            log_date, log_hour = current_key.split('\t')
            error_rate = error_count / total_count if total_count else 0
            print(
                f"{log_date},{log_hour},{error_count},"
                f"{total_count},{error_rate:.6f},{len(error_hosts)}"
            )

        current_key = key
        error_count = 0
        total_count = 0
        error_hosts = set()

    total_count += 1
    if is_error:
        error_count += 1
        error_hosts.add(host)

if current_key is not None:
    log_date, log_hour = current_key.split('\t')
    error_rate = error_count / total_count if total_count else 0
    print(
        f"{log_date},{log_hour},{error_count},"
        f"{total_count},{error_rate:.6f},{len(error_hosts)}"
    )