IF NOT EXISTS (SELECT name FROM sys.tables WHERE name = 'DimDate')
BEGIN
    CREATE TABLE [dbo].[DimDate]
    (
        [date_key] [int] NOT NULL,
        [full_date] [date] NOT NULL,
        [day] [tinyint] NOT NULL,
        [day_of_week] TINYINT NOT NULL,
        [day_name] NVARCHAR(20) NOT NULL,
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
        [iso_year] SMALLINT NOT NULL,
        [season] [nvarchar](15) NOT NULL,
        [is_weekend] [bit] NOT NULL,
        [is_last_day_of_month] [bit] NOT NULL,
        [is_holiday] BIT NOT NULL,
        [is_business_day] BIT NOT NULL,
        CONSTRAINT [PK_DimDate] PRIMARY KEY CLUSTERED
        (
            [date_key] ASC
        ),
        CONSTRAINT [CK_DimDate_DayOfWeek]
            CHECK (
                [day_of_week] BETWEEN 1 AND 7
            ),
        CONSTRAINT [CK_DimDate_Weekend]
            CHECK (
                (
                    [day_of_week] IN (6, 7)
                    AND [is_weekend] = 1
                )
                OR
                (
                    [day_of_week] BETWEEN 1 AND 5
                    AND [is_weekend] = 0
                )
            ),
         CONSTRAINT [CK_DimDate_BusinessDay]
            CHECK (
                (
                    [is_weekend] = 0
                    AND [is_holiday] = 0
                    AND [is_business_day] = 1
                )
                OR
                (
                    (
                        [is_weekend] = 1
                        OR [is_holiday] = 1
                    )
                    AND [is_business_day] = 0
                )
            )
    )
END