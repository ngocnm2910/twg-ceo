# TWG CEO Hospital Research - Installation Order

Đây là thứ tự chạy chuẩn từ đầu đến cuối.

## A. Database

Chạy trong SQL Server Management Studio theo thứ tự:

```text
Database/00_Drop_TWG_Warehouses.sql
Database/01_Create_TWG_Warehouses.sql
Database/02_Import_From_SHPT.sql
Database/05_Create_Dashboard_Views.sql
Database/06_Revenue_Status_Warning.sql
Database/08_Create_Patient_City_View.sql
Database/03_Validation_Queries.sql
Database/04_ExecutiveOverview_KPI_Evidence.sql
```

Lưu ý: cần restore / attach sẵn các database nguồn:

```text
SHPT_PhongKham
SHPT_DanhMuc
SHPT_KeToan
```

## B. Backend

Mở solution trong thư mục:

```text
Backend
```

Kiểm tra connection string trong:

```text
Backend/TWG.Api/appsettings.json
```

Chạy API và mở Swagger:

```text
http://localhost:5197/swagger
```

## C. Frontend

Vào thư mục:

```text
Frontend
```

Tạo file `.env` từ `.env.example`:

```text
VITE_API_BASE_URL=http://localhost:5197/api
```

Chạy:

```bash
npm install
npm run dev
```

Mở:

```text
http://localhost:5173
```

## D. Ghi chú quan trọng cho CEO Report

Phần Revenue dịch vụ chưa được xác thực đầy đủ vì dữ liệu tiền dịch vụ nằm trong field `image/blob` của AHSoft:

```text
SHPT_PhongKham.dbo.BN_CTDichvu.TTChung
SHPT_DanhMuc.dbo.LSGia.DsDichvu
```

Dashboard không nên trình bày số 0 như doanh thu thật. Cần decode blob hoặc yêu cầu AHSoft export bảng giá/chi tiết tiền.


## Patient Analytics Check

Optional evidence script:

```text
Database/07_PatientAnalytics_Evidence.sql
```


## Patient city name view

Run:

```text
Database/08_Create_Patient_City_View.sql
```

This maps `Master.Patient.CityCode` to `SHPT_DanhMuc.dbo.DMTinhThanh.Ten`.

## Final package documents

Mapping result cuối cùng:

```text
Docs/SHPT_DataMappingResult_V3_Final.xlsx
```

Database diagram:

```text
Docs/TWG_Warehouses_Database_Diagram.png
```

Yêu cầu dữ liệu bổ sung từ công ty/AHSoft để hoàn thiện doanh thu:

```text
Docs/COMPANY_SUPPORT_REQUEST_FOR_REVENUE_ANALYSIS.md
```
