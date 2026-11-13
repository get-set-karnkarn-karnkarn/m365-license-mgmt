<# : 2>NUL
@echo off
title Set-TenantLicenses Y2K Launcher
color 0D

REM --- Ensure C:\temp exists before writing shortcut ---
if not exist "C:\temp" mkdir "C:\temp"

REM --- Create Shortcut in C:\temp ---
set "SHORTCUT_PATH=C:\temp\Set-TenantLicenses-Y2K.lnk"
powershell.exe -NoProfile -ExecutionPolicy Bypass -Command "$lnk='%SHORTCUT_PATH%'; if(-not(Test-Path $lnk)){$s=(New-Object -ComObject WScript.Shell).CreateShortcut($lnk);$s.TargetPath='%~f0';$s.WorkingDirectory='%~dp0';$s.IconLocation='SHELL32.dll,1';$s.Description='License Assigner';$s.Save()}"

REM --- Copy self to a temporary .ps1 file and execute natively ---
set "PS_FILE=%TEMP%\%~n0_payload_%RANDOM%.ps1"
copy /y "%~f0" "%PS_FILE%" >NUL
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%PS_FILE%"
set "PS_EXIT=%ERRORLEVEL%"

REM --- Cleanup and exit ---
del "%PS_FILE%"
if "%PS_EXIT%"=="0" (
    echo [+] Process completed.
) else (
    echo [!] Process exited with code %PS_EXIT%.
)
echo.
pause
exit /b %PS_EXIT%
#>

# =============================================================================
# POWERSHELL PAYLOAD STARTS HERE
# =============================================================================

Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing

function Show-Y2KBoot {
    Clear-Host
    $Colors = @("Magenta","Cyan","Yellow","White","DarkMagenta","DarkCyan")
    $Chars  = @("x","o","~","*","<","3","?","!")
    for ($r=0; $r -lt 12; $r++) {
        $line = -join ((1..80) | ForEach-Object { Get-Random -InputObject $Chars })
        Write-Host $line -ForegroundColor (Get-Random -InputObject $Colors)
        Start-Sleep -Milliseconds (Get-Random -Minimum 30 -Maximum 90)
    }
    Write-Host "`n>>> GET IN DAWG, WE'RE ASSIGNING LICENSES <<<`n" -ForegroundColor Magenta
    Start-Sleep -Milliseconds 600
    Clear-Host
}

function Log {
    param([string]$Text, [string]$Color = "White")
    $ts = Get-Date -Format "HH:mm:ss"
    $noise = -join ((1..3) | ForEach-Object { Get-Random -InputObject ("x","o","~","*") })
    if ((Get-Random -Minimum 1 -Maximum 10) -gt 7) { $Color = "Magenta" }
    Write-Host "[$ts] [$noise] $Text" -ForegroundColor $Color
}

function Get-UsageLocationFix {
    param([string]$UPN)
    $Form = New-Object System.Windows.Forms.Form
    $Form.Text = "Missing Country Code for $UPN"
    $Form.Size = New-Object System.Drawing.Size(420,170)
    $Form.StartPosition = "CenterScreen"
    $Form.FormBorderStyle = 'FixedDialog'
    $Form.TopMost = $true

    $Label = New-Object System.Windows.Forms.Label
    $Label.Text = "Enter 2-letter country code (e.g. US, GB):"
    $Label.AutoSize = $true
    $Label.Location = New-Object System.Drawing.Point(10,10)
    $Form.Controls.Add($Label)

    $TextBox = New-Object System.Windows.Forms.TextBox
    $TextBox.Location = New-Object System.Drawing.Point(10,40)
    $TextBox.Width = 380
    $TextBox.CharacterCasing = [System.Windows.Forms.CharacterCasing]::Upper
    $TextBox.MaxLength = 2
    $Form.Controls.Add($TextBox)

    $BtnOne = New-Object System.Windows.Forms.Button
    $BtnOne.Text = "Fix This One"
    $BtnOne.Location = New-Object System.Drawing.Point(10,80)
    $BtnOne.Width = 180
    $BtnOne.DialogResult = [System.Windows.Forms.DialogResult]::OK
    $Form.Controls.Add($BtnOne)

    $BtnAll = New-Object System.Windows.Forms.Button
    $BtnAll.Text = "Apply To All Missing"
    $BtnAll.Location = New-Object System.Drawing.Point(210,80)
    $BtnAll.Width = 180
    $BtnAll.DialogResult = [System.Windows.Forms.DialogResult]::Yes
    $Form.Controls.Add($BtnAll)

    $Form.AcceptButton = $BtnOne
    $result = $Form.ShowDialog()
    return @($result, ($TextBox.Text.Trim().ToUpper()))
}

