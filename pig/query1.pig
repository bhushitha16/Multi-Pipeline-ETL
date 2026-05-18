-- query1.pig
-- Record-Based Daily Traffic Summary

records = LOAD '$INPUT'
USING PigStorage('\t') AS (

    host:chararray,

    log_date:chararray,

    log_hour:chararray,

    method:chararray,

    resource_path:chararray,

    protocol_version:chararray,

    status_code:int,

    bytes_transferred:long
);


-- ==========================================
-- Valid Status Codes Only
-- ==========================================

filtered = FILTER records BY

    status_code IS NOT NULL

    AND status_code >= 100

    AND status_code <= 599;


-- ==========================================
-- Grouping
-- ==========================================

grouped = GROUP filtered BY (log_date, status_code);


result = FOREACH grouped GENERATE

    group.log_date AS log_date,

    group.status_code AS status_code,

    COUNT(filtered) AS request_count,

    (
        (SUM(filtered.bytes_transferred) IS NULL)
        ? 0L
        : SUM(filtered.bytes_transferred)
    ) AS total_bytes;


ordered = ORDER result BY log_date, status_code;


STORE ordered
INTO '$OUTPUT'
USING PigStorage('\t');