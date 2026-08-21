/* ##########################################################################
#  K9 Finance Tokens: Daily Supply Mint & Burn
########################################################################## */

WITH
-- List of Each day since 2024-07-01 with each K9 token
RankedBridgeUsers AS (
    SELECT
        total_volume_rank,
        total_tx_rank,
        net_volume_rank,
        num_mints_rank,
        num_burns_rank,
        token_name,
        address,
        num_mints,
        num_burns,
        minted,
        burned,
        total_volume,
        total_tx
    FROM
        query_4229344
)
SELECT *
FROM RankedBridgeUsers
WHERE
    token_name = 'KNINE'
    AND total_volume_rank <= 10
ORDER BY total_volume_rank;




