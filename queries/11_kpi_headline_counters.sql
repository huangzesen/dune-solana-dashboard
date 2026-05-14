-- Query 11: Headline KPI Counters (24h)
-- Single-row result intended for "big number" counter tiles at the top of the dashboard.
-- Visualization: 4x Counter widgets bound to the columns of this single row.

WITH dex AS (
    SELECT
        SUM(amount_usd)            AS dex_volume_24h,
        COUNT(DISTINCT trader_id)  AS dex_traders_24h
    FROM dex_solana.trades
    WHERE block_time >= NOW() - INTERVAL '24' HOUR
      AND amount_usd IS NOT NULL
),
nft AS (
    SELECT SUM(amount_usd) AS nft_volume_24h
    FROM nft_solana.trades
    WHERE block_time >= NOW() - INTERVAL '24' HOUR
      AND amount_usd IS NOT NULL
),
tvl AS (
    SELECT SUM(total_app_tvl) AS tvl_now
    FROM dune.defillama.dataset_protocols_tvl
    WHERE chain = 'Solana'
      AND day = (SELECT MAX(day) FROM dune.defillama.dataset_protocols_tvl WHERE chain = 'Solana')
)
SELECT
    dex.dex_volume_24h,
    dex.dex_traders_24h,
    nft.nft_volume_24h,
    tvl.tvl_now
FROM dex, nft, tvl
