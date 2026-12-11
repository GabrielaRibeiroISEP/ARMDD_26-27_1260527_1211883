USE MoreRhythm;
GO

SELECT
    P.reference AS Produto,
    P.designation AS Designacao,
    P.current_sell_price / 1000000.0 AS PrecoAtualConvertido,
    MAX(ABS(IL.unit_price)) AS MaiorPrecoFaturado,
    CASE
        WHEN P.current_sell_price / 1000000.0 = MAX(ABS(IL.unit_price))
            THEN 'Coincide'
        ELSE 'Diferente'
    END AS Resultado
FROM dbo.products AS P
INNER JOIN dbo.invoices_lines AS IL
    ON IL.product = P.reference
WHERE P.current_sell_price IS NOT NULL
GROUP BY
    P.reference,
    P.designation,
    P.current_sell_price
ORDER BY P.reference;