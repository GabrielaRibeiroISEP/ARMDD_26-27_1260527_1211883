USE MoreRhythm;
GO

SELECT
    P.reference AS Produto,
    P.designation AS Designacao,
    P.current_sell_price AS PrecoAtual,
    MIN(IL.unit_price) AS PrecoMinimoFaturado,
    MAX(IL.unit_price) AS PrecoMaximoFaturado,
    COUNT(IL.invoice_line_stamp_id) AS NumeroLinhasFaturadas
FROM dbo.products AS P
LEFT JOIN dbo.invoices_lines AS IL
    ON IL.product = P.reference
WHERE P.current_sell_price IS NOT NULL
GROUP BY
    P.reference,
    P.designation,
    P.current_sell_price
ORDER BY P.reference;