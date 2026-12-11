USE MoreRhythm;
GO

SELECT
    I.invoice_stamp_id,
    I.invoice_date,
    I.products_total,
    SUM(IL.line_total) AS SomaLinhas,
    I.products_total - SUM(IL.line_total) AS Diferenca,
    COUNT(IL.invoice_line_stamp_id) AS TotalLinhas
FROM dbo.invoices AS I
INNER JOIN dbo.invoices_lines AS IL
    ON I.invoice_stamp_id = IL.invoice_stamp_id
GROUP BY
    I.invoice_stamp_id,
    I.invoice_date,
    I.products_total
HAVING
    ABS(I.products_total - SUM(IL.line_total)) > 0.01
ORDER BY I.invoice_date;