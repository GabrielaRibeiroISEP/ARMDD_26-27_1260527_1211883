USE MoreRhythm;
GO

SELECT
    C.number AS Cliente,
    C.name AS Nome,
    C.zone AS CodigoZona
FROM dbo.customers AS C
LEFT JOIN dbo.zones AS Z
    ON C.zone = Z.code
WHERE
    C.zone IS NOT NULL
    AND Z.code IS NULL
ORDER BY C.number;