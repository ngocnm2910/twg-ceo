# TWG CEO Hospital Dashboard Frontend

Giao diện giữ phong cách CEO Dashboard nhưng chức năng được thiết kế lại theo database chuẩn hóa `TWG_Warehouses`.

## Chạy frontend

```bash
npm install
npm run dev
```

Mặc định gọi API:

```text
http://localhost:5197/api
```

Nếu API port khác, tạo file `.env`:

```text
VITE_API_BASE_URL=http://localhost:5197/api
```

## Filter

- Filter tháng mặc định là tháng hiện tại.
- Khoa phòng lấy từ API `/api/reference/departments`.
- Nút Refresh gọi lại API.
- Nút Download xuất Excel cho dữ liệu đang hiển thị.

## Trang chưa có dữ liệu chuẩn

Các trang như Bed Occupancy, Cashflow, Debt, Doctor Performance hiển thị “Sẽ làm sau” để tránh dùng số giả.
