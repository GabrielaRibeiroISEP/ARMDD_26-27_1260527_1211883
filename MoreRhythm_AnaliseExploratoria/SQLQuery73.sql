USE MoreRhythm;
GO

SELECT
    COUNT(*) AS TotalMovimentos,
    MIN(movement_date) AS PrimeiroMovimento,
    MAX(movement_date) AS UltimoMovimento,
    SUM(CASE WHEN movement_date IS NULL THEN 1 ELSE 0 END) AS DataMovimentoNula,
    SUM(CASE WHEN create_date IS NULL THEN 1 ELSE 0 END) AS DataCriacaoNula,
    SUM(CASE WHEN create_time IS NULL THEN 1 ELSE 0 END) AS HoraCriacaoNula,
    SUM(CASE WHEN last_update_date IS NULL THEN 1 ELSE 0 END) AS DataAtualizacaoNula,
    SUM(CASE WHEN last_update_time IS NULL THEN 1 ELSE 0 END) AS HoraAtualizacaoNula
FROM dbo.stocks_movements;