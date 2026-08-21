/* -----------------------------------------------------------------------

Shibarium Validators: Daily Checkpoints by Validator

----------------------------------------------------------------------- */

/*
Important Addresses:

StakeManagerProxy:      "0x65218A41Fb92637254B4f8c97448d3dF343A3064"
RootChainProxy:         "0xd46042f503B8Ec0A166af8C0BFbB0a3C562353F9"
K9ValidatorShareProxy:  "0xb352caD870D2D221eB1B03bcaaCECf80E2D4fDE1"
knBONEProxy:            "0x3358FCA51d7C0408750FBbE7777012E0b67C027F" 
signer.k9-validtor.eth: "0x39B2f71D06db4793F8F627EcEC2A141edC0257F5"

Rewards Per Checkpoint:
1/2 * CHECKPOINT_REWARD
https://etherscan.io/address/0x65218a41fb92637254b4f8c97448d3df343a3064#readProxyContract#F1
= 100000000000000000000/2
= 50000000000000000000

Proposer Bonus:
1/10 * REWARD
https://etherscan.io/address/0x65218a41fb92637254b4f8c97448d3df343a3064#readProxyContract#F1
= 50000000000000000000/10
= 5000000000000000000

Update to rewardPerStake:
newRewardPerStake = REWARD - PROPOSER_BONUS
= 50000000000000000000 - 5000000000000000000
= 45000000000000000000

oldRewardsPerStake = 1445808325501721493409845
newRewardsPerStake = 19336072714141034519
rewardPerStake     = 1445827661574435634444364

tl;dr:
proposer bonus is 5000000000000000000
shared reward is 45000000000000000000 divided by total stake percentage per validator
*/

WITH
-- Generate a sequence of dates by DAY from the launch of Shibarium
DaySequence AS (
    SELECT
        cast(date_column as date) as dt
    FROM
        (
            VALUES
                sequence (
                    DATE ('2023-08-01'),
                    cast(date_trunc ('day', current_timestamp) as date),
                    INTERVAL '1' DAY
                )
        ) as t1 (date_array)
        CROSS JOIN unnest (date_array) as t2 (date_column)
),
-- SELECT * FROM DaySequence ORDER BY dt DESC
-- Generate a sequence of dates by Week from the launch of Shibarium 2023-08-01
WeekSequence AS (
    SELECT
        cast(date_column as date) as dt
    FROM
        (
            VALUES
                sequence (
                    DATE ('2023-08-01'),
                    cast(date_trunc ('day', current_timestamp) as date),
                    INTERVAL '1' DAY
                )
        ) as t1 (date_array)
        CROSS JOIN unnest (date_array) as t2 (date_column)
),
-- SELECT * FROM WeekSequence ORDER BY dt DESC

/*
    -----------------------------------------------
    Checking gas cost calculations for transaction hash:
    0x8bb1484c6d85de063837684532b88b1d1d1bb710670aad5a4b5bb749a785b34c

    gas_price
    12 024811304  # 
    12.024811304 Gwei 
    0.000000012 024811304 ETH

    gas_used
        * 446 146
    446,146

    gas_price * gas_used = 
    5,364,821,464,034,384
    0.005 364 821 464 034 384 ETH

    ---------------------------------------------

    submitCheckpoint selector:
    0x4e43e495
*/
-- Get all transactions that call RootChainProxy contract
RootChainProxy_calls AS (
    SELECT
        block_time,
        DATE_TRUNC ('hour', block_time) AS block_hour,
        block_number,
        success,
        "from" AS validator_signer_address,
        gas_price,
        gas_used,
        gas_price * gas_used AS total_gas_wei,
        hash,
        -- first 10 characters of data
        '0x' || SUBSTR (TO_HEX (data), 1, 8) AS selector_id
    FROM
        ethereum.transactions tx
    WHERE
        tx.block_time > CAST('2024-07-01' AS TIMESTAMP)
        -- RootChainProxy
        AND tx.to = 0xd46042f503B8Ec0A166af8C0BFbB0a3C562353F9
),
-- SELECT * FROM RootChainProxy_calls
-- Get the cost of the transactions in USD
RootChainProxy_calls_cost AS (
    SELECT
        calls.block_time,
        calls.block_hour,
        calls.block_number,
        calls.success,
        calls.selector_id = '0x4E43E495' AS is_submit_checkpoint_selector,
        calls.validator_signer_address,
        ROUND(
            price.oracle_price_avg * calls.total_gas_wei / 1e18,
            2
        ) AS tx_cost_usd,
        calls.hash,
        calls.gas_price,
        calls.gas_used,
        calls.total_gas_wei,
        price.oracle_price_avg AS avg_price,
        calls.selector_id
    FROM
        RootChainProxy_calls calls
        LEFT JOIN chainlink_ethereum.price_feeds_hourly price ON calls.block_hour = price.hour
    WHERE
        price.blockchain = 'ethereum'
        AND price.feed_name = 'ETH / USD'
),
-- SELECT * FROM RootChainProxy_calls_cost
-- Get all transactions that failed
ValidatorTxErrors AS (
    SELECT
        calls.block_time,
        calls.hash,
        -- calls.block_hour,
        -- calls.block_number,
        -- calls.success,
        calls.selector_id = '0x4E43E495' AS is_submit_checkpoint_selector,
        calls.validator_signer_address,
        CAST(tr.output AS VARCHAR) AS data
        -- ,FROM_UTF8(tr.output) AS data2
    FROM
        RootChainProxy_calls calls
        LEFT JOIN ethereum.traces tr ON calls.hash = tr.tx_hash
        AND calls.block_number = tr.block_number
    WHERE
        calls.success = false
        -- there will be two traces for the call to proxy
        -- and the delegate call to implementaion
        -- we only need the proxy (both rethrn the same output)
        AND tr.to = 0xd46042f503b8ec0a166af8c0bfbb0a3c562353f9
),
-- SELECT * FROM ValidatorTxErrors
-- Decode the error messages
ValidatorTxErrors_decoded AS (
    SELECT
        block_time,
        hash,
        -- block_hour,
        -- block_number,
        -- success,
        is_submit_checkpoint_selector,
        validator_signer_address,
        -- ------------------------------
        -- DECODING THE ERROR MESSAGE
        -- ------------------------------
        -- Function selector (first 4 bytes of data, which represent the error function signature)
        -- SUBSTRING(data, 3, 8) AS function_selector,
        -- Decoding the message length (starting from the 75th character, 64 bytes)
        -- SUBSTRING(data, 75, 64) AS message_length_hex,
        -- Decoding the actual error message using from_hex(), extracting the relevant hex bytes (starting from the 139th character)
        FROM_UTF8 (FROM_HEX (SUBSTRING(data, 139, 42))) AS decoded_error_message
    FROM
        ValidatorTxErrors
),
-- SELECT * FROM ValidatorTxErrors_decoded

