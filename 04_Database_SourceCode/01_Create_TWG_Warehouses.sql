USE [master];
GO

IF DB_ID(N'TWG_Warehouses') IS NULL
BEGIN
    CREATE DATABASE [TWG_Warehouses];
END
GO

USE [TWG_Warehouses];
GO

CREATE SCHEMA [Master];
GO
CREATE SCHEMA [Core];
GO
CREATE SCHEMA [Clinical];
GO
CREATE SCHEMA [Svc];
GO
CREATE SCHEMA [Lab];
GO
CREATE SCHEMA [Pharmacy];
GO
CREATE SCHEMA [Billing];
GO
CREATE SCHEMA [Inventory];
GO
CREATE SCHEMA [Accounting];
GO
CREATE SCHEMA [Legacy];
GO

CREATE TABLE [Master].[Patient]
(
    [PatientId] BIGINT IDENTITY(1,1) NOT NULL CONSTRAINT [PK_Patient] PRIMARY KEY,
    [PatientCode] NVARCHAR(50) NOT NULL,
    [FullName] NVARCHAR(250) NULL,
    [DateOfBirth] DATE NULL,
    [BirthYear] INT NULL,
    [Gender] NVARCHAR(50) NULL,
    [IdentityNumber] NVARCHAR(100) NULL,
    [PhoneNumber] NVARCHAR(100) NULL,
    [Email] NVARCHAR(250) NULL,
    [Address] NVARCHAR(1000) NULL,
    [CityCode] NVARCHAR(50) NULL,
    [LegacyDatabase] NVARCHAR(128) NULL,
    [LegacyTable] NVARCHAR(128) NULL,
    [CreatedAt] DATETIME2(0) NOT NULL CONSTRAINT [DF_Patient_CreatedAt] DEFAULT SYSUTCDATETIME(),
    CONSTRAINT [UX_Patient_PatientCode] UNIQUE ([PatientCode])
);
GO

CREATE TABLE [Master].[Department]
(
    [DepartmentId] BIGINT IDENTITY(1,1) NOT NULL CONSTRAINT [PK_Department] PRIMARY KEY,
    [DepartmentCode] NVARCHAR(100) NULL,
    [DepartmentName] NVARCHAR(250) NOT NULL,
    [LegacySource] NVARCHAR(250) NULL,
    [CreatedAt] DATETIME2(0) NOT NULL CONSTRAINT [DF_Department_CreatedAt] DEFAULT SYSUTCDATETIME()
);
GO
CREATE UNIQUE INDEX [UX_Department_Name] ON [Master].[Department]([DepartmentName]);
GO

CREATE TABLE [Master].[Provider]
(
    [ProviderId] BIGINT IDENTITY(1,1) NOT NULL CONSTRAINT [PK_Provider] PRIMARY KEY,
    [ProviderCode] NVARCHAR(100) NULL,
    [ProviderName] NVARCHAR(250) NOT NULL,
    [ProviderType] NVARCHAR(100) NULL,
    [DepartmentName] NVARCHAR(250) NULL,
    [LegacySource] NVARCHAR(250) NULL,
    [CreatedAt] DATETIME2(0) NOT NULL CONSTRAINT [DF_Provider_CreatedAt] DEFAULT SYSUTCDATETIME()
);
GO
CREATE INDEX [IX_Provider_Name] ON [Master].[Provider]([ProviderName]);
GO

CREATE TABLE [Core].[Encounter]
(
    [EncounterId] BIGINT IDENTITY(1,1) NOT NULL CONSTRAINT [PK_Encounter] PRIMARY KEY,
    [EncounterCode] NVARCHAR(50) NOT NULL,
    [PatientCode] NVARCHAR(50) NULL,
    [EncounterDate] DATE NULL,
    [AdmissionTime] DATETIME2(0) NULL,
    [DischargeTime] DATETIME2(0) NULL,
    [EncounterType] NVARCHAR(100) NULL,
    [PatientCategoryCode] NVARCHAR(100) NULL,
    [HasInsurance] BIT NULL,
    [DepartmentName] NVARCHAR(250) NULL,
    [DoctorName] NVARCHAR(250) NULL,
    [Status] NVARCHAR(100) NULL,
    [QueueNumber] NVARCHAR(50) NULL,
    [Note] NVARCHAR(1000) NULL,
    [LegacyDatabase] NVARCHAR(128) NULL,
    [LegacyTable] NVARCHAR(128) NULL,
    [CreatedAt] DATETIME2(0) NOT NULL CONSTRAINT [DF_Encounter_CreatedAt] DEFAULT SYSUTCDATETIME(),
    CONSTRAINT [UX_Encounter_EncounterCode] UNIQUE ([EncounterCode])
);
GO
CREATE INDEX [IX_Encounter_Date] ON [Core].[Encounter]([EncounterDate]);
GO
CREATE INDEX [IX_Encounter_Department] ON [Core].[Encounter]([DepartmentName]);
GO
CREATE INDEX [IX_Encounter_PatientCode] ON [Core].[Encounter]([PatientCode]);
GO

