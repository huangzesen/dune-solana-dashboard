-- Query 7: Solana NFT Marketplace Share
-- Visualization: Donut chart
-- Parameters:
--   {{time_range}}  -- integer, days to look back (default 7)

WITH totals AS (
    SELECT project, SUM(amount_usd) AS volume_usd
    FROM nft_solana.trades
    WHERE block_time >= NOW() - INTERVAL '{{time_range}}' DAY
      AND amount_usd IS NOT NULL
    GROUP BY 1
),
g AS (SELECT SUM(volume_usd) AS total FROM totals)
SELECT
    t.project,
    t.volume_usd,
    ROUND(100.0 * t.volume_usd / g.total, 2) AS pct_share
FROM totals t CROSS JOIN g
WHERE t.volume_usd > 0
ORDER BY t.volume_usd DESC
