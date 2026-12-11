USE MoreRhythm;
GO

SELECT
    COUNT(*) AS TotalLinhas,
    SUM(CASE
        WHEN ABS(line_total - (quantity * unit_price)) <= 0.01
        THEN 1 ELSE 0
    END) AS LinhasComCalculoCorreto,
    SUM(CASE
        WHEN ABS(line_total - (quantity * unit_price)) > 0.01
        THEN 1 ELSE 0
    END) AS LinhasComDiferenca
FROM dbo.purchases_lines;