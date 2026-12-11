USE MoreRhythm;
GO

SELECT
    COUNT(*) AS TotalCompras,
    SUM(CASE WHEN products_total < 0 THEN 1 ELSE 0 END) AS TotalProdutosNegativo,
    SUM(CASE WHEN vat_value < 0 THEN 1 ELSE 0 END) AS IVANegativo,
    SUM(CASE WHEN final_total < 0 THEN 1 ELSE 0 END) AS TotalFinalNegativo,
    SUM(CASE WHEN document_date IS NULL THEN 1 ELSE 0 END) AS DataDocumentoNula,
    SUM(CASE WHEN payment_date IS NULL THEN 1 ELSE 0 END) AS DataPagamentoNula
FROM dbo.purchases;