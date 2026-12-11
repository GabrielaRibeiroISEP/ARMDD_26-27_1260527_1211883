USE MoreRhythm;
GO

SELECT
    P.reference AS Produto,
    P.designation AS Designacao,
    P.family AS CodigoFamilia,
    F.name AS NomeFamilia,
    P.category AS CodigoCategoria,
    C.Category AS NomeCategoria
FROM dbo.products AS P
LEFT JOIN dbo.families AS F
    ON P.family = F.reference
LEFT JOIN dbo.categories AS C
    ON P.category = C.Code
WHERE
    (P.family IS NOT NULL AND F.reference IS NULL)
    OR
    (P.category IS NOT NULL AND C.Code IS NULL)
ORDER BY P.reference;