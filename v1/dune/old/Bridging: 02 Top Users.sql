/* ##########################################################################
#  K9 Finance Tokens: Daily Supply Mint & Burn
########################################################################## */

WITH
-- List of Each day since 2024-07-01 with each K9 token
TokensDaily AS (
    SELECT
        day_fmt,
        dt,
        token_name,
        token_address
    FROM query_4228975
    WHERE token_name IN ('KNINE', 'knBONE')
)
-- SELECT * FROM TokensDaily ORDER BY dt, token_name
,
BridgeUserTransfers AS (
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
        is_burn
    FROM query_4228813 t
    WHERE
        token_name IN ('KNINE', 'knBONE')
        AND (is_mint OR is_burn)
)
,
BridgeInEvents AS (
    SELECT
        dt,
        block_time,
        block_number,
        transaction_index,
        transaction_hash,
        log_index,

        token_name,
        token_address,
        to_address AS address,
        amount,
        is_mint,
        is_burn
    FROM BridgeUserTransfers
    WHERE to_address != 0x0000000000000000000000000000000000000000
)
-- SELECT * FROM BalanceIncreaseEvents
,
BridgeOutEvents AS (
    SELECT
        dt,
        block_time,
        block_number,
        transaction_index,
        transaction_hash,
        log_index,

        token_name,
        token_address,
        from_address AS address,
        -amount AS amount,
        is_mint,
        is_burn
    FROM BridgeUserTransfers
    WHERE from_address != 0x0000000000000000000000000000000000000000
),
AllBridgeTx AS (
    SELECT
        dt,
        block_time,
        block_number,
        transaction_index,
        transaction_hash,
        token_name,
        token_address,
        address,
        amount AS balance_change,
        is_mint,
        is_burn
    FROM (
        SELECT * FROM BridgeInEvents
        UNION ALL
        SELECT * FROM BridgeOutEvents
    )
),
BridgeTxDailyByUser AS (
    SELECT
        d.dt,
        d.token_name,
        d.token_address,
        b.address,
        SUM(b.balance_change) AS net_balance_change,
        SUM(IF(b.is_mint, b.balance_change, 0)) AS minted,
        SUM(IF(b.is_burn, b.balance_change, 0)) AS burned,
        SUM(IF(b.is_mint, 1, 0)) AS num_mints,
        SUM(IF(b.is_burn, 1, 0)) AS num_burns
    FROM
        TokensDaily d
    LEFT JOIN AllBridgeTx b
        ON d.dt = b.dt
        AND d.token_name = b.token_name
        AND d.token_address = b.token_address
    GROUP BY
        d.dt,
        d.token_name,
        d.token_address,
        b.address
)
SELECT
    dt,
    token_name,
    token_address,
    address,
    -- net_balance_change,
    minted / 1e18 AS minted,
    burned / 1e18 AS burned,
    num_mints,
    num_burns
FROM BridgeTxDailyByUser
WHERE
    dt >= CAST('2024-07-08' AS TIMESTAMP) -- KNINE token launch on 2024-07-08
    AND token_name = 'KNINE'
ORDER BY dt, token_name, address;








-- We build off the previous query:
-- @k9finance.base03_k9_token_supply_changes
TokenSupplyByTx AS (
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
        total_supply
    FROM query_4228837 t
)
-- SELECT * FROM TokenSupplyByTx
-- ORDER BY block_time, block_number, transaction_index
,
-- Add a row number to each tx (for each token) within the day
-- to make sure we are getting the latest transaction (and final total supply) for each day
TokenSupplyWithRowNum AS (
    SELECT
        dt,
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
        total_supply,
        ROW_NUMBER() OVER (
            PARTITION BY dt, token_name, token_address 
            ORDER BY block_number DESC, transaction_index DESC
        ) AS row_num
    FROM TokenSupplyByTx
)
-- SELECT * FROM TokenSupplyWithRowNum ORDER BY dt, token_name, row_num
,
-- Join the TokensDaily and TokenSupplyByTx tables to get the daily supply for each token
K9TokenDailySupplyMintBurn AS (
    WITH
    K9TokenSupplyDailyWithFinalTotalSupply AS (
        SELECT
            dt.dt,
            dt.token_name,
            dt.token_address,
            COALESCE(SUM(ts.minted), 0) AS minted,
            COALESCE(SUM(ts.burned), 0) AS burned,
            COALESCE(SUM(ts.num_mints), 0) AS num_mints,
            COALESCE(SUM(ts.num_burns), 0) AS num_burns,
            SUM(IF(ts.row_num = 1, ts.total_supply, 0)) AS final_total_supply
        FROM TokensDaily dt
        LEFT JOIN TokenSupplyWithRowNum ts
            ON dt.dt = ts.dt
            AND dt.token_name = ts.token_name
            AND dt.token_address = ts.token_address
        GROUP BY
            dt.dt,
            dt.token_name,
            dt.token_address
    ),
    K9TokenSupplyDailyWithFinalTotalSupplyNullified AS (
        SELECT
            *,
            -- NULLify the total supply if it is 0 
            -- so that we can carry forward the last known total supply
            IF(final_total_supply = 0, NULL, final_total_supply) AS total_supply
        FROM K9TokenSupplyDailyWithFinalTotalSupply
    ),
    K9TokenSupplyDailyWithCarryForward AS (
        SELECT
            dt,
            token_name,
            token_address,
            minted,
            burned,
            num_mints,
            num_burns,
            COALESCE(
                total_supply,
                -- LAG(total_supply) OVER (PARTITION BY token_name, token_address ORDER BY dt),
                LAST_VALUE(total_supply) IGNORE NULLS OVER (PARTITION BY token_name, token_address ORDER BY dt),
                0
            ) AS total_supply
        FROM K9TokenSupplyDailyWithFinalTotalSupplyNullified
    )
    SELECT
        dt,
        token_name,
        token_address,
        minted,
        burned,
        num_mints,
        num_burns,
        total_supply,
        SUM(minted) OVER w AS cum_minted,
        SUM(burned) OVER w AS cum_burned,
        SUM(num_mints) OVER w AS cum_num_mints,
        SUM(num_burns) OVER w AS cum_num_burns
    FROM K9TokenSupplyDailyWithCarryForward
    WINDOW w AS (PARTITION BY token_name, token_address ORDER BY dt)
)
SELECT
    dt,
    token_name,
    token_address,
    minted,
    burned,
    num_mints,
    num_burns,
    total_supply,
    cum_minted,
    cum_burned,
    cum_num_mints,
    cum_num_burns
FROM K9TokenDailySupplyMintBurn
-- WHERE
--     dt >= CAST('2024-07-08' AS TIMESTAMP) -- KNINE token launch on 2024-07-08
--     AND token_name = 'KNINE'
ORDER BY dt, token_name;
