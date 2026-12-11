-- Staging Area: cópia da tabela de origem, sem transformações.
-- Se já existir, os registos são limpos para permitir nova extração.
IF NOT EXISTS (SELECT name FROM sys.tables WHERE name = 'Zones')
    CREATE TABLE [dbo].[Zones]
    (
    [code] numeric(5,0) NOT NULL,
    [zone] varchar(50) NULL
    )
ELSE
    TRUNCATE TABLE [dbo].[Zones]
