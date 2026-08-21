/* ##########################################################################
#  Account Balance Tracking
#  --> `dune.k9finance.transactions_with_logs`
#  --> `@k9finance.02_shibarium_token_transfers` query_4228813
#  --> `@k9finance.01_k9_tokens` query_4228800
########################################################################## */
WITH
-- K9 Tokens
K9Tokens AS (
    SELECT
        name,
        address AS token_address,
        type,
        is_k9,
        is_token,
        blockchain
    FROM query_4228800
),
-- @k9finance.02_shibarium_token_transfers
TokenTransferEvents AS (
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
        is_burn,
        CASE
            WHEN is_mint THEN 'mint'
            WHEN is_burn THEN 'burn'
            ELSE 'transfer'
        END AS transfer_kind
    FROM query_4228813 
)
-- SELECT * FROM TokenTransferEvents WHERE token_name = 'KNINE'
,
BalanceIncreaseEvents AS (
    SELECT
        block_time,
        block_number,
        transaction_index,
        transaction_hash,
        log_index,

        token_name,
        token_address,
        to_address AS address,
        amount,
        transfer_kind
    FROM TokenTransferEvents
    WHERE to_address != 0x0000000000000000000000000000000000000000
)
-- SELECT * FROM BalanceIncreaseEvents
,
BalanceDecreaseEvents AS (
    SELECT
        block_time,
        block_number,
        transaction_index,
        transaction_hash,
        log_index,

        token_name,
        token_address,
        from_address AS address,
        -amount AS amount,
        transfer_kind
    FROM TokenTransferEvents
    WHERE from_address != 0x0000000000000000000000000000000000000000
)
-- SELECT * FROM BalanceDecreaseEvents
,
-- Sum the balance changes for each address, token, and transaction
TokenBalanceChangeByTx AS (
    SELECT
        block_time,
        block_number,
        transaction_index,
        transaction_hash,
        token_name,
        token_address,
        address,
        SUM(amount) AS balance_change,
        ARRAY_AGG(transfer_kind ORDER BY log_index) AS transfer_kinds
    FROM (
        SELECT * FROM BalanceIncreaseEvents
        UNION ALL
        SELECT * FROM BalanceDecreaseEvents
    )
    GROUP BY
        block_time,
        block_number,
        transaction_index,
        transaction_hash,
        token_name,
        token_address,
        address
),
test_TokenBalanceChangeByTx AS (
    SELECT
        block_time,
        block_number,
        transaction_index,
        transaction_hash,
        token_name,
        token_address,
        address,
        balance_change,
        -- transfer_kinds,
        ARRAY_JOIN(transfer_kinds, ',') AS transfer_kinds_str
    FROM TokenBalanceChangeByTx
    WHERE
        transaction_hash IN (
            -- Multi-mint
            0x889e132e18c6c1473c484d73b0d221e3dcfb66e6651e5ac571621cd4ae867d88,
            -- burn
            0x2aa52a42ecd6058267f38be85c18713fe97e9b74b574efcbce5301b9df2994a4,
            -- multi-transfer WBONE & KNINE
            0x027589ea04b08cab19390196c6b0d17bc0b7fe193e7ad502fcc26c50d54e213f,
            -- claim vesting
            0x343ab006e4b45753e8534c5b9f56b4fb7fa82c9ef5be36e864e8fa8fc94e395a
        )
        -- OR
        -- address IN (
        --   0xc43584823eaaae881f10a03e6110417f782129cd, -- mrshimamoto.eth (old)
        --   0x2bff9cb1c0e355595130038b56ae705e9bcb8508, -- k9dev.eth
        --   0xdfcdacfa88fc62442bec5b8ff7876496b8a1b36a, -- dog.eth (old)
        --   0x1ec12d07727fc85a0249060979911ea7620310a2 -- dog.eth (new)
        -- )
)
-- SELECT * FROM test_TokenBalanceChangeByTx
-- ORDER BY block_time, block_number, transaction_index
,
K9TokenBalanceByTx AS (
    SELECT
        block_time,
        block_number,
        transaction_index,
        transaction_hash,
        token_name,
        token_address,
        address,
        balance_change,
        SUM(balance_change) OVER w AS balance
    FROM TokenBalanceChangeByTx     t
    JOIN K9Tokens n USING (token_address)
    WINDOW
        w AS (PARTITION BY token_name, token_address, address ORDER BY block_time, block_number, transaction_index)
),
test_K9TokenBalanceByTx AS (
    SELECT
        block_time,
        block_number,
        -- transaction_index,
        transaction_hash,
        token_name,
        -- token_address,
        address,
        balance_change,
        balance
    FROM K9TokenBalanceByTx t
    WHERE
        -- transaction_hash IN (
        --     -- Multi-mint
        --     "0x889e132e18c6c1473c484d73b0d221e3dcfb66e6651e5ac571621cd4ae867d88",
        --     -- burn
        --     "0x2aa52a42ecd6058267f38be85c18713fe97e9b74b574efcbce5301b9df2994a4",
        --     -- multi-transfer WBONE & KNINE
        --     "0x027589ea04b08cab19390196c6b0d17bc0b7fe193e7ad502fcc26c50d54e213f"
        -- )
       address IN (
          0xc43584823eaaae881f10a03e6110417f782129cd, -- mrshimamoto.eth (old)
          0x2bff9cb1c0e355595130038b56ae705e9bcb8508, -- k9dev.eth
          0xdfcdacfa88fc62442bec5b8ff7876496b8a1b36a, -- dog.eth (old)
          0x1ec12d07727fc85a0249060979911ea7620310a2 -- dog.eth (new)
        )
        -- AND token_name = "KNINE"
    ORDER BY
        block_time ASC,
        block_number ASC,
        transaction_index ASC
)
-- SELECT * FROM test_K9TokenBalanceByTx ORDER BY block_time ASC, block_number ASC
SELECT
    block_time,
    block_number,
    transaction_index,
    transaction_hash,
    token_name,
    token_address,
    address,
    balance_change,
    balance
FROM K9TokenBalanceByTx t
    -- query_4228911
ORDER BY
    block_time ASC,
    block_number ASC,
    transaction_index ASC
