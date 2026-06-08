# TWG_Warehouses Database Scripts

Chạy theo thứ tự:

1. `00_Drop_TWG_Warehouses.sql` nếu muốn xóa và tạo lại từ đầu.
2. `01_Create_TWG_Warehouses.sql` tạo database chuẩn hóa với tên schema/table PascalCase.
3. `02_Import_From_SHPT.sql` import dữ liệu từ các database SHPT hiện có.
4. `03_Validation_Queries.sql` kiểm tra số lượng dòng và lỗi mapping cơ bản.
5. `04_ExecutiveOverview_KPI_Evidence.sql` truy vấn làm bằng chứng cho KPI CEO Dashboard.

## Quy ước tên bảng chuẩn hóa

- `[Master].[Patient]`
- `[Core].[Encounter]`
- `[Clinical].[MedicalRecord]`
- `[Svc].[ServiceOrder]`
- `[Svc].[ServiceOrderItem]`
- `[Lab].[LabOrder]`
- `[Lab].[LabResult]`
- `[Pharmacy].[Item]`
- `[Pharmacy].[Prescription]`
- `[Billing].[EncounterBillingSummary]`
- `[Inventory].[InventoryBalance]`

## Lưu ý

Các cột legacy kiểu `image`/serialized object được lưu bảo toàn trong `[Legacy].[RawLegacyData]` khi có mapping rõ ràng. Đây là dữ liệu cần giải mã sau nếu muốn migrate EMR đầy đủ 100%.


## v2 Fixed Notes

This version fixes:
- `Invalid column name 'Gioitinh'` by importing `Master.Patient.Gender` as NULL.
- `Must declare the scalar variable '@Rows'` by declaring `@Rows` after each `GO` batch.


## v3 Fixed Notes

This version further fixes:
- `Noitru_HSBA.MaBenhan` missing: uses `Sonhapvien` as `MedicalRecordNumber`.
- `DMKeKho.MaKho` missing: imports shelf with `WarehouseCode = NULL`.
- `CTKhoNhapKho`, `CTKhoXuatKho`, `CTKhoChuyenKho` missing `Ma`: generates `NK-*`, `XK-*`, `CK-*` legacy codes.
- `CTBHHoaDonBH` missing `Ma`, `SoKetoan`, `NgayKetoan`: generates `HD-*` and keeps accounting fields NULL.
- `CTBHHangTraLai` missing `Ma`, `SoHD`: generates `TL-*` and keeps invoice reference NULL.
- Department duplicate insert: grouped by department name.
- Provider insert: fixed column aliases and duplicate logic.


## v4 Fixed Notes

This version fixes:
- Duplicate @Rows declaration at the first batch.
- DMHHTenHH actual columns are `Ma`, `Ten`, `Thuocnhom`, `Donvi`, `GiamuaHT`, `GiabanHT`; pharmacy item import no longer references non-existing columns like `MaHH`, `TenHH`, `Hoatchat`.
