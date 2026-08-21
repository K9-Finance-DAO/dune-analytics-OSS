/* #######################################################################

bridge04_totals:
- knBONE
- KNINE

WITH
bridge04_totals AS (
    SELECT
        token_name,
        price,
        total_num_users,
        total_num_bridge_in,
        total_num_bridge_out,
        total_num_bridge_tx,
        total_bridged_in,
        total_bridged_out,
        total_bridged_volume,
        total_bridged_volume_m,
        net_bridged_volume,
        net_bridged_volume_m,
        total_bridged_volume_usd,
        net_bridged_volume_usd
    FROM query_4229646
)
######################################################################### */

WITH
base07_prices AS (
    SELECT
        dt,
        token_address,
        token_name,
        price,
        blockchain
    FROM query_4230395
    WHERE
        token_name IN ('KNINE', 'knBONE')
),
LatestPrices AS (
    SELECT
        token_name,
        price
    FROM base07_prices
    WHERE dt = (SELECT MAX(dt) FROM base07_prices)
),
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
TokenBridgeTotals AS (
    SELECT
        token_name,
        COUNT(DISTINCT address) AS total_num_users,
        SUM(num_mints) AS total_num_bridge_in,
        SUM(num_burns) AS total_num_bridge_out,
        SUM(total_tx)  AS total_num_bridge_tx,
        SUM(minted)       AS total_bridged_in,
        SUM(burned)       AS total_bridged_out,
        SUM(total_volume) AS total_bridged_volume,
        SUM(net_volume)   AS net_bridged_volume
    FROM bridge02_ranked_users
    GROUP BY token_name
),
BridgeTotalsWithPrices AS (
    SELECT
        token_name,
        b.*,
        p.price
    FROM TokenBridgeTotals b
    LEFT JOIN LatestPrices p USING (token_name)
),
BridgeTotals AS (
    SELECT
        token_name,
        price,
        total_num_users,
        total_num_bridge_in,
        total_num_bridge_out,
        total_num_bridge_tx,
        total_bridged_in,
        total_bridged_out,
        total_bridged_volume,
        total_bridged_volume / 1000000 AS total_bridged_volume_m,
        net_bridged_volume,
        net_bridged_volume / 1000000 AS net_bridged_volume_m,
        total_bridged_volume * price AS total_bridged_volume_usd,
        net_bridged_volume * price AS net_bridged_volume_usd
    FROM BridgeTotalsWithPrices
)
SELECT
    token_name,
    price,
    total_num_users,
    total_num_bridge_in,
    total_num_bridge_out,
    total_num_bridge_tx,
    total_bridged_in,
    total_bridged_out,
    total_bridged_volume,
    total_bridged_volume_m,
    net_bridged_volume,
    net_bridged_volume_m,
    total_bridged_volume_usd,
    net_bridged_volume_usd,
    CASE
        WHEN token_name = 'KNINE' THEN 1
        WHEN token_name = 'knBONE' THEN 2
    END AS sort_order
FROM BridgeTotals
-- WHERE token_name = 'KNINE'
ORDER BY sort_order
