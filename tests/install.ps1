# install.ps1 测试：在临时目录里装完再卸载，目录必须和原来一样
$ErrorActionPreference = 'Stop'
$script = Join-Path (Split-Path -Parent $PSScriptRoot) 'install.ps1'

$sandbox = Join-Path ([IO.Path]::GetTempPath()) ("pinesoot test " + [guid]::NewGuid())
$env:LOCALAPPDATA = Join-Path $sandbox 'Local'
$env:APPDATA = Join-Path $sandbox 'Roaming'
$env:XDG_CONFIG_HOME = Join-Path $sandbox 'Config'
$themes = Join-Path $env:APPDATA 'alacritty\themes'
New-Item -ItemType Directory -Force -Path $env:LOCALAPPDATA | Out-Null
New-Item -ItemType Directory -Force -Path $themes | Out-Null
$mine = Join-Path $themes 'pinesoot-ink.toml'
Set-Content -LiteralPath $mine -Value 'my own theme'
$fragment = Join-Path $env:LOCALAPPDATA 'Microsoft\Windows Terminal\Fragments\Pinesoot\pinesoot.json'

function Get-Snapshot {
    $lines = Get-ChildItem -LiteralPath $sandbox -Recurse -Force | Sort-Object FullName | ForEach-Object {
        if ($_.PSIsContainer) { "D $($_.FullName)" }
        else { "F $($_.FullName) $((Get-FileHash -LiteralPath $_.FullName).Hash)" }
    }
    $lines -join "`n"
}
function Assert($Condition, $Message) {
    if (-not $Condition) { throw "失败：$Message" }
    Write-Host "通过：$Message"
}

$before = Get-Snapshot
& $script -WhatIf
Assert ((Get-Snapshot) -eq $before) '预览不写任何文件'

& $script
Assert (Test-Path -LiteralPath $fragment) '写入了 Windows Terminal 配色'
$json = Get-Content -LiteralPath $fragment -Raw -Encoding UTF8 | ConvertFrom-Json
Assert ($json.schemes.Count -eq 2) '配色文件可以解析'

$once = Get-Snapshot
& $script
Assert ((Get-Snapshot) -eq $once) '重复安装没有变化'

& $script -Uninstall
Assert ((Get-Snapshot) -eq $before) '卸载后完全还原'

& $script
Add-Content -LiteralPath $fragment -Value ' '
& $script -Uninstall
$kept = @(Get-ChildItem -LiteralPath (Join-Path $env:LOCALAPPDATA 'Pinesoot\backups') -Recurse -File)
Assert ($kept.Count -eq 1) '改过的文件存进了备份'
Assert ((Get-Content -LiteralPath $mine) -eq 'my own theme') '原主题已还原'

Remove-Item -LiteralPath (Join-Path $env:LOCALAPPDATA 'Pinesoot') -Recurse -Force
Copy-Item -LiteralPath (Join-Path (Split-Path -Parent $PSScriptRoot) 'terminals\alacritty\pinesoot-ink.toml') -Destination $mine
$before = Get-Snapshot
& $script
& $script -Uninstall
Assert ((Get-Snapshot) -eq $before) '安装前就有的相同文件会保留'

& $script
Remove-Item -LiteralPath $mine
& $script
& $script -Uninstall
Assert (-not (Test-Path -LiteralPath $mine)) '相同文件被删掉后重装，卸载时不留下'

& $script
Set-Content -LiteralPath (Join-Path $env:LOCALAPPDATA 'Pinesoot\manifest.json') -Value ''
$message = ''
try { & $script -Uninstall } catch { $message = "$_" }
Assert ($message -like '安装记录损坏*') '安装记录被清空时会报错，不会当成没装过'

Remove-Item -LiteralPath $sandbox -Recurse -Force
Write-Host '全部通过'
