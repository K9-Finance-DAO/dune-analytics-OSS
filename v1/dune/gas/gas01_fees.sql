WITH
base07_prices AS (
    SELECT
        dt
        -- ,token_address
        -- ,token_name
        ,price
        -- ,blockchain
    FROM query_4230395
    WHERE token_name = 'BONE'

),
TxLogEvents AS (
    SELECT DISTINCT
        DATE_TRUNC('day', block_time) AS dt,
        -- block_time,
        -- block_number,
        -- block_hash,
        
        -- transaction_index,
        transaction_hash,
    
        from_address AS address,
        -- to_address,
        -- tx_value,
    
        COALESCE(contract_name, 'other') AS contract_name,
        (function_name LIKE 'addLiquidity%' OR function_name LIKE 'removeLiquidity%') AS is_liquidity_tx,
        (function_name LIKE 'swap%') AS is_swap_tx,

        -- function_name,
        -- function_signature,
        -- json_parse(function_args) AS function_args,
        -- json_parse(function_args_full) AS function_args_full,
    
        -- log_index,
        -- event_contract_name,
        -- event_contract_address,
        -- event_name,
        -- event_signature,
        -- json_parse(event_args) AS event_args,
    
        -- error,
        -- status,
    
        nonce,
        -- gas,
        -- tx_gas_price,
        -- max_fee_per_gas,
        -- max_priority_fee_per_gas,
        -- transaction_type,
        gas_used,
        effective_gas_price / 1e18 AS effective_gas_price,
        -- block_base_fee_per_gas,
        burnt_fees / 1e18 AS burnt_fees
    
        -- json_parse(event_topics) AS event_topics,
        -- tx_input
    FROM
        dune.k9finance.transactions_with_logs
),
FeesByContractDaily AS (
    SELECT
        dt,
        contract_name,
        COUNT_IF(is_liquidity_tx) AS num_liquidity_tx,
        COUNT_IF(is_swap_tx) AS num_swap_tx,
        COUNT(DISTINCT address) AS num_users,
        COUNT(*) AS num_tx,
        SUM(burnt_fees) AS burnt_fees,
        SUM(burnt_fees * price) AS burnt_fees_usd,
        SUM(gas_used * effective_gas_price) AS tx_fees,
        SUM(gas_used * effective_gas_price * price) AS tx_fees_usd
    FROM TxLogEvents tx
    LEFT JOIN base07_prices p USING (dt)
    GROUP BY dt, contract_name
),
FeesByUserDaily AS (
    SELECT
        dt,
        address,
        COUNT_IF(is_liquidity_tx) AS num_liquidity_tx,
        COUNT_IF(is_swap_tx) AS num_swap_tx,
        COUNT(*) AS num_tx,
        COUNT(DISTINCT contract_name) AS num_contracts,
        SUM(gas_used * effective_gas_price) AS tx_fees,
        SUM(gas_used * effective_gas_price * price) AS tx_fees_usd,
        SUM(burnt_fees) AS burnt_fees,
        SUM(burnt_fees * price) AS burnt_fees_usd
    FROM TxLogEvents tx
    LEFT JOIN base07_prices p USING (dt)
    GROUP BY dt, address
),
FeesByContractCumulative AS (
    SELECT
        *,
        SUM(num_tx) OVER w AS cumulative_num_tx,
        SUM(tx_fees) OVER w AS cumulative_tx_fees_bone,
        SUM(tx_fees_usd) OVER w AS cumulative_tx_fees_usd,
        SUM(burnt_fees) OVER w AS cumulative_burnt_fees_bone,
        SUM(burnt_fees_usd) OVER w AS cumulative_burnt_fees_usd
    FROM FeesByContractDaily
    WINDOW w AS (PARTITION BY contract_name ORDER BY dt)
),
FeesByUserCumulative AS (
    SELECT
        *,
        SUM(num_tx) OVER w AS cumulative_num_tx,
        SUM(tx_fees) OVER w AS cumulative_tx_fees_bone,
        SUM(tx_fees_usd) OVER w AS cumulative_tx_fees_usd,
        SUM(burnt_fees) OVER w AS cumulative_burnt_fees_bone,
        SUM(burnt_fees_usd) OVER w AS cumulative_burnt_fees_usd
    FROM FeesByUserDaily
    WINDOW w AS (PARTITION BY address ORDER BY dt)
),
FeesTotalDaily AS (
    SELECT
        dt,
        COUNT(*) AS num_tx,
        COUNT_IF(is_liquidity_tx) AS num_liquidity_tx,
        COUNT_IF(is_swap_tx) AS num_swap_tx,
        COUNT(DISTINCT address) AS num_users,
        SUM(gas_used * effective_gas_price) AS tx_fees,
        SUM(gas_used * effective_gas_price * price) AS tx_fees_usd,
        SUM(burnt_fees) AS burnt_fees,
        SUM(burnt_fees * price) AS burnt_fees_usd
    FROM TxLogEvents tx
    LEFT JOIN base07_prices p USING (dt)
    GROUP BY dt
)
-- SELECT * FROM FeesTotalDaily
-- ORDER BY dt
,
FeesTotalCumulative AS (
    SELECT
        *,
        SUM(num_tx) OVER w AS cumulative_num_tx,
        SUM(tx_fees) OVER w AS cumulative_tx_fees_bone,
        SUM(tx_fees_usd) OVER w AS cumulative_tx_fees_usd,
        SUM(burnt_fees) OVER w AS cumulative_burnt_fees_bone,
        SUM(burnt_fees_usd) OVER w AS cumulative_burnt_fees_usd
    FROM FeesTotalDaily
    WINDOW w AS (ORDER BY dt)
)
-- SELECT * FROM FeesTotalCumulative
-- ORDER BY dt
SELECT * FROM FeesByContractCumulative
WHERE dt >= CAST('2024-07-08' AS TIMESTAMP)
ORDER BY dt, contract_name
-- SELECT * FROM FeesByUserCumulative
-- ORDER BY dt, address
