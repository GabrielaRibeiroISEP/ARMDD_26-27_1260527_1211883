USE MoreRhythm;
GO

SELECT
    COUNT(*) AS TotalMovimentos,
    SUM(CASE
        WHEN ABS(total_value - ABS(quantity * unit_price)) <= 0.01
        THEN 1 ELSE 0
    END) AS CorrespondemAoValorAbsoluto,
    SUM(CASE
        WHEN ABS(total_value - ABS(quantity * unit_price)) > 0.01
        THEN 1 ELSE 0
    END) AS ComOutrasDiferencas
FROM dbo.stocks_movements;