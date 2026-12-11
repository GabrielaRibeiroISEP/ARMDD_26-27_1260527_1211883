USE MoreRhythm;
GO

SELECT
    Z.code AS CodigoZona,
    Z.zone AS NomeZona,
    (SELECT COUNT(*) FROM dbo.customers C WHERE C.zone = Z.code) AS NumeroClientes,
    (SELECT COUNT(*) FROM dbo.suplliers S WHERE S.zone = Z.code) AS NumeroFornecedores,
    (SELECT COUNT(*) FROM dbo.purchases P WHERE P.zone = Z.code) AS NumeroCompras
FROM dbo.zones Z
WHERE NOT EXISTS (SELECT 1 FROM dbo.customers C WHERE C.zone = Z.code)
  AND NOT EXISTS (SELECT 1 FROM dbo.suplliers S WHERE S.zone = Z.code)
  AND NOT EXISTS (SELECT 1 FROM dbo.purchases P WHERE P.zone = Z.code)
ORDER BY Z.code;