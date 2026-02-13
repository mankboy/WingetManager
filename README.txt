================================================================================
                         WingetManager v2.1.0
================================================================================

A Windows GUI application for managing packages via Windows Package Manager
(winget).

Written by Simon Andrews (simon@sacomm.ch)

================================================================================
FEATURES
================================================================================

- View all installed packages with version information
- Check for available updates with visual highlighting
- Update single packages or all packages at once
- Search the winget repository and install new software
- Uninstall packages with force-uninstall fallback
- "Top 100 Apps" tab with curated essential Windows applications
- Multi-language support (English, German, French, Italian)
- Real-time command log showing all winget operations
- Color-coded package status (yellow=update available, green=up to date)
- Column sorting with smart version number handling
- Resizable interface with draggable splitter

================================================================================
REQUIREMENTS
================================================================================

- Windows 10/11
- Windows Package Manager (winget) installed
- Windows PowerShell 5.1 or later
- .NET Framework (included with Windows)

================================================================================
INSTALLATION
================================================================================

1. Download or clone the repository
2. No additional installation required - runs directly from the script

================================================================================
USAGE
================================================================================

Method 1 - Recommended (with Administrator privileges):
    Double-click runme.bat

Method 2 - Manual launch:
    powershell -ExecutionPolicy Bypass -File WingetManager.ps1

Method 3 - Administrator mode:
    1. Right-click PowerShell -> "Run as Administrator"
    2. Navigate to the WingetManager folder
    3. Run: .\WingetManager.ps1

Note: Some install/uninstall operations require Administrator privileges.

================================================================================
FILES
================================================================================

WingetManager.ps1    - Main application script
runme.bat            - Launcher with auto-elevation
documentation_en.md  - Full documentation (English)
documentation_de.md  - Full documentation (German)

================================================================================
VERSION HISTORY
================================================================================

v2.1.0 - Multi-language support, Usage Guide in Help menu
v2.0.0 - Menu bar, improved MSIX handling
v1.4.x - Fixed output parsing, non-blocking install queue
v1.3.0 - Expanded to Top 100 Apps with AI applications
v1.2.0 - Added Top 50 Apps tab
v1.1.0 - Full screen, draggable splitter, column sorting
v1.0.0 - Initial release

See documentation_en.md for complete version history.

================================================================================
LICENSE
================================================================================

Free to use and modify.

================================================================================
