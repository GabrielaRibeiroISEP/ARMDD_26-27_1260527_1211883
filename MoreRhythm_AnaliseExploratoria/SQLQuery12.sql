USE MoreRhythm;
GO

SELECT
    I.invoice_stamp_id,
    I.products_total,
    SUM(IL.line_total) AS SomaLinhas,
    I.shipping_cost,
    I.total_for_vat,
    SUM(IL.line_vat) AS SomaIVA_Linhas,
    I.vat_value,
    I.final_total,
    I.total_for_vat + I.vat_value AS TotalCalculado
FROM dbo.invoices AS I
INNER JOIN dbo.invoices_lines AS IL
    ON I.invoice_stamp_id = IL.invoice_stamp_id
WHERE I.invoice_stamp_id IN (
    'ADM06013159092,572514309',
    'ADM06022859337,463265852'
)
GROUP BY
    I.invoice_stamp_id,
    I.products_total,
    I.shipping_cost,
    I.total_for_vat,
    I.vat_value,
    I.final_total
ORDER BY I.invoice_stamp_id;