USE MoreRhythm;
GO

SELECT
    T1.name AS TABLE_NAME,
    FK.name AS FOREIGN_KEY_NAME,
    C1.name AS COLUMN_NAME,
    T2.name AS REFERENCED_TABLE,
    C2.name AS REFERENCED_COLUMN
FROM sys.foreign_keys AS FK
INNER JOIN sys.foreign_key_columns AS FKC
    ON FK.object_id = FKC.constraint_object_id
INNER JOIN sys.tables AS T1
    ON FKC.parent_object_id = T1.object_id
INNER JOIN sys.columns AS C1
    ON FKC.parent_object_id = C1.object_id
    AND FKC.parent_column_id = C1.column_id
INNER JOIN sys.tables AS T2
    ON FKC.referenced_object_id = T2.object_id
INNER JOIN sys.columns AS C2
    ON FKC.referenced_object_id = C2.object_id
    AND FKC.referenced_column_id = C2.column_id
WHERE SCHEMA_NAME(T1.schema_id) = 'dbo'
ORDER BY
    T1.name,
    FK.name;