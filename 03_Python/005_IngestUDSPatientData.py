# Project: Healthcare Operational Intelligence
# Script: 005_IngestUDSPatientData.py | Phase 05B.1 | v1.0
# Preserve primary UDS patient worksheets; no business transformations.
from pathlib import Path
from uuid import uuid4
from collections import Counter
from openpyxl import load_workbook
import pyodbc
import os

PROJECT_ROOT = Path(__file__).resolve().parent.parent
SOURCE_FILE = PROJECT_ROOT / '01_SourceData' / 'H80-2025.xlsx'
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

TABLE_CONFIG = {'Table3A': ('PatientTable3A', 80),
                'Table3B': ('PatientTable3B', 157),
                'Table4': ('PatientTable4', 60)}
EXPECTED_ROWS = 1356
SYSTEM_COLUMNS = ['RawRecordID', 'SourceFileName', 'SourceWorksheet',
                  'SourceRowNumber', 'SourceReportingYear', 'LoadBatchID', 'LoadedAtUTC']
METADATA = SYSTEM_COLUMNS[1:5]

def quote(name):
    return '[' + name.replace(']', ']]') + ']'

def raw_value(cell, identifier=False):
    if cell.data_type in ('f', 'e'):
        raise ValueError(f'Unexpected formula or Excel error at {cell.coordinate}')
    value = cell.value
    if value is None:
        return None
    if identifier and not isinstance(value, str):
        raise ValueError(f'Non-text identifier at {cell.coordinate}; inspect source formatting')
    return value if isinstance(value, str) else str(value)

def extract():
    prepared = {}
    book = load_workbook(SOURCE_FILE, read_only=True, data_only=False)
    try:
        cover = list(book['Coversheet'].iter_rows(min_row=1, max_row=2, values_only=True))
        if int(cover[1][cover[0].index('ReportingYear')]) != REPORTING_YEAR:
            raise ValueError('Coversheet reporting year mismatch')
        if int(cover[1][cover[0].index('TotalNumberOfHealthCenters')]) != EXPECTED_ROWS:
            raise ValueError('Coversheet organization count mismatch')
        for sheet, (table, width) in TABLE_CONFIG.items():
            ws = book[sheet]
            rows = iter(ws.iter_rows())
            headers = [c.value for c in next(rows)]
            while headers and headers[-1] is None:
                headers.pop()
            if (len(headers) != width or any(not isinstance(h, str) or not h for h in headers)
                    or len(set(headers)) != width or headers[:2] != ['BHCMISID', 'GrantNumber']):
                raise ValueError(f'{sheet}: unexpected field-code header')
            descriptions = next(rows)
            if not any(c.value is not None for c in descriptions[2:width]):
                raise ValueError(f'{sheet}: missing description header')
            records = []
            for rownum, cells in enumerate(rows, 3):
                if all(c.value is None for c in cells):
                    continue
                if any(c.value is not None for c in cells[width:]):
                    raise ValueError(f'{sheet}: extra values on row {rownum}')
                values = tuple(raw_value(c, i < 2) for i, c in enumerate(cells[:width]))
                if len(values) != width or not all(v and v.strip() for v in values[:2]):
                    raise ValueError(f'{sheet}: missing fields or identifiers on row {rownum}')
                records.append((SOURCE_FILE.name, sheet, rownum, REPORTING_YEAR) + values)
            if len(records) != EXPECTED_ROWS or len({r[4].strip() for r in records}) != EXPECTED_ROWS:
                raise ValueError(f'{sheet}: row count or identifier uniqueness mismatch')
            prepared[sheet] = (table, headers, records)
            print(f'{sheet}: {len(records):,} rows | {width} fields | source validation PASS')
    finally:
        book.close()
    return prepared

def validate_columns(cur, table, headers):
    cur.execute('''SELECT COLUMN_NAME, DATA_TYPE, CHARACTER_MAXIMUM_LENGTH, IS_NULLABLE
                   FROM INFORMATION_SCHEMA.COLUMNS WHERE TABLE_SCHEMA='raw' AND TABLE_NAME=?
                   ORDER BY ORDINAL_POSITION''', table)
    cols = cur.fetchall()
    if [r[0] for r in cols] != SYSTEM_COLUMNS + headers:
        raise ValueError(f'{table}: destination column mapping mismatch')
    if any(tuple(r[1:]) != ('nvarchar', -1, 'YES') for r in cols[7:]):
        raise ValueError(f'{table}: unexpected raw business column type')

def read_target(cur, table, headers):
    # Exclusive table lock held until commit/rollback; serialize this small V1 load.
    columns = ', '.join(map(quote, METADATA + headers + ['LoadBatchID']))
    cur.execute(f'SELECT {columns} FROM raw.{quote(table)} WITH (TABLOCKX, HOLDLOCK)')
    return [tuple(r) for r in cur.fetchall()]

