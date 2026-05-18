CREATE DATABASE IF NOT EXISTS nasa_logs;

USE nasa_logs;


-- ==========================================
-- Raw Log Table
-- ==========================================

DROP TABLE IF EXISTS raw_logs;

CREATE EXTERNAL TABLE raw_logs (
    line STRING
)
STORED AS TEXTFILE
LOCATION 'file:///mnt/c/hadoop-work/project/data/';


-- ==========================================
-- Parsed Temporary Table
-- ==========================================

DROP TABLE IF EXISTS parsed_temp;

CREATE TABLE parsed_temp AS

SELECT

    regexp_extract(
        line,
        '^(\\S+) \\S+ \\S+ \\[([^:]+):([0-9]{2}):[0-9]{2}:[0-9]{2} [^\\]]+\\] "([A-Z]+) ([^ ]+) ([^"]+)" ([0-9]{3}) (\\S+)$',
        1
    ) AS host,

    regexp_extract(
        line,
        '^(\\S+) \\S+ \\S+ \\[([^:]+):([0-9]{2}):[0-9]{2}:[0-9]{2} [^\\]]+\\] "([A-Z]+) ([^ ]+) ([^"]+)" ([0-9]{3}) (\\S+)$',
        2
    ) AS log_date,

    regexp_extract(
        line,
        '^(\\S+) \\S+ \\S+ \\[([^:]+):([0-9]{2}):[0-9]{2}:[0-9]{2} [^\\]]+\\] "([A-Z]+) ([^ ]+) ([^"]+)" ([0-9]{3}) (\\S+)$',
        3
    ) AS log_hour,

    regexp_extract(
        line,
        '^(\\S+) \\S+ \\S+ \\[([^:]+):([0-9]{2}):[0-9]{2}:[0-9]{2} [^\\]]+\\] "([A-Z]+) ([^ ]+) ([^"]+)" ([0-9]{3}) (\\S+)$',
        4
    ) AS method,

    regexp_extract(
        line,
        '^(\\S+) \\S+ \\S+ \\[([^:]+):([0-9]{2}):[0-9]{2}:[0-9]{2} [^\\]]+\\] "([A-Z]+) ([^ ]+) ([^"]+)" ([0-9]{3}) (\\S+)$',
        5
    ) AS resource_path,

    regexp_extract(
        line,
        '^(\\S+) \\S+ \\S+ \\[([^:]+):([0-9]{2}):[0-9]{2}:[0-9]{2} [^\\]]+\\] "([A-Z]+) ([^ ]+) ([^"]+)" ([0-9]{3}) (\\S+)$',
        6
    ) AS protocol_version,

    CAST(
        regexp_extract(
            line,
            '^(\\S+) \\S+ \\S+ \\[([^:]+):([0-9]{2}):[0-9]{2}:[0-9]{2} [^\\]]+\\] "([A-Z]+) ([^ ]+) ([^"]+)" ([0-9]{3}) (\\S+)$',
            7
        ) AS INT
    ) AS status_code,

    CASE
        WHEN regexp_extract(
            line,
            '^(\\S+) \\S+ \\S+ \\[([^:]+):([0-9]{2}):[0-9]{2}:[0-9]{2} [^\\]]+\\] "([A-Z]+) ([^ ]+) ([^"]+)" ([0-9]{3}) (\\S+)$',
            8
        ) = '-'
        THEN 0

        ELSE CAST(
            regexp_extract(
                line,
                '^(\\S+) \\S+ \\S+ \\[([^:]+):([0-9]{2}):[0-9]{2}:[0-9]{2} [^\\]]+\\] "([A-Z]+) ([^ ]+) ([^"]+)" ([0-9]{3}) (\\S+)$',
                8
            ) AS BIGINT
        )
    END AS bytes_transferred

FROM raw_logs;


-- ==========================================
-- Valid Parsed Logs
-- ==========================================

