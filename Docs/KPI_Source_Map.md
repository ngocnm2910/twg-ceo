# CEO Dashboard KPI Source Map

| KPI | New Table | Query Logic | Old Source |
|---|---|---|---|
| Total Patients | `[Master].[Patient]` | `COUNT(*)` | `SHPT_PhongKham.dbo.QLyCapThe` |
| Encounters | `[Core].[Encounter]` | `COUNT(*)` filtered by month and department | `SHPT_PhongKham.dbo.BN_Master` |
| Gross Revenue | `[Billing].[EncounterBillingSummary]` | `SUM(TotalCost)` | `SHPT_PhongKham.dbo.BN_Master.Tongchiphi` |
| Paid Amount | `[Billing].[EncounterBillingSummary]` | `SUM(TotalPaid)` | `SHPT_PhongKham.dbo.BN_Master.Tongthu` |
| Service Orders | `[Svc].[ServiceOrder]` | `COUNT(*)` | `SHPT_PhongKham.dbo.PhieuChidinhDV` |
| Service Items | `[Svc].[ServiceOrderItem]` | `COUNT(*)` | `SHPT_PhongKham.dbo.BN_CTDichvu` |
| Lab Orders | `[Lab].[LabOrder]` | `COUNT(*)` | `SHPT_PhongKham.dbo.XN_Order` |
| Lab Results | `[Lab].[LabResult]` | `COUNT(*)` | `SHPT_PhongKham.dbo.LIS_Result_Upload` |
| Drug / Item Master | `[Pharmacy].[Item]` | `COUNT(*)` | `SHPT_DanhMuc.dbo.DMHHTenHH` |
| Prescriptions | `[Pharmacy].[Prescription]` | `COUNT(*)` | `SHPT_PhongKham.dbo.QLyToathuoc` |
| Inventory Balance | `[Inventory].[InventoryBalance]` | `SUM(ClosingQty)` | `SHPT_KeToan.dbo.HH_TongHopTon` |
| Department | `[Master].[Department]` | distinct from transactions | `BN_Master`, `BN_CTDichvu`, `QLyToathuoc` |
| Provider | `[Master].[Provider]` | distinct from transactions | doctor/technician columns from source tables |

## Important Notes

- Bed Occupancy, Debt Aging, Cashflow and Doctor Performance are intentionally marked “Sẽ làm sau” until their source tables and business rules are confirmed.
- Serialized `image` columns are preserved in `[Legacy].[RawLegacyData]` where relevant.
- The Excel mapping document is included as `Docs/SHPT_DataMappingResult_V2.xlsx`.
