import psycopg2
from tabulate import tabulate

DB_CONFIG = {
    "dbname": "nasa_logs",
    "user": "postgres",
    "password": "Ikpop1611B$",
    "host": "localhost",
    "port": "5432"
}


def execute_query(cursor, title, query):
    print("\n" + "=" * 80)
    print(title)
    print("=" * 80)

    cursor.execute(query)
    rows = cursor.fetchall()

    if not rows:
        print("No data found.")
        return

    headers = [desc[0] for desc in cursor.description]
    print(tabulate(rows, headers=headers, tablefmt="grid"))


try:
    connection = psycopg2.connect(**DB_CONFIG)
    cursor = connection.cursor()

    # ------------------------------------------------------------------
    # Runtime Summary
    # ------------------------------------------------------------------
    runtime_query = """
    SELECT
        pipeline_name,
        batch_size,
        total_runtime_seconds,
        total_records_processed,
        malformed_record_count,
        average_batch_size
    FROM etl_run_metadata
    WHERE status = 'SUCCESS'
    ORDER BY batch_size DESC, total_runtime_seconds;
    """

    execute_query(
        cursor,
        "FINAL RUNTIME COMPARISON",
        runtime_query
    )

    # ------------------------------------------------------------------
    # Batch Metadata Summary
    # ------------------------------------------------------------------
    batch_query = """
    SELECT
        r.pipeline_name,
        r.batch_size,
        q.query_name,
        COUNT(*) AS batch_entries
    FROM etl_query_metadata q
    JOIN etl_run_metadata r
    ON q.run_id = r.run_id
    WHERE r.status = 'SUCCESS'
    GROUP BY r.pipeline_name, r.batch_size, q.query_name
    ORDER BY r.pipeline_name, r.batch_size, q.query_name;
    """

    execute_query(
        cursor,
        "BATCH METADATA SUMMARY",
        batch_query
    )

    # ------------------------------------------------------------------
    # Query Result Verification
    # ------------------------------------------------------------------
    verification_query = """
    SELECT 'query1' AS query_name,
           r.pipeline_name,
           r.batch_size,
           COUNT(*) AS total_rows
    FROM query1_results q1
    JOIN etl_run_metadata r
    ON q1.run_id = r.run_id
    WHERE r.status = 'SUCCESS'
    GROUP BY r.pipeline_name, r.batch_size

    UNION ALL

    SELECT 'query2',
           r.pipeline_name,
           r.batch_size,
           COUNT(*)
    FROM query2_results q2
    JOIN etl_run_metadata r
    ON q2.run_id = r.run_id
    WHERE r.status = 'SUCCESS'
    GROUP BY r.pipeline_name, r.batch_size

    UNION ALL

    SELECT 'query3',
           r.pipeline_name,
           r.batch_size,
           COUNT(*)
    FROM query3_results q3
    JOIN etl_run_metadata r
    ON q3.run_id = r.run_id
    WHERE r.status = 'SUCCESS'
    GROUP BY r.pipeline_name, r.batch_size

    ORDER BY query_name, pipeline_name, batch_size DESC;
    """

    execute_query(
        cursor,
        "QUERY RESULT VERIFICATION",
        verification_query
    )

    # ------------------------------------------------------------------
    # Detailed Run Information
    # ------------------------------------------------------------------
    detailed_query = """
    SELECT
        run_id,
        pipeline_name,
        batch_size,
        average_batch_size,
        total_records_processed,
        malformed_record_count,
        total_runtime_seconds,
        execution_timestamp,
        status
    FROM etl_run_metadata
    WHERE status = 'SUCCESS'
    ORDER BY pipeline_name, batch_size DESC;
    """

    execute_query(
        cursor,
        "DETAILED RUN METADATA",
        detailed_query
    )

    print("\n" + "=" * 80)
    print("REPORT GENERATION COMPLETED SUCCESSFULLY")
    print("=" * 80)

except Exception as error:
    print("Error while generating report:")
    print(error)

finally:
    if 'cursor' in locals():
        cursor.close()

    if 'connection' in locals():
        connection.close()
