
WITH
base07_prices AS (
    SELECT
        dt,
        token_address,
        token_name,
        price,
        blockchain
    FROM query_4230395
),
KNINEPrices AS (
    SELECT *
    FROM base07_prices
    WHERE token_name = 'KNINE'
),
UniswapKNINETrades AS (
    SELECT
        DATE_TRUNC('day', block_time) AS dt,
        block_time,
        block_number,
        tx_hash,
        tx_from,
        tx_to,
        token_bought_symbol,
        token_bought_amount,
        token_sold_symbol,
        token_sold_amount,
        amount_usd,
        token_bought_address,
        token_sold_address,
        token_bought_symbol = 'KNINE' AS is_buy,
        token_sold_symbol = 'KNINE' AS is_sell,
        CASE
            WHEN token_bought_symbol = 'KNINE' THEN token_bought_amount
            WHEN token_sold_symbol = 'KNINE' THEN token_sold_amount
        END AS knine_amount,
        CASE
            WHEN token_bought_symbol = 'WETH' THEN token_bought_amount
            WHEN token_sold_symbol = 'WETH' THEN token_sold_amount
            -- ELSE 0
        END AS weth_amount
    FROM uniswap.trades
    WHERE
        block_time >= CAST('2024-03-01' AS TIMESTAMP)
        AND blockchain = 'ethereum'
        -- KNINE
        AND 0x91fbb2503ac69702061f1ac6885759fc853e6eae IN (token_bought_address, token_sold_address)
),
FillMissingPrices AS (
    SELECT
        dt,
        block_time,
        block_number,
        tx_hash,
        tx_from,
        tx_to,
        token_bought_symbol,
        token_bought_amount,
        token_sold_symbol,
        token_sold_amount,
        token_bought_address,
        token_sold_address,
        is_buy,
        is_sell,
        knine_amount,
        weth_amount,
        COALESCE(amount_usd, knine_amount * p.price) AS amount_usd
    FROM UniswapKNINETrades t
    LEFT JOIN KNINEPrices p USING (dt)
),
UniswapTradesDailySummary AS (
    SELECT
        dt,
        
        COUNT(*)          AS num_trades,
        COUNT_IF(is_buy)  AS num_buys,
        COUNT_IF(is_sell) AS num_sells,
        
        SUM(amount_usd)                 AS total_volume_usd,
        SUM(IF(is_buy, amount_usd, 0))  AS buy_volume_usd,
        SUM(IF(is_sell, amount_usd, 0)) AS sell_volume_usd,
        
        SUM(IF(is_buy, token_bought_amount, 0))  AS total_knine_bought,
        SUM(IF(is_sell, token_sold_amount, 0))   AS total_knine_sold,
        SUM(knine_amount)                        AS total_knine_volume
    FROM FillMissingPrices
    GROUP BY
        dt
)
SELECT
    dt,
    num_trades,
    num_buys,
    num_sells,
    buy_volume_usd,
    sell_volume_usd,
    total_volume_usd,
    total_knine_bought,
    total_knine_sold,
    total_knine_volume
FROM UniswapTradesDailySummary
ORDER BY dt DESC;
