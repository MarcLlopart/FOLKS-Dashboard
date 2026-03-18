
WITH supply_data AS (
    SELECT 
        json_parse(http_get('https://api.folks.finance/supply?verbose=true&format=true')) AS supply_json
),
chains_extracted AS (
    SELECT
        json_extract_scalar(supply_json, '$.chains.avalanche.name') AS chain,
        CAST(json_extract_scalar(supply_json, '$.chains.avalanche.totalSupply') AS double) AS total_supply
    FROM supply_data
    
    UNION ALL
    
    SELECT
        json_extract_scalar(supply_json, '$.chains.ethereum.name') AS chain,
        CAST(json_extract_scalar(supply_json, '$.chains.ethereum.totalSupply') AS double) AS total_supply
    FROM supply_data
    
    UNION ALL
    
    SELECT
        json_extract_scalar(supply_json, '$.chains.base.name') AS chain,
        CAST(json_extract_scalar(supply_json, '$.chains.base.totalSupply') AS double) AS total_supply
    FROM supply_data
    
    UNION ALL
    
    SELECT
        json_extract_scalar(supply_json, '$.chains.bsc.name') AS chain,
        CAST(json_extract_scalar(supply_json, '$.chains.bsc.totalSupply') AS double) AS total_supply
    FROM supply_data
    
    UNION ALL
    
    SELECT
        json_extract_scalar(supply_json, '$.chains.arbitrum.name') AS chain,
        CAST(json_extract_scalar(supply_json, '$.chains.arbitrum.totalSupply') AS double) AS total_supply
    FROM supply_data
    
    UNION ALL
    
    SELECT
        json_extract_scalar(supply_json, '$.chains.polygon.name') AS chain,
        CAST(json_extract_scalar(supply_json, '$.chains.polygon.totalSupply') AS double) AS total_supply
    FROM supply_data
    
    UNION ALL
    
    SELECT
        json_extract_scalar(supply_json, '$.chains.sei.name') AS chain,
        CAST(json_extract_scalar(supply_json, '$.chains.sei.totalSupply') AS double) AS total_supply
    FROM supply_data
    
    UNION ALL
    
    SELECT
        json_extract_scalar(supply_json, '$.chains.algorand.name') AS chain,
        CAST(json_extract_scalar(supply_json, '$.chains.algorand.totalSupply') AS double) AS total_supply
    FROM supply_data
)

SELECT 
    chain,
    total_supply
FROM chains_extracted
ORDER BY total_supply DESC;