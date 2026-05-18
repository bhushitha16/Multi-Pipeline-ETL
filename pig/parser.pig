-- parser.pig
-- Parses raw NASA web logs into structured fields
-- Handles malformed records separately

raw_logs = LOAD '$INPUT'
USING TextLoader() AS (line:chararray);

-- ==========================================
-- Regex Parsing
-- ==========================================

parsed = FOREACH raw_logs GENERATE

    REGEX_EXTRACT(
        line,
        '^(\\S+) \\S+ \\S+ \\[([^:]+):([0-9]{2}):[0-9]{2}:[0-9]{2} [^\\]]+\\] "([A-Z]+) ([^ ]+) ([^"]+)" ([0-9]{3}) (\\S+)$',
        1
    ) AS host:chararray,

    REGEX_EXTRACT(
        line,
        '^(\\S+) \\S+ \\S+ \\[([^:]+):([0-9]{2}):[0-9]{2}:[0-9]{2} [^\\]]+\\] "([A-Z]+) ([^ ]+) ([^"]+)" ([0-9]{3}) (\\S+)$',
        2
    ) AS log_date:chararray,

    REGEX_EXTRACT(
        line,
        '^(\\S+) \\S+ \\S+ \\[([^:]+):([0-9]{2}):[0-9]{2}:[0-9]{2} [^\\]]+\\] "([A-Z]+) ([^ ]+) ([^"]+)" ([0-9]{3}) (\\S+)$',
        3
    ) AS log_hour:chararray,

    REGEX_EXTRACT(
        line,
        '^(\\S+) \\S+ \\S+ \\[([^:]+):([0-9]{2}):[0-9]{2}:[0-9]{2} [^\\]]+\\] "([A-Z]+) ([^ ]+) ([^"]+)" ([0-9]{3}) (\\S+)$',
        4
    ) AS method:chararray,

    REGEX_EXTRACT(
        line,
        '^(\\S+) \\S+ \\S+ \\[([^:]+):([0-9]{2}):[0-9]{2}:[0-9]{2} [^\\]]+\\] "([A-Z]+) ([^ ]+) ([^"]+)" ([0-9]{3}) (\\S+)$',
        5
    ) AS resource_path:chararray,

    REGEX_EXTRACT(
        line,
        '^(\\S+) \\S+ \\S+ \\[([^:]+):([0-9]{2}):[0-9]{2}:[0-9]{2} [^\\]]+\\] "([A-Z]+) ([^ ]+) ([^"]+)" ([0-9]{3}) (\\S+)$',
        6
    ) AS protocol_version:chararray,

    REGEX_EXTRACT(
        line,
        '^(\\S+) \\S+ \\S+ \\[([^:]+):([0-9]{2}):[0-9]{2}:[0-9]{2} [^\\]]+\\] "([A-Z]+) ([^ ]+) ([^"]+)" ([0-9]{3}) (\\S+)$',
        7
    ) AS status_code_raw:chararray,

    REGEX_EXTRACT(
        line,
        '^(\\S+) \\S+ \\S+ \\[([^:]+):([0-9]{2}):[0-9]{2}:[0-9]{2} [^\\]]+\\] "([A-Z]+) ([^ ]+) ([^"]+)" ([0-9]{3}) (\\S+)$',
        8
    ) AS bytes_raw:chararray;

-- ==========================================
-- Cleaning + Type Conversion
-- ==========================================

cleaned = FOREACH parsed GENERATE

    host,

    log_date,

    log_hour,

    method,

    resource_path,

    protocol_version,

    (int)status_code_raw AS status_code,

    (
        (bytes_raw IS NULL)
        OR
        (bytes_raw matches '-')
        ? 0L
        : (long)bytes_raw
    ) AS bytes_transferred,

    status_code_raw;

-- ==========================================
-- Strict Validation
-- ==========================================

valid_records = FILTER cleaned BY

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

    AND log_date matches '\\d{2}/\\w{3}/\\d{4}'

    AND log_hour matches '\\d{2}'

    AND status_code IS NOT NULL

    AND status_code >= 100
    AND status_code <= 599;

malformed_records = FILTER cleaned BY

    host IS NULL
    OR host == ''

    OR log_date IS NULL
    OR log_date == ''

    OR log_hour IS NULL
    OR log_hour == ''

    OR method IS NULL
    OR method == ''

    OR resource_path IS NULL
    OR resource_path == ''

    OR protocol_version IS NULL
    OR protocol_version == ''

    OR NOT(log_date matches '\\d{2}/\\w{3}/\\d{4}')

    OR NOT(log_hour matches '\\d{2}')

    OR status_code IS NULL

    OR status_code < 100
    OR status_code > 599;

-- ==========================================
-- Final Parsed Output
-- ==========================================

final_records = FOREACH valid_records GENERATE

    host,

    log_date,

    log_hour,

    method,

    resource_path,

    protocol_version,

    status_code,

    bytes_transferred;

-- ==========================================
-- Malformed Summary
-- ==========================================

malformed_with_flag = FOREACH malformed_records GENERATE 1 AS flag;

malformed_group = GROUP malformed_with_flag ALL;

malformed_count = FOREACH malformed_group GENERATE

    COUNT(malformed_with_flag) AS malformed_record_count;

-- ==========================================
-- Store Outputs
-- ==========================================

STORE final_records
INTO '$OUTPUT'
USING PigStorage('\t');

STORE malformed_records
INTO '../output/pig/malformed_records'
USING PigStorage('\t');

STORE malformed_count
INTO '../output/pig/malformed_summary'
USING PigStorage('\t');