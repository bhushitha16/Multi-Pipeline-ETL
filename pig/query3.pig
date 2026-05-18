-- query3.pig
-- Record-Based Hourly Error Analysis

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
-- Group By Date + Hour
-- ==========================================

grouped = GROUP records BY (log_date, log_hour);


result = FOREACH grouped {

    error_records = FILTER records BY

        status_code >= 400

        AND status_code <= 599;


    error_hosts = DISTINCT error_records.host;


    total_requests = COUNT(records);

    error_requests = COUNT(error_records);


    GENERATE

        group.log_date AS log_date,

        group.log_hour AS log_hour,

        error_requests AS error_request_count,

        total_requests AS total_request_count,

        (
            total_requests == 0
            ? 0.0
            : (double)error_requests / total_requests
        ) AS error_rate,

        COUNT(error_hosts) AS distinct_error_hosts;
};


ordered = ORDER result BY log_date, log_hour;


STORE ordered
INTO '$OUTPUT'
USING PigStorage('\t');