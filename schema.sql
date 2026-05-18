CREATE TABLE IF NOT EXISTS etl_run_metadata (
    run_id SERIAL PRIMARY KEY,
    pipeline_name VARCHAR(50) NOT NULL,
    batch_size BIGINT NOT NULL,
    average_batch_size DOUBLE PRECISION,
    total_records_processed BIGINT,
    malformed_record_count BIGINT,
    total_runtime_seconds DOUBLE PRECISION,
    execution_timestamp TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    status VARCHAR(20)
);

CREATE TABLE IF NOT EXISTS etl_query_metadata (
    metadata_id SERIAL PRIMARY KEY,
    run_id INTEGER REFERENCES etl_run_metadata(run_id) ON DELETE CASCADE,
    query_name VARCHAR(50),
    batch_id INTEGER,
    records_processed BIGINT,
    execution_timestamp TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);


CREATE TABLE IF NOT EXISTS query1_results (
    result_id SERIAL PRIMARY KEY,
    run_id INTEGER REFERENCES etl_run_metadata(run_id) ON DELETE CASCADE,
    log_date DATE,
    status_code INTEGER,
    request_count BIGINT,
    total_bytes BIGINT
);

CREATE TABLE IF NOT EXISTS query2_results (
    result_id SERIAL PRIMARY KEY,
    run_id INTEGER REFERENCES etl_run_metadata(run_id) ON DELETE CASCADE,
    resource_path TEXT,
    request_count BIGINT,
    total_bytes BIGINT,
    distinct_host_count BIGINT
);


CREATE TABLE IF NOT EXISTS query3_results (
    result_id SERIAL PRIMARY KEY,
    run_id INTEGER REFERENCES etl_run_metadata(run_id) ON DELETE CASCADE,
    log_date DATE,
    log_hour INTEGER,
    error_request_count BIGINT,
    total_request_count BIGINT,
    error_rate DOUBLE PRECISION,
    distinct_error_hosts BIGINT
);