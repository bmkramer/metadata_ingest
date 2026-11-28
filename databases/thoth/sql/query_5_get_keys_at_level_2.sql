WITH TABLE AS (
SELECT

JSON_QUERY_ARRAY(col1, '$.contributions') as var_array,

FROM `sos-datasources.upload.upload_thoth_json_table`
),

TABLE_ARRAY AS (

SELECT

JSON_QUERY_ARRAY(var_array, '$.affiliations') as var,

FROM TABLE,
UNNEST(var_array) as var_array
),

TABLE_KEYS AS (
SELECT

JSON_KEYS(var) as keys

FROM TABLE_ARRAY,
UNNEST (var) as var
)

SELECT DISTINCT

key

FROM TABLE_KEYS,
UNNEST (keys) as key
ORDER BY key