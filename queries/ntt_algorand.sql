WITH evm_transfers AS (
    SELECT
        blockchain AS source,
        tx_hash as transaction_hash
    FROM tokens.transfers
    WHERE contract_address = 0xff7f8f301f7a706e3cfd3d2275f5dc0b9ee8009b
      AND block_date >= date('2025-11-06')
),
folks_price as (
SELECT 
    DATE(from_unixtime(CAST(json_extract_scalar(coin_data, '$.timestamp') AS bigint))) AS "date",
    CAST(json_extract_scalar(coin_data, '$.close') AS double) AS close_price
FROM UNNEST(
    CAST(json_parse(
        http_get('https://api.vestigelabs.org/assets/3203964481/candles?interval=86400&start=1762437600&network_id=0&denominating_asset_id=31566704&volume_in_denominating_asset=false'))
    AS array(json))) t(coin_data)
),
all_transactions AS (
    SELECT
        'ethereum' AS source,
        "hash",
        "data",
        block_time AS block_timestamp
    FROM ethereum.transactions
    WHERE block_date >= date('2025-11-06')
      AND substr("data",1,4) = 0x39bb39eb
    UNION ALL SELECT
        'arbitrum', "hash", "data", block_time
    FROM arbitrum.transactions
    WHERE block_date >= date('2025-11-06')
      AND substr("data",1,4) = 0x39bb39eb
    UNION ALL SELECT
        'polygon', "hash", "data", block_time
    FROM polygon.transactions
    WHERE block_date >= date('2025-11-06')
      AND substr("data",1,4) = 0x39bb39eb
    UNION ALL SELECT
        'avalanche_c', "hash", "data", block_time
    FROM avalanche_c.transactions
    WHERE block_date >= date('2025-11-06')
      AND substr("data",1,4) = 0x39bb39eb
    UNION ALL SELECT
        'base', "hash", "data", block_time
    FROM base.transactions
    WHERE block_date >= date('2025-11-06')
      AND substr("data",1,4) = 0x39bb39eb
    UNION ALL SELECT
        'bnb', "hash", "data", block_time
    FROM bnb.transactions
    WHERE block_date >= date('2025-11-06')
      AND substr("data",1,4) = 0x39bb39eb
    UNION ALL SELECT
        'sei', "hash", "data", block_time
    FROM sei.transactions
    WHERE block_date >= date('2025-11-06')
      AND substr("data",1,4) = 0x39bb39eb
),
decoded AS (
    SELECT
        t.source,
        t."hash" AS tx_hash,
        t."data",
        date(t.block_timestamp) as "date",
        -------------------------------------------------------------------
        -- amount_raw = uint256 at slot 1 (bytes 32–63 after selector)
        -------------------------------------------------------------------
        TRY_CAST(
          from_big_endian_64(substr(substr(t."data", 5 + 32*1, 32), 25, 8))
          AS DECIMAL(38,0)
        ) AS amount_raw,
        -------------------------------------------------------------------
        TRY_CAST(
          from_big_endian_32(substr(substr(t."data", 5 + 32*2, 32), 29, 4))
          AS INTEGER
        ) AS recipient_chain_id
    FROM all_transactions t
    INNER JOIN evm_transfers e
        ON t."hash" = e.transaction_hash
        AND t.source = e.source
),
-- algorand chain id
chain_ids AS (
    SELECT * FROM (VALUES
        ('algorand', 8)
    ) AS t(chain, chainId)
),
aggregated AS (
    SELECT
        d.source,
        d."date",
        SUM(amount_raw) / 1e6 AS value,
        MAX(p.close_price) AS close_price  -- Get the price for this date
    FROM decoded d
    LEFT JOIN chain_ids c
        ON d.recipient_chain_id = c.chainId
    LEFT JOIN folks_price p
        ON d."date" = p."date"
    WHERE d.recipient_chain_id = 8
    GROUP BY d.source, d."date"
)
SELECT
    source,
    SUM(value) AS value,
    SUM(value * close_price) AS value_usd
FROM aggregated
GROUP BY source
ORDER BY value DESC;