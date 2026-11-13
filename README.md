# M365 License Management

Bulk assign Microsoft 365 licenses across a tenant by matching existing licenses or importing a CSV.

## What it touches

**Modifies user accounts.** Unlike audit tools, this script makes changes in Entra ID:
- Assigns licenses to users via `Set-MgUserLicense`.
- Sets user `UsageLocation` (2-letter country code) if missing, which Microsoft 365 requires before licensing.

### Safeguards built in
- **Dry-run by default:** When prompted, pressing Enter runs a simulation first without making any changes.
- **10-second abort countdown:** Gives you time to cancel before assignments begin.
- **Duplicate check:** Automatically skips users who already have the target license.

### Permissions & Scopes needed
Connects via delegated admin authentication using Microsoft Graph PowerShell (`Connect-MgGraph`).
- Required Graph scopes: `User.ReadWrite.All`, `Directory.Read.All`, `Organization.Read.All`
- Admin role needed: **License Administrator** or **Global Administrator** in the target tenant.

---

## Requirements

- Windows 10 or 11 (uses Windows Forms for GUI dialogs)
- PowerShell 5.1 or PowerShell 7
- Microsoft Graph modules:
  - `Microsoft.Graph.Authentication`
  - `Microsoft.Graph.Users`
  - `Microsoft.Graph.Identity.DirectoryManagement`

If modules are missing, the launcher prompts to install them automatically for the current user.

---

## Download

Clone the repo or grab the script directly:

```powershell
# Clone with git
git clone https://github.com/get-set-karnkarn-karnkarn/m365-license-mgmt.git

# Or with GitHub CLI
gh repo clone get-set-karnkarn-karnkarn/m365-license-mgmt
```
Or click **Code** > **Download ZIP** on the GitHub repo page.

---

## Quick start

Double-click `lic.bat` in Windows Explorer, or run it from a terminal:

```cmd
.\lic.bat
```

1. **Enter tenant:** Type the client's domain name (e.g. `contoso.com`) or tenant GUID.
2. **Choose mode:**
   - **Mode 1 (Match License):** Finds everyone who currently holds a source license (e.g. Business Basic) and adds the target license (e.g. Teams Phone or Business Premium).
   - **Mode 2 (CSV Upload):** Opens a file picker to select a CSV file containing a `UserPrincipalName` column.
3. **Select target license:** Enter the number corresponding to the license you want to assign from the numbered list of available tenant SKUs.
4. **UsageLocation check:** If any user lacks a country code, a dialog prompts for a 2-letter country code (e.g. `US`, `GB`) with an option to apply it to all remaining users.
5. **Dry-run prompt:** Press Enter to run a dry-run test first. Type `n` when you are ready to make live changes.
6. **Results:** A summary CSV is exported to `C:\temp\`.

---

## Output files

- `C:\temp\Set-TenantLicenses-Y2K.lnk`: Shortcut created in `C:\temp` for quick re-launching.
- `C:\temp\LicenseResults_<yyyyMMdd_HHmmss>.csv`: Record of every user processed, showing UPN, result (`Success`, `Skipped`, `DryRun`, or `Failed`), and the specific error message if an assignment failed.

---

## Known issues & limitations

- **Interactive only:** Relies on console prompts and GUI dialogs (Windows Forms). Not designed for unattended scheduled tasks.
- **Available units:** Check that the tenant has enough available license units before running a large batch. The script displays available units when listing SKUs.
- **UsageLocation requirement:** Microsoft Entra ID will reject license assignment if a user does not have a `UsageLocation` set. The script prompts you to set one so assignments do not fail silently.

---

## Cleanup

To remove the temporary shortcut and exported logs:

```powershell
Remove-Item "C:\temp\Set-TenantLicenses-Y2K.lnk" -Force -ErrorAction SilentlyContinue
Remove-Item "C:\temp\LicenseResults_*.csv" -Force -ErrorAction SilentlyContinue
```

