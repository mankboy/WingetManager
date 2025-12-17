# Enhanced Winget GUI Manager with Update Support and Search & Install
# Save as WingetManager.ps1 and run with: powershell -ExecutionPolicy Bypass -File WingetManager.ps1
# Or use runme.bat to launch with Administrator privileges

$script:Version = "1.1.0"
$script:VersionDate = "2025-12-16"

Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing

# Check if running as Administrator
$isAdmin = ([Security.Principal.WindowsPrincipal] [Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole] "Administrator")

# Create the main form
$form = New-Object System.Windows.Forms.Form
$form.Text = if ($isAdmin) { "Winget Package Manager v$($script:Version) (Administrator)" } else { "Winget Package Manager v$($script:Version)" }
$form.Size = New-Object System.Drawing.Size(1100, 900)
$form.StartPosition = "CenterScreen"
$form.MinimumSize = New-Object System.Drawing.Size(1000, 600)
$form.WindowState = [System.Windows.Forms.FormWindowState]::Maximized

# Create SplitContainer for draggable divider between tabs and console
$splitContainer = New-Object System.Windows.Forms.SplitContainer
$splitContainer.Dock = [System.Windows.Forms.DockStyle]::Fill
$splitContainer.Orientation = [System.Windows.Forms.Orientation]::Horizontal
$splitContainer.BorderStyle = [System.Windows.Forms.BorderStyle]::None
$splitContainer.SplitterWidth = 8
$splitContainer.BackColor = [System.Drawing.Color]::FromArgb(200, 200, 200)
# Panel1 (top) = tabs, Panel2 (bottom) = console
# SplitterDistance will be set after form is shown to use 2/3 for tabs

# Create TabControl
$tabControl = New-Object System.Windows.Forms.TabControl
$tabControl.Dock = [System.Windows.Forms.DockStyle]::Fill

# Create panel for terminal/log with label
$terminalPanel = New-Object System.Windows.Forms.Panel
$terminalPanel.Dock = [System.Windows.Forms.DockStyle]::Fill

$terminalLabel = New-Object System.Windows.Forms.Label
$terminalLabel.Location = New-Object System.Drawing.Point(5, 5)
$terminalLabel.Size = New-Object System.Drawing.Size(100, 20)
$terminalLabel.Text = "Command Log:"
$terminalLabel.Anchor = [System.Windows.Forms.AnchorStyles]::Top -bor [System.Windows.Forms.AnchorStyles]::Left

$terminalBox = New-Object System.Windows.Forms.TextBox
$terminalBox.Location = New-Object System.Drawing.Point(5, 25)
$terminalBox.Multiline = $true
$terminalBox.ScrollBars = "Vertical"
$terminalBox.ReadOnly = $true
$terminalBox.BackColor = [System.Drawing.Color]::Black
$terminalBox.ForeColor = [System.Drawing.Color]::LightGreen
$terminalBox.Font = New-Object System.Drawing.Font("Consolas", 9)
$terminalBox.Anchor = [System.Windows.Forms.AnchorStyles]::Top -bor [System.Windows.Forms.AnchorStyles]::Bottom -bor [System.Windows.Forms.AnchorStyles]::Left -bor [System.Windows.Forms.AnchorStyles]::Right

# Add controls to terminal panel
$terminalPanel.Controls.Add($terminalBox)
$terminalPanel.Controls.Add($terminalLabel)

# Handle terminal panel resize to adjust textbox
$terminalPanel.Add_Resize({
    $terminalBox.Size = New-Object System.Drawing.Size(($terminalPanel.ClientSize.Width - 10), ($terminalPanel.ClientSize.Height - 30))
})

# Function to clean winget output (remove progress spinners and control characters)
function Clean-WingetOutput {
    param([string]$output)

    # Remove ANSI escape sequences
    $cleaned = $output -replace '\x1b\[[0-9;]*[a-zA-Z]', ''

    # Remove backspace characters and what they're erasing
    $cleaned = $cleaned -replace '.\x08', ''

    # Remove carriage returns that cause overwriting (progress indicators)
    # Split by CR, keep only the last segment of each line
    $lines = $cleaned -split "`n"
    $cleanedLines = @()

    foreach ($line in $lines) {
        if ($line -match "`r") {
            # Take only the last segment after CR (the final state of the line)
            $segments = $line -split "`r"
            $finalSegment = $segments[-1]
            if ($finalSegment.Trim() -ne "") {
                $cleanedLines += $finalSegment
            }
        } else {
            if ($line.Trim() -ne "") {
                $cleanedLines += $line
            }
        }
    }

    # Remove only lines that are purely progress indicators (be less aggressive)
    $cleanedLines = $cleanedLines | Where-Object {
        $trimmed = $_.Trim()
        # Skip empty lines
        if ($trimmed -eq "") { return $false }
        # Skip lines that are just single spinner characters
        if ($trimmed -match '^[\-\\|/]$') { return $false }
        # Skip lines that are ONLY progress bar characters (very short lines)
        if ($trimmed.Length -lt 5 -and $trimmed -match '^[\s\-\\|/\[\]=#]+$') { return $false }
        # Skip lines with very high percentage of non-ASCII (likely Unicode progress bars)
        $nonAsciiCount = ([regex]::Matches($trimmed, '[^\x00-\x7F]')).Count
        if ($trimmed.Length -gt 0 -and $nonAsciiCount -gt ($trimmed.Length * 0.7)) { return $false }
        return $true
    }

    return ($cleanedLines -join "`r`n")
}

# Function to log to terminal
function Write-Log {
    param([string]$message, [switch]$NoClean)
    $timestamp = Get-Date -Format "HH:mm:ss"

    # Clean the message unless NoClean is specified
    if (-not $NoClean) {
        $message = Clean-WingetOutput $message
    }

    if ($message.Trim() -ne "") {
        $terminalBox.AppendText("[$timestamp] $message`r`n")
        $terminalBox.SelectionStart = $terminalBox.TextLength
        $terminalBox.ScrollToCaret()
        $form.Refresh()
    }
}

# Function to log informational messages
function Write-Info {
    param([string]$message)
    $timestamp = Get-Date -Format "HH:mm:ss"
    $terminalBox.AppendText("[$timestamp] INFO: $message`r`n")
    $terminalBox.SelectionStart = $terminalBox.TextLength
    $terminalBox.ScrollToCaret()
    $form.Refresh()
}

