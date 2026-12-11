-- Staging Area: cópia da tabela de origem, sem transformações.
-- Se já existir, os registos são limpos para permitir nova extração.
IF NOT EXISTS (SELECT name FROM sys.tables WHERE name = 'InvoicesLines')
    CREATE TABLE [dbo].[InvoicesLines]
    (
    [invoice_line_stamp_id] char(25) NOT NULL,
    [invoice_stamp_id] char(25) NOT NULL,
    [product] char(18) NOT NULL,
    [quantity] numeric(14,4) NOT NULL,
    [unit_price] numeric(19,6) NOT NULL,
    [line_total] numeric(19,6) NOT NULL,
    [line_vat] numeric(19,6) NULL,
    [create_date] date NOT NULL,
    [create_time] time NOT NULL,
    [last_update_date] date NOT NULL,
    [last_update_time] time NOT NULL
    )
ELSE
    TRUNCATE TABLE [dbo].[InvoicesLines]
