# Revenue Limitation and Next Steps

## Current Finding

Revenue in `Dashboard.vw_Billing` is currently 0 because the standard relational fields do not contain service amount values.

The likely real service revenue data is stored in AHSoft serialized binary fields:

```text
SHPT_PhongKham.dbo.BN_CTDichvu.TTChung
SHPT_DanhMuc.dbo.LSGia.DsDichvu
```

These columns are SQL Server `image` type.

## Evidence from BN_CTDichvu.TTChung

The binary object contains field names such as:

```text
m_Dongia
m_DongiaBH
m_Soluong
m_Thucthu
m_BNTraDV
m_BNTraBH
m_BHChi
m_SoBienlai
m_SoHoadon
```

## What Can Be Reported Now

Reliable now:

```text
Patients in Period
Encounters in Period
Service Items count
Lab Results count
Prescriptions count
Departments
Patient quality
Missing phone/email
Birthday next month
```

Not yet reliable:

```text
Gross service revenue
Paid amount
Insurance amount
Patient paid amount
Debt / cashflow
```

## Recommended Next Step

Option 1 - Best business option:

```text
Ask AHSoft to export service billing details to Excel / SQL View.
```

Required fields:

```text
EncounterCode
PatientCode
ServiceCode
ServiceName
OrderDate
Quantity
UnitPrice
TotalAmount
InsurancePaidAmount
PatientPaidAmount
ReceiptNumber
InvoiceNumber
PaymentDate
DepartmentCode
```

Option 2 - Technical option:

```text
Build C# decoder for AHSoft binary serialized objects.
```

This may require original AHSoft DLL/class:

```text
AHSOFT.QLyPhongKham.Cls_BN_CTDichvu
```

## Dashboard Rule

Until revenue is decoded, CEO dashboard should display:

```text
Revenue service: Chưa xác thực
```

instead of showing 0 as real revenue.
