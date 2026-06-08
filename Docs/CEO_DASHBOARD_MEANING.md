# CEO Dashboard Meaning

## Executive Overview

This page is designed for CEO-level reporting. It uses period-based KPIs only.

Filter:

```text
fromDate
toDate
```

Department filter is intentionally hidden on Executive Overview because CEO summary should show the whole hospital first. Department drill-down is available in Department / Patient / Revenue pages.

## KPI Definitions

| KPI | Meaning | Source |
|---|---|---|
| Patients in Period | Unique patients with encounters during selected period | Dashboard.vw_Encounter COUNT DISTINCT PatientCode |
| Encounters in Period | Total encounters during selected period | Dashboard.vw_Encounter COUNT |
| Gross Revenue | Total billed cost in selected period | Dashboard.vw_Billing SUM(TotalCost) |
| Paid Amount | Total collected / paid amount in selected period | Dashboard.vw_Billing SUM(TotalPaid) |
| Service Items | Total service order lines in selected period | Dashboard.vw_ServiceOrderItem COUNT |
| Lab Results | Total lab result rows in selected period | Dashboard.vw_LabResult COUNT |
| Prescriptions | Total prescriptions in selected period | Pharmacy.Prescription COUNT by PrescriptionDate |

## Why Total Patients changed

Previous versions showed:

```text
Master.Patient COUNT(*)
```

That was all-time patient master data and did not change with date filter.

This version shows:

```text
Patients in Period
```

which changes with the selected period.
