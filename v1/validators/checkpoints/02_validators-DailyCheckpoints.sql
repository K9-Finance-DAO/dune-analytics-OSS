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

Checkpoint Reward:
Total = 50 BONE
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
        avg_checkpoints_signed_7d,
        avg_checkpoints_failed_7d,
        avg_checkpoints_success_rate_7d,
        avg_total_cost_usd_7d,
        avg_total_cost_success_7d,
        avg_total_cost_failed_7d,
        -- cumulative totals
        total_checkpoints_signed_cumulative,
        total_checkpoints_failed_cumulative,
        total_cost_usd_cumulative,
        total_cost_success_cumulative,
        total_cost_failed_cumulative
    FROM query_4187142
),
-- SELECT * FROM DailyCheckpointsByValidator 
-- Get the total number of validators, checkpoints signed, and failed transactions
DailyCheckpointsSuccessFailTotal AS (
    SELECT
        day,
        COUNT(DISTINCT validator_signer_address) AS total_validators,
        SUM(checkpoints_signed) AS total_checkpoints_signed,
        SUM(checkpoints_failed) AS total_failed_tx,
        (CAST(SUM(checkpoints_signed) AS DOUBLE) / COUNT(DISTINCT validator_signer_address)) AS avg_checkpoints_per_validator,
        (CAST(SUM(checkpoints_signed) AS DOUBLE) / (CAST(SUM(checkpoints_signed) AS DOUBLE) + CAST(SUM(checkpoints_failed) AS DOUBLE))) AS tx_success_rate,
        -- k9 success rate
        (CAST(SUM(CASE WHEN is_k9_validator THEN checkpoints_signed ELSE 0 END) AS DOUBLE) / (CAST(SUM(CASE WHEN is_k9_validator THEN checkpoints_signed ELSE 0 END) AS DOUBLE) + CAST(SUM(CASE WHEN is_k9_validator THEN checkpoints_failed ELSE 0 END) AS DOUBLE))) AS tx_success_rate_k9,
        SUM(CASE WHEN is_k9_validator THEN checkpoints_signed ELSE 0 END) AS total_checkpoints_signed_k9,
        SUM(CASE WHEN is_k9_validator THEN checkpoints_failed ELSE 0 END) AS total_failed_tx_k9,
        (100.0 * SUM(CASE WHEN is_k9_validator THEN checkpoints_signed ELSE 0 END) / SUM(checkpoints_signed)) AS checkpoints_signed_k9_percent,
        SUM(total_cost_usd) AS total_cost_usd,
        SUM(total_cost_success) AS total_cost_success,
        SUM(total_cost_failed) AS total_cost_failed,
        (CAST(SUM(total_cost_success) AS DOUBLE) / CAST(SUM(checkpoints_signed) AS DOUBLE)) AS avg_cost_per_checkpoint,
        SUM(CASE WHEN is_k9_validator THEN total_cost_usd ELSE 0 END) AS total_cost_k9,
        (CAST(SUM(CASE WHEN is_k9_validator THEN total_cost_usd ELSE 0 END) AS DOUBLE) / CAST(SUM(CASE WHEN is_k9_validator THEN checkpoints_signed ELSE 0 END) AS DOUBLE)) AS avg_cost_per_checkpoint_k9
    FROM
        DailyCheckpointsByValidator
    GROUP BY
        1
),
DailyCheckpoints AS (
    SELECT
        day,
        total_validators,
        total_checkpoints_signed,
        total_failed_tx,
        avg_checkpoints_per_validator,
        tx_success_rate,
        total_checkpoints_signed_k9,
        total_failed_tx_k9,
        checkpoints_signed_k9_percent,
        total_cost_usd,
        total_cost_success,
        total_cost_failed,
        avg_cost_per_checkpoint,
        total_cost_k9,
        avg_cost_per_checkpoint_k9,
        -- 7-day rolling averages
        AVG(checkpoints_signed_k9_percent) OVER w_7d AS avg_checkpoints_signed_k9_percent_7d,
        AVG(avg_cost_per_checkpoint)       OVER w_7d AS avg_cost_per_checkpoint_7d,
        AVG(avg_cost_per_checkpoint_k9)    OVER w_7d AS avg_cost_per_checkpoint_k9_7d,
        AVG(tx_success_rate)               OVER w_7d AS avg_tx_success_rate_7d,
        AVG(avg_checkpoints_per_validator) OVER w_7d AS avg_checkpoints_per_validator_7d,
        -- cumulative totals
        SUM(total_cost_usd)                OVER w_cumulative AS total_cost_usd_cumulative,
        SUM(total_cost_success)            OVER w_cumulative AS total_cost_success_cumulative,
        SUM(total_cost_failed)             OVER w_cumulative AS total_cost_failed_cumulative
    FROM
        DailyCheckpointsSuccessFailTotal
    WINDOW
        w_7d AS (
            ORDER BY day
            RANGE BETWEEN INTERVAL '7' DAY PRECEDING AND INTERVAL '1' DAY PRECEDING
        ),
        w_cumulative AS (
            ORDER BY day
        )
)
SELECT * FROM DailyCheckpoints ORDER BY day DESC


