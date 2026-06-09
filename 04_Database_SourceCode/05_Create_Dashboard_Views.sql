
USE [TWG_Warehouses];
GO

/* =====================================================================
   05_Create_Dashboard_Views.sql

   Purpose:
   - Import / sync department names from SHPT_PhongKham.dbo.Khoa
   - Create normalized dashboard views
   - Backend should read from these views instead of raw migration tables

   Actual source found by user:
   - Database: SHPT_PhongKham
   - Table   : dbo.Khoa
   - Column  : TenKhoa
   ===================================================================== */

SET NOCOUNT ON;
GO

/* 1. Add display-name columns to Master.Department */
IF COL_LENGTH(N'Master.Department', N'DepartmentCode') IS NULL
BEGIN
    ALTER TABLE [Master].[Department]
    ADD [DepartmentCode] NVARCHAR(250) NULL;
END
GO

IF COL_LENGTH(N'Master.Department', N'DepartmentDisplayName') IS NULL
BEGIN
    ALTER TABLE [Master].[Department]
    ADD [DepartmentDisplayName] NVARCHAR(500) NULL;
END
GO

/* 2. Sync from SHPT_PhongKham.dbo.Khoa
   Actual source confirmed by user:
   - SHPT_PhongKham.dbo.Khoa.MaKhoa
   - SHPT_PhongKham.dbo.Khoa.TenKhoa

   This version uses a temp table because CTE scope is limited to one statement.
*/
IF OBJECT_ID(N'SHPT_PhongKham.dbo.Khoa', N'U') IS NOT NULL
   AND COL_LENGTH(N'SHPT_PhongKham.dbo.Khoa', N'MaKhoa') IS NOT NULL
   AND COL_LENGTH(N'SHPT_PhongKham.dbo.Khoa', N'TenKhoa') IS NOT NULL
BEGIN
    IF OBJECT_ID('tempdb..#KhoaSource') IS NOT NULL
        DROP TABLE #KhoaSource;

    CREATE TABLE #KhoaSource
    (
        DepartmentCode NVARCHAR(250) NOT NULL,
        DepartmentDisplayName NVARCHAR(500) NOT NULL
    );

    INSERT INTO #KhoaSource(DepartmentCode, DepartmentDisplayName)
    SELECT DISTINCT
        CAST(MaKhoa AS NVARCHAR(250)) AS DepartmentCode,
        CAST(TenKhoa AS NVARCHAR(500)) AS DepartmentDisplayName
    FROM SHPT_PhongKham.dbo.Khoa
    WHERE MaKhoa IS NOT NULL
      AND TenKhoa IS NOT NULL;

    UPDATE d
    SET
        d.DepartmentCode = COALESCE(NULLIF(d.DepartmentCode, N''), src.DepartmentCode),
        d.DepartmentDisplayName = src.DepartmentDisplayName
    FROM Master.Department d
    JOIN #KhoaSource src
        ON d.DepartmentName = src.DepartmentCode
        OR d.DepartmentCode = src.DepartmentCode;

    INSERT INTO Master.Department
    (
        DepartmentName,
        DepartmentCode,
        DepartmentDisplayName,
        LegacySource
    )
    SELECT
        src.DepartmentCode,
        src.DepartmentCode,
        src.DepartmentDisplayName,
        N'SHPT_PhongKham.dbo.Khoa'
    FROM #KhoaSource src
    WHERE NOT EXISTS
    (
        SELECT 1
        FROM Master.Department d
        WHERE d.DepartmentName = src.DepartmentCode
           OR d.DepartmentCode = src.DepartmentCode
    );

    DROP TABLE #KhoaSource;
END
ELSE
BEGIN
    PRINT 'Warning: SHPT_PhongKham.dbo.Khoa.MaKhoa/TenKhoa not found. Department display names were not synced.';
END
GO

/* 3. Dashboard schema */
IF NOT EXISTS (SELECT 1 FROM sys.schemas WHERE name = N'Dashboard')
BEGIN
    EXEC(N'CREATE SCHEMA [Dashboard]');
