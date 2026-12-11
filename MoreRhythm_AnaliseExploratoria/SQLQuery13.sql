USE MoreRhythm;
GO

SELECT
    currency,
    COUNT(*) AS TotalFaturas,
    MIN(invoice_date) AS DataMaisAntiga,
    MAX(invoice_date) AS DataMaisRecente
FROM dbo.invoices
GROUP BY currency
ORDER BY currency;