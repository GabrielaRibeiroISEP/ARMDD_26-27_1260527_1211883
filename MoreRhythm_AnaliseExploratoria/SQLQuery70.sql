USE MoreRhythm;
GO

SELECT
    COUNT(*) AS TotalMovimentos,
    SUM(CASE
        WHEN ABS(total_value - (quantity * unit_price)) <= 0.01
        THEN 1 ELSE 0
    END) AS MovimentosComCalculoCorreto,
    SUM(CASE
        WHEN ABS(total_value - (quantity * unit_price)) > 0.01
        THEN 1 ELSE 0
    END) AS MovimentosComDiferenca
FROM dbo.stocks_movements;