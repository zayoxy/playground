# AGENTS.md

> **Mode: caveman ultra** — use installed skill `~/.agents/skills/caveman/SKILL.md`. All comms in ultra-compressed caveman speak. No articles, filler, pleasantries. Technical terms exact. Code/commits/security warnings: normal English.

## Build & Run

```bash
dotnet build      # from repo root or Sandbox/
dotnet run        # auto-discovers single startup project
```

Single project: `Sandbox/Sandbox.csproj` (exe).

## Project Structure

- `Sandbox/Program.cs` — entry point
- `Sandbox/FizzBuzz.cs` — FizzBuzz demo (loop + LINQ variants)
- `Sandbox/Point.cs` — record type with distance calculation
- No tests, no CI, no special tooling

## C# Configuration

- **Framework:** .NET 10.0
- **ImplicitUsings:** enabled (no need for `using System;`)
- **Nullable:** enabled (strict null checking on)

