USE MoreRhythm;
GO

SELECT
    I.invoice_stamp_id,
    I.invoice_date,
    I.currency,
    I.products_total,
    I.shipping_cost,
    I.total_for_vat,
    I.vat_value,
    I.final_total,
    COUNT(IL.invoice_line_stamp_id) AS TotalLinhas,
    SUM(IL.quantity * IL.unit_price) AS SomaQuantidadePreco,
    SUM(IL.line_total) AS SomaTotaisLinhas,
    SUM(IL.line_vat) AS SomaIVA
FROM dbo.invoices AS I
INNER JOIN dbo.invoices_lines AS IL
    ON I.invoice_stamp_id = IL.invoice_stamp_id
WHERE I.invoice_stamp_id IN (
    'ADM06013159092,572514309',
    'ADM06013159093,354502931',
    'ADM06022868091,750385884',
    'ADM06033159385,916951128'
)
GROUP BY
    I.invoice_stamp_id,
    I.invoice_date,
    I.currency,
    I.products_total,
    I.shipping_cost,
    I.total_for_vat,
    I.vat_value,
    I.final_total
ORDER BY I.invoice_stamp_id;