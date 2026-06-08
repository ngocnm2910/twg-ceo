using Dapper;
using Microsoft.Extensions.Configuration;
using TWG.Data.Interfaces;
using TWG.Model.Dashboard;

namespace TWG.Data.Repositories;

public sealed class HospitalDashboardRepository : BaseRepository, IHospitalDashboardRepository
{
    public HospitalDashboardRepository(IConfiguration configuration) : base(configuration)
    {
    }

    private static (DateTime FromDate, DateTime ToDate, string Department) Normalize(DashboardFilter filter)
    {
        var today = DateTime.Today;
        var from = filter.FromDate?.Date ?? new DateTime(today.Year, today.Month, 1);
        var to = filter.ToDate?.Date ?? new DateTime(today.Year, today.Month, DateTime.DaysInMonth(today.Year, today.Month));
        var department = string.IsNullOrWhiteSpace(filter.Department) ? "ALL" : filter.Department.Trim();
        return (from, to, department);
    }

    private static string Money(decimal value)
    {
        if (Math.Abs(value) >= 1_000_000_000) return $"{value / 1_000_000_000:0.##}B VND";
        if (Math.Abs(value) >= 1_000_000) return $"{value / 1_000_000:0.##}M VND";
        return $"{value:N0} VND";
    }

    private static KpiCardDto Kpi(string title, string value, string icon, string tone, string evidence, string? subtitle = null)
        => new()
        {
            Title = title,
            Value = value,
            Icon = icon,
            Tone = tone,
            Subtitle = subtitle ?? "Dữ liệu trong kỳ lọc",
            Evidence = evidence
        };

    public async Task<HospitalDashboardResponse> GetExecutiveAsync(DashboardFilter filter)
    {
        var (from, to, department) = Normalize(filter);

        var response = new HospitalDashboardResponse
        {
            UpdatedAt = DateTime.Now.ToString("HH:mm dd/MM/yyyy"),
            FromDate = from.ToString("yyyy-MM-dd"),
            ToDate = to.ToString("yyyy-MM-dd"),
            Department = department
        };

        response.Sections.Add(await GetExecutiveSummaryAsync(filter));
        response.Sections.Add(await GetPatientEncounterAsync(filter));
        response.Sections.Add(await GetRevenueBillingAsync(filter));
        response.Sections.Add(await GetServiceAsync(filter));
        response.Sections.Add(await GetLabAsync(filter));
        response.Sections.Add(await GetPharmacyInventoryAsync(filter));
        response.Sections.Add(await GetDepartmentAsync(filter));

        return response;
    }

