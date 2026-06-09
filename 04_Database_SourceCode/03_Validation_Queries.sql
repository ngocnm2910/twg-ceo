USE [TWG_Warehouses];
GO

SELECT 'Master.Patient' AS TableName, COUNT(*) AS TotalRows FROM [Master].[Patient]
UNION ALL SELECT 'Core.Encounter', COUNT(*) FROM [Core].[Encounter]
UNION ALL SELECT 'Clinical.MedicalRecord', COUNT(*) FROM [Clinical].[MedicalRecord]
UNION ALL SELECT 'Svc.ServiceCatalog', COUNT(*) FROM [Svc].[ServiceCatalog]
UNION ALL SELECT 'Svc.ServiceOrder', COUNT(*) FROM [Svc].[ServiceOrder]
UNION ALL SELECT 'Svc.ServiceOrderItem', COUNT(*) FROM [Svc].[ServiceOrderItem]
UNION ALL SELECT 'Lab.LabOrder', COUNT(*) FROM [Lab].[LabOrder]
UNION ALL SELECT 'Lab.LabResult', COUNT(*) FROM [Lab].[LabResult]
UNION ALL SELECT 'Pharmacy.Item', COUNT(*) FROM [Pharmacy].[Item]
UNION ALL SELECT 'Pharmacy.Prescription', COUNT(*) FROM [Pharmacy].[Prescription]
UNION ALL SELECT 'Billing.EncounterBillingSummary', COUNT(*) FROM [Billing].[EncounterBillingSummary]
UNION ALL SELECT 'Inventory.InventoryBalance', COUNT(*) FROM [Inventory].[InventoryBalance]
UNION ALL SELECT 'Master.Department', COUNT(*) FROM [Master].[Department]
UNION ALL SELECT 'Master.Provider', COUNT(*) FROM [Master].[Provider]
ORDER BY TableName;
GO

SELECT TOP 100 * FROM [Legacy].[ImportLog] ORDER BY ImportLogId DESC;
GO

-- Rows with billing but no encounter
SELECT TOP 100 b.*
FROM [Billing].[EncounterBillingSummary] b
LEFT JOIN [Core].[Encounter] e ON e.EncounterCode = b.EncounterCode
WHERE e.EncounterId IS NULL;
GO

-- Encounters with missing patient
SELECT TOP 100 e.*
FROM [Core].[Encounter] e
LEFT JOIN [Master].[Patient] p ON p.PatientCode = e.PatientCode
WHERE e.PatientCode IS NOT NULL AND p.PatientId IS NULL;
GO

-- Check dashboard query compatibility
SELECT
    (SELECT COUNT(*) FROM [Master].[Patient]) AS TotalPatients,
    (SELECT COUNT(*) FROM [Core].[Encounter]) AS TotalEncounters,
    (SELECT COALESCE(SUM(TotalCost),0) FROM [Billing].[EncounterBillingSummary]) AS GrossRevenue,
    (SELECT COALESCE(SUM(TotalPaid),0) FROM [Billing].[EncounterBillingSummary]) AS PaidAmount,
    (SELECT COUNT(*) FROM [Svc].[ServiceOrder]) AS ServiceOrders,
    (SELECT COUNT(*) FROM [Lab].[LabOrder]) AS LabOrders,
    (SELECT COUNT(*) FROM [Pharmacy].[Item]) AS DrugItemMaster;
GO
