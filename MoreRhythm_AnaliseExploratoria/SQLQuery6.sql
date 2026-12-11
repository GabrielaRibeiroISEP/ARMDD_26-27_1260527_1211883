USE MoreRhythm;
GO

SELECT
    COUNT(*) AS TotalLinhas,
    SUM(CASE
        WHEN I.invoice_stamp_id IS NULL THEN 1
        ELSE 0
    END) AS LinhasSemFatura,
    SUM(CASE
        WHEN P.reference IS NULL THEN 1
        ELSE 0
    END) AS LinhasSemProduto
FROM dbo.invoices_lines AS IL
LEFT JOIN dbo.invoices AS I
    ON IL.invoice_stamp_id = I.invoice_stamp_id
LEFT JOIN dbo.products AS P
    ON IL.product = P.reference;