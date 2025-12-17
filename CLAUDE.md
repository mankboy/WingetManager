# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

**Written by Simon Andrews (simon@sacomm.ch)**

## Project Overview

WingetManager v2.1.0 is a single-file PowerShell GUI application that provides a Windows Forms interface for managing packages via Windows Package Manager (winget). It allows users to view installed packages, check for updates, install new packages, and uninstall existing ones.

## Running the Application

```powershell
# Standard launch
powershell -ExecutionPolicy Bypass -File WingetManager.ps1

# Launch with Administrator privileges (recommended)
runme.bat
```

For full functionality (some installs/uninstalls require elevated privileges):
- Use `runme.bat` which auto-elevates and hides the console window
- Or: Right-click PowerShell → "Run as Administrator" → Run the script

## Architecture

The application is contained in a single file (`WingetManager.ps1`) using Windows Forms for the UI. Key structural elements:

- **Three-tab interface**: "Installed Packages", "Search & Install", and "Top 100 Apps" tabs
- **Command log panel**: Bottom terminal-style panel showing real-time winget command output
- **Global state**: Uses `$script:` scoped variables (`$script:allPackages`, `$script:currentFilter`, `$script:searchResults`)
- **Winget output parsing**: Three parser functions handle different winget command outputs (list, upgrade, search) by splitting on `\s{2,}` (2+ whitespace) patterns
- **Auto-initialization**: On form load, automatically calls `Refresh-PackageList` then `Check-Updates`

### Code Structure (WingetManager.ps1)

| Section | Lines | Description |
|---------|-------|-------------|
| Setup & Form creation | 1-44 | Assembly loading, admin check, main form and terminal panel |
| Output cleaning & logging | 45-98 | `Clean-WingetOutput` and `Write-Log` functions |
| Tab 1: Installed Packages UI | 100-206 | ListView, buttons, filter controls |
| Tab 2: Search & Install UI | 209-256 | Search box, install button, results ListView |
| Parser functions | 259-356 | `Parse-WingetOutput`, `Parse-WingetUpgradeOutput`, `Parse-WingetSearchOutput` |
| Core operations | 359-825 | Search, install, refresh, update, uninstall functions |
| Event handlers | 828-899 | Button clicks, selection changes, keyboard events |
| Form assembly & resize | 901-960 | Adding controls to tabs, dynamic resize handling |
| Form display & auto-init | 962-972 | Show form and trigger initial refresh |

### Key Functions

| Function | Lines | Purpose |
|----------|-------|---------|
| `Clean-WingetOutput` | 46-80 | Removes progress spinners, ANSI codes, and control characters from winget output |
| `Write-Log` | 83-98 | Outputs timestamped messages to the command log panel (auto-cleans output) |
| `Parse-WingetOutput` | 259-292 | Parses `winget list` output |
| `Parse-WingetUpgradeOutput` | 295-321 | Parses `winget upgrade` output to extract available versions |
| `Parse-WingetSearchOutput` | 324-356 | Parses `winget search` output |
| `Search-Packages` | 359-410 | Searches winget repository |
| `Install-SelectedPackage` | 413-480 | Installs package from search results |
| `Refresh-PackageList` | 483-507 | Loads all installed packages |
| `Check-Updates` | 510-559 | Checks for available updates and merges with package list |
| `Update-ListView` | 562-591 | Refreshes the UI list based on current filter |
| `Filter-Packages` | 594-618 | Applies text search filter to displayed packages |
| `Update-SelectedPackage` | 621-675 | Updates a single selected package |
| `Update-AllPackages` | 678-722 | Bulk update all packages with available updates |
| `Uninstall-SelectedPackage` | 725-826 | Uninstalls with force-uninstall fallback |

### UI Color Coding

**Installed Packages Tab:**
- **LightYellow**: Package has available update
- **LightGreen**: Package is up to date
- **LightGray/Gray text**: Package filtered out by search

**Top 100 Apps Tab (color by category):**
- **Light Magenta/Pink**: AI applications
- **Light Blue**: Browsers
- **Light Green**: Development tools
- **Light Yellow**: Utilities
- **Light Red**: Security apps
- **Light Purple**: Media players/editors
- **Light Orange**: Communication apps
- **Light Gray**: Office apps
- **Light Teal**: Graphics apps
- **Light Peach**: System tools
- **Light Cream**: File Transfer apps
- **Light Sky Blue**: Gaming platforms
- **Light Brown**: Runtime/Frameworks
- **Gray (dimmed)**: Already installed apps

### Package Data Structure

Each package is a PSCustomObject with properties: `Name`, `ID`, `CurrentVersion`, `AvailableVersion`, `UpdateStatus`, `Source`, `HasUpdate`

### Event Handler Pattern

All UI interactions use the `Add_Click`, `Add_TextChanged`, `Add_SelectedIndexChanged`, `Add_DoubleClick`, and `Add_KeyDown` patterns. Event handlers are registered at lines 783-854 and connect UI controls to their respective functions.

## Dependencies

- Windows PowerShell (not PowerShell Core)
- Windows Package Manager (winget) must be installed and accessible
- .NET Framework assemblies: `System.Windows.Forms`, `System.Drawing`

## PSScriptAnalyzer Warnings

The codebase uses non-approved PowerShell verbs (e.g., `Parse-`, `Refresh-`, `Check-`, `Filter-`) which trigger PSScriptAnalyzer warnings. These are intentional design choices for internal functions and can be ignored.
