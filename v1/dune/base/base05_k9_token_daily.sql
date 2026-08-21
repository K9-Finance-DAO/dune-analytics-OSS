
/* ##########################################################################
#  K9 Finance Tokens:
#  K9 Tokens cross join the DaySequence to make sure we have a row for every token for every day
########################################################################## */

With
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
)
-- SELECT * FROM K9Tokens
,
DaySequence AS (
    SELECT
        cast(date_column as date) as dt
    FROM
        (VALUES
            SEQUENCE(
                DATE('2024-07-01'), -- KNINE token launch on Shibarium on 2024-07-08
                cast(date_trunc('day', current_timestamp) as date),
                INTERVAL '1' DAY
            )
        ) as t1(date_array)
    CROSS JOIN unnest(date_array) as t2(date_column)
)
-- SELECT * FROM DaySequence
SELECT
    date_format (ds.dt, '%a %b %c, %Y') AS day_fmt,
    ds.dt,
    kt.name AS token_name,
    kt.address AS token_address
FROM DaySequence ds
CROSS JOIN K9Tokens kt