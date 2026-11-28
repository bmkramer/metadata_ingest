WITH TABLE AS (
SELECT

--- example variable shown

JSON_QUERY_ARRAY(col1, '$.contributions') as var,

FROM `sos-datasources.upload.upload_thoth_json_table`
),

TABLE_KEYS AS (
SELECT

JSON_KEYS(var) as keys

FROM TABLE,
UNNEST (var) as var
)

SELECT DISTINCT

key

FROM TABLE_KEYS,
UNNEST (keys) as key
ORDER BY key
