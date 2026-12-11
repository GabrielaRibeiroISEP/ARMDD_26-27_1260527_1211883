USE MoreRhythm;
GO

SELECT
    MIN(current_sell_price) AS PrecoMinimo,
    MAX(current_sell_price) AS PrecoMaximo,
    AVG(current_sell_price) AS PrecoMedio,
    MIN(vat_rate) AS IVAMinimo,
    MAX(vat_rate) AS IVAMaximo,
    COUNT(DISTINCT vat_rate) AS TaxasIVADistintas
FROM dbo.products
WHERE current_sell_price IS NOT NULL;