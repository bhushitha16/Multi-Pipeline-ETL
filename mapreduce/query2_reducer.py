#!/usr/bin/env python3
import sys

results = []

current_resource = None
request_count = 0
total_bytes = 0
hosts = set()

for line in sys.stdin:
    parts = line.rstrip('\n').split('\t')
    if len(parts) != 3:
        continue

    resource = parts[0]
    host = parts[1]
    bytes_val = int(parts[2])

    if current_resource != resource:
        if current_resource is not None:
            results.append((
                current_resource,
                request_count,
                total_bytes,
                len(hosts)
            ))

        current_resource = resource
        request_count = 0
        total_bytes = 0
        hosts = set()

    request_count += 1
    total_bytes += bytes_val
    hosts.add(host)

if current_resource is not None:
    results.append((
        current_resource,
        request_count,
        total_bytes,
        len(hosts)
    ))

# Sort by request_count descending and take top 20
results.sort(key=lambda x: x[1], reverse=True)

for resource, count, total, distinct_hosts in results[:20]:
    print(f"{resource},{count},{total},{distinct_hosts}")