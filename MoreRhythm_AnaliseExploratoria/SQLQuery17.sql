USE MoreRhythm;
GO

SELECT
    number,
    name,
    taxpayer_number,
    phone,
    mobile,
    contact,
    email,
    address,
    clity,
    zip_code,
    zone,
    type,
    seller,
    segment,
    create_date,
    last_update_date
FROM dbo.customers
WHERE LTRIM(RTRIM(taxpayer_number)) = '502323434'
ORDER BY number;