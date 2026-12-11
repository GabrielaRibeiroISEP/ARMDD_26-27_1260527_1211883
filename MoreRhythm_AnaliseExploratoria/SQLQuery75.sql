USE MoreRhythm;
GO

SELECT
    TABLE_NAME AS NomeTabela,
    COLUMN_NAME AS NomeColuna,
    DATA_TYPE AS TipoDados,
    CHARACTER_MAXIMUM_LENGTH AS Tamanho,
    NUMERIC_PRECISION AS Precisao,
    NUMERIC_SCALE AS Escala,
    IS_NULLABLE AS PermiteNulos
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_NAME IN (
    'zones',
    'customers',
    'employees',
    'suplliers',
    'suppliers',
    'families',
    'categories',
    'products',
    'invoices',
    'invoices_lines'
)
ORDER BY TABLE_NAME, ORDINAL_POSITION;