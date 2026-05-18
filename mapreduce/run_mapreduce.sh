#!/bin/bash

set -e

cd "$(dirname "$0")"

echo "Enter batch size (number of records per batch):"
read BATCH_SIZE

# ==========================================
# Default Query Selection
# ==========================================

RUN_QUERY1=${RUN_QUERY1:-1}
RUN_QUERY2=${RUN_QUERY2:-1}
RUN_QUERY3=${RUN_QUERY3:-1}

# ==========================================
# PostgreSQL Metadata Logging
# ==========================================

RUN_ID=$(python3 ../batch_start.py MAPREDUCE "$BATCH_SIZE")

echo "Run ID: $RUN_ID"


# ==========================================
# Runtime Tracking
# ==========================================

PIPELINE_START_TIME=$(date +%s)

mkdir -p ../output/mapreduce

rm -rf ../output/mapreduce/*

TOTAL_RECORDS=0

TOTAL_BATCHES=0


# ==========================================
# Input Files
# ==========================================

JULY_INPUT="../data/NASA_access_log_Jul95"

AUGUST_INPUT="../data/NASA_access_log_Aug95"

COMBINED_INPUT="../data/combined_logs.tmp"

PARSED_OUTPUT="../output/mapreduce/parsed_logs.tsv"


# ==========================================
# Combine Logs
# ==========================================

cat "$JULY_INPUT" "$AUGUST_INPUT" > "$COMBINED_INPUT"


# ==========================================
# Parse Logs Once
# ==========================================

echo "========================================="
echo "Parsing Logs"
echo "========================================="

python3 parser.py "$BATCH_SIZE" \
< "$COMBINED_INPUT" \
> "$PARSED_OUTPUT" \
2> ../output/mapreduce/parser_metadata.log

rm -f "$COMBINED_INPUT"


# ==========================================
# Get Total Batches
# ==========================================

TOTAL_BATCHES=$(cut -f1 "$PARSED_OUTPUT" | sort -nu | tail -1)

echo "Total Batches: $TOTAL_BATCHES"


# ==========================================
# Process Batches
# ==========================================

BATCH_ID=1

while [ $BATCH_ID -le $TOTAL_BATCHES ]
do

echo "========================================="
echo "Processing Batch $BATCH_ID"
echo "========================================="

BATCH_OUTPUT_DIR="../output/mapreduce/batch_$BATCH_ID"

mkdir -p "$BATCH_OUTPUT_DIR"

START_TIME=$(date +%s)


# ==========================================
# Create Batch File
# ==========================================

python3 filter_batch.py "$BATCH_ID" \
< "$PARSED_OUTPUT" \
> "$BATCH_OUTPUT_DIR/batch.tsv"


# ==========================================
# QUERY 1
# ==========================================

if [ "$RUN_QUERY1" = "1" ]
then

    rm -f "$BATCH_OUTPUT_DIR/query1.csv"

    python3 query1_mapper.py \
    < "$BATCH_OUTPUT_DIR/batch.tsv" | \
    sort | \
    python3 query1_reducer.py \
    > "$BATCH_OUTPUT_DIR/query1.csv"

    python3 ../load_results.py \
    MAPREDUCE \
    query1 \
    "$BATCH_OUTPUT_DIR/query1.csv" \
    "$BATCH_ID" \
    "$RUN_ID"

fi


# ==========================================
# QUERY 2
# ==========================================

if [ "$RUN_QUERY2" = "1" ]
then

    rm -f "$BATCH_OUTPUT_DIR/query2.csv"

    python3 query2_mapper.py \
    < "$BATCH_OUTPUT_DIR/batch.tsv" | \
    sort | \
    python3 query2_reducer.py \
    > "$BATCH_OUTPUT_DIR/query2.csv"

    python3 ../load_results.py \
    MAPREDUCE \
    query2 \
    "$BATCH_OUTPUT_DIR/query2.csv" \
    "$BATCH_ID" \
    "$RUN_ID"

fi


# ==========================================
# QUERY 3
# ==========================================

if [ "$RUN_QUERY3" = "1" ]
then

    rm -f "$BATCH_OUTPUT_DIR/query3.csv"

    python3 query3_mapper.py \
    < "$BATCH_OUTPUT_DIR/batch.tsv" | \
    sort | \
    python3 query3_reducer.py \
    > "$BATCH_OUTPUT_DIR/query3.csv"

    python3 ../load_results.py \
    MAPREDUCE \
    query3 \
    "$BATCH_OUTPUT_DIR/query3.csv" \
    "$BATCH_ID" \
    "$RUN_ID"

fi


END_TIME=$(date +%s)

RUNTIME=$((END_TIME - START_TIME))

echo "Batch $BATCH_ID completed in $RUNTIME seconds"


# ==========================================
# Record Count
# ==========================================

RECORDS=$(wc -l < "$BATCH_OUTPUT_DIR/batch.tsv")

TOTAL_RECORDS=$((TOTAL_RECORDS + RECORDS))

BATCH_ID=$((BATCH_ID + 1))

done


# ==========================================
# Final Runtime
# ==========================================

PIPELINE_END_TIME=$(date +%s)

TOTAL_RUNTIME=$((PIPELINE_END_TIME - PIPELINE_START_TIME))


# ==========================================
# Malformed Record Count
# ==========================================

MALFORMED_COUNT=$(grep "Malformed records skipped" \
../output/mapreduce/parser_metadata.log | \
awk '{print $4}')


# ==========================================
# End Metadata Logging
# ==========================================

python3 ../batch_end.py \
"$RUN_ID" \
"$TOTAL_RECORDS" \
"$MALFORMED_COUNT" \
"$TOTAL_BATCHES" \
"$TOTAL_RUNTIME"


echo "========================================="
echo "MapReduce Pipeline Completed Successfully"
echo "Outputs saved in ../output/mapreduce/"
echo "Results loaded into PostgreSQL"
echo "========================================="