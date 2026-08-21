WITH
DatesNumbered AS (
  SELECT
    dt,
    DATE_TRUNC('day', dt) AS day,
    DATE_TRUNC('week', dt) AS week,
    DATE_TRUNC('month', dt) AS month,
    DATE_TRUNC('year', dt) AS year,

    CAST(date_format(dt, '%j') AS INT) AS day_num,
    -- date_format(dt, '%w') AS day_of_week_num,
    -- date_format(dt, '%U') AS week_num,
    CAST(date_format(dt, '%m') AS INT) AS month_num,
    CAST(date_format(dt, '%Y') AS INT) AS year_num,

    date_format(dt, '%a %b %c, %Y') AS day_fmt,
    -- date_format(dt, '%Y-W%U') AS week_fmt,
    date_format(dt, '%M, %Y') AS month_fmt,
    date_format(dt, '%Y') AS year_fmt
  FROM
    (
      SELECT
        date_column AS dt
      FROM
        (
          VALUES
            sequence (
              DATE(
                -- DATE_TRUNC('day', CAST('{{start_date}}' AS TIMESTAMP))
                DATE_TRUNC('day', CAST('2024-01-01' AS TIMESTAMP))
              ),
              CAST(DATE_TRUNC('day', CURRENT_TIMESTAMP) AS date),
              INTERVAL '1' DAY
            )
        ) AS t1 (date_array)
        CROSS JOIN unnest (date_array) AS t2 (date_column)
    )
) 
-- SELECT * FROM DatesNumbered
, Dates AS (
  SELECT
    dt,
    day_num,
    (MOD(day_num, 7) + 1) AS day_of_week_num, -- starting on Sunday
    FLOOR((day_num + 7) / 7) AS week_num,
    month_num,
    year_num,
    day_fmt,
    month_fmt,
    year_fmt,
    day,
    week,
    month,
    year
  FROM
    DatesNumbered
)
-- SELECT * FROM Dates

-- MONTHLY VALIDATORS
  /*

    StakeManagerProxy "0x65218A41Fb92637254B4f8c97448d3dF343A3064"
    RootChainProxy "0xd46042f503B8Ec0A166af8C0BFbB0a3C562353F9"
    K9ValidatorShareProxy "0xb352caD870D2D221eB1B03bcaaCECf80E2D4fDE1"
    knBONEProxy "0x3358FCA51d7C0408750FBbE7777012E0b67C027F" 
    signer.k9-validtor.eth "0x39B2f71D06db4793F8F627EcEC2A141edC0257F5"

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
, RootChainProxy_calls AS (
  SELECT
    block_time,
    DATE_TRUNC('hour', block_time) AS block_hour,
    block_number,
    success,
    "from" AS validator_signer_address,
    gas_price,
    gas_used,
    gas_price * gas_used AS total_gas_wei,
    hash,
    -- first 10 characters of data
    '0x' || SUBSTR(TO_HEX(data), 1, 8) AS selector_id
  FROM
    ethereum.transactions tx
  WHERE
    tx.block_time > CAST('2024-07-01' AS TIMESTAMP) 
    -- RootChainProxy
    AND tx.to = 0xd46042f503B8Ec0A166af8C0BFbB0a3C562353F9
)
-- SELECT * FROM RootChainProxy_calls
, RootChainProxy_calls_cost AS (
  SELECT 
    calls.block_time,
    calls.block_hour,
    calls.block_number,
    calls.success,
    calls.selector_id = '0x4E43E495' AS is_submit_checkpoint_selector,
    calls.validator_signer_address,
    ROUND(price.oracle_price_avg * calls.total_gas_wei / 1e18, 2) AS tx_cost_usd,
    calls.hash,
    calls.gas_price,
    calls.gas_used,
    calls.total_gas_wei,
    price.oracle_price_avg AS avg_price,
    calls.selector_id
  FROM
    RootChainProxy_calls calls
    LEFT JOIN chainlink_ethereum.price_feeds_hourly price
    ON calls.block_hour = price.hour
  WHERE
    price.blockchain = 'ethereum'
    AND price.feed_name = 'ETH / USD'
) 
-- SELECT * FROM RootChainProxy_calls_cost
, ValidatorTxErrors AS (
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
    LEFT JOIN ethereum.traces tr ON
      calls.hash = tr.tx_hash 
      AND calls.block_number = tr.block_number
  WHERE
    calls.success = false
    -- there will be two traces for the call to proxy
    -- and the delegate call to implementaion
    -- we only need the proxy (both rethrn the same output)
    AND tr.to = 0xd46042f503b8ec0a166af8c0bfbb0a3c562353f9 
)
-- SELECT * FROM ValidatorTxErrors
, ValidatorTxErrors_decoded AS (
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
    FROM_UTF8(FROM_HEX(SUBSTRING(data, 139, 42))) AS decoded_error_message
  
  FROM
    ValidatorTxErrors
)
-- SELECT * FROM ValidatorTxErrors_decoded

-- ------------------------------
-- Aggregating the data
-- ------------------------------

  /*
  We will get:
  1. The number of monthly active validators
  2. Daily checkpoints signed
  */

  /*
  RootChainProxy 
  0xd46042f503B8Ec0A166af8C0BFbB0a3C562353F9

  signer.k9-validtor.eth 
  0x39B2f71D06db4793F8F627EcEC2A141edC0257F5

  */