# Tab 1: Installed Packages
$tabInstalled = New-Object System.Windows.Forms.TabPage
$tabInstalled.Text = "Installed Packages"
$tabInstalled.UseVisualStyleBackColor = $true

# Tab 2: Search & Install
$tabSearch = New-Object System.Windows.Forms.TabPage
$tabSearch.Text = "Search & Install"
$tabSearch.UseVisualStyleBackColor = $true

# Create a list view for installed packages
$listView = New-Object System.Windows.Forms.ListView
$listView.Location = New-Object System.Drawing.Point(10, 70)
$listView.Size = New-Object System.Drawing.Size(1030, 440)
$listView.View = [System.Windows.Forms.View]::Details
$listView.FullRowSelect = $true
$listView.GridLines = $true
$listView.MultiSelect = $false
$listView.Anchor = [System.Windows.Forms.AnchorStyles]::Top -bor [System.Windows.Forms.AnchorStyles]::Bottom -bor [System.Windows.Forms.AnchorStyles]::Left -bor [System.Windows.Forms.AnchorStyles]::Right

# Add columns for installed packages
$listView.Columns.Add("Name", 250) | Out-Null
$listView.Columns.Add("ID", 220) | Out-Null
$listView.Columns.Add("Current Version", 120) | Out-Null
$listView.Columns.Add("Available Version", 120) | Out-Null
$listView.Columns.Add("Update Status", 100) | Out-Null
$listView.Columns.Add("Source", 80) | Out-Null

# Create buttons for Installed Packages tab - Row 1
$refreshButton = New-Object System.Windows.Forms.Button
$refreshButton.Location = New-Object System.Drawing.Point(10, 10)
$refreshButton.Size = New-Object System.Drawing.Size(100, 30)
$refreshButton.Text = "Refresh List"
$refreshButton.UseVisualStyleBackColor = $true

$checkUpdatesButton = New-Object System.Windows.Forms.Button
$checkUpdatesButton.Location = New-Object System.Drawing.Point(120, 10)
$checkUpdatesButton.Size = New-Object System.Drawing.Size(120, 30)
$checkUpdatesButton.Text = "Check Updates"
$checkUpdatesButton.UseVisualStyleBackColor = $true

$updateButton = New-Object System.Windows.Forms.Button
$updateButton.Location = New-Object System.Drawing.Point(250, 10)
$updateButton.Size = New-Object System.Drawing.Size(100, 30)
$updateButton.Text = "Update"
$updateButton.UseVisualStyleBackColor = $true
$updateButton.Enabled = $false
$updateButton.BackColor = [System.Drawing.Color]::LightGreen

$updateAllButton = New-Object System.Windows.Forms.Button
$updateAllButton.Location = New-Object System.Drawing.Point(360, 10)
$updateAllButton.Size = New-Object System.Drawing.Size(100, 30)
$updateAllButton.Text = "Update All"
$updateAllButton.UseVisualStyleBackColor = $true
$updateAllButton.Enabled = $false
$updateAllButton.BackColor = [System.Drawing.Color]::LightBlue

$uninstallButton = New-Object System.Windows.Forms.Button
$uninstallButton.Location = New-Object System.Drawing.Point(470, 10)
$uninstallButton.Size = New-Object System.Drawing.Size(100, 30)
$uninstallButton.Text = "Uninstall"
$uninstallButton.UseVisualStyleBackColor = $true
$uninstallButton.Enabled = $false
$uninstallButton.BackColor = [System.Drawing.Color]::LightCoral

# Create search controls for Installed Packages tab
$searchLabel = New-Object System.Windows.Forms.Label
$searchLabel.Location = New-Object System.Drawing.Point(690, 15)
$searchLabel.Size = New-Object System.Drawing.Size(50, 20)
$searchLabel.Text = "Filter:"

$searchBox = New-Object System.Windows.Forms.TextBox
$searchBox.Location = New-Object System.Drawing.Point(740, 12)
$searchBox.Size = New-Object System.Drawing.Size(200, 25)

# Create filter buttons - Row 2
$showAllButton = New-Object System.Windows.Forms.Button
$showAllButton.Location = New-Object System.Drawing.Point(10, 45)
$showAllButton.Size = New-Object System.Drawing.Size(80, 25)
$showAllButton.Text = "Show All"
$showAllButton.UseVisualStyleBackColor = $true

$showUpdatesButton = New-Object System.Windows.Forms.Button
$showUpdatesButton.Location = New-Object System.Drawing.Point(100, 45)
$showUpdatesButton.Size = New-Object System.Drawing.Size(100, 25)
$showUpdatesButton.Text = "Updates Only"
$showUpdatesButton.UseVisualStyleBackColor = $true

$showInstalledButton = New-Object System.Windows.Forms.Button
$showInstalledButton.Location = New-Object System.Drawing.Point(210, 45)
$showInstalledButton.Size = New-Object System.Drawing.Size(100, 25)
$showInstalledButton.Text = "No Updates"
$showInstalledButton.UseVisualStyleBackColor = $true

# Create progress bar (shared)
$progressBar = New-Object System.Windows.Forms.ProgressBar
$progressBar.Location = New-Object System.Drawing.Point(10, 520)
$progressBar.Size = New-Object System.Drawing.Size(1030, 20)
$progressBar.Style = "Continuous"
$progressBar.Anchor = [System.Windows.Forms.AnchorStyles]::Bottom -bor [System.Windows.Forms.AnchorStyles]::Left -bor [System.Windows.Forms.AnchorStyles]::Right

# Create status label (shared)
$statusLabel = New-Object System.Windows.Forms.Label
$statusLabel.Location = New-Object System.Drawing.Point(10, 545)
$statusLabel.Size = New-Object System.Drawing.Size(1030, 50)
$statusLabel.Anchor = [System.Windows.Forms.AnchorStyles]::Bottom -bor [System.Windows.Forms.AnchorStyles]::Left -bor [System.Windows.Forms.AnchorStyles]::Right
$adminStatus = if ($isAdmin) { "Running as Administrator [OK]" } else { "[WARNING] Not running as Administrator - some uninstalls may fail" }
$statusLabel.Text = "$adminStatus`nReady. Click 'Refresh List' to load packages, then 'Check Updates' to see available updates."

# ===== SEARCH & INSTALL TAB CONTROLS =====

# Search box and button
$searchInstallLabel = New-Object System.Windows.Forms.Label
$searchInstallLabel.Location = New-Object System.Drawing.Point(10, 15)
$searchInstallLabel.Size = New-Object System.Drawing.Size(80, 20)
$searchInstallLabel.Text = "Search for:"

