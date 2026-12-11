USE MoreRhythm;
GO

SELECT
    reference,
    designation,
    family,
    category,
    supplyer,
    current_sell_price,
    vat_rate,
    classification
FROM dbo.products
WHERE
    designation IS NULL
    OR family IS NULL
    OR category IS NULL
    OR supplyer IS NULL
    OR current_sell_price IS NULL
    OR vat_rate IS NULL
ORDER BY reference;