USE [TWG_Warehouses];
GO

SET NOCOUNT ON;
DECLARE @Rows INT;

/* FIX NOTES v2:
   - QLyCapThe.Gioitinh does not exist in the user's source database, so Gender is imported as NULL.
   - @Rows is declared per SQL batch because GO resets variable scope.
*/

/* =====================================================================
   Import script for standardized TWG_Warehouses schema.
   This script is intentionally defensive: each source table is checked
   before importing so it can run safely while mapping is refined.
   ===================================================================== */

/* 1. Patient: SHPT_PhongKham.dbo.QLyCapThe -> Master.Patient */
IF OBJECT_ID(N'SHPT_PhongKham.dbo.QLyCapThe', N'U') IS NOT NULL
BEGIN
    INSERT INTO [Master].[Patient]
    (
        PatientCode, FullName, DateOfBirth, BirthYear, Gender,
        IdentityNumber, PhoneNumber, Email, Address, CityCode,
        LegacyDatabase, LegacyTable
    )
    SELECT DISTINCT
        CAST(Ma AS NVARCHAR(50)) AS PatientCode,
        NULLIF(CAST(Hoten AS NVARCHAR(250)), N'') AS FullName,
        CASE
            WHEN TRY_CONVERT(INT, Namsinh) BETWEEN 1900 AND YEAR(GETDATE())
             AND TRY_CONVERT(INT, Thangsinh) BETWEEN 1 AND 12
             AND TRY_CONVERT(INT, Ngaysinh) BETWEEN 1 AND 31
             AND ISDATE(CONCAT(Namsinh, '-', RIGHT('00' + CAST(Thangsinh AS VARCHAR(2)), 2), '-', RIGHT('00' + CAST(Ngaysinh AS VARCHAR(2)), 2))) = 1
            THEN TRY_CONVERT(DATE, CONCAT(Namsinh, '-', RIGHT('00' + CAST(Thangsinh AS VARCHAR(2)), 2), '-', RIGHT('00' + CAST(Ngaysinh AS VARCHAR(2)), 2)))
            ELSE NULL
        END AS DateOfBirth,
        TRY_CONVERT(INT, Namsinh) AS BirthYear,
        CAST(NULL AS NVARCHAR(50)) AS Gender, -- Source QLyCapThe has no Gioitinh column in this database
        CAST(CMND AS NVARCHAR(100)) AS IdentityNumber,
        CAST(Dienthoai AS NVARCHAR(100)) AS PhoneNumber,
        CAST(Email AS NVARCHAR(250)) AS Email,
        CAST(Diachi_Full AS NVARCHAR(1000)) AS Address,
        CAST(Tinhquan AS NVARCHAR(50)) AS CityCode,
        N'SHPT_PhongKham', N'QLyCapThe'
    FROM SHPT_PhongKham.dbo.QLyCapThe src
    WHERE Ma IS NOT NULL
      AND NOT EXISTS (SELECT 1 FROM [Master].[Patient] p WHERE p.PatientCode = CAST(src.Ma AS NVARCHAR(50)));

    SET @Rows = @@ROWCOUNT;
    INSERT INTO [Legacy].[ImportLog](StepName, SourceTable, TargetTable, RowsInserted, Status, Message)
    VALUES(N'Import Patients', N'SHPT_PhongKham.dbo.QLyCapThe', N'Master.Patient', @Rows, N'Success', NULL);
END
ELSE
BEGIN
    INSERT INTO [Legacy].[ImportLog](StepName, SourceTable, TargetTable, RowsInserted, Status, Message)
    VALUES(N'Import Patients', N'SHPT_PhongKham.dbo.QLyCapThe', N'Master.Patient', 0, N'Skipped', N'Source table not found');
END
GO

