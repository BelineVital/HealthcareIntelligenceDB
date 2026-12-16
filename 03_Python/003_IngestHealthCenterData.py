# ============================================================
# Project: Healthcare Operational Intelligence
# Script: 003_IngestHealthCenterData.py
# Purpose: Ingest foundational health center and site data
# Source: HRSA Uniform Data System (UDS)
# ============================================================

from pathlib import Path
from uuid import uuid4

import pandas as pd
import pyodbc
import os

# Establish project directories
PROJECT_ROOT = Path(__file__).resolve().parent.parent
SOURCE_DIR = PROJECT_ROOT / "01_SourceData"

# Source configuration
SOURCE_FILE = SOURCE_DIR / "H80-2025.xlsx"
REPORTING_YEAR = 2025

# Database configuration
# Environment variables allow deployment across SQL Server instances.
SERVER = os.getenv("HIDB_SERVER", "localhost")
DATABASE = os.getenv("HIDB_DATABASE", "HealthcareIntelligenceDB")

TRUST_SERVER_CERTIFICATE = os.getenv(
    "HIDB_TRUST_SERVER_CERTIFICATE", "no"
).strip().lower()

if TRUST_SERVER_CERTIFICATE not in ("yes", "no"):
    raise ValueError(
        "HIDB_TRUST_SERVER_CERTIFICATE must be 'yes' or 'no'."
    )

CONNECTION_STRING = (
    "DRIVER={ODBC Driver 18 for SQL Server};"
    f"SERVER={SERVER};"
    f"DATABASE={DATABASE};"
    "Trusted_Connection=yes;"
    "Encrypt=yes;"
    f"TrustServerCertificate={TRUST_SERVER_CERTIFICATE};"
)

# Generate unique ingestion batch identifier
LOAD_BATCH_ID = str(uuid4())

# Define source-to-target mappings
TABLE_CONFIG = {
    "HealthCenterInfo": {
        "schema": "raw",
        "table": "HealthCenterInfo",
        "expected_rows": 1356,
        "expected_columns": 19
    },
    "HealthCenterSiteInfo": {
        "schema": "raw",
        "table": "HealthCenterSiteInfo",
        "expected_rows": 16675,
        "expected_columns": 24
    }
}

# Verify source availability
if not SOURCE_FILE.is_file():
    raise FileNotFoundError(
        f"Source workbook not found: {SOURCE_FILE}"
    )

# Display ingestion configuration
print("\nINGESTION CONFIGURATION")
print("=" * 70)
print(f"Source file: {SOURCE_FILE.name}")
print(f"Reporting year: {REPORTING_YEAR}")
print(f"Server: {SERVER}")
print(f"Database: {DATABASE}")
print(f"Batch ID: {LOAD_BATCH_ID}")

for worksheet, config in TABLE_CONFIG.items():
    print(f"\nSource worksheet: {worksheet}")
    print(f"Destination: {config['schema']}.{config['table']}")
    print(f"Expected rows: {config['expected_rows']:,}")
    print(f"Expected columns: {config['expected_columns']}")
    # ============================================================
# Source extraction
# ============================================================

def extract_worksheet(worksheet, config):

    # Identify the header row dynamically
    preview = pd.read_excel(
        SOURCE_FILE,
        sheet_name=worksheet,
        header=None,
        nrows=10,
        dtype=str,
        keep_default_na=False
    )

    header_index = None

    for index, row in preview.iterrows():
        if "BHCMISID" in row.values and "GrantNumber" in row.values:
            header_index = index
            break

    if header_index is None:
        raise ValueError(
            f"Header row not found in {worksheet}"
        )

    # Extract source data without automatic type conversion
    df = pd.read_excel(
        SOURCE_FILE,
        sheet_name=worksheet,
        header=header_index,
        dtype=str,
        keep_default_na=False
    )

    # Capture original Excel row numbers
    source_row_numbers = df.index + header_index + 2

    # Validate source dimensions
    if len(df) != config["expected_rows"]:
        raise ValueError(
            f"{worksheet}: Unexpected row count: {len(df)}"
        )

    if len(df.columns) != config["expected_columns"]:
        raise ValueError(
            f"{worksheet}: Unexpected column count: "
            f"{len(df.columns)}"
        )

    # Display extraction results
    print(f"\nWorksheet: {worksheet}")
    print(f"Excel header row: {header_index + 1}")
    print(f"First data row: {header_index + 2}")
    print(f"Rows extracted: {len(df):,}")
    print(f"Columns extracted: {len(df.columns)}")
    print("Dimension validation: PASSED")

    return df, source_row_numbers