CREATE TABLE [Clinical].[EncounterClinical]
(
    [EncounterClinicalId] BIGINT IDENTITY(1,1) NOT NULL CONSTRAINT [PK_EncounterClinical] PRIMARY KEY,
    [EncounterCode] NVARCHAR(50) NOT NULL,
    [ChiefComplaint] NVARCHAR(MAX) NULL,
    [ClinicalSymptoms] NVARCHAR(MAX) NULL,
    [CreatedAt] DATETIME2(0) NOT NULL CONSTRAINT [DF_EncounterClinical_CreatedAt] DEFAULT SYSUTCDATETIME()
);
GO

CREATE TABLE [Clinical].[EncounterDiagnosis]
(
    [EncounterDiagnosisId] BIGINT IDENTITY(1,1) NOT NULL CONSTRAINT [PK_EncounterDiagnosis] PRIMARY KEY,
    [EncounterCode] NVARCHAR(50) NOT NULL,
    [PrimaryDiagnosisText] NVARCHAR(MAX) NULL,
    [SecondaryDiagnosisText] NVARCHAR(MAX) NULL,
    [OtherDiagnosisText] NVARCHAR(MAX) NULL,
    [CreatedAt] DATETIME2(0) NOT NULL CONSTRAINT [DF_EncounterDiagnosis_CreatedAt] DEFAULT SYSUTCDATETIME()
);
GO

CREATE TABLE [Clinical].[MedicalRecord]
(
    [MedicalRecordId] BIGINT IDENTITY(1,1) NOT NULL CONSTRAINT [PK_MedicalRecord] PRIMARY KEY,
    [MedicalRecordNumber] NVARCHAR(100) NULL,
    [PatientCode] NVARCHAR(50) NULL,
    [EncounterCode] NVARCHAR(50) NULL,
    [AdmissionNumber] NVARCHAR(100) NULL,
    [Status] NVARCHAR(100) NULL,
    [MedicalRecordType] NVARCHAR(100) NULL,
    [AdmissionDepartment] NVARCHAR(250) NULL,
    [TreatmentDepartment] NVARCHAR(250) NULL,
    [AdmissionDiagnosis] NVARCHAR(MAX) NULL,
    [DischargeDiagnosis] NVARCHAR(MAX) NULL,
    [LegacyDatabase] NVARCHAR(128) NULL,
    [LegacyTable] NVARCHAR(128) NULL,
    [CreatedAt] DATETIME2(0) NOT NULL CONSTRAINT [DF_MedicalRecord_CreatedAt] DEFAULT SYSUTCDATETIME()
);
GO

CREATE TABLE [Svc].[ServiceCatalog]
(
    [ServiceCatalogId] BIGINT IDENTITY(1,1) NOT NULL CONSTRAINT [PK_ServiceCatalog] PRIMARY KEY,
    [ServiceCode] NVARCHAR(50) NOT NULL,
    [ServiceGroupCode] NVARCHAR(50) NOT NULL,
    [ServiceName] NVARCHAR(500) NULL,
    [AreaCode] NVARCHAR(100) NULL,
    [BusinessUnitCode] NVARCHAR(100) NULL,
    [Note] NVARCHAR(1000) NULL,
    [IsInactive] BIT NOT NULL CONSTRAINT [DF_ServiceCatalog_IsInactive] DEFAULT 0,
    [RawServiceInfo] VARBINARY(MAX) NULL,
    [RawPriceHistory] VARBINARY(MAX) NULL,
    [CreatedAt] DATETIME2(0) NOT NULL CONSTRAINT [DF_ServiceCatalog_CreatedAt] DEFAULT SYSUTCDATETIME(),
    CONSTRAINT [UX_ServiceCatalog_CodeGroup] UNIQUE ([ServiceCode], [ServiceGroupCode])
);
GO

