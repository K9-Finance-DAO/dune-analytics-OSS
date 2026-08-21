
/* -----------------------------------------------------------------------
BONE Token Analysis:
ShibaSwap BONE Token Holders & Shibarium BONE Bridge Users
----------------------------------------------------------------------- */

WITH
EthereumBONEHolders AS (
    SELECT
        holder_rank,
        address,
        name,
        bone_amount,
        bone_usd_value,
        last_balance_change
    FROM query_4183902
),
ShibariumBONEHolders AS (
    SELECT
        holder_rank,
        address,
        name,
        bone_amount,
        bone_usd_value,
        metadata
    FROM query_4231089
),
CombinedBONEHolders AS (
    SELECT
        e.holder_rank AS ethereum_holder_rank,
        s.holder_rank AS shibarium_holder_rank,
        address,
        COALESCE(e.name, s.name) AS name,
        COALESCE(e.bone_amount, 0) AS ethereum_bone_amount,
        COALESCE(s.bone_amount, 0) AS shibarium_bone_amount,
        COALESCE(e.bone_amount, 0) + COALESCE(s.bone_amount, 0) AS total_bone_amount,
        COALESCE(e.bone_usd_value, 0) AS ethereum_bone_usd_value,
        COALESCE(s.bone_usd_value, 0) AS shibarium_bone_usd_value,
        COALESCE(e.bone_usd_value, 0) + COALESCE(s.bone_usd_value, 0) AS total_bone_usd_value,
        e.last_balance_change AS ethereum_last_balance_change,
        s.metadata AS shibarium_metadata
    FROM EthereumBONEHolders e
    FULL JOIN ShibariumBONEHolders s USING (address)
)
SELECT *
FROM CombinedBONEHolders
WHERE total_bone_usd_value > 10 -- Must hold at least $10 USD
ORDER BY total_bone_usd_value DESC
-- query_4231743



/* -----------------------------------------------------------------------
BONE Token Analysis:
ShibaSwap BONE Token Holders & Shibarium BONE Bridge Users
----------------------------------------------------------------------- */

WITH
EthereumBONEHolders AS (
    SELECT
        holder_rank,
        address,
        name,
        bone_amount,
        bone_usd_value,
        last_balance_change
    FROM query_4183902
),
ShibariumBONEHolders AS (
    SELECT
        holder_rank,
        address,
        name,
        bone_amount,
        bone_usd_value,
        metadata
    FROM query_4231089
),
CombinedBONEHolders AS (
    SELECT
        e.holder_rank AS ethereum_holder_rank,
        s.holder_rank AS shibarium_holder_rank,
        address,
        COALESCE(e.name, s.name) AS name,
        COALESCE(e.bone_amount, 0) AS ethereum_bone_amount,
        COALESCE(s.bone_amount, 0) AS shibarium_bone_amount,
        COALESCE(e.bone_amount, 0) + COALESCE(s.bone_amount, 0) AS total_bone_amount,
        COALESCE(e.bone_usd_value, 0) AS ethereum_bone_usd_value,
        COALESCE(s.bone_usd_value, 0) AS shibarium_bone_usd_value,
        COALESCE(e.bone_usd_value, 0) + COALESCE(s.bone_usd_value, 0) AS total_bone_usd_value,
        e.last_balance_change AS ethereum_last_balance_change,
        s.metadata AS shibarium_metadata
    FROM EthereumBONEHolders e
    FULL JOIN ShibariumBONEHolders s USING (address)
)
SELECT *
FROM CombinedBONEHolders
WHERE total_bone_usd_value > 10 -- Must hold at least $10 USD
ORDER BY total_bone_usd_value DESC
-- query_4231743