IF NOT EXISTS (SELECT name FROM sys.tables WHERE name = 'FactCurrencyConversion')
BEGIN
    CREATE TABLE [dbo].[FactCurrencyConversion]
    (
        [conversion_date_key] [int] NOT NULL,
        [source_currency_key] [int] NOT NULL,
        [destination_currency_key] [int] NOT NULL,
        [source_destination_rate] [decimal](18,8) NOT NULL,
        [destination_source_rate] [decimal](18,8) NOT NULL,
        CONSTRAINT [PK_FactCurrencyConversion] PRIMARY KEY CLUSTERED
        (
            [conversion_date_key] ASC,
            [source_currency_key] ASC,
            [destination_currency_key] ASC
        ),
        CONSTRAINT [FK_FactCurrencyConversion_DimDate]
            FOREIGN KEY ([conversion_date_key]) REFERENCES [dbo].[DimDate] ([date_key]),
        CONSTRAINT [FK_FactCurrencyConversion_SourceCurrency]
            FOREIGN KEY ([source_currency_key]) REFERENCES [dbo].[DimCurrency] ([currency_key]),
        CONSTRAINT [FK_FactCurrencyConversion_DestinationCurrency]
            FOREIGN KEY ([destination_currency_key]) REFERENCES [dbo].[DimCurrency] ([currency_key])
    )
END
GO
