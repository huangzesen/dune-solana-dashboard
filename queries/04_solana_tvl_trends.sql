-- Query 4: Solana TVL Trends by Protocol
-- Sources TVL from DefiLlama's daily snapshot mirror in Dune.
-- Visualization: Line chart (X = day, Y = tvl_usd, color = protocol) + line for total
-- Parameters:
--   {{time_range}}  -- integer, days to look back (default 90)
--
-- Note: If `dune.defillama.dataset_protocols_tvl` is unavailable in your tier,
-- fall back to the community-maintained `defillama.tvl` table — the schema is identical.

SELECT
    date_trunc('day', day)                              AS day,
    name                                                AS protocol,
    SUM(total_app_tvl)                                  AS tvl_usd
FROM dune.defillama.dataset_protocols_tvl
WHERE chain = 'Solana'
  AND day >= NOW() - INTERVAL '{{time_range}}' DAY
  AND name IN (
      'Jito', 'Marinade Finance', 'Kamino Lend', 'MarginFi',
      'Raydium', 'Orca', 'Jupiter Perpetual Exchange',
      'Drift', 'Meteora', 'Sanctum', 'Solend'
  )
GROUP BY 1, 2
ORDER BY 1 DESC, 3 DESC
