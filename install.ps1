<#
.SYNOPSIS
  Pinesoot 松烟 Windows 安装脚本
.DESCRIPTION
  只放主题文件，不改 settings.json 等现有配置。
  覆盖已有文件前先备份，卸载时放回原处；你改过的文件会先存进备份目录，不会直接删除。
  Windows Terminal 使用官方的 Fragment 扩展机制添加配色。
.EXAMPLE
  .\install.ps1              安装或更新
.EXAMPLE
  .\install.ps1 -WhatIf      只显示会做什么
.EXAMPLE
  .\install.ps1 -Status      查看安装状态
.EXAMPLE
  .\install.ps1 -Uninstall   卸载并还原
#>
[CmdletBinding(SupportsShouldProcess)]
param([switch]$Uninstall, [switch]$Status)

$ErrorActionPreference = 'Stop'
$root = $PSScriptRoot
$local = $env:LOCALAPPDATA
$roaming = $env:APPDATA
if (-not $local -or -not $roaming) {
    throw '找不到 LOCALAPPDATA 或 APPDATA。这个脚本只用于 Windows，其他系统请用 install.sh。'
}
$homeConfig = if ($env:XDG_CONFIG_HOME) { $env:XDG_CONFIG_HOME } else { Join-Path $HOME '.config' }
$state = Join-Path $local 'Pinesoot'
$manifest = Join-Path $state 'manifest.json'
$backupRoot = Join-Path $state 'backups'
$stamp = Get-Date -Format 'yyyyMMdd-HHmmss'

$files = @(
    @{ Source = 'terminals\windows-terminal\fragment.json'; Target = "$local\Microsoft\Windows Terminal\Fragments\Pinesoot\pinesoot.json" }
    @{ Source = 'terminals\warp\pinesoot_ink.yaml'; Target = "$roaming\warp\Warp\data\themes\pinesoot_ink.yaml" }
    @{ Source = 'terminals\warp\pinesoot_paper.yaml'; Target = "$roaming\warp\Warp\data\themes\pinesoot_paper.yaml" }
    @{ Source = 'terminals\alacritty\pinesoot-ink.toml'; Target = "$roaming\alacritty\themes\pinesoot-ink.toml" }
    @{ Source = 'terminals\alacritty\pinesoot-paper.toml'; Target = "$roaming\alacritty\themes\pinesoot-paper.toml" }
    @{ Source = 'terminals\wezterm\Pinesoot Ink.toml'; Target = "$homeConfig\wezterm\colors\Pinesoot Ink.toml" }
    @{ Source = 'terminals\wezterm\Pinesoot Paper.toml'; Target = "$homeConfig\wezterm\colors\Pinesoot Paper.toml" }
    @{ Source = 'shells\powershell\Pinesoot.ps1'; Target = "$homeConfig\pinesoot\Pinesoot.ps1" }
)

function Get-Hash([string]$Path) {
    (Get-FileHash -LiteralPath $Path -Algorithm SHA256).Hash
}

# 记录：每个文件的路径、写入时的哈希、原文件备份；以及新建过的目录
$records = @{}
$dirs = New-Object System.Collections.ArrayList
if (Test-Path -LiteralPath $manifest) {
    try { $saved = Get-Content -LiteralPath $manifest -Raw -Encoding UTF8 | ConvertFrom-Json }
    catch { $saved = $null }
    if (-not $saved) { throw "安装记录损坏：$manifest。请把它移走，重新运行一次安装脚本来重建记录，再卸载。你的原文件如有备份，在 $backupRoot，需要手动放回。" }
    foreach ($r in @($saved.files)) {
        if ($r) { $records[$r.path] = @{ path = $r.path; hash = $r.hash; backup = $r.backup } }
    }
    foreach ($d in @($saved.dirs)) {
        if ($d) { [void]$dirs.Add($d) }
    }
}

