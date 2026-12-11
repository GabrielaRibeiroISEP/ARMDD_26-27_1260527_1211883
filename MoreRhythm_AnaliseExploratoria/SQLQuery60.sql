USE MoreRhythm;
GO

SELECT
    MIN(document_date) AS PrimeiraCompra,
    MAX(document_date) AS UltimaCompra,
    MIN(payment_date) AS PrimeiroPagamento,
    MAX(payment_date) AS UltimoPagamento,
    SUM(CASE
        WHEN ABS(final_total - (products_total + vat_value)) > 0.01
        THEN 1 ELSE 0
    END) AS ComprasComDiferenca
FROM dbo.purchases;