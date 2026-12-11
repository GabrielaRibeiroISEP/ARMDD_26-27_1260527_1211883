USE MoreRhythm;
GO

SELECT
    COUNT(*) AS TotalLinhasCompra,
    SUM(CASE WHEN product IS NULL THEN 1 ELSE 0 END) AS ProdutoNulo,
    SUM(CASE WHEN quantity IS NULL THEN 1 ELSE 0 END) AS QuantidadeNula,
    SUM(CASE WHEN quantity <= 0 THEN 1 ELSE 0 END) AS QuantidadeNaoPositiva,
    SUM(CASE WHEN unit_price IS NULL THEN 1 ELSE 0 END) AS PrecoNulo,
    SUM(CASE WHEN unit_price < 0 THEN 1 ELSE 0 END) AS PrecoNegativo,
    SUM(CASE WHEN line_total IS NULL THEN 1 ELSE 0 END) AS TotalLinhaNulo,
    SUM(CASE WHEN line_total < 0 THEN 1 ELSE 0 END) AS TotalLinhaNegativo
FROM dbo.purchases_lines;