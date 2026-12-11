USE MoreRhythm;
GO

SELECT
    C.number AS Cliente,
    C.name AS Nome,
    COUNT(I.invoice_stamp_id) AS NumeroFaturas,
    MIN(I.invoice_date) AS PrimeiraFatura,
    MAX(I.invoice_date) AS UltimaFatura,
    COALESCE(SUM(I.final_total), 0) AS TotalFaturado
FROM dbo.customers AS C
LEFT JOIN dbo.invoices AS I
    ON I.customer = C.number
WHERE C.number IN (5, 26, 8, 22)
GROUP BY
    C.number,
    C.name
ORDER BY C.number;