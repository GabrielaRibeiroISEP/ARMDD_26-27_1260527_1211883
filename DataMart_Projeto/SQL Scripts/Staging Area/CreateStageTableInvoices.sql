-- Staging Area: cópia da tabela de origem, sem transformações.
-- Se já existir, os registos são limpos para permitir nova extração.
IF NOT EXISTS (SELECT name FROM sys.tables WHERE name = 'Invoices')
    CREATE TABLE [dbo].[Invoices]
    (
    [invoice_stamp_id] char(25) NOT NULL,
    [invoice_date] date NOT NULL,
    [customer] numeric(10,0) NOT NULL,
    [employee] numeric(6,0) NOT NULL,
    [payment_date] date NOT NULL,
    [currency] varchar(11) NOT NULL,
    [products_total] numeric(19,6) NOT NULL,
    [shipping_cost] numeric(19,6) NOT NULL,
    [total_for_vat] numeric(19,6) NOT NULL,
    [vat_value] numeric(19,6) NOT NULL,
    [final_total] numeric(19,6) NOT NULL,
    [create_date] date NOT NULL,
    [create_time] time NOT NULL,
    [last_update_date] date NOT NULL,
    [last_update_time] time NOT NULL
    )
ELSE
    TRUNCATE TABLE [dbo].[Invoices]
