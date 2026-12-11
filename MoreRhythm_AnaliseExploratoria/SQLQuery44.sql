USE MoreRhythm;
GO

SELECT
    F.reference AS CodigoFamilia,
    F.name AS NomeFamilia,
    F.classification AS Classificacao,
    COUNT(P.reference) AS NumeroProdutos
FROM dbo.families AS F
LEFT JOIN dbo.products AS P
    ON P.family = F.reference
GROUP BY
    F.reference,
    F.name,
    F.classification
HAVING COUNT(P.reference) = 0
ORDER BY F.reference;