CREATE TABLE [Svc].[ServiceOrder]
(
    [ServiceOrderId] BIGINT IDENTITY(1,1) NOT NULL CONSTRAINT [PK_ServiceOrder] PRIMARY KEY,
    [LegacyOrderCode] NVARCHAR(100) NULL,
    [OrderDate] DATETIME2(0) NULL,
    [PatientCode] NVARCHAR(50) NULL,
    [EncounterCode] NVARCHAR(50) NULL,
    [MedicalRecordNumber] NVARCHAR(100) NULL,
    [OrderingDoctorCode] NVARCHAR(250) NULL,
    [DepartmentCode] NVARCHAR(250) NULL,
    [ClinicAreaCode] NVARCHAR(100) NULL,
    [InsuranceApprovalCode] NVARCHAR(100) NULL,
    [Status] NVARCHAR(100) NULL,
    [CreatedAt] DATETIME2(0) NOT NULL CONSTRAINT [DF_ServiceOrder_CreatedAt] DEFAULT SYSUTCDATETIME()
);
GO
CREATE INDEX [IX_ServiceOrder_Encounter] ON [Svc].[ServiceOrder]([EncounterCode]);
GO

CREATE TABLE [Svc].[ServiceOrderItem]
(
    [ServiceOrderItemId] BIGINT IDENTITY(1,1) NOT NULL CONSTRAINT [PK_ServiceOrderItem] PRIMARY KEY,
    [LegacyServiceItemId] NVARCHAR(100) NULL,
    [ServiceCode] NVARCHAR(100) NULL,
    [PatientCode] NVARCHAR(50) NULL,
    [EncounterCode] NVARCHAR(50) NULL,
    [ServiceOrderLegacyKey] NVARCHAR(200) NULL,
    [RegistrationKey] NVARCHAR(200) NULL,
    [MedicalRecordKey] NVARCHAR(200) NULL,
    [OrderedAt] DATETIME2(0) NULL,
    [CreatedDate] DATETIME2(0) NULL,
    [OrderingDoctorCode] NVARCHAR(250) NULL,
    [PerformingDoctorCode] NVARCHAR(250) NULL,
    [TechnicianCode] NVARCHAR(250) NULL,
    [PerformingLocation] NVARCHAR(250) NULL,
    [DepartmentCode] NVARCHAR(100) NULL,
    [DepartmentName] NVARCHAR(250) NULL,
    [PatientCategory] NVARCHAR(100) NULL,
    [InsuranceApprovalCode] NVARCHAR(100) NULL,
    [ServiceGroupCode] NVARCHAR(100) NULL,
    [Status] NVARCHAR(100) NULL,
    [ServiceType] NVARCHAR(100) NULL,
    [PerformedAt] DATETIME2(0) NULL,
    [PaidAt] DATETIME2(0) NULL,
    [ResultReturnedAt] DATETIME2(0) NULL,
    [CancelledAt] DATETIME2(0) NULL,
    [StartedAt] DATETIME2(0) NULL,
    [MachineCode] NVARCHAR(100) NULL,
    [CreatedAt] DATETIME2(0) NOT NULL CONSTRAINT [DF_ServiceOrderItem_CreatedAt] DEFAULT SYSUTCDATETIME()
);
GO
CREATE INDEX [IX_ServiceOrderItem_ServiceCode] ON [Svc].[ServiceOrderItem]([ServiceCode]);
GO
CREATE INDEX [IX_ServiceOrderItem_Department] ON [Svc].[ServiceOrderItem]([DepartmentName]);
GO

