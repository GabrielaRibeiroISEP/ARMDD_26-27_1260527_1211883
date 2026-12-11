USE MoreRhythm;
GO

SELECT
    P.reference AS Produto,
    P.designation AS Designacao,
    P.current_sell_price AS PrecoVendaAtual,
    P.vat_rate AS TaxaIVA,
    COUNT(IL.invoice_line_stamp_id) AS NumeroLinhasFatura,
    COUNT(DISTINCT IL.invoice_stamp_id) AS NumeroFaturas
FROM dbo.products AS P
LEFT JOIN dbo.invoices_lines AS IL
    ON IL.product = P.reference
WHERE
    P.current_sell_price IS NULL
    OR P.vat_rate IS NULL
GROUP BY
    P.reference,
    P.designation,
    P.current_sell_price,
    P.vat_rate
ORDER BY P.reference;