$searchInstallBox = New-Object System.Windows.Forms.TextBox
$searchInstallBox.Location = New-Object System.Drawing.Point(90, 12)
$searchInstallBox.Size = New-Object System.Drawing.Size(300, 25)

$searchButton = New-Object System.Windows.Forms.Button
$searchButton.Location = New-Object System.Drawing.Point(400, 10)
$searchButton.Size = New-Object System.Drawing.Size(100, 30)
$searchButton.Text = "Search"
$searchButton.UseVisualStyleBackColor = $true
$searchButton.BackColor = [System.Drawing.Color]::LightBlue

$installButton = New-Object System.Windows.Forms.Button
$installButton.Location = New-Object System.Drawing.Point(510, 10)
$installButton.Size = New-Object System.Drawing.Size(100, 30)
$installButton.Text = "Install"
$installButton.UseVisualStyleBackColor = $true
$installButton.Enabled = $false
$installButton.BackColor = [System.Drawing.Color]::LightGreen

# List view for search results
$searchListView = New-Object System.Windows.Forms.ListView
$searchListView.Location = New-Object System.Drawing.Point(10, 50)
$searchListView.Size = New-Object System.Drawing.Size(1030, 460)
$searchListView.View = [System.Windows.Forms.View]::Details
$searchListView.FullRowSelect = $true
$searchListView.GridLines = $true
$searchListView.MultiSelect = $false
$searchListView.Anchor = [System.Windows.Forms.AnchorStyles]::Top -bor [System.Windows.Forms.AnchorStyles]::Bottom -bor [System.Windows.Forms.AnchorStyles]::Left -bor [System.Windows.Forms.AnchorStyles]::Right

# Add columns for search results
$searchListView.Columns.Add("Name", 300) | Out-Null
$searchListView.Columns.Add("ID", 250) | Out-Null
$searchListView.Columns.Add("Version", 120) | Out-Null
$searchListView.Columns.Add("Publisher", 200) | Out-Null
$searchListView.Columns.Add("Source", 80) | Out-Null

# Global variables
$script:allPackages = @()
$script:currentFilter = "all"
$script:searchResults = @()

# Sorting state for ListViews
$script:installedSortColumn = -1
$script:installedSortAscending = $true
$script:searchSortColumn = -1
$script:searchSortAscending = $true

# Function to compare ListView items for sorting
function Compare-ListViewItems {
    param(
        [System.Windows.Forms.ListViewItem]$item1,
        [System.Windows.Forms.ListViewItem]$item2,
        [int]$column,
        [bool]$ascending
    )

    $text1 = if ($column -eq 0) { $item1.Text } else { $item1.SubItems[$column].Text }
    $text2 = if ($column -eq 0) { $item2.Text } else { $item2.SubItems[$column].Text }

    # Try numeric comparison for version columns
    $num1 = $null
    $num2 = $null
    $isNumeric = [double]::TryParse($text1 -replace '[^\d.]', '', [ref]$num1) -and [double]::TryParse($text2 -replace '[^\d.]', '', [ref]$num2)

    if ($isNumeric) {
        $result = $num1.CompareTo($num2)
    } else {
        $result = [string]::Compare($text1, $text2, $true)
    }

    if (-not $ascending) { $result = -$result }
    return $result
}

# Function to sort a ListView by column
function Sort-ListView {
    param(
        [System.Windows.Forms.ListView]$lv,
        [int]$column,
        [ref]$sortColumn,
        [ref]$sortAscending
    )

    # Toggle sort direction if same column, otherwise default to ascending
    if ($sortColumn.Value -eq $column) {
        $sortAscending.Value = -not $sortAscending.Value
    } else {
        $sortColumn.Value = $column
        $sortAscending.Value = $true
    }

    $ascending = $sortAscending.Value

    # Get all items
    $items = @($lv.Items | ForEach-Object { $_ })

    # Sort items
    $sorted = $items | Sort-Object -Property @{
        Expression = {
            $text = if ($column -eq 0) { $_.Text } else { $_.SubItems[$column].Text }
            # For version-like columns, try to extract numeric parts for better sorting
            if ($text -match '^[\d.]+') {
                # Pad version numbers for proper sorting (e.g., "1.2.3" -> "00001.00002.00003")
                $parts = $text -split '\.'
                $padded = ($parts | ForEach-Object {
                    $num = 0
                    if ([int]::TryParse($_, [ref]$num)) { $num.ToString("D5") } else { $_ }
                }) -join '.'
                $padded
            } else {
                $text
            }
        }
        Ascending = $ascending
    }

    # Rebuild ListView
    $lv.BeginUpdate()
    $lv.Items.Clear()
    foreach ($item in $sorted) {
        $lv.Items.Add($item) | Out-Null
    }
    $lv.EndUpdate()

    # Update column header to show sort direction
    for ($i = 0; $i -lt $lv.Columns.Count; $i++) {
        $header = $lv.Columns[$i].Text -replace ' [▲▼]$', ''
        if ($i -eq $column) {
            $arrow = if ($ascending) { ' ▲' } else { ' ▼' }
            $lv.Columns[$i].Text = $header + $arrow
        } else {
            $lv.Columns[$i].Text = $header
        }
    }
}

# Add column click handlers for sorting
$listView.Add_ColumnClick({
    param($sender, $e)
    Sort-ListView -lv $listView -column $e.Column -sortColumn ([ref]$script:installedSortColumn) -sortAscending ([ref]$script:installedSortAscending)
})

$searchListView.Add_ColumnClick({
    param($sender, $e)
    Sort-ListView -lv $searchListView -column $e.Column -sortColumn ([ref]$script:searchSortColumn) -sortAscending ([ref]$script:searchSortAscending)
})

# Function to parse winget list output
function Parse-WingetOutput {
    param([string]$output)
    
    $lines = $output -split "`n" | Where-Object { $_.Trim() -ne "" }
    $packages = @()
    
    $dataStarted = $false
    
    foreach ($line in $lines) {
        if ($line -match "^Name\s+Id\s+Version") {
            $dataStarted = $true
            continue
        }
        
        if ($dataStarted -and $line.Trim() -ne "" -and $line -notmatch "^-+") {
            $parts = $line -split '\s{2,}' | Where-Object { $_.Trim() -ne "" }
            
            if ($parts.Count -ge 3) {
                $package = [PSCustomObject]@{
                    Name = $parts[0].Trim()
                    ID = $parts[1].Trim()
                    CurrentVersion = $parts[2].Trim()
                    AvailableVersion = ""
                    UpdateStatus = "Unknown"
                    Source = if ($parts.Count -gt 3) { $parts[3].Trim() } else { "winget" }
                    HasUpdate = $false
                }
                $packages += $package
            }
        }
    }
    
    return $packages
}