CREATE TABLE [Lab].[LabOrder]
(
    [LabOrderId] BIGINT IDENTITY(1,1) NOT NULL CONSTRAINT [PK_LabOrder] PRIMARY KEY,
    [LegacyLabOrderCode] NVARCHAR(100) NULL,
    [OrderDate] DATETIME2(0) NULL,
    [PatientCode] NVARCHAR(50) NULL,
    [EncounterCode] NVARCHAR(50) NULL,
    [ClinicCode] NVARCHAR(100) NULL,
    [OrderingDoctorCode] NVARCHAR(250) NULL,
    [SpecimenId] NVARCHAR(100) NULL,
    [OrderType] NVARCHAR(100) NULL,
    [ClinicAreaCode] NVARCHAR(100) NULL,
    [InsuranceApprovalCode] NVARCHAR(100) NULL,
    [Status] NVARCHAR(100) NULL,
    [CreatedAt] DATETIME2(0) NOT NULL CONSTRAINT [DF_LabOrder_CreatedAt] DEFAULT SYSUTCDATETIME()
);
GO
CREATE INDEX [IX_LabOrder_Specimen] ON [Lab].[LabOrder]([SpecimenId]);
GO

CREATE TABLE [Lab].[LabResult]
(
    [LabResultId] BIGINT IDENTITY(1,1) NOT NULL CONSTRAINT [PK_LabResult] PRIMARY KEY,
    [LegacyResultId] NVARCHAR(100) NULL,
    [SpecimenId] NVARCHAR(100) NULL,
    [LabOrderCode] NVARCHAR(100) NULL,
    [PatientCode] NVARCHAR(50) NULL,
    [LISServiceCode] NVARCHAR(100) NULL,
    [HISServiceCode] NVARCHAR(100) NULL,
    [TestName] NVARCHAR(500) NULL,
    [ResultValue] NVARCHAR(MAX) NULL,
    [Unit] NVARCHAR(100) NULL,
    [ReferenceRange] NVARCHAR(250) NULL,
    [ReferenceMin] NVARCHAR(100) NULL,
    [ReferenceMax] NVARCHAR(100) NULL,
    [AbnormalFlag] NVARCHAR(100) NULL,
    [IsNormal] NVARCHAR(100) NULL,
    [Comment] NVARCHAR(MAX) NULL,
    [DoctorCode] NVARCHAR(100) NULL,
    [UserCode] NVARCHAR(100) NULL,
    [UploadedBy] NVARCHAR(100) NULL,
    [UploadedAt] DATETIME2(0) NULL,
    [Barcode] NVARCHAR(100) NULL,
    [IndicatorCode] NVARCHAR(100) NULL,
    [IndicatorName] NVARCHAR(500) NULL,
    [MachineCode] NVARCHAR(100) NULL,
    [CreatedAt] DATETIME2(0) NOT NULL CONSTRAINT [DF_LabResult_CreatedAt] DEFAULT SYSUTCDATETIME()
);
GO

CREATE TABLE [Pharmacy].[UnitOfMeasure]
(
    [UnitOfMeasureId] BIGINT IDENTITY(1,1) NOT NULL CONSTRAINT [PK_UnitOfMeasure] PRIMARY KEY,
    [UnitCode] NVARCHAR(100) NOT NULL,
    [UnitName] NVARCHAR(250) NULL,
    [Description] NVARCHAR(1000) NULL,
    [AreaCode] NVARCHAR(100) NULL,
    [BusinessUnitCode] NVARCHAR(100) NULL,
    CONSTRAINT [UX_UnitOfMeasure_Code] UNIQUE ([UnitCode])
);
GO

CREATE TABLE [Pharmacy].[ItemCategory]
(
    [ItemCategoryId] BIGINT IDENTITY(1,1) NOT NULL CONSTRAINT [PK_ItemCategory] PRIMARY KEY,
    [CategoryCode] NVARCHAR(100) NOT NULL,
    [CategoryName] NVARCHAR(250) NULL,
    [Note] NVARCHAR(1000) NULL,
    [AlternativeName] NVARCHAR(250) NULL,
    [AreaCode] NVARCHAR(100) NULL,
    [BusinessUnitCode] NVARCHAR(100) NULL,
    CONSTRAINT [UX_ItemCategory_Code] UNIQUE ([CategoryCode])
);
GO

