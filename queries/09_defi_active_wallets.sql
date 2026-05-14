-- Query 9: Solana DeFi-Active Wallets (Higher Signal)
-- Counts unique wallets that touched at least one named DEX in the day.
-- More meaningful than raw "active wallets" because Solana has heavy bot/spam traffic.
-- Visualization: Line chart with 7-day moving average overlay
-- Parameters:
--   {{time_range}}  -- integer, days to look back (default 60)

WITH daily AS (
    SELECT
        date_trunc('day', block_time) AS day,
        COUNT(DISTINCT trader_id)     AS dex_active_wallets,
        COUNT(*)                      AS dex_trade_count,
        SUM(amount_usd)               AS dex_volume_usd
    FROM dex_solana.trades
    WHERE block_time >= NOW() - INTERVAL '{{time_range}}' DAY
      AND amount_usd IS NOT NULL
    GROUP BY 1
)
SELECT
    day,
    dex_active_wallets,
    dex_trade_count,
    dex_volume_usd,
    AVG(dex_active_wallets) OVER (ORDER BY day ROWS BETWEEN 6 PRECEDING AND CURRENT ROW) AS active_wallets_7d_ma
FROM daily
ORDER BY day DESC
