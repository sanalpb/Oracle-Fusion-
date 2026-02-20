-- =============================================================================
-- Query: Subscription Lines Expiring in the Next 30 Days
-- Module: Oracle Fusion Subscription Management (OKS / OSS)
-- Description: Returns all active subscription lines whose end date falls
--              within the next 30 days from the current system date.
-- =============================================================================

-- -------------------------------------------------------------------------
-- Option 1: Oracle Service Contracts (OKS) – classic Fusion schema
--           Tables: OKC_K_HEADERS_ALL_B, OKC_K_LINES_B, OKS_K_LINES_B
-- -------------------------------------------------------------------------
SELECT
    hdr.CONTRACT_NUMBER                             AS contract_number,
    hdr.CONTRACT_NUMBER_MODIFIER                    AS contract_modifier,
    hdr.SHORT_DESCRIPTION                           AS contract_description,
    hdr.STS_CODE                                    AS contract_status,
    lin.ID                                          AS line_id,
    lin.LINE_NUMBER                                 AS line_number,
    lin.DISPLAY_SEQUENCE                            AS display_sequence,
    lin.STS_CODE                                    AS line_status,
    lin.LSE_ID                                      AS line_style_id,
    lin.START_DATE                                  AS line_start_date,
    lin.END_DATE                                    AS line_end_date,
    TRUNC(lin.END_DATE) - TRUNC(SYSDATE)            AS days_until_expiry,
    oks_lin.PRICE_NEGOTIATED                        AS negotiated_amount,
    oks_lin.CURRENCY_CODE                           AS currency,
    party.NAME                                      AS customer_name,
    cust_acct.ACCOUNT_NUMBER                        AS account_number
FROM
    OKC_K_HEADERS_ALL_B   hdr
    JOIN OKC_K_LINES_B        lin      ON lin.DNZ_CHR_ID  = hdr.ID
    JOIN OKS_K_LINES_B        oks_lin  ON oks_lin.CLE_ID  = lin.ID
    LEFT JOIN OKC_K_PARTY_ROLES_B kpr  ON kpr.CHR_ID      = hdr.ID
                                      AND kpr.RLE_CODE    = 'CUSTOMER'
    LEFT JOIN HZ_CUST_ACCOUNTS    cust_acct
                                       ON cust_acct.CUST_ACCOUNT_ID = kpr.OBJECT1_ID1
    LEFT JOIN HZ_PARTIES          party
                                       ON party.PARTY_ID  = cust_acct.PARTY_ID
WHERE
    -- Only active contracts and lines
    hdr.STS_CODE  IN ('ACTIVE', 'SIGNED')
    AND lin.STS_CODE IN ('ACTIVE', 'SIGNED')
    -- Expiry window: today through the next 30 days
    AND TRUNC(lin.END_DATE) >= TRUNC(SYSDATE)
    AND TRUNC(lin.END_DATE) <= TRUNC(SYSDATE) + 30
    -- Exclude cancelled / terminated lines
    AND lin.DATE_CANCELLED IS NULL
ORDER BY
    lin.END_DATE ASC,
    hdr.CONTRACT_NUMBER,
    lin.LINE_NUMBER;


