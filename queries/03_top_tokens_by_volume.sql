-- Query 3: Top Solana Tokens by DEX Volume
-- Aggregates both legs of every swap into per-token volume.
-- Visualization: Bar chart (label = symbol, value = volume_usd) + table
-- Parameters:
--   {{time_range}}  -- integer, days to look back (default 7)
--   {{top_n}}       -- integer, how many tokens to show (default 25)

WITH legs AS (
    SELECT
        token_bought_mint_address AS mint,
        token_bought_symbol       AS symbol,
        amount_usd
    FROM dex_solana.trades
    WHERE block_time >= NOW() - INTERVAL '{{time_range}}' DAY
      AND amount_usd IS NOT NULL
      AND amount_usd < 1e10

    UNION ALL

    SELECT
        token_sold_mint_address,
        token_sold_symbol,
        amount_usd
    FROM dex_solana.trades
    WHERE block_time >= NOW() - INTERVAL '{{time_range}}' DAY
      AND amount_usd IS NOT NULL
      AND amount_usd < 1e10
)
SELECT
    COALESCE(symbol, SUBSTR(mint, 1, 6) || '…')        AS token,
    mint,
    SUM(amount_usd) / 2                                AS volume_usd,
    -- divide by 2 since each trade contributes both a buy leg and sell leg
    COUNT(*) / 2                                       AS trade_count
FROM legs
WHERE mint IS NOT NULL
GROUP BY 1, 2
ORDER BY volume_usd DESC
LIMIT {{top_n}}
