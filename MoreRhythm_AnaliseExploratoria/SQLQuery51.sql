USE MoreRhythm;
GO

SELECT
    COUNT(*) AS TotalFornecedores,
    SUM(CASE WHEN name IS NULL THEN 1 ELSE 0 END) AS NomeNulo,
    SUM(CASE WHEN type IS NULL THEN 1 ELSE 0 END) AS TipoNulo,
    SUM(CASE WHEN email IS NULL THEN 1 ELSE 0 END) AS EmailNulo,
    SUM(CASE WHEN zone IS NULL THEN 1 ELSE 0 END) AS ZonaNula
FROM dbo.suplliers;