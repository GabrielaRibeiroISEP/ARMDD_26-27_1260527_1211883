IF NOT EXISTS (SELECT name FROM sys.tables WHERE name = 'DimCurrency')
BEGIN
    CREATE TABLE [dbo].[DimCurrency]
    (
        [currency_key] [int] IDENTITY(1,1) NOT NULL,
        [currency_code] [char](3) NOT NULL,
        [currency_name] [nvarchar](50) NOT NULL,
        [symbol] [nvarchar](5) NOT NULL,
        CONSTRAINT [PK_DimCurrency] PRIMARY KEY CLUSTERED
        (
            [currency_key] ASC
        )
    )
END
GO
