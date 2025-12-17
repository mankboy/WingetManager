# WingetManager Documentation

## Overview

WingetManager is a graphical user interface (GUI) application for managing Windows packages through the Windows Package Manager (winget). It provides an easy-to-use interface for viewing installed packages, checking for updates, installing new software, and uninstalling existing applications.

## Table of Contents

- [Requirements](#requirements)
- [Installation](#installation)
- [Running the Application](#running-the-application)
- [User Interface](#user-interface)
  - [Installed Packages Tab](#installed-packages-tab)
  - [Search & Install Tab](#search--install-tab)
  - [Command Log Panel](#command-log-panel)
  - [Resizable Layout](#resizable-layout)
- [Features](#features)
  - [View Installed Packages](#view-installed-packages)
  - [Check for Updates](#check-for-updates)
  - [Update Packages](#update-packages)
  - [Install New Packages](#install-new-packages)
  - [Uninstall Packages](#uninstall-packages)
  - [Filter and Search](#filter-and-search)
  - [Column Sorting](#column-sorting)
- [Troubleshooting](#troubleshooting)
- [Version History](#version-history)

---

## Requirements

- **Operating System**: Windows 10/11
- **Windows Package Manager**: winget must be installed and accessible from the command line
- **PowerShell**: Windows PowerShell 5.1 or later
- **.NET Framework**: Included with Windows

## Installation

1. Download or clone the repository to your local machine
2. No additional installation is required - the application runs directly from the PowerShell script

## Running the Application

### Method 1: Using the Batch File (Recommended)

Double-click `runme.bat` to launch the application with Administrator privileges. This is the recommended method as it ensures all features work correctly.

### Method 2: Manual Launch

Open PowerShell and run:

```powershell
powershell -ExecutionPolicy Bypass -File WingetManager.ps1
```

### Method 3: Administrator Mode

For full functionality (required for some installs/uninstalls):

1. Right-click on PowerShell and select "Run as Administrator"
2. Navigate to the WingetManager directory
3. Run: `.\WingetManager.ps1`

---

## User Interface

### Installed Packages Tab

The main tab displays all packages installed on your system.

| Button | Description |
|--------|-------------|
| **Refresh List** | Reloads the list of installed packages |
| **Check Updates** | Scans for available updates for installed packages |
| **Update** | Updates the selected package (enabled when a package with an update is selected) |
| **Update All** | Updates all packages with available updates |
| **Uninstall** | Removes the selected package from your system |

#### Filter Buttons

| Button | Description |
|--------|-------------|
| **Show All** | Displays all installed packages |
| **Updates Only** | Shows only packages with available updates |
| **No Updates** | Shows only packages that are up to date |

#### Color Coding

| Color | Meaning |
|-------|---------|
| Light Yellow | Package has an available update |
| Light Green | Package is up to date |
| Gray | Package is filtered out by search |

### Search & Install Tab

Search the winget repository and install new packages.

| Control | Description |
|---------|-------------|
| **Search Box** | Enter the name or ID of the package to search for |
| **Search Button** | Executes the search |
| **Install Button** | Installs the selected package from search results |

### Command Log Panel

The bottom panel displays a real-time log of all winget commands being executed, including:

- Command being run
- Full output from winget (automatically cleaned of progress spinners and control characters)
- Timestamps for each operation

This is useful for debugging issues and understanding what operations are being performed.

### Resizable Layout

The application features a flexible, resizable interface:

- **Full Screen Start**: The application launches maximized for optimal viewing
- **Draggable Splitter**: A horizontal splitter bar between the package tabs and the Command Log panel allows you to resize these areas by dragging up or down
- **Default Layout**: The tabs occupy approximately 2/3 of the window height, with the Command Log taking the lower 1/3
- **Auto-sizing Columns**: All columns automatically resize to fill the available width when the window is resized

---

## Features

### View Installed Packages

Click "Refresh List" to load all packages installed on your system. The list shows:

- **Name**: Display name of the package
- **ID**: Unique package identifier
- **Current Version**: Currently installed version
- **Available Version**: Latest available version (after checking updates)
- **Update Status**: Whether an update is available
- **Source**: Package source (typically "winget")

### Check for Updates

1. Click "Refresh List" to load packages
2. Click "Check Updates" to scan for available updates
3. Packages with updates will be highlighted in yellow
4. The "Update All" button becomes active if updates are found

### Update Packages

#### Single Package Update

1. Select a package with an available update (yellow highlight)
2. Click "Update" or double-click the package
3. Confirm the update in the dialog
4. Wait for the update to complete

#### Update All Packages

1. Click "Update All" (only active when updates are available)
2. Confirm the bulk update
3. Wait for all updates to complete

### Install New Packages

1. Switch to the "Search & Install" tab
2. Enter the package name in the search box
3. Click "Search" or press Enter
4. Select the desired package from results
5. Click "Install" or double-click the package
6. Confirm installation

### Uninstall Packages

1. Select the package to remove
2. Click "Uninstall"
3. Confirm the uninstall
4. If standard uninstall fails, you'll be offered a "force uninstall" option

### Filter and Search

Use the filter text box on the Installed Packages tab to filter packages by name or ID. The filter is applied in real-time as you type.

### Column Sorting

Both the Installed Packages and Search & Install tabs support column sorting:

1. **Click any column header** to sort by that column in ascending order
2. **Click the same column again** to toggle to descending order
3. **Sort indicators** (▲ for ascending, ▼ for descending) appear in the column header to show the current sort direction

Sorting features:
- **Smart version sorting**: Version numbers are sorted correctly (e.g., "1.10.0" comes after "1.9.0")
- **Case-insensitive text sorting**: Text columns are sorted alphabetically, ignoring case
- **Persistent sort state**: The sort order is maintained until you click another column

---

## Troubleshooting

### "Not running as Administrator" Warning

Some operations require Administrator privileges. Use `runme.bat` or:

1. Close the application
2. Right-click PowerShell and select "Run as Administrator"
3. Run the script again

### Update/Install/Uninstall Fails

Common causes and solutions:

| Issue | Solution |
|-------|----------|
| Application is running | Close the application before updating/uninstalling |
| Insufficient privileges | Run as Administrator |
| Network issues | Check your internet connection |
| Package conflicts | Check the Command Log for details |
| System package | Some system packages cannot be modified |

### Execution Policy Error

If you see an execution policy error:

```powershell
powershell -ExecutionPolicy Bypass -File WingetManager.ps1
```

Or set the policy permanently:

```powershell
Set-ExecutionPolicy -ExecutionPolicy RemoteSigned -Scope CurrentUser
```

### winget Not Found

Ensure Windows Package Manager is installed:

1. Open Microsoft Store
2. Search for "App Installer"
3. Install or update the App Installer package

---

## Version History

### Version 1.1.0 (2025-12-16)

- Full screen launch with maximized window
- Draggable splitter between tabs and command log panel
- Auto-sizing columns that fill available width
- Click-to-sort column headers with ascending/descending toggle
- Smart version number sorting
- Sort direction indicators (▲/▼) in column headers
- Improved command log output cleaning (removes progress spinners and control characters)
- Enhanced search result parsing with column-position detection

### Version 1.0.0 (2025-12-16)

- Initial release
- Two-tab interface: Installed Packages and Search & Install
- Real-time command log panel
- Package filtering and search
- Update checking and management
- Install and uninstall functionality
- Force uninstall option for stubborn packages
- Auto-refresh and update check on startup
- Administrator mode detection
