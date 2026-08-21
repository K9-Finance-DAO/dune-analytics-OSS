-- %%bigquery

-- ############################################################################################
-- # FUNCTIONS
-- ############################################################################################
CREATE OR REPLACE TABLE `knine-1.shibarium.decoded_functions` AS
SELECT
    "function" AS type, -- function
    selector,
    name,
    signature,
    description
FROM UNNEST([
    --------------------------------------------------------------------------------------------
    -- # StakeManagerProxy
    --------------------------------------------------------------------------------------------
     STRUCT("function" as type, "0x9342c8f4" as selector, "withdrawRewards"   as name, "withdrawRewards(uint256 validatorId)"                                                               as signature, "Withdraws rewards from the validator" as description)
    ,STRUCT("function" as type, "0xfb1ef52c" as selector, "migrateDelegation" as name, "migrateDelegation(uint256 fromValidatorId,uint256 toValidatorId,uint256 amount)"                    as signature, "Move delegation from one validator to another" as description)
    ,STRUCT("function" as type, "0x4fdd20f1" as selector, "stakeFor"          as name, "stakeFor(address user,uint256 amount,uint256 heimdallFee,bool acceptDelegation,bytes signerPubkey)" as signature, "Initial stake for a new validator" as description)
    --------------------------------------------------------------------------------------------
    -- # ValidatorShareProxies
    --------------------------------------------------------------------------------------------
    ,STRUCT("function" as type, "0xc83ec04d" as selector, "sellVoucher_new"          as name, "sellVoucher_new(uint256 claimAmount, uint256 maximumSharesToBurn)" as signature, "Initial stake for a new validator" as description)
    --     
]);

-- ############################################################################################
-- # EVENTS
-- ############################################################################################
CREATE OR REPLACE TABLE `knine-1.shibarium.decoded_events` AS
SELECT
    "event" AS type, -- event
    name,
    topic0,
    signature,
    signature_full,
    description
FROM UNNEST([
    --------------------------------------------------------------------------------------------
    -- # StakeManagerProxy
    --------------------------------------------------------------------------------------------
    -- logger
     STRUCT(
            "DelegatorClaimedRewards" as name,
            "0x31d1715032654fde9867c0f095aecce1113049e30b9f4ecbaa6954ed6c63b8df" as topic0,
            "DelegatorClaimedRewards(uint256 validatorId, address user, uint256 rewards)" as signature,
            "DelegatorClaimedRewards(index_topic_1 uint256 validatorId, index_topic_2 address user, index_topic_3 uint256 rewards)" as signature_full, 
            "" as description)
    ,STRUCT(
            "StakeUpdate" as name,
            "0x35af9eea1f0e7b300b0a14fae90139a072470e44daa3f14b5069bebbc1265bda" as topic0,
            "StakeUpdate(uint256 validatorId, uint256 nonce, uint256 newAmount)" as signature,
            "StakeUpdate(index_topic_1 uint256 validatorId, index_topic_2 uint256 nonce, index_topic_3 uint256 newAmount)" as signature_full, 
            "" as description)
    ,STRUCT(
            "ShareMinted" as name,
            "0xc9afff0972d33d68c8d330fe0ebd0e9f54491ad8c59ae17330a9206f280f0865" as topic0,
            "ShareMinted(uint256 validatorId, address user, uint256 amount, uint256 tokens)" as signature,
            "ShareMinted(index_topic_1 uint256 validatorId, index_topic_2 address user, index_topic_3 uint256 amount, uint256 tokens)" as signature_full, 
            "" as description)
    ,STRUCT(
            "DelegatorRestaked" as name,
            "0x0f9ccdda16b467e719059c85ebd8383fcb7f8ffa5576629fe3b842836e04dad1" as topic0,
            "DelegatorRestaked(uint256 validatorId, address user, uint256 totalStaked)" as signature,
            "DelegatorRestaked(index_topic_1 uint256 validatorId, index_topic_2 address user, index_topic_3 uint256 totalStaked)" as signature_full, 
            "" as description)
    --------------------------------------------------------------------------------------------
    -- # ValidatorShareProxies
    --------------------------------------------------------------------------------------------
    -- EventsHubProxy
    ,STRUCT(
            "ShareBurnedWithId" as name,
            "0x502f5a6697a92e602c626b931a4a771fef4360eb9cece7bf906f10c5cec96aaa" as topic0, 
            "ShareBurnedWithId(uint256 validatorId, address user, uint256 amount, uint256 tokens, uint256 nonce)" as signature,
            "ShareBurnedWithId(index_topic_1 uint256 validatorId, index_topic_2 address user, index_topic_3 uint256 amount, uint256 tokens, uint256 nonce)" as signature_full, 
            "" as description)
    --     
]);
