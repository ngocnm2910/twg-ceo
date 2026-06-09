# Migration Runbook

## Luồng tổng thể
Production SHPT → TWG_Staging → TWG_Warehouses_Dev → Validation → TWG_Warehouses_Prod

## Step 1 - Inventory
Quét tất cả database SHPT chính thức, lấy danh sách bảng/cột/kiểu dữ liệu/row count.

## Step 2 - DataMapping
Cập nhật DataMapping V3, đánh dấu:
- Verified
- Assumed
- Not Verified

## Step 3 - Tạo TWG_Staging
Tạo các schema:
- stg
- sync

Tạo các bảng log:
- sync.SyncRun
- sync.SyncTableLog
- sync.TableInventory
- sync.TableChangeLog

## Step 4 - Sync Production → Staging
Chạy bằng read-only account. Không ghi dữ liệu vào SHPT.

## Step 5 - Migrate Staging → TWG_Warehouses_Dev
Chạy script migration để tạo các schema:
- Master
- Core
- Clinical
- Svc
- Lab
- Pharmacy
- Inventory
- Billing
- Dashboard

## Step 6 - Validation
Đối chiếu:
- Patient count
- Encounter count
- Service count
- Lab count
- Missing mapping
- Revenue status
- Data quality

## Step 7 - Backend / Frontend Dev
Chạy ASP.NET Core API Dev và React CEO Dashboard Dev.

## Step 8 - Production Release
Khi validation đạt, deploy:
- TWG_Warehouses_Prod
- API Production
- CEO Dashboard Production
