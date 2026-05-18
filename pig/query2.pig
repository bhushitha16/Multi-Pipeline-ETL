-- query2.pig
-- Record-Based Top Requested Resources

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
-- Valid Resources Only
-- ==========================================

filtered = FILTER records BY

    resource_path IS NOT NULL

    AND resource_path != '';


-- ==========================================
-- Grouping
-- ==========================================

grouped = GROUP filtered BY resource_path;


aggregated = FOREACH grouped {

    unique_hosts = DISTINCT filtered.host;

    GENERATE

        group AS resource_path,

        COUNT(filtered) AS request_count,

        (
            (SUM(filtered.bytes_transferred) IS NULL)
            ? 0L
            : SUM(filtered.bytes_transferred)
        ) AS total_bytes,

        COUNT(unique_hosts) AS distinct_host_count;
};


ordered = ORDER aggregated BY request_count DESC;


top20 = LIMIT ordered 20;


STORE top20
INTO '$OUTPUT'
USING PigStorage('\t');