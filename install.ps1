# Piplup · dsh-pet 宠物包一键安装脚本（Windows PowerShell 5.1+）
# 只复制本包文件到 pet/ 目录，不修改 dsh-pet 引擎代码、不改动其它宠物的配置。
[CmdletBinding()]
param(
    [string]$PetDir = "",
    [switch]$Force,
    [switch]$DryRun
)

$ErrorActionPreference = "Stop"
$ScriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$PetSrc = Join-Path $ScriptDir "pet"

if ([string]::IsNullOrWhiteSpace($PetDir)) {
    if (-not [string]::IsNullOrWhiteSpace($env:DSH_HOME)) {
        $PetDir = Join-Path $env:DSH_HOME "dsh-pet\pet"
    } else {
        $PetDir = Join-Path $env:USERPROFILE ".dsh\dsh-pet\pet"
    }
}

foreach ($rel in @("Piplup-config.jsonc", "Piplup-avatar.png", "Piplup-character.png")) {
    $p = Join-Path $PetSrc $rel
    if (-not (Test-Path -LiteralPath $p -PathType Leaf)) {
        Write-Error "缺少文件：$p"
        exit 1
    }
}
$AnimSrc = Join-Path $PetSrc "Piplup-animation"
if (-not (Test-Path -LiteralPath $AnimSrc -PathType Container)) {
    Write-Error "缺少动画目录：$AnimSrc"
    exit 1
}
$Webms = @(Get-ChildItem -LiteralPath $AnimSrc -Filter "*.webm" -File)
if ($Webms.Count -ne 10) {
    Write-Error ("期望 10 个 .webm 动画，实际找到 " + $Webms.Count + " 个")
    exit 1
}

Write-Host "源目录：   $PetSrc"
Write-Host "目标目录： $PetDir"
Write-Host "动画数量： $($Webms.Count) 个 WebM（透明通道）"

if ($DryRun) {
    Write-Host "[DryRun] 预检通过，未写入任何文件。"
    exit 0
}

if (-not (Test-Path -LiteralPath $PetDir)) {
    New-Item -ItemType Directory -Path $PetDir -Force | Out-Null
}

$CfgDst = Join-Path $PetDir "Piplup-config.jsonc"
if (Test-Path -LiteralPath $CfgDst) {
    if (-not $Force) {
        Write-Error "目标目录已存在 Piplup-config.jsonc。如需覆盖更新，请加 -Force 参数（旧配置会自动备份）。"
        exit 1
    }
    $ts = Get-Date -Format "yyyyMMdd-HHmmss"
    Copy-Item -LiteralPath $CfgDst -Destination "$CfgDst.bak.$ts"
    Write-Host "已备份旧配置：Piplup-config.jsonc.bak.$ts"
}

Copy-Item -LiteralPath (Join-Path $PetSrc "Piplup-config.jsonc") -Destination $CfgDst -Force
Copy-Item -LiteralPath (Join-Path $PetSrc "Piplup-avatar.png") -Destination $PetDir -Force
Copy-Item -LiteralPath (Join-Path $PetSrc "Piplup-character.png") -Destination $PetDir -Force
$AnimDst = Join-Path $PetDir "Piplup-animation"
if (-not (Test-Path -LiteralPath $AnimDst)) {
    New-Item -ItemType Directory -Path $AnimDst -Force | Out-Null
}
Copy-Item -Path (Join-Path $AnimSrc "*.webm") -Destination $AnimDst -Force

Write-Host ""
Write-Host "Piplup 宠物包安装完成！" -ForegroundColor Green
Write-Host ""
Write-Host "接下来两步即可启用："
Write-Host "  1. 在现有桌宠上右键 ->「重载配置」（或禁用再启用 dsh-pet 插件）。"
Write-Host "  2. 打开 设置 -> 桌宠配置 -> 顶部「种类」切换到「Piplup (1)」，确认「显示位置」为「仅桌面」并点「保存」。"
Write-Host "     · 如果桌面上同时出现了其他宠物，把对应种类里的「显示位置」改成「都不显示」并保存即可。"
