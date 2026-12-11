USE MoreRhythm;
GO

SELECT
    SM.stock_movement_stamp,
    SM.document_name,
    SM.document_number,
    SM.product
FROM dbo.stocks_movements AS SM
LEFT JOIN dbo.products AS P
    ON SM.product = P.reference
WHERE P.reference IS NULL;