# Function to parse winget upgrade output
function Parse-WingetUpgradeOutput {
    param([string]$output)
    
    $lines = $output -split "`n" | Where-Object { $_.Trim() -ne "" }
    $upgrades = @{}
    
    $dataStarted = $false
    
    foreach ($line in $lines) {
        if ($line -match "^Name\s+Id\s+Version\s+Available") {
            $dataStarted = $true
            continue
        }
        
        if ($dataStarted -and $line.Trim() -ne "" -and $line -notmatch "^-+") {
            $parts = $line -split '\s{2,}' | Where-Object { $_.Trim() -ne "" }
            
            if ($parts.Count -ge 4) {
                $id = $parts[1].Trim()
                $availableVersion = $parts[3].Trim()
                $upgrades[$id] = $availableVersion
            }
        }
    }
    
    return $upgrades
}

# Function to parse winget search output
function Parse-WingetSearchOutput {
    param([string]$output)

    # Clean the output first to remove progress characters
    $output = Clean-WingetOutput $output

    $lines = $output -split "`n" | Where-Object { $_.Trim() -ne "" }
    $packages = @()

    $dataStarted = $false
    $headerPositions = @{}

    foreach ($line in $lines) {
        # Match header line - winget may include optional "Match" column
        # Format: Name  Id  Version  [Match]  Source
        if ($line -match "^Name\s+Id\s+Version") {
            $dataStarted = $true

            # Find column positions from header for more accurate parsing
            $headerPositions['Name'] = 0
            $headerPositions['Id'] = $line.IndexOf('Id')
            $headerPositions['Version'] = $line.IndexOf('Version')
            if ($line -match "Match") {
                $headerPositions['Match'] = $line.IndexOf('Match')
            }
            $headerPositions['Source'] = $line.IndexOf('Source')
            continue
        }

        # Skip separator line
        if ($line -match "^-+") {
            continue
        }

        if ($dataStarted -and $line.Trim() -ne "") {
            # Use column positions if available, otherwise fall back to split
            if ($headerPositions['Source'] -gt 0 -and $line.Length -ge $headerPositions['Source']) {
                $name = $line.Substring(0, [Math]::Min($headerPositions['Id'], $line.Length)).Trim()
                $id = ""
                $version = ""
                $source = ""

                if ($line.Length -gt $headerPositions['Id']) {
                    $idEnd = if ($headerPositions['Version'] -gt 0) { $headerPositions['Version'] } else { $line.Length }
                    $id = $line.Substring($headerPositions['Id'], [Math]::Min($idEnd - $headerPositions['Id'], $line.Length - $headerPositions['Id'])).Trim()
                }

                if ($line.Length -gt $headerPositions['Version']) {
                    $versionEnd = if ($headerPositions.ContainsKey('Match')) { $headerPositions['Match'] } elseif ($headerPositions['Source'] -gt 0) { $headerPositions['Source'] } else { $line.Length }
                    $version = $line.Substring($headerPositions['Version'], [Math]::Min($versionEnd - $headerPositions['Version'], $line.Length - $headerPositions['Version'])).Trim()
                }

                if ($line.Length -gt $headerPositions['Source']) {
                    $source = $line.Substring($headerPositions['Source']).Trim()
                }

                if ($name -ne "" -and $id -ne "") {
                    $package = [PSCustomObject]@{
                        Name = $name
                        ID = $id
                        Version = $version
                        Publisher = ""
                        Source = if ($source -ne "") { $source } else { "winget" }
                    }
                    $packages += $package
                }
            } else {
                # Fallback: split on 2+ whitespace
                $parts = $line -split '\s{2,}' | Where-Object { $_.Trim() -ne "" }

                if ($parts.Count -ge 3) {
                    $package = [PSCustomObject]@{
                        Name = $parts[0].Trim()
                        ID = $parts[1].Trim()
                        Version = $parts[2].Trim()
                        Publisher = ""
                        Source = if ($parts.Count -gt 3) { $parts[-1].Trim() } else { "winget" }
                    }
                    $packages += $package
                }
            }
        }
    }

    return $packages
}

# Function to search for packages
function Search-Packages {
    $searchTerm = $searchInstallBox.Text.Trim()
    
    if ([string]::IsNullOrWhiteSpace($searchTerm)) {
        [System.Windows.Forms.MessageBox]::Show("Please enter a search term.", "No Search Term", "OK", "Warning")
        return
    }
    
    $statusLabel.Text = "Searching for '$searchTerm'... Please wait."
    $progressBar.Value = 10
    $form.Refresh()

    try {
        Write-Info "Starting search for '$searchTerm'..."
        Write-Log "Executing: winget search $searchTerm --accept-source-agreements" -NoClean
        $output = & winget search $searchTerm --accept-source-agreements 2>&1 | Out-String
        Write-Log $output
        Write-Info "Search command completed."
        $progressBar.Value = 70

        if ($LASTEXITCODE -eq 0) {
            $script:searchResults = Parse-WingetSearchOutput $output
            $progressBar.Value = 90
            
            # Update search results list view
            $searchListView.Items.Clear()
            
            foreach ($package in $script:searchResults) {
                $item = New-Object System.Windows.Forms.ListViewItem($package.Name)
                $item.SubItems.Add($package.ID) | Out-Null
                $item.SubItems.Add($package.Version) | Out-Null
                $item.SubItems.Add($package.Publisher) | Out-Null
                $item.SubItems.Add($package.Source) | Out-Null
                $item.Tag = $package
                
                $searchListView.Items.Add($item) | Out-Null
            }
            
            $progressBar.Value = 100
            $statusLabel.Text = "Found $($script:searchResults.Count) package(s) matching '$searchTerm'."
        } else {
            $progressBar.Value = 0
            $statusLabel.Text = "Search failed or no results found."
            $searchListView.Items.Clear()
            $script:searchResults = @()
        }
    }
    catch {
        $progressBar.Value = 0
        $statusLabel.Text = "Error during search: $($_.Exception.Message)"
        $searchListView.Items.Clear()
        $script:searchResults = @()
    }
}

