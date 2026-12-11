USE MoreRhythm;
GO

SELECT
    IL.invoice_line_stamp_id,
    IL.invoice_stamp_id,
    I.invoice_date,
    IL.product,
    P.designation,
    IL.quantity,
    IL.unit_price,
    IL.line_total,
    IL.line_vat
FROM dbo.invoices_lines AS IL
INNER JOIN dbo.invoices AS I
    ON IL.invoice_stamp_id = I.invoice_stamp_id
LEFT JOIN dbo.products AS P
    ON IL.product = P.reference
WHERE
    IL.quantity <= 0
    OR IL.unit_price < 0
ORDER BY
    I.invoice_date,
    IL.invoice_stamp_id;