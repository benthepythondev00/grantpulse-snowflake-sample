-- GrantPulse US Federal Grant Opportunities sample queries for Snowflake Marketplace
-- Shared table: GRANTS.OPEN_GRANT_OPPORTUNITIES (schema.table, no database name)
-- Snapshot: 2026-12-27, 308 rows, 18 columns (see schema.json)
-- These queries do not depend on today's date, so they keep returning rows from the static snapshot.

-- 1. Upcoming grant deadlines
SELECT OPPORTUNITY_NUMBER,
       TITLE,
       AGENCY_NAME,
       CLOSE_DATE,
       AWARD_CEILING_USD,
       OFFICIAL_URL
FROM GRANTS.OPEN_GRANT_OPPORTUNITIES
WHERE CLOSE_DATE IS NOT NULL
ORDER BY CLOSE_DATE, OPPORTUNITY_ID
LIMIT 15;

-- 2. Open grant opportunities and listed ceiling by top-level agency
SELECT TOP_AGENCY_CODE,
       COUNT(*) AS OPPORTUNITIES,
       SUM(COALESCE(AWARD_CEILING_USD, 0)) AS LISTED_CEILING_USD
FROM GRANTS.OPEN_GRANT_OPPORTUNITIES
GROUP BY TOP_AGENCY_CODE
ORDER BY OPPORTUNITIES DESC;

-- 3. Nonprofit-eligible open grants by category
SELECT CATEGORY_NAME,
       COUNT(*) AS OPPORTUNITIES
FROM GRANTS.OPEN_GRANT_OPPORTUNITIES
WHERE ARRAY_TO_STRING(ELIGIBILITY_TAGS, ';') LIKE '%nonprofit-501c3%'
GROUP BY CATEGORY_NAME
ORDER BY OPPORTUNITIES DESC;

-- 4. Largest listed award ceilings (opportunities with no published ceiling are excluded)
SELECT OPPORTUNITY_NUMBER,
       TITLE,
       AGENCY_NAME,
       AWARD_CEILING_USD,
       CLOSE_DATE,
       OFFICIAL_URL
FROM GRANTS.OPEN_GRANT_OPPORTUNITIES
WHERE AWARD_CEILING_USD IS NOT NULL
ORDER BY AWARD_CEILING_USD DESC, OPPORTUNITY_ID
LIMIT 15;
