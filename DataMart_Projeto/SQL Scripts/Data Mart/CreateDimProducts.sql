IF NOT EXISTS (SELECT name FROM sys.tables WHERE name = 'DimProducts')
BEGIN
    CREATE TABLE [dbo].[DimProducts]
    (
        [product_key] [int] IDENTITY(1,1) NOT NULL,
        [product_id] [char](18) NOT NULL,
        [product_name] [nvarchar](150) NOT NULL,
        [stock] [numeric](13,3) NOT NULL,
        [family] [nvarchar](100) NOT NULL,
        [category] [nvarchar](100) NOT NULL,
        [classification] NVARCHAR(20) NOT NULL,
        [supplier] [nvarchar](100) NOT NULL,
        [supplier_zone] [nvarchar](100) NOT NULL,
        [supplier_country] NVARCHAR(50) NOT NULL,
        [created_at] [datetime2](0) NOT NULL,
        [updated_at] [datetime2](0) NOT NULL,
        [valid_from] [datetime2](0) NOT NULL,
        [valid_to] [datetime2](0) NULL,
        [is_current] [bit] NOT NULL,
        CONSTRAINT [PK_DimProducts] PRIMARY KEY CLUSTERED
        (
            [product_key] ASC
        )
    )
END
GO

IF NOT EXISTS
(
    SELECT 1
    FROM sys.indexes
    WHERE name = 'NonClusteredIndex-ProductID'
      AND object_id = OBJECT_ID('[dbo].[DimProducts]')
)
BEGIN
    CREATE NONCLUSTERED INDEX [NonClusteredIndex-ProductID]
    ON [dbo].[DimProducts] ([product_id])
END
GO
