WITH
esKNINE02_transfer_tx AS (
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
    FROM query_4232114
),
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
),
RelevantTokenTransferEventsBalanceChanges AS (
    SELECT
        dt,
        block_time,
        block_number,
        transaction_index,
        transaction_hash,
        token_name,
        token_address,
        address,
        balance_change,
        balance
    FROM base04_k9_token_balance_change_tx
    WHERE token_name IN ('esKNINE', 'KNINE', 'vKNINE')
),
esKNINETx_AllTokenTransferEvents AS (
    SELECT DISTINCT
        tx.dt,
        tx.block_time,
        tx.block_number,
        tx.transaction_index,
        tx.transaction_hash,

        tx.from_address,
        tx.to_address,
        tx.contract_name,
        tx.function_name,
        tx.function_signature,
        tx.function_args,
        tx.function_args_full,


        b.token_name,
        b.token_address,
        -- b.address,
        b.balance_change,
        b.balance
    FROM 
        esKNINE02_transfer_tx tx
    LEFT JOIN
        RelevantTokenTransferEventsBalanceChanges b
        ON tx.dt = b.dt
        AND tx.block_time = b.block_time
        AND tx.block_number = b.block_number
        AND tx.transaction_index = b.transaction_index
        AND tx.transaction_hash = b.transaction_hash
        -- AND b.address = tx.from_address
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
    token_name,
    token_address,
    -- address,
    balance_change,
    balance
FROM esKNINETx_AllTokenTransferEvents
-- WHERE transaction_hash = 0x749ba2cfa4914451bfe5131c3a5767fad727441d4304585fad9d5a2b0fd823e3
ORDER BY dt DESC, block_time DESC