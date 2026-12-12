IF NOT EXISTS (SELECT name FROM sys.tables WHERE name = 'DimCustomers')
BEGIN
    CREATE TABLE [dbo].[DimCustomers]
    (
        [customer_key] [int] IDENTITY(1,1) NOT NULL,
        [customer_id] [numeric](10,0) NOT NULL,
        [name] [nvarchar](100) NOT NULL,
        [customer_type] [nvarchar](50) NOT NULL,
        [segment] [nvarchar](25) NOT NULL,
        [address] [nvarchar](200) NOT NULL,
        [city] [nvarchar](100) NOT NULL,
        [zone] [nvarchar](100) NOT NULL,
        [country] [nvarchar](50) NOT NULL,
        [created_at] [datetime2](0) NOT NULL,
        [updated_at] [datetime2](0) NOT NULL,
        [valid_from] [datetime2](0) NOT NULL,
        [valid_to] [datetime2](0) NULL,
        [is_current] [bit] NOT NULL,
        CONSTRAINT [PK_DimCustomers] PRIMARY KEY CLUSTERED
        (
            [customer_key] ASC
        )
    )
END
GO

IF NOT EXISTS
(
    SELECT 1
    FROM sys.indexes
    WHERE name = 'NonClusteredIndex-CustomerID'
      AND object_id = OBJECT_ID('[dbo].[DimCustomers]')
)
BEGIN
    CREATE NONCLUSTERED INDEX [NonClusteredIndex-CustomerID]
    ON [dbo].[DimCustomers] ([customer_id])
END
GO
