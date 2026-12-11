-- Staging Area: cópia da tabela de origem, sem transformações.
-- Se já existir, os registos são limpos para permitir nova extração.
IF NOT EXISTS (SELECT name FROM sys.tables WHERE name = 'Families')
    CREATE TABLE [dbo].[Families]
    (
    [reference] varchar(18) NOT NULL,
    [name] varchar(60) NOT NULL,
    [classification] varchar(20) NOT NULL,
    [create_date] date NOT NULL,
    [create_time] time NOT NULL,
    [last_update_date] date NOT NULL,
    [last_update_time] time NOT NULL
    )
ELSE
    TRUNCATE TABLE [dbo].[Families]
