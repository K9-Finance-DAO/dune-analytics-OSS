/* -----------------------------------------------------------------------
KNINE Token: Mint and Burn Analysis
----------------------------------------------------------------------- */

/*
Important Addresses:

KNINE: 0x91fbB2503AC69702061f1AC6885759Fc853e6EaE

*/

WITH
-- Generate a sequence of dates by DAY from before KNINE was launched
DaySequence AS (
    SELECT date
    FROM UNNEST(GENERATE_DATE_ARRAY(
        DATE('2023-06-01'),
        CURRENT_DATE(),
        INTERVAL 1 DAY
    )) as date
),
TxWithReceipts AS (
    SELECT 
        block_timestamp,
        block_number,
        block_hash,

        transaction_index,
        transaction_hash,
        contract_name,
        function_name,
        
        from_address,
        to_address,
        error,
        status,
        tx_value,

        nonce,
        tx_input,
        gas,
        tx_gas_price,
        max_fee_per_gas,
        max_priority_fee_per_gas,
        transaction_type,
        gas_used,
        effective_gas_price,
        block_base_fee_per_gas,
        burnt_fees
    FROM `knine-1.dune_export.transactions_with_receipts`
),
TxLogEvents AS (
    SELECT 
        block_timestamp,
        block_number,
        block_hash,

        transaction_index,
        transaction_hash,

        contract_name,
        function_name,
        function_args,
        function_args_full,
        from_address,
        to_address,
        status,
        error,

        log_index,
        event_name,
        event_signature,
        event_contract_name,
        event_contract_address,
        args,
        topics
    FROM `knine-1.dune_export.transaction_log_events`
),
TxHashes_TxWithKNINETransferEvents AS (
    SELECT DISTINCT
        block_number,
        transaction_hash,
        transaction_index
    FROM TxLogEvents
    WHERE
        event_contract_address = "0x91fbB2503AC69702061f1AC6885759Fc853e6EaE"
        AND event_signature LIKE "Transfer(%"
),
TxWithKNINETransfer AS (
    WITH FullLogsForTx AS (
        SELECT
            tx.block_timestamp,
            block_number,
            tx.block_hash,

            transaction_index,
            transaction_hash,
            
            tx.contract_name,
            tx.function_name,
            tx.from_address,
            tx.to_address,
            tx.error,
            tx.status,
            tx.tx_value,

            tx.gas_used,
            tx.effective_gas_price,
            tx.block_base_fee_per_gas,
            tx.burnt_fees,

            logs.log_index,
            logs.event_contract_name,
            logs.event_contract_address,
            logs.event_name,
            logs.event_signature,
            logs.args,
        FROM TxHashes_TxWithKNINETransferEvents tx_hash
        LEFT JOIN TxWithReceipts tx USING (block_number, transaction_hash, transaction_index)
        LEFT JOIN TxLogEvents logs USING (block_number, transaction_hash, transaction_index)
    )
    SELECT
        block_timestamp,
        block_number,
        block_hash,
        transaction_index,
        transaction_hash,

        ANY_VALUE(contract_name) AS contract_name,
        ANY_VALUE(function_name) AS function_name,
        ANY_VALUE(from_address)  AS from_address,
        ANY_VALUE(to_address)    AS to_address,
        ANY_VALUE(status)        AS status,
        ANY_VALUE(error)         AS error,
        ANY_VALUE(tx_value)      AS tx_value,
        ANY_VALUE(gas_used)               AS gas_used,
        ANY_VALUE(effective_gas_price)    AS effective_gas_price,
        ANY_VALUE(block_base_fee_per_gas) AS block_base_fee_per_gas,
        ANY_VALUE(burnt_fees)             AS burnt_fees,

        (MAX(log_index) - MIN(log_index) + 1) AS num_logs,
        
        ARRAY_AGG(log_index              ORDER BY log_index) AS log_indices,
        ARRAY_AGG(event_contract_name    ORDER BY log_index) AS event_contract_names,
        ARRAY_AGG(event_name             ORDER BY log_index) AS event_names,
        ARRAY_AGG(event_signature        ORDER BY log_index) AS event_signatures,
        ARRAY_AGG(args                   ORDER BY log_index) AS event_args,
        ARRAY_AGG(event_contract_address ORDER BY log_index) AS event_contract_addresses,
        -- When event_contract_name = "KNINE"
        -- AND event_name = "Transfer"
        -- THEN args[0] is the "from" address
        -- AND args[1] is the "to" address
        -- AND args[2] is the amount
        -- Check for from_address = "0x0000000000000000000000000000000000000000"
        -- THEN it's a mint
        -- Check for to_address = "0x0000000000000000000000000000000000000000"
        -- THEN it's a burn

        ARRAY_AGG(STRUCT(
            log_index,
            event_contract_name,
            event_name,
            event_signature,
            args,
            event_contract_address
            -- ,
            -- -- Determine if this transfer event is a mint or burn
            -- CASE 
            --     WHEN JSON_EXTRACT_SCALAR(args, '$[0]') = '0x0000000000000000000000000000000000000000' THEN 'mint'
            --     WHEN JSON_EXTRACT_SCALAR(args, '$[1]') = '0x0000000000000000000000000000000000000000' THEN 'burn'
            --     ELSE 'transfer'
            -- END as transfer_type,
            -- -- Extract the amount
            -- CAST(JSON_EXTRACT_SCALAR(args, '$[2]') AS DECIMAL) / POW(10, 18) as amount
        ) ORDER BY log_index) as transfer_events,
        -- Add summary fields
        -- SUM(CASE 
        --     WHEN JSON_EXTRACT_SCALAR(args, '$[0]') = '0x0000000000000000000000000000000000000000' 
        --     THEN CAST(JSON_EXTRACT_SCALAR(args, '$[2]') AS DECIMAL) / POW(10, 18)
        --     ELSE 0 
        -- END) as total_minted,
        -- SUM(CASE 
        --     WHEN JSON_EXTRACT_SCALAR(args, '$[1]') = '0x0000000000000000000000000000000000000000' 
        --     THEN CAST(JSON_EXTRACT_SCALAR(args, '$[2]') AS DECIMAL) / POW(10, 18)
        --     ELSE 0 
        -- END) as total_burned
        CASE 
            WHEN JSON_EXTRACT_SCALAR(args, '$[0]') = '0x0000000000000000000000000000000000000000' 
            THEN CAST(JSON_EXTRACT_SCALAR(args, '$[2]') AS DECIMAL) / POW(10, 18)
            ELSE 0 
        END as is_minted,
        SUM(CASE 
            WHEN JSON_EXTRACT_SCALAR(args, '$[1]') = '0x0000000000000000000000000000000000000000' 
            THEN CAST(JSON_EXTRACT_SCALAR(args, '$[2]') AS DECIMAL) / POW(10, 18)
            ELSE 0 
        END) as total_burned





    FROM FullLogsForTx
    GROUP BY
        block_timestamp,
        block_number,
        block_hash,
        transaction_index,
        transaction_hash
)
SELECT *
FROM TxWithKNINETransfer
ORDER BY
    block_number DESC,
    transaction_index DESC
