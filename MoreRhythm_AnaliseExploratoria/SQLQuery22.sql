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
WHERE number IN (5, 26, 8, 22)
ORDER BY number;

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
WHERE number IN (20, 24, 25)
ORDER BY number;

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
WHERE number IN (6, 8)
ORDER BY number;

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
WHERE number IN (10, 18)
ORDER BY number;