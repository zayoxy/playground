using CommunityToolkit.Mvvm.ComponentModel;

namespace AvaloniaMVVMHelloWorld.ViewModels;

public partial class MainWindowViewModel : ViewModelBase
{
    public string Greeting { get; } = "Welcome to Avalonia! Hello World!";
}