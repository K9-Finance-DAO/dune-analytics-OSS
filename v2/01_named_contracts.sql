-- %%bigquery

CREATE OR REPLACE TABLE `knine-1.shibarium.named_contracts` AS
SELECT
    name,
    LOWER(address) AS address,
    type,
    is_k9,
    type = "token" AS is_token,
    blockchain,
    description
FROM UNNEST([
    -- ############################################################################################
    -- # Shibarium
    -- ############################################################################################

    --------------------------------------------------------------------------------------------
    -- # TOKENS
    --------------------------------------------------------------------------------------------
    -- # K9 Tokens
     STRUCT("KNINE"              as name, "0x91fbB2503AC69702061f1AC6885759Fc853e6EaE" as address,     "token" as type,     TRUE  as is_k9,     "shibarium" as blockchain,     "KNINE is K9 Finance's native token on Shibarium" as description)
    ,STRUCT("esKNINE"            as name, "0x545d817F799092DbA53af785d79Bc95d296Af52e" as address,     "token" as type,     TRUE  as is_k9,     "shibarium" as blockchain,     "esKNINE is K9 Finance's escrowed version of KNINE token on Shibarium" as description)
    ,STRUCT("knBONE"             as name, "0x3358FCA51d7C0408750FBbE7777012E0b67C027F" as address,     "token" as type,     TRUE  as is_k9,     "shibarium" as blockchain,     "knBONE is K9 Finance's liquid staking token on Shibarium" as description)
    ,STRUCT("sKNINE"             as name, "0xe13824Fb7b206E585c775B30431600528572C3E7" as address,     "token" as type,     TRUE  as is_k9,     "shibarium" as blockchain,     "sKNINE represents KNINE staked or locked in the K9 Real Yield Staking contract on Shibarium" as description)
    ,STRUCT("vKNINE"             as name, "0xf7384ba80A51979eC8cc0F17a843089ffD706f0a" as address,     "token" as type,     TRUE  as is_k9,     "shibarium" as blockchain,     "vKNINE represents esKNINE deposited into vesting in the K9 Vesting protocol on Shibarium" as description)
    -- # Other Shibarium Tokens
    ,STRUCT("WBONE"              as name, "0xC76F4c819D820369Fb2d7C1531aB3Bb18e6fE8d8" as address,     "token" as type,     FALSE as is_k9,     "shibarium" as blockchain,     "Wrapped BONE (main/ShibaSwap version)" as description)
    ,STRUCT("WBONE (Chewy)"      as name, "0x839FdB6cc98342B428E074C1573ADF6D48CA3bFd" as address,     "token" as type,     FALSE as is_k9,     "shibarium" as blockchain,     "Wrapped BONE (ChewySwap version)" as description)
    ,STRUCT("CHEWY"              as name, "0x2761723006d3Eb0d90B19B75654DbE543dcd974f" as address,     "token" as type,     FALSE as is_k9,     "shibarium" as blockchain,     "ChewySwap Token" as description)
    ,STRUCT("WETH"               as name, "0x8ed7d143ef452316ab1123d28ab302dc3b80d3ce" as address,     "token" as type,     FALSE as is_k9,     "shibarium" as blockchain,     "Natively bridged Wrapped ETH" as description)
    ,STRUCT("USDT"               as name, "0xaB082b8ad96c7f47ED70ED971Ce2116469954cFB" as address,     "token" as type,     FALSE as is_k9,     "shibarium" as blockchain,     "Natively bridged USDT" as description)
    ,STRUCT("USDC"               as name, "0xf010f12dcA0b96D2d6685bf4dB3dbB4Ad500B6Ad" as address,     "token" as type,     FALSE as is_k9,     "shibarium" as blockchain,     "Natively bridged USDC" as description)
    ,STRUCT("SHIB"               as name, "0x495eea66B0f8b636D441dC6a98d8F5C3D455C4c0" as address,     "token" as type,     FALSE as is_k9,     "shibarium" as blockchain,     "Natively bridged SHIB" as description)
    ,STRUCT("RYOSHI"             as name, "0x3751D1A5e0CdDD08BF91A8e115E44BA5359e52B1" as address,     "token" as type,     FALSE as is_k9,     "shibarium" as blockchain,     "RYOSHI Token" as description)
    ,STRUCT("FUND"               as name, "0xaDA0fA1f9A4Ea8513B3b607EFD31792336c09507" as address,     "token" as type,     FALSE as is_k9,     "shibarium" as blockchain,     "FUND Token" as description)
    --------------------------------------------------------------------------------------------
    -- # DEXES
    --------------------------------------------------------------------------------------------
    -- # K9 DEX Pairs
    ,STRUCT("SSLP knBONE/BONE"   as name, "0xdC5BFD4b1930974f773D4aB645d3B5306D8B5800" as address, "token" as type, TRUE as is_k9, "shibarium" as blockchain, "SSLP knBONE/BONE is the token representing the knBONE/BONE LP in ShibaSwap V1" as description)
    ,STRUCT("SSLP KNINE/BONE"    as name, "0x2F98EA6B2497072154E9543e35c90D905F5f874d" as address, "token" as type, TRUE as is_k9, "shibarium" as blockchain, "SSLP KNINE/BONE is the token representing the KNINE/BONE LP in ShibaSwap V1" as description)
    ,STRUCT("ChewyLP KNINE/BONE" as name, "0xF3452bCdEcaDa5E08ce56EC3D2BF8e35ECFFFF91" as address, "token" as type, TRUE as is_k9, "shibarium" as blockchain, "ChewyLP KNINE/BONE is the token representing the KNINE/BONE LP on ChewySwap" as description)
    -- # Other DEX Pairs
    ,STRUCT("SSLP RYOSHI/BONE"   as name, "0x82Ffa3efc74DF5901d62A5FDaA86B560174504f0" as address, "token" as type, FALSE as is_k9, "shibarium" as blockchain, "ShibaSwap LP Token" as description)
    ,STRUCT("ChewyLP WETH/BONE"  as name, "0xfC9EDB2A8F82aCA827ea0d51c916B7238196D90c" as address, "token" as type, FALSE as is_k9, "shibarium" as blockchain, "ChewySwap LP Token" as description)
    -- # DEX Routers
    ,STRUCT("ChewySwapRouter"    as name, "0x2875F2D86d83635A859029872e745581530cEec7" as address, "router" as type, FALSE as is_k9, "shibarium" as blockchain, "ChewySwap Router" as description)
    ,STRUCT("WoofSwapRouter"     as name, "0x96b16aBD53Bfd765F4CD118590C1d0be8B57DE24" as address, "router" as type, FALSE as is_k9, "shibarium" as blockchain, "WoofSwap Router" as description)
    ,STRUCT("ShibaSwapV1Router"  as name, "0xef83bbb63e8a7442e3a4a5d28d9bbf32d7c813c8" as address, "router" as type, FALSE as is_k9, "shibarium" as blockchain, "UniswapV2Router02 ShibaSwap V1 Router" as description)
    ,STRUCT("ShibaSwapV2Router"  as name, "0xd0d020fd91aB1Ab2CbbdbfBde2Fd9C5e4D5896b8" as address, "router" as type, FALSE as is_k9, "shibarium" as blockchain, "SwapRouter ShibaSwap V2 Router" as description)
    --------------------------------------------------------------------------------------------
    -- # OTHER K9 ADDRESSES
    --------------------------------------------------------------------------------------------
    -- # K9 Protocol Contracts
    ,STRUCT("FarmInstance"       as name, "0x6E20d2C78122D90804ab2AC7Bf30283F82AffbAF" as address, "contract" as type,  TRUE as is_k9,     "shibarium" as blockchain,     "FarmInstance is the contract that manages knBONE/BONE farming on Shibarium" as description)
    ,STRUCT("FarmingFactory"     as name, "0x8ed1A7c4736b5835560b0f9E961B8E3581774D42" as address, "contract" as type,  TRUE as is_k9,     "shibarium" as blockchain,     "FarmingFactory is the contract that deploys FarmInstance contracts" as description)
    ,STRUCT("BridgeSHIB"         as name, "0x21a1405B9f8a1a07BEfD1Bd39af1785A10c1bFf0" as address, "contract" as type,  TRUE as is_k9,     "shibarium" as blockchain,     "BridgeSHIB is the contract that manages the knBONE bridge on Shibarium" as description)
    -- # K9 Finance Wallets
    ,STRUCT("K9Relayer1"         as name, "0xF63d3eAf42be11C96044372c72505B760d4674D3" as address, "wallet"   as type,  TRUE as is_k9,     "shibarium" as blockchain,     "knBONE Bridge Relayer 1" as description)
    ,STRUCT("K9Relayer2"         as name, "0x9078Ed4d8d0E84DFEbBb95e9531D0A1f66e0b536" as address, "wallet"   as type,  TRUE as is_k9,     "shibarium" as blockchain,     "knBONE Bridge Relayer 2" as description)
    ,STRUCT("K9Treasury"         as name, "0x5C3d21D406226F17a06510F1CB9157BD9e751416" as address, "wallet"   as type,  TRUE as is_k9,     "shibarium" as blockchain,     "K9 Treasury Shibarium multi-sig" as description)
    ,STRUCT("k9ops.eth"          as name, "0x12315D062F8f8C66c4b4929bb3d66c27281dE90F" as address, "wallet"   as type,  TRUE as is_k9,     "shibarium" as blockchain,     "K9 Operations wallet" as description)
    --------------------------------------------------------------------------------------------
    -- # OTHER SHIBARIUM CONTRACTS
    --------------------------------------------------------------------------------------------
    -- # SHIB Burn
    ,STRUCT("ShibBurn"           as name, "0x2E241D15A5A3438bd7a51424991f1A788a01A8F8" as address, "contract" as type, FALSE as is_k9, "shibarium" as blockchain, "Collects burned base fees from Shibarium EIP-1559 transactions. The contract accumulates BONE until a threshold of 2000 BONE is reached, then the BONE can be bridged to Ethereum to be swapped to burn SHIB" as description)
    -- # Shibarium native bridge contracts
    ,STRUCT("Shibarium Bridge" as name,
            "contract" as type,
            FALSE as is_k9,
            "0x0000000000000000000000000000000000001010" as address,
            "shibarium" as blockchain,
            "BONE child token. Shibarium Bridge contract for withdrawing BONE" as description
    )

706322890819880243365
    -- ############################################################################################
    -- # Ethereum
    -- ############################################################################################

    --------------------------------------------------------------------------------------------
    -- # SHIBARIUM CHAIN CONTRACTS
    --------------------------------------------------------------------------------------------
    -- # Validator Contracts
    ,STRUCT("RootChainProxy"          as name, "0xd46042f503B8Ec0A166af8C0BFbB0a3C562353F9" as address, "contract" as type, FALSE as is_k9, "ethereum" as blockchain, "Validators call `submitCheckpoint` to sync the Root Chain state for (submit checkpoints)" as description)
    ,STRUCT("StakeManagerProxy"       as name, "0x65218A41Fb92637254B4f8c97448d3dF343A3064" as address, "contract" as type, FALSE as is_k9, "ethereum" as blockchain, "Handles validator staking & unstaking, rewards, and delegation. " as description)
    ,STRUCT("StakeManager Logger"     as name, "0x539964b3d225194717fb896D26c8b3E635b8A1aE" as address, "contract" as type, FALSE as is_k9, "ethereum" as blockchain, "Logs events on stake manager. " as description)
    ,STRUCT("StakingNFT"              as name, "0x495eea66B0f8b636D441dC6a98d8F5C3D455C4c0" as address, "nft"      as type, FALSE as is_k9, "ethereum" as blockchain, "NFT that represents a Shibarium validator's ID" as description)
    ,STRUCT("EventsHubProxy"          as name, "0x12185669Dac70749f717247971E0B8819b2e472e" as address, "contract" as type, FALSE as is_k9, "ethereum" as blockchain, "EventsHubProxy contract logs events from ValidatorShareProxies" as description)
    -- foundation validators
    ,STRUCT("ValidatorShare1"          as name, "0xB817B7C987bE0a0Bc85c807Eb8Dc7848270Cc523" as address, "contract" as type, FALSE as is_k9, "ethereum" as blockchain, "ValidatorShareProxy for Validator ID 1" as description)
    ,STRUCT("ValidatorShare2"          as name, "0xded22C8bB67A92d719057B919f76585A1654E8f1" as address, "contract" as type, FALSE as is_k9, "ethereum" as blockchain, "ValidatorShareProxy for Validator ID 2" as description)
    ,STRUCT("ValidatorShare3"          as name, "0x46cC87ecd69d52A925047411432Fb7429aCf51A2" as address, "contract" as type, FALSE as is_k9, "ethereum" as blockchain, "ValidatorShareProxy for Validator ID 3" as description)
    ,STRUCT("ValidatorShare4"          as name, "0x586Ef7C40f540cfacf804c1Cc0cBAAF778466986" as address, "contract" as type, FALSE as is_k9, "ethereum" as blockchain, "ValidatorShareProxy for Validator ID 4" as description)
    ,STRUCT("ValidatorShare5"          as name, "0x8C26C4dCc274C4B15A578B02Da19f10e3544f585" as address, "contract" as type, FALSE as is_k9, "ethereum" as blockchain, "ValidatorShareProxy for Validator ID 5" as description)
    ,STRUCT("ValidatorShare6"          as name, "0xCdeCf59aF06Df996B830fb78575068B92bEf33f8" as address, "contract" as type, FALSE as is_k9, "ethereum" as blockchain, "ValidatorShareProxy for Validator ID 6" as description)
    ,STRUCT("ValidatorShare7"          as name, "0x7A1957Ea071edDD490d3A5EDa903eaa0dc76a1B8" as address, "contract" as type, FALSE as is_k9, "ethereum" as blockchain, "ValidatorShareProxy for Validator ID 7" as description)
    -- other validators
    ,STRUCT("ValidatorShare8"          as name, "0x8e9F7954Be652d0f10FB055324176442C0985bfd" as address, "contract" as type, FALSE as is_k9, "ethereum" as blockchain, "ValidatorShareProxy for Validator ID 8" as description)
    ,STRUCT("ValidatorShare9"          as name, "0x9071E9b7aBEab14ad60bA42276DA4a5Eb156C231" as address, "contract" as type, FALSE as is_k9, "ethereum" as blockchain, "ValidatorShareProxy for Validator ID 9" as description)
    ,STRUCT("ValidatorShare10"         as name, "0xD0A701Cd68f4D1be3DEE8CBeA91E00ad01d0ccFa" as address, "contract" as type, FALSE as is_k9, "ethereum" as blockchain, "ValidatorShareProxy for Validator ID 10" as description)
    ,STRUCT("ValidatorShare11"         as name, "0xA533E659314aEc91f865A8DD890496569126386F" as address, "contract" as type, FALSE as is_k9, "ethereum" as blockchain, "ValidatorShareProxy for Validator ID 11" as description)
    ,STRUCT("ValidatorShare12"         as name, "0x56E3B2A7498A5a031f40eE8E1Ff9044B3233Bd32" as address, "contract" as type, FALSE as is_k9, "ethereum" as blockchain, "ValidatorShareProxy for Validator ID 12 - INACTIVE" as description)
    ,STRUCT("ValidatorShare13"         as name, "0x10E32937Ca5566FCFD04FB15deBfbcB093F50427" as address, "contract" as type, FALSE as is_k9, "ethereum" as blockchain, "ValidatorShareProxy for Validator ID 13 - INACTIVE" as description)
    ,STRUCT("ValidatorShare14"         as name, "0xb352caD870D2D221eB1B03bcaaCECf80E2D4fDE1" as address, "contract" as type, TRUE  as is_k9, "ethereum" as blockchain, "ValidatorShareProxy for Validator ID 14 - K9 Finance DAO Validator" as description)

    -- # Bridge Contracts
    ,STRUCT("DepositManagerProxy"     as name, "0x885fcE983b6a01633f764325B8c3c5D31032C995" as address, "contract" as type, FALSE as is_k9, "ethereum" as blockchain, "Manages BONE bridge deposits (except BONE) (`depositFor`, `depositEtherFor`) and withdrawals (`exit`) for Shibarium native bridge. BONE is stored in this contract." as description)
    ,STRUCT("RootChainManagerProxy"   as name, "0x08C4b60fda8aA6239b7de7d165BCF6F1686Cad82" as address, "contract" as type, FALSE as is_k9, "ethereum" as blockchain, "Manages ERC20 (except BONE) and Ether bridge deposits (`depositFor`, `depositEtherFor`) and withdrawals (`exit`) for Shibarium native bridge. Tokens are transferred to the ERC20PredicateProxy contract or EtherPredicateProxy contract." as description)
    ,STRUCT("ERC20PredicateProxy"     as name, "0x6Aca26bFCE7675FF71C734BF26C8c0aC4039A4Fa" as address, "contract" as type, FALSE as is_k9, "ethereum" as blockchain, "ERC20PredicateProxy contract holds all bridged ERC20 tokens (except BONE and ETH) for the Shibarium native bridge." as description)
    ,STRUCT("EtherPredicateProxy"     as name, "0xc3897302aB4B42931cB4857050Fa60f53B775870" as address, "contract" as type, FALSE as is_k9, "ethereum" as blockchain, "Contract holds all bridged ETH for the Shibarium native bridge." as description)
    -- # SHIB Burn
    ,STRUCT("ShibBurn"                as name, "0x2E241D15A5A3438bd7a51424991f1A788a01A8F8" as address, "contract" as type, FALSE as is_k9, "ethereum" as blockchain, "When a user called `initiateExit` ExitNFT is minted to this contract. Then a user can call `exit` to burn the NFT and withdraw BONE from bridge. 70% of BONE is swapped for SHIB which is burned. 30% gets sent to the dev fee wallet" as description)
    ,STRUCT("ExitNFT"                 as name, "0x7ad7f98f229c5C1EA5161bEd952c3007DBE1F307" as address, "nft"      as type, FALSE as is_k9, "ethereum" as blockchain, "Withdrawal NFT for BONE for (pending) ShibBurn" as description)
    ,STRUCT("BONE dev fees"           as name, "0x80Cc222EA02F4334F67e9E55E7412fed62599004" as address, "wallet"   as type, FALSE as is_k9, "ethereum" as blockchain, "30% of EIP-1559 BONE base fees are sent to this wallet" as description)
    ,STRUCT("SSLP SHIB/BONE"          as name, "0xFf64Cb7Ba5717a10DAbC4Be3A41acd2C2F95eE22" as address, "token"    as type, FALSE as is_k9, "ethereum" as blockchain, "SSLP SHIB/BONE is ShibaSwap pool pair used for the SHIB burn" as description)
    ,STRUCT("Dead Address"            as name, "0x000000000000000000000000000000000000dEaD" as address, "other"    as type, FALSE as is_k9, "ethereum" as blockchain, "Burn address where SHIB is sent" as description)
    ,STRUCT("Null Address"            as name, "0x0000000000000000000000000000000000000000" as address, "other"    as type, FALSE as is_k9, "ethereum" as blockchain, "Null address" as description)
    --------------------------------------------------------------------------------------------
    -- # ETHEREUM TOKENS
    --------------------------------------------------------------------------------------------
    ,STRUCT("KNINE"                   as name, "0x91fbB2503AC69702061f1AC6885759Fc853e6EaE" as address, "token"    as type, TRUE  as is_k9, "ethereum" as blockchain, "K9 Finance's native token on Ethereum" as description)
    ,STRUCT("knBONE"                  as name, "0x3358FCA51d7C0408750FBbE7777012E0b67C027F" as address, "token"    as type, TRUE  as is_k9, "ethereum" as blockchain, "K9 Finance's liquid staked BONE token on Ethereum" as description)
    ,STRUCT("BONE"                    as name, "0x9813037ee2218799597d83D4a5B6F3b6778218d9" as address, "token"    as type, FALSE as is_k9, "ethereum" as blockchain, "BONE is the native token of the Ethereum network" as description)
    --------------------------------------------------------------------------------------------
    -- # ETHEREUM CONTRACTS
    --------------------------------------------------------------------------------------------
    -- # K9 Ethereum Contracts
    ,STRUCT("BridgeETH"               as name, "0x21a1405B9f8a1a07BEfD1Bd39af1785A10c1bFf0" as address, "contract" as type, TRUE  as is_k9, "ethereum" as blockchain, "BridgeETH is the contract that manages the knBONE bridge on Ethereum" as description)
    ,STRUCT("NodeOperatorRegistry"    as name, "0xBbbA91aD8978E27C15c57FEe803bd95C32c60D0a" as address, "contract" as type, TRUE  as is_k9, "ethereum" as blockchain, "Registry of Shibarium validators that participate in knBONE liquid staking" as description)
    ,STRUCT("unstBONE"                as name, "0xe9F0954974C1CF68f7eE9B7fC217e6371DBEB1b5" as address, "nft"      as type, TRUE  as is_k9, "ethereum" as blockchain, "unstBONE is the NFT that represents a request to unstake BONE from the K9 Liquid Staking contract" as description)
    ,STRUCT("InstantPool"             as name, "0xe83e2397D73f306cbc21b132f6d40BA71d10cC8C" as address, "contract" as type, TRUE  as is_k9, "ethereum" as blockchain, "InstantPool is the contract that manages the instant knBONE bridge withdrawals" as description)
    ,STRUCT("Vesting"                 as name, "0x38347536479F4F37b063b54Aa07E52E2fB5f5812" as address, "contract" as type, TRUE  as is_k9, "ethereum" as blockchain, "Vesting is the contract that manages vesting of unreleased KNINE supply" as description)
    --------------------------------------------------------------------------------------------
    -- # DEXES
    --------------------------------------------------------------------------------------------
    ,STRUCT("Uniswap Universal Router" as name, "0x3fC91A3afd70395Cd496C647d5a6CC9D4B2b7FAD" as address, "router" as type, TRUE  as is_k9, "ethereum" as blockchain, "UniversalRouter" as description)
    ,STRUCT("Uniswap Permit2"          as name, "0x000000000022D473030F116dDEE9F6B43aC78BA3" as address, "router" as type, TRUE  as is_k9, "ethereum" as blockchain, "Permit2" as description)
    ,STRUCT("UNI-V2 KNINE/ETH"         as name, "0xd7cEF1E0C02B50e9C5852F47736880B66E50aCDE" as address, "token"  as type, TRUE  as is_k9, "ethereum" as blockchain, "UniswapV2Pair `KNINE/ETH pool on Uniswap V2" as description)

    --------------------------------------------------------------------------------------------
    -- # WALLETS
    --------------------------------------------------------------------------------------------
    -- # K9 Wallets
    ,STRUCT("K9Relayer1"              as name, "0xF63d3eAf42be11C96044372c72505B760d4674D3" as address, "wallet"   as type, TRUE  as is_k9, "ethereum" as blockchain, "K9 Bridge Relayer 1" as description)
    ,STRUCT("K9Relayer2"              as name, "0x9078Ed4d8d0E84DFEbBb95e9531D0A1f66e0b536" as address, "wallet"   as type, TRUE  as is_k9, "ethereum" as blockchain, "K9 Bridge Relayer 2" as description)
    ,STRUCT("signer.k9-validator.eth" as name, "0x39B2f71D06db4793F8F627EcEC2A141edC0257F5" as address, "wallet"   as type, TRUE  as is_k9, "ethereum" as blockchain, "K9 Validator Signer" as description)
    ,STRUCT("owner.k9-validator.eth"  as name, "0x24558c5af1075B88fa7235F06dC833037c97Be73" as address, "wallet"   as type, TRUE  as is_k9, "ethereum" as blockchain, "K9 Validator Owner" as description)
    ,STRUCT("k9ops.eth"               as name, "0x12315D062F8f8C66c4b4929bb3d66c27281dE90F" as address, "wallet"   as type, TRUE  as is_k9, "ethereum" as blockchain, "K9 Operations wallet" as description)
    ,STRUCT("k9safe.eth"              as name, "0xDA4Df6E2121eDaB7c33Ed7FE0f109350939eDA84" as address, "wallet"   as type, TRUE  as is_k9, "ethereum" as blockchain, "K9 Safe wallet treasury multisig" as description)
    -- # Exchanges Wallets
    ,STRUCT("MEXC 3"                  as name, "0x3CC936b795A188F0e246cBB2D74C5Bd190aeCF18" as address, "exchange" as type, FALSE as is_k9, "ethereum" as blockchain, "MEXC Exchange wallet" as description)
    ,STRUCT("Gate.io 1"               as name, "0x0D0707963952f2fBA59dD06f2b425ace40b492Fe" as address, "exchange" as type, FALSE as is_k9, "ethereum" as blockchain, "Gate.io Exchange wallet" as description)
    ,STRUCT("BitMart 13"              as name, "0x6D0D19bddDC5ED1dD501430c9621DD37ebd9062d" as address, "exchange" as type, FALSE as is_k9, "ethereum" as blockchain, "BitMart Exchange wallet" as description)
    ,STRUCT("LBank 3"                 as name, "0x120051a72966950B8ce12eB5496B5D1eEEC1541B" as address, "exchange" as type, FALSE as is_k9, "ethereum" as blockchain, "LBank Exchange wallet" as description)
]);
-- validatorReward(14)
-- 2318_337651183632889273
-- delegatorsReward(14)
--  868_566363753165074788