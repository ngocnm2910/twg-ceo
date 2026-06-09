# Patient Analytics Guide

## API

```text
GET /api/hospital-dashboard/patient-analytics
```

Query string:

```text
?fromDate=2026-01-01&toDate=2026-01-31&department=ALL
```

Note: Patient analytics is mostly based on the patient master table, so date filter is not applied to all metrics.

## Source Table

```text
Master.Patient
```

Columns used:

```text
PatientCode
FullName
DateOfBirth
BirthYear
Gender
PhoneNumber
Email
Address
CityCode
```

## Dashboard Sections

### KPIs

- Tổng số bệnh nhân
- Có số điện thoại
- Thiếu số điện thoại
- Có email
- Thiếu email
- Thiếu địa chỉ
- Thiếu ngày sinh

### Charts

- Nhóm tuổi bệnh nhân
- Giới tính
- Tỉnh/Thành phố
- Chất lượng thông tin bệnh nhân

### Tables

- Bệnh nhân sinh nhật tháng tới
- Bệnh nhân thiếu thông tin liên hệ

## Export Excel

The frontend Download button exports the current section data, including:

- KPI summary
- birthday list
- missing contact list
