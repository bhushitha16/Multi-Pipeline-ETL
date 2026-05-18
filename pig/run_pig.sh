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

RUN_ID=$(python3 ../batch_start.py PIG "$BATCH_SIZE")

echo "Run ID: $RUN_ID"


# ==========================================
# Paths
# ==========================================

JULY_INPUT="../data/NASA_access_log_Jul95"

AUGUST_INPUT="../data/NASA_access_log_Aug95"

PARSED_OUTPUT="../output/pig/parsed"

BATCH_INPUT_DIR="../output/pig/batches"

mkdir -p ../output/pig


# ==========================================
# Cleanup Old Outputs
# ==========================================

rm -rf ../output/pig/batch_*

rm -rf "$BATCH_INPUT_DIR"

rm -rf "$PARSED_OUTPUT"

rm -rf ../output/pig/malformed_summary

rm -rf ../output/pig/malformed_records


# ==========================================
# Metadata Tracking
# ==========================================

TOTAL_RECORDS=0

TOTAL_BATCHES=0

PIPELINE_START_TIME=$(date +%s)


# ==========================================
# Parse Logs
# ==========================================

echo "========================================="
echo "Running Parser"
echo "========================================="

cat "$JULY_INPUT" "$AUGUST_INPUT" > ../data/combined_logs.tmp


pig -x local \
    -param INPUT="../data/combined_logs.tmp" \
    -param OUTPUT="$PARSED_OUTPUT" \
    parser.pig


rm -f ../data/combined_logs.tmp


# ==========================================
# Create Record-Based Batch Files
# ==========================================

echo "========================================="
echo "Creating Record-Based Batches"
echo "========================================="

mkdir -p "$BATCH_INPUT_DIR"


cat "$PARSED_OUTPUT"/part-* > ../output/pig/all_parsed_records.tsv


split -l "$BATCH_SIZE" \
    ../output/pig/all_parsed_records.tsv \
    "$BATCH_INPUT_DIR/batch_"


# ==========================================
# Rename Batch Files Sequentially
# ==========================================

COUNTER=1

for file in "$BATCH_INPUT_DIR"/batch_*
do

    mv "$file" "$BATCH_INPUT_DIR/batch_$COUNTER.tsv"

    COUNTER=$((COUNTER + 1))

done


rm -f ../output/pig/all_parsed_records.tsv


echo "========================================="
echo "Running Batch Queries"
echo "========================================="


# ==========================================
# Process Each Batch File
# ==========================================

BATCH_ID=1


for BATCH_FILE in "$BATCH_INPUT_DIR"/*.tsv
do

    BATCH_OUTPUT_DIR="../output/pig/batch_$BATCH_ID"

    mkdir -p "$BATCH_OUTPUT_DIR"

    echo "========================================="
    echo "Processing Batch $BATCH_ID"
    echo "Input File: $BATCH_FILE"
    echo "========================================="

    START_TIME=$(date +%s)


    # ==========================================
    # QUERY 1
    # ==========================================

    if [ "$RUN_QUERY1" = "1" ]
    then

        rm -rf "$BATCH_OUTPUT_DIR/query1"

        pig -x local \
            -param INPUT="$BATCH_FILE" \
            -param OUTPUT="$BATCH_OUTPUT_DIR/query1" \
            query1.pig


        python3 ../load_results.py \
        PIG \
        query1 \
        "$BATCH_OUTPUT_DIR/query1/part-r-00000" \
        "$BATCH_ID" \
        "$RUN_ID"

    fi


    # ==========================================
    # QUERY 2
    # ==========================================

    if [ "$RUN_QUERY2" = "1" ]
    then

        rm -rf "$BATCH_OUTPUT_DIR/query2"

        pig -x local \
            -param INPUT="$BATCH_FILE" \
            -param OUTPUT="$BATCH_OUTPUT_DIR/query2" \
            query2.pig


        python3 ../load_results.py \
        PIG \
        query2 \
        "$BATCH_OUTPUT_DIR/query2/part-r-00000" \
        "$BATCH_ID" \
        "$RUN_ID"

    fi


    # ==========================================
    # QUERY 3
    # ==========================================

    if [ "$RUN_QUERY3" = "1" ]
    then

        rm -rf "$BATCH_OUTPUT_DIR/query3"

        pig -x local \
            -param INPUT="$BATCH_FILE" \
            -param OUTPUT="$BATCH_OUTPUT_DIR/query3" \
            query3.pig


        python3 ../load_results.py \
        PIG \
        query3 \
        "$BATCH_OUTPUT_DIR/query3/part-r-00000" \
        "$BATCH_ID" \
        "$RUN_ID"

    fi


    END_TIME=$(date +%s)

    RUNTIME=$((END_TIME - START_TIME))

    echo "Batch $BATCH_ID completed in $RUNTIME seconds"


    # ==========================================
    # Metadata Updates
    # ==========================================

    RECORDS=$(wc -l < "$BATCH_FILE")

    TOTAL_RECORDS=$((TOTAL_RECORDS + RECORDS))

    TOTAL_BATCHES=$((TOTAL_BATCHES + 1))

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

MALFORMED_COUNT=$(cat ../output/pig/malformed_summary/part-* | awk '{sum += $1} END {print sum}')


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
echo "Pig Pipeline Completed Successfully"
echo "Outputs saved in ../output/pig/"
echo "Results loaded into PostgreSQL"
echo "========================================="