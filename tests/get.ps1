# get.ps1 测试：用本机的临时网址代替 GitHub，走一遍 irm | iex
$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
$get = Join-Path $root 'get.ps1'
$sandbox = Join-Path ([IO.Path]::GetTempPath()) ('pinesoot get ' + [guid]::NewGuid())
$env:LOCALAPPDATA = Join-Path $sandbox 'home/Local'
$env:APPDATA = Join-Path $sandbox 'home/Roaming'
$env:XDG_CONFIG_HOME = Join-Path $sandbox 'home/Config'
$www = Join-Path $sandbox 'www'
$repo = Join-Path $sandbox 'pinesoot-main'
foreach ($d in $env:LOCALAPPDATA, $env:APPDATA, $env:XDG_CONFIG_HOME, $www, $repo) { New-Item -ItemType Directory -Force -Path $d | Out-Null }

function Assert($Condition, $Message) {
    if (-not $Condition) { throw "失败：$Message" }
    Write-Host "通过：$Message"
}
function Get-Home { @(Get-ChildItem -LiteralPath (Join-Path $sandbox 'home') -Recurse -Force | ForEach-Object FullName | Sort-Object) -join "`n" }
function Get-Leftover { @(Get-ChildItem -LiteralPath ([IO.Path]::GetTempPath()) -Directory -Filter 'pinesoot-*').Count }

$bytes = [IO.File]::ReadAllBytes($get)
Assert (-not ($bytes | Where-Object { $_ -gt 127 })) 'get.ps1 只有 ASCII 字符，没有 BOM'

foreach ($i in 'install.ps1', 'terminals', 'shells') { Copy-Item -LiteralPath (Join-Path $root $i) -Destination $repo -Recurse }
Add-Type -AssemblyName System.IO.Compression.FileSystem
[IO.Compression.ZipFile]::CreateFromDirectory($repo, (Join-Path $www 'repo.zip'), [IO.Compression.CompressionLevel]::Optimal, $true)
Set-Content -LiteralPath (Join-Path $www 'bad.zip') -Value '<html>'
Copy-Item -LiteralPath $get -Destination $www

$listener = New-Object Net.Sockets.TcpListener ([Net.IPAddress]::Loopback), 0
$listener.Start(); $port = $listener.LocalEndpoint.Port; $listener.Stop()
$base = "http://localhost:$port"
$server = Start-Job -ArgumentList $base, $www -ScriptBlock {
    param($base, $www)
    $l = New-Object Net.HttpListener
    $l.Prefixes.Add("$base/"); $l.Start()
    while ($true) {
        $wait = $l.GetContextAsync()
        while (-not $wait.Wait(200)) { } # 分段等待，Stop-Job 才能马上停下来
        $c = $wait.Result
        $f = Join-Path $www $c.Request.Url.AbsolutePath.TrimStart('/')
        if (Test-Path -LiteralPath $f -PathType Leaf) { $b = [IO.File]::ReadAllBytes($f); $c.Response.OutputStream.Write($b, 0, $b.Length) }
        else { $c.Response.StatusCode = 404 }
        $c.Response.Close()
    }
}
try {
    $code = $null
    foreach ($n in 1..60) { try { $code = Invoke-RestMethod "$base/get.ps1" -UseBasicParsing; break } catch { Start-Sleep -Milliseconds 500 } }
    if (-not $code) { throw "测试用的网址没有启动：$(Receive-Job $server 2>&1)" }
    $before = Get-Home
    $left = Get-Leftover
    $env:PINESOOT_URL = "$base/repo.zip"

    & ([scriptblock]::Create($code)) -WhatIf
    Assert ((Get-Home) -eq $before) '-WhatIf 不写任何文件'

    $ErrorActionPreference = 'Continue'
    Invoke-RestMethod "$base/get.ps1" -UseBasicParsing | Invoke-Expression
    Assert ($ErrorActionPreference -eq 'Continue' -and -not (Test-Path variable:zip)) '不影响当前窗口的设置和变量'
    $ErrorActionPreference = 'Stop'
    Assert (Test-Path -LiteralPath (Join-Path $env:LOCALAPPDATA 'Microsoft\Windows Terminal\Fragments\Pinesoot\pinesoot.json')) '一键安装写入了配色'

    $text = (& ([scriptblock]::Create($code)) -Status) -join "`n"
    Assert ($text -match 'pinesoot\.json') '-Status 能看到已安装的文件'

    & ([scriptblock]::Create($code)) -Uninstall
    Assert ((Get-Home) -eq $before) '-Uninstall 完全还原'

    $message = ''
    try { & ([scriptblock]::Create($code)) -Unistall } catch { $message = "$_" }
    Assert ($message -and (Get-Home) -eq $before) '选项写错时报错，不会当成安装'

    foreach ($bad in 'none.zip', 'bad.zip') {
        $env:PINESOOT_URL = "$base/$bad"
        $message = ''
        try { & ([scriptblock]::Create($code)) } catch { $message = "$_" }
        Assert ($message -like 'Pinesoot:*' -and (Get-Home) -eq $before) "下载有问题时报错，什么都不改（$bad）"
    }
    Assert ((Get-Leftover) -eq $left) '没有留下临时目录'
}
finally {
    $env:PINESOOT_URL = $null
    Stop-Job $server; Remove-Job $server -Force
    Remove-Item -LiteralPath $sandbox -Recurse -Force
}
Write-Host '全部通过'
