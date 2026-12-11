USE MoreRhythm;
GO

SELECT
    COUNT(*) AS TotalCompras,
    SUM(CASE WHEN document_name IS NULL THEN 1 ELSE 0 END) AS NomeDocumentoNulo,
    SUM(CASE WHEN document_number IS NULL THEN 1 ELSE 0 END) AS NumeroDocumentoNulo,
    SUM(CASE WHEN supplier IS NULL THEN 1 ELSE 0 END) AS FornecedorNulo,
    SUM(CASE WHEN employee IS NULL THEN 1 ELSE 0 END) AS FuncionarioNulo,
    SUM(CASE WHEN products_total IS NULL THEN 1 ELSE 0 END) AS TotalProdutosNulo,
    SUM(CASE WHEN vat_value IS NULL THEN 1 ELSE 0 END) AS ValorIVANulo
FROM dbo.purchases;