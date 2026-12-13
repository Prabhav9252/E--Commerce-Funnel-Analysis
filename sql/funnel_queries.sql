-- =====================================================================
-- Funnel analysis in SQL (same logic as the Python notebook)
-- Table: events(User_ID, Session_ID, Event, Timestamp, Device, Region,
--               Channel, Product_Category, Revenue, Bounce_Flag)
-- One row per funnel event. Written in standard SQL (CTEs + window
-- functions); tested on SQLite, works on PostgreSQL / MySQL 8+ with
-- minor date-function changes.
-- =====================================================================

-- 1) Session-level table: how deep did each session get?
--    Browse=1, Add to Cart=2, Checkout=3, Purchase=4
CREATE VIEW IF NOT EXISTS session_summary AS
SELECT
    Session_ID,
    MIN(Timestamp) AS session_start,
    MAX(CASE Event WHEN 'Browse'      THEN 1
                   WHEN 'Add to Cart' THEN 2
                   WHEN 'Checkout'    THEN 3
                   WHEN 'Purchase'    THEN 4 END) AS max_stage,
    MAX(Revenue) AS revenue
FROM events
GROUP BY Session_ID;

-- 2) Overall funnel: sessions that reached AT LEAST each stage,
--    conversion vs Browse, and drop-off vs the previous stage
WITH stages AS (
    SELECT 1 AS stage_no, 'Browse'      AS stage UNION ALL
    SELECT 2, 'Add to Cart' UNION ALL
    SELECT 3, 'Checkout'    UNION ALL
    SELECT 4, 'Purchase'
),
reached AS (
    SELECT s.stage_no, s.stage,
           COUNT(ss.Session_ID) AS sessions
    FROM stages s
    LEFT JOIN session_summary ss ON ss.max_stage >= s.stage_no
    GROUP BY s.stage_no, s.stage
)
SELECT
    stage,
    sessions,
    ROUND(100.0 * sessions / FIRST_VALUE(sessions) OVER (ORDER BY stage_no), 2) AS conversion_rate_pct,
    ROUND(100.0 * (1 - sessions * 1.0 / LAG(sessions) OVER (ORDER BY stage_no)), 2) AS drop_off_pct
FROM reached
ORDER BY stage_no;

-- 3) Headline KPIs
SELECT
    COUNT(*)                                             AS total_sessions,
    SUM(CASE WHEN max_stage = 4 THEN 1 ELSE 0 END)       AS orders,
    ROUND(100.0 * SUM(CASE WHEN max_stage = 4 THEN 1 ELSE 0 END) / COUNT(*), 2) AS conversion_rate_pct,
    ROUND(SUM(revenue), 2)                               AS total_revenue,
    ROUND(SUM(revenue) * 1.0 / SUM(CASE WHEN max_stage = 4 THEN 1 ELSE 0 END), 2) AS avg_order_value,
    ROUND(100.0 * SUM(CASE WHEN max_stage < 4 THEN 1 ELSE 0 END) / COUNT(*), 2)    AS bounce_rate_pct
FROM session_summary;

-- 4) Conversion by channel (segment taken from each session's Browse row)
SELECT
    e.Channel,
    COUNT(*)                                   AS sessions,
    SUM(CASE WHEN ss.max_stage = 4 THEN 1 ELSE 0 END) AS purchases,
    ROUND(100.0 * SUM(CASE WHEN ss.max_stage = 4 THEN 1 ELSE 0 END) / COUNT(*), 2) AS conversion_rate_pct,
    ROUND(SUM(ss.revenue) * 1.0 / NULLIF(SUM(CASE WHEN ss.max_stage = 4 THEN 1 ELSE 0 END), 0), 2) AS avg_order_value
FROM events e
JOIN session_summary ss ON ss.Session_ID = e.Session_ID
WHERE e.Event = 'Browse'
GROUP BY e.Channel
ORDER BY conversion_rate_pct DESC;
-- Swap e.Channel for e.Region, e.Device or e.Product_Category for the other cuts.

-- 5) Daily conversion trend (by session start date)
SELECT
    DATE(session_start)                                   AS day,
    COUNT(*)                                              AS sessions,
    SUM(CASE WHEN max_stage = 4 THEN 1 ELSE 0 END)        AS purchases,
    ROUND(100.0 * SUM(CASE WHEN max_stage = 4 THEN 1 ELSE 0 END) / COUNT(*), 2) AS conversion_rate_pct
FROM session_summary
GROUP BY DATE(session_start)
ORDER BY day;

-- 6) What-if: win back 10% of abandoned checkouts at the average order value
SELECT
    SUM(CASE WHEN max_stage = 3 THEN 1 ELSE 0 END)        AS abandoned_checkouts,
    ROUND(SUM(CASE WHEN max_stage = 3 THEN 1 ELSE 0 END) * 0.10
          * (SUM(revenue) * 1.0 / SUM(CASE WHEN max_stage = 4 THEN 1 ELSE 0 END)), 0) AS recovery_opportunity
FROM session_summary;
