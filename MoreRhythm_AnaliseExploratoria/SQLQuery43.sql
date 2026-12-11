USE MoreRhythm;
GO

SELECT
    name AS NomeFamilia,
    classification AS Classificacao,
    COUNT(*) AS Ocorrencias
FROM dbo.families
GROUP BY
    name,
    classification
HAVING COUNT(*) > 1;