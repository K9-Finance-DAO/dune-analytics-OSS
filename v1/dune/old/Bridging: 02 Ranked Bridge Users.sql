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
-- get num tx, cum minted, cum burned, and cum total for each user
,
VolumeByUser AS (
    SELECT
        token_name,
        token_address,
        address,
        SUM(num_mints) AS num_mints,
        SUM(num_burns) AS num_burns,
        SUM(minted) AS minted,
        SUM(burned) AS burned,
        SUM(minted) - SUM(burned) AS total_volume,
        SUM(minted) + SUM(burned) AS net_volume,
        SUM(num_mints) + SUM(num_burns) AS total_tx
    FROM BridgeTxDailyByUser
    GROUP BY token_name, token_address, address
)
SELECT
    ROW_NUMBER() OVER (PARTITION BY token_name ORDER BY total_volume DESC) AS total_volume_rank,
    ROW_NUMBER() OVER (PARTITION BY token_name ORDER BY total_tx DESC) AS total_tx_rank,
    ROW_NUMBER() OVER (PARTITION BY token_name ORDER BY net_volume DESC) AS net_volume_rank,
    ROW_NUMBER() OVER (PARTITION BY token_name ORDER BY num_mints DESC) AS num_mints_rank,
    ROW_NUMBER() OVER (PARTITION BY token_name ORDER BY num_burns DESC) AS num_burns_rank,
    token_name,
    address,
    num_mints,
    num_burns,
    minted / 1e18 AS minted,
    burned / 1e18 AS burned,
    total_volume / 1e18 AS total_volume,
    total_tx
FROM VolumeByUser
WHERE
    token_name = 'KNINE'





