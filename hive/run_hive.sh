#!/bin/bash

set -e

export HADOOP_HEAPSIZE=4096
export HADOOP_CLIENT_OPTS="-Xmx4g"

PROJECT_ROOT="$HOME/project"
cd "$PROJECT_ROOT"
echo "Enter batch size (number of records per batch):"
read BATCH_SIZE

# ==========================================
# Default Query Selection
# ==========================================

RUN_QUERY1=${RUN_QUERY1:-1}
RUN_QUERY2=${RUN_QUERY2:-1}
RUN_QUERY3=${RUN_QUERY3:-1}

echo "========================================="
echo "Starting Hive Pipeline"
echo "========================================="


# ==========================================
# PostgreSQL Metadata Logging
# ==========================================

RUN_ID=$(python3 $PROJECT_ROOT/batch_start.py HIVE "$BATCH_SIZE")

echo "Run ID: $RUN_ID"


# ==========================================
# Output Directories
# ==========================================

OUTPUT_DIR="$PROJECT_ROOT/output/hive"

BATCH_INPUT_DIR="$OUTPUT_DIR/batches"

PARSED_EXPORT="$OUTPUT_DIR/all_parsed_logs.tsv"

mkdir -p "$OUTPUT_DIR"

rm -rf "$OUTPUT_DIR"/batch_*

rm -rf "$BATCH_INPUT_DIR"

mkdir -p "$BATCH_INPUT_DIR"


# ==========================================
# Runtime Tracking
# ==========================================

TOTAL_RECORDS=0

TOTAL_BATCHES=0

PIPELINE_START_TIME=$(date +%s)


# ==========================================
# Run Hive Setup
# ==========================================

echo "========================================="
echo "Running Hive Setup"
echo "========================================="

beeline <<EOF

!connect jdbc:hive2:///

!autocommit on

SOURCE $PROJECT_ROOT/hive/setup.hql;

!quit

EOF

echo "========================================="
echo "Hive Setup Completed"
echo "========================================="


# ==========================================
# Export Parsed Logs ONLY ONCE
# ==========================================

if [ ! -f "$PARSED_EXPORT" ]; then

    echo "========================================="
    echo "Exporting Parsed Logs ONCE"
    echo "========================================="

    beeline -u jdbc:hive2:/// \
    --silent=true \
    --showHeader=false \
    --outputformat=tsv2 \
    -e "
    USE nasa_logs;

    SELECT *
    FROM parsed_logs;
    " \
    > "$PARSED_EXPORT"

else

    echo "========================================="
    echo "Using Existing Parsed Export"
    echo "========================================="

fi


# ==========================================
# Create Record-Based Batches
# ==========================================

echo "========================================="
echo "Creating Record-Based Batches"
echo "========================================="

split -l "$BATCH_SIZE" \
"$PARSED_EXPORT" \
"$BATCH_INPUT_DIR/batch_"


# ==========================================
# Rename Batch Files
# ==========================================

COUNTER=1

for file in "$BATCH_INPUT_DIR"/batch_*
do

    mv "$file" "$BATCH_INPUT_DIR/batch_$COUNTER.tsv"

    COUNTER=$((COUNTER + 1))

done


# ==========================================
# Process Batch Files
# ==========================================

BATCH_ID=1

for BATCH_FILE in "$BATCH_INPUT_DIR"/*.tsv
do

    BATCH_OUTPUT_DIR="$OUTPUT_DIR/batch_$BATCH_ID"

    mkdir -p "$BATCH_OUTPUT_DIR"

    echo "========================================="
    echo "Processing Batch $BATCH_ID"
    echo "Input File: $BATCH_FILE"
    echo "========================================="

    START_TIME=$(date +%s)


    # ==========================================
    # Load Batch Into Hive
    # ==========================================

    rm -rf /tmp/hive_batch_logs

    mkdir -p /tmp/hive_batch_logs

    cp "$BATCH_FILE" /tmp/hive_batch_logs/


    # ==========================================
    # QUERY 1
    # ==========================================

    if [ "$RUN_QUERY1" = "1" ]
    then

        rm -f "$BATCH_OUTPUT_DIR/query1.tsv"

        beeline -u jdbc:hive2:/// \
        --silent=true \
        --showHeader=false \
        --outputformat=tsv2 \
        --hivevar run_id="$RUN_ID" \
        --hivevar batch_id="$BATCH_ID" \
        -f $PROJECT_ROOT/hive/query1.hql \
        > "$BATCH_OUTPUT_DIR/query1.tsv"


        python3 $PROJECT_ROOT/load_results.py \
        HIVE \
        query1 \
        "$BATCH_OUTPUT_DIR/query1.tsv" \
        "$BATCH_ID" \
        "$RUN_ID"

    fi


    # ==========================================
    # QUERY 2
    # ==========================================

    if [ "$RUN_QUERY2" = "1" ]
    then

        rm -f "$BATCH_OUTPUT_DIR/query2.tsv"

        beeline -u jdbc:hive2:/// \
        --silent=true \
        --showHeader=false \
        --outputformat=tsv2 \
        --hivevar run_id="$RUN_ID" \
        --hivevar batch_id="$BATCH_ID" \
        -f $PROJECT_ROOT/hive/query2.hql \
        > "$BATCH_OUTPUT_DIR/query2.tsv"


        python3 $PROJECT_ROOT/load_results.py \
        HIVE \
        query2 \
        "$BATCH_OUTPUT_DIR/query2.tsv" \
        "$BATCH_ID" \
        "$RUN_ID"

    fi


    # ==========================================
    # QUERY 3
    # ==========================================

    if [ "$RUN_QUERY3" = "1" ]
    then

        rm -f "$BATCH_OUTPUT_DIR/query3.tsv"

        beeline -u jdbc:hive2:/// \
        --silent=true \
        --showHeader=false \
        --outputformat=tsv2 \
        --hivevar run_id="$RUN_ID" \
        --hivevar batch_id="$BATCH_ID" \
        -f $PROJECT_ROOT/hive/query3.hql \
        > "$BATCH_OUTPUT_DIR/query3.tsv"


        python3 $PROJECT_ROOT/load_results.py \
        HIVE \
        query3 \
        "$BATCH_OUTPUT_DIR/query3.tsv" \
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

MALFORMED_COUNT=$(beeline -u jdbc:hive2:/// \
--silent=true \
--showHeader=false \
--outputformat=csv2 \
-e "
USE nasa_logs;

SELECT malformed_record_count
FROM malformed_summary;
" | tail -1)


# ==========================================
# End Metadata Logging
# ==========================================

python3 $PROJECT_ROOT/batch_end.py \
"$RUN_ID" \
"$TOTAL_RECORDS" \
"$MALFORMED_COUNT" \
"$TOTAL_BATCHES" \
"$TOTAL_RUNTIME"


echo "========================================="
echo "Hive Pipeline Completed Successfully"
echo "Outputs saved in output/hive/"
echo "Results loaded into PostgreSQL"
echo "========================================="