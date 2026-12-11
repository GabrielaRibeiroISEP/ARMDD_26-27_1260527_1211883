USE MoreRhythm;
GO

SELECT
    E.number AS NumeroColaborador,
    E.code AS Codigo,
    E.name AS Nome,
    E.[group] AS Grupo,
    E.departament AS Departamento,
    E.chief AS NumeroChefe,
    C.name AS NomeChefe
FROM dbo.employees AS E
LEFT JOIN dbo.employees AS C
    ON E.chief = C.number
ORDER BY E.number;