END
GO

/* 4. View: Dashboard.vw_Department */
CREATE OR ALTER VIEW [Dashboard].[vw_Department]
AS
SELECT
    DepartmentId,
    COALESCE(NULLIF(DepartmentCode, N''), DepartmentName) AS DepartmentCode,
    DepartmentName,
    COALESCE(NULLIF(DepartmentDisplayName, N''), DepartmentName) AS DepartmentDisplayName,
    CASE
        WHEN NULLIF(DepartmentDisplayName, N'') IS NOT NULL
            THEN CONCAT(COALESCE(NULLIF(DepartmentCode, N''), DepartmentName), N' - ', DepartmentDisplayName)
        ELSE CONCAT(N'Mã khoa: ', DepartmentName)
    END AS DepartmentLabel,
    LegacySource,
    CreatedAt
FROM [Master].[Department];
GO

/* 5. View: Dashboard.vw_Encounter */
CREATE OR ALTER VIEW [Dashboard].[vw_Encounter]
AS
SELECT
    e.EncounterId,
    e.EncounterCode,
    e.PatientCode,
    e.EncounterDate,
    e.AdmissionTime,
    e.DischargeTime,
    e.EncounterType,
    e.PatientCategoryCode,
    e.HasInsurance,
    e.DepartmentName AS DepartmentCode,
    COALESCE(d.DepartmentDisplayName, e.DepartmentName) AS DepartmentName,
    COALESCE(d.DepartmentLabel, CONCAT(N'Mã khoa: ', e.DepartmentName)) AS DepartmentLabel,
    e.DoctorName,
    e.Status,
    e.QueueNumber,
    e.Note,
    e.CreatedAt,
    COALESCE(e.EncounterDate, CAST(e.AdmissionTime AS DATE), CAST(e.CreatedAt AS DATE)) AS ReportDate
FROM [Core].[Encounter] e
LEFT JOIN [Dashboard].[vw_Department] d
    ON d.DepartmentCode = e.DepartmentName
    OR d.DepartmentName = e.DepartmentName;
GO

/* 6. View: Dashboard.vw_Billing */
CREATE OR ALTER VIEW [Dashboard].[vw_Billing]
AS
SELECT
    b.EncounterBillingSummaryId,
    b.EncounterCode,
    e.PatientCode,
    e.DepartmentCode,
    e.DepartmentName,
    e.DepartmentLabel,
    e.ReportDate,
    b.TotalCost,
    b.TotalPaid,
    b.AdvanceAmount,
    b.DiscountAmount,
    b.InsurancePaidAmount,
    b.CreatedAt
FROM [Billing].[EncounterBillingSummary] b
LEFT JOIN [Dashboard].[vw_Encounter] e
    ON e.EncounterCode = b.EncounterCode;
GO

/* 7. View: Dashboard.vw_ServiceOrderItem */
CREATE OR ALTER VIEW [Dashboard].[vw_ServiceOrderItem]
AS
SELECT
    soi.ServiceOrderItemId,
    soi.LegacyServiceItemId,
    soi.ServiceCode,
    COALESCE(sc.ServiceName, soi.ServiceCode) AS ServiceName,
    CASE
        WHEN sc.ServiceName IS NOT NULL THEN CONCAT(soi.ServiceCode, N' - ', sc.ServiceName)
        ELSE soi.ServiceCode
    END AS ServiceLabel,
    soi.PatientCode,
    soi.EncounterCode,
    soi.OrderedAt,
    soi.CreatedDate,
    soi.OrderingDoctorCode,
    soi.PerformingDoctorCode,
    soi.TechnicianCode,
    soi.DepartmentCode,
    COALESCE(d.DepartmentDisplayName, soi.DepartmentName, soi.DepartmentCode) AS DepartmentName,
    COALESCE(d.DepartmentLabel, CONCAT(N'Mã khoa: ', COALESCE(soi.DepartmentName, soi.DepartmentCode))) AS DepartmentLabel,
    soi.PatientCategory,
    soi.ServiceGroupCode,
    soi.Status,
    soi.ServiceType,
    COALESCE(CAST(soi.OrderedAt AS DATE), CAST(soi.CreatedDate AS DATE), CAST(soi.CreatedAt AS DATE)) AS ReportDate,
    soi.CreatedAt
