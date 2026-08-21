/* -----------------------------------------------------------------------

Shibarium Validators: BONE Delegation by Validator

----------------------------------------------------------------------- */

/*
Important Addresses:

StakeManagerProxy:      0x65218A41Fb92637254B4f8c97448d3dF343A3064
RootChainProxy:         0xd46042f503B8Ec0A166af8C0BFbB0a3C562353F9
K9ValidatorShareProxy:  0xb352caD870D2D221eB1B03bcaaCECf80E2D4fDE1
knBONEProxy:            0x3358FCA51d7C0408750FBbE7777012E0b67C027F 
signer.k9-validtor.eth: 0x39B2f71D06db4793F8F627EcEC2A141edC0257F5
BONE:                   0x9813037ee2218799597d83d4a5b6f3b6778218d9
StakingInfo (Logging):  0x539964b3d225194717fb896D26c8b3E635b8A1aE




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
StakingInfoLogs AS (
    SELECT
        l.block_number,
        l.block_time,
        l.tx_hash,
        l.index,
        l.contract_address,
        -- l.block_hash,
        l.topic0,
        l.topic1,
        l.topic2,
        l.topic3,
        l.data,
        l.tx_index,
        l.tx_from,
        l.tx_to
    FROM 
        ethereum.logs l
    WHERE
        block_time >= CAST('2023-08-01' AS TIMESTAMP)
        AND contract_address = 0x539964b3d225194717fb896D26c8b3E635b8A1aE
),
StakingInfoLogs_EventsDecoded AS (
    /*
        -- 0x09b24121f82c610c13909ec63bd0843468819a45f6eda5838c3a80568c2046a8
        -- Restaked(uint256,uint256,uint256)

        -- 0x68c13e4125b983d7e2d6114246f443e567ec6c4ee5b4d4a7ef6100b1402bfd84
        -- Staked(address,uint256,uint256,uint256,uint256,uint256,bytes)

        -- 0x2c3bb5458e3dd671c31974c4ca8e8ebc2cdd892ae8602374d9a6f789b00c6b94
        -- TopUpFee(address,uint256)

        -- 0x69b288bb79cd5386c9fe0af060f650e823bcdfa96a44cdc07f862db060f57120
        -- UnstakeInit(address,uint256,uint256,uint256,uint256)

        -- 0x41e5e4590cfcde2f03ee9281c54d03acad8adffb83f8310d66b894532470ba35
        -- ClaimRewards(uint256,uint256,uint256)

        -- 0x9444bfcfa6aed72a15da73de1220dcc07d7864119c44abfec0037bbcacefda98
        -- DynastyValueChange(uint256,uint256)

        -- 0x7e86625aa6e668407f095af342e0cc237809c4c5086b4d665a0067de122980a9
        -- ShareBurned(uint256,address,uint256,uint256)

        -- 0xc9afff0972d33d68c8d330fe0ebd0e9f54491ad8c59ae17330a9206f280f0865
        -- ShareMinted(uint256,address,uint256,uint256)

        -- 0x0f9ccdda16b467e719059c85ebd8383fcb7f8ffa5576629fe3b842836e04dad1
        -- DelegatorRestaked(uint256,address,uint256)

        -- 0xf67f33e8589d3ea0356303c0f9a8e764873692159f777ff79e4fc523d389dfcd
        -- RewardUpdate(uint256,uint256)

        -- 0x35af9eea1f0e7b300b0a14fae90139a072470e44daa3f14b5069bebbc1265bda
        -- StakeUpdate(uint256,uint256,uint256)

        -- 0x204fccf0d92ed8d48f204adb39b2e81e92bad0dedb93f5716ca9478cfb57de00
        -- Unstaked(address,uint256,uint256,uint256)

        -- 0x770c7c7d8e20347e5080e2ac70e8519793bedaff621f044396fd8d6d052c4aa8
        -- DelegatorUnstaked(uint256,address,uint256)

        -- 0x31d1715032654fde9867c0f095aecce1113049e30b9f4ecbaa6954ed6c63b8df
        -- DelegatorClaimedRewards(uint256,address,uint256)

        -- 0x8be0079c531659141344cd1fd0a4f28419497f9722a3daafe3b4186f6b6457e0
        -- OwnershipTransferred(address,address)
    */
    SELECT
        *,
        CASE
            WHEN topic0 = 0x09b24121f82c610c13909ec63bd0843468819a45f6eda5838c3a80568c2046a8 THEN 'Restaked'
            WHEN topic0 = 0x68c13e4125b983d7e2d6114246f443e567ec6c4ee5b4d4a7ef6100b1402bfd84 THEN 'Staked'
            WHEN topic0 = 0x2c3bb5458e3dd671c31974c4ca8e8ebc2cdd892ae8602374d9a6f789b00c6b94 THEN 'TopUpFee'
            WHEN topic0 = 0x69b288bb79cd5386c9fe0af060f650e823bcdfa96a44cdc07f862db060f57120 THEN 'UnstakeInit'
            WHEN topic0 = 0x41e5e4590cfcde2f03ee9281c54d03acad8adffb83f8310d66b894532470ba35 THEN 'ClaimRewards'
            WHEN topic0 = 0x9444bfcfa6aed72a15da73de1220dcc07d7864119c44abfec0037bbcacefda98 THEN 'DynastyValueChange'
            WHEN topic0 = 0x7e86625aa6e668407f095af342e0cc237809c4c5086b4d665a0067de122980a9 THEN 'ShareBurned'
            WHEN topic0 = 0xc9afff0972d33d68c8d330fe0ebd0e9f54491ad8c59ae17330a9206f280f0865 THEN 'ShareMinted'
            WHEN topic0 = 0x0f9ccdda16b467e719059c85ebd8383fcb7f8ffa5576629fe3b842836e04dad1 THEN 'DelegatorRestaked'
            WHEN topic0 = 0xf67f33e8589d3ea0356303c0f9a8e764873692159f777ff79e4fc523d389dfcd THEN 'RewardUpdate'
            WHEN topic0 = 0x35af9eea1f0e7b300b0a14fae90139a072470e44daa3f14b5069bebbc1265bda THEN 'StakeUpdate'
            WHEN topic0 = 0x204fccf0d92ed8d48f204adb39b2e81e92bad0dedb93f5716ca9478cfb57de00 THEN 'Unstaked'
            WHEN topic0 = 0x770c7c7d8e20347e5080e2ac70e8519793bedaff621f044396fd8d6d052c4aa8 THEN 'DelegatorUnstaked'
            WHEN topic0 = 0x31d1715032654fde9867c0f095aecce1113049e30b9f4ecbaa6954ed6c63b8df THEN 'DelegatorClaimedRewards'
            WHEN topic0 = 0x8be0079c531659141344cd1fd0a4f28419497f9722a3daafe3b4186f6b6457e0 THEN 'OwnershipTransferred'
        END AS event_name
    FROM
        StakingInfoLogs
)
-- SELECT * FROM StakingInfoLogs_EventsDecoded ORDER BY block_time DESC
,
StakingInfoLogs_Event_Staked AS (
    SELECT
        event_name,
        -- 0x00000000000000000000000039b2f71d06db4793f8f627ecec2a141edc0257f5
        -- Staked(address,uint256,uint256,uint256,uint256,uint256,bytes)
        varbinary_substring(topic1, 13) AS signer_address,
        varbinary_to_uint256(topic2) AS validator_id,
        varbinary_to_uint256(topic3) AS activation_epoch,
        -- data,
        -- 0x0000000000000000000000000000000000000000000000000000000000000001
        varbinary_to_uint256(from_hex(SUBSTR(TO_HEX(data), 1, 64))) AS nonce,
        --   00000000000000000000000000000000000000000000021e19e0c9bab2400000
        -- = 10000_000000000000000000
        varbinary_to_uint256(from_hex(SUBSTR(TO_HEX(data), 65, 64))) AS amount,
        --   00000000000000000000000000000000000000000000196928a8be0cb39c000000000000000000000000000000000000000000000000000000000000000000800000000000000000000000000000000000000000000000000000000000000040fbf3f166b9b4f04bb8cc6a4191eee87affe50398063ca37bbbfcda4968b28cf18958cb86e2ac01a16882513b610643cf66da8edfa566d5886fb736aea35b9988
        block_time,
        block_number,
        tx_hash,
        tx_from,
        tx_to
    FROM
        StakingInfoLogs_EventsDecoded
    WHERE
        event_name = 'Staked'
)
-- SELECT * FROM StakingInfoLogs_Event_Staked ORDER BY block_time DESC
,
StakingInfoLogs_Event_ShareBurned AS (
    SELECT
        event_name,
        -- ShareBurned (index_topic_1 uint256 validatorId, index_topic_2 address user, index_topic_3 uint256 amount, uint256 tokens)
        varbinary_to_uint256(topic1) AS validator_id,
        varbinary_substring(topic2, 13) AS user,
        varbinary_to_uint256(topic3) AS amount,
        block_time,
        block_number,
        tx_hash,
        tx_from,
        tx_to
    FROM
        StakingInfoLogs_EventsDecoded
    WHERE
        event_name = 'ShareBurned'
)
-- SELECT * FROM StakingInfoLogs_Event_ShareBurned ORDER BY block_time DESC
, 
StakingInfoLogs_Event_ShareMinted AS (
    SELECT
        event_name,
        -- ShareMinted (index_topic_1 uint256 validatorId, index_topic_2 address user, index_topic_3 uint256 amount, uint256 tokens)
        varbinary_to_uint256(topic1) AS validator_id,
        varbinary_substring(topic2, 13) AS user,
        varbinary_to_uint256(topic3) AS amount,
        block_time,
        block_number,
        tx_hash,
        tx_from,
        tx_to
    FROM
        StakingInfoLogs_EventsDecoded
    WHERE
        event_name = 'ShareMinted'
)

