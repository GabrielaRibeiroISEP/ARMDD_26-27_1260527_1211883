USE MoreRhythm;
GO

SELECT
    I.invoice_stamp_id,
    I.invoice_date,
    I.products_total,
    IL.invoice_line_stamp_id,
    IL.product,
    P.designation,
    IL.quantity,
    IL.unit_price,
    IL.line_total,
    IL.line_vat,
    IL.quantity * IL.unit_price AS TotalCalculado
FROM dbo.invoices AS I
INNER JOIN dbo.invoices_lines AS IL
    ON I.invoice_stamp_id = IL.invoice_stamp_id
LEFT JOIN dbo.products AS P
    ON IL.product = P.reference
WHERE I.invoice_stamp_id IN (
    'ADM06013159092,572514309',
    'ADM06022859337,463265852'
)
ORDER BY
    I.invoice_stamp_id,
    IL.invoice_line_stamp_id;