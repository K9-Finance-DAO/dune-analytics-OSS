/* ##########################################################################
#  Mint and Burn Analysis
#  --> `dune.k9finance.transactions_with_logs`
#  --> `@k9finance.02_shibarium_token_transfers` query_4228813
#  --> `dune.k9finance.01_k9_tokens` query_4228800
########################################################################## */

WITH
-- K9 Tokens
K9Tokens AS (
    SELECT
        name,
        address,
        type,
        is_k9,
        is_token,
        blockchain
    FROM dune.k9finance.contract_names
    WHERE
        is_k9
        AND is_token
        AND blockchain = 'shibarium'
        AND name IN (
            'KNINE',
            'esKNINE',
            'knBONE',
            'SSLP knBONE/BONE',
            'vKNINE',
            'sKNINE'
        )
),
TokenTransfers AS (
    SELECT
        block_time,
        block_number,
        block_hash,
        transaction_index,
        transaction_hash,
        log_index,
        token_name,
        token_address,
        from_address,
        to_address,
        amount,
        is_mint,
        is_burn
    FROM query_4228813 t
    JOIN K9Tokens n ON t.token_address = n.address
)
-- SELECT * FROM TokenTransfers WHERE token_name = 'KNINE'
,
-- Look at mint/burn events to each change to total supply for each token
MintBurnByTx AS (
    SELECT
        block_time,
        block_number,
        transaction_index,
        transaction_hash,

        token_name,
        token_address,
        SUM(IF(is_mint, amount, 0)) AS minted,
        SUM(IF(is_burn, amount, 0)) AS burned,
        COUNT_IF(is_mint) AS num_mints,
        COUNT_IF(is_burn) AS num_burns
    FROM
        TokenTransfers
    WHERE
        is_mint OR is_burn
    GROUP BY
        token_name,
        token_address,
        block_time,
        block_number,
        transaction_index,
        transaction_hash --21002
),
test_MintBurnByTx AS (
    SELECT
        block_time,
        block_number,
        transaction_index,
        transaction_hash,
        token_name,
        -- token_address,
        minted,
        burned,
        num_mints,
        num_burns
    FROM MintBurnByTx
    WHERE token_name = 'KNINE'
)
-- SELECT * FROM test_MintBurnByTx ORDER BY block_time ASC, block_number ASC, transaction_index ASC
,
TokenSupplyByTx AS (
    SELECT
        block_time,
        block_number,
        transaction_index,
        transaction_hash,

        token_name,
        token_address,

        minted,
        burned,
        num_mints,
        num_burns,

        SUM(minted) OVER w AS cumulative_minted,
        SUM(burned) OVER w AS cumulative_burned,
        SUM(num_mints) OVER w AS cumulative_num_mints,
        SUM(num_burns) OVER w AS cumulative_num_burns,
        SUM(CAST(minted AS INT256) - CAST(burned AS INT256)) OVER w AS total_supply
    FROM MintBurnByTx
    WINDOW
        w AS (PARTITION BY token_name, token_address ORDER BY block_time, block_number, transaction_index)
)
SELECT
    block_time,
    block_number,
    transaction_index,
    transaction_hash,
    token_name,
    token_address,
    minted,
    burned,
    num_mints,
    num_burns,
    cumulative_minted,
    cumulative_burned,
    cumulative_num_mints,
    cumulative_num_burns,
    total_supply
FROM TokenSupplyByTx
-- WHERE token_name = "KNINE"
ORDER BY
    block_time ASC,
    block_number ASC,
    transaction_index ASC
