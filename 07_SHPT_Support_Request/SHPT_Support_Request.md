# SHPT Support Request

## Mục tiêu
Hoàn thiện Data Warehouse `TWG_Warehouses` và CEO Dashboard dựa trên dữ liệu SHPT một cách chính xác, có kiểm chứng.

## Ưu tiên cao

### 1. Database Diagram / ERD
Cần sơ đồ quan hệ giữa các bảng chính trong:
- SHPT_PhongKham
- SHPT_DanhMuc
- SHPT_KeToan
- SHPT_NoiTru
- SHPT_NhanSu

### 2. Data Dictionary
Cần mô tả ý nghĩa các bảng/cột quan trọng, đặc biệt:
- BN_Master
- BN_CTDichvu
- QLyCapThe
- XN_Order
- XN_Ketqua
- LSGia
- DMDichvu
- DMHHTenHH

### 3. Revenue View hoặc Stored Procedure doanh thu
Cần một view/SP chính thức chứa:
- EncounterCode
- PatientCode
- DepartmentCode
- ServiceCode
- ServiceName
- Quantity
- UnitPrice
- TotalAmount
- PatientPaidAmount
- InsurancePaidAmount
- DiscountAmount
- ReceiptNumber
- InvoiceNumber
- PaymentDate

### 4. Billing / Insurance Business Rules
Cần quy tắc tính:
- Đơn giá
- Số lượng
- Bệnh nhân trả
- BHYT thanh toán
- Miễn giảm
- Hoàn tiền
- Công nợ

## Ưu tiên trung bình
- Department hierarchy
- Provider/doctor mapping
- Bed/room mapping
- Inventory costing method
- Cashflow/payment method logic

## Ưu tiên thấp
- Source code hoặc DLL nếu cần decode image/blob
- Tài liệu cấu trúc các trường image/blob như TTChung, DsDichvu
- Stored Procedures cũ đang dùng cho báo cáo tài chính
