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