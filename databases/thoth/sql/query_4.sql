WITH TABLE AS (
SELECT

JSON_QUERY_ARRAY(col1, '$.contributions') as var,

FROM `sos-datasources.upload.upload_thoth_json_table`
)

SELECT

--- for nested variables (objects only) use underscore in variable name

ANY_VALUE(JSON_TYPE(var.affiliations)) as affiliations,
ANY_VALUE(JSON_TYPE(var.contributor)) as contributor,
ANY_VALUE(JSON_TYPE(var.contributor.contributor_id)) as contributor_contributor_id,

FROM TABLE,
UNNEST(var) as var