DECLARE @Rows INT;
/* 2. Encounter + Clinical + Diagnosis + Billing: SHPT_PhongKham.dbo.BN_Master */
IF OBJECT_ID(N'SHPT_PhongKham.dbo.BN_Master', N'U') IS NOT NULL
BEGIN
    INSERT INTO [Core].[Encounter]
    (
        EncounterCode, PatientCode, EncounterDate, AdmissionTime, DischargeTime,
        EncounterType, PatientCategoryCode, HasInsurance, DepartmentName,
        DoctorName, Status, QueueNumber, Note, LegacyDatabase, LegacyTable
    )
    SELECT DISTINCT
        CAST(Sovaovien AS NVARCHAR(50)),
        CAST(MaBN AS NVARCHAR(50)),
        TRY_CONVERT(DATE, Ngay),
        TRY_CONVERT(DATETIME2(0), TGVao),
        TRY_CONVERT(DATETIME2(0), TGRa),
        CAST(LoaiVV AS NVARCHAR(100)),
        CAST(Doituong AS NVARCHAR(100)),
        TRY_CONVERT(BIT, CoBHYT),
        NULLIF(CAST(KhoaPhong AS NVARCHAR(250)), N''),
        NULLIF(CAST(BsDieutri AS NVARCHAR(250)), N''),
        CAST(Trangthai AS NVARCHAR(100)),
        CAST(STT_Layso AS NVARCHAR(50)),
        CAST(Ghichu AS NVARCHAR(1000)),
        N'SHPT_PhongKham', N'BN_Master'
    FROM SHPT_PhongKham.dbo.BN_Master src
    WHERE Sovaovien IS NOT NULL
      AND NOT EXISTS (SELECT 1 FROM [Core].[Encounter] e WHERE e.EncounterCode = CAST(src.Sovaovien AS NVARCHAR(50)));
    SET @Rows = @@ROWCOUNT;
    INSERT INTO [Legacy].[ImportLog](StepName, SourceTable, TargetTable, RowsInserted, Status)
    VALUES(N'Import Encounters', N'SHPT_PhongKham.dbo.BN_Master', N'Core.Encounter', @Rows, N'Success');

    INSERT INTO [Clinical].[EncounterClinical](EncounterCode, ChiefComplaint, ClinicalSymptoms)
    SELECT CAST(Sovaovien AS NVARCHAR(50)), CAST(LydoVV AS NVARCHAR(MAX)), CAST(TrieuchungLS AS NVARCHAR(MAX))
    FROM SHPT_PhongKham.dbo.BN_Master src
    WHERE Sovaovien IS NOT NULL
      AND NOT EXISTS (SELECT 1 FROM [Clinical].[EncounterClinical] c WHERE c.EncounterCode = CAST(src.Sovaovien AS NVARCHAR(50)));
    SET @Rows = @@ROWCOUNT;
    INSERT INTO [Legacy].[ImportLog](StepName, SourceTable, TargetTable, RowsInserted, Status)
    VALUES(N'Import Encounter Clinical', N'SHPT_PhongKham.dbo.BN_Master', N'Clinical.EncounterClinical', @Rows, N'Success');

    INSERT INTO [Clinical].[EncounterDiagnosis](EncounterCode, PrimaryDiagnosisText, SecondaryDiagnosisText, OtherDiagnosisText)
    SELECT CAST(Sovaovien AS NVARCHAR(50)), CAST(ChandoanChinh AS NVARCHAR(MAX)), CAST(ChandoanPhu AS NVARCHAR(MAX)), CAST(ChandoanKhac AS NVARCHAR(MAX))
    FROM SHPT_PhongKham.dbo.BN_Master src
    WHERE Sovaovien IS NOT NULL
      AND NOT EXISTS (SELECT 1 FROM [Clinical].[EncounterDiagnosis] d WHERE d.EncounterCode = CAST(src.Sovaovien AS NVARCHAR(50)));
    SET @Rows = @@ROWCOUNT;
    INSERT INTO [Legacy].[ImportLog](StepName, SourceTable, TargetTable, RowsInserted, Status)
    VALUES(N'Import Encounter Diagnosis', N'SHPT_PhongKham.dbo.BN_Master', N'Clinical.EncounterDiagnosis', @Rows, N'Success');

    INSERT INTO [Billing].[EncounterBillingSummary]
    (
        EncounterCode, TotalCost, TotalPaid, AdvanceAmount, DiscountAmount, InsurancePaidAmount
    )
    SELECT
        CAST(Sovaovien AS NVARCHAR(50)),
        TRY_CONVERT(DECIMAL(18,2), Tongchiphi),
        TRY_CONVERT(DECIMAL(18,2), Tongthu),
        TRY_CONVERT(DECIMAL(18,2), Tamung),
        TRY_CONVERT(DECIMAL(18,2), Giam),
        TRY_CONVERT(DECIMAL(18,2), BHYTTT)
    FROM SHPT_PhongKham.dbo.BN_Master src
    WHERE Sovaovien IS NOT NULL
      AND NOT EXISTS (SELECT 1 FROM [Billing].[EncounterBillingSummary] b WHERE b.EncounterCode = CAST(src.Sovaovien AS NVARCHAR(50)));
    SET @Rows = @@ROWCOUNT;
    INSERT INTO [Legacy].[ImportLog](StepName, SourceTable, TargetTable, RowsInserted, Status)
    VALUES(N'Import Billing Summary', N'SHPT_PhongKham.dbo.BN_Master', N'Billing.EncounterBillingSummary', @Rows, N'Success');

    INSERT INTO [Legacy].[RawLegacyData](LegacyDatabase, LegacyTable, LegacyKey, TargetSchema, TargetTable, RawColumnName, RawData, Note)
    SELECT N'SHPT_PhongKham', N'BN_Master', CAST(Sovaovien AS NVARCHAR(250)), N'Billing', N'EncounterBillingSummary', N'DsTongthu', CAST(DsTongthu AS VARBINARY(MAX)), N'Serialized payment summary'
    FROM SHPT_PhongKham.dbo.BN_Master WHERE DsTongthu IS NOT NULL
    UNION ALL
    SELECT N'SHPT_PhongKham', N'BN_Master', CAST(Sovaovien AS NVARCHAR(250)), N'Billing', N'EncounterBillingSummary', N'DSDichvu', CAST(DSDichvu AS VARBINARY(MAX)), N'Serialized billing services'
    FROM SHPT_PhongKham.dbo.BN_Master WHERE DSDichvu IS NOT NULL
    UNION ALL
    SELECT N'SHPT_PhongKham', N'BN_Master', CAST(Sovaovien AS NVARCHAR(250)), N'Billing', N'EncounterBillingSummary', N'DSThuoc', CAST(DSThuoc AS VARBINARY(MAX)), N'Serialized billing drugs'
    FROM SHPT_PhongKham.dbo.BN_Master WHERE DSThuoc IS NOT NULL;
END
ELSE
BEGIN
    INSERT INTO [Legacy].[ImportLog](StepName, SourceTable, TargetTable, RowsInserted, Status, Message)
    VALUES(N'Import Encounters', N'SHPT_PhongKham.dbo.BN_Master', N'Core.Encounter', 0, N'Skipped', N'Source table not found');
