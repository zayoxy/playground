namespace Sandbox;

internal interface IFizzBuzz
{
    string Run(int n);
    IEnumerable<string> RunLinq(int n);
    string RunLinqString(int n);
}
