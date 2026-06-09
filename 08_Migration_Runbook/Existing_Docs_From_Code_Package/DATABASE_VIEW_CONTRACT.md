# Database View Contract

## Purpose

`Dashboard.vw_*` views are the contract between database, backend, and frontend.

Raw migration tables can change.  
Dashboard views should remain stable.

## Views

### Dashboard.vw_Department

Source:

```text
Master.Department
SHPT_PhongKham.dbo.Khoa
```

Important fields:

```text
DepartmentCode
DepartmentDisplayName
DepartmentLabel
```

### Dashboard.vw_Encounter

Source:

```text
Core.Encounter
Dashboard.vw_Department
```

Important fields:

```text
EncounterCode
PatientCode
DepartmentCode
DepartmentLabel
ReportDate
```

### Dashboard.vw_Billing

Source:

```text
Billing.EncounterBillingSummary
Dashboard.vw_Encounter
```

Important fields:

```text
EncounterCode
DepartmentCode
DepartmentLabel
ReportDate
TotalCost
TotalPaid
InsurancePaidAmount
```

### Dashboard.vw_ServiceOrderItem

Source:

```text
Svc.ServiceOrderItem
Svc.ServiceCatalog
Dashboard.vw_Department
```

Important fields:

```text
ServiceCode
ServiceLabel
DepartmentCode
DepartmentLabel
ReportDate
```

### Dashboard.vw_LabResult

Source:

```text
Lab.LabResult
```

Important fields:

```text
PatientCode
TestName
ResultValue
AbnormalFlag
ReportDate
```

### Dashboard.vw_PharmacyInventory

Source:

```text
Inventory.InventoryBalance
Pharmacy.Item
Inventory.Warehouse
```

Important fields:

```text
ItemCode
ItemLabel
WarehouseCode
WarehouseName
ClosingQty
```