END
GO

DECLARE @Rows INT;
/* 3. Medical Record: SHPT_PhongKham.dbo.Noitru_HSBA if exists */
IF OBJECT_ID(N'SHPT_PhongKham.dbo.Noitru_HSBA', N'U') IS NOT NULL
BEGIN
    INSERT INTO [Clinical].[MedicalRecord]
    (
        MedicalRecordNumber, PatientCode, EncounterCode, AdmissionNumber, Status, MedicalRecordType,
        AdmissionDepartment, TreatmentDepartment, AdmissionDiagnosis, DischargeDiagnosis,
        LegacyDatabase, LegacyTable
    )
    SELECT
        CAST(Sonhapvien AS NVARCHAR(100)), -- Source has no MaBenhan; use Sonhapvien
        CAST(MaBenhnhan AS NVARCHAR(50)),
        CAST(Sonhapvien AS NVARCHAR(50)),
        CAST(Sonhapvien AS NVARCHAR(100)),
        CAST(Trangthai AS NVARCHAR(100)),
        CAST(LoaiBenhAn AS NVARCHAR(100)),
        CAST(Khoavaovien AS NVARCHAR(250)),
        CAST(Khoadieutri AS NVARCHAR(250)),
        CAST(Chandoan_Vaovien AS NVARCHAR(MAX)),
        CAST(Chandoan_Ravien AS NVARCHAR(MAX)),
        N'SHPT_PhongKham', N'Noitru_HSBA'
    FROM SHPT_PhongKham.dbo.Noitru_HSBA src
    WHERE NOT EXISTS (SELECT 1 FROM [Clinical].[MedicalRecord] mr WHERE mr.MedicalRecordNumber = CAST(src.Sonhapvien AS NVARCHAR(100)));
    SET @Rows = @@ROWCOUNT;
    INSERT INTO [Legacy].[ImportLog](StepName, SourceTable, TargetTable, RowsInserted, Status)
    VALUES(N'Import Medical Records', N'SHPT_PhongKham.dbo.Noitru_HSBA', N'Clinical.MedicalRecord', @Rows, N'Success');
END
ELSE
BEGIN
    INSERT INTO [Legacy].[ImportLog](StepName, SourceTable, TargetTable, RowsInserted, Status, Message)
    VALUES(N'Import Medical Records', N'SHPT_PhongKham.dbo.Noitru_HSBA', N'Clinical.MedicalRecord', 0, N'Skipped', N'Source table not found');
END
GO

DECLARE @Rows INT;
/* 4. Service Catalog */
IF OBJECT_ID(N'SHPT_PhongKham.dbo.DMDichvu', N'U') IS NOT NULL
BEGIN
    INSERT INTO [Svc].[ServiceCatalog](ServiceCode, ServiceGroupCode, AreaCode, BusinessUnitCode, Note, IsInactive, RawServiceInfo, RawPriceHistory)
    SELECT
        CAST(Ma AS NVARCHAR(50)),
        CAST(Nhom AS NVARCHAR(50)),
        CAST(KhuVuc AS NVARCHAR(100)),
        CAST(BUID AS NVARCHAR(100)),
        CAST(Ghichu AS NVARCHAR(1000)),
        ISNULL(TRY_CONVERT(BIT, Ngungtheodoi), 0),
        CAST(TTDichvu AS VARBINARY(MAX)),
        CAST(DienbienGia AS VARBINARY(MAX))
    FROM SHPT_PhongKham.dbo.DMDichvu src
    WHERE Ma IS NOT NULL AND Nhom IS NOT NULL
      AND NOT EXISTS (SELECT 1 FROM [Svc].[ServiceCatalog] sc WHERE sc.ServiceCode = CAST(src.Ma AS NVARCHAR(50)) AND sc.ServiceGroupCode = CAST(src.Nhom AS NVARCHAR(50)));
    SET @Rows = @@ROWCOUNT;
    INSERT INTO [Legacy].[ImportLog](StepName, SourceTable, TargetTable, RowsInserted, Status)
    VALUES(N'Import Service Catalog', N'SHPT_PhongKham.dbo.DMDichvu', N'Svc.ServiceCatalog', @Rows, N'Success');
END
ELSE
BEGIN
    INSERT INTO [Legacy].[ImportLog](StepName, SourceTable, TargetTable, RowsInserted, Status, Message)
    VALUES(N'Import Service Catalog', N'SHPT_PhongKham.dbo.DMDichvu', N'Svc.ServiceCatalog', 0, N'Skipped', N'Source table not found');
END
GO

DECLARE @Rows INT;
/* 5. Service Orders */
IF OBJECT_ID(N'SHPT_PhongKham.dbo.PhieuChidinhDV', N'U') IS NOT NULL
BEGIN
    INSERT INTO [Svc].[ServiceOrder]
    (
        LegacyOrderCode, OrderDate, PatientCode, EncounterCode, MedicalRecordNumber,
        OrderingDoctorCode, DepartmentCode, ClinicAreaCode, InsuranceApprovalCode, Status
    )
    SELECT
        CAST(Ma AS NVARCHAR(100)),
        TRY_CONVERT(DATETIME2(0), Ngaylap),
        CAST(MaBenhnhan AS NVARCHAR(50)),
        CAST(Sovaovien AS NVARCHAR(50)),
        CAST(MaBenhan AS NVARCHAR(100)),
        CAST(BsKham AS NVARCHAR(250)),
        CAST(Khoa AS NVARCHAR(250)),
        CAST(KhuKham AS NVARCHAR(100)),
        CAST(MaduyetBH AS NVARCHAR(100)),
        CAST(TrangThai AS NVARCHAR(100))
    FROM SHPT_PhongKham.dbo.PhieuChidinhDV;
    SET @Rows = @@ROWCOUNT;
    INSERT INTO [Legacy].[ImportLog](StepName, SourceTable, TargetTable, RowsInserted, Status)
    VALUES(N'Import Service Orders', N'SHPT_PhongKham.dbo.PhieuChidinhDV', N'Svc.ServiceOrder', @Rows, N'Success');
