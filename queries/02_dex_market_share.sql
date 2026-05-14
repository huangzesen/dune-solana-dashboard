-- Query 2: Solana DEX Market Share (Last N Days)
-- Computes each DEX's share of total Solana spot volume.
-- Visualization: Donut/pie chart (label = project, value = pct_share)
-- Parameters:
--   {{time_range}}  -- integer, days to look back (default 7)

WITH totals AS (
    SELECT
        project,
        SUM(amount_usd) AS volume_usd
    FROM dex_solana.trades
    WHERE block_time >= NOW() - INTERVAL '{{time_range}}' DAY
      AND amount_usd IS NOT NULL
      AND amount_usd < 1e10
    GROUP BY 1
),
grand AS (
    SELECT SUM(volume_usd) AS total_volume FROM totals
)
SELECT
    t.project,
    t.volume_usd,
    ROUND(100.0 * t.volume_usd / g.total_volume, 2) AS pct_share
FROM totals t
CROSS JOIN grand g
WHERE t.volume_usd > 0
ORDER BY t.volume_usd DESC
