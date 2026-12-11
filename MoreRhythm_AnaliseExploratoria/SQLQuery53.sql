USE MoreRhythm;
GO

SELECT
    name AS NomeFornecedor,
    COUNT(*) AS Ocorrencias
FROM dbo.suplliers
GROUP BY name
HAVING COUNT(*) > 1;