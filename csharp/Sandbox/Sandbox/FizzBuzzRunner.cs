using Microsoft.Extensions.Logging;

namespace Sandbox;

internal class FizzBuzzRunner(IFizzBuzz fizzBuzz, ILogger<FizzBuzzRunner> logger)
{
    public void RunDemo(int n)
    {
        logger.LogInformation("FizzBuzzRunner says:");
        logger.LogInformation("  Run({N})        : {Result}", n, fizzBuzz.Run(n));
        logger.LogInformation("  RunLinqString({N}) : {Result}", n, fizzBuzz.RunLinqString(n));
    }
}
