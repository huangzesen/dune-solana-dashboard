-- Query 1: Solana DEX Volume by Project (Daily)
-- Tracks daily trading volume across Raydium, Jupiter, Orca, Phoenix, Lifinity, Meteora.
-- Visualization: Stacked area chart (X = day, Y = volume_usd, color = project)
-- Parameters:
--   {{time_range}}  -- integer, days to look back (default 30)
--
-- Dune tables used:
--   dex_solana.trades  -- curated spellbook table normalizing Solana DEX trades

SELECT
    date_trunc('day', block_time)                       AS day,
    project,
    SUM(amount_usd)                                     AS volume_usd,
    COUNT(*)                                            AS trade_count,
    COUNT(DISTINCT trader_id)                           AS unique_traders
FROM dex_solana.trades
WHERE block_time >= NOW() - INTERVAL '{{time_range}}' DAY
  AND amount_usd IS NOT NULL
  AND amount_usd < 1e10  -- guard against oracle blow-ups on low-liq pairs
  AND project IN ('raydium', 'jupiter', 'orca', 'phoenix', 'lifinity', 'meteora')
GROUP BY 1, 2
ORDER BY 1 DESC, 3 DESC
