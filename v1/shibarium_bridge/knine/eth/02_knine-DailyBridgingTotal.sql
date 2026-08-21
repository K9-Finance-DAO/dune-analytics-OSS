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
DaySequence AS (
    SELECT 
    CAST(date_column AS DATE) AS dt
    FROM 
        (VALUES
            SEQUENCE(
                DATE '2023-08-01',
                CAST(DATE_TRUNC('day', CURRENT_TIMESTAMP) AS DATE),
                INTERVAL '1' DAY
            )
        ) AS t1(date_array)
    CROSS JOIN UNNEST(date_array) AS t2(date_column)
),
DailyNetBridgingByUser AS (
    SELECT
        dt,
        account,
        total_unique_users,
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
        cumulative_total_usd_withdrawn_signed_user,
        cumulative_net_bone_bridged_user,
        cumulative_net_usd_bridged_user
    FROM
        query_4185683
),
NetDailyBridging AS (
    SELECT
        dt,
        MAX(total_unique_users)                          AS total_unique_users,
        COUNT(DISTINCT account)                          AS daily_num_users,
        SUM(num_deposits)                                AS daily_num_deposits,
        SUM(num_withdrawals)                             AS daily_num_withdrawals,
        SUM(num_withdrawals_signed)                      AS daily_num_withdrawals_signed,
        SUM(total_bone_deposited)                        AS daily_total_bone_deposited,
        SUM(total_bone_withdrawn)                        AS daily_total_bone_withdrawn,
        SUM(total_bone_withdrawn_signed)                 AS daily_total_bone_withdrawn_signed,
        SUM(total_usd_deposited)                         AS daily_total_usd_deposited,
        SUM(total_usd_withdrawn)                         AS daily_total_usd_withdrawn,
        SUM(total_usd_withdrawn_signed)                  AS daily_total_usd_withdrawn_signed,
        SUM(net_bone_bridged)                            AS daily_net_bone_bridged,
        SUM(net_usd_bridged)                             AS daily_net_usd_bridged,
        SUM(cumulative_num_deposits_user)                AS cumulative_num_deposits,
        SUM(cumulative_num_withdrawals_user)             AS cumulative_num_withdrawals,
        SUM(cumulative_num_withdrawals_signed_user)      AS cumulative_num_withdrawals_signed,
        SUM(cumulative_total_bone_deposited_user)        AS cumulative_total_bone_deposited,
        SUM(cumulative_total_bone_withdrawn_user)        AS cumulative_total_bone_withdrawn,
        SUM(cumulative_total_bone_withdrawn_signed_user) AS cumulative_total_bone_withdrawn_signed,
        SUM(cumulative_total_usd_deposited_user)         AS cumulative_total_usd_deposited,
        SUM(cumulative_total_usd_withdrawn_user)         AS cumulative_total_usd_withdrawn,
        SUM(cumulative_total_usd_withdrawn_signed_user)  AS cumulative_total_usd_withdrawn_signed,
        SUM(cumulative_net_bone_bridged_user)            AS cumulative_net_bone_bridged,
        SUM(cumulative_net_usd_bridged_user)             AS cumulative_net_usd_bridged
    FROM DailyNetBridgingByUser
    GROUP BY dt
),
DailyBridgingTotal AS (
    SELECT 
        ds.dt,
        COALESCE(ndb.daily_num_users, 0)                   AS daily_num_users,
        COALESCE(ndb.daily_num_deposits, 0)                AS daily_num_deposits,
        COALESCE(ndb.daily_num_withdrawals, 0)             AS daily_num_withdrawals,
        COALESCE(ndb.daily_num_withdrawals_signed, 0)      AS daily_num_withdrawals_signed,
        COALESCE(ndb.daily_total_bone_deposited, 0)        AS daily_total_bone_deposited,
        COALESCE(ndb.daily_total_bone_withdrawn, 0)        AS daily_total_bone_withdrawn,
        COALESCE(ndb.daily_total_bone_withdrawn_signed, 0) AS daily_total_bone_withdrawn_signed,
        COALESCE(ndb.daily_total_usd_deposited, 0)         AS daily_total_usd_deposited,
        COALESCE(ndb.daily_total_usd_withdrawn, 0)         AS daily_total_usd_withdrawn,
        COALESCE(ndb.daily_total_usd_withdrawn_signed, 0)  AS daily_total_usd_withdrawn_signed,
        COALESCE(ndb.daily_net_bone_bridged, 0)            AS daily_net_bone_bridged,
        COALESCE(ndb.daily_net_usd_bridged, 0)             AS daily_net_usd_bridged,

        COALESCE(ndb.cumulative_num_deposits, 0)                AS cumulative_num_deposits,
        COALESCE(ndb.cumulative_num_withdrawals, 0)             AS cumulative_num_withdrawals,
        COALESCE(ndb.cumulative_num_withdrawals_signed, 0)      AS cumulative_num_withdrawals_signed,
        COALESCE(ndb.cumulative_total_bone_deposited, 0)        AS cumulative_total_bone_deposited,
        COALESCE(ndb.cumulative_total_bone_withdrawn, 0)        AS cumulative_total_bone_withdrawn,
        COALESCE(ndb.cumulative_total_bone_withdrawn_signed, 0) AS cumulative_total_bone_withdrawn_signed,
        COALESCE(ndb.cumulative_total_usd_deposited, 0)         AS cumulative_total_usd_deposited,
        COALESCE(ndb.cumulative_total_usd_withdrawn, 0)         AS cumulative_total_usd_withdrawn,
        COALESCE(ndb.cumulative_total_usd_withdrawn_signed, 0)  AS cumulative_total_usd_withdrawn_signed,
        COALESCE(ndb.cumulative_net_bone_bridged, 0)            AS cumulative_net_bone_bridged,
        COALESCE(ndb.cumulative_net_usd_bridged, 0)             AS cumulative_net_usd_bridged,

        SUM(COALESCE(ndb.daily_num_users, 0))                   OVER (ORDER BY ds.dt) AS total_daily_num_users,
        SUM(COALESCE(ndb.daily_num_deposits, 0))                OVER (ORDER BY ds.dt) AS total_daily_num_deposits,
        SUM(COALESCE(ndb.daily_num_withdrawals, 0))             OVER (ORDER BY ds.dt) AS total_daily_num_withdrawals,
        SUM(COALESCE(ndb.daily_num_withdrawals_signed, 0))      OVER (ORDER BY ds.dt) AS total_daily_num_withdrawals_signed,
        SUM(COALESCE(ndb.daily_total_bone_deposited, 0))        OVER (ORDER BY ds.dt) AS total_daily_total_bone_deposited,
        SUM(COALESCE(ndb.daily_total_bone_withdrawn, 0))        OVER (ORDER BY ds.dt) AS total_daily_total_bone_withdrawn,
        SUM(COALESCE(ndb.daily_total_bone_withdrawn_signed, 0)) OVER (ORDER BY ds.dt) AS total_daily_total_bone_withdrawn_signed,
        SUM(COALESCE(ndb.daily_total_usd_deposited, 0))         OVER (ORDER BY ds.dt) AS total_daily_total_usd_deposited,
        SUM(COALESCE(ndb.daily_total_usd_withdrawn, 0))         OVER (ORDER BY ds.dt) AS total_daily_total_usd_withdrawn,
        SUM(COALESCE(ndb.daily_total_usd_withdrawn_signed, 0))  OVER (ORDER BY ds.dt) AS total_daily_total_usd_withdrawn_signed,
        SUM(COALESCE(ndb.daily_net_bone_bridged, 0))            OVER (ORDER BY ds.dt) AS total_daily_net_bone_bridged,
        SUM(COALESCE(ndb.daily_net_usd_bridged, 0))             OVER (ORDER BY ds.dt) AS total_daily_net_usd_bridged
    FROM DaySequence ds
    LEFT JOIN NetDailyBridging ndb ON ds.dt = ndb.dt
)
SELECT *
FROM DailyBridgingTotal
ORDER BY dt
