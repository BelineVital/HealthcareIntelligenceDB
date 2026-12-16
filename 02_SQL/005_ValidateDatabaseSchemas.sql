SELECT
    schema_id,
    name AS SchemaName
FROM sys.schemas
WHERE name IN ('raw', 'audit', 'stg')
ORDER BY name;