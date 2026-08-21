/* -----------------------------------------------------------------------
Shibarium Native Bridge Analysis
----------------------------------------------------------------------- */
/*
Important Addresses:

BONE:                             0x9813037ee2218799597d83d4a5b6f3b6778218d9
DEPOSIT_MANAGER:                  0x885fcE983b6a01633f764325B8c3c5D31032C995
WITHDRAWAL_MANAGER:               0x5F683665ca87dbC3D1358913da80e3C71c328Fb0

SHIBARIUM_ERC20_BRIDGE:           0x08C4b60fda8aA6239b7de7d165BCF6F1686Cad82
SHIBARIUM_BRIDGE_ERC20_PREDICATE: 0x6Aca26bFCE7675FF71C734BF26C8c0aC4039A4Fa
 */
 
WITH 
-- Generate a sequence of dates by Week from the launch of Shibarium 2023-08-01
WeekSequence AS (
    SELECT
        cast(date_column as date) as dt
    FROM
        (
            VALUES
                sequence (
                    DATE ('2023-08-01'),
                    cast(date_trunc ('day', current_timestamp) as date),
                    INTERVAL '1' DAY
                )
        ) as t1 (date_array)
        CROSS JOIN unnest (date_array) as t2 (date_column)
),
DailyBridgingTotal AS (
    SELECT
        dt,
        DATE_TRUNC('week', dt) AS dt_week,
        account,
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
        cumulative_num_deposits_user,
        cumulative_num_withdrawals_user,
        cumulative_num_withdrawals_signed_user,
        cumulative_total_bone_deposited_user,
        cumulative_total_bone_withdrawn_user,
        cumulative_total_bone_withdrawn_signed_user,
        cumulative_total_usd_deposited_user,
        cumulative_total_usd_withdrawn_user,
        cumulative_total_usd_withdrawn_signed_user
    FROM
        query_4186906
),
NetWeeklyBridging AS (
    SELECT
        dt_week,
        SUM(num_deposits)                AS num_deposits,
)