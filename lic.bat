<# : 2>NUL
@echo off
title Set-TenantLicenses Y2K Launcher
color 0D

REM --- Copy self to a temporary .ps1 file and execute natively ---
set "PS_FILE=%TEMP%\%~n0_payload_%RANDOM%_%RANDOM%.ps1"
copy /y "%~f0" "%PS_FILE%" >NUL
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%PS_FILE%"
set "PS_EXIT=%ERRORLEVEL%"

REM --- Cleanup and exit ---
if exist "%PS_FILE%" del /f /q "%PS_FILE%" >NUL 2>&1
echo.
if "%PS_EXIT%"=="0" (
    echo [+] Session ended cleanly.
) else (
    echo [!] Session exited with code %PS_EXIT%.
)
pause
exit /b %PS_EXIT%
#>

# =============================================================================
# POWERSHELL PAYLOAD STARTS HERE (STRICT 7-BIT ASCII FOR PS 5.1 POLYGLOT SAFETY)
# =============================================================================

$script:ExitCode = 0
$script:ReportFolder = "C:\temp"
$script:KnownIsoCountries = @(
    "AD","AE","AF","AG","AI","AL","AM","AO","AQ","AR","AS","AT","AU","AW","AX","AZ",
    "BA","BB","BD","BE","BF","BG","BH","BI","BJ","BL","BM","BN","BO","BQ","BR","BS","BT","BV","BW","BY","BZ",
    "CA","CC","CD","CF","CG","CH","CI","CK","CL","CM","CN","CO","CR","CU","CV","CW","CX","CY","CZ",
    "DE","DJ","DK","DM","DO","DZ","EC","EE","EG","EH","ER","ES","ET","FI","FJ","FK","FM","FO","FR",
    "GA","GB","GD","GE","GF","GG","GH","GI","GL","GM","GN","GP","GQ","GR","GS","GT","GU","GW","GY",
    "HK","HM","HN","HR","HT","HU","ID","IE","IL","IM","IN","IO","IQ","IR","IS","IT","JE","JM","JO","JP",
    "KE","KG","KH","KI","KM","KN","KP","KR","KW","KY","KZ","LA","LB","LC","LI","LK","LR","LS","LT","LU","LV","LY",
    "MA","MC","MD","ME","MF","MG","MH","MK","ML","MM","MN","MO","MP","MQ","MR","MS","MT","MU","MV","MW","MX","MY","MZ",
    "NA","NC","NE","NF","NG","NI","NL","NO","NP","NR","NU","NZ","OM","PA","PE","PF","PG","PH","PK","PL","PM","PN","PR","PS","PT","PW","PY",
    "QA","RE","RO","RS","RU","RW","SA","SB","SC","SD","SE","SG","SH","SI","SJ","SK","SL","SM","SN","SO","SR","SS","ST","SV","SX","SY","SZ",
    "TC","TD","TF","TG","TH","TJ","TK","TL","TM","TN","TO","TR","TT","TV","TW","TZ","UA","UG","UM","US","UY","UZ",
    "VA","VC","VE","VG","VI","VN","VU","WF","WS","XK","YE","YT","ZA","ZM","ZW"
)

# Common M365/O365 SKU friendly names (strict 7-bit ASCII)
$script:SkuFriendlyNames = [hashtable]::new([StringComparer]::OrdinalIgnoreCase)
@{
    # Microsoft 365 & Office 365 SMB
    "O365_BUSINESS_ESSENTIALS"                  = "Microsoft 365 Business Basic"
    "SMB_BUSINESS_ESSENTIALS"                   = "Microsoft 365 Business Basic"
    "Microsoft_365_Business_Basic_(no_Teams)"   = "Microsoft 365 Business Basic (no Teams)"
    "O365_BUSINESS_PREMIUM"                     = "Microsoft 365 Business Standard"
    "SMB_BUSINESS_PREMIUM"                      = "Microsoft 365 Business Standard"
    "Microsoft_365_Business_Standard_(no_Teams)"= "Microsoft 365 Business Standard (no Teams)"
    "SPB"                                       = "Microsoft 365 Business Premium"
    "Microsoft_365_Business_Premium_(no_Teams)" = "Microsoft 365 Business Premium (no Teams)"
    "SMB_BUSINESS"                              = "Microsoft 365 Apps for business"
    "O365_BUSINESS"                             = "Microsoft 365 Apps for business"
    # Enterprise Suites
    "STANDARDPACK"                              = "Office 365 E1"
    "STANDARDWOFFPACK"                          = "Office 365 E2"
    "ENTERPRISEPACK"                            = "Office 365 E3"
    "ENTERPRISEWITHSCAL"                        = "Office 365 E4"
    "ENTERPRISEPREMIUM"                         = "Office 365 E5"
    "ENTERPRISEPREMIUM_NOPSTNCONF"              = "Office 365 E5 (no Audio Conferencing)"
    "DESKLESSPACK"                              = "Office 365 F3"
    "SPE_E3"                                    = "Microsoft 365 E3"
    "Microsoft_365_E3_(no_Teams)"               = "Microsoft 365 E3 (no Teams)"
    "SPE_E3_EEA"                                = "Microsoft 365 E3 (EEA)"
    "SPE_E5"                                    = "Microsoft 365 E5"
    "Microsoft_365_E5_(no_Teams)"               = "Microsoft 365 E5 (no Teams)"
    "SPE_E5_EEA"                                = "Microsoft 365 E5 (EEA)"
    "SPE_F1"                                    = "Microsoft 365 F3"
    "M365_F1"                                   = "Microsoft 365 F1"
    "OFFICESUBSCRIPTION"                        = "Microsoft 365 Apps for enterprise"
    "DEVELOPERPACK_E5"                          = "Microsoft 365 E5 Developer"
    # Exchange & Defender for Office 365
    "EXCHANGESTANDARD"                          = "Exchange Online (Plan 1)"
    "EXCHANGEENTERPRISE"                        = "Exchange Online (Plan 2)"
    "EXCHANGEDESKLESS"                          = "Exchange Online Kiosk"
    "EXCHANGE_S_DESKLESS"                       = "Exchange Online Kiosk"
    "EXCHANGEARCHIVE_ADDON"                     = "Exchange Online Archiving"
    "ATP_ENTERPRISE"                            = "Defender for Office 365 (Plan 1)"
    "THREAT_INTELLIGENCE"                       = "Defender for Office 365 (Plan 2)"
    # Teams, Calling & Meetings
    "TEAMS_ESSENTIALS"                          = "Microsoft Teams Essentials"
    "TEAMS_ESSENTIALS_AAD"                      = "Microsoft Teams Essentials (Entra ID)"
    "Microsoft_Teams_Enterprise_New"            = "Microsoft Teams Enterprise"
    "Microsoft_Teams_EEA_New"                   = "Microsoft Teams EEA"
    "TEAMS_EXPLORATORY"                         = "Microsoft Teams Exploratory"
    "TEAMS_FREE"                                = "Microsoft Teams Free"
    "TEAMS_PREMIUM"                             = "Microsoft Teams Premium"
    "MCOEV"                                     = "Microsoft Teams Phone Standard"
    "PHONESYSTEM_VIRTUALUSER"                   = "Teams Phone Resource Account"
    "MCOMEETADV"                                = "Teams Audio Conferencing"
    "MCOPSTN1"                                  = "Teams Domestic Calling Plan"
    "MCOPSTN2"                                  = "Teams Domestic & Intl Calling Plan"
    "MCOPSTN5"                                  = "Teams 120 Min Calling Plan"
    "MCOPSTNC"                                  = "Communications Credits"
    "MEETING_ROOM"                              = "Teams Rooms Standard"
    "MTR_PREM"                                  = "Teams Rooms Pro"
    # Copilot, Power BI & Power Platform
    "Microsoft_365_Copilot"                     = "Microsoft 365 Copilot"
    "POWER_BI_STANDARD"                         = "Microsoft Fabric / Power BI (Free)"
    "POWER_BI_PRO"                              = "Power BI Pro"
    "PBI_PREMIUM_PER_USER"                      = "Power BI Premium Per User"
    "FLOW_FREE"                                 = "Power Automate Free"
    "POWERAUTOMATE_ATTENDED_RPA"                = "Power Automate Premium"
    "POWERAPPS_VIRAL"                           = "Power Apps Plan 2 Trial"
    "POWERAPPS_PER_USER"                        = "Power Apps Premium"
    "CCIBOTS_PRIVPREV_VIRAL"                    = "Copilot Studio Viral Trial"
    # Security, Entra, Intune & Endpoint
    "AAD_PREMIUM"                               = "Microsoft Entra ID P1"
    "AAD_PREMIUM_P2"                            = "Microsoft Entra ID P2"
    "EMS"                                       = "Enterprise Mobility + Security E3"
    "EMSPREMIUM"                                = "Enterprise Mobility + Security E5"
    "INTUNE_A"                                  = "Microsoft Intune Plan 1"
    "WIN_DEF_ATP"                               = "Defender for Endpoint Plan 2"
    "DEFENDER_ENDPOINT_P1"                      = "Defender for Endpoint Plan 1"
    "MDATP_XPLAT"                               = "Defender for Endpoint Plan 1"
    "MDE_SMB"                                   = "Microsoft Defender for Business"
    "IDENTITY_THREAT_PROTECTION"                = "Microsoft 365 E5 Security"
    "INFORMATION_PROTECTION_COMPLIANCE"         = "Microsoft 365 E5 Compliance"
    "RIGHTSMANAGEMENT"                          = "Azure Information Protection Plan 1"
    # Visio, Project, SharePoint, OneDrive, Windows
    "VISIOCLIENT"                               = "Visio Plan 2"
    "VISIOONLINE_PLAN1"                         = "Visio Plan 1"
    "PROJECTPREMIUM"                            = "Project Plan 5"
    "PROJECTPROFESSIONAL"                       = "Project Plan 3"
    "PROJECTESSENTIALS"                         = "Project Plan 1"
    "PLANNER_P1"                                = "Planner Plan 1"
    "PROJECT_P1"                                = "Planner Plan 1"
    "SHAREPOINTSTANDARD"                        = "SharePoint (Plan 1)"
    "SHAREPOINTENTERPRISE"                      = "SharePoint (Plan 2)"
    "SHAREPOINTSTORAGE"                         = "Office 365 Extra File Storage"
    "ONEDRIVESTANDARD"                          = "OneDrive for Business (Plan 1)"
    "ONEDRIVEENTERPRISE"                        = "OneDrive for Business (Plan 2)"
    "WIN10_PRO_ENT_SUB"                         = "Windows 10/11 Enterprise E3"
    "WIN_ENT_E3"                                = "Windows 10/11 Enterprise E3"
    "WIN_ENT_E5"                                = "Windows 10/11 Enterprise E5"
    "STREAM"                                    = "Microsoft Stream Trial"
    "CLIPCHAMP"                                 = "Microsoft Clipchamp"
}.GetEnumerator() | ForEach-Object { $script:SkuFriendlyNames[$_.Key] = $_.Value }

