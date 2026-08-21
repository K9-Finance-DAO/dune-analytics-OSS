/* -----------------------------------------------------------------------
BONE Token Analysis:
ShibaSwap BONE Token Holders & Shibarium BONE Bidge Users
----------------------------------------------------------------------- */

/*
Important Addresses:

BONE:                             0x9813037ee2218799597d83d4a5b6f3b6778218d9
SHIBARIUM_BONE_BRIDGE:            0x885fcE983b6a01633f764325B8c3c5D31032C995
SHIBARIUM_ERC20_BRIDGE:           0x08C4b60fda8aA6239b7de7d165BCF6F1686Cad82
SHIBARIUM_BRIDGE_ERC20_PREDICATE: 0x6Aca26bFCE7675FF71C734BF26C8c0aC4039A4Fa
 */
WITH
  DatesNumbered AS (
    SELECT
      dt,
      DATE_TRUNC('day', dt) AS day,
      DATE_TRUNC('week', dt) AS week,
      DATE_TRUNC('month', dt) AS month,
      DATE_TRUNC('year', dt) AS year,
      CAST(date_format (dt, '%j') AS INT) AS day_num,
      -- date_format(dt, '%w') AS day_of_week_num,
      -- date_format(dt, '%U') AS week_num,
      CAST(date_format (dt, '%m') AS INT) AS month_num,
      CAST(date_format (dt, '%Y') AS INT) AS year_num,
      date_format (dt, '%a %b %c, %Y') AS day_fmt,
      -- date_format(dt, '%Y-W%U') AS week_fmt,
      date_format (dt, '%M, %Y') AS month_fmt,
      date_format (dt, '%Y') AS year_fmt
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
,
  Dates AS (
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
  -- Get a list of all addresses BONE balance on DATE
,
  Prices AS (
    select
      blockchain,
      decimals,
      symbol,
      contract_address,
      price,
      minute
    from
      prices.usd_latest
    where
      blockchain = 'ethereum'
      and contract_address in (
        0x9813037ee2218799597d83d4a5b6f3b6778218d9
        -- ,0x853d955acef822db058eb8505911ed77f175b99e
        -- ,0xd5d86fc8d5c0ea1ac1ac5dfab6e529c9967a45e9
      )
    order by
      minute desc
    limit
      5
  )
  -- SELECT * FROM Prices
  -- tokens_ethereum.balances:
  -- blockchain
  -- varchar(8)
  -- block_number
  -- bigint
  -- block_time
  -- timestamp(3) with time zone
  -- address
  -- varbinary
  -- token_address
  -- varbinary
  -- token_standard
  -- varchar
  -- balance_raw
  -- uint256
  -- balance
  -- double
  -- token_symbol
  -- varchar
  -- token_id
  -- uint256
  -- collection_name
  -- varchar
,
  BoneHolders AS (
    SELECT
      b.address,
      b.block_time,
      b.balance_raw,
      b.balance,
      p.symbol,
      p.price,
      p.price * b.balance as balance_usd,
      ROW_NUMBER() OVER (PARTITION BY b.address ORDER BY b.block_time DESC) as rn
    FROM
      tokens_ethereum.balances b
      LEFT JOIN Prices p ON b.token_address = p.contract_address
    WHERE
      b.token_address = 0x9813037ee2218799597d83d4a5b6f3b6778218d9
      AND p.blockchain = 'ethereum'
      AND b.block_time > CAST('2024-01-01' AS TIMESTAMP)
  )
SELECT
  address,
  balance_usd,
  block_time as last_balance_change,
--   balance_raw,
  balance,
  symbol,
  price
FROM
  BoneHolders
WHERE
  rn = 1
ORDER BY
  balance_usd DESC
LIMIT 1000