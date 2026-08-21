WITH
-- @k9finance.base02_shibarium_token_transfer_events
base02_shibarium_token_transfer_events AS (
    SELECT
        DATE_TRUNC('day', block_time) AS dt,
        block_time,
        block_number,
        block_hash,
        transaction_index,
        transaction_hash,
        log_index,
        token_name,
        token_address,
        from_address,
        to_address,
        amount,
        is_mint,
        is_burn,
        CASE
            WHEN is_mint THEN 'mint'
            WHEN is_burn THEN 'burn'
            ELSE 'transfer'
        END AS transfer_kind
    FROM query_4228813 
),
esKNINETransferTxHashes AS (
    SELECT DISTINCT transaction_hash
    FROM base02_shibarium_token_transfer_events
    WHERE token_name = 'esKNINE'
),
ContractFunctionCallTx_WithesKNINETransfers AS (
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
    AND transaction_hash IN (SELECT * FROM esKNINETransferTxHashes)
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
    function_args_full
FROM ContractFunctionCallTx_WithesKNINETransfers
ORDER BY dt DESC, block_time DESC