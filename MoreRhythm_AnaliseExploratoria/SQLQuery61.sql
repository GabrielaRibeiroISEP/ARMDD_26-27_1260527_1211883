USE MoreRhythm;
GO

SELECT
    purchase_stamp,
    document_name,
    document_number,
    document_date,
    products_total,
    vat_value,
    final_total,
    final_total - (products_total + vat_value) AS Diferenca
FROM dbo.purchases
ORDER BY document_date, document_number;