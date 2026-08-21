WITH
-- List of Each day since 2024-07-01 with each K9 token
bridge02_ranked_users AS (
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
        net_volume,
        total_tx
    FROM query_4229594
),
AddENSNames AS (
    WITH
    ShortenedAddresses AS (
        SELECT
            *,
            CONCAT(
                SUBSTRING(CAST(address AS VARCHAR), 1, 6),
                '...',
                SUBSTRING(CAST(address AS VARCHAR), -4)
            ) AS name
        FROM bridge02_ranked_users
    )
    SELECT
        tx.total_volume_rank,
        tx.total_tx_rank,
        tx.net_volume_rank,
        tx.num_mints_rank,
        tx.num_burns_rank,
        tx.token_name,
        tx.address,
        tx.num_mints,
        tx.num_burns,
        tx.minted,
        tx.burned,
        tx.total_volume,
        tx.net_volume,
        tx.total_tx,
        COALESCE(ens.name, tx.name) AS name
    FROM ShortenedAddresses tx
    LEFT JOIN labels.ens ens
        ON tx.address = ens.address
),
TopUsers_ByTxCount AS (
    WITH
    Top20Users_ByTxCount AS (
        SELECT
            *,
            total_tx_rank AS user_rank,
            1 AS num_users
        FROM AddENSNames
        WHERE
            total_tx_rank <= 20
        ORDER BY total_tx_rank
    ),
    OtherUsers_ByTxCount AS (
        SELECT *
        FROM AddENSNames
        WHERE
            total_tx_rank > 20
    ),
    SumOtherUsers_ByTxCount AS (
        SELECT
            token_name,
            21 AS user_rank,
            CONCAT(CAST(COUNT(DISTINCT address) AS VARCHAR), ' other users') AS address,
            CONCAT(CAST(COUNT(DISTINCT address) AS VARCHAR), ' other users') AS name,
            SUM(total_volume) AS total_volume,
            SUM(total_tx) AS total_tx,
            SUM(net_volume) AS net_volume,
            COUNT(DISTINCT address) AS num_users
        FROM OtherUsers_ByTxCount
        GROUP BY token_name
    ),
    CombinedUsers_ByTxCount AS (
        SELECT
            token_name,
            user_rank,
            CAST(address AS VARCHAR) AS address,
            name,
            total_volume,
            total_tx,
            net_volume,
            num_users
        FROM Top20Users_ByTxCount
        UNION ALL
        SELECT
            token_name,
            user_rank,
            CAST(address AS VARCHAR) AS address,
            name,
            total_volume,
            total_tx,
            net_volume,
            num_users
        FROM SumOtherUsers_ByTxCount
    )
    SELECT
        token_name,
        user_rank,
        address,
        name,
        total_volume,
        total_tx,
        net_volume,
        num_users
    FROM CombinedUsers_ByTxCount
),
TopUsers_ByVolume AS (
    WITH
    Top20Users_ByVolume AS (
        SELECT
            *,
            total_volume_rank AS user_rank,
            1 AS num_users
        FROM AddENSNames
        WHERE
            total_volume_rank <= 20
        ORDER BY total_volume_rank
    ),
    OtherUsers_ByVolume AS (
        SELECT *
        FROM AddENSNames
        WHERE
            total_volume_rank > 20
        ORDER BY total_volume_rank
    ),
    SumOtherUsers_ByVolume AS (
        SELECT
            token_name,
            21 AS user_rank,
            CONCAT(CAST(COUNT(DISTINCT address) AS VARCHAR), ' other users') AS address,
            CONCAT(CAST(COUNT(DISTINCT address) AS VARCHAR), ' other users') AS name,
            SUM(total_volume) AS total_volume,
            SUM(total_tx) AS total_tx,
            SUM(net_volume) AS net_volume,
            COUNT(DISTINCT address) AS num_users
        FROM OtherUsers_ByVolume
        GROUP BY token_name
    ),
    CombinedUsers_ByVolume AS (
        SELECT
            token_name,
            user_rank,
            CAST(address AS VARCHAR) AS address,
            name,
            total_volume,
            total_tx,
            net_volume,
            num_users
        FROM Top20Users_ByVolume
        UNION ALL
        SELECT
            token_name,
            user_rank,
            CAST(address AS VARCHAR) AS address,
            name,
            total_volume,
            total_tx,
            net_volume,
            num_users
        FROM SumOtherUsers_ByVolume
    )
    SELECT
        token_name,
        user_rank,
        address,
        name,
        total_volume,
        total_tx,
        net_volume,
        num_users
    FROM CombinedUsers_ByVolume
),
TopUsers_ByNetVolume AS (
    WITH
    Top20Users_ByNetVolume AS (
        SELECT
            *,
            net_volume_rank AS user_rank,
            1 AS num_users
        FROM AddENSNames
        WHERE
            net_volume_rank <= 20
        ORDER BY net_volume_rank
    ),
    OtherUsers_ByNetVolume AS (
        SELECT *
        FROM AddENSNames
        WHERE
            net_volume_rank > 20
    ),
    SumOtherUsers_ByNetVolume AS (
        SELECT
            token_name,
            21 AS user_rank,
            CONCAT(CAST(COUNT(DISTINCT address) AS VARCHAR), ' other users') AS address,
            CONCAT(CAST(COUNT(DISTINCT address) AS VARCHAR), ' other users') AS name,
            SUM(total_volume) AS total_volume,
            SUM(total_tx) AS total_tx,
            SUM(net_volume) AS net_volume,
            COUNT(DISTINCT address) AS num_users
        FROM OtherUsers_ByNetVolume
        GROUP BY token_name
    ),
    CombinedUsers_ByNetVolume AS (
        SELECT
            token_name,
            user_rank,
            CAST(address AS VARCHAR) AS address,
            name,
            total_volume,
            total_tx,
            net_volume,
            num_users
        FROM Top20Users_ByNetVolume
        UNION ALL
        SELECT
            token_name,
            user_rank,
            CAST(address AS VARCHAR) AS address,
            name,
            total_volume,
            total_tx,
            net_volume,
            num_users
        FROM SumOtherUsers_ByNetVolume
    )
    SELECT
        token_name,
        user_rank,
        address,
        name,
        total_volume,
        total_tx,
        net_volume,
        num_users
    FROM CombinedUsers_ByNetVolume
)
SELECT
    user_rank,
    token_name,
    name AS user,
    total_volume,
    net_volume,
    total_tx AS num_tx,
    num_users,
    address
FROM TopUsers_ByTxCount
-- FROM TopUsers_ByVolume
-- FROM TopUsers_ByNetVolume
WHERE token_name = 'KNINE'
-- WHERE token_name = 'knBONE'
ORDER BY user_rank;
