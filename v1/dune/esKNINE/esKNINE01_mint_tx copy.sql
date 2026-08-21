/* ##########################################################################
esKNINE01_mint_tx.sql

We have 3 kinds of esKNINE transactions to look at:
1. Minting - when a user claims farming rewards, esKNINE is minted and transferred to their wallet
2. Burning - when a user claims KNINE from the vesting contract, esKNINE is burned from the vesting contract (and vKNINE is burned from their wallet)
3. Transfers - when a user transfers esKNINE, they must be depositing into the vesting contract. vKNINE will be minted to their wallet.

We will see transactions on the following two contracts:
1. FarmInstance
    - changeRPS(uint256 value) (not applicable)
    - claimRewards (uint256 poolId, bool fromStake)
    - claimRewardsAll()
    - deposit(uint256 amount)
    - withdraw()
    - zap(address inputToken, uint256 amount, uint256[3] minOutputAmount)
2. vKNINE
    - claim()
    - deposit(uint256 amount)

########################################################################## */

WITH
esKNINE_MintTx AS (
    SELECT
        DATE_TRUNC('day', block_time) AS dt,
        block_time,
        block_number,
        transaction_index,
        transaction_hash,
        token_name,
        -- token_address,
        minted
        -- burned,
        -- num_mints,
        -- num_burns,
        -- cumulative_minted,
        -- cumulative_burned,
        -- cumulative_num_mints,
        -- cumulative_num_burns,
        -- total_supply
    FROM query_4228837
    -- FROM base03_k9_token_supply_changes
    WHERE
        token_name = 'esKNINE'
        AND minted > 0
),
esKNINE_MintTx_WithFunctionCall AS (
    SELECT DISTINCT
        m.dt,
        
        block_time,
        block_number,
        block_hash,
        transaction_index,
        transaction_hash,
    
        t.from_address,
        t.to_address,
        -- tx_value,
    
        t.contract_name,
        t.function_name,
        t.function_signature,
        json_parse(t.function_args) AS function_args,
        json_parse(t.function_args_full) AS function_args_full,
    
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
        m.token_name,
        m.minted
    FROM esKNINE_MintTx m
    JOIN dune.k9finance.transactions_with_logs t
        USING (block_time, block_number, transaction_index, transaction_hash)
    WHERE t.error IS NULL
),
TokensTransferred AS (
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
    -- FROM base04_k9_token_balance_change_tx
    FROM query_4228911
    WHERE token_name IN (
        'esKNINE'
        -- ,'KNINE'
        -- ,'vKNINE'
    )
)

SELECT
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
    tx.token_name,
    tx.minted,

    tkn.token_name,
    tkn.address,
    tkn.balance_change,
    tkn.balance
FROM esKNINE_MintTx_WithFunctionCall tx
LEFT JOIN TokensTransferred tkn
    ON tx.dt = tkn.dt
    AND tx.block_time = tkn.block_time
    AND tx.block_number = tkn.block_number
    AND tx.transaction_index = tkn.transaction_index
    AND tx.transaction_hash = tkn.transaction_hash
    AND tx.from_address = tkn.address

ORDER BY tx.dt DESC, tx.block_time DESC
