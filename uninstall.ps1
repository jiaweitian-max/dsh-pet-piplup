# Piplup · dsh-pet 宠物包卸载脚本（仅删除本包文件，不影响其它宠物）
[CmdletBinding()]
param(
    [string]$PetDir = "",
    [switch]$Yes
)

$ErrorActionPreference = "Stop"
if ([string]::IsNullOrWhiteSpace($PetDir)) {
    if (-not [string]::IsNullOrWhiteSpace($env:DSH_HOME)) {
        $PetDir = Join-Path $env:DSH_HOME "dsh-pet\pet"
    } else {
        $PetDir = Join-Path $env:USERPROFILE ".dsh\dsh-pet\pet"
    }
}

Write-Host "将从 $PetDir 删除本包专属文件（Piplup-config.jsonc、两张头像、Piplup-animation/），保留 .bak 备份。"
if (-not $Yes) {
    $ans = Read-Host "确认卸载请输入 yes"
    if ($ans -ne "yes") { Write-Host "已取消。"; exit 0 }
}

foreach ($f in @("Piplup-config.jsonc", "Piplup-avatar.png", "Piplup-character.png")) {
    $p = Join-Path $PetDir $f
    if (Test-Path -LiteralPath $p) { Remove-Item -LiteralPath $p -Force }
}
$anim = Join-Path $PetDir "Piplup-animation"
if (Test-Path -LiteralPath $anim) { Remove-Item -LiteralPath $anim -Recurse -Force }
Write-Host "卸载完成。在桌宠上右键 ->「重载配置」即可刷新。" -ForegroundColor Green
