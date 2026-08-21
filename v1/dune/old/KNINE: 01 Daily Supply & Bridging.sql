/* ##########################################################################
#  KNINE Token: Daily Supply & Bridging
########################################################################## */


WITH
K9TokenDailySupplyMintBurn AS (
    -- @k9finance.base06_k9_token_daily_mint_burn_supply
    SELECT 
        dt,
        token_name,
        token_address,
        minted,
        burned,
        num_mints,
        num_burns,
        total_supply,
        cum_minted,
        cum_burned,
        cum_num_mints,
        cum_num_burns
    FROM query_4228949
)
SELECT
    date_format (dt, '%a %b %c, %Y') AS day_fmt,
    dt,
    token_name,
    token_address,
    minted / 1e18 AS minted,
    burned / 1e18 AS burned,
    -burned / 1e18 AS burned_neg,
    num_mints,
    num_burns,
    total_supply / 1e18 AS total_supply,
    cum_minted / 1e18 AS cum_minted,
    cum_burned / 1e18 AS cum_burned,
    -cum_burned / 1e18 AS cum_burned_neg,
    cum_num_mints,
    cum_num_burns
FROM K9TokenDailySupplyMintBurn
WHERE
    token_name = 'KNINE'
    AND dt >= CAST('2024-07-08' AS TIMESTAMP) -- KNINE token launch on 2024-07-08
ORDER BY dt, token_name;
