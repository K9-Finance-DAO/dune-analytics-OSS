WITH
TxLogEvents AS (
    SELECT
        block_time,
        block_number,
        block_hash,
        
        transaction_index,
        transaction_hash,
    
        from_address,
        to_address,
        tx_value,
    
        contract_name,
        function_name,
        function_signature,
        json_parse(function_args) AS function_args,
        json_parse(function_args_full) AS function_args_full,
    
        log_index,
        event_contract_name,
        event_contract_address,
        event_name,
        event_signature,
        json_parse(event_args) AS event_args,
    
        error,
        status,
    
        nonce,
        gas,
        tx_gas_price,
        max_fee_per_gas,
        max_priority_fee_per_gas,
        transaction_type,
        gas_used,
        effective_gas_price,
        block_base_fee_per_gas,
        burnt_fees,
    
        json_parse(event_topics) AS event_topics,
        tx_input
    FROM
        dune.k9finance.transactions_with_logs
),
-- Find transaction hashes for tx with a transfer event
-- only keep successful transactions
TxHashes_TxWithTransferEvents AS (
    SELECT DISTINCT
        block_number,
        transaction_hash,
        transaction_index
    FROM TxLogEvents
    WHERE
        -- event_signature LIKE "Transfer(%"
        event_name = 'Transfer'
        AND status = 1
        AND error IS NULL
)
-- SELECT * FROM TxHashes_TxWithTransferEvents
, TransferLogs AS (
    SELECT
        block_time,
        block_number,
        block_hash,

        transaction_index,
        transaction_hash,

        -- contract_name,
        -- function_name,
        -- from_address,
        -- to_address,
        -- error,
        -- status,
        -- tx_value,

        -- gas_used,
        -- effective_gas_price,
        -- block_base_fee_per_gas,
        -- burnt_fees,

        log_index,
        event_contract_name,
        event_contract_address,
        event_name,
        event_signature,
        event_args
    FROM TxLogEvents
    WHERE
        event_name = 'Transfer'
        AND status = 1
),
-- parse args for events with Transfer signature:
--    Transfer(address from, address to, uint amount)
-- collapse table into transactions, grouping the logs into an array
ParseTransferEventArgs AS (
    SELECT
        block_time,
        block_number,
        block_hash,

        transaction_index,
        transaction_hash,
        log_index,

        event_contract_name    AS token_name,
        event_contract_address AS token_address,

        FROM_HEX(JSON_EXTRACT_SCALAR(event_args, '$[0]')) AS from_address,
        FROM_HEX(JSON_EXTRACT_SCALAR(event_args, '$[1]')) AS to_address,

        CAST(JSON_EXTRACT_SCALAR(event_args, '$[2]') AS UINT256) AS amount
    FROM TransferLogs
)
-- SELECT * FROM ParseTransferEventArgs
, LabelMintBurn AS (
    SELECT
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
        (from_address = 0x0000000000000000000000000000000000000000) AS is_mint,
        (to_address   = 0x0000000000000000000000000000000000000000) AS is_burn
    FROM ParseTransferEventArgs
)
-- return the final table
SELECT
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
    is_burn
FROM LabelMintBurn










