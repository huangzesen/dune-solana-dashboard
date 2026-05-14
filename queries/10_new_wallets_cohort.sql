-- Query 10: New Solana DEX Traders Per Day
-- A wallet's "first DEX trade day" defines its cohort. This gives a growth-of-userbase metric.
-- Visualization: Bar chart (X = first_trade_day, Y = new_traders)
-- Parameters:
--   {{time_range}}  -- integer, days to look back (default 90)

WITH first_seen AS (
    SELECT
        trader_id,
        MIN(date_trunc('day', block_time)) AS first_trade_day
    FROM dex_solana.trades
    WHERE block_time >= NOW() - INTERVAL '{{time_range}}' DAY
    GROUP BY 1
)
SELECT
    first_trade_day AS day,
    COUNT(*)        AS new_traders
FROM first_seen
WHERE first_trade_day >= NOW() - INTERVAL '{{time_range}}' DAY
GROUP BY 1
ORDER BY 1 DESC
