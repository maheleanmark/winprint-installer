# WinPrint Installer

A small PowerShell/WinForms tool for Windows administrators who connect AD-joined PCs to shared printers on a Windows print server.

It manages printer **connections** such as `\\print-server\QueueName`, including the common case where a PC shows a generic Printers error while Windows needs elevation to import a Point and Print driver.

> **Important:** this project does not bypass Windows security. It runs the installation elevated and optionally stages an approved driver package. It does not disable Point and Print restrictions, RPC authentication, driver-signing checks, firewall rules, or other security controls.

## Features

- Graphical interface for local printer connections.
- Lists installed printers for the running account.
- Lists shared queues from a configurable print server.
- Installs selected shared printers or a manual `\\server\Share` path.
- Optional driver staging from a trusted INF file or folder before connecting.
- Removes selected printer connections.
- Background jobs keep the interface responsive; logs are written to `%LOCALAPPDATA%\WinPrintInstaller`.
- Remote launcher with HTTPS/UNC download and mandatory SHA-256 verification.

## Requirements

- Windows PowerShell 5.1 and the `PrintManagement` module.
- Local administrator credentials.
- Network access to the print server.
- Standard Windows driver rules still apply; only use trusted, signed driver packages.

## Quick start

1. Download or clone this repository.
2. Review `src/PrinterManager.ps1`.
3. Run:

   ```powershell
   powershell.exe -NoProfile -STA -ExecutionPolicy Bypass -File .\src\PrinterManager.ps1 -Server print.example.local
   ```

4. Approve UAC.
5. Select a server printer, or enter a printer path and optional driver INF/folder.
6. Click **Install selected / manual printer**.

## Remote/network launch

Use a pinned release tag or internal read-only share, then calculate the script hash.

```powershell
Get-FileHash .\src\PrinterManager.ps1 -Algorithm SHA256
```

Run the launcher with that hash:

```powershell
.\src\Run-Remote.ps1 `
  -Source 'https://raw.githubusercontent.com/maheleanmark/REPO/v1.0.0/src/PrinterManager.ps1' `
  -ExpectedSha256 '<hash-from-release>' `
  -Server 'print.example.local'
```

Direct `irm | iex` is supported only through the pinned bootstrap below. Do not pipe unreviewed content into `Invoke-Expression`.
For production, host the script on an access-controlled internal share or a signed internal release.


## Run directly from PowerShell

After publishing a release, pin the bootstrap and commit it:

```powershell
.\tools\Update-Pin.ps1 -Repo 'maheleanmark/winprint-installer' -Tag 'v1.0.0'
```

Then run this from PowerShell:

```powershell
irm https://raw.githubusercontent.com/maheleanmark/winprint-installer/main/install.ps1 | iex
```

Optional default server:

```powershell
$env:WINPRINT_SERVER = 'print.example.local'
irm https://raw.githubusercontent.com/maheleanmark/winprint-installer/main/install.ps1 | iex
```

The bootstrap downloads the pinned tag, verifies SHA-256, then starts the GUI. The bootstrap file itself is fetched without a hash, so protect the repository and use a short HTTPS URL you control. Enable branch protection, require reviews, and use two-factor authentication.

## Which account receives the printer?

Printer connections belong to the account running the tool. If you approve UAC with a separate administrator account, the printer is added for that administrator—not automatically for the signed-in user. After installing the driver, connect again from the intended user's session or deploy printer connections with your standard management tooling.

## Troubleshooting summary

- Event ID 600 in `Microsoft-Windows-PrintService/Admin` with `0x800702E4` means the operation requires elevation.
- Test the server's spooler RPC listener as well as TCP 135.
- Compare working and failing clients before changing policies.
- See [`docs/TROUBLESHOOTING.md`](docs/TROUBLESHOOTING.md).

## Security

See [`SECURITY.md`](SECURITY.md). Run this tool only from sources you control. Driver packages execute with administrative privileges during installation.

## Status

Initial release. Test on a non-production workstation before wider use.

## License

MIT. See [`LICENSE`](LICENSE).
