USE MoreRhythm;
GO

SELECT
    P.document_number AS NumeroDocumento,
    P.document_date AS DataCompra,
    P.products_total AS TotalProdutosCabecalho,
    P.final_total AS TotalFinalCabecalho,
    SUM(PL.line_total) AS SomaTotaisLinhas,
    SUM(CASE WHEN PL.product IS NULL
        THEN PL.line_total ELSE 0 END) AS TotalLinhasSemProduto
FROM dbo.purchases AS P
INNER JOIN dbo.purchases_lines AS PL
    ON P.purchase_stamp = PL.purchase_stamp
GROUP BY
    P.document_number,
    P.document_date,
    P.products_total,
    P.final_total
ORDER BY P.document_date, P.document_number;