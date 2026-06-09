using Microsoft.AspNetCore.Mvc;
using TWG.Data.Interfaces;
using TWG.Model.Common;
using TWG.Model.Dashboard;

namespace TWG.Api.Controllers;

[ApiController]
[Route("api/hospital-dashboard")]
public sealed class HospitalDashboardController : ControllerBase
{
    private readonly IHospitalDashboardRepository _repository;

    public HospitalDashboardController(IHospitalDashboardRepository repository)
    {
        _repository = repository;
    }

    [HttpGet("executive")]
    public Task<IActionResult> Executive([FromQuery] DashboardFilter filter)
        => Safe(() => _repository.GetExecutiveAsync(filter));

    [HttpGet("patient-encounter")]
    public Task<IActionResult> PatientEncounter([FromQuery] DashboardFilter filter)
        => Safe(() => _repository.GetPatientEncounterAsync(filter));

    [HttpGet("patient-analytics")]
    public Task<IActionResult> PatientAnalytics([FromQuery] DashboardFilter filter)
        => Safe(() => _repository.GetPatientAnalyticsAsync(filter));

    [HttpGet("revenue-billing")]
    public Task<IActionResult> RevenueBilling([FromQuery] DashboardFilter filter)
        => Safe(() => _repository.GetRevenueBillingAsync(filter));

    [HttpGet("service")]
    public Task<IActionResult> Service([FromQuery] DashboardFilter filter)
        => Safe(() => _repository.GetServiceAsync(filter));

    [HttpGet("lab")]
    public Task<IActionResult> Lab([FromQuery] DashboardFilter filter)
        => Safe(() => _repository.GetLabAsync(filter));

    [HttpGet("pharmacy-inventory")]
    public Task<IActionResult> PharmacyInventory([FromQuery] DashboardFilter filter)
        => Safe(() => _repository.GetPharmacyInventoryAsync(filter));

    [HttpGet("department")]
    public Task<IActionResult> Department([FromQuery] DashboardFilter filter)
        => Safe(() => _repository.GetDepartmentAsync(filter));

    private static async Task<IActionResult> Safe<T>(Func<Task<T>> action)
    {
        try
        {
            return new OkObjectResult(new ApiResponse<T>
            {
                Success = true,
                Data = await action()
            });
        }
        catch (Exception ex)
        {
            return new ObjectResult(new ApiResponse<object>
            {
                Success = false,
                Message = ex.Message
            })
            {
                StatusCode = StatusCodes.Status500InternalServerError
            };
        }
    }
}