# Function to install selected package
function Install-SelectedPackage {
    if ($searchListView.SelectedItems.Count -eq 0) {
        [System.Windows.Forms.MessageBox]::Show("Please select a package to install.", "No Selection", "OK", "Warning")
        return
    }
    
    $selectedItem = $searchListView.SelectedItems[0]
    $package = $selectedItem.Tag
    
    $result = [System.Windows.Forms.MessageBox]::Show(
        "Install '$($package.Name)' (Version: $($package.Version))?`n`nID: $($package.ID)`nPublisher: $($package.Publisher)",
        "Confirm Installation",
        "YesNo",
        "Question"
    )
    
    if ($result -eq "Yes") {
        $statusLabel.Text = "Installing $($package.Name)... Please wait."
        $progressBar.Value = 0
        $form.Refresh()

        try {
            Write-Info "Starting installation of '$($package.Name)' (ID: $($package.ID), Version: $($package.Version))..."
            Write-Log "Executing: winget install $($package.ID) --accept-source-agreements --accept-package-agreements --silent" -NoClean
            $output = & winget install $package.ID --accept-source-agreements --accept-package-agreements --silent 2>&1 | Out-String
            Write-Log $output

            if ($LASTEXITCODE -eq 0) {
                $progressBar.Value = 100
                $statusLabel.Text = "Successfully installed $($package.Name)."
                Write-Info "SUCCESS: '$($package.Name)' installed successfully."
                [System.Windows.Forms.MessageBox]::Show(
                    "Successfully installed '$($package.Name)' (Version: $($package.Version)).`n`nYou can now switch to the 'Installed Packages' tab to see it in your list.",
                    "Installation Complete",
                    "OK",
                    "Information"
                )
            } else {
                $progressBar.Value = 0
                $statusLabel.Text = "Failed to install $($package.Name)."
                
                # Check if it's already installed
                if ($output -match "already installed" -or $output -match "Installed") {
                    [System.Windows.Forms.MessageBox]::Show(
                        "Package '$($package.Name)' is already installed.`n`nSwitch to the 'Installed Packages' tab to see it.",
                        "Already Installed",
                        "OK",
                        "Information"
                    )
                } else {
                    [System.Windows.Forms.MessageBox]::Show(
                        "Installation failed. This may be due to:`n" +
                        "- Administrator privileges required`n" +
                        "- Package conflicts`n" +
                        "- Network issues`n`n" +
                        "Try running as Administrator or check the package requirements.",
                        "Installation Failed",
                        "OK",
                        "Error"
                    )
                }
            }
        }
        catch {
            $progressBar.Value = 0
            $statusLabel.Text = "Error during installation: $($_.Exception.Message)"
            [System.Windows.Forms.MessageBox]::Show("Error: $($_.Exception.Message)", "Installation Error", "OK", "Error")
        }
    }
}

# Function to refresh package list
function Refresh-PackageList {
    $statusLabel.Text = "Loading packages... Please wait."
    $progressBar.Value = 20
    $form.Refresh()

    try {
        Write-Info "Retrieving list of installed packages..."
        Write-Log "Executing: winget list --accept-source-agreements" -NoClean
        $output = & winget list --accept-source-agreements 2>&1 | Out-String
        Write-Log $output

        if ($LASTEXITCODE -eq 0) {
            $script:allPackages = Parse-WingetOutput $output
            $progressBar.Value = 100
            Update-ListView
            Write-Info "Found $($script:allPackages.Count) installed packages."
            $statusLabel.Text = "Loaded $($script:allPackages.Count) packages. Click 'Check Updates' to see available updates."
        } else {
            $progressBar.Value = 0
            Write-Info "ERROR: Failed to retrieve package list. Exit code: $LASTEXITCODE"
            $statusLabel.Text = "Error loading packages. Make sure winget is installed and accessible."
        }
    }
    catch {
        $progressBar.Value = 0
        Write-Info "ERROR: $($_.Exception.Message)"
        $statusLabel.Text = "Error: $($_.Exception.Message)"
    }
}

# Function to check for updates
function Check-Updates {
    if ($script:allPackages.Count -eq 0) {
        [System.Windows.Forms.MessageBox]::Show("Please refresh the package list first.", "No Packages", "OK", "Warning")
        return
    }

    $statusLabel.Text = "Checking for updates... This may take a moment."
    $progressBar.Value = 10
    $form.Refresh()

    try {
        Write-Info "Checking for available updates..."
        Write-Log "Executing: winget upgrade --accept-source-agreements" -NoClean
        $output = & winget upgrade --accept-source-agreements 2>&1 | Out-String
        Write-Log $output
        $progressBar.Value = 70

        if ($LASTEXITCODE -eq 0) {
            $upgrades = Parse-WingetUpgradeOutput $output
            Write-Info "Found $($upgrades.Count) package(s) with available updates."
            $progressBar.Value = 90

            # Update package objects with available versions
            $updatesCount = 0
            foreach ($package in $script:allPackages) {
                if ($upgrades.ContainsKey($package.ID)) {
                    $package.AvailableVersion = $upgrades[$package.ID]
                    $package.UpdateStatus = "Available"
                    $package.HasUpdate = $true
                    $updatesCount++
                } else {
                    $package.AvailableVersion = $package.CurrentVersion
                    $package.UpdateStatus = "Up to date"
                    $package.HasUpdate = $false
                }
            }
            
            $progressBar.Value = 100
            Update-ListView
            
            $updateAllButton.Enabled = $updatesCount -gt 0
            $statusLabel.Text = "Update check complete. Found $updatesCount package(s) with available updates."
        } else {
            $progressBar.Value = 0
            $statusLabel.Text = "Error checking for updates."
        }
    }
    catch {
        $progressBar.Value = 0
        $statusLabel.Text = "Error checking updates: $($_.Exception.Message)"
    }
}

