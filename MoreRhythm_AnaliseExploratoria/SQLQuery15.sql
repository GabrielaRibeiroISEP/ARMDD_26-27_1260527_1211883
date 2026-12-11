USE MoreRhythm;
GO

SELECT
    number,
    name,
    taxpayer_number,
    clity,
    zip_code,
    zone,
    type,
    segment
FROM dbo.customers
WHERE zone IS NULL;