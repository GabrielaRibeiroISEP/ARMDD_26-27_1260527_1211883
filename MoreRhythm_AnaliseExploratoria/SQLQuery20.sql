USE MoreRhythm;
GO

SELECT
    UPPER(LTRIM(RTRIM(name))) AS NomeNormalizado,
    COUNT(*) AS TotalOcorrencias,
    STRING_AGG(CAST(number AS VARCHAR(20)), ', ') AS NumerosClientes
FROM dbo.customers
WHERE
    NULLIF(LTRIM(RTRIM(name)), '') IS NOT NULL
GROUP BY
    UPPER(LTRIM(RTRIM(name)))
HAVING COUNT(*) > 1
ORDER BY TotalOcorrencias DESC;