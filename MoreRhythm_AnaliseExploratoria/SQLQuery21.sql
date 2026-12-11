USE MoreRhythm;
GO

SELECT
    C1.number AS Cliente1,
    C1.name AS Nome1,
    C2.number AS Cliente2,
    C2.name AS Nome2,
    DIFFERENCE(C1.name, C2.name) AS SemelhancaFonética
FROM dbo.customers AS C1
INNER JOIN dbo.customers AS C2
    ON C1.number < C2.number
WHERE
    DIFFERENCE(C1.name, C2.name) >= 3
    AND UPPER(LTRIM(RTRIM(C1.name)))
        <> UPPER(LTRIM(RTRIM(C2.name)))
ORDER BY
    SemelhancaFonética DESC,
    C1.number,
    C2.number;