USE MoreRhythm;
GO

SELECT
    COUNT(*) AS TotalCategorias,
    SUM(CASE WHEN Category IS NULL THEN 1 ELSE 0 END) AS CategoriaNula
FROM dbo.categories;