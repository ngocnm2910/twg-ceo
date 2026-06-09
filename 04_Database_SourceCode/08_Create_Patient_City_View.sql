USE TWG_Warehouses;
GO

IF NOT EXISTS (SELECT 1 FROM sys.schemas WHERE name = N'Dashboard')
BEGIN
    EXEC(N'CREATE SCHEMA [Dashboard]');
END
GO

/* Sync city/province name from SHPT_DanhMuc.dbo.DMTinhThanh
   Expected columns: Ma, Ten
*/
CREATE OR ALTER VIEW Dashboard.vw_Patient
AS
SELECT
    p.PatientId,
    p.PatientCode,
    p.FullName,
    p.DateOfBirth,
    p.BirthYear,
    p.Gender,
    p.IdentityNumber,
    p.PhoneNumber,
    p.Email,
    p.Address,
    p.CityCode,
    COALESCE(tt.Ten, p.CityCode, N'Không xác định') AS CityName,
    CASE
        WHEN tt.Ten IS NOT NULL AND p.CityCode IS NOT NULL THEN CONCAT(p.CityCode, N' - ', tt.Ten)
        WHEN p.CityCode IS NOT NULL THEN CONCAT(N'Mã tỉnh/thành: ', p.CityCode)
        ELSE N'Không xác định'
    END AS CityLabel,
    p.LegacyDatabase,
    p.LegacyTable,
    p.CreatedAt
FROM Master.Patient p
LEFT JOIN SHPT_DanhMuc.dbo.DMTinhThanh tt
    ON tt.Ma = p.CityCode;
GO

PRINT 'Dashboard.vw_Patient created successfully.';
GO