function Save-Manifest {
    $data = @{ files = @($records.Values); dirs = @($dirs) }
    # 先写临时文件再替换：磁盘满或断电时不会留下空的记录
    [IO.File]::WriteAllText("$manifest.tmp", (ConvertTo-Json $data -Depth 4), (New-Object Text.UTF8Encoding $false))
    Move-Item -LiteralPath "$manifest.tmp" -Destination $manifest -Force
}

# 建目录，并记下新建了哪些，卸载时只删这些
function New-Dir([string]$Path) {
    $missing = @()
    $p = $Path
    while ($p -and -not (Test-Path -LiteralPath $p)) {
        $missing = @($p) + $missing
        $p = Split-Path -Parent $p
    }
    if ($missing.Count) {
        New-Item -ItemType Directory -Force -Path $Path | Out-Null
        foreach ($m in $missing) {
            if (-not $dirs.Contains($m)) { [void]$dirs.Add($m) }
        }
    }
}

function Save-Copy([string]$Path) {
    $name = '{0}-{1}' -f [guid]::NewGuid().ToString('N').Substring(0, 6), (Split-Path -Leaf $Path)
    $to = Join-Path (Join-Path $backupRoot $stamp) $name
    New-Item -ItemType Directory -Force -Path (Split-Path -Parent $to) | Out-Null
    Copy-Item -LiteralPath $Path -Destination $to
    return $to
}

if ($Status) {
    if (-not $records.Count) { Write-Host '还没有安装。'; return }
    foreach ($r in $records.Values) {
        $text = '正常'
        $item = $files | Where-Object { $_.Target -eq $r.path } | Select-Object -First 1
        if (-not (Test-Path -LiteralPath $r.path)) { $text = '缺失' }
        elseif ((Get-Hash $r.path) -ne $r.hash) { $text = '你改过' }
        elseif ($item -and (Get-Hash (Join-Path $root $item.Source)) -ne $r.hash) { $text = '有更新' }
        if ($r.backup -eq '=') { $text += '，安装前就有' }
        elseif ($r.backup) { $text += '，原文件有备份' }
        Write-Host "$($r.path)  [$text]"
    }
    return
}

if ($Uninstall) {
    if (-not $records.Count) { Write-Host '没有找到安装记录，不需要卸载。'; return }
    $failed = $false
    foreach ($r in @($records.Values)) {
        if (Test-Path -LiteralPath $r.path -PathType Container) {
            Write-Warning "现在是一个目录，没有改动：$($r.path)"
            $failed = $true
            continue
        }
        if (-not $PSCmdlet.ShouldProcess($r.path, '卸载并还原')) { continue }
        if ($r.backup -eq '=') {
            Write-Host "保留（安装前就有） $($r.path)"
            $records.Remove($r.path)
            Save-Manifest
            continue
        }
        if ($r.backup -and -not (Test-Path -LiteralPath $r.backup)) {
            # 现在这份不是我们写的：上次卸载刚放回原文件就中断了，或是你自己的版本
            if ((Test-Path -LiteralPath $r.path) -and (Get-Hash $r.path) -ne $r.hash) {
                Write-Host "保留（不是松烟写的内容） $($r.path)"
                $records.Remove($r.path)
                Save-Manifest
                continue
            }
            Write-Warning "原文件的备份不见了，没有改动：$($r.path)"
            $failed = $true
            continue
        }
        if (Test-Path -LiteralPath $r.path) {
            if ((Get-Hash $r.path) -ne $r.hash) {
                Write-Host "你改过这个文件，已存进备份：$(Save-Copy $r.path)"
            }
            Remove-Item -LiteralPath $r.path -Force
        }
        if ($r.backup) {
            New-Item -ItemType Directory -Force -Path (Split-Path -Parent $r.path) | Out-Null
            Move-Item -LiteralPath $r.backup -Destination $r.path
            Write-Host "还原 $($r.path)"
        }
        else { Write-Host "删除 $($r.path)" }
        $records.Remove($r.path)
        Save-Manifest
    }
    if ($WhatIfPreference) { return }

    # 清掉空的备份目录，再从深到浅删掉当初新建的空目录
    if (Test-Path -LiteralPath $backupRoot) {
        Get-ChildItem -LiteralPath $backupRoot -Directory |
            Where-Object { -not (Get-ChildItem -LiteralPath $_.FullName -Force) } |
            ForEach-Object { Remove-Item -LiteralPath $_.FullName }
        if (-not (Get-ChildItem -LiteralPath $backupRoot -Force)) { Remove-Item -LiteralPath $backupRoot }
    }
    if (-not $records.Count -and -not (Test-Path -LiteralPath $backupRoot)) { Remove-Item -LiteralPath $manifest }
    foreach ($d in @($dirs | Sort-Object Length -Descending)) {
        if ((Test-Path -LiteralPath $d) -and -not (Get-ChildItem -LiteralPath $d -Force)) {
            Remove-Item -LiteralPath $d
        }
    }
    if ($failed) {
        Write-Warning '有几项没能还原，原因见上面。安装记录还在，处理后可以再运行一次 -Uninstall。'
        exit 1
    }
    if (Test-Path -LiteralPath $backupRoot) {
        Write-Host "备份里还有你改过的文件，确认不需要后可以自行删除：$state"
    }
    Write-Host '卸载完成。'
    return
}

