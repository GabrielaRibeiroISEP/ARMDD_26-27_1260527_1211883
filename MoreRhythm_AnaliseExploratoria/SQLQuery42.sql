USE MoreRhythm;
GO

SELECT
    COUNT(*) AS TotalFamilias,
    SUM(CASE WHEN name IS NULL THEN 1 ELSE 0 END) AS NomeNulo,
    SUM(CASE WHEN classification IS NULL THEN 1 ELSE 0 END) AS ClassificacaoNula,
    SUM(CASE WHEN create_date IS NULL THEN 1 ELSE 0 END) AS DataCriacaoNula,
    SUM(CASE WHEN create_time IS NULL THEN 1 ELSE 0 END) AS HoraCriacaoNula,
    SUM(CASE WHEN last_update_date IS NULL THEN 1 ELSE 0 END) AS DataAtualizacaoNula,
    SUM(CASE WHEN last_update_time IS NULL THEN 1 ELSE 0 END) AS HoraAtualizacaoNula
FROM dbo.families;