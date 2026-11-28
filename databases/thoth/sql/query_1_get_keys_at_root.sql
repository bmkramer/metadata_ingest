WITH TABLE AS (
SELECT

--- use variable name assigned in query 0

JSON_KEYS(col1) as keys

FROM `sos-datasources.upload.upload_thoth_json_table`
)

SELECT DISTINCT

key

FROM TABLE,
UNNEST (keys) as key
ORDER BY key