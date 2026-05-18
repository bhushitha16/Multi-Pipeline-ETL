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
# Start MongoDB Automatically
# ==========================================

echo "========================================="
echo "Starting MongoDB Service"
echo "========================================="

sudo systemctl start mongod


# ==========================================
# Cleanup Outputs
# ==========================================

mkdir -p ../output/mongodb

rm -rf ../output/mongodb/*


echo "========================================="
echo "Starting MongoDB Pipeline"
echo "========================================="


# ==========================================
# PostgreSQL Metadata Logging
# ==========================================

RUN_ID=$(python3 ../batch_start.py MONGODB "$BATCH_SIZE")

echo "Run ID: $RUN_ID"


# ==========================================
# Runtime Tracking
# ==========================================

PIPELINE_START_TIME=$(date +%s)

TOTAL_RECORDS=0

TOTAL_BATCHES=0


# ==========================================
# Load Logs Into MongoDB
# ==========================================

echo "========================================="
echo "Loading Logs Into MongoDB"
echo "========================================="

python3 load_logs.py "$BATCH_SIZE"


# ==========================================
# Get Total Batch Count
# ==========================================

TOTAL_BATCHES=$(mongosh --quiet --eval "

db = db.getSiblingDB('nasa_logs');

db.parsed_logs.distinct('batch_id').length;
")


# ==========================================
# Process Each Batch
# ==========================================

BATCH_ID=1

while [ $BATCH_ID -le $TOTAL_BATCHES ]
do

echo "========================================="
echo "Processing Batch $BATCH_ID"
echo "========================================="

BATCH_OUTPUT_DIR="../output/mongodb/batch_${BATCH_ID}"

mkdir -p "$BATCH_OUTPUT_DIR"

START_TIME=$(date +%s)


# ==========================================
# QUERY 1
# ==========================================

if [ "$RUN_QUERY1" = "1" ]
then

    rm -f "$BATCH_OUTPUT_DIR/query1.json"

    mongosh --quiet \
        --eval "var BATCH_ID='$BATCH_ID';" \
        --file query1.js \
        > "$BATCH_OUTPUT_DIR/query1.json"


    python3 ../load_results.py \
    MONGODB \
    query1 \
    "$BATCH_OUTPUT_DIR/query1.json" \
    "$BATCH_ID" \
    "$RUN_ID"

fi


# ==========================================
# QUERY 2
# ==========================================

if [ "$RUN_QUERY2" = "1" ]
then

    rm -f "$BATCH_OUTPUT_DIR/query2.json"

    mongosh --quiet \
        --eval "var BATCH_ID='$BATCH_ID';" \
        --file query2.js \
        > "$BATCH_OUTPUT_DIR/query2.json"


    python3 ../load_results.py \
    MONGODB \
    query2 \
    "$BATCH_OUTPUT_DIR/query2.json" \
    "$BATCH_ID" \
    "$RUN_ID"

fi


# ==========================================
# QUERY 3
# ==========================================

if [ "$RUN_QUERY3" = "1" ]
then

    rm -f "$BATCH_OUTPUT_DIR/query3.json"

    mongosh --quiet \
        --eval "var BATCH_ID='$BATCH_ID';" \
        --file query3.js \
        > "$BATCH_OUTPUT_DIR/query3.json"


    python3 ../load_results.py \
    MONGODB \
    query3 \
    "$BATCH_OUTPUT_DIR/query3.json" \
    "$BATCH_ID" \
    "$RUN_ID"

fi


END_TIME=$(date +%s)

RUNTIME=$((END_TIME - START_TIME))

echo "Batch $BATCH_ID completed in $RUNTIME seconds"


# ==========================================
# Count Records Processed
# ==========================================

RECORDS=$(mongosh --quiet --eval "

db = db.getSiblingDB('nasa_logs');

db.parsed_logs.countDocuments({
    batch_id: $BATCH_ID
});
")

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

MALFORMED_COUNT=$(mongosh --quiet --eval "

db = db.getSiblingDB('nasa_logs');

db.malformed_logs.countDocuments();
")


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
echo "MongoDB Pipeline Completed Successfully"
echo "Outputs saved in ../output/mongodb/"
echo "Results loaded into PostgreSQL"
echo "========================================="