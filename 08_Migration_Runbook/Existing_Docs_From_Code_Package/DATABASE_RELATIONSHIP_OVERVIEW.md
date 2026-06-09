# TWG_Warehouses Database Relationship Overview

Xem hình:

```text
Docs/TWG_Warehouses_Database_Diagram.png
```

## Các nhóm dữ liệu chính

### Master

- Master.Patient
- Master.Department
- Master.Provider

### Core / Clinical

- Core.Encounter
- Clinical.MedicalRecord
- Clinical.EncounterDiagnosis
- Clinical.EncounterClinical

### Service / Lab

- Svc.ServiceOrder
- Svc.ServiceOrderItem
- Svc.ServiceCatalog
- Lab.LabOrder
- Lab.LabResult

### Pharmacy / Inventory

- Pharmacy.Item
- Pharmacy.Prescription
- Inventory.InventoryBalance
- Inventory.Warehouse

### Billing

- Billing.EncounterBillingSummary

Lưu ý: phần tiền dịch vụ hiện chưa xác thực vì AHSoft lưu chi tiết tiền trong image/blob.

## Dashboard Views

- Dashboard.vw_Patient
- Dashboard.vw_Department
- Dashboard.vw_Encounter
- Dashboard.vw_Billing
- Dashboard.vw_ServiceOrderItem
- Dashboard.vw_LabResult
- Dashboard.vw_PharmacyInventory