function Get-FriendlySkuName {
    param([string]$SkuPartNumber)
    if ([string]::IsNullOrWhiteSpace($SkuPartNumber)) { return "" }
    if ($script:SkuFriendlyNames.ContainsKey($SkuPartNumber)) {
        return $script:SkuFriendlyNames[$SkuPartNumber]
    }
    return ""
}

function Format-SkuLabel {
    param($SkuObj)
    if (-not $SkuObj) { return "" }
    $friendly = Get-FriendlySkuName -SkuPartNumber $SkuObj.SkuPartNumber
    if ($friendly) { return "$friendly ($($SkuObj.SkuPartNumber))" }
    return $SkuObj.SkuPartNumber
}

function Show-Y2KBoot {
    Clear-Host
    $colors = @("Magenta","Cyan","Yellow","White","DarkMagenta","DarkCyan")
    $chars  = @("x","o","~","*","<","3","?","!")
    for ($r = 0; $r -lt 8; $r++) {
        $line = -join ((1..76) | ForEach-Object { Get-Random -InputObject $chars })
        Write-Host $line -ForegroundColor (Get-Random -InputObject $colors)
        Start-Sleep -Milliseconds 35
    }
    Write-Host "`n>>> GET IN BESTIE, WE'RE MANAGING LICENSES <<<`n" -ForegroundColor Magenta
    Start-Sleep -Milliseconds 450
    Clear-Host
}

function Write-Log {
    param(
        [Parameter(Mandatory)][string]$Text,
        [ValidateSet("Info","Accent","Success","Warn","Error","Muted")]
        [string]$Level = "Info"
    )
    $ts = Get-Date -Format "HH:mm:ss"
    $noise = -join ((1..3) | ForEach-Object { Get-Random -InputObject ("x","o","~","*") })
    $color = switch ($Level) {
        "Error"   { "Red" }
        "Warn"    { "Yellow" }
        "Success" { "Green" }
        "Muted"   { "DarkGray" }
        "Accent"  { "Magenta" }
        default   { if ((Get-Random -Minimum 1 -Maximum 10) -gt 7) { "Magenta" } else { "Cyan" } }
    }
    Write-Host "[$ts] [$noise] $Text" -ForegroundColor $color
}

function Show-TenantBanner {
    param([hashtable]$Session)
    Write-Host ""
    Write-Host "======================================================================" -ForegroundColor DarkMagenta
    if ($Session -and $Session.TenantId) {
        Write-Host (" TENANT : {0} ({1})" -f $Session.TenantName, $Session.TenantDomain) -ForegroundColor White
        Write-Host (" ID     : {0}" -f $Session.TenantId) -ForegroundColor DarkGray
    } else {
        Write-Host " TENANT : [Not Connected]" -ForegroundColor Yellow
    }
    Write-Host "======================================================================" -ForegroundColor DarkMagenta
}

function Read-YesNoDefaultNo {
    param([string]$Prompt)
    $ans = (Read-Host $Prompt).Trim()
    return ($ans -match '^(y|yes)$')
}

function Read-YesNoDefaultYes {
    param([string]$Prompt)
    $ans = (Read-Host $Prompt).Trim()
    if ([string]::IsNullOrWhiteSpace($ans)) { return $true }
    return ($ans -match '^(y|yes)$')
}

function Test-UsageLocationCode {
    param([string]$Code)
    if ([string]::IsNullOrWhiteSpace($Code)) { return @{ Valid = $false; Code = ""; Message = "Empty country code." } }
    $norm = $Code.Trim().ToUpperInvariant()
    if ($norm -eq "UK") {
        return @{ Valid = $false; Code = $norm; Message = "'UK' is not a valid ISO 3166-1 alpha-2 code for M365. Use 'GB'." }
    }
    if ($norm -notmatch '^[A-Z]{2}$') {
        return @{ Valid = $false; Code = $norm; Message = "Must be a 2-letter ISO country code (e.g. US, GB, CA)." }
    }
    if ($script:KnownIsoCountries -notcontains $norm) {
        return @{ Valid = $false; Code = $norm; Message = "'$norm' is not a recognized ISO 3166-1 alpha-2 country code." }
    }
    return @{ Valid = $true; Code = $norm; Message = "" }
}

