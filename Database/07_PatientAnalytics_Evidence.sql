USE TWG_Warehouses;
GO

/* Tổng số bệnh nhân */
SELECT COUNT(1) AS TotalPatients
FROM Master.Patient;

/* Nhóm tuổi */
SELECT AgeGroup AS [Nhóm tuổi], COUNT(1) AS [Số lượng]
FROM
(
    SELECT
        CASE
            WHEN DateOfBirth IS NULL THEN N'Không có ngày sinh'
            WHEN DATEDIFF(YEAR, DateOfBirth, GETDATE()) BETWEEN 0 AND 5 THEN N'0 - 5 tuổi'
            WHEN DATEDIFF(YEAR, DateOfBirth, GETDATE()) BETWEEN 6 AND 17 THEN N'6 - 17 tuổi'
            WHEN DATEDIFF(YEAR, DateOfBirth, GETDATE()) BETWEEN 18 AND 30 THEN N'18 - 30 tuổi'
            WHEN DATEDIFF(YEAR, DateOfBirth, GETDATE()) BETWEEN 31 AND 45 THEN N'31 - 45 tuổi'
            WHEN DATEDIFF(YEAR, DateOfBirth, GETDATE()) BETWEEN 46 AND 60 THEN N'46 - 60 tuổi'
            ELSE N'Trên 60 tuổi'
        END AS AgeGroup
    FROM Master.Patient
) x
GROUP BY AgeGroup;

/* Bệnh nhân sinh nhật tháng tới */
SELECT TOP 200
    PatientCode,
    FullName,
    DateOfBirth,
    PhoneNumber,
    Email,
    Address
FROM Master.Patient
WHERE DateOfBirth IS NOT NULL
  AND MONTH(DateOfBirth) = MONTH(DATEADD(MONTH, 1, GETDATE()))
ORDER BY DAY(DateOfBirth), FullName;

/* Bệnh nhân thiếu thông tin liên hệ */
SELECT TOP 300
    PatientCode,
    FullName,
    DateOfBirth,
    PhoneNumber,
    Email,
    Address
FROM Master.Patient
WHERE NULLIF(LTRIM(RTRIM(PhoneNumber)), N'') IS NULL
   OR NULLIF(LTRIM(RTRIM(Email)), N'') IS NULL
   OR NULLIF(LTRIM(RTRIM(Address)), N'') IS NULL;
GO
