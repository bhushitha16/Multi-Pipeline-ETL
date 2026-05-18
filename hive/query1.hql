USE nasa_logs;

SELECT

    log_date,

    status_code,

    COUNT(*) AS request_count,

    SUM(bytes_transferred) AS total_bytes

FROM batch_logs

WHERE status_code IS NOT NULL

GROUP BY log_date, status_code;