# ============================================================
# Destination column validation
# ============================================================

SYSTEM_COLUMNS = {
    "RawRecordID",
    "SourceFileName",
    "SourceWorksheet",
    "SourceRowNumber",
    "SourceReportingYear",
    "LoadBatchID",
    "LoadedAtUTC"
}


def validate_destination_columns(connection, df, config):

    cursor = connection.cursor()

    cursor.execute(
        """
        SELECT COLUMN_NAME
        FROM INFORMATION_SCHEMA.COLUMNS
        WHERE TABLE_SCHEMA = ?
          AND TABLE_NAME = ?
        ORDER BY ORDINAL_POSITION
        """,
        config["schema"],
        config["table"]
    )

    destination_columns = [
        row[0]
        for row in cursor.fetchall()
        if row[0] not in SYSTEM_COLUMNS
    ]

    source_columns = df.columns.tolist()

    missing_columns = sorted(
        set(destination_columns) - set(source_columns)
    )

    unexpected_columns = sorted(
        set(source_columns) - set(destination_columns)
    )

    if missing_columns or unexpected_columns:
        raise ValueError(
            f"Column mapping failed for {config['table']}. "
            f"Missing: {missing_columns}. "
            f"Unexpected: {unexpected_columns}"
        )

    print(f"Destination columns: {len(destination_columns)}")
    print(f"Missing columns: {len(missing_columns)}")
    print(f"Unexpected columns: {len(unexpected_columns)}")
    print("Column mapping validation: PASSED")

    return destination_columns
# ============================================================
# Test extraction and destination mapping
# ============================================================

print("\nSOURCE AND DESTINATION VALIDATION")
print("=" * 70)

connection = pyodbc.connect(CONNECTION_STRING)

try:

    for worksheet, config in TABLE_CONFIG.items():

        df, source_row_numbers = extract_worksheet(
            worksheet,
            config
        )

        destination_columns = validate_destination_columns(
            connection,
            df,
            config
        )

    print("\nALL VALIDATION CHECKS PASSED")

finally:

    connection.close()
    print("Database connection closed.")
    # ============================================================
# Identifier preservation validation
# ============================================================

from openpyxl import load_workbook


def validate_identifier_formatting():

    workbook = load_workbook(
        SOURCE_FILE,
        read_only=True,
        data_only=True
    )

    identifier_config = {
        "HealthCenterInfo": [
            "BHCMISID",
            "GrantNumber",
            "HealthCenterZIPCode"
        ],
        "HealthCenterSiteInfo": [
            "BHCMISID",
            "GrantNumber",
            "SiteZIPCode",
            "MailingZIPCode",
            "MedicaidNumber",
            "MedicaidPharmNumber"
        ]
    }

    try:

        print("\nIDENTIFIER FORMATTING VALIDATION")
        print("=" * 70)

        for worksheet, fields in identifier_config.items():

            sheet = workbook[worksheet]

            headers = [
                cell.value
                for cell in next(sheet.iter_rows())
            ]

            print(f"\nWorksheet: {worksheet}")

            for field in fields:

                column_index = headers.index(field) + 1

                text_count = 0
                numeric_count = 0
                leading_zero_count = 0
                blank_count = 0
                numeric_formats = set()

                for row in sheet.iter_rows(
                    min_row=2,
                    min_col=column_index,
                    max_col=column_index
                ):

                    cell = row[0]
                    value = cell.value

                    if value is None or value == "":
                        blank_count += 1

                    elif isinstance(value, str):
                        text_count += 1

                        if value.startswith("0"):
                            leading_zero_count += 1

                    elif isinstance(value, (int, float)):
                        numeric_count += 1
                        numeric_formats.add(cell.number_format)

                print(f"\nField: {field}")
                print(f"Text values: {text_count:,}")
                print(f"Numeric values: {numeric_count:,}")
                print(f"Leading zero text values: "
                      f"{leading_zero_count:,}")
                print(f"Blank values: {blank_count:,}")
                print(f"Numeric formats: {numeric_formats}")

    finally:

        workbook.close()


