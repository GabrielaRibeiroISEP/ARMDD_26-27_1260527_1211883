USE MoreRhythm;
GO

SELECT
    MIN(I.invoice_date) AS DataMaisAntiga,
    MAX(I.invoice_date) AS DataMaisRecente,
    COUNT(IL.invoice_line_stamp_id) AS TotalLinhasFatura,
    COUNT(DISTINCT IL.invoice_stamp_id) AS TotalFaturasComLinhas
FROM dbo.invoices_lines AS IL
INNER JOIN dbo.invoices AS I
    ON IL.invoice_stamp_id = I.invoice_stamp_id;