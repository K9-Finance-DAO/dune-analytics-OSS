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
),
TopUsers_ByTxCount AS (
    WITH
    Top20Users_ByTxCount AS (
        SELECT *
        FROM RankedBridgeUsers
        WHERE
            total_tx_rank <= 20
        ORDER BY total_tx_rank
    ),
    OtherUsers_ByTxCount AS (
        SELECT *
        FROM RankedBridgeUsers
        WHERE
            total_tx_rank > 20
    ),
    SumOtherUsers_ByTxCount AS (
        SELECT
            token_name,
            'other users' AS address,
            SUM(total_volume) AS total_volume,
            SUM(total_tx) AS total_tx
        FROM OtherUsers_ByTxCount
        GROUP BY token_name
    ),
    CombinedUsers_ByTxCount AS (
        SELECT token_name, CAST(address AS VARCHAR) AS address, total_volume, total_tx FROM Top20Users_ByTxCount
        UNION ALL
        SELECT token_name, CAST(address AS VARCHAR) AS address, total_volume, total_tx FROM SumOtherUsers_ByTxCount
    )
    SELECT
        token_name,
        address,
        total_volume,
        total_tx
    FROM CombinedUsers_ByTxCount
),
TopUsers_ByVolume AS (
    WITH
    Top20Users_ByVolume AS (
        SELECT *
        FROM RankedBridgeUsers
        WHERE
            total_volume_rank <= 20
        ORDER BY total_volume_rank
    ),
    OtherUsers_ByVolume AS (
        SELECT *
        FROM RankedBridgeUsers
        WHERE
            total_volume_rank > 20
        ORDER BY total_volume_rank
    ),
    SumOtherUsers_ByVolume AS (
        SELECT
            token_name,
            'other users' AS address,
            SUM(total_volume) AS total_volume,
            SUM(total_tx) AS total_tx
        FROM OtherUsers_ByVolume
        GROUP BY token_name
    ),
    CombinedUsers_ByVolume AS (
        SELECT token_name, CAST(address AS VARCHAR) AS address, total_volume, total_tx FROM Top20Users_ByVolume
        UNION ALL
        SELECT token_name, CAST(address AS VARCHAR) AS address, total_volume, total_tx FROM SumOtherUsers_ByVolume
    )
    SELECT
        token_name,
        address,
        total_volume,
        total_tx
    FROM CombinedUsers_ByVolume
),
TopUsers_ByNetVolume AS (
    WITH
    Top20Users_ByNetVolume AS (
        SELECT *
        FROM RankedBridgeUsers
        WHERE
            net_volume_rank <= 20
        ORDER BY net_volume_rank
    ),
    OtherUsers_ByNetVolume AS (
        SELECT *
        FROM RankedBridgeUsers
        WHERE
            net_volume_rank > 20
    ),
    SumOtherUsers_ByNetVolume AS (
        SELECT
            token_name,
            'other users' AS address,
            SUM(total_volume) AS total_volume,
            SUM(total_tx) AS total_tx
        FROM OtherUsers_ByNetVolume
        GROUP BY token_name
    ),
    CombinedUsers_ByNetVolume AS (
        SELECT token_name, CAST(address AS VARCHAR) AS address, total_volume, total_tx FROM Top20Users_ByNetVolume
        UNION ALL
        SELECT token_name, CAST(address AS VARCHAR) AS address, total_volume, total_tx FROM SumOtherUsers_ByNetVolume
    )
    SELECT
        token_name,
        address,
        total_volume,
        total_tx
    FROM CombinedUsers_ByNetVolume
)
SELECT * FROM TopUsers_ByTxCount
SELECT * FROM TopUsers_ByVolume
SELECT * FROM TopUsers_ByNetVolume