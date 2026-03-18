WITH token AS (
    SELECT
        blockchain,
        decimals,
        contract_address
    FROM tokens.erc20
    WHERE contract_address = 0xff7f8f301f7a706e3cfd3d2275f5dc0b9ee8009b
),

transfers AS (
    SELECT
        t.blockchain,
        t.block_date,
        t."from" AS from_address,
        t."to" AS to_address,
        t.amount_raw,
        tok.decimals
    FROM tokens.transfers t
    JOIN token tok
      ON t.contract_address = tok.contract_address
     AND t.blockchain = tok.blockchain
    WHERE t.contract_address = 0xff7f8f301f7a706e3cfd3d2275f5dc0b9ee8009b
          AND t.block_date >= DATE('2025-09-08')
),

classified AS (
    SELECT
        blockchain,
        block_date,
        -- convert raw → human units via decimals
        amount_raw / POW(10, decimals) AS amount,
        CASE WHEN from_address IN (
            0x0000000000000000000000000000000000000000,
            0x000000000000000000000000000000000000dead,
            0x000000000000000000000000000000000000dEaD
            )
             THEN 1 ELSE 0 END AS is_mint,
        CASE WHEN to_address IN (
            0x0000000000000000000000000000000000000000,
            0x000000000000000000000000000000000000dead,
            0x000000000000000000000000000000000000dEaD
            )
             THEN 1 ELSE 0 END AS is_burn
    FROM transfers
),

daily AS (
    SELECT
        blockchain,
        block_date,
        SUM(CASE WHEN is_mint = 1 THEN amount ELSE 0 END) AS mint,
        SUM(CASE WHEN is_burn = 1 THEN amount ELSE 0 END) AS burn,
        SUM(CASE WHEN is_mint = 1 THEN amount ELSE 0 END)
        - SUM(CASE WHEN is_burn = 1 THEN amount ELSE 0 END)
            AS net_mint_burn
    FROM classified
    GROUP BY blockchain, block_date
),

cumulative AS (
    SELECT
        blockchain,
        block_date,
        mint,
        burn,
        net_mint_burn,
        SUM(net_mint_burn)
            OVER (PARTITION BY blockchain ORDER BY block_date
                  ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW)
            AS cumulative_supply
    FROM daily
)

SELECT *
FROM cumulative
where block_date >= DATE('2025-11-06')
ORDER BY blockchain, block_date;
