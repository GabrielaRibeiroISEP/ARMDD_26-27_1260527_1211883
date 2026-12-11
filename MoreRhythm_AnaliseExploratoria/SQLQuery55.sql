USE MoreRhythm;
GO

SELECT
    COUNT(*) AS TotalZonas,
    SUM(CASE WHEN zone IS NULL THEN 1 ELSE 0 END) AS NomeZonaNulo
FROM dbo.zones;