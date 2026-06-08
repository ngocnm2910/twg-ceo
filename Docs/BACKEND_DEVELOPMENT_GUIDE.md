# Backend Development Guide

## Goal

Backend is responsible for reading standardized dashboard views from `TWG_Warehouses`.

Frontend should not query raw migration tables directly.  
Frontend sends filters only:

```text
fromDate
toDate
department
```

Backend applies those filters against `Dashboard.vw_*` views.

## Main Projects

```text
TWG.Api
TWG.Data
TWG.Model
```

## Backend Flow

```text
Controller
  ↓
Interface
  ↓
Repository
  ↓
Dashboard View
  ↓
TWG_Warehouses normalized tables
```

Example:

```text
HospitalDashboardController
  → IHospitalDashboardRepository.GetRevenueBillingAsync()
  → HospitalDashboardRepository
  → Dashboard.vw_Billing
```

## API Endpoints

```text
GET /api/hospital-dashboard/executive
GET /api/hospital-dashboard/patient-encounter
GET /api/hospital-dashboard/revenue-billing
GET /api/hospital-dashboard/service
GET /api/hospital-dashboard/lab
GET /api/hospital-dashboard/pharmacy-inventory
GET /api/hospital-dashboard/department
GET /api/reference/departments
```

## Filter Contract

Every dashboard endpoint accepts:

```text
?fromDate=2026-01-01&toDate=2026-01-31&department=ALL
```

or:

```text
?fromDate=2026-01-01&toDate=2026-01-31&department=KCC
```

## Standard Views Used

| View | Purpose |
|---|---|
| Dashboard.vw_Department | Department code/name mapping |
| Dashboard.vw_Encounter | Patient visit / encounter dashboard source |
| Dashboard.vw_Billing | Revenue and billing dashboard source |
| Dashboard.vw_ServiceOrderItem | Service and CLS dashboard source |
| Dashboard.vw_LabResult | Laboratory result dashboard source |
| Dashboard.vw_PharmacyInventory | Pharmacy and inventory dashboard source |
| Dashboard.vw_ExecutiveKpiEvidence | KPI source explanation |

## Adding a New Dashboard

1. Create or update a `Dashboard.vw_*` SQL view.
2. Add a method to `IHospitalDashboardRepository`.
3. Implement the method in `HospitalDashboardRepository`.
4. Add an endpoint in `HospitalDashboardController`.
5. Add TypeScript API method in frontend.
6. Add UI card/chart/table.

## Rule

Do not put complex SQL in frontend.  
Do not let frontend know old SHPT table names.  
Old tables belong to migration and evidence only.
