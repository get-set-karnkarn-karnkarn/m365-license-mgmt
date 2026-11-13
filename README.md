# M365 License Management

Add, swap, or remove Microsoft 365 licenses for a client without clicking through the admin portal one user at a time.

## How it stays safe

**Nothing changes in the tenant until you review the plan and confirm it.**

Every run builds a preview plan first and saves a spreadsheet of what will happen before touching a single account:
- **Seat shortage check:** Stops you if the client doesn't have enough spare licenses (and lets you cap the batch to what's free).
- **Group-managed protection:** Skips licenses controlled by Entra security groups so you don't fight group rules.
- **Data loss warning:** Flags users in red (`DATA AT RISK`) if removing or swapping a license would wipe out their Exchange mailbox or OneDrive/SharePoint access.
- **Backup snapshot:** Saves a copy of everyone's current licenses right before making live changes.
- **Tiered checks:** Small adds take one `y/N`. Big changes or anything risking mailbox/SharePoint data require typing the client's domain name or an exact confirmation phrase (like `REMOVE 42`).

### What it touches & Permissions
When you approve a plan to run live, it updates user `UsageLocation` (if missing) and assigns/removes licenses via Microsoft Graph (`Set-MgUserLicense`, `Update-MgUser`).
- **Sign-in scopes:** `User.ReadWrite.All`, `Organization.Read.All`
- **Admin role needed:** **License Administrator** or **Global Administrator** in the client tenant.

---

## Download

**Simplest way:** Click the green **Code** button at the top of this page, click **Download ZIP**, and extract `lic.bat` anywhere on your PC.

Or grab it via terminal:
```powershell
git clone https://github.com/get-set-karnkarn-karnkarn/m365-license-mgmt.git
# or
gh repo clone get-set-karnkarn-karnkarn/m365-license-mgmt
```

---

## Requirements

- Windows 10 or 11 (PowerShell 5.1 or 7).
- **First-time run:** If Microsoft's Graph licensing modules aren't on your PC yet, the script installs them automatically for your Windows account (no local admin password needed). Wait a minute for that to finish on the first launch.

---

## Step-by-step guide

1. **Open the tool:** Double-click `lic.bat` in Windows Explorer.
2. **Pick the client:** Type the client's domain name (e.g. `contoso.com`) or Tenant ID. A Microsoft sign-in window will pop up (check your taskbar if it opens behind the window)—log in with your admin account for that client.
3. **Confirm the tenant:** Check the company name and domain shown on screen, then type `y` to confirm you're in the right tenant.
4. **Pick an action from the menu:**
   - `[1] Add License`: Give a license to users from a CSV file, or to all active staff who don't have it yet.
   - `[2] Swap / Replace`: Take away an old license and give a new one at the same time (e.g. Business Basic to Business Premium). Common licenses show their friendly product name next to Microsoft's SKU code. When asked, press Enter to keep any individually turned-off apps (like Teams disabled) turned off in the new license.
   - `[3] Remove License`: Take away a license from everyone holding it or from a CSV list.
   - `[4] Switch Tenant` / `[5] Refresh SKUs`: Jump to a different client or reload free seat counts after buying more licenses.
5. **Choose who gets updated:** Either everyone currently holding a specific license, or drag and drop a `.csv` file onto the window.
   - *CSV format:* Needs a `UserPrincipalName` column. An optional `UsageLocation` column is also picked up if present.
6. **Fix missing country codes (if asked):** Microsoft requires a 2-letter country code before assigning a license. If anyone is missing one, you can enter one code for all of them (e.g. `US`, `CA`, `GB`), type `P` to enter per person, or press Enter to skip them.
7. **Review the Plan Screen:**
   - Check how many users are `Ready`, skipped, or flagged `DATA AT RISK`.
   - Press `V` to view the full table of users, `C` to cap a batch if seats are short, or `E` to run it live.
   - Follow the confirmation prompts to execute.

---

## Output files

All files are saved automatically to `C:\temp\`:

- `Plan_<domain>_<ACTION>_<timestamp>.csv`: The dry-run preview generated before execution. Open in Excel to double-check who will be changed or skipped.
- `Snapshot_<domain>_<ACTION>_<timestamp>.csv`: Backup of each affected user's licenses and country code saved right before any live change is written.
- `Results_<domain>_<ACTION>_<timestamp>.csv`: Final report showing whether each user succeeded, skipped, or failed (with the error reason).

---

## Good to know & limitations

- **UK vs GB:** Microsoft 365 requires `GB` for the United Kingdom. Typing `UK` is caught and rejected automatically.
- **Group-managed licenses:** If a user gets a license from an Entra security group instead of direct assignment, the tool skips them. Update that group in Entra instead.
- **15-minute plan check:** If you leave a plan sitting on screen for more than 15 minutes before executing, it warns you and re-checks live seat counts so you don't run stale numbers.
- **Interactive only:** Built for an operator at the keyboard; not for automated scheduled tasks.

---

## Cleanup

When you're done with the client ticket, clear the CSV logs out of `C:\temp\`:

```powershell
Remove-Item "C:\temp\Plan_*.csv", "C:\temp\Snapshot_*.csv", "C:\temp\Results_*.csv" -Force -ErrorAction SilentlyContinue
```
