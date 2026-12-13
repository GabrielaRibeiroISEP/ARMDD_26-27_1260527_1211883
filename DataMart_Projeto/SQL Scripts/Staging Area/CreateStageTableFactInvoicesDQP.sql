IF NOT EXISTS (
    SELECT name
    FROM sys.tables
    WHERE name = 'FactInvoicesDQP'
      AND schema_id = SCHEMA_ID('dbo')
)
BEGIN

    CREATE TABLE dbo.FactInvoicesDQP
    (
        -- Identificadores de negócio
        invoice_id CHAR(25) NULL,
        invoice_line_id CHAR(25) NULL,

        -- Data da venda
        invoice_date DATE NULL,

        -- Chaves naturais das dimensões
        customer_id NUMERIC(10,0) NULL,
        employee_id NUMERIC(6,0) NULL,
        product_id CHAR(18) NULL,

        -- Moeda normalizada
        currency_code VARCHAR(11) NULL,

        -- Quantidade
        quantity NUMERIC(14,4) NULL,

        -- Medidas monetárias locais
        unit_price_local DECIMAL(18,4) NULL,
        discount_local DECIMAL(18,4) NULL,
        vat_amount_local DECIMAL(18,4) NULL,
        total_without_vat_local DECIMAL(18,4) NULL,
        total_with_vat_local DECIMAL(18,4) NULL,
        freight_local DECIMAL(18,4) NULL,
        invoice_total_local DECIMAL(18,4) NULL,

        -- Data Quality Problem
        DQP NVARCHAR(255) NOT NULL
    );

END;