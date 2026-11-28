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
)

SELECT

--- for nested variables (objects only) use underscore in variable name

ANY_VALUE(JSON_TYPE(var.affiliation_ordinal)) as affiliation_ordinal,
ANY_VALUE(JSON_TYPE(var.institution)) as institution,
ANY_VALUE(JSON_TYPE(var.institution.country_code)) as institution_country_code,

FROM TABLE_ARRAY,
UNNEST(var) as var