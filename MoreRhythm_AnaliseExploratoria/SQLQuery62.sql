USE MoreRhythm;
GO

SELECT
    COUNT(*) AS TotalCompras,
    SUM(CASE
        WHEN ABS(final_total - (products_total - vat_value)) <= 0.01
        THEN 1 ELSE 0
    END) AS ComprasQueConfirmamPadrao,
    SUM(CASE
        WHEN ABS(final_total - (products_total - vat_value)) > 0.01
        THEN 1 ELSE 0
    END) AS ComprasComOutrasDiferencas
FROM dbo.purchases;