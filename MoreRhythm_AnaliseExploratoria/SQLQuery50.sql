USE MoreRhythm;
GO

SELECT
    P.reference AS CodigoProduto,
    P.designation AS Designacao,
    P.category AS CodigoCategoria
FROM dbo.products AS P
LEFT JOIN dbo.categories AS C
    ON P.category = C.Code
WHERE P.category IS NOT NULL
  AND C.Code IS NULL;