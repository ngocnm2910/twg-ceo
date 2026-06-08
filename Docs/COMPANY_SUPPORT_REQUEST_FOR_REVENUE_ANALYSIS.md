# Yêu cầu thông tin từ công ty hỗ trợ / AHSoft để phân tích doanh thu

## Mục tiêu

Hiện tại dashboard đã phân tích được bệnh nhân, lượt khám, dịch vụ, xét nghiệm, nhà thuốc/kho và chất lượng dữ liệu. Tuy nhiên phần **doanh thu dịch vụ** chưa thể xác thực vì dữ liệu tiền không nằm trong các cột SQL thông thường.

Các cột trong `Dashboard.vw_Billing` hiện đang bằng `0`, trong khi dữ liệu nhị phân `image/blob` của AHSoft có dấu hiệu chứa các field tiền như:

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

Nguồn nghi vấn:

```text
SHPT_PhongKham.dbo.BN_CTDichvu.TTChung
SHPT_DanhMuc.dbo.LSGia.DsDichvu
```

## Cần công ty hỗ trợ cung cấp

### 1. Bảng / View chi tiết doanh thu dịch vụ

Đề nghị AHSoft hoặc đơn vị hỗ trợ tạo view hoặc export Excel/CSV có các cột sau:

| Nhóm | Cột cần có | Mục đích |
|---|---|---|
| Encounter | EncounterCode / Sovaovien / KeysDK | Liên kết với lượt khám |
| Patient | PatientCode / MaBN | Liên kết bệnh nhân |
| Service | ServiceCode / MaDV | Liên kết dịch vụ |
| Service | ServiceName | Tên dịch vụ hiển thị báo cáo |
| Department | DepartmentCode / Makhoa / Noithuchien | Phân tích theo khoa phòng |
| Date | OrderedAt / TGChidinh | Lọc theo ngày chỉ định |
| Date | PaymentDate / TGThutien | Lọc theo ngày thu tiền |
| Quantity | Quantity / Soluong | Tính doanh thu |
| Price | UnitPrice / Dongia | Tính doanh thu |
| Amount | TotalAmount / ThanhTien | Doanh thu phát sinh |
| Amount | PatientPaidAmount / BNTraDV / BNTraBH | Bệnh nhân trả |
| Amount | InsurancePaidAmount / BHChi | BHYT chi trả |
| Amount | DiscountAmount / GiamGia | Miễn giảm |
| Receipt | ReceiptNumber / SoBienlai | Đối soát thu tiền |
| Invoice | InvoiceNumber / SoHoadon | Đối soát hóa đơn |
| Status | Status / Trangthai | Loại bỏ dịch vụ hủy |

### 2. Bảng giá dịch vụ theo thời gian

Nếu không cung cấp được doanh thu đã thu, cần cung cấp bảng giá với các cột:

```text
ServiceCode
ServiceName
EffectiveFrom
EffectiveTo
PatientType / Doituong
UnitPrice
InsurancePrice
DepartmentCode
```

Nguồn có thể nằm trong:

```text
SHPT_DanhMuc.dbo.LSGia.DsDichvu
```

nhưng hiện là `image/blob`, cần AHSoft export ra dạng bảng thường.

### 3. Tài liệu giải thích blob / DLL

Nếu không export được, cần cung cấp:

```text
AHSOFT.QLyPhongKham.Cls_BN_CTDichvu
```

hoặc DLL/class dùng để deserialize các field `TTChung`, `DsDichvu`.

### 4. Data dictionary

Đề nghị cung cấp tài liệu mô tả:

```text
Bảng bệnh nhân
Bảng lượt khám
Bảng chỉ định dịch vụ
Bảng kết quả xét nghiệm
Bảng thuốc/vật tư
Bảng hóa đơn/thu tiền
Bảng danh mục giá
Bảng khoa phòng
Bảng bác sĩ/nhân viên
```

## Kết quả sau khi nhận đủ dữ liệu

Có thể bổ sung các dashboard tài chính:

```text
Doanh thu theo ngày/tháng
Doanh thu theo khoa phòng
Doanh thu theo dịch vụ
Doanh thu theo bác sĩ chỉ định/thực hiện
Bệnh nhân trả / BHYT trả / miễn giảm
Công nợ
Dòng tiền
Top dịch vụ doanh thu cao
Đối soát hóa đơn/biên lai
```

## Ghi chú cho CEO Report

Trong giai đoạn hiện tại, nên ghi rõ:

```text
Phần doanh thu dịch vụ chưa được xác thực vì dữ liệu tiền đang lưu trong binary serialized fields của AHSoft. Cần đơn vị cung cấp phần mềm hỗ trợ export hoặc giải mã dữ liệu này trước khi sử dụng cho báo cáo tài chính chính thức.
```
