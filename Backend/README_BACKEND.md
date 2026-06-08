# TWG Backend API

Kiến trúc giữ đúng 3 project:

- `TWG.Api`
- `TWG.Data`
- `TWG.Model`

## Chạy API

1. Mở `TWG.ApiServices.sln` bằng Visual Studio 2022.
2. Sửa connection string trong `TWG.Api/appsettings.json`.
3. Chạy project `TWG.Api`.
4. Mở Swagger:

```text
http://localhost:5197/swagger
```

## Endpoints chính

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

## Filter

Tất cả dashboard endpoint nhận:

```text
?fromDate=2026-06-01&toDate=2026-06-30&department=KCC
```

Nếu `department=ALL` thì lấy tất cả khoa phòng.