CREATE TABLE [Pharmacy].[ItemType]
(
    [ItemTypeId] BIGINT IDENTITY(1,1) NOT NULL CONSTRAINT [PK_ItemType] PRIMARY KEY,
    [ItemTypeCode] NVARCHAR(100) NOT NULL,
    [ItemTypeName] NVARCHAR(250) NULL,
    CONSTRAINT [UX_ItemType_Code] UNIQUE ([ItemTypeCode])
);
GO

CREATE TABLE [Pharmacy].[Item]
(
    [ItemId] BIGINT IDENTITY(1,1) NOT NULL CONSTRAINT [PK_Item] PRIMARY KEY,
    [ItemCode] NVARCHAR(100) NOT NULL,
    [ItemName] NVARCHAR(500) NULL,
    [ActiveIngredient] NVARCHAR(500) NULL,
    [Strength] NVARCHAR(250) NULL,
    [PackageSpecification] NVARCHAR(500) NULL,
    [RegistrationNumber] NVARCHAR(250) NULL,
    [Manufacturer] NVARCHAR(500) NULL,
    [CountryOfOrigin] NVARCHAR(250) NULL,
    [UnitCode] NVARCHAR(100) NULL,
    [ItemCategoryCode] NVARCHAR(100) NULL,
    [SellingPrice] DECIMAL(18,2) NULL,
    [InsurancePrice] DECIMAL(18,2) NULL,
    [PurchasePrice] DECIMAL(18,2) NULL,
    [StorageCondition] NVARCHAR(500) NULL,
    [IsPrescriptionDrug] BIT NULL,
    [ATCCode] NVARCHAR(100) NULL,
    [SupplierCode] NVARCHAR(100) NULL,
    [CreatedAt] DATETIME2(0) NOT NULL CONSTRAINT [DF_Item_CreatedAt] DEFAULT SYSUTCDATETIME(),
    CONSTRAINT [UX_Item_Code] UNIQUE ([ItemCode])
);
GO

CREATE TABLE [Pharmacy].[Prescription]
(
    [PrescriptionId] BIGINT IDENTITY(1,1) NOT NULL CONSTRAINT [PK_Prescription] PRIMARY KEY,
    [LegacyPrescriptionCode] NVARCHAR(100) NULL,
    [PrescriptionDate] DATETIME2(0) NULL,
    [PatientCode] NVARCHAR(50) NULL,
    [EncounterCode] NVARCHAR(50) NULL,
    [AdmissionNumber] NVARCHAR(100) NULL,
    [DepartmentCode] NVARCHAR(250) NULL,
    [PrescribingDoctorCode] NVARCHAR(250) NULL,
    [PrescriptionType] NVARCHAR(100) NULL,
    [RoomCode] NVARCHAR(100) NULL,
    [ClinicAreaCode] NVARCHAR(100) NULL,
    [VisitFormCode] NVARCHAR(100) NULL,
    [InsuranceApprovalCode] NVARCHAR(100) NULL,
    [Status] NVARCHAR(100) NULL,
    [CreatedAt] DATETIME2(0) NOT NULL CONSTRAINT [DF_Prescription_CreatedAt] DEFAULT SYSUTCDATETIME()
);
GO

CREATE TABLE [Pharmacy].[PriceHistory]
(
    [PriceHistoryId] BIGINT IDENTITY(1,1) NOT NULL CONSTRAINT [PK_PriceHistory] PRIMARY KEY,
    [ItemOrServiceCode] NVARCHAR(100) NULL,
    [EffectiveFrom] DATE NULL,
    [EffectiveTo] DATE NULL,
    [PatientCategory] NVARCHAR(100) NULL,
    [InsuranceCompany] NVARCHAR(250) NULL,
    [Note] NVARCHAR(1000) NULL,
    [CreatedAt] DATETIME2(0) NOT NULL CONSTRAINT [DF_PriceHistory_CreatedAt] DEFAULT SYSUTCDATETIME()
);
GO

CREATE TABLE [Billing].[EncounterBillingSummary]
(
    [EncounterBillingSummaryId] BIGINT IDENTITY(1,1) NOT NULL CONSTRAINT [PK_EncounterBillingSummary] PRIMARY KEY,
    [EncounterCode] NVARCHAR(50) NOT NULL,
    [TotalCost] DECIMAL(18,2) NULL,
    [TotalPaid] DECIMAL(18,2) NULL,
    [AdvanceAmount] DECIMAL(18,2) NULL,
    [DiscountAmount] DECIMAL(18,2) NULL,
    [InsurancePaidAmount] DECIMAL(18,2) NULL,
    [CreatedAt] DATETIME2(0) NOT NULL CONSTRAINT [DF_EncounterBillingSummary_CreatedAt] DEFAULT SYSUTCDATETIME()
);
GO
CREATE INDEX [IX_Billing_EncounterCode] ON [Billing].[EncounterBillingSummary]([EncounterCode]);
GO

