/* #######################################################################

base07_prices

Token Prices:
- ETH
- WETH
- BONE
- knBONE
- KNINE

Use this table:

WITH
base07_prices AS (
    SELECT
        dt,
        token_address,
        token_name,
        price,
        blockchain
    FROM query_4230395
)
SELECT * FROM base07_prices

######################################################################### */


WITH
DaySequence AS (
    SELECT
        cast(date_column as date) as dt
    FROM
        (VALUES
            SEQUENCE(
                DATE('2024-03-01'),
                cast(date_trunc('day', current_timestamp) as date),
                INTERVAL '1' DAY
            )
        ) as t1(date_array)
    CROSS JOIN unnest(date_array) as t2(date_column)
),
ETHPrices AS (
    SELECT
        DATE_TRUNC('day', "timestamp") AS dt,
        "timestamp",
        contract_address,
        symbol,
        COALESCE(
            price,
            LAST_VALUE(price) IGNORE NULLS OVER (ORDER BY "timestamp")
        ) AS price
    FROM prices.day
    WHERE
        "timestamp" >= CAST('2024-03-01' AS TIMESTAMP)
        AND symbol = 'ETH'
        AND blockchain = 'ethereum'
        AND contract_address = 0x0000000000000000000000000000000000000000
),
ETHPricesAllDays AS (
    SELECT
        dt,
        COALESCE(pd.contract_address, 0x0000000000000000000000000000000000000000) AS contract_address,
        COALESCE(pd.symbol, 'ETH') AS symbol,
        COALESCE(
            price,
            LAST_VALUE(price) IGNORE NULLS OVER (ORDER BY "timestamp")
        ) AS price
    FROM DaySequence ds
    LEFT JOIN ETHPrices pd USING (dt)
)
-- SELECT *
-- FROM ETHPricesAllDays
-- ORDER BY dt DESC;
,
BONEPrices AS (
    SELECT
        DATE_TRUNC('day', "timestamp") AS dt,
        "timestamp",
        contract_address,
        symbol,
        COALESCE(
            price,
            LAST_VALUE(price) IGNORE NULLS OVER (ORDER BY "timestamp")
        ) AS price
    FROM
        prices.day
    WHERE
        "timestamp" >= CAST('2024-03-01' AS TIMESTAMP)
        AND symbol = 'BONE'
        AND blockchain = 'ethereum'
        AND contract_address = 0x9813037ee2218799597d83D4a5B6F3b6778218d9
),
BONEPricesAllDays AS (
    SELECT
        dt,
        COALESCE(pd.contract_address, 0x9813037ee2218799597d83D4a5B6F3b6778218d9) AS contract_address,
        COALESCE(pd.symbol, 'BONE') AS symbol,
        COALESCE(price, LAST_VALUE(price) IGNORE NULLS OVER (ORDER BY "timestamp")) AS price
    FROM DaySequence ds
    LEFT JOIN BONEPrices pd USING (dt)
),
KNINETrades AS (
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
        END AS weth_amount
    FROM uniswap.trades
    WHERE
        block_time >= CAST('2024-03-01' AS TIMESTAMP)
        AND blockchain = 'ethereum'
        -- KNINE
        AND 0x91fbb2503ac69702061f1ac6885759fc853e6eae IN (token_bought_address, token_sold_address)
        -- WETH
        AND 0xc02aaa39b223fe8d0a0e5c4f27ead9083c756cc2 IN (token_bought_address, token_sold_address)
),
KNINETradesDailySummary AS (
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

        SUM(knine_amount) AS total_knine_traded,
        SUM(weth_amount)  AS total_weth_traded
    FROM KNINETrades
    GROUP BY
        dt
),
UniswapDailySummary AS (
    SELECT
        dt,
        k.num_trades,
        k.num_buys,
        k.num_sells,
        k.total_volume_usd,
        k.buy_volume_usd,
        k.sell_volume_usd,
        k.total_knine_bought,
        k.total_knine_sold,
        k.total_knine_traded,
        k.total_weth_traded,
        p.price AS eth_price,
        p.price * k.total_weth_traded AS total_weth_usd,
        (p.price * k.total_weth_traded) / k.total_knine_traded AS knine_price_usd
    FROM KNINETradesDailySummary k
    LEFT JOIN ETHPricesAllDays p USING (dt)
),
KNINEPricesAllDays AS (
    SELECT
        dt,
        -- num_trades,
        -- num_buys,
        -- num_sells,
        -- total_volume_usd,
        -- buy_volume_usd,
        -- sell_volume_usd,
        -- total_knine_bought,
        -- total_knine_sold,
        -- total_knine_traded,
        -- total_weth_traded,
        -- eth_price,
        -- total_weth_usd,
        0x91fbb2503ac69702061f1ac6885759fc853e6eae AS token_address,
        'KNINE' AS token_name,
        knine_price_usd AS price
    FROM UniswapDailySummary
),
AllPrices AS (
    SELECT dt, token_address, token_name, price, 'ethereum' AS blockchain
    FROM KNINEPricesAllDays
    UNION ALL
    SELECT *, 'ethereum' AS blockchain
    FROM BONEPricesAllDays
    UNION ALL
    SELECT *, 'ethereum' AS blockchain
    FROM ETHPricesAllDays
    UNION ALL
    SELECT dt, 0xc02aaa39b223fe8d0a0e5c4f27ead9083c756cc2, 'WETH', price, 'ethereum' AS blockchain FROM ETHPricesAllDays
    UNION ALL
    SELECT dt, 0x3358FCA51d7C0408750FBbE7777012E0b67C027F, 'knBONE', price, 'ethereum' AS blockchain FROM BONEPricesAllDays
)
SELECT
    dt,
    token_address,
    token_name,
    price,
    blockchain
FROM AllPrices
ORDER BY dt DESC, token_name

