# SHPT → TWG_Warehouses Migration Challenges

## 1. Thiếu tài liệu dữ liệu
Hiện chưa có đầy đủ Database Diagram, ERD và Data Dictionary. Vì vậy việc mapping phải thực hiện theo hướng reverse engineering.

## 2. Nhiều database cùng tồn tại
Có nhiều database chính thức, test, archive:
- SHPT_PhongKham, SHPT_PhongKham_Test, SHPT_PhongKham_4750
- SHPT_DanhMuc, SHPT_DanhMuc_Test
- SHPT_KeToan, SHPT_KeToan_Report

Cần xác nhận database chính thức được sử dụng cho migration.

## 3. Revenue/Billing chưa xác thực
Các cột tiền trong BN_Master hiện không phản ánh được doanh thu thật hoặc có giá trị 0. Một số thông tin liên quan tiền dịch vụ có thể nằm trong field dạng image/blob:
- BN_CTDichvu.TTChung
- LSGia.DsDichvu

Cần SHPT cung cấp view doanh thu hoặc tài liệu nghiệp vụ để xác thực.

## 4. Không có CDC / audit log
Chưa có cơ chế theo dõi bảng nào thay đổi mỗi ngày. Do đó cần tạo TWG_Staging + sync log để theo dõi:
- Row count
- Max date
- Max key
- Inserted rows
- Updated rows
- Deleted rows

## 5. Data quality
Một số dữ liệu bệnh nhân thiếu:
- Email
- Số điện thoại
- Địa chỉ
- Ngày sinh

Đây là cơ sở để xây dashboard Data Quality.
