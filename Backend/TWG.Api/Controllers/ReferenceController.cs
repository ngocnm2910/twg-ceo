using Microsoft.AspNetCore.Mvc;
using TWG.Data.Interfaces;
using TWG.Model.Common;

namespace TWG.Api.Controllers;

[ApiController]
[Route("api/reference")]
public sealed class ReferenceController : ControllerBase
{
    private readonly IHospitalDashboardRepository _repository;

    public ReferenceController(IHospitalDashboardRepository repository)
    {
        _repository = repository;
    }

    [HttpGet("departments")]
    public async Task<IActionResult> Departments()
    {
        try
        {
            return Ok(new ApiResponse<object>
            {
                Success = true,
                Data = await _repository.GetDepartmentsAsync()
            });
        }
        catch (Exception ex)
        {
            return StatusCode(StatusCodes.Status500InternalServerError, new ApiResponse<object>
            {
                Success = false,
                Message = ex.Message
            });
        }
    }
}
