USE MoreRhythm;
GO

SELECT
    S.number AS NumeroFornecedor,
    S.name AS NomeFornecedor,
    S.zone AS CodigoZona
FROM dbo.suplliers AS S
LEFT JOIN dbo.zones AS Z
    ON S.zone = Z.code
WHERE S.zone IS NOT NULL
  AND Z.code IS NULL;