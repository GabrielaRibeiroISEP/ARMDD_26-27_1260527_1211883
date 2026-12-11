USE MoreRhythm;
GO

SELECT
    P.reference AS Produto,
    P.designation AS Designacao,
    COUNT(IL.invoice_line_stamp_id) AS NumeroLinhasFatura,
    COUNT(DISTINCT IL.invoice_stamp_id) AS NumeroFaturas,
    SUM(IL.line_total) AS TotalVendido
FROM dbo.products AS P
LEFT JOIN dbo.invoices_lines AS IL
    ON IL.product = P.reference
WHERE P.reference IN ('CORSR', 'Z001')
GROUP BY
    P.reference,
    P.designation
ORDER BY P.reference;