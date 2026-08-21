WITH
-- List of Each day since 2024-07-01 with each K9 token
bridge01_daily_tx_by_user AS (
    SELECT
        day_fmt,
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
)
SELECT *
FROM bridge01_daily_tx_by_user
WHERE
    token_name = 'KNINE'
    AND dt >= CAST('2024-07-08' AS TIMESTAMP) -- KNINE token launch on 2024-07-08
ORDER BY dt