, ValidatorDailyCheckpointsSuccessFail AS (
  SELECT
    DATE_TRUNC('day', block_time) AS day,
    validator_signer_address,
    validator_signer_address = 0x39B2f71D06db4793F8F627EcEC2A141edC0257F5 AS is_k9_validator,
    -- success,
    COUNT_IF(success) AS checkpoints_signed,
    COUNT_IF(NOT success) AS checkpoints_failed,
    CAST(COUNT_IF(success) AS DOUBLE) / COUNT(*) AS checkpoints_success_rate,
    SUM(tx_cost_usd) AS total_cost_usd,
    SUM(CASE WHEN success THEN tx_cost_usd ELSE 0 END) AS total_cost_success,
    SUM(CASE WHEN NOT success THEN tx_cost_usd ELSE 0 END) AS total_cost_failed
  FROM
    RootChainProxy_calls_cost
  WHERE
    is_submit_checkpoint_selector = TRUE
  GROUP BY
    1, 2
)
-- SELECT * FROM ValidatorDailyCheckpointsSuccessFail ORDER BY day DESC



, TotalDailyCheckpointsSuccessFail AS (
  SELECT
    day,
    COUNT(validator_signer_address) AS total_validators,
    SUM(checkpoints_signed) AS total_checkpoints_signed,
    SUM(checkpoints_failed) AS total_failed_tx,
    CAST(SUM(checkpoints_signed) AS DOUBLE) / COUNT(validator_signer_address) AS avg_checkpoints_per_validator,
    CAST(SUM(checkpoints_signed) AS DOUBLE) / (CAST(SUM(checkpoints_signed) AS DOUBLE) + CAST(SUM(checkpoints_failed) AS DOUBLE)) AS tx_success_rate,
    
    SUM(CASE WHEN is_k9_validator THEN checkpoints_signed ELSE 0 END) AS total_checkpoints_signed_k9,
    SUM(CASE WHEN is_k9_validator THEN checkpoints_failed ELSE 0 END) AS total_failed_tx_k9,
    100.0 * SUM(CASE WHEN is_k9_validator THEN checkpoints_signed ELSE 0 END) / SUM(checkpoints_signed) AS checkpoints_signed_k9_percent,



    SUM(total_cost_usd) AS total_cost_usd,
    SUM(total_cost_success) AS total_cost_success,
    SUM(total_cost_failed) AS total_cost_failed,
    CAST(SUM(total_cost_success) AS DOUBLE) / CAST(SUM(checkpoints_signed) AS DOUBLE) AS avg_cost_per_checkpoint,

    SUM(CASE WHEN is_k9_validator THEN total_cost_usd ELSE 0 END) AS total_cost_k9,
    CAST(SUM(CASE WHEN is_k9_validator THEN total_cost_usd ELSE 0 END) AS DOUBLE) / CAST(SUM(CASE WHEN is_k9_validator THEN checkpoints_signed ELSE 0 END) AS DOUBLE) AS avg_cost_per_checkpoint_k9

  FROM
    ValidatorDailyCheckpointsSuccessFail
  GROUP BY
    1
)

SELECT * FROM TotalDailyCheckpointsSuccessFail ORDER BY day DESC
-- ,
-- FullYearK9Checkpoints AS (
--   SELECT
--     d.day,
--     t.*
--   FROM
--     Dates d
--     LEFT JOIN TotalDailyCheckpointsSuccessFail t ON d.day = t.day
-- )
-- SELECT 
--   day,
--   total_checkpoints_signed,
--   total_checkpoints_signed_k9,
--   checkpoints_signed_k9_percent,
--   SUM(total_checkpoints_signed) OVER (ORDER BY day) AS running_total_checkpoints_signed,
--   SUM(total_checkpoints_signed_k9) OVER (ORDER BY day) AS running_total_checkpoints_signed_k9,
--   AVG(checkpoints_signed_k9_percent) OVER (ORDER BY day) AS running_avg_checkpoints_signed_k9_percent
-- FROM FullYearK9Checkpoints
-- ORDER BY day

, MonthlyActiveValidators AS (
  SELECT
    DATE_TRUNC('month', day) AS month,
    COUNT(DISTINCT validator_signer_address) AS total_validators,
    SUM(checkpoints_signed) AS total_checkpoints_signed,
    SUM(checkpoints_failed) AS total_failed_tx,
    SUM(checkpoints_signed) / COUNT(validator_signer_address) AS avg_checkpoints_per_validator,
    SUM(checkpoints_signed) / (SUM(checkpoints_signed) + SUM(checkpoints_failed)) AS tx_success_rate
  FROM ValidatorDailyCheckpointsSuccessFail
  GROUP BY 1
)
SELECT * FROM MonthlyActiveValidators
