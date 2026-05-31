-- =====================================
-- DATA CLEANING & VALIDATION
-- =====================================

-- Columns used for analysis:
-- close_date, opp_stage, delta_arr_usd_opp, 
-- team, owner, opp_type, probability


-- -------------------------------------
-- 1. Data Type & Range Validation
-- -------------------------------------

SELECT MIN(probability) AS min_prob, MAX(probability) AS max_prob
FROM `kpler-494118.kpler_task.Deals`;

SELECT MIN(close_date) AS min_date, MAX(close_date) AS max_date
FROM `kpler-494118.kpler_task.Deals`;

SELECT MIN(delta_arr_usd_opp) AS min_val, MAX(delta_arr_usd_opp) AS max_val
FROM `kpler-494118.kpler_task.Deals`;

SELECT DISTINCT owner
FROM `kpler-494118.kpler_task.Deals`
ORDER BY owner;


-- -------------------------------------
-- 2. Duplicate Check
-- -------------------------------------

SELECT kpler_id, COUNT(*) AS duplicate_count
FROM `kpler-494118.kpler_task.Deals`
GROUP BY kpler_id
HAVING COUNT(*) > 1;


-- -------------------------------------
-- 3. NULL Value Check
-- -------------------------------------

SELECT
  COUNTIF(close_date IS NULL) AS missing_close_date,
  COUNTIF(opp_stage IS NULL) AS missing_stage,
  COUNTIF(opp_type IS NULL) AS missing_type,
  COUNTIF(owner IS NULL) AS missing_owner,
  COUNTIF(team IS NULL) AS missing_team,
  COUNTIF(delta_arr_usd_opp IS NULL) AS missing_delta_arr,
  COUNTIF(probability IS NULL) AS missing_probability
FROM `kpler-494118.kpler_task.Deals`;


-- -------------------------------------
-- 4. Raw Category Check
-- -------------------------------------

SELECT DISTINCT opp_stage FROM `kpler-494118.kpler_task.Deals`;
SELECT DISTINCT opp_type FROM `kpler-494118.kpler_task.Deals`;
SELECT DISTINCT team FROM `kpler-494118.kpler_task.Deals`;


-- -------------------------------------
-- 5. Create Clean Dataset
-- -------------------------------------

-- Cleaned team Column

WITH clean_deals AS (
  SELECT 
    * EXCEPT(rn),
    UPPER(TRIM(team)) AS team_clean,
    UPPER(TRIM(opp_stage)) AS opp_stage_clean,
    UPPER(TRIM(opp_type)) AS opp_type_clean
  FROM (
    SELECT *,
           ROW_NUMBER() OVER (PARTITION BY kpler_id ORDER BY close_date DESC) AS rn
    FROM `kpler-494118.kpler_task.Deals`
    WHERE close_date IS NOT NULL
      AND opp_stage IS NOT NULL
      AND delta_arr_usd_opp IS NOT NULL
  )
  WHERE rn = 1
)

SELECT DISTINCT team_clean FROM clean_deals;

-- Cleaned opp_stage Column

WITH clean_deals AS (
  SELECT 
    * EXCEPT(rn),
    UPPER(TRIM(team)) AS team_clean,
    UPPER(TRIM(opp_stage)) AS opp_stage_clean,
    UPPER(TRIM(opp_type)) AS opp_type_clean
  FROM (
    SELECT *,
           ROW_NUMBER() OVER (PARTITION BY kpler_id ORDER BY close_date DESC) AS rn
    FROM `kpler-494118.kpler_task.Deals`
    WHERE close_date IS NOT NULL
      AND opp_stage IS NOT NULL
      AND delta_arr_usd_opp IS NOT NULL
  )
  WHERE rn = 1
)

SELECT DISTINCT opp_stage_clean FROM clean_deals;


-- =====================================
-- DATA ANALYSIS
-- =====================================

-- Business Logic:
-- Gross ARR = Closed Won deals
-- Churn = Closed Lost Renewals only
-- Net ARR = Gross + Churn
-- Q1: 2026-01-01 - 2026-03-31


-- =====================================
-- Q1: GROSS, CHURN, NET ARR (Q1 2026)
-- =====================================

WITH clean_deals AS (
  SELECT 
    * EXCEPT(rn),
    UPPER(TRIM(team)) AS team_clean,
    UPPER(TRIM(opp_stage)) AS opp_stage_clean,
    UPPER(TRIM(opp_type)) AS opp_type_clean
  FROM (
    SELECT *,
           ROW_NUMBER() OVER (PARTITION BY kpler_id ORDER BY close_date DESC) AS rn
    FROM `kpler-494118.kpler_task.Deals`
    WHERE close_date BETWEEN '2026-01-01' AND '2026-03-31'
      AND opp_stage IS NOT NULL
      AND delta_arr_usd_opp IS NOT NULL
  )
  WHERE rn = 1
)