END
ELSE
BEGIN
    INSERT INTO [Legacy].[ImportLog](StepName, SourceTable, TargetTable, RowsInserted, Status, Message)
    VALUES(N'Import Service Orders', N'SHPT_PhongKham.dbo.PhieuChidinhDV', N'Svc.ServiceOrder', 0, N'Skipped', N'Source table not found');
END
GO

DECLARE @Rows INT;
IF OBJECT_ID(N'SHPT_PhongKham.dbo.BN_CTDichvu', N'U') IS NOT NULL
BEGIN
    INSERT INTO [Svc].[ServiceOrderItem]
    (
        LegacyServiceItemId, ServiceCode, PatientCode, EncounterCode, ServiceOrderLegacyKey,
        RegistrationKey, MedicalRecordKey, OrderedAt, CreatedDate, OrderingDoctorCode,
        PerformingDoctorCode, TechnicianCode, PerformingLocation, DepartmentCode,
        DepartmentName, PatientCategory, InsuranceApprovalCode, ServiceGroupCode,
        Status, ServiceType, PerformedAt, PaidAt, ResultReturnedAt, CancelledAt,
        StartedAt, MachineCode
    )
    SELECT
        CAST(ID AS NVARCHAR(100)), CAST(MaDV AS NVARCHAR(100)), CAST(MaBN AS NVARCHAR(50)), CAST(KeysDK AS NVARCHAR(50)),
        CAST(KeysPCD AS NVARCHAR(200)), CAST(KeysDK AS NVARCHAR(200)), CAST(KeysHSBA AS NVARCHAR(200)),
        TRY_CONVERT(DATETIME2(0), TGChidinh), TRY_CONVERT(DATETIME2(0), Ngaylap),
        CAST(BSChidinh AS NVARCHAR(250)), CAST(BSThuchien AS NVARCHAR(250)), CAST(Kythuatvien AS NVARCHAR(250)),
        CAST(Noithuchien AS NVARCHAR(250)), CAST(Makhoa AS NVARCHAR(100)), CAST(KhoaPhong AS NVARCHAR(250)),
        CAST(Doituong AS NVARCHAR(100)), CAST(MaduyetBH AS NVARCHAR(100)), CAST(Nhom AS NVARCHAR(100)),
        CAST(Trangthai AS NVARCHAR(100)), CAST(LoaiCLS AS NVARCHAR(100)),
        TRY_CONVERT(DATETIME2(0), TGThuchien), TRY_CONVERT(DATETIME2(0), TGThutien), TRY_CONVERT(DATETIME2(0), TGTraDV),
        TRY_CONVERT(DATETIME2(0), TGHuyChidinh), TRY_CONVERT(DATETIME2(0), TGBatdau), CAST(Mamay AS NVARCHAR(100))
    FROM SHPT_PhongKham.dbo.BN_CTDichvu;
    SET @Rows = @@ROWCOUNT;
    INSERT INTO [Legacy].[ImportLog](StepName, SourceTable, TargetTable, RowsInserted, Status)
    VALUES(N'Import Service Order Items', N'SHPT_PhongKham.dbo.BN_CTDichvu', N'Svc.ServiceOrderItem', @Rows, N'Success');
END
ELSE
BEGIN
    INSERT INTO [Legacy].[ImportLog](StepName, SourceTable, TargetTable, RowsInserted, Status, Message)
    VALUES(N'Import Service Order Items', N'SHPT_PhongKham.dbo.BN_CTDichvu', N'Svc.ServiceOrderItem', 0, N'Skipped', N'Source table not found');
END
GO

DECLARE @Rows INT;
/* 6. Lab */
IF OBJECT_ID(N'SHPT_PhongKham.dbo.XN_Order', N'U') IS NOT NULL
BEGIN
    INSERT INTO [Lab].[LabOrder]
    (
        LegacyLabOrderCode, OrderDate, PatientCode, EncounterCode, ClinicCode,
        OrderingDoctorCode, SpecimenId, OrderType, ClinicAreaCode,
        InsuranceApprovalCode, Status
    )
    SELECT
        CAST(Ma AS NVARCHAR(100)), TRY_CONVERT(DATETIME2(0), Ngay), CAST(Mabenhnhan AS NVARCHAR(50)),
        CAST(Sovaovien AS NVARCHAR(50)), CAST(MaPK AS NVARCHAR(100)), CAST(MaBS AS NVARCHAR(250)),
        CAST(SID AS NVARCHAR(100)), CAST(Loai AS NVARCHAR(100)), CAST(KhuKham AS NVARCHAR(100)),
        CAST(MaduyetBH AS NVARCHAR(100)), CAST(Trangthai AS NVARCHAR(100))
    FROM SHPT_PhongKham.dbo.XN_Order;
    SET @Rows = @@ROWCOUNT;
    INSERT INTO [Legacy].[ImportLog](StepName, SourceTable, TargetTable, RowsInserted, Status)
    VALUES(N'Import Lab Orders', N'SHPT_PhongKham.dbo.XN_Order', N'Lab.LabOrder', @Rows, N'Success');
