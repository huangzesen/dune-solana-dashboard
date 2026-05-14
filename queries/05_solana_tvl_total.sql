-- Query 5: Solana Total TVL (Single Line)
-- Aggregate TVL across all Solana DeFi protocols per day.
-- Visualization: Area chart (X = day, Y = tvl_usd)
-- Counter (latest day) suitable for a big-number tile.
-- Parameters:
--   {{time_range}}  -- integer, days to look back (default 180)

SELECT
    date_trunc('day', day)  AS day,
    SUM(total_app_tvl)      AS tvl_usd
FROM dune.defillama.dataset_protocols_tvl
WHERE chain = 'Solana'
  AND day >= NOW() - INTERVAL '{{time_range}}' DAY
GROUP BY 1
ORDER BY 1
