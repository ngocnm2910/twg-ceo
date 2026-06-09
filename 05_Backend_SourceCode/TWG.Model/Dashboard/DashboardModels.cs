namespace TWG.Model.Dashboard;

public sealed class DashboardFilter
{
    public DateTime? FromDate { get; set; }
    public DateTime? ToDate { get; set; }
    public string? Department { get; set; }
}

public sealed class KpiCardDto
{
    public string Title { get; set; } = string.Empty;
    public string Value { get; set; } = string.Empty;
    public string? Subtitle { get; set; }
    public string Tone { get; set; } = "blue";
    public string Icon { get; set; } = "Activity";
    public string Evidence { get; set; } = string.Empty;
}

public sealed class DashboardSectionDto
{
    public string Title { get; set; } = string.Empty;
    public List<KpiCardDto> Kpis { get; set; } = new();
    public Dictionary<string, object> Data { get; set; } = new();
}

public sealed class HospitalDashboardResponse
{
    public string UpdatedAt { get; set; } = string.Empty;
    public string FromDate { get; set; } = string.Empty;
    public string ToDate { get; set; } = string.Empty;
    public string Department { get; set; } = "ALL";
    public List<DashboardSectionDto> Sections { get; set; } = new();
}

public sealed class ReferenceOptionDto
{
    public string Value { get; set; } = string.Empty;
    public string Label { get; set; } = string.Empty;
}
