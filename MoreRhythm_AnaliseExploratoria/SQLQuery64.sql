USE MoreRhythm;
GO

SELECT
    purchase_line_stamp,
    purchase_stamp,
    document_name,
    document_number,
    document_date,
    product,
    quantity,
    unit_price,
    line_total
FROM dbo.purchases_lines
WHERE product IS NULL
ORDER BY document_date, document_number;