/* -----------------------------------------------------------------------

Shibarium Validators: BONE Delegation by Validator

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

WHEN selector_id = '0X4FDD20F1' THEN 'stakeFor(address user,uint256 amount,uint256 heimdallFee,bool acceptDelegation,bytes signerPubkey)'
WHEN selector_id = '0XFB1EF52C' THEN 'migrateDelegation(uint256 fromValidatorId,uint256 toValidatorId,uint256 amount)'
WHEN selector_id = '0X9342C8F4' THEN 'withdrawRewards(uint256 validatorId)'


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
ValidatorContracts AS (
    SELECT
        id,
        idName AS id_name,
        name,
        -- url,
        -- logoUrl,
        contractAddress AS validator_share_proxy,
        signer,
        createdAt AS created_at
    FROM
        dune.k9finance.dataset_shibarium_validators
),
-- SELECT * FROM ValidatorContracts
-- Validator is initialized by calling stakeFor on the StakeManagerProxy Contract
-- stakeFor(address user,uint256 amount,uint256 heimdallFee,bool acceptDelegation,bytes signerPubkey)
StakeManagerProxy_calls AS (
    SELECT
        tx.block_time,
        tx.block_number,
        tx.success,
        tx."from" AS tx_from,
        tx.to AS tx_to,
        tx.gas_price,
        tx.gas_used,
        tx.gas_price * tx.gas_used AS total_gas_wei,
        tx.data,
        tx.hash,
        -- first 10 characters of data
        '0x' || SUBSTR(TO_HEX(tx.data), 1, 8) AS selector_id,
        

        traces.namespace AS trace_ns,
        traces.contract_name AS trace_contract_name,
        traces.to AS trace_to,
        traces.trace_address,
        traces.signature AS trace_signature,
        traces.function_name,
        -- traces.function_decoded
        logs.namespace AS logs_namespace,
        logs.contract_name AS logs_contract_name,
        logs.contract_address AS logs_contract_address,
        logs.signature AS logs_signature,
        logs.event_name
    FROM 
        ethereum.transactions tx
    LEFT JOIN
        ethereum.traces_decoded traces
        ON tx.hash = traces.tx_hash
        AND traces.block_time = tx.block_time
        AND traces.block_number = tx.block_number
    LEFT JOIN
        ethereum.logs_decoded logs
        ON tx.hash = logs.tx_hash
        AND logs.block_time = tx.block_time
        AND logs.block_number = tx.block_number
    WHERE
        tx.block_time >= CAST('2023-08-01' AS TIMESTAMP)
        AND traces.block_time >= CAST('2023-08-01' AS TIMESTAMP)
        AND logs.block_time >= CAST('2023-08-01' AS TIMESTAMP)
        AND tx.to = 0x65218A41Fb92637254B4f8c97448d3dF343A3064
)
-- SELECT * FROM StakeManagerProxy_calls ORDER BY block_time DESC
,
StakeManagerProxy_calls_decoded AS (
    SELECT
        CAST(selector_id AS VARCHAR) AS selector_id_str,
        CAST(selector_id AS VARCHAR) = '0x4FDD20F1' AS is_stakeFor,
        CAST(selector_id AS VARCHAR) = '0xFB1EF52C' AS is_migrateDelegation,
        CAST(selector_id AS VARCHAR) = '0x9342C8F4' AS is_withdrawRewards,
        *
    FROM 
        StakeManagerProxy_calls
)
SELECT * FROM StakeManagerProxy_calls_decoded ORDER BY block_time DESC



