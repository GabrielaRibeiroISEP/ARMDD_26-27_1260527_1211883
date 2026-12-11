USE MoreRhythm;
GO

SELECT
    COUNT(*) AS TotalProdutos,
    SUM(CASE WHEN designation IS NULL THEN 1 ELSE 0 END) AS DesignacaoNula,
    SUM(CASE WHEN family IS NULL THEN 1 ELSE 0 END) AS FamiliaNula,
    SUM(CASE WHEN category IS NULL THEN 1 ELSE 0 END) AS CategoriaNula,
    SUM(CASE WHEN supplyer IS NULL THEN 1 ELSE 0 END) AS FornecedorNulo,
    SUM(CASE WHEN current_sell_price IS NULL THEN 1 ELSE 0 END) AS PrecoVendaNulo,
    SUM(CASE WHEN vat_rate IS NULL THEN 1 ELSE 0 END) AS TaxaIVANula
FROM dbo.products;