-- Staging Area: cópia da tabela de origem, sem transformações.
-- Se já existir, os registos são limpos para permitir nova extração.
IF NOT EXISTS (SELECT name FROM sys.tables WHERE name = 'Categories')
    CREATE TABLE [dbo].[Categories]
    (
    [Code] int NOT NULL,
    [Category] varchar(35) NULL
    )
ELSE
    TRUNCATE TABLE [dbo].[Categories]
