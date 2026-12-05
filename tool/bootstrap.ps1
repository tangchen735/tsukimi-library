param(
    [switch]$Run,
    [string]$Device
)

$ErrorActionPreference = "Stop"
$projectRoot = Split-Path -Parent $PSScriptRoot
Set-Location $projectRoot

if (-not (Get-Command flutter -ErrorAction SilentlyContinue)) {
    throw "未找到 Flutter SDK。请先把 Flutter 3.24+ 的 bin 目录加入 PATH。"
}

Write-Host "==> flutter pub get" -ForegroundColor Magenta
flutter pub get

if (-not (Test-Path "android/gradlew.bat")) {
    Write-Host "==> Android 启动脚本缺失，使用 flutter create 补齐平台壳" -ForegroundColor Yellow
    flutter create --platforms=android --project-name tsukimi_library .
}

if ($Run) {
    $flutterArgs = @("run")
    if ($Device) {
        $flutterArgs += @("-d", $Device)
    }
    Write-Host "==> flutter $($flutterArgs -join ' ')" -ForegroundColor Magenta
    flutter @flutterArgs
} else {
    Write-Host "准备完成。运行：flutter run" -ForegroundColor Green
}
