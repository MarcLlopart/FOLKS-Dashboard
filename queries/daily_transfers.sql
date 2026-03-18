WITH folks_transfers AS (
    SELECT
        block_date,
        blockchain,
        COUNT(DISTINCT tx_hash) AS transfers
    FROM tokens.transfers
    WHERE block_date >= DATE('2025-09-08')
      AND contract_address = 0xff7f8f301f7a706e3cfd3d2275f5dc0b9ee8009b
    GROUP BY block_date, blockchain
),
-- Per-chain cumulative
chain_cumulative AS (
    SELECT
        block_date,
        blockchain,
        transfers,
        SUM(transfers) OVER (
            PARTITION BY blockchain
            ORDER BY block_date
            ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
        ) AS cumulative_chain_transfers
    FROM folks_transfers
),

-- Global daily totals + global cumulative
global_totals AS (
    SELECT
        block_date,
        SUM(transfers) AS total_transfers,
        SUM(SUM(transfers)) OVER (
            ORDER BY block_date
            ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
        ) AS cumulative_global_transfers
    FROM folks_transfers
    GROUP BY block_date
),

-- Join chain-level and global-level
final AS (
    SELECT
        c.block_date,
        c.blockchain,
        c.transfers,
        c.cumulative_chain_transfers,
        g.total_transfers,
        g.cumulative_global_transfers
    FROM chain_cumulative c
    JOIN global_totals g
      ON c.block_date = g.block_date
)
SELECT *
FROM "final"
WHERE block_date BETWEEN date_add('month', -6, current_date) AND current_date
      and block_date >= DATE('2025-11-06')
ORDER BY block_date, blockchain;
