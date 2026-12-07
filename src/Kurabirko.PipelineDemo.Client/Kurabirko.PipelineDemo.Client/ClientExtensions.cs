using Microsoft.Extensions.DependencyInjection;

namespace Kurabirko.PipelineDemo.Client;

public static class ClientExtensions
{
    public static IHttpClientBuilder AddClient(this IServiceCollection services)
    {
        return services.AddHttpClient<PipelineDemoServiceClient>();
    }
}