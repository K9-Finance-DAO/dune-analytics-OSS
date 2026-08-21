/* ##########################################################################
esKNINE01_mint_tx.sql

We have 3 kinds of esKNINE transactions to look at:
1. Minting - when a user claims farming rewards, esKNINE is minted and transferred to their wallet
2. Burning - when a user claims KNINE from the vesting contract, esKNINE is burned from the vesting contract (and vKNINE is burned from their wallet)
3. Transfers - when a user transfers esKNINE, they must be depositing into the vesting contract. vKNINE will be minted to their wallet.

We will see transactions on the following contracts:
1. FarmingFactory - 0x8ed1A7c4736b5835560b0f9E961B8E3581774D42
    - changeFarmingRPS -- 0xf27b9f78
2. FarmInstance - 0x6E20d2C78122D90804ab2AC7Bf30283F82AffbAF
    - changeRPS(uint256 value) -- 0x8b60e9c8
    - claimRewards (uint256 poolId, bool fromStake) -- 0xe468475f
    - claimRewardsAll() -- 0x2bff9cB1C0e355595130038b56AE705E9BCB8508 0x2bff9cB1
    - deposit(uint256 amount)
    - withdraw()
    - zap(address inputToken, uint256 amount, uint256[3] minOutputAmount)
3. vKNINE
    - claim()
    - deposit(uint256 amount)

########################################################################## */

WITH
FarmInstanceContract AS (
    SELECT address
    FROM dune.k9finance.contract_names
    WHERE blockchain = 'shibarium' AND name = 'FarmInstance'
),
FarmFactoryContract AS (
    SELECT 0x8ed1A7c4736b5835560b0f9E961B8E3581774D42 AS address
),
SSLPToken AS (
    SELECT 0xdC5BFD4b1930974f773D4aB645d3B5306D8B5800 AS address
),
-- lets start by getting the APR.
-- to do this we need the RPS. We will look for all `changeRPS` transactions and 
-- use this to calculate how much esKNINE has been earned (theoretical esKNINE 
-- minted, since it isn't minted until claim).
--
-- From the `dune.k9finance.transactions_with_logs` table, we can look for `changeRPS` 
-- transactions on the FarmInstance contract.
ChangeRPSTransactions AS (
    SELECT DISTINCT
        DATE_TRUNC('day', block_time) AS dt,
        block_time,
        block_number,
        block_hash,
        
        transaction_index,
        transaction_hash,
    
        from_address,
        to_address,
        tx_value,
    
        contract_name,
        -- function_name,
        'changeFarmingRPS' AS function_name,


        -- function_signature,
        -- json_parse(function_args) AS function_args
        -- ,json_parse(function_args_full) AS function_args_full,
    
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
        -- tx_input,
        -- changeFarmingRPS(address farming, uint256 value)
        -- we need to parse the tx_input to get the farming address and the value
        -- Extract the farming address (next 32 bytes/64 chars after function signature)
        varbinary_substring(tx_input, 1, 4) AS function_signature,
        -- varbinary_substring(tx_input, 5, 32) AS farming_address_long,
        varbinary_substring(tx_input, 17, 20) AS farming_address,
        -- Extract the value (last 32 bytes/64 chars)
        varbinary_to_uint256(varbinary_substring(tx_input, 37, 32)) / 1e18 AS rps_value
    FROM
        dune.k9finance.transactions_with_logs
    WHERE
        error IS NULL
        AND to_address IN (SELECT address FROM FarmFactoryContract)
        -- AND function_name = 'changeFarmingRPS' -- 0xf27b9f78
        AND function_name LIKE '%0xf27b9f78'
)
-- SELECT * FROM ChangeRPSTransactions
,
-- Next, we will calculate the APR.
-- We need to get the total BONE/knBONE in the farm. We can do this by looking at the 
-- balance changes in the FarmInstance contract for the "SSLP knBONE/BONE" token.
FarmInstanceSSLPBalanceChanges AS (
    SELECT DISTINCT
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
    FROM query_4228911 -- base04_k9_token_balance_change_tx
    WHERE
        token_address IN (SELECT address FROM SSLPToken)
        AND address IN (SELECT address FROM FarmInstanceContract)
)
-- SELECT * FROM FarmInstanceSSLPBalanceChanges
-- This doesn't account for growing swap fees, but lets assume 1 SSLP ~= 1 knBONE + 1 BONE
,
SSLPPrice AS (
    SELECT
        dt,
        token_address,
        token_name,
        price,
        blockchain
    FROM query_4230395 -- base07_prices
    WHERE blockchain = 'ethereum' AND token_name = 'BONE'
),
-- SELECT * FROM SSLPPrice
FarmTVLChangesByTransaction AS (
    SELECT
        dt,
        block_time,
        block_number,
        transaction_index,
        transaction_hash,
        balance AS balance_SSLP,
        balance / 1e18 * 2  AS tvl_BONE,
        balance / 1e18 * 2 * price AS tvl_USD
    FROM FarmInstanceSSLPBalanceChanges
    LEFT JOIN SSLPPrice USING(dt)
)
-- SELECT * FROM FarmTVLChangesByTransaction
,
-- We need to combine the RPS change transactions with the TVL changes Transactions 
-- to know the current RPS at each point in time.
FarmRPSAndTVL AS (
    SELECT
        dt,
        block_time,
        block_number,
    FROM ChangeRPSTransactions
)
SELECT * FROM FarmRPSAndTVL
