WITH latest_price AS (
    SELECT 
        CAST(json_extract_scalar(coin_data, '$.close') AS double) AS close_price,
        DATE(from_unixtime(CAST(json_extract_scalar(coin_data, '$.timestamp') AS bigint))) AS price_date
    FROM UNNEST(
        CAST(json_parse(
            http_get('https://api.vestigelabs.org/assets/3203964481/candles?interval=86400&start=1762437600&network_id=0&denominating_asset_id=31566704&volume_in_denominating_asset=false'))
        AS array(json))) t(coin_data)
    ORDER BY price_date DESC
    LIMIT 1
),
circulating_supply AS (
    SELECT 
        CAST(json_extract_scalar(
            http_get('https://api.folks.finance/supply'),
            '$.totalCirculatingSupply'
        ) AS double) AS total_circulating_supply
)

SELECT
    cs.total_circulating_supply/1e12,
    lp.close_price AS current_price,
    lp.price_date,
    cs.total_circulating_supply/1e12 * lp.close_price AS market_cap
FROM circulating_supply cs
CROSS JOIN latest_price lp;