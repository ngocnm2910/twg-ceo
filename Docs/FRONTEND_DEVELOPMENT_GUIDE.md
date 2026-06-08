# Frontend Development Guide

## Goal

Frontend keeps CEO dashboard style and only consumes backend APIs.

Frontend responsibilities:

- display KPI cards
- display charts/tables
- send filters
- refresh data
- export current displayed data to Excel

Frontend should not contain SQL logic.

## Filter Design

Header sends:

```ts
{
  fromDate: string;
  toDate: string;
  department: string;
}
```

Example:

```ts
dashboardApi.executive({
  fromDate: "2026-01-01",
  toDate: "2026-01-31",
  department: "ALL"
});
```

## Department Filter

Department dropdown is loaded from:

```text
GET /api/reference/departments
```

Backend returns:

```ts
{
  value: "KCC",
  label: "KCC - Khoa Cấp cứu - Hồi sức tích cực - Chống độc"
}
```

## Adding a New Frontend Page

1. Add menu item in `Sidebar.tsx`.
2. Add new tab/page key in `App.tsx`.
3. Add API method in `src/api/dashboardApi.ts`.
4. Render:
   - `KpiGrid`
   - `BarChartCard`
   - `LineChartCard`
   - `DataTable`
5. If data is not ready, show "Sẽ làm sau" instead of fake data.

## Number Format

Backend returns formatted KPI values.  
Frontend may normalize display for charts/tables.

Rules:

- Count: `1,000`
- Money: `1.25B VND`, `500.00M VND`, or `150,000 VND`
- Do not show `so với kỳ trước` unless backend has previous-period calculation.

## Coming Soon Pages

These should stay in "Sẽ làm sau" status until data source is confirmed:

- Bed Occupancy
- Debt Aging
- Cashflow detail
- Doctor Performance
