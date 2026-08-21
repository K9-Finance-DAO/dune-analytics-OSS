/* -----------------------------------------------------------------------
Shibarium Native Bridge Analysis:
KNINE Token Bridging
----------------------------------------------------------------------- */
/*
Important Addresses:

BONE:                             0x9813037ee2218799597d83d4a5b6f3b6778218d9
KNINE:                            0x91fbB2503AC69702061f1AC6885759Fc853e6EaE

RootChainManagerProxy:            0x08C4b60fda8aA6239b7de7d165BCF6F1686Cad82
-- depositFor(address user,address rootToken,bytes depositData) 0xe3dec8fb
-- exit(bytes inputData) 0x3805550f

SHIBARIUM_BRIDGE_ERC20_PREDICATE: 0x6Aca26bFCE7675FF71C734BF26C8c0aC4039A4Fa
-- holds all ERC20 tokens bridged to Shibarium
 */
 
WITH 
-- Generate a sequence of dates from the launch of Shibarium
DaySequence AS (
    select 
    cast(date_column as date) as dt
    from 
        (values
            sequence(
                DATE('2023-08-01'),
                cast(date_trunc('day', current_timestamp) as date),
                INTERVAL '1' DAY
                )
        ) as t1(date_array)
    cross join unnest(date_array) as t2(date_column)
),
-- Get all deposits of KNINE to the RootChainManagerProxy Contract
KNINEDeposits AS (
    SELECT
        date_trunc('day', block_time) AS dt,
        block_number,
        block_time,
        tx_hash,
        -- token_standard,
        tx_from,
        t."from" AS account,
        symbol,
        amount,
        amount_usd
    FROM tokens_ethereum.transfers AS t
    WHERE
        t.block_time >= CAST('2024-08-01' AS TIMESTAMP)
        AND t.tx_to = 0x08C4b60fda8aA6239b7de7d165BCF6F1686Cad82
        AND t.symbol = 'KNINE'
)
-- SELECT * FROM KNINEDeposits ORDER BY dt DESC
,
-- KNINEWithdrawals AS (
--     SELECT
--         date_trunc('day', block_time) AS dt,
--         block_number,
--         block_time,
--         tx_hash,
--         -- token_standard,
--         tx_to,
--         tx_from,
--         t."from",
--         to AS account,
--         symbol,
--         amount,
--         amount_usd
--     FROM tokens_ethereum.transfers AS t
--     WHERE
--         t.tx_to = 0x5F683665ca87dbC3D1358913da80e3C71c328Fb0
--         AND t."from" = 0x885fce983b6a01633f764325b8c3c5d31032c995
--         AND t.symbol = 'BONE'
-- ),
-- Group BONE deposits by user
UserDailyDeposits AS (
    SELECT
        dt.dt,
        account,
        COUNT(symbol) AS num_deposits,
        SUM(amount) AS total_bone_deposited,
        SUM(amount_usd) AS total_usd_deposited
    FROM DaySequence dt
    LEFT JOIN BONEDeposits
        ON dt.dt = BONEDeposits.dt
    GROUP BY
        dt.dt,
        account
)
-- SELECT * FROM UserDailyDeposits ORDER BY dt LIMIT 1000
,
-- Group BONE withdrawals by user
UserDailyWithdrawals AS (
    SELECT
        dt.dt,
        account,
        COUNT(symbol) AS num_withdrawals,
        SUM(amount) AS total_bone_withdrawn,
        SUM(amount_usd) AS total_usd_withdrawn
    FROM 
        DaySequence dt
    LEFT JOIN
        BONEWithdrawals
        ON dt.dt = BONEWithdrawals.dt
    GROUP BY
        dt.dt,
        account
)
-- SELECT * FROM UserDailyWithdrawals ORDER BY dt LIMIT 1000
,
-- Combine deposits and withdrawals by user
UserDailyNetBridging AS (
    SELECT
        dt.dt,
        COALESCE(d.account, w.account) AS account,
        COALESCE(w.num_withdrawals, 0) AS num_withdrawals,
        COALESCE(d.num_deposits, 0) AS num_deposits,
        COALESCE(w.total_bone_withdrawn, 0) AS total_bone_withdrawn,
        COALESCE(d.total_bone_deposited, 0) AS total_bone_deposited,
        COALESCE(w.total_usd_withdrawn, 0) AS total_usd_withdrawn,
        COALESCE(d.total_usd_deposited, 0) AS total_usd_deposited,
        COALESCE(d.total_bone_deposited, 0) - COALESCE(w.total_bone_withdrawn, 0) AS net_bone_bridged,
        COALESCE(d.total_usd_deposited, 0) - COALESCE(w.total_usd_withdrawn, 0) AS net_usd_bridged
    FROM
        DaySequence dt
    LEFT JOIN
        UserDailyDeposits d
        ON dt.dt = d.dt
    LEFT JOIN
        UserDailyWithdrawals w
        ON dt.dt = w.dt AND d.account = w.account
),
UserDailyNetBridgingSigned AS (
    SELECT
        *,
        -1 * num_withdrawals AS num_withdrawals_signed,
        -1 * total_bone_withdrawn AS total_bone_withdrawn_signed,
        -1 * total_usd_withdrawn AS total_usd_withdrawn_signed
    FROM UserDailyNetBridging
)
-- SELECT * FROM UserDailyNetBridgingSigned ORDER BY dt, account
,
-- Add cumulative values for each user
DailyNetBridgingByUser AS (
    SELECT
        dt,
        account,

        COUNT(DISTINCT account) OVER (
            PARTITION BY dt
            ORDER BY dt
            RANGE BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
        ) AS total_unique_users,

        num_deposits,
        num_withdrawals,
        num_withdrawals_signed,
        total_bone_deposited,
        total_bone_withdrawn,
        total_bone_withdrawn_signed,
        total_usd_deposited,
        total_usd_withdrawn,
        total_usd_withdrawn_signed,

        net_bone_bridged,
        net_usd_bridged,

        SUM(num_deposits)                OVER w_users_daily AS cumulative_num_deposits_user,
        SUM(num_withdrawals)             OVER w_users_daily AS cumulative_num_withdrawals_user,
        SUM(num_withdrawals_signed)      OVER w_users_daily AS cumulative_num_withdrawals_signed_user,

        SUM(total_bone_deposited)        OVER w_users_daily AS cumulative_total_bone_deposited_user,
        SUM(total_bone_withdrawn)        OVER w_users_daily AS cumulative_total_bone_withdrawn_user,
        SUM(total_bone_withdrawn_signed) OVER w_users_daily AS cumulative_total_bone_withdrawn_signed_user,
        
        SUM(total_usd_deposited)         OVER w_users_daily AS cumulative_total_usd_deposited_user,
        SUM(total_usd_withdrawn)         OVER w_users_daily AS cumulative_total_usd_withdrawn_user,
        SUM(total_usd_withdrawn_signed)  OVER w_users_daily AS cumulative_total_usd_withdrawn_signed_user,
        
        SUM(net_bone_bridged)            OVER w_users_daily AS cumulative_net_bone_bridged_user,
        SUM(net_usd_bridged)             OVER w_users_daily AS cumulative_net_usd_bridged_user

    FROM
        UserDailyNetBridgingSigned
    WINDOW w_users_daily AS (PARTITION BY account ORDER BY dt)
)
SELECT * FROM DailyNetBridgingByUser ORDER BY dt, account