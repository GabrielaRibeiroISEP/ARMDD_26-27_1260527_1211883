
IF NOT EXISTS (
    SELECT name
    FROM sys.tables
    WHERE name = 'DimEmployees'
)
BEGIN
    CREATE TABLE [dbo].[DimEmployees]
    (
        [employee_key] [int] IDENTITY(1,1) NOT NULL,
        [employee_id] [numeric](6,0) NOT NULL,
        [name] [nvarchar](100) NOT NULL,
        [job_title] [nvarchar](100) NOT NULL,
        [department] [nvarchar](20) NOT NULL,
        [created_at] [datetime2](0) NOT NULL,
        [updated_at] [datetime2](0) NOT NULL,
        [valid_from] [datetime2](0) NOT NULL,
        [valid_to] [datetime2](0) NULL,
        [is_current] [bit] NOT NULL,

        CONSTRAINT [PK_DimEmployees]
            PRIMARY KEY CLUSTERED
            (
                [employee_key] ASC
            )
    );
END;

IF NOT EXISTS
(
    SELECT 1
    FROM sys.indexes
    WHERE name = 'NonClusteredIndex-EmployeeID'
      AND object_id = OBJECT_ID('[dbo].[DimEmployees]')
)
BEGIN
    CREATE NONCLUSTERED INDEX
        [NonClusteredIndex-EmployeeID]
    ON [dbo].[DimEmployees] ([employee_id]);
END;