END
ELSE
BEGIN
    INSERT INTO [Legacy].[ImportLog](StepName, SourceTable, TargetTable, RowsInserted, Status, Message)
    VALUES(N'Import Lab Orders', N'SHPT_PhongKham.dbo.XN_Order', N'Lab.LabOrder', 0, N'Skipped', N'Source table not found');
END
GO

DECLARE @Rows INT;
IF OBJECT_ID(N'SHPT_PhongKham.dbo.LIS_Result_Upload', N'U') IS NOT NULL
BEGIN
    INSERT INTO [Lab].[LabResult]
    (
        LegacyResultId, SpecimenId, LabOrderCode, PatientCode, LISServiceCode, HISServiceCode,
        TestName, ResultValue, Unit, ReferenceRange, ReferenceMin, ReferenceMax,
        AbnormalFlag, IsNormal, Comment, DoctorCode, UserCode, UploadedBy,
        UploadedAt, Barcode, IndicatorCode, IndicatorName, MachineCode
    )
    SELECT
        CAST(AutoID AS NVARCHAR(100)), CAST(SID AS NVARCHAR(100)), CAST(OrderID AS NVARCHAR(100)), CAST(PID AS NVARCHAR(50)),
        CAST(TestCode AS NVARCHAR(100)), CAST(TestCodeHIS AS NVARCHAR(100)), CAST(TestName AS NVARCHAR(500)),
        CAST(Result AS NVARCHAR(MAX)), CAST(Unit AS NVARCHAR(100)), CAST(NormalRange AS NVARCHAR(250)),
        CAST(NormalRangeMin AS NVARCHAR(100)), CAST(NormalRangeMax AS NVARCHAR(100)), CAST(Flag AS NVARCHAR(100)),
        CAST(Normal AS NVARCHAR(100)), CAST(Comment AS NVARCHAR(MAX)), CAST(DoctorID AS NVARCHAR(100)),
        CAST(UserID AS NVARCHAR(100)), CAST(UserUpL AS NVARCHAR(100)), TRY_CONVERT(DATETIME2(0), TimeUpL),
        CAST(Barcode AS NVARCHAR(100)), CAST(MA_CHI_SO AS NVARCHAR(100)), CAST(TEN_CHI_SO AS NVARCHAR(500)), CAST(MA_MAY AS NVARCHAR(100))
    FROM SHPT_PhongKham.dbo.LIS_Result_Upload;
    SET @Rows = @@ROWCOUNT;
    INSERT INTO [Legacy].[ImportLog](StepName, SourceTable, TargetTable, RowsInserted, Status)
    VALUES(N'Import Lab Results', N'SHPT_PhongKham.dbo.LIS_Result_Upload', N'Lab.LabResult', @Rows, N'Success');
END
ELSE
BEGIN
    INSERT INTO [Legacy].[ImportLog](StepName, SourceTable, TargetTable, RowsInserted, Status, Message)
    VALUES(N'Import Lab Results', N'SHPT_PhongKham.dbo.LIS_Result_Upload', N'Lab.LabResult', 0, N'Skipped', N'Source table not found');
END
GO

DECLARE @Rows INT;
/* 7. Pharmacy Master */
IF OBJECT_ID(N'SHPT_DanhMuc.dbo.DMHHDonVi', N'U') IS NOT NULL
BEGIN
    INSERT INTO [Pharmacy].[UnitOfMeasure](UnitCode, UnitName, Description, AreaCode, BusinessUnitCode)
    SELECT CAST(Ma AS NVARCHAR(100)), CAST(Ten AS NVARCHAR(250)), CAST(Diengiai AS NVARCHAR(1000)), CAST(KhuVuc AS NVARCHAR(100)), CAST(BUID AS NVARCHAR(100))
    FROM SHPT_DanhMuc.dbo.DMHHDonVi src
    WHERE Ma IS NOT NULL AND NOT EXISTS (SELECT 1 FROM [Pharmacy].[UnitOfMeasure] u WHERE u.UnitCode = CAST(src.Ma AS NVARCHAR(100)));
END
GO

DECLARE @Rows INT;
IF OBJECT_ID(N'SHPT_DanhMuc.dbo.DMHHNhomHH', N'U') IS NOT NULL
BEGIN
    INSERT INTO [Pharmacy].[ItemCategory](CategoryCode, CategoryName, Note, AlternativeName, AreaCode, BusinessUnitCode)
    SELECT CAST(Ma AS NVARCHAR(100)), CAST(Ten AS NVARCHAR(250)), CAST(Ghichu AS NVARCHAR(1000)), CAST(Tenkhac AS NVARCHAR(250)), CAST(KhuVuc AS NVARCHAR(100)), CAST(BUID AS NVARCHAR(100))
    FROM SHPT_DanhMuc.dbo.DMHHNhomHH src
    WHERE Ma IS NOT NULL AND NOT EXISTS (SELECT 1 FROM [Pharmacy].[ItemCategory] c WHERE c.CategoryCode = CAST(src.Ma AS NVARCHAR(100)));
END
GO

