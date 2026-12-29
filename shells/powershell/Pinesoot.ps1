# Pinesoot 松烟 · generated from palette.json, do not edit by hand
# 用法：在 $PROFILE 里加一行  . "$HOME/.config/pinesoot/Pinesoot.ps1"

$esc = [char]27
if (Get-Module -ListAvailable PSReadLine) {
    $colors = @{
        Command   = "$esc[32m"
        Keyword   = "$esc[33m"
        String    = "$esc[33m"
        Parameter = "$esc[36m"
        Operator  = "$esc[36m"
        Variable  = "$esc[34m"
        Number    = "$esc[35m"
        Type      = "$esc[34m"
        Member    = "$esc[39m"
        Comment   = "$esc[90m"
        Error     = "$esc[31m"
        Emphasis  = "$esc[33m"
        Selection = "$esc[30;43m"
        Default   = "$esc[39m"
        ContinuationPrompt = "$esc[90m"
    }
    # 预测文本的颜色只有新版 PSReadLine 支持
    if ((Get-Module -ListAvailable PSReadLine | Sort-Object Version -Descending | Select-Object -First 1).Version -ge [version]'2.2.0') {
        $colors.InlinePrediction = "$esc[90m"
        $colors.ListPrediction = "$esc[33m"
        $colors.ListPredictionSelected = "$esc[30;43m"
    }
    Set-PSReadLineOption -Colors $colors
}

if ($PSStyle -and $PSStyle.FileInfo) {
    $PSStyle.FileInfo.Directory = "$esc[34;1m"
    $PSStyle.FileInfo.SymbolicLink = "$esc[36;1m"
    $PSStyle.FileInfo.Executable = "$esc[32;1m"
    $PSStyle.Formatting.TableHeader = "$esc[33;1m"
    $PSStyle.Formatting.FormatAccent = "$esc[33m"
    $PSStyle.Formatting.Error = "$esc[31m"
    $PSStyle.Formatting.Warning = "$esc[33m"
}

# 你已有的 bat 颜色设置优先
$batConfig = if ($env:BAT_CONFIG_PATH) { $env:BAT_CONFIG_PATH } elseif ($env:APPDATA) { Join-Path $env:APPDATA 'bat/config' } else { Join-Path $HOME '.config/bat/config' }
if (-not $env:BAT_THEME -and -not ((Test-Path -LiteralPath $batConfig) -and (Select-String -LiteralPath $batConfig -Pattern '^\s*--theme' -Quiet))) {
    $env:BAT_THEME = 'ansi'
}
if ($env:FZF_DEFAULT_OPTS -notlike '*--color*') {
    $env:FZF_DEFAULT_OPTS = "--color=16,fg:-1,bg:-1,fg+:-1:bold,bg+:0,hl:3,hl+:3,pointer:1,marker:2,prompt:4,info:8,border:8,header:6,gutter:-1 $env:FZF_DEFAULT_OPTS".Trim()
}
