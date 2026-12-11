USE MoreRhythm;
GO

SELECT
    taxpayer_number,
    COUNT(*) AS TotalOcorrencias
FROM dbo.customers
WHERE
    NULLIF(LTRIM(RTRIM(taxpayer_number)), '') IS NOT NULL
    AND LTRIM(RTRIM(taxpayer_number)) <> '000000000'
GROUP BY
    taxpayer_number
HAVING COUNT(*) > 1
ORDER BY
    TotalOcorrencias DESC;