DECLARE @Rows INT;
IF OBJECT_ID(N'SHPT_DanhMuc.dbo.DMHHLoaiHH', N'U') IS NOT NULL
BEGIN
    INSERT INTO [Pharmacy].[ItemType](ItemTypeCode, ItemTypeName)
    SELECT CAST(Ma AS NVARCHAR(100)), CAST(Ten AS NVARCHAR(250))
    FROM SHPT_DanhMuc.dbo.DMHHLoaiHH src
    WHERE Ma IS NOT NULL AND NOT EXISTS (SELECT 1 FROM [Pharmacy].[ItemType] t WHERE t.ItemTypeCode = CAST(src.Ma AS NVARCHAR(100)));
END
GO

DECLARE @Rows INT;
IF OBJECT_ID(N'SHPT_DanhMuc.dbo.DMHHTenHH', N'U') IS NOT NULL
BEGIN
    INSERT INTO [Pharmacy].[Item]
    (
        ItemCode, ItemName, ActiveIngredient, Strength, PackageSpecification,
        RegistrationNumber, Manufacturer, CountryOfOrigin, UnitCode, ItemCategoryCode,
        SellingPrice, InsurancePrice, PurchasePrice, StorageCondition, IsPrescriptionDrug,
        ATCCode, SupplierCode
    )
    SELECT
        CAST(Ma AS NVARCHAR(100)) AS ItemCode,
        CAST(Ten AS NVARCHAR(500)) AS ItemName,
        CAST(NULL AS NVARCHAR(500)) AS ActiveIngredient,
        CAST(NULL AS NVARCHAR(250)) AS Strength,
        CAST(NULL AS NVARCHAR(500)) AS PackageSpecification,
        CAST(NULL AS NVARCHAR(250)) AS RegistrationNumber,
        CAST(NULL AS NVARCHAR(500)) AS Manufacturer,
        CAST(NULL AS NVARCHAR(250)) AS CountryOfOrigin,
        CAST(Donvi AS NVARCHAR(100)) AS UnitCode,
        CAST(Thuocnhom AS NVARCHAR(100)) AS ItemCategoryCode,
        TRY_CONVERT(DECIMAL(18,2), GiabanHT) AS SellingPrice,
        CAST(NULL AS DECIMAL(18,2)) AS InsurancePrice,
        TRY_CONVERT(DECIMAL(18,2), GiamuaHT) AS PurchasePrice,
        CAST(NULL AS NVARCHAR(500)) AS StorageCondition,
        CAST(NULL AS BIT) AS IsPrescriptionDrug,
        CAST(NULL AS NVARCHAR(100)) AS ATCCode,
        CAST(NULL AS NVARCHAR(100)) AS SupplierCode
    FROM SHPT_DanhMuc.dbo.DMHHTenHH src
    WHERE Ma IS NOT NULL AND NOT EXISTS (SELECT 1 FROM [Pharmacy].[Item] i WHERE i.ItemCode = CAST(src.Ma AS NVARCHAR(100)));
    SET @Rows = @@ROWCOUNT;
    INSERT INTO [Legacy].[ImportLog](StepName, SourceTable, TargetTable, RowsInserted, Status)
    VALUES(N'Import Pharmacy Items', N'SHPT_DanhMuc.dbo.DMHHTenHH', N'Pharmacy.Item', @Rows, N'Success');
END
ELSE
BEGIN
    INSERT INTO [Legacy].[ImportLog](StepName, SourceTable, TargetTable, RowsInserted, Status, Message)
    VALUES(N'Import Pharmacy Items', N'SHPT_DanhMuc.dbo.DMHHTenHH', N'Pharmacy.Item', 0, N'Skipped', N'Source table not found');
END
GO

DECLARE @Rows INT;
IF OBJECT_ID(N'SHPT_PhongKham.dbo.QLyToathuoc', N'U') IS NOT NULL
BEGIN
    INSERT INTO [Pharmacy].[Prescription]
    (
        LegacyPrescriptionCode, PrescriptionDate, PatientCode, EncounterCode, AdmissionNumber,
        DepartmentCode, PrescribingDoctorCode, PrescriptionType, RoomCode, ClinicAreaCode,
        VisitFormCode, InsuranceApprovalCode, Status
    )
    SELECT
        CAST(Ma AS NVARCHAR(100)), TRY_CONVERT(DATETIME2(0), Ngay), CAST(Mabenhnhan AS NVARCHAR(50)),
        CAST(Sovaovien AS NVARCHAR(50)), CAST(Sonhapvien AS NVARCHAR(100)), CAST(Khoa AS NVARCHAR(250)),
        CAST(BsKetoa AS NVARCHAR(250)), CAST(LoaiToathuoc AS NVARCHAR(100)), CAST(MaPhong AS NVARCHAR(100)),
        CAST(KhuKham AS NVARCHAR(100)), CAST(Maphieukham AS NVARCHAR(100)), CAST(MaduyetBH AS NVARCHAR(100)),
        CAST(Trangthai AS NVARCHAR(100))
    FROM SHPT_PhongKham.dbo.QLyToathuoc;
    SET @Rows = @@ROWCOUNT;
    INSERT INTO [Legacy].[ImportLog](StepName, SourceTable, TargetTable, RowsInserted, Status)
    VALUES(N'Import Prescriptions', N'SHPT_PhongKham.dbo.QLyToathuoc', N'Pharmacy.Prescription', @Rows, N'Success');
END
GO

