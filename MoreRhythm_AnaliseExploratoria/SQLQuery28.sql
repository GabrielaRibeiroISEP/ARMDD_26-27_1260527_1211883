USE MoreRhythm;
GO

SELECT
    'Codigo' AS Tipo,
    code AS Valor,
    COUNT(*) AS Ocorrencias
FROM dbo.employees
GROUP BY code
HAVING COUNT(*) > 1

UNION ALL

SELECT
    'Email' AS Tipo,
    email AS Valor,
    COUNT(*) AS Ocorrencias
FROM dbo.employees
GROUP BY email
HAVING COUNT(*) > 1;