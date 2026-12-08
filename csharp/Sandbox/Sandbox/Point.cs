namespace Sandbox;

public record Point(double x, double y)
{
    public double DistanceTo(Point other)
    {
        var dx = x - other.x;
        var dy = y - other.y;
        return Math.Sqrt(dx * dx + dy * dy);
    }
}