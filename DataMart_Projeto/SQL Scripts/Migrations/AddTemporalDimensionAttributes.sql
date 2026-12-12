
USE MR_DataMart;
GO

SET XACT_ABORT ON;
SET DATEFIRST 1;

BEGIN TRY

    BEGIN TRANSACTION;

    -- =====================================================
    -- 1. ADICIONAR OS NOVOS ATRIBUTOS
    -- =====================================================

    IF COL_LENGTH('dbo.DimDate', 'day_of_week') IS NULL
        ALTER TABLE dbo.DimDate
        ADD day_of_week TINYINT NULL;

    IF COL_LENGTH('dbo.DimDate', 'day_name') IS NULL
        ALTER TABLE dbo.DimDate
        ADD day_name NVARCHAR(20) NULL;

    IF COL_LENGTH('dbo.DimDate', 'iso_year') IS NULL
        ALTER TABLE dbo.DimDate
        ADD iso_year SMALLINT NULL;

    IF COL_LENGTH('dbo.DimDate', 'is_holiday') IS NULL
        ALTER TABLE dbo.DimDate
        ADD is_holiday BIT NULL;

    IF COL_LENGTH('dbo.DimDate', 'is_business_day') IS NULL
        ALTER TABLE dbo.DimDate
        ADD is_business_day BIT NULL;


    -- =====================================================
    -- 2. CRIAR CALENDÁRIO TEMPORÁRIO DE FERIADOS
    -- =====================================================

    DECLARE @Holidays TABLE
    (
        holiday_date DATE PRIMARY KEY
    );

    DECLARE @Year INT;
    DECLARE @LastYear INT;

    SELECT
        @Year = YEAR(MIN(full_date)),
        @LastYear = YEAR(MAX(full_date))
    FROM dbo.DimDate;


    -- =====================================================
    -- 3. CALCULAR OS FERIADOS DE CADA ANO
    -- =====================================================

    WHILE @Year <= @LastYear
    BEGIN

        -- Algoritmo gregoriano de Meeus/Jones/Butcher
        -- para calcular o Domingo de Páscoa

        DECLARE @a INT = @Year % 19;
        DECLARE @b INT = @Year / 100;
        DECLARE @c INT = @Year % 100;
        DECLARE @d INT = @b / 4;
        DECLARE @e INT = @b % 4;
        DECLARE @f INT = (@b + 8) / 25;
        DECLARE @g INT = (@b - @f + 1) / 3;

        DECLARE @h INT =
            (19 * @a + @b - @d - @g + 15) % 30;

        DECLARE @i INT = @c / 4;
        DECLARE @k INT = @c % 4;

        DECLARE @l INT =
            (32 + 2 * @e + 2 * @i - @h - @k) % 7;

        DECLARE @m INT =
            (@a + 11 * @h + 22 * @l) / 451;

        DECLARE @EasterMonth INT =
            (@h + @l - 7 * @m + 114) / 31;

        DECLARE @EasterDay INT =
            ((@h + @l - 7 * @m + 114) % 31) + 1;

        DECLARE @Easter DATE =
            DATEFROMPARTS(
                @Year,
                @EasterMonth,
                @EasterDay
            );


        -- Feriados nacionais fixos e móveis

        INSERT INTO @Holidays (holiday_date)

        SELECT DISTINCT holiday_date
        FROM
        (
            VALUES
                (DATEFROMPARTS(@Year, 1, 1)),
                (DATEADD(DAY, -2, @Easter)),
                (@Easter),
                (DATEFROMPARTS(@Year, 4, 25)),
                (DATEFROMPARTS(@Year, 5, 1)),
                (DATEADD(DAY, 60, @Easter)),
                (DATEFROMPARTS(@Year, 6, 10)),
                (DATEFROMPARTS(@Year, 8, 15)),
                (DATEFROMPARTS(@Year, 10, 5)),
                (DATEFROMPARTS(@Year, 11, 1)),
                (DATEFROMPARTS(@Year, 12, 1)),
                (DATEFROMPARTS(@Year, 12, 8)),
                (DATEFROMPARTS(@Year, 12, 25))
        ) AS H(holiday_date);

        SET @Year = @Year + 1;

    END;


    -- =====================================================
    -- 4. PREPARAR O CALENDÁRIO PARA A ATUALIZAÇÃO
    -- =====================================================

    CREATE TABLE #Holidays
    (
        holiday_date DATE PRIMARY KEY
    );

    INSERT INTO #Holidays (holiday_date)
    SELECT holiday_date
    FROM @Holidays;


    -- =====================================================
    -- 5. PREENCHER OS NOVOS ATRIBUTOS
    -- =====================================================

    EXEC sys.sp_executesql N'

        SET DATEFIRST 1;

        UPDATE D
        SET
            day_of_week =
                DATEPART(WEEKDAY, D.full_date),

            day_name =
                CASE DATEPART(WEEKDAY, D.full_date)
                    WHEN 1 THEN N''Segunda-feira''
                    WHEN 2 THEN N''Terça-feira''
                    WHEN 3 THEN N''Quarta-feira''
                    WHEN 4 THEN N''Quinta-feira''
                    WHEN 5 THEN N''Sexta-feira''
                    WHEN 6 THEN N''Sábado''
                    WHEN 7 THEN N''Domingo''
                END,

            iso_year =
                YEAR(
                    DATEADD(
                        DAY,
                        4 - DATEPART(WEEKDAY, D.full_date),
                        D.full_date
                    )
                ),

            is_holiday =
                CASE
                    WHEN H.holiday_date IS NOT NULL THEN 1
                    ELSE 0
                END,

            is_business_day =
                CASE
                    WHEN DATEPART(WEEKDAY, D.full_date)
                         BETWEEN 1 AND 5
                         AND H.holiday_date IS NULL
                    THEN 1
                    ELSE 0
                END

        FROM dbo.DimDate AS D

        LEFT JOIN #Holidays AS H
            ON D.full_date = H.holiday_date;
    ';


        -- =====================================================
    -- 6. TORNAR OS ATRIBUTOS OBRIGATÓRIOS
    -- =====================================================

    EXEC sys.sp_executesql N'

        ALTER TABLE dbo.DimDate
            ALTER COLUMN day_of_week TINYINT NOT NULL;

        ALTER TABLE dbo.DimDate
            ALTER COLUMN day_name NVARCHAR(20) NOT NULL;

        ALTER TABLE dbo.DimDate
            ALTER COLUMN iso_year SMALLINT NOT NULL;

        ALTER TABLE dbo.DimDate
            ALTER COLUMN is_holiday BIT NOT NULL;

        ALTER TABLE dbo.DimDate
            ALTER COLUMN is_business_day BIT NOT NULL;

    ';

    -- =====================================================
    -- 7. ADICIONAR AS CONSTRAINTS
    -- =====================================================

    IF NOT EXISTS
    (
        SELECT 1
        FROM sys.check_constraints
        WHERE name = 'CK_DimDate_DayOfWeek'
          AND parent_object_id = OBJECT_ID('dbo.DimDate')
    )
    BEGIN

        EXEC sys.sp_executesql N'

            ALTER TABLE dbo.DimDate WITH CHECK
            ADD CONSTRAINT CK_DimDate_DayOfWeek
                CHECK (
                    day_of_week BETWEEN 1 AND 7
                );

        ';

    END;


    IF NOT EXISTS
    (
        SELECT 1
        FROM sys.check_constraints
        WHERE name = 'CK_DimDate_Weekend'
          AND parent_object_id = OBJECT_ID('dbo.DimDate')
    )
    BEGIN

        EXEC sys.sp_executesql N'

            ALTER TABLE dbo.DimDate WITH CHECK
            ADD CONSTRAINT CK_DimDate_Weekend
                CHECK
                (
                    (
                        day_of_week IN (6, 7)
                        AND is_weekend = 1
                    )
                    OR
                    (
                        day_of_week BETWEEN 1 AND 5
                        AND is_weekend = 0
                    )
                );

        ';

    END;


    IF NOT EXISTS
    (
        SELECT 1
        FROM sys.check_constraints
        WHERE name = 'CK_DimDate_BusinessDay'
          AND parent_object_id = OBJECT_ID('dbo.DimDate')
    )
    BEGIN

        EXEC sys.sp_executesql N'

            ALTER TABLE dbo.DimDate WITH CHECK
            ADD CONSTRAINT CK_DimDate_BusinessDay
                CHECK
                (
                    (
                        is_weekend = 0
                        AND is_holiday = 0
                        AND is_business_day = 1
                    )
                    OR
                    (
                        (
                            is_weekend = 1
                            OR is_holiday = 1
                        )
                        AND is_business_day = 0
                    )
                );

        ';

    END;


    DROP TABLE #Holidays;

    COMMIT TRANSACTION;

    PRINT 'Dimensão temporal atualizada com sucesso.';

END TRY

BEGIN CATCH

    IF @@TRANCOUNT > 0
        ROLLBACK TRANSACTION;

    THROW;

END CATCH;
GO
