WITH
-- @k9finance.02_shibarium_token_transfers
-- 02_shibarium_token_transfers AS (
--     SELECT
--         block_time,
--         block_number,
--         block_hash,
--         transaction_index,
--         transaction_hash,
--         log_index,
--         token_name,
--         token_address,
--         from_address,
--         to_address,
--         amount,
--         is_mint,
--         is_burn,
--         CASE
--             WHEN is_mint THEN 'mint'
--             WHEN is_burn THEN 'burn'
--             ELSE 'transfer'
--         END AS transfer_kind
--     FROM query_4228813 
-- ),
-- esKNINETokenTransferEvents AS (
--     SELECT *
--     FROM 02_shibarium_token_transfers
--     WHERE token_name = 'esKNINE'
-- ),
base03_k9_token_supply_changes AS (
    SELECT
        DATE_TRUNC('day', block_time) AS dt,
        block_time,
        block_number,
        transaction_index,
        transaction_hash,
        token_name,
        token_address,
        minted,
        burned,
        num_mints,
        num_burns,
        cumulative_minted,
        cumulative_burned,
        cumulative_num_mints,
        cumulative_num_burns,
        total_supply
    FROM query_4228837
    WHERE token_name = 'esKNINE'
    ORDER BY
        block_time ASC,
        block_number ASC,
        transaction_index ASC
)
-- SELECT *
-- FROM base03_k9_token_supply_changes
-- ORDER BY dt DESC
,
base04_k9_token_balance_change_tx AS (
    SELECT
        DATE_TRUNC('day', block_time) AS dt,
        block_time,
        block_number,
        transaction_index,
        transaction_hash,
        token_name,
        token_address,
        address,
        balance_change,
        balance
    FROM query_4228911
    WHERE token_name IN ('esKNINE', 'KNINE', 'vKNINE')
)
,
ContractCallTx AS (
    SELECT DISTINCT
        DATE_TRUNC('day', block_time) AS dt,
        block_time,
        block_number,
        block_hash,
        
        transaction_index,
        transaction_hash,
    
        from_address,
        to_address,
        -- tx_value,
    
        contract_name,
        function_name,
        function_signature,
        json_parse(function_args) AS function_args,
        json_parse(function_args_full) AS function_args_full
    
        -- log_index,
        -- event_contract_name,
        -- event_contract_address,
        -- event_name,
        -- event_signature,
        -- json_parse(event_args) AS event_args,
    
        -- error,
        -- status,
    
        -- nonce,
        -- gas,
        -- tx_gas_price,
        -- max_fee_per_gas,
        -- max_priority_fee_per_gas,
        -- transaction_type,
        -- gas_used,
        -- effective_gas_price,
        -- block_base_fee_per_gas,
        -- burnt_fees,
    
        -- json_parse(event_topics) AS event_topics,
        -- tx_input
    FROM
        dune.k9finance.transactions_with_logs
    WHERE error IS NULL
),
esKNINETx AS (
    SELECT
        s.dt,
        s.block_time,
        s.block_number,
        s.transaction_index,
        s.transaction_hash,

        c.from_address,
        c.to_address,
        c.contract_name,
        c.function_name,
        c.function_signature,
        c.function_args,
        c.function_args_full,

        s.minted,
        s.burned,
        s.num_mints,
        s.num_burns
    FROM base03_k9_token_supply_changes s
    LEFT JOIN ContractCallTx c
        ON s.dt = c.dt
        AND s.block_time = c.block_time
        AND s.block_number = c.block_number
        AND s.transaction_index = c.transaction_index
        AND s.transaction_hash = c.transaction_hash
),
esKNINETxWithOtherBalanceChanges AS (
    SELECT

        e.dt,
        e.block_time,
        e.block_number,
        e.transaction_index,
        e.transaction_hash,

        e.from_address,
        e.to_address,
        e.contract_name,
        e.function_name,
        e.function_signature,
        e.function_args,
        e.function_args_full,

        e.minted,
        e.burned,
        e.num_mints,
        e.num_burns,

        b.token_name,
        b.token_address,
        b.address,
        b.balance_change,
        b.balance
    FROM esKNINETx e
    LEFT JOIN base04_k9_token_balance_change_tx b
        ON e.dt = b.dt
        AND e.block_time = b.block_time
        AND e.block_number = b.block_number
        AND e.transaction_index = b.transaction_index
        AND e.transaction_hash = b.transaction_hash
        AND b.address = e.from_address
)
SELECT
    dt,
    block_time,
    block_number,
    transaction_index,
    transaction_hash,

    from_address,
    to_address,
    contract_name,
    function_name,
    function_signature,
    function_args,
    function_args_full,

    minted,
    burned,
    num_mints,
    num_burns

-- FROM esKNINETx

    ,token_name,
    token_address,
    address,
    balance_change,
    balance
FROM esKNINETxWithOtherBalanceChanges
-- WHERE transaction_hash = 0x749ba2cfa4914451bfe5131c3a5767fad727441d4304585fad9d5a2b0fd823e3
ORDER BY dt DESC, block_time DESC