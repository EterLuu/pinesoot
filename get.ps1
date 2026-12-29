# Pinesoot one-line installer for Windows: download the repository to a temporary
# directory, run install.ps1 from it, then delete the directory.
#
#   irm https://raw.githubusercontent.com/EterLuu/pinesoot/main/get.ps1 | iex
#
# With options (-Uninstall, -Status, -WhatIf):
#   & ([scriptblock]::Create((irm https://raw.githubusercontent.com/EterLuu/pinesoot/main/get.ps1))) -Uninstall
#
# Set $env:PINESOOT_REF to use another branch or tag, or $env:PINESOOT_URL to use a mirror (.zip).
#
# Keep this file ASCII-only and without a BOM: Windows PowerShell 5.1 would misread it otherwise.
# Never call "exit" here: under iex it would close the user's window.
& {
    [CmdletBinding()] # unknown options must fail instead of being ignored
    param([switch]$Uninstall, [switch]$Status, [switch]$WhatIf)

    $ErrorActionPreference = 'Stop'
    $ProgressPreference = 'SilentlyContinue' # the progress bar makes 5.1 downloads very slow
    $repo = 'EterLuu/pinesoot'
    $ref = if ($env:PINESOOT_REF) { $env:PINESOOT_REF } else { 'main' }
    $url = if ($env:PINESOOT_URL) { $env:PINESOOT_URL } else { "https://github.com/$repo/archive/$ref.zip" }
    if ($url -like 'https://github.com/OWNER/*') { throw 'Pinesoot: OWNER in get.ps1 has not been replaced yet.' }

    # A new process, so the script runs whatever the execution policy is. Bypass applies to it alone.
    $name = if ($PSVersionTable.PSEdition -eq 'Core') { 'pwsh' } else { 'powershell' }
    $shell = Join-Path $PSHOME $name

    $tmp = Join-Path ([IO.Path]::GetTempPath()) ('pinesoot-' + [guid]::NewGuid().ToString('N'))
    New-Item -ItemType Directory -Path $tmp | Out-Null
    try {
        $zip = Join-Path $tmp 'pinesoot.zip'
        $tls = [Net.ServicePointManager]::SecurityProtocol
        [Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12
        try { Invoke-WebRequest -Uri $url -OutFile $zip -UseBasicParsing }
        catch { throw "Pinesoot: download failed: $url ($($_.Exception.Message))" }
        finally { [Net.ServicePointManager]::SecurityProtocol = $tls }
        Add-Type -AssemblyName System.IO.Compression.FileSystem
        try { [IO.Compression.ZipFile]::ExtractToDirectory($zip, $tmp) }
        catch { throw "Pinesoot: this is not a valid zip file: $url" }
        $script = Get-ChildItem -LiteralPath $tmp -Directory |
            ForEach-Object { Join-Path $_.FullName 'install.ps1' } |
            Where-Object { Test-Path -LiteralPath $_ } | Select-Object -First 1
        if (-not $script) { throw "Pinesoot: install.ps1 not found in $url" }

        $options = @()
        if ($Uninstall) { $options += '-Uninstall' }
        if ($Status) { $options += '-Status' }
        if ($WhatIf) { $options += '-WhatIf' }
        & $shell -NoProfile -ExecutionPolicy Bypass -File $script @options
        if ($LASTEXITCODE -ne 0) { throw 'Pinesoot: install.ps1 did not finish, see the messages above.' }
    }
    finally { Remove-Item -LiteralPath $tmp -Recurse -Force -ErrorAction SilentlyContinue }
} @args
