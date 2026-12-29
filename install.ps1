# WinPrint Installer bootstrap - designed for: irm <your-short-url> | iex
# Downloads a pinned release of PrinterManager.ps1, verifies SHA-256, then starts it.
# Optional before running:  $env:WINPRINT_SERVER = 'print.example.local'
& {
    $ErrorActionPreference = 'Stop'
    $Repo   = 'OWNER/REPO'
    $Tag    = 'v1.0.0'
    $Sha256 = 'REPLACE_WITH_64_HEX_SHA256'
    $Server = if ($env:WINPRINT_SERVER) { $env:WINPRINT_SERVER } else { 'print.example.local' }

    if ($Repo -eq 'OWNER/REPO' -or $Sha256 -notmatch '^[A-Fa-f0-9]{64}$') {
        Write-Warning 'This bootstrap has not been pinned. Run tools/Update-Pin.ps1 first.'
        return
    }
    if ($ExecutionContext.SessionState.LanguageMode.value__ -ne 0) {
        Write-Warning 'PowerShell is not in FullLanguage mode; the GUI cannot run.'
        return
    }
    try { [Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12 } catch {}

    $url  = "https://raw.githubusercontent.com/$Repo/$Tag/src/PrinterManager.ps1"
    $dir  = Join-Path $env:TEMP ('WinPrintInstaller-' + [guid]::NewGuid().ToString('N'))
    $file = Join-Path $dir 'PrinterManager.ps1'
    New-Item -Path $dir -ItemType Directory -Force | Out-Null
    try {
        Invoke-WebRequest -Uri $url -OutFile $file -UseBasicParsing
        $actual = (Get-FileHash -LiteralPath $file -Algorithm SHA256).Hash
        if ($actual -ine $Sha256) {
            Write-Warning "SHA-256 mismatch. Expected $Sha256, got $actual. Nothing was run."
            Remove-Item -LiteralPath $dir -Recurse -Force -ErrorAction SilentlyContinue
            return
        }
        Start-Process -FilePath "$env:SystemRoot\System32\WindowsPowerShell\v1.0\powershell.exe" `
            -ArgumentList ('-NoProfile -STA -ExecutionPolicy Bypass -File "{0}" -Server "{1}"' -f $file,$Server)
    } catch {
        Write-Warning "Download or launch failed: $($_.Exception.Message)"
        Remove-Item -LiteralPath $dir -Recurse -Force -ErrorAction SilentlyContinue
    }
}
