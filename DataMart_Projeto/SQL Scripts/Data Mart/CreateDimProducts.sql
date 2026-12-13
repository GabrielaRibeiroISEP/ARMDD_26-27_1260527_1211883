-- =====================================================
-- CREATE DIMENSION: DimProducts
-- =====================================================

IF OBJECT_ID('dbo.DimProducts', 'U') IS NULL
BEGIN
    CREATE TABLE dbo.DimProducts
    (
        product_key INT IDENTITY(1,1) NOT NULL,
        product_id CHAR(18) NOT NULL,
        product_name NVARCHAR(150) NOT NULL,
        stock NUMERIC(13,3) NOT NULL,

        family NVARCHAR(100) NOT NULL,
        category NVARCHAR(100) NOT NULL,
        classification NVARCHAR(20) NOT NULL,

        supplier NVARCHAR(100) NOT NULL,
        supplier_zone NVARCHAR(100) NOT NULL,
        supplier_country NVARCHAR(50) NOT NULL,

        created_at DATETIME2(0) NOT NULL,
        updated_at DATETIME2(0) NOT NULL,

        valid_from DATETIME2(0) NOT NULL,
        valid_to DATETIME2(0) NULL,
        is_current BIT NOT NULL,

        CONSTRAINT PK_DimProducts
            PRIMARY KEY CLUSTERED (product_key)
    );
END;

-- =====================================================
-- INDEX: Product Business Key
-- =====================================================

IF NOT EXISTS
(
    SELECT 1
    FROM sys.indexes
    WHERE name = 'NonClusteredIndex-ProductID'
      AND object_id = OBJECT_ID('dbo.DimProducts')
)
BEGIN
    CREATE NONCLUSTERED INDEX [NonClusteredIndex-ProductID]
    ON dbo.DimProducts (product_id);
END;

-- =====================================================
-- CONSTRAINT: SCD Validity
-- =====================================================

IF NOT EXISTS
(
    SELECT 1
    FROM sys.check_constraints
    WHERE name = 'CK_DimProducts_Validity'
      AND parent_object_id = OBJECT_ID('dbo.DimProducts')
)
BEGIN
    ALTER TABLE dbo.DimProducts
    WITH CHECK ADD CONSTRAINT CK_DimProducts_Validity
    CHECK
    (
        (is_current = 1 AND valid_to IS NULL)
        OR
        (is_current = 0 AND valid_to IS NOT NULL)
    );
END;

-- =====================================================
-- CONSTRAINT: Validity Date Range
-- =====================================================

IF NOT EXISTS
(
    SELECT 1
    FROM sys.check_constraints
    WHERE name = 'CK_DimProducts_DateRange'
      AND parent_object_id = OBJECT_ID('dbo.DimProducts')
)
BEGIN
    ALTER TABLE dbo.DimProducts
    WITH CHECK ADD CONSTRAINT CK_DimProducts_DateRange
    CHECK
    (
        valid_to IS NULL
        OR valid_to > valid_from
    );
END;

-- =====================================================
-- CONSTRAINT: Audit Dates
-- =====================================================

IF NOT EXISTS
(
    SELECT 1
    FROM sys.check_constraints
    WHERE name = 'CK_DimProducts_AuditDates'
      AND parent_object_id = OBJECT_ID('dbo.DimProducts')
)
BEGIN
    ALTER TABLE dbo.DimProducts
    WITH CHECK ADD CONSTRAINT CK_DimProducts_AuditDates
    CHECK
    (
        updated_at >= created_at
    );
END;

-- =====================================================
-- UNIQUE FILTERED INDEX: Current Product Version
-- =====================================================

IF NOT EXISTS
(
    SELECT 1
    FROM sys.indexes
    WHERE name = 'UX_DimProducts_Current'
      AND object_id = OBJECT_ID('dbo.DimProducts')
)
BEGIN
    CREATE UNIQUE NONCLUSTERED INDEX UX_DimProducts_Current
    ON dbo.DimProducts (product_id)
    WHERE is_current = 1;
END;