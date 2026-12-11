IF NOT EXISTS (SELECT name FROM sys.tables WHERE name = 'FactInvoices')
BEGIN
    CREATE TABLE [dbo].[FactInvoices]
    (
        [invoice_id] [char](25) NOT NULL,
        [invoice_line_id] [char](25) NOT NULL,
        [customer_key] [int] NOT NULL,
        [employee_key] [int] NOT NULL,
        [product_key] [int] NOT NULL,
        [date_key] [int] NOT NULL,
        [currency_key] [int] NOT NULL,
        [quantity] [numeric](14,4) NOT NULL,
        [unit_price_eur] [decimal](18,4) NOT NULL,
        [discount_eur] [decimal](18,4) NOT NULL,
        [vat_amount_eur] [decimal](18,4) NOT NULL,
        [total_without_vat_eur] [decimal](18,4) NOT NULL,
        [total_with_vat_eur] [decimal](18,4) NOT NULL,
        [freight_eur] [decimal](18,4) NOT NULL,
        [invoice_total_eur] [decimal](18,4) NOT NULL,
        [unit_price_local] [decimal](18,4) NOT NULL,
        [discount_local] [decimal](18,4) NOT NULL,
        [vat_amount_local] [decimal](18,4) NOT NULL,
        [total_without_vat_local] [decimal](18,4) NOT NULL,
        [total_with_vat_local] [decimal](18,4) NOT NULL,
        [freight_local] [decimal](18,4) NOT NULL,
        [invoice_total_local] [decimal](18,4) NOT NULL,
        CONSTRAINT [PK_FactInvoices] PRIMARY KEY CLUSTERED
        (
            [invoice_line_id] ASC
        ),
        CONSTRAINT [FK_FactInvoices_DimCustomers]
            FOREIGN KEY ([customer_key]) REFERENCES [dbo].[DimCustomers] ([customer_key]),
        CONSTRAINT [FK_FactInvoices_DimEmployees]
            FOREIGN KEY ([employee_key]) REFERENCES [dbo].[DimEmployees] ([employee_key]),
        CONSTRAINT [FK_FactInvoices_DimProducts]
            FOREIGN KEY ([product_key]) REFERENCES [dbo].[DimProducts] ([product_key]),
        CONSTRAINT [FK_FactInvoices_DimDate]
            FOREIGN KEY ([date_key]) REFERENCES [dbo].[DimDate] ([date_key]),
        CONSTRAINT [FK_FactInvoices_DimCurrency]
            FOREIGN KEY ([currency_key]) REFERENCES [dbo].[DimCurrency] ([currency_key])
    )
END
GO
