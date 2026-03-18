
WITH folks_price AS (
    SELECT 
        DATE(from_unixtime(CAST(json_extract_scalar(coin_data, '$.timestamp') AS bigint))) AS "date",
        CAST(json_extract_scalar(coin_data, '$.close') AS double) AS close_price
    FROM UNNEST(
        CAST(json_parse(
            http_get('https://api.vestigelabs.org/assets/3203964481/candles?interval=86400&start=1762437600&network_id=0&denominating_asset_id=31566704&volume_in_denominating_asset=false'))
        AS array(json))) t(coin_data)
),

folks_transfers AS (
    SELECT
        block_date,
        blockchain,
        SUM(amount_raw) / 1e6 AS transferred_amt
    FROM tokens.transfers
    WHERE block_date >= DATE('2025-09-08')
      AND contract_address = 0xff7f8f301f7a706e3cfd3d2275f5dc0b9ee8009b
    GROUP BY block_date, blockchain
),

chain_cumulative AS (
    SELECT
        ft.block_date,
        ft.blockchain,
        ft.transferred_amt,
        p.close_price,
        -- Daily USD value
        ft.transferred_amt * p.close_price AS transferred_amt_usd,
        -- Cumulative token amount per chain
        SUM(ft.transferred_amt) OVER (
            PARTITION BY ft.blockchain
            ORDER BY ft.block_date
            ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
        ) AS cumulative_transferred_amt,
        SUM(ft.transferred_amt * p.close_price) OVER (
            PARTITION BY ft.blockchain
            ORDER BY ft.block_date
            ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
        ) AS cumulative_transferred_amt_usd
    FROM folks_transfers ft
    LEFT JOIN folks_price p
        ON ft.block_date = p."date"
),

global_totals AS (
    SELECT
        block_date,
        -- Daily global totals
        SUM(transferred_amt) AS total_transferred_amt,
        SUM(transferred_amt_usd) AS total_transferred_amt_usd,
        -- Cumulative global totals
        SUM(SUM(transferred_amt)) OVER (
            ORDER BY block_date
            ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
        ) AS cumulative_global_transferred_amt,
        SUM(SUM(transferred_amt_usd)) OVER (
            ORDER BY block_date
            ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
        ) AS cumulative_global_transferred_amt_usd
    FROM chain_cumulative
    GROUP BY block_date
),

-- Step 5: Join chain-level and global-level data
final AS (
    SELECT
        c.block_date,
        c.blockchain,
        -- Per-chain daily values
        c.transferred_amt,
        c.transferred_amt_usd,
        c.close_price,
        -- Per-chain cumulative values
        c.cumulative_transferred_amt,
        c.cumulative_transferred_amt_usd,
        -- Global daily totals
        g.total_transferred_amt,
        g.total_transferred_amt_usd,
        -- Global cumulative totals
        g.cumulative_global_transferred_amt,
        g.cumulative_global_transferred_amt_usd
    FROM chain_cumulative c
    JOIN global_totals g
        ON c.block_date = g.block_date
)

-- Step 6: Filter for last 6 months and format output
SELECT 
    block_date,
    blockchain,
    -- Daily metrics
    transferred_amt AS daily_tokens,
    transferred_amt_usd AS daily_usd,
    close_price AS token_price,
    -- Chain cumulative metrics
    cumulative_transferred_amt AS chain_cumulative_tokens,
    cumulative_transferred_amt_usd AS chain_cumulative_usd,
    -- Global daily metrics
    total_transferred_amt AS global_daily_tokens,
    total_transferred_amt_usd AS global_daily_usd,
    -- Global cumulative metrics
    cumulative_global_transferred_amt AS global_cumulative_tokens,
    cumulative_global_transferred_amt_usd AS global_cumulative_usd
FROM final
WHERE block_date BETWEEN date_add('month', -6, CURRENT_DATE) AND CURRENT_DATE
  AND block_date >= DATE('2025-11-06')
ORDER BY block_date, blockchain;