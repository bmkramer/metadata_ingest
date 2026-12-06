[*Note: This repository is hosted on [Codeberg](https://codeberg.org/TwoBirds/metadata_ingest/) and mirrored to [Github](https://github.com/bmkramer/metadata_ingest)*] 

# Metadata ingest 

Metadata ingest from various open data sources into Google Big Query (GBQ) project [SOS Datasources](https://console.cloud.google.com/bigquery?hl=en&project=sos-datasources) to make them publicly available for analysis and combination with other open datasets available via Google Big Query. 

Currently, the tables in the GBQ dataset SOS Datasources are stored in location US (multiple regions) for interoperability reasons. This may change in future, e.g. to host the tables in location EU with a miror hosted in location US to maintain existing interoperability across regions.

To use the data for your own analysis, you would need your own [Google Cloud project](https://console.cloud.google.com/projectcreate), to which processing/compute costs would be billed. There's a [free trial period](https://cloud.google.com/free/docs/free-cloud-features) during which you have $300 credit, and there is a [free tier](https://cloud.google.com/bigquery/pricing) of 1 TB processing per month.

Dataset collection maintained by [Bianda Kramer](https://orcid.org/0000-0002-5965-6560) and [Cameron Neylon](https://orcid.org/0000-0002-0068-716X). Part of [ORION-DBs](https://orion-dbs.community/), a  collection of publicly available datasets on Google BigQuery.

<a href="https://orion-dbs.community/" style="text-align: center">
<img src="./static/images/orion_dbs_cropped.png" title="The constellation of Orion as seen from the southern hemisphere. Image from Mary Orr (1896), 'Southern Stars: A Guide to the Constellations Visible in the Southern Hemisphere', Gall and Inglis, London and Edinburgh. Illustration probably by William Peacock and Co." alt="The constellation of Orion as seen from the southern hemisphere. Image from Mary Orr (1896), 'Southern Stars: A Guide to the Constellations Visible in the Southern Hemisphere', Gall and Inglis, London and Edinburgh. Illustration probably by William Peacock and Co." width="20%" align="center" >
</a>

## Workflow

_(this could also be wrapped in e.g. a Python script)_ 

- download datafile(s) to local
- extract folder(s) where applicable
- make any modifications to internal files for compatibility with Google BigQuery
- upload folder(s) with compressed json files (json.gz or jsonl.gz) to a Google Cloud Storage (GCS) bucket
- (optional: extract all files using a [Dataflow template](https://cloud.google.com/dataflow/docs/guides/templates/provided/bulk-decompress-cloud-storage))
- create table in the GBQ web UI from the json files in GCS, providing the schema as json  
  (NB fields in the schema that are missing in some of the records will be safely nulled for that record)

For large datasets, this workflow is carried out in batches.

This workflow assumes data can be imported 'as is'. In cases where data first need to be transformed (i.e. to replace dashes with underscores in variable names), this is preferably done locally, using Python scripts (work on developing a more automated approach for preprocessing is currently underway). Alternatively, the extracted JSONL files are can first be ingested as csv (1 string per record) and transformed in Big Query using an SQL script. The transformed table is then exported to a GCS bucket as jsonl (with or without compression) and re-imported from there.     

For each data source, JSON schemas and (where applicable) SQL and/or Python scripts used for transformation are available in the folder [databases](./databases).

Tables are currently not partitioned or clustered - this would be a useful future approach to save on computing costs

## Data sources

- ### arXiv
  - [Google Big Query link](https://console.cloud.google.com/bigquery?project=sos-datasources&p=sos-datasources&d=arxiv&page=dataset)
  -  source and documentation: https://www.kaggle.com/datasets/Cornell-University/arxiv/data
  -  release date: 2026-08-22 (v300)
  -  license: CC0
  - [JSON schemas](./databases/arxiv/schema/arxiv-metadata-oai-snapshot.json)
  - notes:
    - metadata file made available on Kaggle using https://github.com/mattbierbaum/arxiv-public-datasets
    - variable 'authors_parsed' ingested as JSON

- ### Butler APCs
  - [Google Big Query link](https://console.cloud.google.com/bigquery?project=sos-datasources&p=sos-datasources&d=butler_apcs&page=dataset)
  - source and documentation:
    - https://doi.org/10.7910/DVN/CR1MMV (documentation)
    - apclist_by_journal_year: https://dataverse.harvard.edu/file.xhtml?fileId=10272826&version=1.0 (download)
    - journal_level_apcs: https://dataverse.harvard.edu/file.xhtml?fileId=10272829&version=1.0 (download)
  - release date: 2024-06-12
  - license: CC0
  - [JSON schemas](./databases/butler_apcs/schema/) (automatic schema detection from csv)
  - notes:
    - An open dataset of article processing charges from six large scholarly publishers (2019-2023)

- ### COMET
  - [Google Big Query link](https://console.cloud.google.com/bigquery?project=sos-datasources&p=sos-datasources&d=comet&page=dataset)
  - #### COMET enrichments

     - ##### COMET DataCite enrichments: affiliations, funders, resource-type-general
       - source and documentation:
         - https://huggingface.co/buckets/cometadata/comet-enrichments (download)
         - https://github.com/datacite/lupo/blob/master/app/models/schemas/enrichment/enrichment.json (current schema documentation)
       - release date: 2026-08-01
       - CLI command (to retrieve data): ```hf buckets sync hf://buckets/cometadata/comet-enrichments/datacite ./Downloads/hf```
       - [JSON schema](./databases/comet/schema/enrichments/schema_ingest.json) (for ingest)
       - SQL processing scripts: [affiliations](./databases/comet/sql/processing_enrichments_affiliations.sql) / [funders](./databases/comet/sql/processing_enrichments_funders.sql) / [resource-type-general](./databases/comet/sql/processing_enrichments_resource_type_general.sql)
       - note: "originalValue" and "enrichedValue" are ingested as JSON and extracted in post-processing

  - #### COMET project results

    - ##### COMET arXiv preprint matching
       - source and documentation:
         - https://doi.org/10.5281/zenodo.20811849 (documentation)
         - https://doi.org/10.5281/zenodo.15882986 (download)
         - https://huggingface.co/datasets/cometadata/arxiv-preprint-matching-results (download)
      - release date: 2025-06-15 / 2025-10-12
      - license: CC0
      - CLI command (to retrieve data): ```hf download cometadata/arxiv-preprint-matching-results --repo-type dataset --local-dir ./Downloads/hf```
      - [JSON schema](./databases/comet/schema/results/arxiv_preprint_matching_20250615.json) (2025-06-15) / [JSON schema](./databases/comet/schema/results/arxiv_preprint_matching_20251012.json) (2025-10-12)

    - ##### COMET arXiv preprint author affiliation extraction
      - source and documentation:
        - https://doi.org/10.82461/160e-8q92 (documentation)
        - https://doi.org/10.5281/zenodo.18663775 (download)
      - release date: 2026-02-16
      - license: CC0
      - [JSON schema](./databases/comet/schema/results/arxiv_preprint_author_affiliation_extraction.json)

     - ##### COMET arXiv funding entity extractions
       - source and documentation:
         - https://doi.org/10.82461/gc3p-n671 (documentation)
         - https://huggingface.co/datasets/cometadata/arxiv-funding-entity-extractions (download)
       - release date: 2026-05-02
       - CLI command (to retrieve data): ```hf download cometadata/arxiv-funding-entity-extractions --repo-type dataset --local-dir ./Downloads/hf```
       - [JSON schema](./databases/comet/schema/results/arxiv_funding_entity_extractions_predictions_with_ror.json)
       - note: dataset used: *arxiv-funding-entity-extractions/predictions-with-ror*
       
- ### Crossref
  - [Google Big Query link](https://console.cloud.google.com/bigquery?project=sos-datasources&p=sos-datasources&d=crossref&page=dataset)
  - #### Crossref public data file
    - source and documentation: https://www.crossref.org/learning/public-data-file/
    - release date: 2025-03-12
    - [JSON schema](./databases/crossref/schema/crossref_public_datafile_202503.json) modified from Curtin Open Knowledge Institute (COKI) [Academic Observatory Workflows](https://github.com/The-Academic-Observatory/academic-observatory-workflows/tree/main/academic-observatory-workflows/academic_observatory_workflows/crossref_metadata_telescope/schema)
    - [SQL processing scripts](./databases/crossref/sql/)
    - notes:
      - the dataset in Google Big Query currently contains only the data file sample (10,000 records) as proof of concept
      - the full monthly Crossref datafile is made available in GBQ by SUB Göttingen: https://orion-dbs.community/collections/subugoe
 
  - #### Crossref members
    (data underlying the Crossref API members endpoint) 
    - source and documentation: https://api.crossref.org/swagger-ui/index.html#/Members
    - sample date: 2025-12-31 (previous versions 2025-05-31)
    - [JSON schema](./databases/crossref/schema/crossref_members_schema.json)

  - #### Crossref journals
    (data underlying the Crossref API journals endpoint)
    - source and documentation: https://api.crossref.org/swagger-ui/index.html#/Journals
    - sample date: 2025-12-31 (previous versions 2025-05-31)
    - [JSON schema](./databases/crossref/schema/crossref_members_schema.json)

- ### DataCite
  - [Google Big Query link](https://console.cloud.google.com/bigquery?project=sos-datasources&p=sos-datasources&d=datacite&page=dataset)
  - #### DataCite monthly data file 
    - source and documentation: https://support.datacite.org/docs/datacite-monthly-data-file
    - release date: 2026-11-01
    - license: CC0
    - [JSON schema](./databases/datacite/schema/)
    - [Python script for preprocessing](https://codeberg.org/cameronneylon/schema-wash) [on Codeberg]
    - note: data provided by SUB Göttingen as DataCite member

  - #### DataCite clients
    (data underlying the DataCite API clients endpoint)
    - source and documentation: https://support.datacite.org/reference/get_clients
    - sample date: 2026-04-11
    - license: CC0
    - [cURL command](./databases/datacite/datacite_clients_curl.md/) (to retrieve data)
    - [JSON schema](./databases/datacite/schema/datacite_clients_schema.json)
    - [JSON schema for ingest](./databases/datacite/schema/datacite_clients_ingest_schema.json)
    - notes:
      - use pagination to retrieve all records
      - ingest schema includes variables *link* and *meta* from API response 

- ### DOAJ
  - [Google Big Query link](https://console.cloud.google.com/bigquery?project=sos-datasources&p=sos-datasources&d=doaj&page=dataset)
  - source and documentation:
    - https://doaj.org/docs/public-data-dump/ (documentation)
    - https://doaj.org/csv (download)
  - release date: 2026-01-03 (previous version 2025-07-31)
  - license: CC0
  - [JSON schema](./databases/doaj/schema/) (automatic schema detection from csv)
  - notes:
    - DOAJ also makes data snapshot availabe as JSON file

- ### GOA 
  (Walt Crawford Gold Open Access datasets)
  - [Google Big Query link](https://console.cloud.google.com/bigquery?project=sos-datasources&p=sos-datasources&d=goa&page=dataset)
  - source and documentation:
    - GOA5 (2014-2019) https://doi.org/10.6084/m9.figshare.12543080
    - GOA6 (2015-2020) https://doi.org/10.6084/m9.figshare.14787888
    - GOA7 (2016-2021) https://doi.org/10.6084/m9.figshare.19929179
    - GOA8 (2017-2022) https://doi.org/10.6084/m9.figshare.23203955
    - GOA9 (2019-2023) https://doi.org/10.6084/m9.figshare.25892869  
    - GOA10 (2020-2024) https://doi.org/10.6084/m9.figshare.29146061
    - GOA11 (2021-2025) https://doi.org/10.6084/m9.figshare.32427915 [ingest in progress]
  - license: CC BY 4.0
  - [JSON schema GOA10](./databases/goa/schema/goa10.json), [JSON schema GOA11](./databases/goa/schema/goa11.json) 
  - notes:
    - For GOA10 only, a version (GOA10_all) with both included and excluded journals is available, next to the regular version with only included journals (GOA10). 

- ### Make Data Count (Data Citation Corpus)
  - [Google Big Query link](https://console.cloud.google.com/bigquery?project=sos-datasources&p=sos-datasources&d=make_data_count&page=dataset)
  - source and documentation:
    - https://makedatacount.org/find-a-tool/data-citation-corpus-documentation/ (documentation)
    - https://doi.org/10.5281/zenodo.16901115 (download)
  - release date: 2025-08-15 (version 4.1)
  - license: CC0 
  - [JSON schema](databases/datacitationcorpus/schema/)
  - [Python script to transform regular JSON (single array of objects) to JSONL (newline delimited JSON)](databases/datacitationcorpus/dcc.py)

- ### OpenAIRE
  - [Google Big Query link](https://console.cloud.google.com/bigquery?project=sos-datasources&p=sos-datasources&d=openaire&page=dataset) 
  - source and documentation: https://doi.org/10.5281/zenodo.3516917
  - release date: 2026-11-27 (provided by OpenAIRE)
  - [JSON schemas](./databases/openaire/schema/)
  - [overview of tables with record counts (csv)](./databases/openaire/openaire_2026117_table_counts.tsv)
  - license: CC BY 4.0
  - notes:
    - the dataset in Google Big Query contains separate tables for the different entities in the OpenAIRE graph:
      - products (publications, datasets, software, other research products)
      - datasources
      - organizations
      - projects
      - communities
      - relations (tables indicating the relation between the different entities)
    - relation tables provided by OpenAIRE are split by type of source entity and relationship type; relations are provided in one direction only
    - relation tables *person_authorship* and *project_hasParticipant* are not included yet pending preprocessing to fit documented schema. 

- ### OpenAPC
  - [Google Big Query link](https://console.cloud.google.com/bigquery?project=sos-datasources&p=sos-datasources&d=openapc&page=dataset) 
  - source and documentation:
    - https://www.openapc.net/ (documentation)
    - https://github.com/OpenAPC/openapc-de/ (documentation)
    - https://github.com/OpenAPC/openapc-de/blob/master/data/apc_de.csv (download)
  - release date: 2025-08-01
  - license: CC BY 4.0
  - [JSON schema](./databases/openapc/schema/)

- ### OpenCitations Meta
  - [Google Big Query link](https://console.cloud.google.com/bigquery?project=sos-datasources&p=sos-datasources&d=open_citations&page=dataset)
  - source and documentation:
      - https://download.opencitations.net/#meta (documentation)
      - https://doi.org/10.6084/m9.figshare.21747461.v9 (download)
  - release date: 2024-06-20
  - license: CC0
  - [JSON schema](./databases/opencitations/schema/)
  - notes:
    - the OpenCitations Meta database contains bibliographic metadata for all publications involved in the OpenCitations Index
    - to be updated to latest version

- ### OpenEditors
  - [Google Big Query link](https://console.cloud.google.com/bigquery?project=sos-datasources&p=sos-datasources&d=openeditors&page=dataset)
      - https://openeditors.ooir.org/ (documentation)
      - https://github.com/andreaspacher/openeditors (documentation)
      - https://doi.org/10.5281/zenodo.19108866 (download)
  - release date: 2026-03-17
  - license: CC BY 4.0
  - [JSON schema](./databases/openeditions/schema/)

- ### PKP
  - [Google Big Query link](https://console.cloud.google.com/bigquery?project=sos-datasources&p=sos-datasources&d=pkp&page=dataset)
  - source and documentation: https://doi.org/10.7910/DVN/OCZNVY
  - release date: 2025-11-21 (previous version 2024-12-02)
  - license: CC0
  - [JSON schema](./databases/pkp/schema/)

- ### ROR
  - [Google Big Query link](https://console.cloud.google.com/bigquery?project=sos-datasources&p=sos-datasources&d=ror&page=dataset) 
  - source and documentation:
    - https://ror.readme.io/docs/data-dump (documentation)
    - https://doi.org/10.5281/zenodo.6347574 (download)
  - release date: 2026-01-29
  - license: CC0 
  - [JSON schema](./databases/ror/schema/)

- ### Thoth
  - [Google Big Query link](https://console.cloud.google.com/bigquery?project=sos-datasources&p=sos-datasources&d=thoth&page=dataset)
  - source and documentation:
    - https://export.thoth.pub/ (documentation)
    - https://doi.org/10.5281/zenodo.13986219 (download)
  - release date: 2025-08-22
  - license: CC0 
  - [JSON schema](./databases/thoth/schema/)
  - [SQL processing scripts - for schema derivation](./databases/thoth/sql/)
  - note:
    - converted from PostgreSQL by [Martin Fenner](https://front-matter.de/mfenner/)
    - schema derived from data using JSON_KEYS() and JSON_TYPE() (applied iteratively over nested variables)

- ### Truthtables
  - [Google Big Query link](https://console.cloud.google.com/bigquery?project=sos-datasources&p=sos-datasources&d=truthtables&page=dataset)
  - **Processed** tables indicating presence (TRUE/FALSE) and count of several metadata elemements for each record in a data source.
  - Created to facilitate comparison of metadata coverage across sources
  - Data sources:
      - Crossref (data snapshot 20260131)
      - OpenAlex (data snapshot 20260202)
      - OpenAIRE (data snapshot 20250912)
      - DataCite (to be added)
  - license: CC0
  - [SQL processing scripts](./databases/truthtables/sql)
  - notes:
    - metadata elements: abstract, authors (string and PIDs), affiliations (string and PIDs), references, citations, fields/subjects, venue and funders