-- SELECT * FROM StakingInfoLogs_Event_ShareMinted ORDER BY block_time DESC
,
StakingInfoLogs_Event_StakeUpdate AS (
    SELECT
        event_name,
        -- StakeUpdate (index_topic_1 uint256 validatorId, index_topic_2 uint256 nonce, index_topic_3 uint256 newAmount)
        varbinary_to_uint256(topic1) AS validator_id,
        varbinary_to_uint256(topic2) AS nonce,
        varbinary_to_uint256(topic3) AS new_amount,
        block_time,
        block_number,
        tx_hash,
        tx_from,
        tx_to
    FROM
        StakingInfoLogs_EventsDecoded
    WHERE
        event_name = 'StakeUpdate'
)
-- SELECT * FROM StakingInfoLogs_Event_StakeUpdate ORDER BY block_time DESC
,
StakingInfoLogs_Event_DelegatorUnstaked AS (
    SELECT
        event_name,
        -- DelegatorUnstaked (index_topic_1 uint256 validatorId, index_topic_2 address user, uint256 amount)
        varbinary_to_uint256(topic1) AS validator_id,
        varbinary_substring(topic2, 13) AS user,
        -- data,
        varbinary_to_uint256(data) AS data_amount,
        block_time,
        block_number,
        tx_hash,
        tx_from,
        tx_to
    FROM
        StakingInfoLogs_EventsDecoded
    WHERE
        event_name = 'DelegatorUnstaked'
)
-- SELECT * FROM StakingInfoLogs_Event_DelegatorUnstaked ORDER BY block_time DESC
SELECT * FROM StakingInfoLogs_Event_StakeUpdate ORDER BY block_time DESC


-- ShareBurnedWithId (index_topic_1 uint256 validatorId, index_topic_2 address user, index_topic_3 uint256 amount, uint256 tokens, uint256 nonce)
-- https://etherscan.io/tx/0xc72e570b26b112c61e975e252b463ee57358bddf0c81069ce1adb6929b6a0d34#eventlog#153
-- EventsHubProxy: 0x12185669Dac70749f717247971E0B8819b2e472e