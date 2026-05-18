USE nasa_logs;

SELECT

    resource_path,

    COUNT(*) AS request_count,

    SUM(bytes_transferred) AS total_bytes,

    COUNT(DISTINCT host) AS distinct_host_count

FROM batch_logs

WHERE resource_path IS NOT NULL
AND resource_path != ''

GROUP BY resource_path

ORDER BY request_count DESC

LIMIT 20;