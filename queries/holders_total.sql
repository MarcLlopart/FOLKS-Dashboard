WITH
folks_token_transfers AS (
    SELECT
        blockchain as chain,
        "from" AS from_address,
        "to" AS to_address,
        CAST(amount_raw AS DOUBLE) / 1e6 AS token_qty
    FROM tokens.transfers
    WHERE DATE(block_time) >= CAST('2025-11-06' AS TIMESTAMP)
        AND contract_address = 0xff7f8f301f7a706e3cfd3d2275f5dc0b9ee8009b
        AND blockchain IN ('base', 'avalanche_c', 'bnb', 'sei', 'polygon', 'arbitrum', 'ethereum')
),
-- 1. Gross outgoing per address per chain
outgoing_transfers AS (
    SELECT
        chain,
        from_address,
        SUM(token_qty) AS total_outgoing
    FROM folks_token_transfers
    GROUP BY chain, from_address
),
-- 2. Gross incoming per address per chain
incoming_transfers AS (
    SELECT
        chain,
        to_address,
        SUM(token_qty) AS total_incoming
    FROM folks_token_transfers
    GROUP BY chain, to_address
),
-- 3. Calculate net holdings per address per chain
net_holdings AS (
    SELECT
        COALESCE(o.chain, i.chain) AS chain,
        COALESCE(o.from_address, i.to_address) AS address,
        COALESCE(i.total_incoming, 0) AS total_incoming,
        COALESCE(o.total_outgoing, 0) AS total_outgoing,
        COALESCE(i.total_incoming, 0) - COALESCE(o.total_outgoing, 0) AS net_holdings
    FROM outgoing_transfers o
    FULL OUTER JOIN incoming_transfers i
        ON o.from_address = i.to_address
        AND o.chain = i.chain
),
-- 4. Filter for holders with positive balance
holders AS (
    SELECT
        chain,
        address,
        net_holdings
    FROM net_holdings
    WHERE net_holdings > 0
)
-- Final result: Count holders by chain
SELECT
    chain,
    COUNT(DISTINCT address) AS number_of_holders,
    SUM(net_holdings) AS total_supply_held
FROM holders
GROUP BY chain
ORDER BY number_of_holders DESC