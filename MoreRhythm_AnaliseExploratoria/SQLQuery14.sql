USE MoreRhythm;
GO

SELECT
    COUNT(*) AS TotalClientes,
    SUM(CASE WHEN name IS NULL THEN 1 ELSE 0 END) AS NomesNulos,
    SUM(CASE WHEN taxpayer_number IS NULL THEN 1 ELSE 0 END) AS NIFsNulos,
    SUM(CASE WHEN email IS NULL THEN 1 ELSE 0 END) AS EmailsNulos,
    SUM(CASE WHEN zone IS NULL THEN 1 ELSE 0 END) AS ZonasNulas
FROM dbo.customers;
