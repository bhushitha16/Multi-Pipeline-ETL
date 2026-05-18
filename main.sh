#!/bin/bash

set -e

cd "$(dirname "$0")"

clear

echo "========================================="
echo "Multi-Pipeline ETL and Reporting Tool"
echo "========================================="

echo "Select Pipeline:"
echo "1. Pig"
echo "2. Hive"
echo "3. MongoDB"
echo "4. MapReduce"

read -p "Enter choice: " PIPELINE_CHOICE

case $PIPELINE_CHOICE in

    1)
        PIPELINE="PIG"
        SCRIPT="pig/run_pig.sh"
        ;;

    2)
        PIPELINE="HIVE"
        SCRIPT="hive/run_hive.sh"
        ;;

    3)
        PIPELINE="MONGODB"
        SCRIPT="mongodb/run_mongo.sh"
        ;;

    4)
        PIPELINE="MAPREDUCE"
        SCRIPT="mapreduce/run_mapreduce.sh"
        ;;

    *)
        echo "Invalid pipeline selection"
        exit 1
        ;;

esac

clear

echo "========================================="
echo "Selected Pipeline: $PIPELINE"
echo "========================================="

echo "Select Query Execution Mode:"
echo "1. Query 1 Only"
echo "2. Query 2 Only"
echo "3. Query 3 Only"
echo "4. All Queries"

read -p "Enter choice: " QUERY_CHOICE

case $QUERY_CHOICE in

    1)
        export RUN_QUERY1=1
        export RUN_QUERY2=0
        export RUN_QUERY3=0
        ;;

    2)
        export RUN_QUERY1=0
        export RUN_QUERY2=1
        export RUN_QUERY3=0
        ;;

    3)
        export RUN_QUERY1=0
        export RUN_QUERY2=0
        export RUN_QUERY3=1
        ;;

    4)
        export RUN_QUERY1=1
        export RUN_QUERY2=1
        export RUN_QUERY3=1
        ;;

    *)
        echo "Invalid query selection"
        exit 1
        ;;

esac

clear

echo "========================================="
echo "Pipeline : $PIPELINE"
echo "========================================="

echo "Queries Selected:"

echo "Query1 -> $RUN_QUERY1"
echo "Query2 -> $RUN_QUERY2"
echo "Query3 -> $RUN_QUERY3"

echo "========================================="

bash "$SCRIPT"

echo "========================================="
echo "Pipeline Execution Finished"
echo "========================================="