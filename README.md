# GrantPulse US Federal Grant Opportunities Sample (Snowflake Marketplace)

Real 308-row snapshot of open US federal grant opportunities from the GrantPulse public API, which normalizes the official Grants.gov public grant opportunity API. The snapshot was captured on 2026-12-27. It has zero synthetic rows and no personal data.

- Public dataset mirror: https://github.com/benthepythondev00/grantpulse-snowflake-sample
- Raw CSV mirror: https://raw.githubusercontent.com/benthepythondev00/grantpulse-snowflake-sample/main/grantpulse-us-federal-grant-opportunities-sample.csv
- Raw JSONL mirror: https://raw.githubusercontent.com/benthepythondev00/grantpulse-snowflake-sample/main/grantpulse-us-federal-grant-opportunities-sample.jsonl
- Raw metadata card: https://raw.githubusercontent.com/benthepythondev00/grantpulse-snowflake-sample/main/metadata-card.json
- Raw JSON Schema: https://raw.githubusercontent.com/benthepythondev00/grantpulse-snowflake-sample/main/schema.json
- Raw dataset documentation: https://raw.githubusercontent.com/benthepythondev00/grantpulse-snowflake-sample/main/DATASET.md
- CSV file: `grantpulse-us-federal-grant-opportunities-sample.csv` (116,609 bytes)
- JSONL file: `grantpulse-us-federal-grant-opportunities-sample.jsonl` (237,574 bytes)
- JSON Schema: `schema.json`
- Machine-readable metadata card: `metadata-card.json`
- Provenance and file hashes: `provenance.json`
- Sample SQL queries: `sample_queries.sql`
- Snowflake load and share SQL: `snowflake_setup.sql`
- Dataset-only documentation page used as the Snowflake Documentation link: `DATASET.md`
- Schema.org Dataset JSON-LD: `dataset.jsonld`

## Live paid feed and API

This sample is a static preview. The live feed refreshes daily and is sold as GrantPulse subscriptions.

- Live API and docs: https://grants.listingrail.com/federal-grant-alerts-api
- Search endpoint: https://grants.listingrail.com/api/grants (keyless up to 200 rows per call)
- CSV export: https://grants.listingrail.com/api/grants/export.csv (keyless 25 rows; up to 5,000 rows with a Solo or Team API key)
- JSON export: https://grants.listingrail.com/api/grants/export.json (keyless 25 rows; up to 5,000 rows with a Solo or Team API key)
- Remote MCP server: https://grants.listingrail.com/mcp/ (five read-only tools, up to 10 rows per call keyless)
- OpenAPI document: https://grants.listingrail.com/openapi.json
- Pricing: https://grants.listingrail.com/#pricing (Solo $79/month or $790/year; Team $149/month or $1,490/year for 5 seats)
- Support: https://grants.listingrail.com/support
- Terms of use: https://grants.listingrail.com/terms
- Privacy policy: https://grants.listingrail.com/privacy

Snowflake Marketplace Provider and Consumer Policies prohibit off-platform promotion inside Listing Information. The Snowflake listing copy and its Documentation link therefore describe the dataset only, while this package README, metadata card and public sample mirror carry the live feed link for the operator and sample downloaders. Do not paste the paid live feed link or pricing into the Snowflake listing description.

## Snowflake Marketplace setup

Values for the Provider Studio listing wizard are in `metadata-card.json` under `listing`, `provider_profile` and `snowflake_setup`.

Target objects after Ben creates a full Snowflake account and provider profile:

- Database: `GRANTPULSE_MARKETPLACE`
- Schema: `GRANTS`
- Table: `OPEN_GRANT_OPPORTUNITIES` (18 columns; JSONL load keeps `ELIGIBILITY_TAGS` and `CFDA_NUMBERS` as arrays, awards as `NUMBER(38,2)`, dates as `DATE`, `COST_SHARING` as `BOOLEAN`, `SOURCE_UPDATED_AT` as `TIMESTAMP_TZ`)
- Share: `GRANTPULSE_MARKETPLACE_SHARE` (attach one share to one listing only)
- Load and share SQL: `snowflake_setup.sql` (run in Snowsight with ACCOUNTADMIN)
- Quick Start queries: `sample_queries.sql` (each query uses `GRANTS.OPEN_GRANT_OPPORTUNITIES` and returns rows from the static snapshot)
- Listing access type: Free
- Product type: Secure share
- Data dictionary: enable Data Preview and feature `GRANTS.OPEN_GRANT_OPPORTUNITIES`

Snowflake requires a full Snowflake account (Capacity or On Demand); trial and Partner Access accounts are not eligible for Snowflake Marketplace listings. The account, provider profile and listing setup are a Ben step because the brief bars signup and spend. A public paid listing is not staged: Snowflake's published paid-listing billing country list does not include Bulgaria, and the marketplace policies forbid off-platform promotion in Listing Information.

