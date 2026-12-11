USE MoreRhythm;
GO

SELECT
    IL.invoice_stamp_id AS Fatura,
    I.invoice_date AS DataFatura,
    IL.quantity AS Quantidade,
    IL.unit_price AS PrecoFaturado,
    IL.line_total AS TotalLinha,
    P.current_sell_price / 1000000.0 AS PrecoAtualConvertido
FROM dbo.invoices_lines AS IL
INNER JOIN dbo.invoices AS I
    ON I.invoice_stamp_id = IL.invoice_stamp_id
INNER JOIN dbo.products AS P
    ON P.reference = IL.product
WHERE P.reference = 'B004'
ORDER BY I.invoice_date, IL.invoice_stamp_id;