DECLARE @Rows INT;
/* 8. Inventory / Billing / Accounting */
IF OBJECT_ID(N'SHPT_DanhMuc.dbo.DMKho', N'U') IS NOT NULL
BEGIN
    INSERT INTO [Inventory].[Warehouse](WarehouseCode, WarehouseName, AccountingCode, WarehouseType, AreaCode, BusinessUnitCode)
    SELECT CAST(Ma AS NVARCHAR(100)), CAST(Ten AS NVARCHAR(250)), CAST(TKKho AS NVARCHAR(100)), CAST(Thuoc AS NVARCHAR(100)), CAST(KhuVuc AS NVARCHAR(100)), CAST(BUID AS NVARCHAR(100))
    FROM SHPT_DanhMuc.dbo.DMKho src
    WHERE Ma IS NOT NULL AND NOT EXISTS (SELECT 1 FROM [Inventory].[Warehouse] w WHERE w.WarehouseCode = CAST(src.Ma AS NVARCHAR(100)));
END
GO

DECLARE @Rows INT;
IF OBJECT_ID(N'SHPT_DanhMuc.dbo.DMKeKho', N'U') IS NOT NULL
BEGIN
    INSERT INTO [Inventory].[WarehouseShelf](ShelfCode, ShelfName, WarehouseCode)
    SELECT CAST(Ma AS NVARCHAR(100)), CAST(Ten AS NVARCHAR(250)), CAST(NULL AS NVARCHAR(100)) AS WarehouseCode
    FROM SHPT_DanhMuc.dbo.DMKeKho;
END
GO

DECLARE @Rows INT;
IF OBJECT_ID(N'SHPT_KeToan.dbo.HH_TongHopTon', N'U') IS NOT NULL
BEGIN
    INSERT INTO [Inventory].[InventoryBalance]
    (
        ItemCode, WarehouseCode, AccountingMonth, OpeningQty, InQty, OutQty, ClosingQty, PhysicalQty, UnitCost, SellingPrice, InsurancePrice
    )
    SELECT
        CAST(MaHH AS NVARCHAR(100)), CAST(MaKho AS NVARCHAR(100)), CAST(ThangKT AS NVARCHAR(20)),
        TRY_CONVERT(DECIMAL(18,3), Tondau), TRY_CONVERT(DECIMAL(18,3), Nhap), TRY_CONVERT(DECIMAL(18,3), Xuat),
        TRY_CONVERT(DECIMAL(18,3), Toncuoi), TRY_CONVERT(DECIMAL(18,3), Tonthucte), TRY_CONVERT(DECIMAL(18,2), Dongia),
        TRY_CONVERT(DECIMAL(18,2), Giaban), TRY_CONVERT(DECIMAL(18,2), GiaBHYT)
    FROM SHPT_KeToan.dbo.HH_TongHopTon;
END
GO

DECLARE @Rows INT;
IF OBJECT_ID(N'SHPT_KeToan.dbo.CTKhoNhapKho', N'U') IS NOT NULL
BEGIN
    INSERT INTO [Inventory].[InventoryReceipt](ReceiptCode, ReceiptDate, WarehouseCode, Status)
    SELECT CONCAT(N'NK-', ROW_NUMBER() OVER (ORDER BY TRY_CONVERT(DATETIME2(0), Ngay), (SELECT NULL))), TRY_CONVERT(DATETIME2(0), Ngay), CAST(Makho AS NVARCHAR(100)), CAST(Trangthai AS NVARCHAR(100))
    FROM SHPT_KeToan.dbo.CTKhoNhapKho;
END
GO

DECLARE @Rows INT;
IF OBJECT_ID(N'SHPT_KeToan.dbo.CTKhoXuatKho', N'U') IS NOT NULL
BEGIN
    INSERT INTO [Inventory].[InventoryIssue](IssueCode, IssueDate, WarehouseCode, Status)
    SELECT CONCAT(N'XK-', ROW_NUMBER() OVER (ORDER BY TRY_CONVERT(DATETIME2(0), Ngay), (SELECT NULL))), TRY_CONVERT(DATETIME2(0), Ngay), CAST(Makho AS NVARCHAR(100)), CAST(Trangthai AS NVARCHAR(100))
    FROM SHPT_KeToan.dbo.CTKhoXuatKho;
END
GO

DECLARE @Rows INT;
IF OBJECT_ID(N'SHPT_KeToan.dbo.CTKhoChuyenKho', N'U') IS NOT NULL
BEGIN
    INSERT INTO [Inventory].[InventoryTransfer](TransferCode, TransferDate, RequestNumber, ApprovalNumber, Status, ApprovedAt)
    SELECT CONCAT(N'CK-', ROW_NUMBER() OVER (ORDER BY TRY_CONVERT(DATETIME2(0), Ngay), (SELECT NULL))), TRY_CONVERT(DATETIME2(0), Ngay), CAST(Sodenghi AS NVARCHAR(100)), CAST(Soduyet AS NVARCHAR(100)), CAST(Trangthai AS NVARCHAR(100)), TRY_CONVERT(DATETIME2(0), TGDuyet)
    FROM SHPT_KeToan.dbo.CTKhoChuyenKho;
END
GO

DECLARE @Rows INT;
IF OBJECT_ID(N'SHPT_KeToan.dbo.CTBHHoaDonBH', N'U') IS NOT NULL
BEGIN
    INSERT INTO [Billing].[Invoice](InvoiceNumber, InvoiceDate, VoucherNumber, AccountingNumber, AccountingDate, WarehouseCode, Status)
    SELECT CONCAT(N'HD-', ROW_NUMBER() OVER (ORDER BY TRY_CONVERT(DATETIME2(0), Ngay), (SELECT NULL))), TRY_CONVERT(DATETIME2(0), Ngay), CAST(SoCT AS NVARCHAR(100)), CAST(NULL AS NVARCHAR(100)) AS AccountingNumber, CAST(NULL AS DATETIME2(0)) AS AccountingDate, CAST(Makho AS NVARCHAR(100)), CAST(Trangthai AS NVARCHAR(100))
    FROM SHPT_KeToan.dbo.CTBHHoaDonBH;
