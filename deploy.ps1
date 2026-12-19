# deploy.ps1 - 티츄 점수판(tichu-score) 배포 스크립트
# 사용법:  .\deploy.ps1 "커밋 메시지"
param([Parameter(Position=0)][string]$Message = "")
$ErrorActionPreference = "Stop"
Set-Location $PSScriptRoot

$changes = git status --porcelain
if (-not $changes) { Write-Host "No changes." -ForegroundColor Yellow; exit 0 }
$changes | ForEach-Object { Write-Host "  $_" }
if (-not $Message) { $Message = "update " + (Get-Date -Format "yyyy-MM-dd HH:mm") }

# service worker 버전 갱신 -> 설치된 앱이 다음 실행 때 새 버전으로 교체됨
$swPath = Join-Path $PSScriptRoot "sw.js"
$ver = "v1.0-" + (Get-Date -Format "yyyyMMdd-HHmmss")
$sw = [IO.File]::ReadAllText($swPath)
$sw = $sw -replace "const VERSION = '[^']*'", "const VERSION = '$ver'"
[IO.File]::WriteAllText($swPath, $sw, (New-Object System.Text.UTF8Encoding($false)))
Write-Host "sw.js VERSION = $ver" -ForegroundColor Cyan

git add -A
git commit -m $Message
git push
Write-Host ""
Write-Host "Deployed. Live in 1-2 minutes." -ForegroundColor Green
Write-Host "https://youngbaekim.github.io/tichu-score/" -ForegroundColor Green