def matches(existing, records):
    return Counter(r[:-1] for r in existing) == Counter(records)

def start_log(cur, batch, sheet, table, count):
    cur.execute('''INSERT INTO audit.IngestionLog
        (LoadBatchID, SourceFileName, SourceWorksheet, SourceReportingYear,
         TargetSchema, TargetTable, SourceRowCount, LoadStatus)
        OUTPUT INSERTED.IngestionLogID VALUES (?, ?, ?, ?, 'raw', ?, ?, 'Started')''',
        batch, SOURCE_FILE.name, sheet, REPORTING_YEAR, table, count)
    return cur.fetchone()[0]

def run_ingestion():
    prepared = extract()
    batch = str(uuid4())
    connection = audit = None
    logs = {}
    committed = False
    try:
        connection = pyodbc.connect(CONNECTION_STRING, autocommit=False)
        cur = connection.cursor()
        cur.execute('SET XACT_ABORT ON; SET LOCK_TIMEOUT 60000; SET NOCOUNT OFF;')
        existing = {}
        for sheet, (table, headers, records) in prepared.items():
            validate_columns(cur, table, headers)
            existing[sheet] = read_target(cur, table, headers)
            print(f'{table}: {len(existing[sheet]):,} existing records')
        if any(existing.values()):
            if not all(matches(existing[s], p[2]) for s, p in prepared.items()):
                raise RuntimeError('Partial or conflicting existing raw population; no changes made')
            batches = {str(r[-1]) for rows in existing.values() for r in rows}
            if len(batches) != 1:
                raise RuntimeError('Existing records do not share one batch')
            prior_batch = next(iter(batches))
            cur.execute('''SELECT SourceWorksheet, TargetTable, SourceRowCount, LoadedRowCount,
                LoadStatus, SourceFileName, SourceReportingYear, TargetSchema
                FROM audit.IngestionLog WHERE LoadBatchID=?''', prior_batch)
            actual = Counter(tuple(r) for r in cur.fetchall())
            expected = Counter((s, p[0], len(p[2]), len(p[2]), 'Completed', SOURCE_FILE.name,
                                REPORTING_YEAR, 'raw') for s, p in prepared.items())
            if actual != expected:
                raise RuntimeError('Existing audit records do not reconcile')
            connection.rollback()
            print(f'IDENTICAL REPEAT: 0 records inserted | original batch {prior_batch}')
            return
        audit = pyodbc.connect(CONNECTION_STRING, autocommit=False)
        ac = audit.cursor()
        for sheet, (table, headers, records) in prepared.items():
            log_id = start_log(ac, batch, sheet, table, len(records))
            audit.commit()
            logs[sheet] = log_id
        for sheet, (table, headers, records) in prepared.items():
            columns = METADATA + headers + ['LoadBatchID']
            sql = f'INSERT INTO raw.{quote(table)} ({", ".join(map(quote, columns))}) VALUES ({", ".join(["?"] * len(columns))})'
            cur.executemany(sql, [r + (batch,) for r in records])
            stored = read_target(cur, table, headers)
            if not matches(stored, records) or any(str(r[-1]).lower() != batch.lower() for r in stored):
                raise RuntimeError(f'{sheet}: full raw value reconciliation failed')
            cur.execute('''UPDATE audit.IngestionLog SET LoadedRowCount=?,
                LoadCompletedAtUTC=SYSUTCDATETIME(), LoadStatus='Completed', ErrorMessage=NULL
                WHERE IngestionLogID=? AND LoadStatus='Started' ''', len(records), logs[sheet])
            if cur.rowcount != 1:
                raise RuntimeError(f'{sheet}: audit completion failed')
            print(f'{sheet}: {len(records):,} records reconciled | PASS (pending commit)')
        connection.commit()
        committed = True
        print(f'INGESTION COMPLETED SUCCESSFULLY | 4,068 records | Batch ID: {batch}')
    except BaseException as error:
        if connection is not None and not committed:
            connection.rollback()
        if audit is not None and not committed:
            audit.rollback()
            for log_id in logs.values():
                try:
                    audit.cursor().execute('''UPDATE audit.IngestionLog SET LoadedRowCount=0,
                        LoadCompletedAtUTC=SYSUTCDATETIME(), LoadStatus='Failed', ErrorMessage=?
                        WHERE IngestionLogID=? AND LoadStatus='Started' ''', str(error), log_id)
                    audit.commit()
                except Exception as audit_error:
                    audit.rollback()
                    print(f'Audit failure update error: {audit_error}')
        print(f'INGESTION FAILED: {error}')
        raise
    finally:
        if connection is not None:
            connection.close()
        if audit is not None:
            audit.close()

if __name__ == '__main__':
    run_ingestion()
