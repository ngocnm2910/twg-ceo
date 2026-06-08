using TWG.Model.Dashboard;

namespace TWG.Data.Interfaces;

public interface IHospitalDashboardRepository
{
    Task<HospitalDashboardResponse> GetExecutiveAsync(DashboardFilter filter);
    Task<DashboardSectionDto> GetPatientEncounterAsync(DashboardFilter filter);
    Task<DashboardSectionDto> GetPatientAnalyticsAsync(DashboardFilter filter);
    Task<DashboardSectionDto> GetRevenueBillingAsync(DashboardFilter filter);
    Task<DashboardSectionDto> GetServiceAsync(DashboardFilter filter);
    Task<DashboardSectionDto> GetLabAsync(DashboardFilter filter);
    Task<DashboardSectionDto> GetPharmacyInventoryAsync(DashboardFilter filter);
    Task<DashboardSectionDto> GetDepartmentAsync(DashboardFilter filter);
    Task<IReadOnlyList<ReferenceOptionDto>> GetDepartmentsAsync();
}
