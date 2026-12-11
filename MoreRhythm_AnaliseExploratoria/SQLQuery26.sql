USE MoreRhythm;
GO

SELECT
    COUNT(*) AS TotalColaboradores,
    SUM(CASE WHEN name IS NULL THEN 1 ELSE 0 END) AS NomeNulo,
    SUM(CASE WHEN code IS NULL THEN 1 ELSE 0 END) AS CodigoNulo,
    SUM(CASE WHEN email IS NULL THEN 1 ELSE 0 END) AS EmailNulo,
    SUM(CASE WHEN departament IS NULL THEN 1 ELSE 0 END) AS DepartamentoNulo,
    SUM(CASE WHEN chief IS NULL THEN 1 ELSE 0 END) AS ChefeNulo
FROM dbo.employees;