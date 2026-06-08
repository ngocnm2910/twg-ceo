using Microsoft.Data.SqlClient;
using Microsoft.Extensions.Configuration;

namespace TWG.Data.Repositories;

public abstract class BaseRepository
{
    private readonly IConfiguration _configuration;

    protected BaseRepository(IConfiguration configuration)
    {
        _configuration = configuration;
    }

    protected SqlConnection CreateConnection()
    {
        var connectionString = _configuration.GetConnectionString("DefaultConnection")
            ?? throw new InvalidOperationException("Missing DefaultConnection in appsettings.json");

        return new SqlConnection(connectionString);
    }
}
