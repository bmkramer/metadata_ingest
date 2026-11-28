WITH TABLE AS (

SELECT

--- for nested variables (objects only) use underscore in variable name
--- example variables shown

ANY_VALUE(JSON_TYPE(col1.doi)) as doi,
ANY_VALUE(JSON_TYPE(col1.imprint)) as imprint,
ANY_VALUE(JSON_TYPE(col1.imprint.crossmark_doi)) as imprint_crossmark_doi,

FROM `sos-datasources.upload.upload_thoth_json_table`
)

SELECT * FROM TABLE