END
GO

DECLARE @Rows INT;
IF OBJECT_ID(N'SHPT_KeToan.dbo.CTBHHangTraLai', N'U') IS NOT NULL
BEGIN
    INSERT INTO [Billing].[InvoiceReturn](ReturnNumber, ReturnDate, InvoiceNumber, Status)
    SELECT CONCAT(N'TL-', ROW_NUMBER() OVER (ORDER BY TRY_CONVERT(DATETIME2(0), Ngay), (SELECT NULL))), TRY_CONVERT(DATETIME2(0), Ngay), CAST(NULL AS NVARCHAR(100)) AS InvoiceNumber, CAST(Trangthai AS NVARCHAR(100))
    FROM SHPT_KeToan.dbo.CTBHHangTraLai;
END
GO

DECLARE @Rows INT;
IF OBJECT_ID(N'SHPT_DanhMuc.dbo.DMTaiKhoan', N'U') IS NOT NULL
BEGIN
    INSERT INTO [Accounting].[Account](AccountCode, AccountName, ParentAccount, AccountLevel, AccountGroup, AccountGroupCode)
    SELECT CAST(Sohieu AS NVARCHAR(100)), CAST(TenTK AS NVARCHAR(250)), CAST(ThuocTK AS NVARCHAR(100)), TRY_CONVERT(INT, Capdo), CAST(NhomTK AS NVARCHAR(100)), CAST(MaNhomTK AS NVARCHAR(100))
    FROM SHPT_DanhMuc.dbo.DMTaiKhoan src
    WHERE Sohieu IS NOT NULL AND NOT EXISTS (SELECT 1 FROM [Accounting].[Account] a WHERE a.AccountCode = CAST(src.Sohieu AS NVARCHAR(100)));
END
GO

DECLARE @Rows INT;
/* 9. Build Provider and Department master from transactional data */
INSERT INTO [Master].[Department](DepartmentName, LegacySource)
SELECT x.DepartmentName, MIN(x.LegacySource) AS LegacySource
FROM
(
    SELECT NULLIF(DepartmentName, N'') AS DepartmentName, N'Core.Encounter.DepartmentName' AS LegacySource FROM [Core].[Encounter]
    UNION ALL
    SELECT NULLIF(DepartmentName, N''), N'Svc.ServiceOrderItem.DepartmentName' FROM [Svc].[ServiceOrderItem]
    UNION ALL
    SELECT NULLIF(DepartmentCode, N''), N'Svc.ServiceOrder.DepartmentCode' FROM [Svc].[ServiceOrder]
    UNION ALL
    SELECT NULLIF(DepartmentCode, N''), N'Pharmacy.Prescription.DepartmentCode' FROM [Pharmacy].[Prescription]
) x
WHERE x.DepartmentName IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM [Master].[Department] d WHERE d.DepartmentName = x.DepartmentName)
GROUP BY x.DepartmentName;
GO

DECLARE @Rows INT;
INSERT INTO [Master].[Provider](ProviderName, ProviderType, DepartmentName, LegacySource)
SELECT x.ProviderName, x.ProviderType, MIN(x.DepartmentName) AS DepartmentName, MIN(x.LegacySource) AS LegacySource
FROM
(
    SELECT NULLIF(DoctorName, N'') AS ProviderName, N'Doctor' AS ProviderType, DepartmentName AS DepartmentName, N'Core.Encounter.DoctorName' AS LegacySource FROM [Core].[Encounter]
    UNION ALL
    SELECT NULLIF(OrderingDoctorCode, N''), N'Doctor', DepartmentName, N'Svc.ServiceOrderItem.OrderingDoctorCode' FROM [Svc].[ServiceOrderItem]
    UNION ALL
    SELECT NULLIF(PerformingDoctorCode, N''), N'Doctor', DepartmentName, N'Svc.ServiceOrderItem.PerformingDoctorCode' FROM [Svc].[ServiceOrderItem]
    UNION ALL
    SELECT NULLIF(TechnicianCode, N''), N'Technician', DepartmentName, N'Svc.ServiceOrderItem.TechnicianCode' FROM [Svc].[ServiceOrderItem]
    UNION ALL
    SELECT NULLIF(PrescribingDoctorCode, N''), N'Doctor', DepartmentCode, N'Pharmacy.Prescription.PrescribingDoctorCode' FROM [Pharmacy].[Prescription]
    UNION ALL
    SELECT NULLIF(OrderingDoctorCode, N''), N'Doctor', CAST(NULL AS NVARCHAR(250)) AS DepartmentName, N'Lab.LabOrder.OrderingDoctorCode' FROM [Lab].[LabOrder]
) x
WHERE x.ProviderName IS NOT NULL
  AND NOT EXISTS (
      SELECT 1
      FROM [Master].[Provider] p
      WHERE p.ProviderName = x.ProviderName
        AND ISNULL(p.ProviderType, N'') = ISNULL(x.ProviderType, N'')
  )
GROUP BY x.ProviderName, x.ProviderType;
GO

PRINT 'Import completed. Run 03_Validation_Queries.sql and 04_ExecutiveOverview_KPI_Evidence.sql next.';
GO