# Function to update ListView based on current filter
function Update-ListView {
    $listView.Items.Clear()
    
    $filteredPackages = switch ($script:currentFilter) {
        "updates" { $script:allPackages | Where-Object { $_.HasUpdate } }
        "no-updates" { $script:allPackages | Where-Object { -not $_.HasUpdate -and $_.UpdateStatus -ne "Unknown" } }
        default { $script:allPackages }
    }
    
    foreach ($package in $filteredPackages) {
        $item = New-Object System.Windows.Forms.ListViewItem($package.Name)
        $item.SubItems.Add($package.ID) | Out-Null
        $item.SubItems.Add($package.CurrentVersion) | Out-Null
        $item.SubItems.Add($package.AvailableVersion) | Out-Null
        $item.SubItems.Add($package.UpdateStatus) | Out-Null
        $item.SubItems.Add($package.Source) | Out-Null
        $item.Tag = $package
        
        # Color coding
        if ($package.HasUpdate) {
            $item.BackColor = [System.Drawing.Color]::LightYellow
        } elseif ($package.UpdateStatus -eq "Up to date") {
            $item.BackColor = [System.Drawing.Color]::LightGreen
        }
        
        $listView.Items.Add($item) | Out-Null
    }
    
    Filter-Packages
}

# Function to filter packages based on search
function Filter-Packages {
    $searchTerm = $searchBox.Text.ToLower()
    
    foreach ($item in $listView.Items) {
        $package = $item.Tag
        $visible = $searchTerm -eq "" -or 
                  $package.Name.ToLower().Contains($searchTerm) -or 
                  $package.ID.ToLower().Contains($searchTerm)
        
        if (-not $visible) {
            $item.BackColor = [System.Drawing.Color]::LightGray
            $item.ForeColor = [System.Drawing.Color]::Gray
        } else {
            $item.ForeColor = [System.Drawing.Color]::Black
            # Restore original background color
            if ($package.HasUpdate) {
                $item.BackColor = [System.Drawing.Color]::LightYellow
            } elseif ($package.UpdateStatus -eq "Up to date") {
                $item.BackColor = [System.Drawing.Color]::LightGreen
            } else {
                $item.BackColor = [System.Drawing.Color]::White
            }
        }
    }
}

# Function to update selected package
function Update-SelectedPackage {
    if ($listView.SelectedItems.Count -eq 0) {
        [System.Windows.Forms.MessageBox]::Show("Please select a package to update.", "No Selection", "OK", "Warning")
        return
    }
    
    $selectedItem = $listView.SelectedItems[0]
    $package = $selectedItem.Tag
    
    if (-not $package.HasUpdate) {
        [System.Windows.Forms.MessageBox]::Show("The selected package is already up to date.", "No Update Available", "OK", "Information")
        return
    }
    
    $result = [System.Windows.Forms.MessageBox]::Show(
        "Update '$($package.Name)' from version $($package.CurrentVersion) to $($package.AvailableVersion)?",
        "Confirm Update",
        "YesNo",
        "Question"
    )
    
    if ($result -eq "Yes") {
        Write-Info "Starting update for '$($package.Name)' (ID: $($package.ID))"
        Write-Info "Upgrading from version $($package.CurrentVersion) to $($package.AvailableVersion)"
        $statusLabel.Text = "Updating $($package.Name)... Please wait."
        $progressBar.Value = 0
        $form.Refresh()

        try {
            Write-Log "Executing: winget upgrade $($package.ID) --accept-source-agreements --accept-package-agreements" -NoClean
            $output = & winget upgrade $package.ID --accept-source-agreements --accept-package-agreements 2>&1 | Out-String
            Write-Log $output

            if ($LASTEXITCODE -eq 0) {
                $package.CurrentVersion = $package.AvailableVersion
                $package.UpdateStatus = "Up to date"
                $package.HasUpdate = $false

                $selectedItem.SubItems[2].Text = $package.CurrentVersion
                $selectedItem.SubItems[4].Text = $package.UpdateStatus
                $selectedItem.BackColor = [System.Drawing.Color]::LightGreen

                $progressBar.Value = 100
                $statusLabel.Text = "Successfully updated $($package.Name) to version $($package.CurrentVersion)."
                Write-Info "SUCCESS: Updated '$($package.Name)' to version $($package.CurrentVersion)"
            } else {
                $progressBar.Value = 0
                $statusLabel.Text = "Failed to update $($package.Name)."
                Write-Info "FAILED: Update failed for '$($package.Name)' (exit code: $LASTEXITCODE)"
                [System.Windows.Forms.MessageBox]::Show("Update failed. Check if the package requires administrator privileges or if it's currently in use.", "Update Failed", "OK", "Error")
            }
        }
        catch {
            $progressBar.Value = 0
            $statusLabel.Text = "Error during update: $($_.Exception.Message)"
            Write-Info "ERROR: Update failed for '$($package.Name)' - $($_.Exception.Message)"
            [System.Windows.Forms.MessageBox]::Show("Error: $($_.Exception.Message)", "Update Error", "OK", "Error")
        }
    }
}

# Function to update all packages
function Update-AllPackages {
    $packagesWithUpdates = $script:allPackages | Where-Object { $_.HasUpdate }
    
    if ($packagesWithUpdates.Count -eq 0) {
        [System.Windows.Forms.MessageBox]::Show("No packages have available updates.", "No Updates", "OK", "Information")
        return
    }
    
    $result = [System.Windows.Forms.MessageBox]::Show(
        "Update all $($packagesWithUpdates.Count) package(s) with available updates?",
        "Confirm Update All",
        "YesNo",
        "Question"
    )
    
    if ($result -eq "Yes") {
        Write-Info "Starting bulk update for $($packagesWithUpdates.Count) package(s)"
        foreach ($pkg in $packagesWithUpdates) {
            Write-Info "  - $($pkg.Name) ($($pkg.CurrentVersion) -> $($pkg.AvailableVersion))"
        }
        $statusLabel.Text = "Updating all packages... This may take several minutes."
        $progressBar.Value = 0
        $form.Refresh()

        try {
            Write-Log "Executing: winget upgrade --all --accept-source-agreements --accept-package-agreements" -NoClean
            $output = & winget upgrade --all --accept-source-agreements --accept-package-agreements 2>&1 | Out-String
            Write-Log $output

            if ($LASTEXITCODE -eq 0) {
                $progressBar.Value = 100
                $statusLabel.Text = "Successfully updated all packages. Refreshing list..."
                Write-Info "SUCCESS: Bulk update completed successfully"

                # Refresh the package list to get updated versions
                Start-Sleep -Seconds 2
                Check-Updates
            } else {
                $progressBar.Value = 0
                $statusLabel.Text = "Some packages failed to update. Check the output for details."
                Write-Info "WARNING: Some packages failed to update (exit code: $LASTEXITCODE)"
                [System.Windows.Forms.MessageBox]::Show("Some updates failed. This may be due to packages in use or requiring administrator privileges.", "Partial Update", "OK", "Warning")
            }
        }
        catch {
            $progressBar.Value = 0
            $statusLabel.Text = "Error during bulk update: $($_.Exception.Message)"
            Write-Info "ERROR: Bulk update failed - $($_.Exception.Message)"
            [System.Windows.Forms.MessageBox]::Show("Error: $($_.Exception.Message)", "Update Error", "OK", "Error")
        }
    }
}