SELECT
  ROUND(SUM(CASE 
        WHEN opp_stage_clean = 'CLOSED WON' 
        THEN delta_arr_usd_opp ELSE 0 END
  ),2) AS gross_delta_arr,

  ROUND(SUM(CASE 
        WHEN opp_stage_clean = 'CLOSED LOST' 
             AND opp_type_clean = 'RENEWAL'
        THEN delta_arr_usd_opp ELSE 0 END
  ),2) AS churn,

  ROUND(SUM(CASE 
        WHEN opp_stage_clean = 'CLOSED WON' THEN delta_arr_usd_opp
        WHEN opp_stage_clean = 'CLOSED LOST' AND opp_type_clean = 'RENEWAL' THEN delta_arr_usd_opp
        ELSE 0 END
  ),2) AS net_delta_arr

FROM clean_deals;


-- =====================================
-- Q2: NET DELTA ARR BY TEAM
-- =====================================

WITH clean_deals AS (
  SELECT 
    * EXCEPT(rn),
    UPPER(TRIM(team)) AS team_clean,
    UPPER(TRIM(opp_stage)) AS opp_stage_clean,
    UPPER(TRIM(opp_type)) AS opp_type_clean
  FROM (
    SELECT *,
           ROW_NUMBER() OVER (PARTITION BY kpler_id ORDER BY close_date DESC) AS rn
    FROM `kpler-494118.kpler_task.Deals`
    WHERE close_date BETWEEN '2026-01-01' AND '2026-03-31'
      AND opp_stage IS NOT NULL
      AND delta_arr_usd_opp IS NOT NULL
  )
  WHERE rn = 1
)

SELECT
  team_clean AS team,
  ROUND(SUM(CASE 
        WHEN opp_stage_clean = 'CLOSED WON' THEN delta_arr_usd_opp
        WHEN opp_stage_clean = 'CLOSED LOST' AND opp_type_clean = 'RENEWAL' THEN delta_arr_usd_opp
  END),2) AS net_delta_arr
FROM clean_deals
GROUP BY team
ORDER BY net_delta_arr DESC;

-- =====================================
-- Q3: GROSS ARR BY DEAL TYPE
-- =====================================

WITH clean_deals AS (
  SELECT 
    * EXCEPT(rn),
    UPPER(TRIM(team)) AS team_clean,
    UPPER(TRIM(opp_stage)) AS opp_stage_clean,
    UPPER(TRIM(opp_type)) AS opp_type_clean
  FROM (
    SELECT *,
           ROW_NUMBER() OVER (PARTITION BY kpler_id ORDER BY close_date DESC) AS rn
    FROM `kpler-494118.kpler_task.Deals`
    WHERE close_date BETWEEN '2026-01-01' AND '2026-03-31'
      AND opp_stage IS NOT NULL
      AND delta_arr_usd_opp IS NOT NULL
  )
  WHERE rn = 1
)

SELECT
  opp_type_clean AS opp_type,
  ROUND(SUM(CASE WHEN opp_stage_clean = 'CLOSED WON' THEN delta_arr_usd_opp END),2) AS gross_delta_arr
FROM clean_deals
GROUP BY opp_type
ORDER BY gross_delta_arr DESC;


-- =====================================
-- Q4: WIN RATE BY TEAM
-- =====================================

WITH clean_deals AS (
  SELECT 
    * EXCEPT(rn),
    UPPER(TRIM(team)) AS team_clean,
    UPPER(TRIM(opp_stage)) AS opp_stage_clean
  FROM (
    SELECT *,
           ROW_NUMBER() OVER (PARTITION BY kpler_id ORDER BY close_date DESC) AS rn
    FROM `kpler-494118.kpler_task.Deals`
    WHERE close_date BETWEEN '2026-01-01' AND '2026-03-31'
      AND opp_stage IS NOT NULL
  )
  WHERE rn = 1
)

SELECT
  team_clean AS team,
  ROUND(
    SAFE_DIVIDE(
      COUNTIF(opp_stage_clean = 'CLOSED WON'),
      COUNTIF(opp_stage_clean IN ('CLOSED WON','CLOSED LOST'))
    ) * 100, 2
  ) AS win_rate_pct
FROM clean_deals
GROUP BY team
ORDER BY win_rate_pct DESC;


-- =====================================
-- Q5: TOP 5 OWNERS BY GROSS ARR
-- =====================================

