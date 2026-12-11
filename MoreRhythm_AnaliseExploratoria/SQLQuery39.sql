USE MoreRhythm;
GO

SELECT
    P.reference AS Produto,
    P.designation AS Designacao,
    P.supplyer AS CodigoFornecedor
FROM dbo.products AS P
LEFT JOIN dbo.suplliers AS S
    ON P.supplyer = S.number
WHERE
    P.supplyer IS NOT NULL
    AND S.number IS NULL
ORDER BY P.reference;