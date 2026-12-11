USE MoreRhythm;
GO

SELECT
    COUNT(*) AS TotalMovimentos,
    SUM(CASE WHEN product IS NULL THEN 1 ELSE 0 END) AS ProdutoNulo,
    SUM(CASE WHEN quantity IS NULL THEN 1 ELSE 0 END) AS QuantidadeNula,
    SUM(CASE WHEN quantity <= 0 THEN 1 ELSE 0 END) AS QuantidadeNaoPositiva,
    SUM(CASE WHEN unit_price IS NULL THEN 1 ELSE 0 END) AS PrecoNulo,
    SUM(CASE WHEN unit_price < 0 THEN 1 ELSE 0 END) AS PrecoNegativo,
    SUM(CASE WHEN total_value IS NULL THEN 1 ELSE 0 END) AS ValorTotalNulo,
    SUM(CASE WHEN total_value < 0 THEN 1 ELSE 0 END) AS ValorTotalNegativo,
    SUM(CASE WHEN vat_value IS NULL THEN 1 ELSE 0 END) AS IVANulo,
    SUM(CASE WHEN vat_value < 0 THEN 1 ELSE 0 END) AS IVANegativo
FROM dbo.stocks_movements;