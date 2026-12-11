USE MoreRhythm;
GO

SELECT
    COUNT(*) AS TotalColaboradores,
    SUM(CASE WHEN create_date IS NULL THEN 1 ELSE 0 END) AS DataCriacaoNula,
    SUM(CASE WHEN create_time IS NULL THEN 1 ELSE 0 END) AS HoraCriacaoNula,
    SUM(CASE WHEN last_update_date IS NULL THEN 1 ELSE 0 END) AS DataAtualizacaoNula,
    SUM(CASE WHEN last_update_time IS NULL THEN 1 ELSE 0 END) AS HoraAtualizacaoNula,
    SUM(CASE WHEN last_update_date < create_date THEN 1 ELSE 0 END) AS AtualizacaoAnteriorCriacao
FROM dbo.employees;