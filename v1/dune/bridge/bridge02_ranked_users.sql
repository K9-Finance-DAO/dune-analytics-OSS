WITH
-- List of Each day since 2024-07-01 with each K9 token
bridge01_daily_tx_by_user AS (
    SELECT
        dt,
        token_name,
        token_address,
        address,
        net_balance_change,
        minted,
        burned,
        num_mints,
        num_burns
    FROM query_4229577
),
BridgingByUser AS (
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
    FROM bridge01_daily_tx_by_user
    GROUP BY token_name, token_address, address
),
BridgingByUserRanked AS (
    SELECT
        ROW_NUMBER() OVER (PARTITION BY token_name ORDER BY total_volume DESC) AS total_volume_rank,
        ROW_NUMBER() OVER (PARTITION BY token_name ORDER BY total_tx DESC)     AS total_tx_rank,
        ROW_NUMBER() OVER (PARTITION BY token_name ORDER BY net_volume DESC)   AS net_volume_rank,
        ROW_NUMBER() OVER (PARTITION BY token_name ORDER BY num_mints DESC)    AS num_mints_rank,
        ROW_NUMBER() OVER (PARTITION BY token_name ORDER BY num_burns DESC)    AS num_burns_rank,
        token_name,
        address,
        num_mints,
        num_burns,
        minted,
        burned,
        total_volume,
        net_volume,
        total_tx
    FROM BridgingByUser
)
SELECT * FROM BridgingByUserRanked