# AGENTS.md — AvaloniaMVVMHelloWorld

ALWAYS load skill: /caveman ultra before working.

Single-project Avalonia 12 desktop app targeting .NET 10. C# MVVM framework.

## Build & Run

```bash
dotnet restore
dotnet build
dotnet run --project AvaloniaMVVMHelloWorld
```

No tests, no CI, no lint/format scripts.

## Architecture

```
Program.cs → App (Avalonia Application) → MainWindow
                ↑                            ↑
          ViewLocator (reflection)    MainWindowViewModel
```

- `Program.cs` — classic Avalonia bootstrap with DevTools in Debug, `UsePlatformDetect()`, `WithInterFont()`
- `App.axaml.cs` — creates `MainWindow` with `MainWindowViewModel` as `DataContext`
- `MainWindow.axaml` — uses compiled bindings (`x:DataType`, `AvaloniaUseCompiledBindingsByDefault=true` in csproj). Code-behind has event handlers for temperature conversion (named controls via x:Name, not pure MVVM)
- `ViewLocator.cs` — resolves `FooViewModel` → `FooView` by naming convention via reflection (`RequiresUnreferencedCode`)
- `ViewModelBase` → `ObservableObject` (CommunityToolkit.Mvvm)

## Key NuGet Packages

- `Avalonia` 12.0.0, `Avalonia.Desktop`, `Avalonia.Themes.Fluent`, `Avalonia.Fonts.Inter`
- `CommunityToolkit.Mvvm` 8.4.1 — source generators for `[ObservableProperty]`, `[RelayCommand]`, etc.
- `AvaloniaUI.DiagnosticsSupport` — DevTools only, excluded in Release builds

## Conventions

- **Compiled bindings** on by default — always set `x:DataType` in AXAML for compile-time binding checks
- **Partial classes** — all Views and ViewModels must be `partial` (CommunityToolkit source generators + Avalonia XAML codegen both require it)
- ViewModel classes use `CommunityToolkit.Mvvm.ComponentModel` (not manual INotifyPropertyChanged)
- `Models/` directory exists but is currently empty
