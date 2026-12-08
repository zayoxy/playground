using System.Text;

namespace Sandbox;

internal class FizzBuzz : IFizzBuzz
{
    private readonly Dictionary<int, string> Map = new()
    {
        { 3, "Fizz" },
        { 5, "Buzz" },
        { 7, "Bazz" }
    };

    public string Run(int n)
    {
        StringBuilder sb = new();

        for (var i = 1; i <= n; i++)
        {
            var s = string.Empty;

            foreach (var keyValuePair in Map)
                if (i % keyValuePair.Key == 0)
                    s += keyValuePair.Value;

            if (string.IsNullOrEmpty(s)) s = i.ToString();

            sb.Append($"{s} ");
        }

        return sb.ToString();
    }

    public IEnumerable<string> RunLinq(int n)
    {
        return Enumerable.Range(1, n)
            .Select(i => (
                    i,
                    s: string.Join(string.Empty,
                        Map.Where(keyValue => i % keyValue.Key == 0).Select(keyValue => keyValue.Value))
                )
            )
            .Select(tuple => string.IsNullOrEmpty(tuple.s) ? tuple.i.ToString() : tuple.s);
    }

    public string RunLinqString(int n)
    {
        return string.Join(" ", RunLinq(n));
    }
}
