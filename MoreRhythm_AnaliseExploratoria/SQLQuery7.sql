USE MoreRhythm;
GO

SELECT
    COUNT(*) AS TotalLinhas,
    SUM(CASE WHEN quantity IS NULL THEN 1 ELSE 0 END) AS QuantidadesNulas,
    SUM(CASE WHEN quantity <= 0 THEN 1 ELSE 0 END) AS QuantidadesNaoPositivas,
    SUM(CASE WHEN unit_price IS NULL THEN 1 ELSE 0 END) AS PrecosUnitariosNulos,
    SUM(CASE WHEN unit_price < 0 THEN 1 ELSE 0 END) AS PrecosUnitariosNegativos,
    SUM(CASE WHEN line_total IS NULL THEN 1 ELSE 0 END) AS TotaisLinhaNulos,
    SUM(CASE WHEN line_total < 0 THEN 1 ELSE 0 END) AS TotaisLinhaNegativos,
    SUM(CASE WHEN line_vat IS NULL THEN 1 ELSE 0 END) AS IVA_Nulo
FROM dbo.invoices_lines;