# Function to uninstall selected package
function Uninstall-SelectedPackage {
    if ($listView.SelectedItems.Count -eq 0) {
        [System.Windows.Forms.MessageBox]::Show("Please select a package to uninstall.", "No Selection", "OK", "Warning")
        return
    }
    
    $selectedItem = $listView.SelectedItems[0]
    $package = $selectedItem.Tag
    
    # Enhanced uninstall dialog with options
    $dialogResult = [System.Windows.Forms.MessageBox]::Show(
        "Are you sure you want to uninstall '$($package.Name)'?`n`nTip: If uninstall fails, close the application first or run as Administrator.",
        "Confirm Uninstall",
        "YesNo",
        "Question"
    )
    
    if ($dialogResult -eq "Yes") {
        Write-Info "Starting uninstall for '$($package.Name)' (ID: $($package.ID))"
        Write-Info "Current version: $($package.CurrentVersion)"
        $statusLabel.Text = "Uninstalling $($package.Name)... Please wait."
        $progressBar.Value = 20
        $form.Refresh()

        try {
            # Try standard uninstall first
            Write-Info "Attempting standard uninstall..."
            Write-Log "Executing: winget uninstall $($package.ID) --accept-source-agreements --silent" -NoClean
            $output = & winget uninstall $package.ID --accept-source-agreements --silent 2>&1 | Out-String
            Write-Log $output
            $progressBar.Value = 80

            if ($LASTEXITCODE -eq 0) {
                $progressBar.Value = 100
                $statusLabel.Text = "Successfully uninstalled $($package.Name)."
                Write-Info "SUCCESS: Uninstalled '$($package.Name)'"
                $listView.Items.Remove($selectedItem)
                $script:allPackages = $script:allPackages | Where-Object { $_.ID -ne $package.ID }
            } else {
                # If standard uninstall fails, offer force options
                $progressBar.Value = 0
                $statusLabel.Text = "Standard uninstall failed for $($package.Name)."
                Write-Info "FAILED: Standard uninstall failed for '$($package.Name)' (exit code: $LASTEXITCODE)"
                
                $retryResult = [System.Windows.Forms.MessageBox]::Show(
                    "Standard uninstall failed. This usually happens when:`n" +
                    "- The application is currently running`n" +
                    "- Administrator privileges are required`n" +
                    "- The package is a system component`n`n" +
                    "Would you like to try a force uninstall?`n" +
                    "(This may require Administrator privileges)",
                    "Uninstall Failed - Try Force?",
                    "YesNo",
                    "Warning"
                )
                
                if ($retryResult -eq "Yes") {
                    Write-Info "Attempting force uninstall..."
                    $statusLabel.Text = "Attempting force uninstall of $($package.Name)..."
                    $progressBar.Value = 20
                    $form.Refresh()

                    # Try force uninstall
                    Write-Log "Executing: winget uninstall $($package.ID) --force --accept-source-agreements --silent" -NoClean
                    $forceOutput = & winget uninstall $package.ID --force --accept-source-agreements --silent 2>&1 | Out-String
                    Write-Log $forceOutput
                    $progressBar.Value = 80

                    if ($LASTEXITCODE -eq 0) {
                        $progressBar.Value = 100
                        $statusLabel.Text = "Successfully force-uninstalled $($package.Name)."
                        Write-Info "SUCCESS: Force-uninstalled '$($package.Name)'"
                        $listView.Items.Remove($selectedItem)
                        $script:allPackages = $script:allPackages | Where-Object { $_.ID -ne $package.ID }
                    } else {
                        $progressBar.Value = 0
                        $statusLabel.Text = "Force uninstall also failed for $($package.Name)."
                        Write-Info "FAILED: Force uninstall also failed for '$($package.Name)' (exit code: $LASTEXITCODE)"
                        
                        # Show detailed troubleshooting
                        [System.Windows.Forms.MessageBox]::Show(
                            "Force uninstall failed. Try these solutions:`n`n" +
                            "1. Close '$($package.Name)' completely (check Task Manager)`n" +
                            "2. Run this tool as Administrator:`n" +
                            "   Right-click PowerShell -> 'Run as Administrator'`n" +
                            "3. Manually uninstall through Windows Settings:`n" +
                            "   Settings -> Apps -> Find '$($package.Name)' -> Uninstall`n" +
                            "4. Some system packages cannot be uninstalled`n`n" +
                            "Package ID: $($package.ID)",
                            "Uninstall Troubleshooting",
                            "OK",
                            "Information"
                        )
                    }
                }
            }
        }
        catch {
            $progressBar.Value = 0
            $statusLabel.Text = "Error during uninstall: $($_.Exception.Message)"
            Write-Info "ERROR: Uninstall failed for '$($package.Name)' - $($_.Exception.Message)"
            [System.Windows.Forms.MessageBox]::Show(
                "Uninstall error: $($_.Exception.Message)`n`n" +
                "Try running PowerShell as Administrator.",
                "Uninstall Error",
                "OK",
                "Error"
            )
        }
    }
}

# Event handlers for Installed Packages tab
$refreshButton.Add_Click({ Refresh-PackageList })
$checkUpdatesButton.Add_Click({ Check-Updates })
$updateButton.Add_Click({ Update-SelectedPackage })
$updateAllButton.Add_Click({ Update-AllPackages })
$uninstallButton.Add_Click({ Uninstall-SelectedPackage })
$searchBox.Add_TextChanged({ Filter-Packages })

$showAllButton.Add_Click({ 
    $script:currentFilter = "all"
    Update-ListView 
})
$showUpdatesButton.Add_Click({ 
    $script:currentFilter = "updates"
    Update-ListView 
})
$showInstalledButton.Add_Click({ 
    $script:currentFilter = "no-updates"
    Update-ListView 
})

$listView.Add_SelectedIndexChanged({
    $hasSelection = $listView.SelectedItems.Count -gt 0
    $uninstallButton.Enabled = $hasSelection
    
    if ($hasSelection) {
        $package = $listView.SelectedItems[0].Tag
        $updateButton.Enabled = $package.HasUpdate
    } else {
        $updateButton.Enabled = $false
    }
})