validate_identifier_formatting()
# ============================================================
# Raw data insertion
# ============================================================

def insert_raw_records(
    connection,
    worksheet,
    config,
    df,
    source_row_numbers,
    destination_columns
):

    target = f"[{config['schema']}].[{config['table']}]"

    metadata_columns = [
        "SourceFileName",
        "SourceWorksheet",
        "SourceRowNumber",
        "SourceReportingYear",
        "LoadBatchID"
    ]

    insert_columns = metadata_columns + destination_columns

    column_list = ", ".join(
        f"[{column}]" for column in insert_columns
    )

    placeholders = ", ".join(
        "?" for column in insert_columns
    )

    insert_sql = f"""
        INSERT INTO {target}
        ({column_list})
        VALUES ({placeholders})
    """

    records = []

    # Align source values with destination column order
    ordered_df = df[destination_columns]

    for source_row, values in zip(
        source_row_numbers,
        ordered_df.itertuples(index=False, name=None)
    ):

        metadata = (
            SOURCE_FILE.name,
            worksheet,
            int(source_row),
            REPORTING_YEAR,
            LOAD_BATCH_ID
        )

        records.append(metadata + tuple(values))

    cursor = connection.cursor()

    try:

        cursor.executemany(insert_sql, records)

        # Reconcile inserted records by batch
        cursor.execute(
            f"""
            SELECT COUNT_BIG(*)
            FROM {target}
            WHERE LoadBatchID = ?
            """,
            LOAD_BATCH_ID
        )

        loaded_count = cursor.fetchone()[0]

        if loaded_count != len(df):
            raise ValueError(
                f"Reconciliation failed for {worksheet}. "
                f"Expected {len(df)}, loaded {loaded_count}"
            )

        print(f"\nTarget table: {target}")
        print(f"Source records: {len(df):,}")
        print(f"Inserted records: {loaded_count:,}")
        print("Record reconciliation: PASSED")

        return loaded_count

    finally:

        cursor.close()
# ============================================================
# Ingestion audit logging
# ============================================================

def start_ingestion_log(
    audit_connection,
    worksheet,
    config,
    source_count
):

    cursor = audit_connection.cursor()

    try:

        cursor.execute(
            """
            INSERT INTO audit.IngestionLog
            (
                LoadBatchID,
                SourceFileName,
                SourceWorksheet,
                SourceReportingYear,
                TargetSchema,
                TargetTable,
                SourceRowCount,
                LoadStatus
            )
            OUTPUT INSERTED.IngestionLogID
            VALUES (?, ?, ?, ?, ?, ?, ?, ?)
            """,
            LOAD_BATCH_ID,
            SOURCE_FILE.name,
            worksheet,
            REPORTING_YEAR,
            config["schema"],
            config["table"],
            source_count,
            "Started"
        )

        log_id = cursor.fetchone()[0]

        audit_connection.commit()

        return log_id

    except Exception:

        audit_connection.rollback()
        raise

    finally:

        cursor.close()


def complete_ingestion_log(
    connection,
    log_id,
    loaded_count
):

    cursor = connection.cursor()

    try:

        cursor.execute(
            """
            UPDATE audit.IngestionLog
            SET
                LoadedRowCount = ?,
                LoadCompletedAtUTC = SYSUTCDATETIME(),
                LoadStatus = 'Completed',
                ErrorMessage = NULL
            WHERE IngestionLogID = ?
              AND LoadStatus = 'Started'
            """,
            loaded_count,
            log_id
        )

        if cursor.rowcount != 1:
            raise RuntimeError(
                f"Audit completion failed for log {log_id}"
            )

    finally:

        cursor.close()


def fail_ingestion_log(
    audit_connection,
    log_id,
    error_message
):

    cursor = audit_connection.cursor()

    try:

        cursor.execute(
            """
            UPDATE audit.IngestionLog
            SET
                LoadedRowCount = 0,
                LoadCompletedAtUTC = SYSUTCDATETIME(),
                LoadStatus = 'Failed',
                ErrorMessage = ?
            WHERE IngestionLogID = ?
              AND LoadStatus = 'Started'
            """,
            str(error_message),
            log_id
        )

        audit_connection.commit()

    except Exception:

        audit_connection.rollback()
        raise

    finally:

        cursor.close()
