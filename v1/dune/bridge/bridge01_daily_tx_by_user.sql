WITH
-- List of Each day since 2024-07-01 with each K9 token
base05_k9_token_daily AS (
    SELECT
        day_fmt,
        dt,
        token_name,
        token_address
    FROM query_4228975 -- base05_k9_token_daily
    WHERE token_name IN ('KNINE', 'knBONE')
),
base02_shibarium_token_transfer_events AS (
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
        is_burn
    FROM query_4228813 t -- base02_shibarium_token_transfer_events
),
BridgeTransfersEvents AS (
    SELECT
        DATE_TRUNC('day', block_time) AS dt,
        *
    FROM base02_shibarium_token_transfer_events
    WHERE
        token_name IN ('KNINE', 'knBONE')
        AND (is_mint OR is_burn)
),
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
    FROM BridgeTransfersEvents
    WHERE to_address != 0x0000000000000000000000000000000000000000
),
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
    FROM BridgeTransfersEvents
    WHERE from_address != 0x0000000000000000000000000000000000000000
),
AllBridgeTransfers AS (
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
BridgeTx_DailyByUser AS (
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
        base05_k9_token_daily d
    LEFT JOIN AllBridgeTransfers b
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
    date_format (dt, '%a %b %c, %Y') AS day_fmt,
    dt,
    token_name,
    token_address,
    address,
    net_balance_change / 1e18 AS net_balance_change,
    minted / 1e18 AS minted,
    burned / 1e18 AS burned,
    num_mints,
    num_burns
FROM BridgeTx_DailyByUser
-- WHERE
--     dt >= CAST('2024-07-08' AS TIMESTAMP) -- KNINE token launch on 2024-07-08
--     AND token_name = 'KNINE'
ORDER BY dt, token_name, address;