$backedUp = $false
foreach ($f in $files) {
    $source = Join-Path $root $f.Source
    $target = $f.Target
    if (-not (Test-Path -LiteralPath $source)) { throw "缺少文件：$($f.Source)" }
    $new = Get-Hash $source
    $known = $records[$target]
    $backup = $null
    if ($known) { $backup = $known.backup }
    $present = Test-Path -LiteralPath $target
    if ($present) {
        $item = Get-Item -LiteralPath $target -Force
        if ($item.PSIsContainer -or $item.LinkType) {
            Write-Warning "已跳过，目标是目录或符号链接：$target"
            continue
        }
    }
    if ($present -and $known -and $known.hash -eq $new -and (Get-Hash $target) -eq $new) {
        Write-Host "已是最新 $target"
        continue
    }
    if (-not $PSCmdlet.ShouldProcess($target, '写入')) { continue }

    New-Dir $state
    New-Dir (Split-Path -Parent $target)
    if ($present) {
        # 安装前就有、内容又完全相同的文件记作 =，卸载时保留
        if (-not $known) {
            if ((Get-Hash $target) -eq $new) { $backup = '=' }
            else { $backup = Save-Copy $target; $backedUp = $true }
        }
        elseif ($known.backup -eq '=') { $backup = Save-Copy $target; $backedUp = $true }
        elseif ((Get-Hash $target) -ne $known.hash) {
            $copy = Save-Copy $target
            $backedUp = $true
            # 记录的备份不见了：说明原件已经放回来过
            if ($known.backup -and -not (Test-Path -LiteralPath $known.backup)) { $backup = $copy }
        }
    }
    # 安装前就有的那份已经被你删掉，这次写入的是我们的，卸载时要删
    elseif ($backup -eq '=') { $backup = $null }
    # 先记录再写入：中途失败也能用 -Uninstall 还原
    $records[$target] = @{ path = $target; hash = $new; backup = $backup }
    Save-Manifest
    Copy-Item -LiteralPath $source -Destination $target -Force
    Write-Host "已写入 $target"
}
if ($WhatIfPreference) { return }

if ($backedUp) { Write-Host "`n原文件备份在 $(Join-Path $backupRoot $stamp)" }
Write-Host @'

文件已就位，按需启用：
  Windows Terminal：重启后在 设置 → 配置文件 → 默认值 → 外观 里选 Pinesoot Ink
                    推荐的内边距等设置见仓库里的 terminals\windows-terminal\settings.example.json
  Warp：Settings → Appearance → Themes，选 Pinesoot Ink
  Alacritty：在 alacritty.toml 的 [general] 里 import %APPDATA%\alacritty\themes\pinesoot-ink.toml
  WezTerm：在 wezterm.lua 里设 config.color_scheme = 'Pinesoot Ink'
  PowerShell：在 $PROFILE 里加这一行
'@
Write-Host "    . `"$homeConfig\pinesoot\Pinesoot.ps1`""