## Provenance and method

`scripts/build_snowflake_sample.py` pages through `GET https://grants.listingrail.com/api/grants?limit=200&offset=...` with `X-IE-Probe: 1`, reads `GET https://grants.listingrail.com/api/stats`, and writes the CSV, JSONL and `provenance.json`. At capture time the API reported 308 open grants and all 308 were included, so the sample is the complete open docket at that moment. Rows are sorted by earliest close date, then opportunity ID.

Fields come from the live GrantPulse API response. No values are filled or estimated. `category_name` and `eligibility_tags` are GrantPulse normalized labels derived from Grants.gov funding activity categories and applicant type codes; rows without source applicant types carry GrantPulse's documented broad default tags. `official_url` is the official Grants.gov detail URL for each opportunity ID.

The generator intentionally excludes four live API fields from this static sample:

- `agency_historical_median`: a heuristic agency benchmark baseline, not a measured award.
- `synopsis`: can be templated when Grants.gov supplies none.
- `days_until_close` and `closing_soon`: relative to the generation date and stale in a static file.

## Schema

CSV uses the header below with lists joined by `;`, booleans as `true` or `false`, and empty cells for null values. JSONL uses one object per line with typed arrays, numbers, booleans and nulls as described in `schema.json`.

| Column | JSONL type | Snowflake type | CSV format | Description |
|---|---|---|---|---|
| `opportunity_id` | string | `VARCHAR` | plain | Grants.gov opportunity ID. |
| `opportunity_number` | string | `VARCHAR` | plain | Grants.gov opportunity number. |
| `title` | string | `VARCHAR` | plain | Opportunity title as published by Grants.gov. |
| `agency_code` | string | `VARCHAR` | plain | Grants.gov agency code. |
| `agency_name` | string | `VARCHAR` | plain | Administering federal agency or office name. |
| `top_agency_code` | string | `VARCHAR` | plain | Top-level federal agency code derived from `agency_code`. |
| `category_name` | string | `VARCHAR` | plain | GrantPulse normalized category label. |
| `eligibility_tags` | array of strings | `ARRAY` | semicolon-separated | GrantPulse normalized applicant eligibility tags. |
| `award_ceiling_usd` | number or null | `NUMBER(38,2)` | decimal USD or empty | Award ceiling as published by Grants.gov. |
| `award_floor_usd` | number or null | `NUMBER(38,2)` | decimal USD or empty | Award floor as published by Grants.gov. |
| `estimated_funding_usd` | number or null | `NUMBER(38,2)` | decimal USD or empty | Estimated program funding as published by Grants.gov. |
| `cost_sharing` | boolean | `BOOLEAN` | true or false | Whether Grants.gov marks cost sharing as required. |
| `open_date` | string | `DATE` | YYYY-MM-DD or empty | Opportunity open or posting date. |
| `close_date` | string | `DATE` | YYYY-MM-DD or empty | Application close date; empty for rolling or omitted deadlines. |
| `opportunity_status` | string | `VARCHAR` | plain | Grants.gov opportunity status at snapshot time (`posted`). |
| `cfda_numbers` | array of strings | `ARRAY` | semicolon-separated | CFDA / Assistance Listing numbers. |
| `official_url` | string | `VARCHAR` | URL | Official Grants.gov detail page URL. |
| `source_updated_at` | string | `TIMESTAMP_TZ` | ISO 8601 timestamp | Timestamp of the GrantPulse ingest run that last updated the record. |

## Data quality at snapshot time

- Rows: 308. Unique opportunity IDs: 308. Unique opportunity numbers: 308.
- Agencies: 36. GrantPulse categories: 8. Total listed ceiling in the live stats: $966,237,999.
- Closing within 30 days: 22. Rows with a close date: 271/308 (88.0%).
- Field coverage: `official_url` 308/308 (100.0%), `close_date` 271/308 (88.0%), `award_ceiling_usd` 85/308 (27.6%), `award_floor_usd` 20/308 (6.5%), `estimated_funding_usd` 44/308 (14.3%), `eligibility_tags` 308/308 (100.0%).
- Blank award and date cells are real source gaps and are not imputed.
- Personal data: none. The file contains public agency, program and opportunity fields only.

## Official source and attribution

- Official source: Grants.gov public federal grant opportunity API (api.grants.gov).
- Attribution notice required by the Grants.gov API Terms & Conditions: "This product uses the Grants.gov API but is not endorsed or certified by the U.S. Department of Health and Human Services."
- GrantPulse is not affiliated with Grants.gov, the U.S. Department of Health and Human Services, USAspending.gov or Snowflake, Inc.
