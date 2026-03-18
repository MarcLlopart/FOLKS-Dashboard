WITH folks_price AS (
    SELECT 
        DATE(from_unixtime(CAST(json_extract_scalar(coin_data, '$.timestamp') AS bigint))) AS "date",
        CAST(json_extract_scalar(coin_data, '$.close') AS double) AS close_price
    FROM UNNEST(
        CAST(json_parse(
            http_get('https://api.vestigelabs.org/assets/3203964481/candles?interval=86400&start=1762437600&network_id=0&denominating_asset_id=31566704&volume_in_denominating_asset=false'))
        AS array(json))) t(coin_data)
)

SELECT
    COUNT(DISTINCT t.tx_hash) AS transfers,
    COUNT(DISTINCT t."from") AS unique_senders,
    SUM(t.amount_raw) / 1e6 AS total_amount_transferred,
    SUM((t.amount_raw / 1e6) * p.close_price)/1e6 AS total_amount_transferred_usd
FROM tokens.transfers t
LEFT JOIN folks_price p
    ON t.block_date = p."date"
WHERE t.block_date >= DATE('2025-09-08')
  AND t.contract_address = 0xff7f8f301f7a706e3cfd3d2275f5dc0b9ee8009b