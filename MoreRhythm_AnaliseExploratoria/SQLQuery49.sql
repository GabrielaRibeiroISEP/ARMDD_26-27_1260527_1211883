USE MoreRhythm;
GO

SELECT
    reference AS CodigoProduto,
    designation AS Designacao,
    family AS Familia,
    category AS Categoria,
    current_sell_price AS PrecoVenda
FROM dbo.products
WHERE category IS NULL
ORDER BY reference;