#!/usr/bin/env python3

import sys

# ==========================================
# Usage
# python3 filter_batch.py <BATCH_ID>
# ==========================================

if len(sys.argv) != 2:

    print("Usage: python3 filter_batch.py <BATCH_ID>")

    sys.exit(1)

TARGET_BATCH_ID = sys.argv[1]

# ==========================================
# Filter Parsed Records
# ==========================================

for line in sys.stdin:

    parts = line.rstrip('\n').split('\t')

    if len(parts) != 9:
        continue

    batch_id = parts[0]

    if batch_id == TARGET_BATCH_ID:

        print(line.rstrip('\n'))