WITH clean_deals AS (
  SELECT 
    * EXCEPT(rn),
    UPPER(TRIM(team)) AS team_clean,
    UPPER(TRIM(opp_stage)) AS opp_stage_clean,
    UPPER(TRIM(opp_type)) AS opp_type_clean
  FROM (
    SELECT *,
           ROW_NUMBER() OVER (PARTITION BY kpler_id ORDER BY close_date DESC) AS rn
    FROM `kpler-494118.kpler_task.Deals`
    WHERE close_date BETWEEN '2026-01-01' AND '2026-03-31'
      AND opp_stage IS NOT NULL
      AND delta_arr_usd_opp IS NOT NULL
  )
  WHERE rn = 1
)

SELECT
  owner,
  ROUND(SUM(CASE 
        WHEN opp_stage_clean = 'CLOSED WON' 
        THEN delta_arr_usd_opp ELSE 0 END
  ),2) AS gross_delta_arr
FROM clean_deals
GROUP BY owner
ORDER BY gross_delta_arr DESC
LIMIT 5;


-- =====================================
-- Q6: TOP OWNER PER TEAM + CONTRIBUTION %
-- =====================================

WITH clean_deals AS (
  SELECT 
    * EXCEPT(rn),
    UPPER(TRIM(team)) AS team_clean,
    UPPER(TRIM(opp_stage)) AS opp_stage_clean
  FROM (
    SELECT *,
           ROW_NUMBER() OVER (PARTITION BY kpler_id ORDER BY close_date DESC) AS rn
    FROM `kpler-494118.kpler_task.Deals`
    WHERE close_date BETWEEN '2026-01-01' AND '2026-03-31'
  )
  WHERE rn = 1
),

owner_team AS (
  SELECT
    team_clean,
    owner,
    SUM(CASE WHEN opp_stage_clean = 'CLOSED WON' THEN delta_arr_usd_opp END) AS owner_gross_arr
  FROM clean_deals
  GROUP BY team_clean, owner
),

team_totals AS (
  SELECT
    team_clean,
    SUM(owner_gross_arr) AS team_gross_arr
  FROM owner_team
  GROUP BY team_clean
),

ranked AS (
  SELECT
    o.team_clean,
    o.owner,
    ROUND(o.owner_gross_arr,2) AS owner_gross_arr,
    ROUND(t.team_gross_arr,2) AS team_gross_arr,
    ROUND(SAFE_DIVIDE(o.owner_gross_arr, t.team_gross_arr)*100,2) AS contribution_pct,
    ROW_NUMBER() OVER (PARTITION BY o.team_clean ORDER BY o.owner_gross_arr DESC) AS rn
  FROM owner_team o
  JOIN team_totals t
    ON o.team_clean = t.team_clean
)

SELECT
  team_clean AS team,
  owner,
  owner_gross_arr,
  team_gross_arr,
  contribution_pct
FROM ranked
WHERE rn = 1
ORDER BY team_gross_arr DESC;


-- =====================================
-- Q7: OPEN PIPELINE BY STAGE (Q2 2026)
-- =====================================

WITH clean_deals AS (
  SELECT 
    * EXCEPT(rn),
    UPPER(TRIM(opp_stage)) AS opp_stage_clean
  FROM (
    SELECT *,
           ROW_NUMBER() OVER (PARTITION BY kpler_id ORDER BY close_date DESC) AS rn
    FROM `kpler-494118.kpler_task.Deals`
    WHERE close_date BETWEEN '2026-04-01' AND '2026-06-30'
  )
  WHERE rn = 1
)

SELECT
  opp_stage_clean AS opp_stage,
  ROUND(SUM(delta_arr_usd_opp),2) AS open_pipeline
FROM clean_deals
WHERE opp_stage_clean NOT IN ('CLOSED WON','CLOSED LOST')
GROUP BY opp_stage
ORDER BY open_pipeline DESC;


-- =====================================
-- Q8: WEIGHTED PIPELINE BY QUARTER
-- =====================================

WITH clean_deals AS (
  SELECT 
    * EXCEPT(rn),
    UPPER(TRIM(team)) AS team_clean,
    UPPER(TRIM(opp_stage)) AS opp_stage_clean,
    UPPER(TRIM(opp_type)) AS opp_type_clean
  FROM (
    SELECT *,
           ROW_NUMBER() OVER (PARTITION BY kpler_id ORDER BY close_date DESC) AS rn
    FROM `kpler-494118.kpler_task.Deals`
    WHERE opp_stage IS NOT NULL
      AND delta_arr_usd_opp IS NOT NULL
  )
  WHERE rn = 1
)

SELECT
  FORMAT_DATE('%Y-Q%Q', close_date) AS quarter,
  ROUND(SUM(delta_arr_usd_opp * (probability / 100.0)),2) AS weighted_pipeline
FROM clean_deals
WHERE opp_stage_clean NOT IN ('CLOSED WON', 'CLOSED LOST')
GROUP BY quarter
ORDER BY quarter;


