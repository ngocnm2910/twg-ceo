USE TWG_Warehouses;
GO

IF NOT EXISTS (SELECT 1 FROM sys.schemas WHERE name = N'Dashboard')
BEGIN
    EXEC(N'CREATE SCHEMA [Dashboard]');
END
GO

CREATE OR ALTER VIEW Dashboard.vw_RevenueDataStatus
AS
SELECT
    N'Revenue dịch vụ chưa xác thực' AS StatusName,
    N'Dữ liệu tiền dịch vụ khả năng nằm trong BN_CTDichvu.TTChung và LSGia.DsDichvu kiểu image/blob của AHSoft.' AS Description,
    N'Cần decode blob hoặc yêu cầu AHSoft export bảng giá/chi tiết thanh toán.' AS NextStep;
GO
