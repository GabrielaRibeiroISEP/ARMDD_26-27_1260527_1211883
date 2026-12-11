USE MoreRhythm;
GO

SELECT
    F.reference AS CodigoFamilia,
    F.name AS NomeFamilia,
    COUNT(P.reference) AS NumeroProdutos
FROM dbo.families AS F
INNER JOIN dbo.products AS P
    ON P.family = F.reference
GROUP BY
    F.reference,
    F.name
ORDER BY F.reference;