CREATE TABLE [Billing].[Invoice]
(
    [InvoiceId] BIGINT IDENTITY(1,1) NOT NULL CONSTRAINT [PK_Invoice] PRIMARY KEY,
    [InvoiceNumber] NVARCHAR(100) NULL,
    [InvoiceDate] DATETIME2(0) NULL,
    [VoucherNumber] NVARCHAR(100) NULL,
    [AccountingNumber] NVARCHAR(100) NULL,
    [AccountingDate] DATETIME2(0) NULL,
    [WarehouseCode] NVARCHAR(100) NULL,
    [Status] NVARCHAR(100) NULL,
    [CreatedAt] DATETIME2(0) NOT NULL CONSTRAINT [DF_Invoice_CreatedAt] DEFAULT SYSUTCDATETIME()
);
GO

CREATE TABLE [Billing].[InvoiceReturn]
(
    [InvoiceReturnId] BIGINT IDENTITY(1,1) NOT NULL CONSTRAINT [PK_InvoiceReturn] PRIMARY KEY,
    [ReturnNumber] NVARCHAR(100) NULL,
    [ReturnDate] DATETIME2(0) NULL,
    [InvoiceNumber] NVARCHAR(100) NULL,
    [Status] NVARCHAR(100) NULL,
    [CreatedAt] DATETIME2(0) NOT NULL CONSTRAINT [DF_InvoiceReturn_CreatedAt] DEFAULT SYSUTCDATETIME()
);
GO

CREATE TABLE [Inventory].[Warehouse]
(
    [WarehouseId] BIGINT IDENTITY(1,1) NOT NULL CONSTRAINT [PK_Warehouse] PRIMARY KEY,
    [WarehouseCode] NVARCHAR(100) NOT NULL,
    [WarehouseName] NVARCHAR(250) NULL,
    [AccountingCode] NVARCHAR(100) NULL,
    [WarehouseType] NVARCHAR(100) NULL,
    [AreaCode] NVARCHAR(100) NULL,
    [BusinessUnitCode] NVARCHAR(100) NULL,
    CONSTRAINT [UX_Warehouse_Code] UNIQUE ([WarehouseCode])
);
GO

CREATE TABLE [Inventory].[WarehouseShelf]
(
    [WarehouseShelfId] BIGINT IDENTITY(1,1) NOT NULL CONSTRAINT [PK_WarehouseShelf] PRIMARY KEY,
    [ShelfCode] NVARCHAR(100) NULL,
    [ShelfName] NVARCHAR(250) NULL,
    [WarehouseCode] NVARCHAR(100) NULL
);
GO

CREATE TABLE [Inventory].[InventoryReceipt]
(
    [InventoryReceiptId] BIGINT IDENTITY(1,1) NOT NULL CONSTRAINT [PK_InventoryReceipt] PRIMARY KEY,
    [ReceiptCode] NVARCHAR(100) NULL,
    [ReceiptDate] DATETIME2(0) NULL,
    [WarehouseCode] NVARCHAR(100) NULL,
    [Status] NVARCHAR(100) NULL,
    [CreatedAt] DATETIME2(0) NOT NULL CONSTRAINT [DF_InventoryReceipt_CreatedAt] DEFAULT SYSUTCDATETIME()
);
GO

CREATE TABLE [Inventory].[InventoryIssue]
(
    [InventoryIssueId] BIGINT IDENTITY(1,1) NOT NULL CONSTRAINT [PK_InventoryIssue] PRIMARY KEY,
    [IssueCode] NVARCHAR(100) NULL,
    [IssueDate] DATETIME2(0) NULL,
    [WarehouseCode] NVARCHAR(100) NULL,
    [Status] NVARCHAR(100) NULL,
    [CreatedAt] DATETIME2(0) NOT NULL CONSTRAINT [DF_InventoryIssue_CreatedAt] DEFAULT SYSUTCDATETIME()
);
GO

