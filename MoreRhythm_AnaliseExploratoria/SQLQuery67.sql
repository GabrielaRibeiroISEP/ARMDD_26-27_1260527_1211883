USE MoreRhythm;
GO

SELECT
    P.purchase_stamp,
    P.document_number,
    P.supplier,
    P.employee
FROM dbo.purchases AS P
LEFT JOIN dbo.suplliers AS S
    ON P.supplier = S.number
LEFT JOIN dbo.employees AS E
    ON P.employee = E.number
WHERE S.number IS NULL
   OR E.number IS NULL;