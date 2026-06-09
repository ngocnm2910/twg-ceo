# TWG CEO Hospital Research Final Package

Package này gồm đầy đủ:

```text
Database
Backend
Frontend
Docs
```

Mục tiêu:

- Chuẩn hóa dữ liệu từ hệ thống HIS cũ
- Tạo database `TWG_Warehouses`
- Tạo các dashboard views `Dashboard.vw_*`
- Backend ASP.NET Core đọc từ views
- Frontend CEO dashboard tiếng Việt

## Kiến trúc chuẩn

```text
SHPT source databases
    ↓
TWG_Warehouses normalized tables
    ↓
Dashboard.vw_* SQL views
    ↓
ASP.NET Core API
    ↓
React CEO Dashboard
```

## Revenue Status

Revenue dịch vụ hiện **chưa xác thực** vì dữ liệu tiền nằm trong binary serialized object của AHSoft.

Các field đã thấy trong blob:

```text
m_Dongia
m_Soluong
m_Thucthu
m_BNTraDV
m_BNTraBH
m_BHChi
m_SoBienlai
m_SoHoadon
```

Nguồn blob:

```text
SHPT_PhongKham.dbo.BN_CTDichvu.TTChung
SHPT_DanhMuc.dbo.LSGia.DsDichvu
```

## Tài liệu chính

```text
INSTALLATION_ORDER.md
Docs/DATABASE_VIEW_CONTRACT.md
Docs/BACKEND_DEVELOPMENT_GUIDE.md
Docs/FRONTEND_DEVELOPMENT_GUIDE.md
Docs/REVENUE_LIMITATION_AND_NEXT_STEPS.md
Docs/NETWORK_ERROR_TROUBLESHOOTING.md
```


## v2 Patient Analytics

This version adds a full patient analytics dashboard:

- Nhóm tuổi bệnh nhân
- Giới tính
- Tỉnh/Thành phố
- Bệnh nhân sinh nhật tháng tới
- Bệnh nhân thiếu email / điện thoại / địa chỉ / ngày sinh
- Export Excel from the current dashboard section

API added:

```text
GET /api/hospital-dashboard/patient-analytics
```

Evidence SQL:

```text
Database/07_PatientAnalytics_Evidence.sql
```

Guide:

```text
Docs/PATIENT_ANALYTICS_GUIDE.md
```


## v3 Vietnamese UI + Relationship Diagram

This version fixes:

- Vietnamese labels for chart titles and key KPI labels.
- Header filters: `From` → `Từ ngày`, `To` → `Đến ngày`.
- Department filter height aligned with date filter.
- DataTable pagination added.
- Patient city/province name mapping from `SHPT_DanhMuc.dbo.DMTinhThanh`.
- Added database relationship diagram:

```text
Docs/TWG_Warehouses_Database_Diagram.png
Docs/DATABASE_RELATIONSHIP_OVERVIEW.md
```

New DB script:

```text
Database/08_Create_Patient_City_View.sql
```
