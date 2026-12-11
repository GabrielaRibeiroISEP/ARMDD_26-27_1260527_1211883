USE MoreRhythm;
GO

SELECT
    taxpayer_number AS NIF,
    COUNT(*) AS NumeroClientes,
    STRING_AGG(CAST(number AS VARCHAR(20)), ', ') AS Clientes
FROM dbo.customers
WHERE
    NULLIF(LTRIM(RTRIM(taxpayer_number)), '') IS NOT NULL
    AND taxpayer_number NOT IN ('000000000', '0', '00')
GROUP BY taxpayer_number
HAVING COUNT(*) > 1
ORDER BY NumeroClientes DESC;