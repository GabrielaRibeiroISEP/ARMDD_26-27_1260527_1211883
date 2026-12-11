USE MoreRhythm;
GO

SELECT
    COUNT(*) AS TotalMovimentos,
    SUM(CASE
        WHEN last_update_date < create_date
        THEN 1 ELSE 0
    END) AS AtualizacoesAntesDaCriacao
FROM dbo.stocks_movements;