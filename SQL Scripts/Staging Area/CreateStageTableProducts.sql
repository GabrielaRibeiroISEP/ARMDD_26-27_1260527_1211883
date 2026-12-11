-- Staging Area: cópia da tabela de origem, sem transformações.
-- Se já existir, os registos são limpos para permitir nova extração.
IF NOT EXISTS (SELECT name FROM sys.tables WHERE name = 'Products')
    CREATE TABLE [dbo].[Products]
    (
    [reference] char(18) NOT NULL,
    [designation] char(60) NULL,
    [family] varchar(18) NULL,
    [stock] numeric(13,3) NULL,
    [current_sell_price] numeric(19,6) NULL,
    [supplyer] numeric(10,0) NULL,
    [minimum_stock] numeric(13,3) NULL,
    [category] int NULL,
    [classification] varchar(20) NULL,
    [last_cost_price] numeric(19,6) NULL,
    [vat_rate] numeric(2,0) NULL,
    [create_date] date NULL,
    [create_time] time NULL,
    [last_update_date] date NULL,
    [last_update_time] time NULL
    )
ELSE
    TRUNCATE TABLE [dbo].[Products]
