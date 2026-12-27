-- GrantPulse Snowflake Marketplace setup (run in Snowsight with ACCOUNTADMIN).
-- This creates the sample table and secure share that are attached to the public listing.
-- Upload grantpulse-us-federal-grant-opportunities-sample.jsonl to the stage first.

CREATE OR REPLACE DATABASE GRANTPULSE_MARKETPLACE;

CREATE OR REPLACE SCHEMA GRANTPULSE_MARKETPLACE.GRANTS;

CREATE OR REPLACE FILE FORMAT GRANTPULSE_MARKETPLACE.GRANTS.JSONL_FORMAT
  TYPE = JSON
  STRIP_OUTER_ARRAY = FALSE;

CREATE OR REPLACE STAGE GRANTPULSE_MARKETPLACE.GRANTS.GRANTPULSE_SAMPLE_STAGE
  FILE_FORMAT = GRANTPULSE_MARKETPLACE.GRANTS.JSONL_FORMAT;

-- Replace <local-path> with the folder holding the committed sample JSONL file, then run:
--   PUT file://<local-path>/grantpulse-us-federal-grant-opportunities-sample.jsonl
--     @GRANTPULSE_MARKETPLACE.GRANTS.GRANTPULSE_SAMPLE_STAGE AUTO_COMPRESS = TRUE;

CREATE OR REPLACE TABLE GRANTPULSE_MARKETPLACE.GRANTS.OPEN_GRANT_OPPORTUNITIES (
  OPPORTUNITY_ID VARCHAR NOT NULL COMMENT 'Grants.gov opportunity ID (numeric id used in the official Grants.gov detail URL).',
  OPPORTUNITY_NUMBER VARCHAR NOT NULL COMMENT 'Grants.gov funding opportunity number.',
  TITLE VARCHAR NOT NULL COMMENT 'Opportunity title as published by Grants.gov.',
  AGENCY_CODE VARCHAR NOT NULL COMMENT 'Grants.gov agency code for the administering office or agency.',
  AGENCY_NAME VARCHAR NOT NULL COMMENT 'Administering federal agency or office name as published by Grants.gov.',
  TOP_AGENCY_CODE VARCHAR NOT NULL COMMENT 'Top-level federal agency code derived from AGENCY_CODE (for example HHS, NSF, DOD, USDA).',
  CATEGORY_NAME VARCHAR NOT NULL COMMENT 'GrantPulse normalized category label mapped from the Grants.gov funding activity category or inferred when Grants.gov supplies none.',
  ELIGIBILITY_TAGS ARRAY COMMENT 'GrantPulse normalized applicant eligibility tags mapped from Grants.gov applicant type codes.',
  AWARD_CEILING_USD NUMBER(38,2) COMMENT 'Award ceiling in USD as published by Grants.gov; NULL when Grants.gov does not publish one.',
  AWARD_FLOOR_USD NUMBER(38,2) COMMENT 'Award floor in USD as published by Grants.gov; NULL when Grants.gov does not publish one.',
  ESTIMATED_FUNDING_USD NUMBER(38,2) COMMENT 'Estimated program funding in USD as published by Grants.gov; NULL when Grants.gov does not publish one.',
  COST_SHARING BOOLEAN NOT NULL COMMENT 'Whether Grants.gov marks cost sharing as required.',
  OPEN_DATE DATE COMMENT 'Opportunity open or posting date; NULL when Grants.gov omits it.',
  CLOSE_DATE DATE COMMENT 'Application close date; NULL when Grants.gov omits it or the opportunity is rolling.',
  OPPORTUNITY_STATUS VARCHAR NOT NULL COMMENT 'Grants.gov opportunity status at snapshot time (for example posted).',
  CFDA_NUMBERS ARRAY COMMENT 'CFDA / Assistance Listing numbers attached to the opportunity by Grants.gov.',
  OFFICIAL_URL VARCHAR NOT NULL COMMENT 'Official Grants.gov detail page URL for the opportunity.',
  SOURCE_UPDATED_AT TIMESTAMP_TZ NOT NULL COMMENT 'Timestamp of the GrantPulse ingest run that last updated this opportunity record.'
);

COPY INTO GRANTPULSE_MARKETPLACE.GRANTS.OPEN_GRANT_OPPORTUNITIES (
  OPPORTUNITY_ID,
  OPPORTUNITY_NUMBER,
  TITLE,
  AGENCY_CODE,
  AGENCY_NAME,
  TOP_AGENCY_CODE,
  CATEGORY_NAME,
  ELIGIBILITY_TAGS,
  AWARD_CEILING_USD,
  AWARD_FLOOR_USD,
  ESTIMATED_FUNDING_USD,
  COST_SHARING,
  OPEN_DATE,
  CLOSE_DATE,
  OPPORTUNITY_STATUS,
  CFDA_NUMBERS,
  OFFICIAL_URL,
  SOURCE_UPDATED_AT
)
FROM (
  SELECT
    $1:opportunity_id::VARCHAR,
    $1:opportunity_number::VARCHAR,
    $1:title::VARCHAR,
    $1:agency_code::VARCHAR,
    $1:agency_name::VARCHAR,
    $1:top_agency_code::VARCHAR,
    $1:category_name::VARCHAR,
    $1:eligibility_tags::ARRAY,
    $1:award_ceiling_usd::NUMBER(38,2),
    $1:award_floor_usd::NUMBER(38,2),
    $1:estimated_funding_usd::NUMBER(38,2),
    $1:cost_sharing::BOOLEAN,
    NULLIF($1:open_date::VARCHAR, '')::DATE,
    NULLIF($1:close_date::VARCHAR, '')::DATE,
    $1:opportunity_status::VARCHAR,
    $1:cfda_numbers::ARRAY,
    $1:official_url::VARCHAR,
    $1:source_updated_at::TIMESTAMP_TZ
  FROM @GRANTPULSE_MARKETPLACE.GRANTS.GRANTPULSE_SAMPLE_STAGE
)
FILE_FORMAT = (TYPE = JSON)
PATTERN = '.*grantpulse-us-federal-grant-opportunities-sample\\.jsonl.*';

-- Verify the loaded row count is 308 before attaching the share to the listing.
SELECT COUNT(*) AS ROW_COUNT,
       MIN(CLOSE_DATE) AS FIRST_CLOSE_DATE,
       MAX(CLOSE_DATE) AS LAST_CLOSE_DATE
FROM GRANTPULSE_MARKETPLACE.GRANTS.OPEN_GRANT_OPPORTUNITIES;

-- One share may back only one listing. Attach this share to the public listing in Provider Studio.
CREATE OR REPLACE SHARE GRANTPULSE_MARKETPLACE_SHARE;

GRANT USAGE ON DATABASE GRANTPULSE_MARKETPLACE TO SHARE GRANTPULSE_MARKETPLACE_SHARE;
GRANT USAGE ON SCHEMA GRANTPULSE_MARKETPLACE.GRANTS TO SHARE GRANTPULSE_MARKETPLACE_SHARE;
GRANT SELECT ON TABLE GRANTPULSE_MARKETPLACE.GRANTS.OPEN_GRANT_OPPORTUNITIES TO SHARE GRANTPULSE_MARKETPLACE_SHARE;
