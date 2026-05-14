-- Query 6: Solana NFT Marketplace Volume (Daily)
-- Tracks daily NFT trading volume across Magic Eden, Tensor, Hadeswap, etc.
-- Visualization: Stacked bar chart (X = day, Y = volume_usd, color = project)
-- Parameters:
--   {{time_range}}  -- integer, days to look back (default 30)

SELECT
    date_trunc('day', block_time)       AS day,
    project,
    SUM(amount_usd)                     AS volume_usd,
    SUM(amount_original)                AS volume_sol,
    COUNT(*)                            AS trade_count,
    COUNT(DISTINCT buyer)               AS unique_buyers,
    COUNT(DISTINCT seller)              AS unique_sellers
FROM nft_solana.trades
WHERE block_time >= NOW() - INTERVAL '{{time_range}}' DAY
  AND amount_usd IS NOT NULL
  AND project IN ('magiceden_v2', 'tensorswap', 'tensor', 'hadeswap', 'solanart', 'hyperspace')
GROUP BY 1, 2
ORDER BY 1 DESC, 3 DESC
