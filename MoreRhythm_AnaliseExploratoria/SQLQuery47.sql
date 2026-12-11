USE MoreRhythm;
GO

SELECT
    Category AS NomeCategoria,
    COUNT(*) AS Ocorrencias
FROM dbo.categories
GROUP BY Category
HAVING COUNT(*) > 1;