USE MoreRhythm;
GO

SELECT
    MIN(invoice_date) AS DataMaisAntiga,
    MAX(invoice_date) AS DataMaisRecente,
    COUNT(*) AS TotalFaturas
FROM dbo.invoices;