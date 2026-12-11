USE MoreRhythm;
GO

SELECT
    document_name AS TipoDocumento,
    COUNT(*) AS NumeroMovimentos,
    SUM(CASE WHEN quantity > 0 THEN 1 ELSE 0 END) AS QuantidadesPositivas,
    SUM(CASE WHEN quantity < 0 THEN 1 ELSE 0 END) AS QuantidadesNegativas,
    SUM(CASE WHEN quantity = 0 THEN 1 ELSE 0 END) AS QuantidadesZero
FROM dbo.stocks_movements
GROUP BY document_name
ORDER BY document_name;