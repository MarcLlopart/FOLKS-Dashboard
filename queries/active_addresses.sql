WITH folks_senders AS (
    SELECT
        block_date,
        blockchain,
        COUNT(DISTINCT "from") AS unique_senders
    FROM tokens.transfers
    WHERE block_date >= DATE('2025-09-08')
      AND contract_address = 0xff7f8f301f7a706e3cfd3d2275f5dc0b9ee8009b
    GROUP BY block_date, blockchain
)
SELECT *
FROM folks_senders
WHERE block_date BETWEEN date_add('month', -6, current_date) AND current_date
      and block_date >= DATE('2025-11-06')
ORDER BY block_date, blockchain;
