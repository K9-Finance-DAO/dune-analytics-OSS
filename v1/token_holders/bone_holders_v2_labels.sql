/* -----------------------------------------------------------------------
BONE Token Analysis:
ShibaSwap BONE Token Holders & Shibarium BONE Bridge Users
----------------------------------------------------------------------- */

WITH
AllBONEHolders AS (
    SELECT
        ethereum_holder_rank,
        shibarium_holder_rank,
        address,
        name,
        ethereum_bone_amount,
        shibarium_bone_amount,
        total_bone_amount,
        ethereum_bone_usd_value,
        shibarium_bone_usd_value,
        total_bone_usd_value,
        ethereum_last_balance_change,
        shibarium_metadata
    FROM query_4231743
)
-- SELECT *
-- FROM AllBONEHolders
,
EVMAddressLabels AS (
    SELECT
        address,
        category,
        model_name,
        name,
        blockchain
    FROM labels.addresses
    WHERE
        address IN (SELECT DISTINCT address FROM AllBONEHolders)
        AND
        blockchain IN (
            'ethereum',
            'arbitrum',
            'bnb',
            'polygon',
            'avalanche_c',
            'base',
            'optimism',
            'fantom',
            'gnosis',
            'celo',
            'scroll',
            'zksync',
            'linea',
            'nova',
            'zkevm',
            'mantle',
            'blast',
            'zora'
        )
),
AddressBlockchains AS (
    SELECT DISTINCT
        address,
        blockchain,
        MAX(IF(model_name = 'ens', name, NULL)) AS ens,
        MAX(IF(model_name = 'average_trade_values', name, NULL)) AS average_trade_values,
        MAX(IF(model_name = 'trader_frequencies', name, NULL))   AS trader_frequencies,
        MAX(IF(model_name = 'trader_dex_diversity', name, NULL)) AS trader_dex_diversity,
        MAX(IF(model_name = 'trader_age', name, NULL))           AS trader_age,
        MAX(IF(model_name = 'trader_platforms', name, NULL))     AS trader_platforms,
        COUNT_IF(category = 'quests')                            AS quests,
        COUNT_IF(category = 'ofac_sanction')                     AS ofac_sanction,
        COUNT_IF(category = 'hackers')                           AS hackers
    FROM EVMAddressLabels
    GROUP BY address, blockchain
),
AddressLabels AS (
    SELECT
        address,
        COUNT(DISTINCT blockchain) AS n_blockchains,
        ARRAY_JOIN(ARRAY_AGG(DISTINCT blockchain ORDER BY blockchain), ', ') AS blockchains,
        MAX(ens) as ens,
        MAX(average_trade_values) as average_trade_values,
        MAX(trader_frequencies) as trader_frequencies,
        MAX(trader_dex_diversity) as trader_dex_diversity,
        MAX(trader_age) as trader_age,
        MAX(trader_platforms) as trader_platforms,
        MAX(quests) > 0 as quests,
        MAX(ofac_sanction) > 0 as ofac_sanction,
        MAX(hackers) > 0 as hackers
    FROM AddressBlockchains 
    GROUP BY address
)
SELECT
    address,
    COALESCE(b.name, l.ens) AS name,
    l.n_blockchains,
    b.ethereum_holder_rank,
    b.shibarium_holder_rank,
    b.ethereum_bone_amount,
    b.shibarium_bone_amount,
    b.total_bone_amount,
    b.ethereum_bone_usd_value,
    b.shibarium_bone_usd_value,
    b.total_bone_usd_value,
    b.ethereum_last_balance_change,

    l.average_trade_values,
    l.trader_frequencies,
    l.trader_dex_diversity,
    l.trader_age,
    l.trader_platforms,
    l.quests,
    l.ofac_sanction,
    l.hackers,

    b.shibarium_metadata
FROM AllBONEHolders b
LEFT JOIN AddressLabels l USING (address)
