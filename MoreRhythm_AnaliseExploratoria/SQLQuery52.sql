USE MoreRhythm;
GO

SELECT
    number AS NumeroFornecedor,
    name AS NomeFornecedor,
    type AS Tipo,
    city AS Cidade,
    zone AS Zona
FROM dbo.suplliers
WHERE zone IS NULL;