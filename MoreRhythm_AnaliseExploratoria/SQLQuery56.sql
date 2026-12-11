USE MoreRhythm;
GO

SELECT
    zone AS NomeZona,
    COUNT(*) AS Ocorrencias
FROM dbo.zones
GROUP BY zone
HAVING COUNT(*) > 1;