# ============================================================
# Duplicate-load protection
# ============================================================

def validate_no_existing_load(
    connection,
    worksheet,
    config
):

    target = f"[{config['schema']}].[{config['table']}]"

    cursor = connection.cursor()

    try:

        cursor.execute(
            f"""
            SELECT COUNT_BIG(*)
            FROM {target} WITH (UPDLOCK, HOLDLOCK)
            WHERE SourceFileName = ?
              AND SourceWorksheet = ?
              AND SourceReportingYear = ?
            """,
            SOURCE_FILE.name,
            worksheet,
            REPORTING_YEAR
        )

        existing_count = cursor.fetchone()[0]

        if existing_count > 0:

            raise RuntimeError(
                f"Duplicate ingestion prevented: "
                f"{existing_count:,} existing records "
                f"found in {target} for "
                f"{SOURCE_FILE.name}, "
                f"reporting year {REPORTING_YEAR}."
            )

        print(f"\nTarget table: {target}")
        print(f"Existing source records: {existing_count:,}")
        print("Duplicate-load validation: PASSED")

    finally:

        cursor.close()
# ============================================================
# Ingestion orchestration and transaction management
# ============================================================

def run_ingestion():

    connection = None
    audit_connection = None

    audit_logs = {}
    prepared_data = {}
    loaded_counts = {}

    print("\nSTARTING INGESTION")
    print("=" * 70)
    print(f"Batch ID: {LOAD_BATCH_ID}")

    try:

        # Establish independent database connections
        connection = pyodbc.connect(
            CONNECTION_STRING,
            autocommit=False
        )

        audit_connection = pyodbc.connect(
            CONNECTION_STRING,
            autocommit=False
        )

        # Extract and validate all source worksheets
        for worksheet, config in TABLE_CONFIG.items():

            df, source_row_numbers = extract_worksheet(
                worksheet,
                config
            )

            destination_columns = validate_destination_columns(
                connection,
                df,
                config
            )

            prepared_data[worksheet] = (
                df,
                source_row_numbers,
                destination_columns
            )

        # Register ingestion attempts
        for worksheet, config in TABLE_CONFIG.items():

            df = prepared_data[worksheet][0]

            audit_logs[worksheet] = start_ingestion_log(
                audit_connection,
                worksheet,
                config,
                len(df)
            )

        # Validate duplicate-load protection
        for worksheet, config in TABLE_CONFIG.items():

            validate_no_existing_load(
                connection,
                worksheet,
                config
            )

        # Insert and reconcile raw records
        for worksheet, config in TABLE_CONFIG.items():

            df, source_row_numbers, destination_columns = (
                prepared_data[worksheet]
            )

            loaded_count = insert_raw_records(
                connection,
                worksheet,
                config,
                df,
                source_row_numbers,
                destination_columns
            )

            loaded_counts[worksheet] = loaded_count

            complete_ingestion_log(
                connection,
                audit_logs[worksheet],
                loaded_count
            )

        # Commit data and successful audit updates together
        connection.commit()

    except Exception as error:

        # Roll back the entire data transaction
        if connection is not None:
            connection.rollback()

        # Preserve failure details independently
        if audit_connection is not None:

            for worksheet, log_id in audit_logs.items():

                try:

                    fail_ingestion_log(
                        audit_connection,
                        log_id,
                        str(error)
                    )

                except Exception as audit_error:

                    print(
                        f"Audit logging error for "
                        f"{worksheet}: {audit_error}"
                    )

        print("\nINGESTION FAILED")
        print("=" * 70)
        print(f"Error: {error}")

        raise

    else:

        print("\nINGESTION COMPLETED SUCCESSFULLY")
        print("=" * 70)

        for worksheet, count in loaded_counts.items():

            print(f"{worksheet}: {count:,} records")

        print(
            f"Total records loaded: "
            f"{sum(loaded_counts.values()):,}"
        )

        print(f"Batch ID: {LOAD_BATCH_ID}")

    finally:

        if connection is not None:
            connection.close()

        if audit_connection is not None:
            audit_connection.close()

        print("Database connections closed.")
# ============================================================
# Script entry point
# ============================================================

if __name__ == "__main__":
    run_ingestion()