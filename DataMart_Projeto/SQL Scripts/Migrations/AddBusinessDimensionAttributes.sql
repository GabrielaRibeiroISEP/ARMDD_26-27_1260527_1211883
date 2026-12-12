USE MR_DataMart;
GO

SET XACT_ABORT ON;

BEGIN TRY

    BEGIN TRANSACTION;

    -- =============================================
    -- 1. DIMCUSTOMERS
    -- =============================================

    IF COL_LENGTH('dbo.DimCustomers', 'segment') IS NULL
    BEGIN
        ALTER TABLE dbo.DimCustomers
        ADD segment NVARCHAR(25) NOT NULL;
    END;

    -- =============================================
    -- 2. DIMEMPLOYEES
    -- =============================================

    IF COL_LENGTH('dbo.DimEmployees', 'department') IS NULL
    BEGIN
        ALTER TABLE dbo.DimEmployees
        ADD department NVARCHAR(20) NOT NULL;
    END;

    -- =============================================
    -- 3. DIMPRODUCTS
    -- =============================================

    IF COL_LENGTH('dbo.DimProducts', 'classification') IS NULL
    BEGIN
        ALTER TABLE dbo.DimProducts
        ADD classification NVARCHAR(20) NOT NULL;
    END;

    IF COL_LENGTH('dbo.DimProducts', 'supplier_country') IS NULL
    BEGIN
        ALTER TABLE dbo.DimProducts
        ADD supplier_country NVARCHAR(50) NOT NULL;
    END;

    COMMIT TRANSACTION;

    PRINT 'Dimensões de negócio atualizadas com sucesso.';

END TRY

BEGIN CATCH

    IF @@TRANCOUNT > 0
        ROLLBACK TRANSACTION;

    THROW;

END CATCH;
GO