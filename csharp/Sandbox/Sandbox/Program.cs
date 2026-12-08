using Microsoft.Extensions.DependencyInjection;
using Microsoft.Extensions.Logging;

namespace Sandbox;

internal class Program
{
    public static void Main(string[] args)
    {
        IServiceCollection services = new ServiceCollection();
        
        services.AddSingleton<IFizzBuzz, FizzBuzz>();
        services.AddScoped<FizzBuzzRunner>();
        services.AddLogging(builder => builder.AddConsole());
        
        using var provider = services.BuildServiceProvider();
        var runner = provider.GetRequiredService<FizzBuzzRunner>();

        const int n = 40;
        runner.RunDemo(n);

        var logger = provider.GetRequiredService<ILogger<Program>>();

        var t1 = new ValueTuple<int, string>(1, "Fizz");
        logger.LogInformation($"{t1}, {t1.Item1}, {t1.Item2}, {t1.GetType()}");
        var t2 = (2, "Buzz");
        logger.LogInformation($"{t2.Item1}, {t2.Item2}, {t2.GetType()}");
        var t3 = (i: 3, s: "Bazz");
        logger.LogInformation($"{t3.i}, {t3.s}, {t3.GetType()}");

        Point p1 = new(2.0, 1.0);
        Point p2 = new(5.0, 4.0);

        logger.LogInformation($"Distance from {p1} to {p2} is {p1.DistanceTo(p2)}");
        p1.Deconstruct(out var x, out var y);
    }
}