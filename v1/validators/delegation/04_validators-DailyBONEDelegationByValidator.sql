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
StakeManagerProxy_calls_decoded AS (
    SELECT
        selector_id_str,
        is_stakeFor,
        is_migrateDelegation,
        is_withdrawRewards,
        -- transaction
        block_time,
        block_number,
        success,
        tx_from,
        tx_to,
        gas_price,
        gas_used,
        total_gas_wei,
        data AS tx_data,
        hash AS tx_hash,
        -- first 10 characters of data
        selector_id,
        -- traces
        trace_ns,
        trace_contract_name,
        trace_to,
        trace_address,
        trace_signature,
        function_name,
        -- logs
        logs_namespace,
        logs_contract_name,
        logs_contract_address,
        logs_signature,
        event_name
    FROM 
        query_4187503
)
-- SELECT * FROM StakeManagerProxy_calls_decoded ORDER BY block_time DESC
,
-- Look for stakeFor calls to get the initial delegation
InitialBONEDelegation AS (
    SELECT DISTINCT
        selector_id_str,
        is_stakeFor,
        block_time,
        block_number,
        tx_hash,
        tx_from,
        tx_to
    FROM 
        StakeManagerProxy_calls_decoded
    WHERE
        is_stakeFor
        AND success
)
SELECT * FROM InitialBONEDelegation ORDER BY block_time DESC

















StakeManagerProxy_calls_decoded AS (
    SELECT
        *,
        selector_id = '0x4FDD20F1' AS is_stakeFor,
        selector_id = '0XFB1EF52C' AS is_migrateDelegation,
        selector_id = '0X9342C8F4' AS is_withdrawRewards,
        CASE
            WHEN selector_id = '0x4FDD20F1' THEN 'stakeFor(address user,uint256 amount,uint256 heimdallFee,bool acceptDelegation,bytes signerPubkey)'
            WHEN selector_id = '0XFB1EF52C' THEN 'migrateDelegation(uint256 fromValidatorId,uint256 toValidatorId,uint256 amount)'
            WHEN selector_id = '0X9342C8F4' THEN 'withdrawRewards(uint256 validatorId)'
            ELSE CONCAT('Unknown: ', selector_id)
        END AS function_decoded
    FROM
        StakeManagerProxy_calls 
)
-- SELECT * FROM StakeManagerProxy_calls_decoded ORDER BY block_time DESC
,
-- Initial BONE Delegation happens with the stakeFor function
InitialBONEDelegation AS (
    SELECT
        *,
        --decode the data
        -- stakeFor(address user,uint256 amount,uint256 heimdallFee,bool acceptDelegation,bytes signerPubkey)
        
    FROM StakeManagerProxy_calls_decoded
    WHERE is_stakeFor
)
SELECT * FROM InitialBONEDelegation

,
-- All other BONE Delegation happens with the migrateDelegation function
-- or 
BONEDelegationTransactions AS (
    SELECT
        block_time,
        block_number,
        success,
        "from" AS tx_from,
        gas_price,
        gas_used,
        gas_price * gas_used AS total_gas_wei,
        hash,
        -- first 10 characters of data
        '0x' || SUBSTR (TO_HEX (data), 1, 8) AS selector_id,
        *
    FROM
        ethereum.transactions tx
    WHERE
        tx.block_time >= CAST('2023-08-01' AS TIMESTAMP)
        AND tx.to IN (
            SELECT
                validator_share_proxy
            FROM
                ValidatorContracts
        )
)
SELECT * FROM InitialBONEDelegation