IF NOT EXISTS (SELECT name FROM sys.tables WHERE name = 'DimDate')
BEGIN
    CREATE TABLE [dbo].[DimDate]
    (
        [date_key] [int] NOT NULL,
        [full_date] [date] NOT NULL,
        [day] [tinyint] NOT NULL,
        [week] [tinyint] NOT NULL,
        [month] [tinyint] NOT NULL,
        [quarter] [tinyint] NOT NULL,
        [year_month] [char](7) NOT NULL,
        [year_quarter] [char](7) NOT NULL,
        [year_week] [char](8) NOT NULL,
        [month_name] [nvarchar](20) NOT NULL,
        [four_month_period] [tinyint] NOT NULL,
        [semester] [tinyint] NOT NULL,
        [year] [smallint] NOT NULL,
        [season] [nvarchar](15) NOT NULL,
        [is_weekend] [bit] NOT NULL,
        [is_last_day_of_month] [bit] NOT NULL,
        CONSTRAINT [PK_DimDate] PRIMARY KEY CLUSTERED
        (
            [date_key] ASC
        )
    )
END
GO
