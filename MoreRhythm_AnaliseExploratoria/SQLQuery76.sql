SELECT
    MIN(invoice_date) AS DataMaisAntiga,
    MAX(invoice_date) AS DataMaisRecente
FROM dbo.invoices;