# Boot visuals
Show-Y2KBoot

# Prepare folders
$TempFolder = "C:\temp"
if (-not (Test-Path $TempFolder)) { New-Item -Path $TempFolder -ItemType Directory | Out-Null }

# Ensure required modules are present; install if user agrees
$RequiredModules = @("Microsoft.Graph.Authentication","Microsoft.Graph.Users","Microsoft.Graph.Identity.DirectoryManagement")
$Missing = $RequiredModules | Where-Object { -not (Get-Module -ListAvailable -Name $_) }

if ($Missing.Count -gt 0) {
    Log "Missing modules: $($Missing -join ', ')" "Yellow"
    $resp = [System.Windows.Forms.MessageBox]::Show("Install required modules for the current user now?", "Install Modules", [System.Windows.Forms.MessageBoxButtons]::YesNo, [System.Windows.Forms.MessageBoxIcon]::Question)
    if ($resp -eq [System.Windows.Forms.DialogResult]::Yes) {
        [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
        Set-PSRepository -Name PSGallery -InstallationPolicy Trusted -ErrorAction SilentlyContinue
        foreach ($m in $Missing) {
            Log "Installing $m ..." "Cyan"
            Install-Module -Name $m -Scope CurrentUser -Force -AllowClobber -ErrorAction Stop
        }
        # Import all required modules after installation is complete
        foreach ($m in $RequiredModules) {
            try {
                Import-Module -Name $m -ErrorAction Stop
                Log "Imported $m" "Green"
            } catch {
                Log "Warning: could not import $m - $($_.Exception.Message)" "Yellow"
            }
        }
        Log "Modules installed." "Green"
    } else {
        Log "User declined module installation. Exiting." "Red"
        return
    }
}

# Connect to Microsoft Graph
# FIX: -Tenant is not a valid parameter; -TenantId accepts both GUIDs and domain names
$TenantInput = (Read-Host "Enter target domain (e.g., contoso.com) or Tenant ID (GUID). Press Enter to cancel").Trim()
if ([string]::IsNullOrWhiteSpace($TenantInput)) { Log "No tenant provided. Aborting." "Red"; return }

try {
    Log "Connecting to Microsoft Graph..." "Cyan"
    Connect-MgGraph -TenantId $TenantInput -Scopes "User.ReadWrite.All","Directory.Read.All","Organization.Read.All" -ContextScope Process -ErrorAction Stop
    Log "Connected to Microsoft Graph." "Green"
} catch {
    Log "Connection failed: $($_.Exception.Message)" "Red"
    return
}

# Mode selection
Write-Host ""
Write-Host "1) Match License (find users with License X and add License Y)" -ForegroundColor Cyan
Write-Host "2) CSV Upload (supply CSV with UserPrincipalName column)" -ForegroundColor Cyan
$Mode = Read-Host "Enter 1 or 2"
if ($Mode -notmatch '^[12]$') { Log "Invalid selection. Exiting." "Red"; return }

# Fetch SKUs
try {
    $GlobalSkuList = Get-MgSubscribedSku -ErrorAction Stop | Select-Object SkuPartNumber, SkuId, ConsumedUnits, @{Name='TotalUnits';Expression={$_.PrepaidUnits.Enabled}}, @{Name='AvailableUnits';Expression={($_.PrepaidUnits.Enabled - $_.ConsumedUnits)}}
    if (-not $GlobalSkuList) { Log "No SKUs found in tenant." "Red"; return }
} catch {
    Log "Failed to retrieve SKUs: $($_.Exception.Message)" "Red"; return
}

# Present numbered list
Write-Host "`nAvailable licenses:" -ForegroundColor Yellow
$map = @{}
$i = 0
foreach ($s in $GlobalSkuList) {
    $i++
    $avail = if ($s.PSObject.Properties.Match('AvailableUnits')) { $s.AvailableUnits } else { "N/A" }
    Write-Host ("{0}) {1} (Available: {2})" -f $i, $s.SkuPartNumber, $avail)
    $map[$i] = $s
}

# FIX: renamed $input -> $userSel to avoid clobbering PowerShell's reserved $input variable
[int]$sel = 0
while ($sel -lt 1 -or $sel -gt $map.Keys.Count) {
    $userSel = Read-Host "Enter number for TARGET license (or press Enter to cancel)"
    if ([string]::IsNullOrWhiteSpace($userSel)) { Log "Cancelled by user." "Red"; return }
    if (-not [int]::TryParse($userSel, [ref]$sel)) { $sel = 0 }
}
$TargetSku = $map[$sel].SkuId
$TargetName = $map[$sel].SkuPartNumber
Log "Target selected: $TargetName" "Cyan"

$UsersToProcess = @()

if ($Mode -eq "1") {
    # Source selection - FIX: added validation loop matching the target selection pattern
    Write-Host "`nSelect SOURCE license (users who currently have this):" -ForegroundColor Yellow
    $j = 0; $map2 = @{}
    foreach ($s in $GlobalSkuList) { $j++; Write-Host "$j) $($s.SkuPartNumber)"; $map2[$j] = $s }

    [int]$srcSel = 0
    while ($srcSel -lt 1 -or $srcSel -gt $map2.Keys.Count) {
        $userSel2 = Read-Host "Enter number for SOURCE license (or press Enter to cancel)"
        if ([string]::IsNullOrWhiteSpace($userSel2)) { Log "Cancelled by user." "Red"; return }
        if (-not [int]::TryParse($userSel2, [ref]$srcSel)) { $srcSel = 0 }
    }
    $SourceSku = $map2[$srcSel].SkuId
    Log "Querying users who have $($map2[$srcSel].SkuPartNumber)..." "Cyan"
    try {
        $UsersToProcess = Get-MgUser -All -Property Id, UserPrincipalName, AssignedLicenses, UsageLocation -ErrorAction Stop | Where-Object {
            $ids = @()
            if ($_.AssignedLicenses) { foreach ($al in $_.AssignedLicenses) { $ids += ([string]$al.SkuId) } }
            $ids -contains ([string]$SourceSku)
        }
    } catch {
        Log "Failed to query users: $($_.Exception.Message)" "Red"; return
    }
} else {
    # CSV mode
    $ofd = New-Object System.Windows.Forms.OpenFileDialog
    $ofd.Filter = "CSV Files (*.csv)|*.csv"
    $ofd.Title = "Select CSV with 'UserPrincipalName' column"
    $ofd.InitialDirectory = [Environment]::GetFolderPath('Desktop')
    $ofd.Multiselect = $false
    $dlg = $ofd.ShowDialog()
    if ($dlg -ne [System.Windows.Forms.DialogResult]::OK) { Log "CSV selection cancelled." "Yellow"; return }
    $CsvPath = $ofd.FileName
    try {
        $CsvData = Import-Csv -LiteralPath $CsvPath -ErrorAction Stop
    } catch {
        Log "Failed to read CSV: $($_.Exception.Message)" "Red"; return
    }
    if (-not ($CsvData | Get-Member -Name UserPrincipalName -MemberType NoteProperty -ErrorAction SilentlyContinue)) {
        Log "CSV missing 'UserPrincipalName' column." "Red"; return
    }
    $seen = [System.Collections.Generic.HashSet[string]]::new([StringComparer]::OrdinalIgnoreCase)
    $idx = 0
    foreach ($r in $CsvData) {
        $idx++
        $upn = $r.UserPrincipalName
        if ([string]::IsNullOrWhiteSpace($upn) -or -not $seen.Add($upn)) { continue }
        try {
            $u = Get-MgUser -UserId $upn -Property Id, UserPrincipalName, AssignedLicenses, UsageLocation -ErrorAction Stop
            $UsersToProcess += $u
            Log "[$idx/$($CsvData.Count)] Resolved: $upn" "Cyan"
        } catch {
            Log "[$idx/$($CsvData.Count)] NOT FOUND: $upn" "Red"
        }
    }
}

$Count = $UsersToProcess.Count
if ($Count -eq 0) { Log "No users to process. Exiting." "Yellow"; return }
Log "Found $Count user(s) to process." "Green"

# Dry-run prompt
$dry = Read-Host "Run a dry-run first? (Y/n)"
$DryRun = ($dry -eq "" -or $dry -match '^[Yy]')

# FIX: replaced broken `r carriage-return hack with a clean countdown using Write-Host -NoNewline
Log "Starting in 10 seconds. Press Ctrl+C to abort." "Yellow"
for ($c = 10; $c -gt 0; $c--) {
    Write-Host ("`rStarting in $c...   ") -NoNewline -ForegroundColor Yellow
    Start-Sleep -Seconds 1
}
Write-Host ""

# Default UsageLocation option
$applyAll = $false; $defaultLoc = $null
$def = Read-Host "If many users lack country codes, enter a 2-letter default to apply to all (or press Enter to prompt per user)"
if (-not [string]::IsNullOrWhiteSpace($def)) { $applyAll = $true; $defaultLoc = $def.ToUpper() }

# Assignment loop
$Results = [System.Collections.Generic.List[PSCustomObject]]::new()
foreach ($u in $UsersToProcess) {
    $upn = $u.UserPrincipalName
    Log "Processing $upn" "Cyan"

    # Normalize assigned SkuIds
    $assignedSkuIds = @()
    if ($u.AssignedLicenses) { foreach ($al in $u.AssignedLicenses) { $assignedSkuIds += ([string]$al.SkuId) } }

    if ($assignedSkuIds -contains ([string]$TargetSku)) {
        Log "Already has target license - skipping." "DarkGray"
        $Results.Add([PSCustomObject]@{ User=$upn; Result="Skipped"; Message="Already licensed" })
        continue
    }

    # UsageLocation check and fix
    $loc = $u.UsageLocation
    if ([string]::IsNullOrWhiteSpace($loc)) {
        if ($applyAll -and $defaultLoc) {
            $loc = $defaultLoc
            Log "Applying default UsageLocation $loc to $upn" "Yellow"
        } else {
            $fix = Get-UsageLocationFix -UPN $upn
            $dlg = $fix[0]; $entered = $fix[1]
            if ($dlg -eq [System.Windows.Forms.DialogResult]::Yes) {
                if (-not [string]::IsNullOrWhiteSpace($entered)) {
                    $applyAll = $true; $defaultLoc = $entered; $loc = $entered
                    Log "Apply-to-all chosen. Default set to $defaultLoc" "Yellow"
                } else {
                    Log "No code entered for apply-to-all. Skipping user." "Red"
                    $Results.Add([PSCustomObject]@{ User=$upn; Result="Skipped"; Message="No UsageLocation provided" })
                    continue
                }
            } elseif ($dlg -eq [System.Windows.Forms.DialogResult]::OK) {
                if (-not [string]::IsNullOrWhiteSpace($entered)) { $loc = $entered } else {
                    Log "No code entered. Skipping user." "Red"
                    $Results.Add([PSCustomObject]@{ User=$upn; Result="Skipped"; Message="No UsageLocation provided" })
                    continue
                }
            } else {
                Log "User chose to skip providing UsageLocation. Skipping $upn." "Red"
                $Results.Add([PSCustomObject]@{ User=$upn; Result="Skipped"; Message="No UsageLocation" })
                continue
            }
        }

        # Attempt to set UsageLocation
        try {
            Update-MgUser -UserId $u.Id -UsageLocation $loc -ErrorAction Stop
            Log "UsageLocation set to $loc for $upn" "Green"
        } catch {
            Log "Failed to set UsageLocation for ${upn}: $($_.Exception.Message)" "Red"
            $Results.Add([PSCustomObject]@{ User=$upn; Result="Failed"; Message="UsageLocation update failed: $($_.Exception.Message)" })
            continue
        }
    }

    # Assign license (or simulate)
    if ($DryRun) {
        Log "[DRY-RUN] Would assign $TargetName to $upn" "Magenta"
        $Results.Add([PSCustomObject]@{ User=$upn; Result="DryRun"; Message="Would assign $TargetName" })
    } else {
        try {
            Set-MgUserLicense -UserId $u.Id -AddLicenses @(@{ SkuId = $TargetSku }) -RemoveLicenses @() -ErrorAction Stop | Out-Null
            Log "Assigned $TargetName to $upn" "Green"
            $Results.Add([PSCustomObject]@{ User=$upn; Result="Success"; Message="Assigned $TargetName" })
        } catch {
            Log "Assignment failed for ${upn}: $($_.Exception.Message)" "Red"
            $Results.Add([PSCustomObject]@{ User=$upn; Result="Failed"; Message=$_.Exception.Message })
        }
    }
}

# Export results
$Report = Join-Path $TempFolder ("LicenseResults_{0:yyyyMMdd_HHmmss}.csv" -f (Get-Date))
try {
    $Results | Export-Csv -Path $Report -NoTypeInformation -Encoding UTF8 -ErrorAction Stop
    Log "Results exported to: $Report" "Cyan"
} catch {
    Log "Could not export results: $($_.Exception.Message)" "Yellow"
}

Log "All done. Peace out." "Magenta"