/*
-- ------------------------------
-- Aggregating the data
-- ------------------------------

We will get:
1. The number of monthly active validators
2. Daily checkpoints signed

*/
-- Get the number of daily checkpoints signing transactions and failed transactions, by validator
DailyCheckpointsSuccessFailByValidator AS (
    SELECT
        DATE_TRUNC ('day', block_time) AS day,
        validator_signer_address,
        validator_signer_address = 0x39B2f71D06db4793F8F627EcEC2A141edC0257F5 AS is_k9_validator,
        -- success,
        COUNT_IF (success) AS checkpoints_signed,
        COUNT_IF (NOT success) AS checkpoints_failed,
        CAST(COUNT_IF (success) AS DOUBLE) / COUNT(*) AS checkpoints_success_rate,
        SUM(tx_cost_usd) AS total_cost_usd,
        SUM(
            CASE
                WHEN success THEN tx_cost_usd
                ELSE 0
            END
        ) AS total_cost_success,
        SUM(
            CASE
                WHEN NOT success THEN tx_cost_usd
                ELSE 0
            END
        ) AS total_cost_failed
    FROM
        RootChainProxy_calls_cost
    WHERE
        is_submit_checkpoint_selector = TRUE
    GROUP BY
        1,
        2
)
-- SELECT * FROM DailyCheckpointsSuccessFailByValidator ORDER BY day DESC
,
DailyCheckpointsByValidator AS (
    SELECT
        day,
        validator_signer_address,
        is_k9_validator,
        checkpoints_signed,
        checkpoints_failed,
        checkpoints_success_rate,
        total_cost_usd,
        total_cost_success,
        total_cost_failed,
        -- 7-day rolling averages
        AVG(checkpoints_signed) OVER w_7d AS avg_checkpoints_signed_7d,
        AVG(checkpoints_failed) OVER w_7d AS avg_checkpoints_failed_7d,
        AVG(checkpoints_success_rate) OVER w_7d AS avg_checkpoints_success_rate_7d,
        AVG(total_cost_usd) OVER w_7d AS avg_total_cost_usd_7d,
        AVG(total_cost_success) OVER w_7d AS avg_total_cost_success_7d,
        AVG(total_cost_failed) OVER w_7d AS avg_total_cost_failed_7d,
        -- cumulative totals
        SUM(checkpoints_signed) OVER w_cumulative AS total_checkpoints_signed_cumulative,
        SUM(checkpoints_failed) OVER w_cumulative AS total_checkpoints_failed_cumulative,
        SUM(total_cost_usd) OVER w_cumulative AS total_cost_usd_cumulative,
        SUM(total_cost_success) OVER w_cumulative AS total_cost_success_cumulative,
        SUM(total_cost_failed) OVER w_cumulative AS total_cost_failed_cumulative
    FROM DailyCheckpointsSuccessFailByValidator
    WINDOW
        w_7d AS (
            PARTITION BY validator_signer_address
            ORDER BY day
            RANGE BETWEEN INTERVAL '7' DAY PRECEDING AND INTERVAL '1' DAY PRECEDING
        ),
        w_cumulative AS (
            ORDER BY day
        )
)
SELECT
    dc.*,
    v.id,
    v.name,
    v.idName
FROM DailyCheckpointsByValidator dc
LEFT JOIN dune.k9finance.dataset_shibarium_validators v
    ON dc.validator_signer_address = v.signer
ORDER BY
    day DESC,
    v.id ASC