DROP TABLE IF EXISTS parsed_logs;

CREATE TABLE parsed_logs AS

SELECT *

FROM parsed_temp

WHERE
    host IS NOT NULL
    AND host != ''

    AND log_date IS NOT NULL
    AND log_date != ''

    AND log_hour IS NOT NULL
    AND log_hour != ''

    AND method IS NOT NULL
    AND method != ''

    AND resource_path IS NOT NULL
    AND resource_path != ''

    AND protocol_version IS NOT NULL
    AND protocol_version != ''

    AND log_date RLIKE '^\\d{2}/\\w{3}/\\d{4}$'

    AND log_hour RLIKE '^\\d{2}$'

    AND status_code IS NOT NULL

    AND status_code >= 100
    AND status_code <= 599;


-- ==========================================
-- Malformed Logs
-- ==========================================

DROP TABLE IF EXISTS malformed_logs;

CREATE TABLE malformed_logs AS

SELECT *

FROM parsed_temp

WHERE
    host IS NULL
    OR host = ''

    OR log_date IS NULL
    OR log_date = ''

    OR log_hour IS NULL
    OR log_hour = ''

    OR method IS NULL
    OR method = ''

    OR resource_path IS NULL
    OR resource_path = ''

    OR protocol_version IS NULL
    OR protocol_version = ''

    OR NOT(log_date RLIKE '^\\d{2}/\\w{3}/\\d{4}$')

    OR NOT(log_hour RLIKE '^\\d{2}$')

    OR status_code IS NULL

    OR status_code < 100
    OR status_code > 599;


-- ==========================================
-- Malformed Summary
-- ==========================================

DROP TABLE IF EXISTS malformed_summary;

CREATE TABLE malformed_summary AS

SELECT
    COUNT(*) AS malformed_record_count

FROM malformed_logs;


-- ==========================================
-- Temporary Batch Table
-- ==========================================

DROP TABLE IF EXISTS batch_logs;

CREATE EXTERNAL TABLE batch_logs (

    host STRING,

    log_date STRING,

    log_hour STRING,

    method STRING,

    resource_path STRING,

    protocol_version STRING,

    status_code INT,

    bytes_transferred BIGINT

)

ROW FORMAT DELIMITED

FIELDS TERMINATED BY '\t'

STORED AS TEXTFILE

LOCATION '/tmp/hive_batch_logs';


-- ==========================================
-- Query 1 Results
-- ==========================================

DROP TABLE IF EXISTS query1_results;

CREATE TABLE query1_results (

    run_id INT,

    pipeline_name STRING,

    batch_id INT,

    query_name STRING,

    log_date STRING,

    status_code INT,

    request_count BIGINT,

    total_bytes BIGINT,

    execution_timestamp TIMESTAMP

)

ROW FORMAT DELIMITED

FIELDS TERMINATED BY ',';


-- ==========================================
-- Query 2 Results
-- ==========================================

DROP TABLE IF EXISTS query2_results;

CREATE TABLE query2_results (

    run_id INT,

    pipeline_name STRING,

    batch_id INT,

    query_name STRING,

    resource_path STRING,

    request_count BIGINT,

    total_bytes BIGINT,

    distinct_host_count BIGINT,

    execution_timestamp TIMESTAMP

)

ROW FORMAT DELIMITED

FIELDS TERMINATED BY ',';


-- ==========================================
-- Query 3 Results
-- ==========================================

DROP TABLE IF EXISTS query3_results;

CREATE TABLE query3_results (

    run_id INT,

    pipeline_name STRING,

    batch_id INT,

    query_name STRING,

    log_date STRING,

    log_hour STRING,

    error_request_count BIGINT,

    total_request_count BIGINT,

    error_rate DOUBLE,

    distinct_error_hosts BIGINT,

    execution_timestamp TIMESTAMP

)

ROW FORMAT DELIMITED

FIELDS TERMINATED BY ',';