USE MoreRhythm;
GO

SELECT
    C.Code AS CodigoCategoria,
    C.Category AS NomeCategoria,
    COUNT(P.reference) AS NumeroProdutos
FROM dbo.categories AS C
LEFT JOIN dbo.products AS P
    ON P.category = C.Code
GROUP BY
    C.Code,
    C.Category
HAVING COUNT(P.reference) = 0
ORDER BY C.Code;