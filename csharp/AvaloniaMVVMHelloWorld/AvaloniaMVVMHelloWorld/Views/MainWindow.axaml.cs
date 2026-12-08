using Avalonia.Controls;
using Avalonia.Interactivity;
using Microsoft.Extensions.Logging;
using System.Diagnostics;
using Avalonia.Input;

namespace AvaloniaMVVMHelloWorld.Views;

public partial class MainWindow : Window
{
    private readonly ILogger<MainWindow> _logger;
    
    public MainWindow(ILogger<MainWindow> logger)
    {
        InitializeComponent();
        _logger = logger;
    }

    private void Button_OnClick(object? sender, RoutedEventArgs e)
    {
        Convert();
    }

    private void TextBoxCelsius_OnTextChanged(object? sender, TextChangedEventArgs e)
    {
        Convert();
    }
    
    private void Convert()
    {
        // https://docs.avaloniaui.net/docs/get-started/starter-tutorial/
        if (double.TryParse(TextBoxCelsius.Text, out double C))
        {
            var F = C * (9d / 5d) + 32;
            TextBoxFarenheit.Text = F.ToString("0.0");
            _logger.LogInformation("Converted {Celsius}°C to {Fahrenheit}°F", C, F);
        }
        else
        {
            TextBoxCelsius.Text = "0";
            TextBoxFarenheit.Text = "0";
            _logger.LogWarning("Invalid Celsius input, reset to 0");
        }
    }
}