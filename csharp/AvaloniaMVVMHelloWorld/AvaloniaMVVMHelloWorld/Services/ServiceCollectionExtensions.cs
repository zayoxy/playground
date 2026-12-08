using Microsoft.Extensions.DependencyInjection;
using Microsoft.Extensions.Logging;
using AvaloniaMVVMHelloWorld.ViewModels;
using AvaloniaMVVMHelloWorld.Views;

namespace AvaloniaMVVMHelloWorld.Services;

public static class ServiceCollectionExtensions
{
    public static void AddCommonServices(this IServiceCollection collection)
    {
        collection.AddLogging(builder =>
        {
            builder.AddConsole();
            builder.SetMinimumLevel(LogLevel.Information);
        });

        collection.AddSingleton<MainWindowViewModel>();
        collection.AddTransient<MainWindow>();
    }
}
