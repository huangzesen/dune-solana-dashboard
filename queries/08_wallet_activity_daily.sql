-- Query 8: Solana Daily Active Wallets & Transactions
-- Cheap version: counts unique fee payers per day from solana.transactions.
-- Filters out vote transactions (which dominate raw counts).
-- Visualization: Dual-axis line chart (Y1 = daily_active_wallets, Y2 = tx_count)
-- Parameters:
--   {{time_range}}  -- integer, days to look back (default 30)

SELECT
    date_trunc('day', block_time)               AS day,
    COUNT(DISTINCT fee_payer)                   AS daily_active_wallets,
    COUNT(*)                                    AS tx_count,
    SUM(fee) / 1e9                              AS total_fees_sol
FROM solana.transactions
WHERE block_time >= NOW() - INTERVAL '{{time_range}}' DAY
  AND NOT is_vote
  AND success = true
GROUP BY 1
ORDER BY 1 DESC