CREATE TABLE [Inventory].[InventoryTransfer]
(
    [InventoryTransferId] BIGINT IDENTITY(1,1) NOT NULL CONSTRAINT [PK_InventoryTransfer] PRIMARY KEY,
    [TransferCode] NVARCHAR(100) NULL,
    [TransferDate] DATETIME2(0) NULL,
    [RequestNumber] NVARCHAR(100) NULL,
    [ApprovalNumber] NVARCHAR(100) NULL,
    [Status] NVARCHAR(100) NULL,
    [ApprovedAt] DATETIME2(0) NULL,
    [CreatedAt] DATETIME2(0) NOT NULL CONSTRAINT [DF_InventoryTransfer_CreatedAt] DEFAULT SYSUTCDATETIME()
);
GO

CREATE TABLE [Inventory].[InventoryBalance]
(
    [InventoryBalanceId] BIGINT IDENTITY(1,1) NOT NULL CONSTRAINT [PK_InventoryBalance] PRIMARY KEY,
    [ItemCode] NVARCHAR(100) NULL,
    [WarehouseCode] NVARCHAR(100) NULL,
    [AccountingMonth] NVARCHAR(20) NULL,
    [OpeningQty] DECIMAL(18,3) NULL,
    [InQty] DECIMAL(18,3) NULL,
    [OutQty] DECIMAL(18,3) NULL,
    [ClosingQty] DECIMAL(18,3) NULL,
    [PhysicalQty] DECIMAL(18,3) NULL,
    [UnitCost] DECIMAL(18,2) NULL,
    [SellingPrice] DECIMAL(18,2) NULL,
    [InsurancePrice] DECIMAL(18,2) NULL,
    [CreatedAt] DATETIME2(0) NOT NULL CONSTRAINT [DF_InventoryBalance_CreatedAt] DEFAULT SYSUTCDATETIME()
);
GO

CREATE TABLE [Accounting].[Account]
(
    [AccountId] BIGINT IDENTITY(1,1) NOT NULL CONSTRAINT [PK_Account] PRIMARY KEY,
    [AccountCode] NVARCHAR(100) NOT NULL,
    [AccountName] NVARCHAR(250) NULL,
    [ParentAccount] NVARCHAR(100) NULL,
    [AccountLevel] INT NULL,
    [AccountGroup] NVARCHAR(100) NULL,
    [AccountGroupCode] NVARCHAR(100) NULL,
    CONSTRAINT [UX_Account_Code] UNIQUE ([AccountCode])
);
GO

CREATE TABLE [Legacy].[RawLegacyData]
(
    [RawLegacyDataId] BIGINT IDENTITY(1,1) NOT NULL CONSTRAINT [PK_RawLegacyData] PRIMARY KEY,
    [LegacyDatabase] NVARCHAR(128) NULL,
    [LegacyTable] NVARCHAR(128) NULL,
    [LegacyKey] NVARCHAR(250) NULL,
    [TargetSchema] NVARCHAR(128) NULL,
    [TargetTable] NVARCHAR(128) NULL,
    [RawColumnName] NVARCHAR(128) NULL,
    [RawData] VARBINARY(MAX) NULL,
    [Note] NVARCHAR(1000) NULL,
    [CreatedAt] DATETIME2(0) NOT NULL CONSTRAINT [DF_RawLegacyData_CreatedAt] DEFAULT SYSUTCDATETIME()
);
GO

CREATE TABLE [Legacy].[ImportLog]
(
    [ImportLogId] BIGINT IDENTITY(1,1) NOT NULL CONSTRAINT [PK_ImportLog] PRIMARY KEY,
    [StepName] NVARCHAR(250) NOT NULL,
    [SourceTable] NVARCHAR(250) NULL,
    [TargetTable] NVARCHAR(250) NULL,
    [RowsInserted] INT NULL,
    [Status] NVARCHAR(50) NOT NULL,
    [Message] NVARCHAR(MAX) NULL,
    [CreatedAt] DATETIME2(0) NOT NULL CONSTRAINT [DF_ImportLog_CreatedAt] DEFAULT SYSUTCDATETIME()
);
GO