FROM [Svc].[ServiceOrderItem] soi
LEFT JOIN [Svc].[ServiceCatalog] sc
    ON sc.ServiceCode = soi.ServiceCode
LEFT JOIN [Dashboard].[vw_Department] d
    ON d.DepartmentCode = soi.DepartmentCode
    OR d.DepartmentName = soi.DepartmentName
    OR d.DepartmentCode = soi.DepartmentName;
GO

/* 8. View: Dashboard.vw_LabResult */
CREATE OR ALTER VIEW [Dashboard].[vw_LabResult]
AS
SELECT
    LabResultId,
    PatientCode,
    SpecimenId,
    LabOrderCode,
    LISServiceCode,
    HISServiceCode,
    TestName,
    ResultValue,
    Unit,
    ReferenceRange,
    ReferenceMin,
    ReferenceMax,
    AbnormalFlag,
    IsNormal,
    Comment,
    DoctorCode,
    UserCode,
    UploadedBy,
    UploadedAt,
    Barcode,
    IndicatorCode,
    IndicatorName,
    MachineCode,
    COALESCE(CAST(UploadedAt AS DATE), CAST(CreatedAt AS DATE)) AS ReportDate,
    CreatedAt
FROM [Lab].[LabResult];
GO

/* 9. View: Dashboard.vw_PharmacyInventory */
CREATE OR ALTER VIEW [Dashboard].[vw_PharmacyInventory]
AS
SELECT
    ib.InventoryBalanceId,
    ib.ItemCode,
    COALESCE(i.ItemName, ib.ItemCode) AS ItemName,
    CASE WHEN i.ItemName IS NOT NULL THEN CONCAT(ib.ItemCode, N' - ', i.ItemName) ELSE ib.ItemCode END AS ItemLabel,
    ib.WarehouseCode,
    COALESCE(w.WarehouseName, ib.WarehouseCode) AS WarehouseName,
    ib.AccountingMonth,
    ib.OpeningQty,
    ib.InQty,
    ib.OutQty,
    ib.ClosingQty,
    ib.PhysicalQty,
    ib.UnitCost,
    ib.SellingPrice,
    ib.InsurancePrice,
    ib.CreatedAt
FROM [Inventory].[InventoryBalance] ib
LEFT JOIN [Pharmacy].[Item] i
    ON i.ItemCode = ib.ItemCode
LEFT JOIN [Inventory].[Warehouse] w
    ON w.WarehouseCode = ib.WarehouseCode;
GO

/* 10. Executive KPI evidence view */
CREATE OR ALTER VIEW [Dashboard].[vw_ExecutiveKpiEvidence]
AS
SELECT
    N'Total Patients' AS KpiName,
    N'Master.Patient' AS SourceTable,
    N'COUNT(*)' AS LogicDescription
UNION ALL
SELECT N'Encounters', N'Dashboard.vw_Encounter', N'COUNT(*) filtered by ReportDate and DepartmentCode'
UNION ALL
SELECT N'Gross Revenue', N'Dashboard.vw_Billing', N'SUM(TotalCost) filtered by ReportDate and DepartmentCode'
UNION ALL
SELECT N'Paid Amount', N'Dashboard.vw_Billing', N'SUM(TotalPaid) filtered by ReportDate and DepartmentCode'
UNION ALL
SELECT N'Service Orders', N'Svc.ServiceOrder', N'COUNT(*)'
UNION ALL
SELECT N'Lab Orders', N'Lab.LabOrder', N'COUNT(*)'
UNION ALL
SELECT N'Drug / Item Master', N'Pharmacy.Item', N'COUNT(*)';
GO

PRINT 'Dashboard views created successfully.';
GO