# Add double-click to update if available, otherwise show details
$listView.Add_DoubleClick({ 
    if ($listView.SelectedItems.Count -gt 0) {
        $package = $listView.SelectedItems[0].Tag
        if ($package.HasUpdate) {
            Update-SelectedPackage
        } else {
            [System.Windows.Forms.MessageBox]::Show(
                "Package: $($package.Name)`nID: $($package.ID)`nVersion: $($package.CurrentVersion)`nStatus: $($package.UpdateStatus)`nSource: $($package.Source)",
                "Package Details",
                "OK",
                "Information"
            )
        }
    }
})

# Event handlers for Search & Install tab
$searchButton.Add_Click({ Search-Packages })
$installButton.Add_Click({ Install-SelectedPackage })

# Allow Enter key to trigger search
$searchInstallBox.Add_KeyDown({
    if ($_.KeyCode -eq "Enter") {
        Search-Packages
    }
})

$searchListView.Add_SelectedIndexChanged({
    $hasSelection = $searchListView.SelectedItems.Count -gt 0
    $installButton.Enabled = $hasSelection
})

# Add double-click to install
$searchListView.Add_DoubleClick({ 
    if ($searchListView.SelectedItems.Count -gt 0) {
        Install-SelectedPackage
    }
})

# Add controls to Installed Packages tab
$tabInstalled.Controls.Add($listView)
$tabInstalled.Controls.Add($refreshButton)
$tabInstalled.Controls.Add($checkUpdatesButton)
$tabInstalled.Controls.Add($updateButton)
$tabInstalled.Controls.Add($updateAllButton)
$tabInstalled.Controls.Add($uninstallButton)
$tabInstalled.Controls.Add($searchLabel)
$tabInstalled.Controls.Add($searchBox)
$tabInstalled.Controls.Add($showAllButton)
$tabInstalled.Controls.Add($showUpdatesButton)
$tabInstalled.Controls.Add($showInstalledButton)
$tabInstalled.Controls.Add($progressBar)
$tabInstalled.Controls.Add($statusLabel)

# Add controls to Search & Install tab
$tabSearch.Controls.Add($searchInstallLabel)
$tabSearch.Controls.Add($searchInstallBox)
$tabSearch.Controls.Add($searchButton)
$tabSearch.Controls.Add($installButton)
$tabSearch.Controls.Add($searchListView)
# Progress bar and status label are shared - add them to this tab too
$tabSearch.Controls.Add($progressBar)
$tabSearch.Controls.Add($statusLabel)

# Add tabs to tab control
$tabControl.TabPages.Add($tabInstalled)
$tabControl.TabPages.Add($tabSearch)

# Assemble the SplitContainer
$splitContainer.Panel1.Controls.Add($tabControl)
$splitContainer.Panel2.Controls.Add($terminalPanel)

# Add SplitContainer to form
$form.Controls.Add($splitContainer)

# Function to auto-size ListView columns to fill available width
function Update-ListViewColumns {
    param(
        [System.Windows.Forms.ListView]$lv,
        [int[]]$proportions  # Relative widths for each column
    )

    if ($lv.Width -lt 100) { return }  # Avoid division issues when minimized

    # Calculate available width (subtract scrollbar width and a small margin)
    $availableWidth = $lv.ClientSize.Width - 5

    # Calculate total proportion units
    $totalProportions = ($proportions | Measure-Object -Sum).Sum

    # Set each column width proportionally
    for ($i = 0; $i -lt $lv.Columns.Count -and $i -lt $proportions.Count; $i++) {
        $colWidth = [Math]::Floor($availableWidth * $proportions[$i] / $totalProportions)
        $lv.Columns[$i].Width = $colWidth
    }
}

# Column proportions for each ListView
# Installed: Name(25%), ID(22%), Current(12%), Available(12%), Status(12%), Source(8%)
$script:installedColumnProportions = @(25, 22, 13, 13, 12, 8)
# Search: Name(30%), ID(25%), Version(15%), Publisher(20%), Source(10%)
$script:searchColumnProportions = @(30, 25, 15, 20, 10)

# Function to update internal control positions when tab panel resizes
function Update-TabControlLayout {
    $panelWidth = $splitContainer.Panel1.ClientSize.Width
    $panelHeight = $splitContainer.Panel1.ClientSize.Height

    # Update progress bar and status label positions for both tabs
    $progressBar.Location = New-Object System.Drawing.Point(10, ($panelHeight - 80))
    $progressBar.Size = New-Object System.Drawing.Size(($panelWidth - 30), 20)
    $statusLabel.Location = New-Object System.Drawing.Point(10, ($panelHeight - 55))
    $statusLabel.Size = New-Object System.Drawing.Size(($panelWidth - 30), 50)

    # Update list views - leave space for buttons at top and status at bottom
    $listView.Location = New-Object System.Drawing.Point(10, 75)
    $listView.Size = New-Object System.Drawing.Size(($panelWidth - 30), ($panelHeight - 165))
    $searchListView.Location = New-Object System.Drawing.Point(10, 50)
    $searchListView.Size = New-Object System.Drawing.Size(($panelWidth - 30), ($panelHeight - 140))

    # Update search box positions
    $searchBox.Location = New-Object System.Drawing.Point(($panelWidth - 220), 12)
    $searchLabel.Location = New-Object System.Drawing.Point(($panelWidth - 270), 15)

    # Auto-size columns to fill available width
    Update-ListViewColumns -lv $listView -proportions $script:installedColumnProportions
    Update-ListViewColumns -lv $searchListView -proportions $script:searchColumnProportions
}

# Handle splitter moved event to update layout
$splitContainer.Add_SplitterMoved({
    Update-TabControlLayout
})

# Show the form
[System.Windows.Forms.Application]::EnableVisualStyles()

# Auto-refresh and check updates on form load
$form.Add_Shown({
    # Set splitter to give 2/3 to tabs, 1/3 to console (console in lower third)
    $splitContainer.SplitterDistance = [Math]::Floor($splitContainer.Height * 0.67)

    # Initial layout update
    Update-TabControlLayout

    $form.Refresh()
    Refresh-PackageList
    Check-Updates
})

# Handle form resize to update layout
$form.Add_Resize({
    if ($form.WindowState -ne [System.Windows.Forms.FormWindowState]::Minimized) {
        Update-TabControlLayout
    }
})

$form.ShowDialog() | Out-Null