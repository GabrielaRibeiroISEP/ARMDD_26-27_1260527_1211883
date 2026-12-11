USE MoreRhythm;
GO

SELECT
    customer,
    COUNT(*) AS TotalFaturas,
    MIN(invoice_date) AS DataMaisAntiga,
    MAX(invoice_date) AS DataMaisRecente,
    SUM(final_total) AS TotalFaturado
FROM dbo.invoices
WHERE customer IN (10, 18)
GROUP BY customer
ORDER BY customer;