    private async Task<DashboardSectionDto> GetExecutiveSummaryAsync(DashboardFilter filter)
    {
        var (from, to, _) = Normalize(filter);
        await using var connection = CreateConnection();

        var patientCount = await connection.ExecuteScalarAsync<int>(@"
SELECT COUNT(DISTINCT PatientCode)
FROM [Dashboard].[vw_Encounter]
WHERE [ReportDate] BETWEEN @FromDate AND @ToDate
  AND PatientCode IS NOT NULL;", new { FromDate = from, ToDate = to });

        var encounters = await connection.ExecuteScalarAsync<int>(@"
SELECT COUNT(1)
FROM [Dashboard].[vw_Encounter]
WHERE [ReportDate] BETWEEN @FromDate AND @ToDate;", new { FromDate = from, ToDate = to });

        var grossRevenue = await connection.ExecuteScalarAsync<decimal>(@"
SELECT COALESCE(SUM(TotalCost), 0)
FROM [Dashboard].[vw_Billing]
WHERE [ReportDate] IS NULL OR [ReportDate] BETWEEN @FromDate AND @ToDate;", new { FromDate = from, ToDate = to });

        var paidAmount = await connection.ExecuteScalarAsync<decimal>(@"
SELECT COALESCE(SUM(TotalPaid), 0)
FROM [Dashboard].[vw_Billing]
WHERE [ReportDate] IS NULL OR [ReportDate] BETWEEN @FromDate AND @ToDate;", new { FromDate = from, ToDate = to });

        var serviceItems = await connection.ExecuteScalarAsync<int>(@"
SELECT COUNT(1)
FROM [Dashboard].[vw_ServiceOrderItem]
WHERE [ReportDate] IS NULL OR [ReportDate] BETWEEN @FromDate AND @ToDate;", new { FromDate = from, ToDate = to });

        var labResults = await connection.ExecuteScalarAsync<int>(@"
SELECT COUNT(1)
FROM [Dashboard].[vw_LabResult]
WHERE [ReportDate] IS NULL OR [ReportDate] BETWEEN @FromDate AND @ToDate;", new { FromDate = from, ToDate = to });

        var prescriptions = await connection.ExecuteScalarAsync<int>(@"
SELECT COUNT(1)
FROM [Pharmacy].[Prescription]
WHERE [PrescriptionDate] IS NULL OR TRY_CONVERT(date, [PrescriptionDate]) BETWEEN @FromDate AND @ToDate;", new { FromDate = from, ToDate = to });

        var encounterTrend = await connection.QueryAsync<object>(@"
SELECT FORMAT([ReportDate], 'dd/MM') AS [label], COUNT(1) AS [value]
FROM [Dashboard].[vw_Encounter]
WHERE [ReportDate] BETWEEN @FromDate AND @ToDate
GROUP BY FORMAT([ReportDate], 'dd/MM'), [ReportDate]
ORDER BY [ReportDate];", new { FromDate = from, ToDate = to });

        var revenueByDepartment = await connection.QueryAsync<object>(@"
SELECT TOP 10 [DepartmentLabel] AS [label],
       CAST(SUM(COALESCE([TotalCost], 0)) AS decimal(18,2)) AS [value]
FROM [Dashboard].[vw_Billing]
WHERE [ReportDate] IS NULL OR [ReportDate] BETWEEN @FromDate AND @ToDate
GROUP BY [DepartmentLabel]
ORDER BY SUM(COALESCE([TotalCost], 0)) DESC;", new { FromDate = from, ToDate = to });

        var topServices = await connection.QueryAsync<object>(@"
SELECT TOP 10 [ServiceLabel] AS [label], COUNT(1) AS [value]
FROM [Dashboard].[vw_ServiceOrderItem]
WHERE [ReportDate] IS NULL OR [ReportDate] BETWEEN @FromDate AND @ToDate
GROUP BY [ServiceLabel]
ORDER BY COUNT(1) DESC;", new { FromDate = from, ToDate = to });

        return new DashboardSectionDto
        {
            Title = "Executive Summary",
            Kpis =
            {
                Kpi("Bệnh nhân trong kỳ", patientCount.ToString("N0"), "Users", "blue", "Dashboard.vw_Encounter COUNT DISTINCT PatientCode by ReportDate"),
                Kpi("Lượt khám trong kỳ", encounters.ToString("N0"), "Stethoscope", "purple", "Dashboard.vw_Encounter COUNT by ReportDate"),
                Kpi("Doanh thu phát sinh", Money(grossRevenue), "CircleDollarSign", "orange", "Dashboard.vw_Billing SUM(TotalCost) by ReportDate"),
                Kpi("Đã thu tiền", Money(paidAmount), "Wallet", "green", "Dashboard.vw_Billing SUM(TotalPaid) by ReportDate"),
                Kpi("Dòng dịch vụ", serviceItems.ToString("N0"), "ClipboardPlus", "blue", "Dashboard.vw_ServiceOrderItem COUNT by ReportDate"),
                Kpi("Kết quả xét nghiệm", labResults.ToString("N0"), "FlaskConical", "teal", "Dashboard.vw_LabResult COUNT by ReportDate"),
                Kpi("Đơn thuốc", prescriptions.ToString("N0"), "Pill", "blue", "Pharmacy.Prescription COUNT by PrescriptionDate")
            },
            Data =
            {
                ["encounterTrend"] = encounterTrend,
                ["revenueByDepartment"] = revenueByDepartment,
                ["topServices"] = topServices
            }
        };
    }

    public async Task<DashboardSectionDto> GetPatientEncounterAsync(DashboardFilter filter)
    {
        var (from, to, department) = Normalize(filter);
        await using var connection = CreateConnection();

        var totalPatients = await connection.ExecuteScalarAsync<int>(@"
SELECT COUNT(DISTINCT PatientCode)
FROM [Dashboard].[vw_Encounter]
WHERE [ReportDate] BETWEEN @FromDate AND @ToDate
  AND (@Department = 'ALL' OR [DepartmentCode] = @Department)
  AND PatientCode IS NOT NULL;", new { FromDate = from, ToDate = to, Department = department });

        var encounters = await connection.ExecuteScalarAsync<int>(@"
SELECT COUNT(1)
FROM [Dashboard].[vw_Encounter]
WHERE [ReportDate] BETWEEN @FromDate AND @ToDate
  AND (@Department = 'ALL' OR [DepartmentCode] = @Department);", new { FromDate = from, ToDate = to, Department = department });

        var medicalRecords = await connection.ExecuteScalarAsync<int>("SELECT COUNT(1) FROM [Clinical].[MedicalRecord];");

        var discharged = await connection.ExecuteScalarAsync<int>(@"
SELECT COUNT(1)
FROM [Dashboard].[vw_Encounter]
WHERE [DischargeTime] IS NOT NULL
  AND [ReportDate] BETWEEN @FromDate AND @ToDate
  AND (@Department = 'ALL' OR [DepartmentCode] = @Department);", new { FromDate = from, ToDate = to, Department = department });

        var trend = await connection.QueryAsync<object>(@"
SELECT FORMAT([ReportDate], 'dd/MM') AS [label], COUNT(1) AS [value]
FROM [Dashboard].[vw_Encounter]
WHERE [ReportDate] BETWEEN @FromDate AND @ToDate
  AND (@Department = 'ALL' OR [DepartmentCode] = @Department)
GROUP BY FORMAT([ReportDate], 'dd/MM'), [ReportDate]
ORDER BY [ReportDate];", new { FromDate = from, ToDate = to, Department = department });

        var byDepartment = await connection.QueryAsync<object>(@"
SELECT TOP 15 [DepartmentLabel] AS [label], COUNT(1) AS [value]
FROM [Dashboard].[vw_Encounter]
WHERE [ReportDate] BETWEEN @FromDate AND @ToDate
  AND (@Department = 'ALL' OR [DepartmentCode] = @Department)
GROUP BY [DepartmentLabel]
ORDER BY COUNT(1) DESC;", new { FromDate = from, ToDate = to, Department = department });

        return new DashboardSectionDto
        {
            Title = "Patient & Encounter",
            Kpis =
            {
                Kpi("Bệnh nhân trong kỳ", totalPatients.ToString("N0"), "Users", "blue", "Dashboard.vw_Encounter COUNT DISTINCT PatientCode filtered by ReportDate/DepartmentCode"),
                Kpi("Lượt khám", encounters.ToString("N0"), "Stethoscope", "purple", "Dashboard.vw_Encounter COUNT(*) filtered by ReportDate/DepartmentCode"),
                Kpi("Hồ sơ bệnh án", medicalRecords.ToString("N0"), "FileText", "teal", "Clinical.MedicalRecord COUNT(*)"),
                Kpi("Đã hoàn tất", discharged.ToString("N0"), "LogOut", "green", "Dashboard.vw_Encounter WHERE DischargeTime IS NOT NULL")
            },
            Data =
            {
                ["encounterTrend"] = trend,
                ["encountersByDepartment"] = byDepartment
            }
        };
    }


    public async Task<DashboardSectionDto> GetPatientAnalyticsAsync(DashboardFilter filter)
    {
        await using var connection = CreateConnection();

        var totalPatients = await connection.ExecuteScalarAsync<int>("SELECT COUNT(1) FROM [Dashboard].[vw_Patient];");

        var withPhone = await connection.ExecuteScalarAsync<int>(@"
SELECT COUNT(1)
FROM [Dashboard].[vw_Patient]
WHERE NULLIF(LTRIM(RTRIM([PhoneNumber])), N'') IS NOT NULL;");

        var missingPhone = await connection.ExecuteScalarAsync<int>(@"
SELECT COUNT(1)
FROM [Dashboard].[vw_Patient]
WHERE NULLIF(LTRIM(RTRIM([PhoneNumber])), N'') IS NULL;");

        var withEmail = await connection.ExecuteScalarAsync<int>(@"
SELECT COUNT(1)
FROM [Dashboard].[vw_Patient]
WHERE NULLIF(LTRIM(RTRIM([Email])), N'') IS NOT NULL;");

        var missingEmail = await connection.ExecuteScalarAsync<int>(@"
SELECT COUNT(1)
FROM [Dashboard].[vw_Patient]
WHERE NULLIF(LTRIM(RTRIM([Email])), N'') IS NULL;");

        var missingAddress = await connection.ExecuteScalarAsync<int>(@"
SELECT COUNT(1)
FROM [Dashboard].[vw_Patient]
WHERE NULLIF(LTRIM(RTRIM([Address])), N'') IS NULL;");

        var missingDateOfBirth = await connection.ExecuteScalarAsync<int>(@"
SELECT COUNT(1)
FROM [Dashboard].[vw_Patient]
WHERE [DateOfBirth] IS NULL;");

        var ageGroups = await connection.QueryAsync<object>(@"
SELECT AgeGroup AS [label], COUNT(1) AS [value]
FROM
(
    SELECT
        CASE
            WHEN [DateOfBirth] IS NULL THEN N'Không có ngày sinh'
            WHEN DATEDIFF(YEAR, [DateOfBirth], GETDATE()) BETWEEN 0 AND 5 THEN N'0 - 5 tuổi'
            WHEN DATEDIFF(YEAR, [DateOfBirth], GETDATE()) BETWEEN 6 AND 17 THEN N'6 - 17 tuổi'
            WHEN DATEDIFF(YEAR, [DateOfBirth], GETDATE()) BETWEEN 18 AND 30 THEN N'18 - 30 tuổi'
            WHEN DATEDIFF(YEAR, [DateOfBirth], GETDATE()) BETWEEN 31 AND 45 THEN N'31 - 45 tuổi'
            WHEN DATEDIFF(YEAR, [DateOfBirth], GETDATE()) BETWEEN 46 AND 60 THEN N'46 - 60 tuổi'
            ELSE N'Trên 60 tuổi'
        END AS AgeGroup
    FROM [Dashboard].[vw_Patient]
) x
GROUP BY AgeGroup
ORDER BY
    CASE AgeGroup
        WHEN N'0 - 5 tuổi' THEN 1
        WHEN N'6 - 17 tuổi' THEN 2
        WHEN N'18 - 30 tuổi' THEN 3
        WHEN N'31 - 45 tuổi' THEN 4
        WHEN N'46 - 60 tuổi' THEN 5
        WHEN N'Trên 60 tuổi' THEN 6
        ELSE 7
    END;");

        var genderDistribution = await connection.QueryAsync<object>(@"
SELECT
    COALESCE(NULLIF(LTRIM(RTRIM([Gender])), N''), N'Không xác định') AS [label],
    COUNT(1) AS [value]
FROM [Dashboard].[vw_Patient]
GROUP BY COALESCE(NULLIF(LTRIM(RTRIM([Gender])), N''), N'Không xác định')
ORDER BY COUNT(1) DESC;");

        var cityDistribution = await connection.QueryAsync<object>(@"
SELECT TOP 15
    COALESCE(NULLIF(LTRIM(RTRIM([CityLabel])), N''), N'Không xác định') AS [label],
    COUNT(1) AS [value]
FROM [Dashboard].[vw_Patient]
GROUP BY COALESCE(NULLIF(LTRIM(RTRIM([CityLabel])), N''), N'Không xác định')
ORDER BY COUNT(1) DESC;");

        var dataQuality = await connection.QueryAsync<object>(@"
SELECT N'Thiếu số điện thoại' AS [label], @MissingPhone AS [value]
UNION ALL SELECT N'Thiếu email', @MissingEmail
UNION ALL SELECT N'Thiếu địa chỉ', @MissingAddress
UNION ALL SELECT N'Thiếu ngày sinh', @MissingDateOfBirth;", new
        {
            MissingPhone = missingPhone,
            MissingEmail = missingEmail,
            MissingAddress = missingAddress,
            MissingDateOfBirth = missingDateOfBirth
        });

        var birthdaysNextMonth = await connection.QueryAsync<object>(@"
SELECT TOP 200
    [PatientCode] AS [Mã bệnh nhân],
    [FullName] AS [Họ tên],
    CONVERT(varchar(10), [DateOfBirth], 103) AS [Ngày sinh],
    [PhoneNumber] AS [Điện thoại],
    [Email],
    [Address] AS [Địa chỉ]
FROM [Dashboard].[vw_Patient]
WHERE [DateOfBirth] IS NOT NULL
  AND MONTH([DateOfBirth]) = MONTH(DATEADD(MONTH, 1, GETDATE()))
ORDER BY DAY([DateOfBirth]), [FullName];");

        var missingContactList = await connection.QueryAsync<object>(@"
SELECT TOP 300
    [PatientCode] AS [Mã bệnh nhân],
    [FullName] AS [Họ tên],
    CONVERT(varchar(10), [DateOfBirth], 103) AS [Ngày sinh],
    [PhoneNumber] AS [Điện thoại],
    [Email],
    [Address] AS [Địa chỉ],
    CASE
        WHEN NULLIF(LTRIM(RTRIM([PhoneNumber])), N'') IS NULL
         AND NULLIF(LTRIM(RTRIM([Email])), N'') IS NULL THEN N'Thiếu SĐT và Email'
        WHEN NULLIF(LTRIM(RTRIM([PhoneNumber])), N'') IS NULL THEN N'Thiếu SĐT'
        WHEN NULLIF(LTRIM(RTRIM([Email])), N'') IS NULL THEN N'Thiếu Email'
        ELSE N'Đủ thông tin'
    END AS [Thông tin thiếu]
FROM [Dashboard].[vw_Patient]
WHERE NULLIF(LTRIM(RTRIM([PhoneNumber])), N'') IS NULL
   OR NULLIF(LTRIM(RTRIM([Email])), N'') IS NULL
ORDER BY [FullName];");

        return new DashboardSectionDto
        {
            Title = "Phân tích bệnh nhân",
            Kpis =
            {
                Kpi("Tổng số bệnh nhân", totalPatients.ToString("N0"), "Users", "blue", "Master.Patient COUNT(*)", "Tất cả hồ sơ bệnh nhân"),
                Kpi("Có số điện thoại", withPhone.ToString("N0"), "Phone", "green", "Master.Patient PhoneNumber IS NOT NULL", "Có thể liên hệ qua SĐT"),
                Kpi("Thiếu số điện thoại", missingPhone.ToString("N0"), "PhoneOff", "red", "Master.Patient PhoneNumber IS NULL", "Cần cập nhật"),
                Kpi("Có email", withEmail.ToString("N0"), "Mail", "green", "Master.Patient Email IS NOT NULL", "Có thể liên hệ email"),
                Kpi("Thiếu email", missingEmail.ToString("N0"), "MailX", "orange", "Master.Patient Email IS NULL", "Cần cập nhật"),
                Kpi("Thiếu địa chỉ", missingAddress.ToString("N0"), "MapPinOff", "orange", "Master.Patient Address IS NULL", "Cần cập nhật"),
                Kpi("Thiếu ngày sinh", missingDateOfBirth.ToString("N0"), "CalendarX", "red", "Master.Patient DateOfBirth IS NULL", "Ảnh hưởng phân tích tuổi/sinh nhật")
            },
            Data =
            {
                ["ageGroups"] = ageGroups,
                ["genderDistribution"] = genderDistribution,
                ["cityDistribution"] = cityDistribution,
                ["dataQuality"] = dataQuality,
                ["birthdaysNextMonth"] = birthdaysNextMonth,
                ["missingContactList"] = missingContactList
            }
        };
    }


    public async Task<DashboardSectionDto> GetRevenueBillingAsync(DashboardFilter filter)
    {
        var (from, to, department) = Normalize(filter);
        await using var connection = CreateConnection();

        var total = await connection.QuerySingleAsync<(decimal GrossRevenue, decimal PaidAmount, decimal InsurancePaid, int InvoiceCount)>(@"
SELECT
    COALESCE(SUM([TotalCost]), 0) AS GrossRevenue,
    COALESCE(SUM([TotalPaid]), 0) AS PaidAmount,
    COALESCE(SUM([InsurancePaidAmount]), 0) AS InsurancePaid,
    (SELECT COUNT(1) FROM [Billing].[Invoice]) AS InvoiceCount
FROM [Dashboard].[vw_Billing]
WHERE ([ReportDate] IS NULL OR [ReportDate] BETWEEN @FromDate AND @ToDate)
  AND (@Department = 'ALL' OR [DepartmentCode] = @Department);", new { FromDate = from, ToDate = to, Department = department });

        var revenueByDepartment = await connection.QueryAsync<object>(@"
SELECT TOP 15 [DepartmentLabel] AS [label], CAST(SUM(COALESCE([TotalCost], 0)) / 1000000.0 AS decimal(18,2)) AS [value]
FROM [Dashboard].[vw_Billing]
WHERE (@Department = 'ALL' OR [DepartmentCode] = @Department)
GROUP BY [DepartmentLabel]
ORDER BY SUM(COALESCE([TotalCost], 0)) DESC;", new { Department = department });

        var billingSummary = await connection.QueryAsync<object>(@"
SELECT TOP 50 [EncounterCode], [PatientCode], [DepartmentLabel] AS Department, [TotalCost], [TotalPaid], [AdvanceAmount], [DiscountAmount], [InsurancePaidAmount]
FROM [Dashboard].[vw_Billing]
WHERE (@Department = 'ALL' OR [DepartmentCode] = @Department)
ORDER BY [TotalCost] DESC;", new { Department = department });

        return new DashboardSectionDto
        {
            Title = "Revenue & Billing",
            Kpis =
            {
                Kpi("Doanh thu phát sinh", Money(total.GrossRevenue), "CircleDollarSign", "orange", "Dashboard.vw_Billing SUM(TotalCost)"),
                Kpi("Đã thu tiền", Money(total.PaidAmount), "Wallet", "green", "Dashboard.vw_Billing SUM(TotalPaid)"),
                Kpi("Insurance Paid", Money(total.InsurancePaid), "ShieldPlus", "teal", "Dashboard.vw_Billing SUM(InsurancePaidAmount)"),
                Kpi("Invoice Count", total.InvoiceCount.ToString("N0"), "Receipt", "blue", "Billing.Invoice COUNT(*)")
            },
            Data =
            {
                ["revenueByDepartment"] = revenueByDepartment,
                ["billingSummary"] = billingSummary
            }
        };
    }

    public async Task<DashboardSectionDto> GetServiceAsync(DashboardFilter filter)
    {
        var (from, to, department) = Normalize(filter);
        await using var connection = CreateConnection();

        var serviceOrders = await connection.ExecuteScalarAsync<int>("SELECT COUNT(1) FROM [Svc].[ServiceOrder];");
        var serviceItems = await connection.ExecuteScalarAsync<int>(@"
SELECT COUNT(1)
FROM [Dashboard].[vw_ServiceOrderItem]
WHERE ([ReportDate] IS NULL OR [ReportDate] BETWEEN @FromDate AND @ToDate)
  AND (@Department = 'ALL' OR [DepartmentCode] = @Department);", new { FromDate = from, ToDate = to, Department = department });

        var serviceCatalog = await connection.ExecuteScalarAsync<int>("SELECT COUNT(1) FROM [Svc].[ServiceCatalog];");

        var topServices = await connection.QueryAsync<object>(@"
SELECT TOP 15 [ServiceLabel] AS [label], COUNT(1) AS [value]
FROM [Dashboard].[vw_ServiceOrderItem]
WHERE (@Department = 'ALL' OR [DepartmentCode] = @Department)
GROUP BY [ServiceLabel]
ORDER BY COUNT(1) DESC;", new { Department = department });

        var byDepartment = await connection.QueryAsync<object>(@"
SELECT TOP 15 [DepartmentLabel] AS [label], COUNT(1) AS [value]
FROM [Dashboard].[vw_ServiceOrderItem]
GROUP BY [DepartmentLabel]
ORDER BY COUNT(1) DESC;");

        return new DashboardSectionDto
        {
            Title = "Service Orders",
            Kpis =
            {
                Kpi("Phiếu chỉ định", serviceOrders.ToString("N0"), "ClipboardPlus", "blue", "Svc.ServiceOrder COUNT(*)"),
                Kpi("Dòng dịch vụ", serviceItems.ToString("N0"), "ListChecks", "purple", "Dashboard.vw_ServiceOrderItem COUNT(*)"),
                Kpi("Danh mục dịch vụ", serviceCatalog.ToString("N0"), "Library", "teal", "Svc.ServiceCatalog COUNT(*)")
            },
            Data =
            {
                ["topServices"] = topServices,
                ["serviceByDepartment"] = byDepartment
            }
        };
    }

    public async Task<DashboardSectionDto> GetLabAsync(DashboardFilter filter)
    {
        var (from, to, _) = Normalize(filter);
        await using var connection = CreateConnection();

        var labOrders = await connection.ExecuteScalarAsync<int>("SELECT COUNT(1) FROM [Lab].[LabOrder];");
        var labResults = await connection.ExecuteScalarAsync<int>("SELECT COUNT(1) FROM [Lab].[LabResult];");
        var abnormalFlags = await connection.ExecuteScalarAsync<int>("SELECT COUNT(1) FROM [Dashboard].[vw_LabResult] WHERE NULLIF([AbnormalFlag], '') IS NOT NULL;");

        var topTests = await connection.QueryAsync<object>(@"
SELECT TOP 15 COALESCE(NULLIF([TestName], ''), NULLIF([HISServiceCode], ''), NULLIF([LISServiceCode], ''), N'Không xác định') AS [label], COUNT(1) AS [value]
FROM [Dashboard].[vw_LabResult]
WHERE [ReportDate] IS NULL OR [ReportDate] BETWEEN @FromDate AND @ToDate
GROUP BY COALESCE(NULLIF([TestName], ''), NULLIF([HISServiceCode], ''), NULLIF([LISServiceCode], ''), N'Không xác định')
ORDER BY COUNT(1) DESC;", new { FromDate = from, ToDate = to });

        var recentResults = await connection.QueryAsync<object>(@"
SELECT TOP 50 [PatientCode], [SpecimenId], [TestName], [ResultValue], [Unit], [ReferenceRange], [AbnormalFlag], [UploadedAt]
FROM [Dashboard].[vw_LabResult]
ORDER BY [UploadedAt] DESC;");

        return new DashboardSectionDto
        {
            Title = "Laboratory",
            Kpis =
            {
                Kpi("Phiếu xét nghiệm", labOrders.ToString("N0"), "FlaskConical", "blue", "Lab.LabOrder COUNT(*)"),
                Kpi("Kết quả xét nghiệm", labResults.ToString("N0"), "TestTube2", "green", "Lab.LabResult COUNT(*)"),
                Kpi("Kết quả bất thường", abnormalFlags.ToString("N0"), "AlertTriangle", "red", "Dashboard.vw_LabResult WHERE AbnormalFlag IS NOT NULL")
            },
            Data =
            {
                ["topTests"] = topTests,
                ["recentResults"] = recentResults
            }
        };
    }

    public async Task<DashboardSectionDto> GetPharmacyInventoryAsync(DashboardFilter filter)
    {
        await using var connection = CreateConnection();

        var itemMaster = await connection.ExecuteScalarAsync<int>("SELECT COUNT(1) FROM [Pharmacy].[Item];");
        var prescriptions = await connection.ExecuteScalarAsync<int>("SELECT COUNT(1) FROM [Pharmacy].[Prescription];");
        var warehouses = await connection.ExecuteScalarAsync<int>("SELECT COUNT(1) FROM [Inventory].[Warehouse];");
        var closingQty = await connection.ExecuteScalarAsync<decimal>("SELECT COALESCE(SUM([ClosingQty]),0) FROM [Dashboard].[vw_PharmacyInventory];");

        var topInventory = await connection.QueryAsync<object>(@"
SELECT TOP 15 [ItemLabel] AS [label], SUM(COALESCE([ClosingQty], 0)) AS [value]
FROM [Dashboard].[vw_PharmacyInventory]
GROUP BY [ItemLabel]
ORDER BY SUM(COALESCE([ClosingQty], 0)) DESC;");

        var stockByWarehouse = await connection.QueryAsync<object>(@"
SELECT TOP 15 [WarehouseName] AS [label], SUM(COALESCE([ClosingQty], 0)) AS [value]
FROM [Dashboard].[vw_PharmacyInventory]
GROUP BY [WarehouseName]
ORDER BY SUM(COALESCE([ClosingQty], 0)) DESC;");

        return new DashboardSectionDto
        {
            Title = "Pharmacy & Inventory",
            Kpis =
            {
                Kpi("Danh mục thuốc/vật tư", itemMaster.ToString("N0"), "Pill", "blue", "Pharmacy.Item COUNT(*)"),
                Kpi("Đơn thuốc", prescriptions.ToString("N0"), "ScrollText", "purple", "Pharmacy.Prescription COUNT(*)"),
                Kpi("Kho", warehouses.ToString("N0"), "Warehouse", "teal", "Inventory.Warehouse COUNT(*)"),
                Kpi("Tồn cuối", closingQty.ToString("N0"), "Boxes", "orange", "Dashboard.vw_PharmacyInventory SUM(ClosingQty)")
            },
            Data =
            {
                ["topInventory"] = topInventory,
                ["stockByWarehouse"] = stockByWarehouse
            }
        };
    }

    public async Task<DashboardSectionDto> GetDepartmentAsync(DashboardFilter filter)
    {
        var (from, to, department) = Normalize(filter);
        await using var connection = CreateConnection();

        var departments = await connection.ExecuteScalarAsync<int>("SELECT COUNT(1) FROM [Dashboard].[vw_Department];");

        var patientByDepartment = await connection.QueryAsync<object>(@"
SELECT TOP 20 [DepartmentLabel] AS [label], COUNT(1) AS [value]
FROM [Dashboard].[vw_Encounter]
WHERE [ReportDate] BETWEEN @FromDate AND @ToDate
  AND (@Department = 'ALL' OR [DepartmentCode] = @Department)
GROUP BY [DepartmentLabel]
ORDER BY COUNT(1) DESC;", new { FromDate = from, ToDate = to, Department = department });

        var revenueByDepartment = await connection.QueryAsync<object>(@"
SELECT TOP 20 [DepartmentLabel] AS [label], CAST(SUM(COALESCE([TotalCost], 0)) / 1000000.0 AS decimal(18,2)) AS [value]
FROM [Dashboard].[vw_Billing]
WHERE (@Department = 'ALL' OR [DepartmentCode] = @Department)
GROUP BY [DepartmentLabel]
ORDER BY SUM(COALESCE([TotalCost], 0)) DESC;", new { Department = department });

        var departmentTable = await connection.QueryAsync<object>(@"
SELECT TOP 20
    e.[DepartmentLabel] AS Department,
    COUNT(DISTINCT e.[EncounterCode]) AS Encounters,
    CAST(SUM(COALESCE(b.[TotalCost], 0)) AS decimal(18,2)) AS Revenue,
    CAST(AVG(COALESCE(b.[TotalCost], 0)) AS decimal(18,2)) AS AverageBill
FROM [Dashboard].[vw_Encounter] e
LEFT JOIN [Dashboard].[vw_Billing] b ON b.[EncounterCode] = e.[EncounterCode]
WHERE e.[ReportDate] BETWEEN @FromDate AND @ToDate
  AND (@Department = 'ALL' OR e.[DepartmentCode] = @Department)
GROUP BY e.[DepartmentLabel]
ORDER BY SUM(COALESCE(b.[TotalCost], 0)) DESC;", new { FromDate = from, ToDate = to, Department = department });

        return new DashboardSectionDto
        {
            Title = "Department Performance",
            Kpis =
            {
                Kpi("Khoa phòng", departments.ToString("N0"), "Building2", "blue", "Dashboard.vw_Department COUNT(*)")
            },
            Data =
            {
                ["patientByDepartment"] = patientByDepartment,
                ["revenueByDepartment"] = revenueByDepartment,
                ["departmentTable"] = departmentTable
            }
        };
    }

    public async Task<IReadOnlyList<ReferenceOptionDto>> GetDepartmentsAsync()
    {
        await using var connection = CreateConnection();

        var rows = await connection.QueryAsync<ReferenceOptionDto>(@"
SELECT
    DepartmentCode AS [Value],
    DepartmentLabel AS [Label]
FROM [Dashboard].[vw_Department]
WHERE DepartmentCode IS NOT NULL
ORDER BY DepartmentLabel;");

        return rows.ToList();
    }
}