-- -------------------------------------------------------------------------
-- Option 2: Oracle Fusion Subscription Management Cloud (OSS)
--           Tables: OSS_SUBSCRIPTIONS_B, OSS_SUBSCRIPTION_PRODUCTS_B
--           Use this if your environment uses the newer OSS schema.
-- -------------------------------------------------------------------------
/*
SELECT
    sub.SUBSCRIPTION_NUMBER                         AS subscription_number,
    sub.STATUS_CODE                                 AS subscription_status,
    sub.CUSTOMER_ACCOUNT_ID                         AS customer_account_id,
    prod.SUBSCRIPTION_PRODUCT_ID                    AS subscription_line_id,
    prod.PRODUCT_NAME                               AS product_name,
    prod.STATUS_CODE                                AS line_status,
    prod.START_DATE                                 AS line_start_date,
    prod.END_DATE                                   AS line_end_date,
    TRUNC(prod.END_DATE) - TRUNC(SYSDATE)           AS days_until_expiry,
    prod.QUANTITY                                   AS quantity,
    prod.UOM_CODE                                   AS unit_of_measure,
    prod.UNIT_PRICE                                 AS unit_price,
    prod.CURRENCY_CODE                              AS currency,
    party.NAME                                      AS customer_name,
    cust.ACCOUNT_NUMBER                             AS account_number
FROM
    OSS_SUBSCRIPTIONS_B          sub
    JOIN OSS_SUBSCRIPTION_PRODUCTS_B  prod
                                   ON prod.SUBSCRIPTION_ID = sub.SUBSCRIPTION_ID
    LEFT JOIN HZ_CUST_ACCOUNTS    cust
                                   ON cust.CUST_ACCOUNT_ID = sub.CUSTOMER_ACCOUNT_ID
    LEFT JOIN HZ_PARTIES          party
                                   ON party.PARTY_ID       = cust.PARTY_ID
WHERE
    sub.STATUS_CODE  = 'ACTIVE'
    AND prod.STATUS_CODE = 'ACTIVE'
    AND TRUNC(prod.END_DATE) >= TRUNC(SYSDATE)
    AND TRUNC(prod.END_DATE) <= TRUNC(SYSDATE) + 30
ORDER BY
    prod.END_DATE ASC,
    sub.SUBSCRIPTION_NUMBER;
*/


-- -------------------------------------------------------------------------
-- Option 3: Header-level expiry (OKS) – if line-level dates are not set
--           and expiry is driven by the contract header END_DATE.
-- -------------------------------------------------------------------------
/*
SELECT
    hdr.CONTRACT_NUMBER                             AS contract_number,
    hdr.CONTRACT_NUMBER_MODIFIER                    AS contract_modifier,
    hdr.SHORT_DESCRIPTION                           AS contract_description,
    hdr.STS_CODE                                    AS contract_status,
    hdr.START_DATE                                  AS contract_start_date,
    hdr.END_DATE                                    AS contract_end_date,
    TRUNC(hdr.END_DATE) - TRUNC(SYSDATE)            AS days_until_expiry,
    lin.LINE_NUMBER                                 AS line_number,
    lin.STS_CODE                                    AS line_status,
    oks_lin.PRICE_NEGOTIATED                        AS negotiated_amount,
    oks_lin.CURRENCY_CODE                           AS currency,
    party.NAME                                      AS customer_name,
    cust_acct.ACCOUNT_NUMBER                        AS account_number
FROM
    OKC_K_HEADERS_ALL_B   hdr
    JOIN OKC_K_LINES_B        lin      ON lin.DNZ_CHR_ID  = hdr.ID
    JOIN OKS_K_LINES_B        oks_lin  ON oks_lin.CLE_ID  = lin.ID
    LEFT JOIN OKC_K_PARTY_ROLES_B kpr  ON kpr.CHR_ID      = hdr.ID
                                      AND kpr.RLE_CODE    = 'CUSTOMER'
    LEFT JOIN HZ_CUST_ACCOUNTS    cust_acct
                                       ON cust_acct.CUST_ACCOUNT_ID = kpr.OBJECT1_ID1
    LEFT JOIN HZ_PARTIES          party
                                       ON party.PARTY_ID  = cust_acct.PARTY_ID
WHERE
    hdr.STS_CODE  IN ('ACTIVE', 'SIGNED')
    AND lin.STS_CODE IN ('ACTIVE', 'SIGNED')
    AND TRUNC(hdr.END_DATE) >= TRUNC(SYSDATE)
    AND TRUNC(hdr.END_DATE) <= TRUNC(SYSDATE) + 30
    AND lin.DATE_CANCELLED IS NULL
ORDER BY
    hdr.END_DATE ASC,
    hdr.CONTRACT_NUMBER,
    lin.LINE_NUMBER;
*/
