# GrantPulse US Federal Grant Opportunities Sample Dataset Documentation

This dataset is a free, static snapshot of open US federal grant opportunities from the Grants.gov public API, normalized by GrantPulse. It was captured on 2026-12-27 and contains 308 real open opportunities from 36 federal agencies and 8 GrantPulse categories. It has 18 columns, zero synthetic rows and no personal data.

- Dataset home: https://github.com/benthepythondev00/grantpulse-snowflake-sample
- Snapshot files: `grantpulse-us-federal-grant-opportunities-sample.csv` and `grantpulse-us-federal-grant-opportunities-sample.jsonl`
- JSON Schema: https://raw.githubusercontent.com/benthepythondev00/grantpulse-snowflake-sample/main/schema.json
- Metadata card: https://raw.githubusercontent.com/benthepythondev00/grantpulse-snowflake-sample/main/metadata-card.json
- Provenance and hashes: https://raw.githubusercontent.com/benthepythondev00/grantpulse-snowflake-sample/main/provenance.json
- Sample SQL queries: https://raw.githubusercontent.com/benthepythondev00/grantpulse-snowflake-sample/main/sample_queries.sql
- Snowflake load and share SQL: https://raw.githubusercontent.com/benthepythondev00/grantpulse-snowflake-sample/main/snowflake_setup.sql

## What is in the Snowflake listing

The listing shares one table, `GRANTS.OPEN_GRANT_OPPORTUNITIES`, through a Snowflake secure share. Each row is one open Grants.gov opportunity. The listing includes a sample notebook and four Quick Start SQL queries that run against `GRANTS.OPEN_GRANT_OPPORTUNITIES` and return rows from the static snapshot.

## Columns

| Column | Snowflake type | Description |
|---|---|---|
| `OPPORTUNITY_ID` | `VARCHAR` | Grants.gov opportunity ID (numeric id in the official Grants.gov detail URL). |
| `OPPORTUNITY_NUMBER` | `VARCHAR` | Grants.gov funding opportunity number. |
| `TITLE` | `VARCHAR` | Opportunity title as published by Grants.gov. |
| `AGENCY_CODE` | `VARCHAR` | Grants.gov agency code for the administering office or agency. |
| `AGENCY_NAME` | `VARCHAR` | Administering federal agency or office name. |
| `TOP_AGENCY_CODE` | `VARCHAR` | Top-level federal agency code derived from `AGENCY_CODE` (for example HHS, NSF, DOD, USDA). |
| `CATEGORY_NAME` | `VARCHAR` | GrantPulse normalized category label mapped from the Grants.gov funding activity category or inferred when Grants.gov supplies none. |
| `ELIGIBILITY_TAGS` | `ARRAY` | GrantPulse normalized applicant eligibility tags mapped from Grants.gov applicant type codes. |
| `AWARD_CEILING_USD` | `NUMBER(38,2)` | Award ceiling in USD as published by Grants.gov; NULL when not published. |
| `AWARD_FLOOR_USD` | `NUMBER(38,2)` | Award floor in USD as published by Grants.gov; NULL when not published. |
| `ESTIMATED_FUNDING_USD` | `NUMBER(38,2)` | Estimated program funding in USD as published by Grants.gov; NULL when not published. |
| `COST_SHARING` | `BOOLEAN` | Whether Grants.gov marks cost sharing as required. |
| `OPEN_DATE` | `DATE` | Opportunity open or posting date; NULL when omitted. |
| `CLOSE_DATE` | `DATE` | Application close date; NULL when omitted or rolling. |
| `OPPORTUNITY_STATUS` | `VARCHAR` | Grants.gov opportunity status at snapshot time (`posted`). |
| `CFDA_NUMBERS` | `ARRAY` | CFDA / Assistance Listing numbers attached to the opportunity. |
| `OFFICIAL_URL` | `VARCHAR` | Official Grants.gov detail page URL for the opportunity. |
| `SOURCE_UPDATED_AT` | `TIMESTAMP_TZ` | Timestamp of the GrantPulse ingest run that last updated the record. |

## Coverage and quality at snapshot time

- 308 rows, 308 unique opportunity IDs, 36 agencies, 8 categories.
- `OFFICIAL_URL`: 308 of 308 rows (100.0%).
- `CLOSE_DATE`: 271 of 308 rows (88.0%); 22 opportunities close within 30 days of the snapshot.
- `AWARD_CEILING_USD`: 85 of 308 rows (27.6%).
- `AWARD_FLOOR_USD`: 20 of 308 rows (6.5%).
- `ESTIMATED_FUNDING_USD`: 44 of 308 rows (14.3%).
- `ELIGIBILITY_TAGS`: 308 of 308 rows (100.0%).
- Missing award and date values are preserved from Grants.gov and are not imputed.
- The static snapshot is not refreshed in place. `SOURCE_UPDATED_AT` records the GrantPulse ingest time for each row.

## Use cases

- Find open federal grant opportunities by agency, category, deadline, eligibility tag and award ceiling.
- Build nonprofit, university and public-sector funding pipelines.
- Join grant opportunities to internal program, geography or award data in Snowflake.
- Research historical and current federal funding priorities by agency and topic.

## Sample queries

The full set is in `sample_queries.sql` and uses `GRANTS.OPEN_GRANT_OPPORTUNITIES` without a database name:

```sql
SELECT OPPORTUNITY_NUMBER,
       TITLE,
       AGENCY_NAME,
       CLOSE_DATE,
       AWARD_CEILING_USD
FROM GRANTS.OPEN_GRANT_OPPORTUNITIES
WHERE CLOSE_DATE IS NOT NULL
ORDER BY CLOSE_DATE, OPPORTUNITY_ID
LIMIT 15;
```

## Official source and attribution

- Official source: Grants.gov public federal grant opportunity API (api.grants.gov).
- GrantPulse data refresh method: daily synchronization of Grants.gov opportunities through the GrantPulse ingest pipeline, with normalized agency, category, eligibility, award and deadline fields.
- This product uses the Grants.gov API but is not endorsed or certified by the U.S. Department of Health and Human Services.
- GrantPulse is not affiliated with Grants.gov, the U.S. Department of Health and Human Services, USAspending.gov or Snowflake, Inc.
- Terms of use: https://grants.listingrail.com/terms
- Privacy policy: https://grants.listingrail.com/privacy