function Initialize-Prerequisites {
    if (-not (Test-Path -LiteralPath $script:ReportFolder)) {
        try {
            New-Item -Path $script:ReportFolder -ItemType Directory -Force -ErrorAction Stop | Out-Null
        } catch {
            Write-Log "Could not create '$($script:ReportFolder)', using '$env:TEMP' instead." "Warn"
            $script:ReportFolder = $env:TEMP
        }
    }

    $required = @(
        "Microsoft.Graph.Authentication",
        "Microsoft.Graph.Users",
        "Microsoft.Graph.Identity.DirectoryManagement"
    )
    $missing = @($required | Where-Object { -not (Get-Module -ListAvailable -Name $_) })

    if ($missing.Count -gt 0) {
        Write-Log "First-time setup: installing Microsoft's official licensing tools for your Windows account (no admin needed)..." "Warn"
        try {
            [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
            $nuget = Get-PackageProvider -Name NuGet -ListAvailable -ErrorAction SilentlyContinue | Where-Object { $_.Version -ge [version]"2.8.5.201" }
            if (-not $nuget) {
                Write-Log "Setting up NuGet package provider..." "Muted"
                Install-PackageProvider -Name NuGet -MinimumVersion 2.8.5.201 -Scope CurrentUser -Force -ErrorAction Stop | Out-Null
            }
            $repo = Get-PSRepository -Name PSGallery -ErrorAction SilentlyContinue
            if ($repo -and $repo.InstallationPolicy -ne "Trusted") {
                Set-PSRepository -Name PSGallery -InstallationPolicy Trusted -ErrorAction SilentlyContinue
            }
            foreach ($m in $missing) {
                Write-Log "Installing $m (this may take a minute)..." "Info"
                Install-Module -Name $m -Repository PSGallery -Scope CurrentUser -Force -AllowClobber -ErrorAction Stop
            }
        } catch {
            Write-Log "Module installation failed: $($_.Exception.Message)" "Error"
            return $false
        }
    }

    foreach ($m in $required) {
        try {
            Import-Module -Name $m -ErrorAction Stop
        } catch {
            Write-Log "Failed to import module ${m}: $($_.Exception.Message)" "Error"
            return $false
        }
    }
    Write-Log "Microsoft Graph modules loaded." "Success"
    return $true
}

function Disconnect-TenantSafe {
    try { Disconnect-MgGraph -ErrorAction SilentlyContinue | Out-Null } catch {}
}

function Connect-TenantSession {
    param([hashtable]$Session)

    while ($true) {
        Write-Host ""
        $tenantInput = (Read-Host "Enter tenant domain (e.g. contoso.com) or Tenant ID (GUID), or 'X' to cancel").Trim()
        if ([string]::IsNullOrWhiteSpace($tenantInput)) {
            Write-Log "Tenant input cannot be empty." "Warn"
            continue
        }
        if ($tenantInput -match '^(x|exit|q|quit)$') {
            return $false
        }

        Disconnect-TenantSafe
        try {
            Write-Log "Connecting to Microsoft 365 ($tenantInput)..." "Info"
            Write-Log "A Microsoft sign-in window is opening - check your taskbar if you don't see it." "Warn"
            Connect-MgGraph -TenantId $tenantInput -Scopes "User.ReadWrite.All","Organization.Read.All" -ContextScope Process -ErrorAction Stop | Out-Null

            $org = Get-MgOrganization -ErrorAction Stop | Select-Object -First 1
            $ctx = Get-MgContext
            $dispName = if ($org -and $org.DisplayName) { $org.DisplayName } else { $tenantInput }
            $domObj = $null
            if ($org -and $org.VerifiedDomains) {
                $domObj = $org.VerifiedDomains | Where-Object { $_.IsDefault } | Select-Object -First 1
                if (-not $domObj) { $domObj = $org.VerifiedDomains | Where-Object { $_.IsInitial } | Select-Object -First 1 }
                if (-not $domObj) { $domObj = $org.VerifiedDomains | Select-Object -First 1 }
            }
            $primaryDomain = if ($domObj -and $domObj.Name) { $domObj.Name } else { $tenantInput }
            $tid = if ($ctx -and $ctx.TenantId) { $ctx.TenantId } elseif ($org) { $org.Id } else { $tenantInput }

            Write-Host ""
            Write-Host "  Connected Tenant : $dispName" -ForegroundColor Green
            Write-Host "  Primary Domain   : $primaryDomain" -ForegroundColor Green
            Write-Host "  Tenant ID        : $tid" -ForegroundColor DarkGray
            if ($ctx -and $ctx.Account) {
                Write-Host "  Signed In As     : $($ctx.Account)" -ForegroundColor Cyan
            }
            Write-Host ""

            if (Read-YesNoDefaultNo "Is this the exact tenant you want to manage? (y/N)") {
                $Session.TenantId = [string]$tid
                $Session.TenantName = [string]$dispName
                $Session.TenantDomain = [string]$primaryDomain
                $Session.Skus = $null
                $Session.PlanNameMap = @{}
                $Session.PlanIdToName = @{}
                return $true
            }

            Write-Log "Tenant rejected by operator. Disconnecting." "Warn"
            Disconnect-TenantSafe
        } catch {
            Write-Log "Connection failed: $($_.Exception.Message)" "Error"
            Disconnect-TenantSafe
            if (-not (Read-YesNoDefaultYes "Try another tenant? (Y/n)")) {
                return $false
            }
        }
    }
}

function Update-TenantSkus {
    param([hashtable]$Session)
    try {
        Write-Log "Fetching tenant SKUs..." "Info"
        $rawSkus = @(Get-MgSubscribedSku -All -ErrorAction Stop)
        if ($rawSkus.Count -eq 0) {
            Write-Log "No subscribed SKUs found in tenant." "Error"
            return $false
        }

        $skuList = [System.Collections.Generic.List[object]]::new()
        $idToName = @{}
        $skuPlanMaps = @{}

        foreach ($s in ($rawSkus | Sort-Object SkuPartNumber)) {
            $enabled = 0
            if ($s.PrepaidUnits -and $null -ne $s.PrepaidUnits.Enabled) { $enabled = [int]$s.PrepaidUnits.Enabled }
            $consumed = if ($null -ne $s.ConsumedUnits) { [int]$s.ConsumedUnits } else { 0 }
            $avail = $enabled - $consumed
            $capStatus = if ($s.CapabilityStatus) { [string]$s.CapabilityStatus } else { "Unknown" }

            $plans = @()
            $byName = @{}
            $byId = @{}
            if ($s.ServicePlans) {
                $plans = @($s.ServicePlans)
                foreach ($sp in $plans) {
                    $spId = [string]$sp.ServicePlanId
                    $spName = [string]$sp.ServicePlanName
                    if ($spName) { $byName[$spName] = $spId }
                    if ($spId) {
                        $byId[$spId] = $spName
                        if (-not $idToName.ContainsKey($spId)) { $idToName[$spId] = $spName }
                    }
                }
            }

            $skuIdStr = [string]$s.SkuId
            $skuPlanMaps[$skuIdStr] = @{ ByName = $byName; ById = $byId }
            $skuList.Add([PSCustomObject]@{
                SkuPartNumber    = [string]$s.SkuPartNumber
                SkuId            = $skuIdStr
                TotalUnits       = $enabled
                ConsumedUnits    = $consumed
                AvailableUnits   = $avail
                CapabilityStatus = $capStatus
                ServicePlans     = $plans
            })
        }

        $Session.Skus = $skuList
        $Session.PlanIdToName = $idToName
        $Session.SkuPlanMaps = $skuPlanMaps
        Write-Log "Loaded $($skuList.Count) SKU(s)." "Success"
        return $true
    } catch {
        Write-Log "Failed to retrieve SKUs: $($_.Exception.Message)" "Error"
        return $false
    }
}

function Select-SkuFromList {
    param(
        [hashtable]$Session,
        [string]$PromptTitle,
        [string]$ExcludeSkuId = ""
    )
    if (-not $Session.Skus) {
        if (-not (Update-TenantSkus -Session $Session)) { return $null }
    }

    Write-Host ""
    Write-Host "  $PromptTitle" -ForegroundColor Yellow
    $idxMap = @{}
    $i = 0
    foreach ($s in $Session.Skus) {
        $i++
        $idxMap[$i] = $s
        $friendly = Get-FriendlySkuName -SkuPartNumber $s.SkuPartNumber
        $nameCol = if ($friendly) { "$friendly [$($s.SkuPartNumber)]" } else { $s.SkuPartNumber }
        if ($nameCol.Length -gt 58) { $nameCol = $nameCol.Substring(0, 55) + "..." }
        $statusTag = if ($s.CapabilityStatus -ne "Enabled") { " | Status: $($s.CapabilityStatus)" } else { "" }
        $exclTag = if ($ExcludeSkuId -and $s.SkuId -eq $ExcludeSkuId) { " [PICKED TO REMOVE]" } else { "" }
        $line = ("  {0,2}) {1,-58} Free: {2,5} / {3,-5}{4}{5}" -f $i, $nameCol, $s.AvailableUnits, $s.TotalUnits, $statusTag, $exclTag)
        $c = if ($exclTag) { "DarkGray" } elseif ($s.CapabilityStatus -ne "Enabled" -or $s.AvailableUnits -le 0) { "Yellow" } else { "White" }
        Write-Host $line -ForegroundColor $c
    }

    while ($true) {
        $raw = (Read-Host "Enter number (or 'b' to go back)").Trim()
        if ([string]::IsNullOrWhiteSpace($raw) -or $raw -match '^(b|back)$') { return $null }
        [int]$num = 0
        if (-not [int]::TryParse($raw, [ref]$num) -or -not $idxMap.ContainsKey($num)) {
            Write-Log "Invalid selection. Enter 1-$($idxMap.Count) or 'b'." "Warn"
            continue
        }
        $picked = $idxMap[$num]
        if ($ExcludeSkuId -and $picked.SkuId -eq $ExcludeSkuId) {
            Write-Log "You cannot GIVE and TAKE AWAY the exact same license." "Warn"
            continue
        }
        return $picked
    }
}

function Get-UsersByHolders {
    param([string]$SkuId)
    $props = "Id,UserPrincipalName,AccountEnabled,UserType,UsageLocation,AssignedLicenses,LicenseAssignmentStates"
    Write-Log "Querying holders of SKU $SkuId (server-side filter)..." "Info"
    try {
        $filter = "assignedLicenses/any(x:x/skuId eq $SkuId)"
        $res = @(Get-MgUser -All -ConsistencyLevel eventual -CountVariable totalCount -Filter $filter -Property $props -ErrorAction Stop)
        return $res
    } catch {
        Write-Log "Server-side filter failed ($($_.Exception.Message)); falling back to full tenant query..." "Warn"
        $all = @(Get-MgUser -All -Property $props -ErrorAction Stop)
        $matched = [System.Collections.Generic.List[object]]::new()
        foreach ($u in $all) {
            if ($u.AssignedLicenses) {
                foreach ($al in $u.AssignedLicenses) {
                    if ([string]$al.SkuId -eq $SkuId) { $matched.Add($u); break }
                }
            }
        }
        return $matched.ToArray()
    }
}

function Get-UsersLackingSku {
    param([string]$SkuId)
    $props = "Id,UserPrincipalName,AccountEnabled,UserType,UsageLocation,AssignedLicenses,LicenseAssignmentStates"
    Write-Log "Querying active staff accounts (Members) lacking SKU $SkuId..." "Info"
    $all = @(Get-MgUser -All -Property $props -ErrorAction Stop)
    $matched = [System.Collections.Generic.List[object]]::new()
    foreach ($u in $all) {
        if ($u.AccountEnabled -ne $true -or $u.UserType -ne "Member") { continue }
        $hasIt = $false
        if ($u.AssignedLicenses) {
            foreach ($al in $u.AssignedLicenses) {
                if ([string]$al.SkuId -eq $SkuId) { $hasIt = $true; break }
            }
        }
        if (-not $hasIt) { $matched.Add($u) }
    }
    return $matched.ToArray()
}

function Get-UsersFromCsv {
    $props = "Id,UserPrincipalName,AccountEnabled,UserType,UsageLocation,AssignedLicenses,LicenseAssignmentStates"
    while ($true) {
        $rawPath = (Read-Host "Enter or drag-and-drop CSV path (needs a 'UserPrincipalName' column with user sign-in emails, or 'b' to go back)").Trim()
        if ([string]::IsNullOrWhiteSpace($rawPath) -or $rawPath -match '^(b|back)$') { return $null }
        $csvPath = $rawPath.Trim('"', "'")
        if (-not (Test-Path -LiteralPath $csvPath -PathType Leaf)) {
            Write-Log "File not found: $csvPath" "Warn"
            continue
        }
        try {
            $csvData = @(Import-Csv -LiteralPath $csvPath -ErrorAction Stop)
        } catch {
            Write-Log "Failed to read CSV: $($_.Exception.Message)" "Error"
            continue
        }
        if ($csvData.Count -eq 0) {
            Write-Log "CSV is empty." "Warn"
            continue
        }
        $cols = @($csvData[0].PSObject.Properties.Name)
        if ($cols -notcontains "UserPrincipalName") {
            Write-Log "CSV is missing the required 'UserPrincipalName' column (each user's M365 sign-in email)." "Error"
            continue
        }
        $hasLocCol = ($cols -contains "UsageLocation")

        $seen = [System.Collections.Generic.HashSet[string]]::new([StringComparer]::OrdinalIgnoreCase)
        $resolved = [System.Collections.Generic.List[object]]::new()
        $notFound = [System.Collections.Generic.List[object]]::new()

        $idx = 0
        foreach ($row in $csvData) {
            $idx++
            $upn = if ($null -ne $row.UserPrincipalName) { ([string]$row.UserPrincipalName).Trim() } else { "" }
            if ([string]::IsNullOrWhiteSpace($upn)) { continue }
            if (-not $seen.Add($upn)) { continue }

            $csvLoc = if ($hasLocCol -and $null -ne $row.UsageLocation) { ([string]$row.UsageLocation).Trim().ToUpperInvariant() } else { "" }

            try {
                $u = Get-MgUser -UserId $upn -Property $props -ErrorAction Stop
                $u | Add-Member -NotePropertyName "_CsvLocation" -NotePropertyValue $csvLoc -Force
                $resolved.Add($u)
                Write-Log "[$idx/$($csvData.Count)] Resolved: $upn" "Info"
            } catch {
                Write-Log "[$idx/$($csvData.Count)] NOT FOUND: $upn" "Warn"
                $notFound.Add([PSCustomObject]@{ UPN = $upn; Reason = $_.Exception.Message })
            }
        }

        return @{
            CsvPath  = $csvPath
            Users    = $resolved
            NotFound = $notFound
        }
    }
}

function Resolve-MissingLocationsInMemory {
    param(
        [System.Collections.Generic.List[object]]$Rows
    )
    $needPrompt = @($Rows | Where-Object { $_.Status -eq "PendingLoc" })
    if ($needPrompt.Count -eq 0) { return }

    Write-Host ""
    Write-Log "$($needPrompt.Count) Ready user(s) have no country code (UsageLocation) set in Microsoft 365." "Warn"
    Write-Host "  Microsoft requires a country on every account before it can hold a license." -ForegroundColor DarkGray
    Write-Host "  Common codes: US = United States, CA = Canada, GB = United Kingdom, AU = Australia" -ForegroundColor DarkGray
    $defaultCode = ""
    $perUser = $false

    while ($true) {
        $ans = (Read-Host "Enter a 2-letter country code for all of them (e.g. US, CA, GB), 'P' to enter per person, or Enter to skip them").Trim()
        if ([string]::IsNullOrWhiteSpace($ans)) {
            foreach ($r in $needPrompt) {
                $r.Status = "NoLocation"
                $r.Reason = "Missing UsageLocation (operator skipped)"
            }
            return
        }
        if ($ans -match '^(p|per)$') {
            $perUser = $true
            break
        }
        $chk = Test-UsageLocationCode -Code $ans
        if ($chk.Valid) {
            $defaultCode = $chk.Code
            break
        }
        Write-Log $chk.Message "Warn"
    }

    foreach ($r in $needPrompt) {
        if (-not $perUser) {
            $r.NeedsLocation = $true
            $r.NewLocation = $defaultCode
            $r.Status = "Ready"
            $r.Reason = "Ready (will set UsageLocation=$defaultCode)"
            continue
        }
        while ($true) {
            $uAns = (Read-Host "2-letter country code for $($r.UPN) (e.g. US, CA, GB, 'all:US' for the rest, or Enter to skip)").Trim()
            if ([string]::IsNullOrWhiteSpace($uAns)) {
                $r.Status = "NoLocation"
                $r.Reason = "Missing UsageLocation (skipped)"
                break
            }
            if ($uAns -match '^all:(.+)$') {
                $chk = Test-UsageLocationCode -Code $Matches[1]
                if ($chk.Valid) {
                    $defaultCode = $chk.Code
                    $perUser = $false
                    $r.NeedsLocation = $true
                    $r.NewLocation = $defaultCode
                    $r.Status = "Ready"
                    $r.Reason = "Ready (will set UsageLocation=$defaultCode)"
                    break
                }
                Write-Log $chk.Message "Warn"
                continue
            }
            $chk = Test-UsageLocationCode -Code $uAns
            if ($chk.Valid) {
                $r.NeedsLocation = $true
                $r.NewLocation = $chk.Code
                $r.Status = "Ready"
                $r.Reason = "Ready (will set UsageLocation=$($chk.Code))"
                break
            }
            Write-Log $chk.Message "Warn"
        }
    }
}

function Test-UserDataAtRisk {
    param(
        [hashtable]$Session,
        $User,
        $TakeSku,
        $GiveSku
    )
    if (-not $TakeSku) { return @{ AtRisk = $false; Reason = "" } }

    # Determine which active Exchange/SharePoint plans user currently gets from TakeSku
    $disabledOnTake = @{}
    if ($User.AssignedLicenses) {
        foreach ($al in $User.AssignedLicenses) {
            if ([string]$al.SkuId -eq $TakeSku.SkuId -and $al.DisabledPlans) {
                foreach ($dp in $al.DisabledPlans) { $disabledOnTake[[string]$dp] = $true }
            }
        }
    }

    $losesExo = $false
    $losesSpo = $false
    if ($TakeSku.ServicePlans) {
        foreach ($sp in $TakeSku.ServicePlans) {
            $spId = [string]$sp.ServicePlanId
            if ($disabledOnTake.ContainsKey($spId)) { continue }
            $spName = [string]$sp.ServicePlanName
            if ($spName -like "EXCHANGE_*") { $losesExo = $true }
            if ($spName -like "SHAREPOINT*") { $losesSpo = $true }
        }
    }
    if (-not $losesExo -and -not $losesSpo) { return @{ AtRisk = $false; Reason = "" } }

    # Collect post-action SKU IDs (existing minus TakeSku, plus GiveSku if Swap)
    $postSkuIds = [System.Collections.Generic.HashSet[string]]::new([StringComparer]::OrdinalIgnoreCase)
    if ($User.AssignedLicenses) {
        foreach ($al in $User.AssignedLicenses) {
            $sid = [string]$al.SkuId
            if ($sid -ne $TakeSku.SkuId) { [void]$postSkuIds.Add($sid) }
        }
    }
    if ($GiveSku) { [void]$postSkuIds.Add($GiveSku.SkuId) }

    $skuById = @{}
    foreach ($s in $Session.Skus) { $skuById[$s.SkuId] = $s }

    $stillHasExo = $false
    $stillHasSpo = $false
    foreach ($sid in $postSkuIds) {
        if (-not $skuById.ContainsKey($sid)) { continue }
        foreach ($sp in $skuById[$sid].ServicePlans) {
            $spName = [string]$sp.ServicePlanName
            if ($spName -like "EXCHANGE_*") { $stillHasExo = $true }
            if ($spName -like "SHAREPOINT*") { $stillHasSpo = $true }
        }
    }

    $risks = @()
    if ($losesExo -and -not $stillHasExo) { $risks += "Email (Exchange mailbox)" }
    if ($losesSpo -and -not $stillHasSpo) { $risks += "OneDrive / SharePoint" }
    if ($risks.Count -gt 0) {
        return @{ AtRisk = $true; Reason = ("Loses ALL " + ($risks -join " & ") + " access") }
    }
    return @{ AtRisk = $false; Reason = "" }
}

function Get-MappedDisabledPlans {
    param(
        [hashtable]$Session,
        $User,
        $TakeSku,
        $GiveSku
    )
    if (-not $TakeSku -or -not $GiveSku) { return @() }
    $oldDisabledIds = @()
    if ($User.AssignedLicenses) {
        foreach ($al in $User.AssignedLicenses) {
            if ([string]$al.SkuId -eq $TakeSku.SkuId -and $al.DisabledPlans) {
                $oldDisabledIds = @($al.DisabledPlans | ForEach-Object { [string]$_ })
                break
            }
        }
    }
    if ($oldDisabledIds.Count -eq 0) { return @() }

    $takeMap = $Session.SkuPlanMaps[$TakeSku.SkuId]
    $giveMap = $Session.SkuPlanMaps[$GiveSku.SkuId]
    if (-not $takeMap -or -not $giveMap) { return @() }

    $mapped = [System.Collections.Generic.List[string]]::new()
    foreach ($oldId in $oldDisabledIds) {
        $planName = $takeMap.ById[$oldId]
        if (-not $planName) { $planName = $Session.PlanIdToName[$oldId] }
        if ($planName -and $giveMap.ByName.ContainsKey($planName)) {
            $newId = $giveMap.ByName[$planName]
            if (-not $mapped.Contains($newId)) { $mapped.Add($newId) }
        } elseif ($giveMap.ById.ContainsKey($oldId)) {
            if (-not $mapped.Contains($oldId)) { $mapped.Add($oldId) }
        }
    }
    return $mapped.ToArray()
}

function Get-RiskTier {
    param([hashtable]$Plan)
    $readyRows = @($Plan.Rows | Where-Object { $_.Status -eq "Ready" })
    $readyCount = $readyRows.Count
    if ($readyCount -eq 0) { return "T0" }

    $hasLocWrites = (@($readyRows | Where-Object { $_.NeedsLocation }).Count -gt 0)
    $hasDataAtRisk = (@($readyRows | Where-Object { $_.DataAtRisk }).Count -gt 0)

    if ($hasDataAtRisk -or ($Plan.Action -eq "Remove" -and $Plan.ScopeType -eq "AllHolders")) {
        return "T4"
    }
    if ($Plan.Action -eq "Remove" -or ($Plan.Action -eq "Swap" -and $readyCount -gt 10) -or ($Plan.Action -eq "Add" -and $readyCount -gt 100)) {
        return "T3"
    }
    if ($hasLocWrites -or ($Plan.Action -eq "Swap") -or ($Plan.Action -eq "Add" -and $readyCount -gt 10)) {
        return "T2"
    }
    return "T1"
}

function New-LicensePlan {
    param(
        [hashtable]$Session,
        [ValidateSet("Add","Swap","Remove")][string]$Action
    )

    Show-TenantBanner -Session $Session
    Write-Host "  ACTION: $($Action.ToUpper())" -ForegroundColor Cyan

    $takeSku = $null
    $giveSku = $null
    $preserveDisabled = $true
    $swapMissingPolicy = "Skip"

    if ($Action -in @("Swap","Remove")) {
        $takeSku = Select-SkuFromList -Session $Session -PromptTitle "Select License to TAKE AWAY (current/old license):"
        if (-not $takeSku) { return $null }
    }
    if ($Action -in @("Add","Swap")) {
        $excl = if ($takeSku) { $takeSku.SkuId } else { "" }
        $giveSku = Select-SkuFromList -Session $Session -PromptTitle "Select License to GIVE (new/assigned license):" -ExcludeSkuId $excl
        if (-not $giveSku) { return $null }

        $giveLabel = Format-SkuLabel $giveSku
        if ($giveSku.CapabilityStatus -ne "Enabled") {
            Write-Log "WARNING: $giveLabel status is '$($giveSku.CapabilityStatus)' (expired, suspended, or in grace period). Assigning it may fail or stop working." "Warn"
            if (-not (Read-YesNoDefaultNo "Continue anyway with this non-Enabled license? (y/N)")) { return $null }
        }
    }

    $giveLabel = Format-SkuLabel $giveSku
    $takeLabel = Format-SkuLabel $takeSku

    if ($Action -eq "Swap") {
        $preserveDisabled = Read-YesNoDefaultYes "If a user currently has specific apps turned off (like Teams or Exchange disabled), keep those same apps turned off in ${giveLabel}? (Y/n - press Enter for Yes)"
    }

    # Scope Selection
    Write-Host ""
    Write-Host "  Select who to apply this to:" -ForegroundColor Yellow
    if ($Action -eq "Add") {
        Write-Host "  1) CSV file (recommended - supply 'UserPrincipalName' column of sign-in emails)" -ForegroundColor White
        Write-Host "  2) All active staff accounts (Members) who do NOT already have $giveLabel" -ForegroundColor White
    } else {
        Write-Host "  1) Everyone currently holding $takeLabel" -ForegroundColor White
        Write-Host "  2) CSV file (supply 'UserPrincipalName' column of sign-in emails)" -ForegroundColor White
    }

    $scopeChoice = (Read-Host "Choose 1 or 2 (or 'b' to go back)").Trim()
    if ([string]::IsNullOrWhiteSpace($scopeChoice) -or $scopeChoice -match '^(b|back)$') { return $null }
    if ($scopeChoice -notmatch '^[12]$') {
        Write-Log "Invalid scope selection." "Warn"
        return $null
    }

    $scopeType = ""
    $scopeLabel = ""
    $rawUsers = $null
    $notFoundRows = @()

    try {
        if ($Action -eq "Add" -and $scopeChoice -eq "1") {
            $csvRes = Get-UsersFromCsv
            if (-not $csvRes) { return $null }
            $scopeType = "Csv"
            $scopeLabel = "CSV: $($csvRes.CsvPath)"
            $rawUsers = $csvRes.Users
            $notFoundRows = $csvRes.NotFound
        } elseif ($Action -eq "Add" -and $scopeChoice -eq "2") {
            $scopeType = "LackingSku"
            $scopeLabel = "All active staff lacking $giveLabel"
            $rawUsers = @(Get-UsersLackingSku -SkuId $giveSku.SkuId)
        } elseif ($Action -in @("Swap","Remove") -and $scopeChoice -eq "1") {
            $scopeType = "AllHolders"
            $scopeLabel = "All holders of $takeLabel"
            $rawUsers = @(Get-UsersByHolders -SkuId $takeSku.SkuId)
        } else {
            $csvRes = Get-UsersFromCsv
            if (-not $csvRes) { return $null }
            $scopeType = "Csv"
            $scopeLabel = "CSV: $($csvRes.CsvPath)"
            $rawUsers = $csvRes.Users
            $notFoundRows = $csvRes.NotFound
        }
    } catch {
        Write-Log "Failed to load user scope: $($_.Exception.Message)" "Error"
        return $null
    }

    if ($Action -eq "Swap" -and $scopeType -eq "Csv") {
        if (Read-YesNoDefaultNo "If a CSV user does NOT have $takeLabel, give $giveLabel anyway? (y/N; default skips them)") {
            $swapMissingPolicy = "AddAnyway"
        }
    }

    $rows = [System.Collections.Generic.List[object]]::new()

    foreach ($nf in $notFoundRows) {
        $rows.Add([PSCustomObject]@{
            UPN                  = $nf.UPN
            Id                   = ""
            Status               = "NotFound"
            Reason               = "User not found in tenant"
            NeedsLocation        = $false
            NewLocation          = ""
            DataAtRisk           = $false
            GroupManaged         = $false
            GroupIds             = ""
            DisabledPlansToApply = @()
            ActionEffective      = $Action
            UserObj              = $null
        })
    }

    foreach ($u in $rawUsers) {
        $upn = [string]$u.UserPrincipalName
        $assignedIds = @()
        if ($u.AssignedLicenses) {
            foreach ($al in $u.AssignedLicenses) { $assignedIds += [string]$al.SkuId }
        }
        $hasGive = if ($giveSku) { $assignedIds -contains $giveSku.SkuId } else { $false }
        $hasTake = if ($takeSku) { $assignedIds -contains $takeSku.SkuId } else { $false }

        $row = [PSCustomObject]@{
            UPN                  = $upn
            Id                   = [string]$u.Id
            Status               = "Ready"
            Reason               = "Ready"
            NeedsLocation        = $false
            NewLocation          = ""
            DataAtRisk           = $false
            GroupManaged         = $false
            GroupIds             = ""
            DisabledPlansToApply = @()
            ActionEffective      = $Action
            UserObj              = $u
        }

        if ($u.UserType -eq "Guest") {
            $row.Status = "Guest"
            $row.Reason = "Guest account skipped"
            $rows.Add($row); continue
        }

        if ($Action -in @("Add","Swap") -and $u.AccountEnabled -ne $true) {
            $row.Status = "Disabled"
            $row.Reason = "Disabled account skipped"
            $rows.Add($row); continue
        }

        if ($Action -eq "Add") {
            if ($hasGive) {
                $row.Status = "AlreadyDone"
                $row.Reason = "Already has $($giveSku.SkuPartNumber)"
                $rows.Add($row); continue
            }
        } elseif ($Action -eq "Remove") {
            if (-not $hasTake) {
                $row.Status = "AlreadyDone"
                $row.Reason = "Does not have $($takeSku.SkuPartNumber)"
                $rows.Add($row); continue
            }
        } elseif ($Action -eq "Swap") {
            if ($hasGive -and -not $hasTake) {
                $row.Status = "AlreadyDone"
                $row.Reason = "Already swapped"
                $rows.Add($row); continue
            }
            if (-not $hasTake) {
                if ($swapMissingPolicy -eq "AddAnyway") {
                    $row.ActionEffective = "Add"
                    $row.Reason = "Missing old SKU; will add $($giveSku.SkuPartNumber)"
                } else {
                    $row.Status = "MissingRemoveSku"
                    $row.Reason = "Does not hold $($takeSku.SkuPartNumber)"
                    $rows.Add($row); continue
                }
            }
            if ($hasGive -and $hasTake) {
                $row.ActionEffective = "Remove"
                $row.Reason = "Already holds $($giveSku.SkuPartNumber); will remove $($takeSku.SkuPartNumber)"
            }
        }

        # Group-based licensing check when removing TakeSku
        if ($takeSku -and $row.ActionEffective -in @("Swap","Remove")) {
            $statesForTake = @()
            if ($u.LicenseAssignmentStates) {
                $statesForTake = @($u.LicenseAssignmentStates | Where-Object { [string]$_.SkuId -eq $takeSku.SkuId })
            }
            if ($statesForTake.Count -gt 0) {
                $groupEntries = @($statesForTake | Where-Object { -not [string]::IsNullOrWhiteSpace([string]$_.AssignedByGroup) })
                $directEntries = @($statesForTake | Where-Object { [string]::IsNullOrWhiteSpace([string]$_.AssignedByGroup) })
                if ($groupEntries.Count -gt 0 -and $directEntries.Count -eq 0) {
                    $row.GroupManaged = $true
                    $row.GroupIds = (@($groupEntries | ForEach-Object { [string]$_.AssignedByGroup } | Select-Object -Unique) -join ";")
                    $row.Status = "GroupManaged"
                    $row.Reason = "Inherited from group(s): $($row.GroupIds)"
                    $rows.Add($row); continue
                }
            }
        }

        # Data-at-risk check for Remove / Swap
        if ($row.ActionEffective -in @("Swap","Remove")) {
            $effectiveGive = if ($row.ActionEffective -eq "Swap") { $giveSku } else { $null }
            $risk = Test-UserDataAtRisk -Session $Session -User $u -TakeSku $takeSku -GiveSku $effectiveGive
            if ($risk.AtRisk) {
                $row.DataAtRisk = $true
                $row.Reason = "DATA AT RISK: $($risk.Reason)"
            }
        }

        # DisabledPlans mapping for Swap
        if ($row.ActionEffective -eq "Swap" -and $preserveDisabled) {
            $row.DisabledPlansToApply = Get-MappedDisabledPlans -Session $Session -User $u -TakeSku $takeSku -GiveSku $giveSku
        }

        # UsageLocation check (in-memory only!)
        if ($row.ActionEffective -in @("Add","Swap") -and [string]::IsNullOrWhiteSpace([string]$u.UsageLocation)) {
            $csvLoc = if ($u.PSObject.Properties["_CsvLocation"]) { [string]$u._CsvLocation } else { "" }
            if ($csvLoc) {
                $chk = Test-UsageLocationCode -Code $csvLoc
                if ($chk.Valid) {
                    $row.NeedsLocation = $true
                    $row.NewLocation = $chk.Code
                    $row.Reason = "$($row.Reason) | CSV UsageLocation=$($chk.Code)"
                } else {
                    Write-Log "Invalid CSV UsageLocation '$csvLoc' for ${upn}: $($chk.Message)" "Warn"
                    $row.Status = "PendingLoc"
                }
            } else {
                $row.Status = "PendingLoc"
            }
        }

        $rows.Add($row)
    }

    Resolve-MissingLocationsInMemory -Rows $rows

    $plan = @{
        Tenant                = @{ Id = $Session.TenantId; Name = $Session.TenantName; Domain = $Session.TenantDomain }
        Action                = $Action
        GiveSku               = $giveSku
        TakeSku               = $takeSku
        ScopeType             = $scopeType
        ScopeLabel            = $scopeLabel
        PreserveDisabledPlans = $preserveDisabled
        Rows                  = $rows
        Tier                  = "T0"
        BuiltAt               = Get-Date
        PlanCsvPath           = ""
    }
    $plan.Tier = Get-RiskTier -Plan $plan
    return $plan
}

function Export-PlanReport {
    param([hashtable]$Plan)
    $safeDom = ($Plan.Tenant.Domain -replace '[^a-zA-Z0-9\.-]', '_')
    $file = Join-Path $script:ReportFolder ("Plan_{0}_{1}_{2:yyyyMMdd_HHmmss}.csv" -f $safeDom, $Plan.Action.ToUpper(), (Get-Date))
    $exportRows = foreach ($r in $Plan.Rows) {
        [PSCustomObject]@{
            Tenant          = $Plan.Tenant.Domain
            Action          = $r.ActionEffective
            UPN             = $r.UPN
            Status          = $r.Status
            Reason          = $r.Reason
            NeedsLocation   = $r.NeedsLocation
            NewLocation     = $r.NewLocation
            DataAtRisk      = $r.DataAtRisk
            GroupManaged    = $r.GroupManaged
            GroupIds        = $r.GroupIds
            DisabledPlansN  = @($r.DisabledPlansToApply).Count
        }
    }
    try {
        $exportRows | Export-Csv -Path $file -NoTypeInformation -Encoding UTF8 -ErrorAction Stop
        $Plan.PlanCsvPath = $file
    } catch {
        Write-Log "Could not write plan CSV: $($_.Exception.Message)" "Warn"
    }
}

function Show-PlanReviewScreen {
    param([hashtable]$Plan)

    $Plan.Tier = Get-RiskTier -Plan $Plan
    $readyList      = @($Plan.Rows | Where-Object { $_.Status -eq "Ready" })
    $alreadyList    = @($Plan.Rows | Where-Object { $_.Status -eq "AlreadyDone" })
    $groupList      = @($Plan.Rows | Where-Object { $_.Status -eq "GroupManaged" })
    $disabledList   = @($Plan.Rows | Where-Object { $_.Status -eq "Disabled" })
    $guestList      = @($Plan.Rows | Where-Object { $_.Status -eq "Guest" })
    $missingOldList = @($Plan.Rows | Where-Object { $_.Status -eq "MissingRemoveSku" })
    $noLocList      = @($Plan.Rows | Where-Object { $_.Status -eq "NoLocation" })
    $notFoundList   = @($Plan.Rows | Where-Object { $_.Status -eq "NotFound" })
    $exceedList     = @($Plan.Rows | Where-Object { $_.Status -eq "WouldExceedSeats" })
    $locFixList     = @($readyList | Where-Object { $_.NeedsLocation })
    $riskList       = @($readyList | Where-Object { $_.DataAtRisk })

    $giveNeeded = @($readyList | Where-Object { $_.ActionEffective -in @("Add","Swap") }).Count
    $takeFreed  = @($readyList | Where-Object { $_.ActionEffective -in @("Swap","Remove") }).Count

    $seatShortage = $false
    $shortBy = 0
    if ($Plan.GiveSku -and $giveNeeded -gt $Plan.GiveSku.AvailableUnits) {
        $seatShortage = $true
        $shortBy = $giveNeeded - $Plan.GiveSku.AvailableUnits
    }

    Show-TenantBanner -Session @{ TenantId=$Plan.Tenant.Id; TenantName=$Plan.Tenant.Name; TenantDomain=$Plan.Tenant.Domain }

    $giveLabel = Format-SkuLabel $Plan.GiveSku
    $takeLabel = Format-SkuLabel $Plan.TakeSku
    $summaryAction = switch ($Plan.Action) {
        "Add"    { "GIVE: $giveLabel" }
        "Remove" { "TAKE AWAY: $takeLabel" }
        "Swap"   { "TAKE AWAY: $takeLabel  ->  GIVE: $giveLabel" }
    }
    Write-Host " ACTION  $($Plan.Action.ToUpper())   $summaryAction" -ForegroundColor Cyan
    Write-Host " SCOPE   $($Plan.ScopeLabel)" -ForegroundColor DarkGray
    Write-Host " ----------------------------------------------------------------------" -ForegroundColor DarkGray
    Write-Host ("  Ready to execute ................. {0}" -f $readyList.Count) -ForegroundColor $(if ($readyList.Count -gt 0) { "Green" } else { "Yellow" })
    if ($alreadyList.Count -gt 0)    { Write-Host ("  Already done (skip) .............. {0}" -f $alreadyList.Count) -ForegroundColor DarkGray }
    if ($groupList.Count -gt 0)      { Write-Host ("  Group-managed (skip) ............. {0}   (assigned via security group - edit group in Entra)" -f $groupList.Count) -ForegroundColor Yellow }
    if ($disabledList.Count -gt 0)   { Write-Host ("  Disabled accounts (skip) ......... {0}" -f $disabledList.Count) -ForegroundColor DarkGray }
    if ($guestList.Count -gt 0)      { Write-Host ("  Guest accounts (skip) ............ {0}" -f $guestList.Count) -ForegroundColor DarkGray }
    if ($missingOldList.Count -gt 0) { Write-Host ("  Missing old license (skip) ....... {0}" -f $missingOldList.Count) -ForegroundColor DarkGray }
    if ($noLocList.Count -gt 0)      { Write-Host ("  No country code (skip) ........... {0}" -f $noLocList.Count) -ForegroundColor Yellow }
    if ($notFoundList.Count -gt 0)   { Write-Host ("  Not found in tenant (skip) ....... {0}" -f $notFoundList.Count) -ForegroundColor Red }
    if ($exceedList.Count -gt 0)     { Write-Host ("  Capped by seat limit (skip) ...... {0}" -f $exceedList.Count) -ForegroundColor Yellow }
    if ($locFixList.Count -gt 0)     { Write-Host ("  Will set country code ............ {0}" -f $locFixList.Count) -ForegroundColor Yellow }
    if ($riskList.Count -gt 0)       { Write-Host ("  DATA AT RISK (Email/OneDrive) .... {0}" -f $riskList.Count) -ForegroundColor Red }

    if ($Plan.GiveSku) {
        $afterGive = $Plan.GiveSku.AvailableUnits - $giveNeeded
        $seatColor = if ($seatShortage) { "Red" } else { "Cyan" }
        Write-Host ("  Seats GIVE  ({0}) : Free {1} -> After {2}" -f $Plan.GiveSku.SkuPartNumber, $Plan.GiveSku.AvailableUnits, $afterGive) -ForegroundColor $seatColor
    }
    if ($Plan.TakeSku) {
        Write-Host ("  Seats FREED ({0}) : +{1}" -f $Plan.TakeSku.SkuPartNumber, $takeFreed) -ForegroundColor Cyan
    }

    if ($seatShortage) {
        Write-Host "  [!] SEAT SHORTAGE: Need $giveNeeded seat(s), only $($Plan.GiveSku.AvailableUnits) free (short by $shortBy)." -ForegroundColor Red
    }

    $tierColor = switch ($Plan.Tier) {
        "T4" { "Red" }
        "T3" { "Red" }
        "T2" { "Yellow" }
        default { "Cyan" }
    }
    Write-Host ("  Risk Tier ........................ {0}" -f $Plan.Tier) -ForegroundColor $tierColor
    if ($Plan.PlanCsvPath) {
        Write-Host ("  Dry-Run Plan CSV ................. {0}" -f $Plan.PlanCsvPath) -ForegroundColor DarkGray
    }
    Write-Host " ----------------------------------------------------------------------" -ForegroundColor DarkGray

    if ($readyList.Count -gt 0) {
        $preview = @($readyList | Select-Object -First 10)
        Write-Host "  Sample Ready Users ($($preview.Count) of $($readyList.Count)):" -ForegroundColor White
        foreach ($p in $preview) {
            $tag = if ($p.DataAtRisk) { " [DATA AT RISK]" } elseif ($p.NeedsLocation) { " [Loc->$($p.NewLocation)]" } else { "" }
            Write-Host ("    - {0}{1}" -f $p.UPN, $tag) -ForegroundColor $(if ($p.DataAtRisk) { "Red" } else { "Gray" })
        }
    }

    return @{
        ReadyCount   = $readyList.Count
        GiveNeeded   = $giveNeeded
        SeatShortage = $seatShortage
        DataAtRisk   = $riskList.Count
    }
}

function Confirm-TieredExecution {
    param([hashtable]$Plan)

    $readyRows = @($Plan.Rows | Where-Object { $_.Status -eq "Ready" })
    $n = $readyRows.Count
    $riskCount = @($readyRows | Where-Object { $_.DataAtRisk }).Count
    $tier = $Plan.Tier

    Show-TenantBanner -Session @{ TenantId=$Plan.Tenant.Id; TenantName=$Plan.Tenant.Name; TenantDomain=$Plan.Tenant.Domain }
    Write-Host (" CONFIRMATION GATE | TIER: {0} | ACTION: {1} | AFFECTED: {2} user(s)" -f $tier, $Plan.Action.ToUpper(), $n) -ForegroundColor Yellow
    Write-Host ""

    $giveLabel = Format-SkuLabel $Plan.GiveSku
    $takeLabel = Format-SkuLabel $Plan.TakeSku

    # T1
    $verbPhrase = switch ($Plan.Action) {
        "Add"    { "give $giveLabel to" }
        "Remove" { "take away $takeLabel from" }
        "Swap"   { "swap $takeLabel -> $giveLabel for" }
    }
    if (-not (Read-YesNoDefaultNo "Ready to $verbPhrase $n user(s) in $($Plan.Tenant.Name)? (y/N)")) {
        return $false
    }
    if ($tier -eq "T1") { return $true }

    # T2
    if (-not (Read-YesNoDefaultNo "Confirm live changes: this will modify $n production user account(s) in $($Plan.Tenant.Name). Continue? (y/N)")) {
        return $false
    }
    if ($tier -eq "T2") { return $true }

    # T3
    Write-Host ""
    Write-Host "HIGH-IMPACT ACTION in $($Plan.Tenant.Name) ($n user(s) affected)." -ForegroundColor Red
    $typedDomain = (Read-Host "Type the exact tenant domain ($($Plan.Tenant.Domain)) to confirm").Trim()
    if ($typedDomain -ne $Plan.Tenant.Domain -and $typedDomain.ToLowerInvariant() -ne $Plan.Tenant.Domain.ToLowerInvariant()) {
        Write-Log "Domain did not match '$($Plan.Tenant.Domain)'. Returning to plan review." "Warn"
        return $false
    }
    if ($tier -eq "T3") { return $true }

    # T4
    Write-Host ""
    Write-Host "CRITICAL CONFIRMATION REQUIRED" -ForegroundColor Red
    if ($riskCount -gt 0) {
        Write-Host "WARNING: $riskCount user(s) will lose ALL Email (Exchange) and/or OneDrive/SharePoint access." -ForegroundColor Red
        Write-Host "Removing this access starts Microsoft's ~30-day countdown before mailbox/OneDrive data is deleted ($n total affected)." -ForegroundColor Red
    } else {
        Write-Host "WARNING: This runs a bulk $($Plan.Action.ToUpper()) across ALL $n holders in $($Plan.Tenant.Domain)." -ForegroundColor Red
    }
    $verbToken = switch ($Plan.Action) { "Swap" { "SWAP" } "Remove" { "REMOVE" } default { "ADD" } }
    $expectedToken = "$verbToken $n"
    $typedToken = (Read-Host "Type '$expectedToken' exactly to run live changes").Trim()
    if ($typedToken -cne $expectedToken) {
        Write-Log "Confirmation token mismatch (expected '$expectedToken'). Returning to plan review." "Warn"
        return $false
    }
    return $true
}

function Get-RetryDelaySeconds {
    param($Exception, [int]$Attempt)
    try {
        $respHeaders = $null
        if ($Exception.PSObject.Properties["ResponseHeaders"]) { $respHeaders = $Exception.ResponseHeaders }
        elseif ($Exception.InnerException -and $Exception.InnerException.PSObject.Properties["ResponseHeaders"]) {
            $respHeaders = $Exception.InnerException.ResponseHeaders
        }
        if ($respHeaders) {
            foreach ($k in $respHeaders.Keys) {
                if ($k -match '^Retry-After$') {
                    $val = @($respHeaders[$k])[0]
                    [int]$sec = 0
                    if ([int]::TryParse([string]$val, [ref]$sec) -and $sec -gt 0) { return [Math]::Min($sec, 120) }
                }
            }
        }
    } catch {}
    return [int][Math]::Pow(2, $Attempt) # 2, 4, 8 seconds
}

function Invoke-MgWithRetry {
    param([scriptblock]$Operation)
    $maxAttempts = 4
    for ($attempt = 1; $attempt -le $maxAttempts; $attempt++) {
        try {
            return (& $Operation)
        } catch {
            $msg = $_.Exception.Message
            $isTransient = ($msg -match '(429|503|504|TooManyRequests|Too Many Requests|ServiceUnavailable|GatewayTimeout|timed out|throttle)')
            if (-not $isTransient -or $attempt -eq $maxAttempts) {
                throw
            }
            $delay = Get-RetryDelaySeconds -Exception $_.Exception -Attempt $attempt
            Write-Log "Graph API throttled/transient error (attempt $attempt/$maxAttempts). Retrying in ${delay}s..." "Warn"
            Start-Sleep -Seconds $delay
        }
    }
}

function Invoke-GraphWrite {
    param(
        [ValidateSet("DryRun","Live")][string]$Mode,
        [scriptblock]$WriteAction
    )
    if ($Mode -ne "Live") {
        throw "SAFETY GUARD VIOLATION: Attempted Graph write while Mode='$Mode'."
    }
    return (Invoke-MgWithRetry -Operation $WriteAction)
}

function Export-RollbackSnapshot {
    param([hashtable]$Plan)
    $safeDom = ($Plan.Tenant.Domain -replace '[^a-zA-Z0-9\.-]', '_')
    $file = Join-Path $script:ReportFolder ("Snapshot_{0}_{1}_{2:yyyyMMdd_HHmmss}.csv" -f $safeDom, $Plan.Action.ToUpper(), (Get-Date))
    $readyRows = @($Plan.Rows | Where-Object { $_.Status -eq "Ready" })
    $snapRows = foreach ($r in $readyRows) {
        $u = $r.UserObj
        $licJson = if ($u -and $u.AssignedLicenses) {
            ($u.AssignedLicenses | Select-Object SkuId, DisabledPlans | ConvertTo-Json -Compress -Depth 4)
        } else { "[]" }
        [PSCustomObject]@{
            SnapshotAt       = (Get-Date -Format "o")
            TenantId         = $Plan.Tenant.Id
            TenantDomain     = $Plan.Tenant.Domain
            UserId           = $r.Id
            UPN              = $r.UPN
            UsageLocation    = if ($u) { [string]$u.UsageLocation } else { "" }
            AssignedLicenses = $licJson
        }
    }
    $snapRows | Export-Csv -Path $file -NoTypeInformation -Encoding UTF8 -ErrorAction Stop
    if (-not (Test-Path -LiteralPath $file)) {
        throw "Rollback snapshot verification failed: $file was not created."
    }
    return $file
}

function Invoke-LivePlanExecution {
    param(
        [hashtable]$Session,
        [hashtable]$Plan
    )

    # Staleness and live seat re-check
    $ageMinutes = ((Get-Date) - $Plan.BuiltAt).TotalMinutes
    if ($ageMinutes -gt 15) {
        Write-Log ("Plan is {0:N0} minutes old." -f $ageMinutes) "Warn"
        if (-not (Read-YesNoDefaultNo "Plan may be stale. Execute anyway without rebuilding? (y/N)")) {
            return $false
        }
    }

    if ($Plan.GiveSku) {
        if (-not (Update-TenantSkus -Session $Session)) { return $false }
        $liveSku = $Session.Skus | Where-Object { $_.SkuId -eq $Plan.GiveSku.SkuId } | Select-Object -First 1
        $giveNeeded = @($Plan.Rows | Where-Object { $_.Status -eq "Ready" -and $_.ActionEffective -in @("Add","Swap") }).Count
        if (-not $liveSku -or $giveNeeded -gt $liveSku.AvailableUnits) {
            $liveAvail = if ($liveSku) { $liveSku.AvailableUnits } else { 0 }
            Write-Log "Live seat check failed: need $giveNeeded, available $liveAvail. Rebuild plan." "Error"
            return $false
        }
    }

    # Export rollback snapshot BEFORE first write
    try {
        $snapshotPath = Export-RollbackSnapshot -Plan $Plan
        Write-Log "Rollback snapshot saved: $snapshotPath" "Success"
    } catch {
        Write-Log "Aborted before writes: could not save rollback snapshot - $($_.Exception.Message)" "Error"
        return $false
    }

    $results = [System.Collections.Generic.List[object]]::new()
    $okCount = 0
    $failCount = 0
    $skipCount = 0

    $readyTotal = @($Plan.Rows | Where-Object { $_.Status -eq "Ready" }).Count
    $stepIdx = 0

    foreach ($r in $Plan.Rows) {
        if ($r.Status -ne "Ready") {
            $skipCount++
            $results.Add([PSCustomObject]@{
                UPN     = $r.UPN
                Action  = $r.ActionEffective
                Result  = "Skipped"
                Message = "$($r.Status): $($r.Reason)"
            })
            continue
        }

        $stepIdx++
        Write-Log "[$stepIdx/$readyTotal] $($r.ActionEffective.ToUpper()) -> $($r.UPN)" "Info"

        # Step 1: Update UsageLocation if needed
        if ($r.NeedsLocation -and $r.NewLocation) {
            try {
                Invoke-GraphWrite -Mode "Live" -WriteAction {
                    Update-MgUser -UserId $r.Id -UsageLocation $r.NewLocation -ErrorAction Stop
                } | Out-Null
                Write-Log "  Set UsageLocation=$($r.NewLocation)" "Success"
            } catch {
                $failCount++
                $msg = "UsageLocation update failed: $($_.Exception.Message)"
                Write-Log "  $msg" "Error"
                $results.Add([PSCustomObject]@{ UPN=$r.UPN; Action=$r.ActionEffective; Result="Failed"; Message=$msg })
                continue
            }
        }

        # Step 2: Atomic license update
        $addList = @()
        $remList = @()
        if ($r.ActionEffective -in @("Add","Swap") -and $Plan.GiveSku) {
            $addEntry = @{ SkuId = $Plan.GiveSku.SkuId }
            if ($r.DisabledPlansToApply -and @($r.DisabledPlansToApply).Count -gt 0) {
                $addEntry["DisabledPlans"] = @($r.DisabledPlansToApply)
            }
            $addList = @($addEntry)
        }
        if ($r.ActionEffective -in @("Swap","Remove") -and $Plan.TakeSku) {
            $remList = @($Plan.TakeSku.SkuId)
        }

        try {
            Invoke-GraphWrite -Mode "Live" -WriteAction {
                Set-MgUserLicense -UserId $r.Id -AddLicenses $addList -RemoveLicenses $remList -ErrorAction Stop | Out-Null
            }
            $okCount++
            $detail = switch ($r.ActionEffective) {
                "Add"    { "Gave $($Plan.GiveSku.SkuPartNumber)" }
                "Remove" { "Took away $($Plan.TakeSku.SkuPartNumber)" }
                "Swap"   { "Swapped $($Plan.TakeSku.SkuPartNumber) -> $($Plan.GiveSku.SkuPartNumber)" }
            }
            Write-Log "  $detail" "Success"
            $results.Add([PSCustomObject]@{ UPN=$r.UPN; Action=$r.ActionEffective; Result="Success"; Message=$detail })
        } catch {
            $failCount++
            $msg = $_.Exception.Message
            Write-Log "  License update failed: $msg" "Error"
            $results.Add([PSCustomObject]@{ UPN=$r.UPN; Action=$r.ActionEffective; Result="Failed"; Message=$msg })
        }
    }

    $safeDom = ($Plan.Tenant.Domain -replace '[^a-zA-Z0-9\.-]', '_')
    $resPath = Join-Path $script:ReportFolder ("Results_{0}_{1}_{2:yyyyMMdd_HHmmss}.csv" -f $safeDom, $Plan.Action.ToUpper(), (Get-Date))
    try {
        $results | Export-Csv -Path $resPath -NoTypeInformation -Encoding UTF8 -ErrorAction Stop
    } catch {
        Write-Log "Could not export results CSV: $($_.Exception.Message)" "Warn"
        $resPath = "(export failed)"
    }

    Write-Host ""
    Write-Host "======================================================================" -ForegroundColor DarkMagenta
    Write-Host (" EXECUTION COMPLETE : Success {0} | Failed {1} | Skipped {2}" -f $okCount, $failCount, $skipCount) -ForegroundColor $(if ($failCount -gt 0) { "Yellow" } else { "Green" })
    Write-Host (" Rollback Snapshot  : {0}" -f $snapshotPath) -ForegroundColor DarkGray
    Write-Host (" Results CSV        : {0}" -f $resPath) -ForegroundColor Cyan
    if ($failCount -gt 0) {
        Write-Host " [!] Open Results CSV to see why items failed. Keep Snapshot CSV if rollback is needed." -ForegroundColor Yellow
    }
    Write-Host "======================================================================" -ForegroundColor DarkMagenta

    # Refresh SKUs in background of session on next use
    $Session.Skus = $null
    if ($failCount -gt 0) { $script:ExitCode = 2 }
    return $true
}

function Invoke-PlanGate {
    param(
        [hashtable]$Session,
        [hashtable]$Plan
    )
    Export-PlanReport -Plan $Plan

    while ($true) {
        $metrics = Show-PlanReviewScreen -Plan $Plan
        Write-Host ""
        if ($metrics.SeatShortage) {
            Write-Host "  [C] Cap Ready users at $($Plan.GiveSku.AvailableUnits) free seat(s)  [V] View rows  [R] Rebuild  [M] Menu  [X] Exit" -ForegroundColor Yellow
        } elseif ($metrics.ReadyCount -eq 0) {
            Write-Host "  [V] View rows  [R] Rebuild  [M] Main Menu  [X] Exit" -ForegroundColor Yellow
        } else {
            Write-Host "  [E] Execute this plan LIVE  [V] View rows  [R] Rebuild  [M] Main Menu  [X] Exit" -ForegroundColor Green
        }

        $cmd = (Read-Host "Select option").Trim().ToUpperInvariant()
        switch ($cmd) {
            "E" {
                if ($metrics.ReadyCount -eq 0) {
                    Write-Log "Nothing to execute (0 Ready rows)." "Warn"
                    continue
                }
                if ($metrics.SeatShortage) {
                    Write-Log "Cannot execute while seat count is short. Cap or rebuild first." "Error"
                    continue
                }
                if (Confirm-TieredExecution -Plan $Plan) {
                    [void](Invoke-LivePlanExecution -Session $Session -Plan $Plan)
                    if (Read-YesNoDefaultYes "Return to Main Menu for another job? (Y/n)") {
                        return "Menu"
                    }
                    return "Exit"
                }
            }
            "C" {
                if (-not $metrics.SeatShortage -or -not $Plan.GiveSku) { continue }
                $limit = [Math]::Max(0, $Plan.GiveSku.AvailableUnits)
                $kept = 0
                foreach ($r in $Plan.Rows) {
                    if ($r.Status -eq "Ready" -and $r.ActionEffective -in @("Add","Swap")) {
                        $kept++
                        if ($kept -gt $limit) {
                            $r.Status = "WouldExceedSeats"
                            $r.Reason = "Excluded by seat cap ($limit)"
                        }
                    }
                }
                Export-PlanReport -Plan $Plan
                Write-Log "Capped plan at $limit Ready seat(s)." "Info"
            }
            "V" {
                Write-Host ""
                $Plan.Rows | Select-Object UPN, ActionEffective, Status, NewLocation, DataAtRisk, Reason | Format-Table -AutoSize
                [void](Read-Host "Press Enter to return to plan summary")
            }
            "R" { return "Rebuild" }
            "M" { return "Menu" }
            "X" { return "Exit" }
            default { Write-Log "Invalid option." "Warn" }
        }
    }
}

function Invoke-LicensingWorkflow {
    param(
        [hashtable]$Session,
        [ValidateSet("Add","Swap","Remove")][string]$Action
    )
    while ($true) {
        $plan = New-LicensePlan -Session $Session -Action $Action
        if (-not $plan) { return "Menu" }
        $outcome = Invoke-PlanGate -Session $Session -Plan $plan
        if ($outcome -eq "Rebuild") { continue }
        return $outcome
    }
}

# =============================================================================
# MAIN ENTRYPOINT
# =============================================================================
try {
    Show-Y2KBoot

    if (-not (Initialize-Prerequisites)) {
        $script:ExitCode = 1
        exit $script:ExitCode
    }

    $Session = @{
        TenantId     = $null
        TenantName   = $null
        TenantDomain = $null
        Skus         = $null
        SkuPlanMaps  = @{}
        PlanIdToName = @{}
    }

    if (-not (Connect-TenantSession -Session $Session)) {
        Write-Log "No tenant connected. Exiting." "Error"
        $script:ExitCode = 1
        exit $script:ExitCode
    }

    $running = $true
    while ($running) {
        Show-TenantBanner -Session $Session
        Write-Host "  [1] Add License       (Give a license to users)" -ForegroundColor White
        Write-Host "  [2] Swap / Replace    (Take away old -> Give new atomically)" -ForegroundColor White
        Write-Host "  [3] Remove License    (Take away a license from users)" -ForegroundColor White
        Write-Host "  [4] Switch Tenant     (Disconnect and connect elsewhere)" -ForegroundColor Cyan
        Write-Host "  [5] Refresh SKUs      (Reload tenant seat counts)" -ForegroundColor Cyan
        Write-Host "  [X] Exit" -ForegroundColor DarkGray
        Write-Host ""

        $choice = (Read-Host "Select action").Trim().ToUpperInvariant()
        $actionMap = @{ "1" = "Add"; "2" = "Swap"; "3" = "Remove" }
        if ($actionMap.ContainsKey($choice)) {
            $next = Invoke-LicensingWorkflow -Session $Session -Action $actionMap[$choice]
            if ($next -eq "Exit" -and (Read-YesNoDefaultNo "Leave $($Session.TenantName) ($($Session.TenantDomain)) and disconnect? (y/N)")) {
                $running = $false
            }
        } elseif ($choice -eq "4") {
            if (-not (Connect-TenantSession -Session $Session)) {
                Write-Log "Tenant switch cancelled; staying on $($Session.TenantDomain)." "Warn"
            }
        } elseif ($choice -eq "5") {
            [void](Update-TenantSkus -Session $Session)
        } elseif ($choice -eq "X") {
            if (Read-YesNoDefaultNo "Leave $($Session.TenantName) ($($Session.TenantDomain)) and disconnect? (y/N)") {
                $running = $false
            }
        } else {
            Write-Log "Invalid menu selection." "Warn"
        }
    }

    Write-Log "Peace out, bestie." "Accent"
    exit $script:ExitCode
} catch {
    Write-Log "Unhandled error: $($_.Exception.Message)" "Error"
    $script:ExitCode = 1
    exit $script:ExitCode
} finally {
    Disconnect-TenantSafe
    if ($PSCommandPath -and (Test-Path -LiteralPath $PSCommandPath)) {
        Remove-Item -LiteralPath $PSCommandPath -Force -ErrorAction SilentlyContinue
    }
}
