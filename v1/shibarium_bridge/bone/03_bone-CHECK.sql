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
WITH ParentQuery AS (
    SELECT
        dt,

        daily_num_users,
        daily_num_deposits,
        daily_num_withdrawals,
        daily_num_withdrawals_signed,
        daily_total_bone_deposited,
        daily_total_bone_withdrawn,
        daily_total_bone_withdrawn_signed,
        daily_total_usd_deposited,
        daily_total_usd_withdrawn,
        daily_total_usd_withdrawn_signed,
        daily_net_bone_bridged,
        daily_net_usd_bridged,

        cumulative_num_deposits,
        cumulative_num_withdrawals,
        cumulative_num_withdrawals_signed,
        cumulative_total_bone_deposited,
        cumulative_total_bone_withdrawn,
        cumulative_total_bone_withdrawn_signed,
        cumulative_total_usd_deposited,
        cumulative_total_usd_withdrawn,
        cumulative_total_usd_withdrawn_signed,
        cumulative_net_bone_bridged,
        cumulative_net_usd_bridged,

        total_daily_num_users,
        total_daily_num_deposits,
        total_daily_num_withdrawals,
        total_daily_num_withdrawals_signed,
        total_daily_total_bone_deposited,
        total_daily_total_bone_withdrawn,
        total_daily_total_bone_withdrawn_signed,
        total_daily_total_usd_deposited,
        total_daily_total_usd_withdrawn,
        total_daily_total_usd_withdrawn_signed,
        total_daily_net_bone_bridged,
        total_daily_net_usd_bridged
    FROM query_4186716
)
SELECT
*
FROM (
    SELECT
        dt,
        
        daily_num_users,
        daily_num_deposits,
        daily_num_withdrawals,
        daily_num_withdrawals_signed,
        daily_total_bone_deposited,
        daily_total_bone_withdrawn,
        daily_total_bone_withdrawn_signed,
        daily_total_usd_deposited,
        daily_total_usd_withdrawn,
        daily_total_usd_withdrawn_signed,
        daily_net_bone_bridged,
        daily_net_usd_bridged,

        cumulative_num_deposits,
        cumulative_daily_num_deposits,
        cumulative_num_deposits = cumulative_daily_num_deposits AS CHECK_cumulative_num_deposits,

        cumulative_num_withdrawals,
        cumulative_num_withdrawals_signed,
        cumulative_daily_num_withdrawals,
        cumulative_daily_num_withdrawals_signed,
        (
            cumulative_num_withdrawals = cumulative_daily_num_withdrawals
            AND cumulative_daily_num_withdrawals = -1*cumulative_daily_num_withdrawals_signed
            AND cumulative_num_withdrawals = -1*cumulative_num_withdrawals_signed
        ) AS CHECK_cumulative_num_withdrawals,
        cumulative_total_bone_deposited,
        cumulative_daily_total_bone_deposited,
        cumulative_total_bone_deposited = cumulative_daily_total_bone_deposited AS CHECK_cumulative_total_bone_deposited,

        cumulative_total_bone_withdrawn,
        cumulative_daily_total_bone_withdrawn,
        cumulative_daily_total_bone_withdrawn_signed,
        (
            cumulative_total_bone_withdrawn = cumulative_daily_total_bone_withdrawn
            AND cumulative_daily_total_bone_withdrawn = -1*cumulative_daily_total_bone_withdrawn_signed
            AND cumulative_total_bone_withdrawn = -1*cumulative_total_bone_withdrawn_signed
        ) AS CHECK_cumulative_total_bone_withdrawn,

        cumulative_total_usd_deposited,
        cumulative_daily_total_usd_deposited,
        cumulative_total_usd_deposited = cumulative_daily_total_usd_deposited AS CHECK_cumulative_total_usd_deposited,

        cumulative_total_usd_withdrawn,
        cumulative_daily_total_usd_withdrawn,
        cumulative_daily_total_usd_withdrawn_signed,
        (
            cumulative_total_usd_withdrawn = cumulative_daily_total_usd_withdrawn
            AND cumulative_daily_total_usd_withdrawn = -1*cumulative_daily_total_usd_withdrawn_signed
            AND cumulative_total_usd_withdrawn = -1*cumulative_total_usd_withdrawn_signed
        ) AS CHECK_cumulative_total_usd_withdrawn,

        cumulative_net_bone_bridged,
        cumulative_daily_net_bone_bridged,
        cumulative_net_bone_bridged = cumulative_daily_net_bone_bridged AS CHECK_cumulative_net_bone_bridged,

        cumulative_net_usd_bridged,
        cumulative_daily_net_usd_bridged,
        cumulative_net_usd_bridged = cumulative_daily_net_usd_bridged AS CHECK_cumulative_net_usd_bridged

    FROM ParentQuery
) t1
WHERE
    NOT CHECK_cumulative_num_deposits
    OR NOT CHECK_cumulative_num_withdrawals
    OR NOT CHECK_cumulative_total_bone_deposited
    OR NOT CHECK_cumulative_total_bone_withdrawn
    OR NOT CHECK_cumulative_total_usd_deposited
    OR NOT CHECK_cumulative_total_usd_withdrawn
    OR NOT CHECK_cumulative_net_bone_bridged
    OR NOT CHECK_cumulative_net_usd_bridged
ORDER BY dt DESC