# deploy.ps1 - Copy modified files vào thẻ CFast
# Chạy với quyền Administrator
# Usage: .\scripts\deploy.ps1 -TargetDrive I

param(
    [Parameter(Mandatory=$true)]
    [string]$TargetDrive
)

$root = Split-Path $PSScriptRoot -Parent
$target = "${TargetDrive}:"

# Kiểm tra quyền Admin
if (-not ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole("Administrator")) {
    Write-Error "Cần chạy với quyền Administrator"
    exit 1
}

# Kiểm tra ổ đích
if (-not (Test-Path "$target\")) {
    Write-Error "Không tìm thấy ổ $target"
    exit 1
}

Write-Host "=== Deploy to $target ===" -ForegroundColor Cyan

# Backup files gốc trên thẻ nếu chưa có
$backupDir = "$target\startup\_backup"
if (-not (Test-Path $backupDir)) {
    New-Item -ItemType Directory -Path $backupDir -Force | Out-Null
    Copy-Item "$target\startup\Starter.vbs" "$backupDir\Starter.vbs.bak" -ErrorAction SilentlyContinue
    Copy-Item "$target\startup\start.cmd"   "$backupDir\start.cmd.bak"   -ErrorAction SilentlyContinue
    Write-Host "✅ Backup gốc tại $backupDir" -ForegroundColor Green
}

# Copy startup scripts
Write-Host "Copying startup scripts..."
Copy-Item "$root\startup\Starter.vbs" "$target\startup\Starter.vbs" -Force
Copy-Item "$root\startup\start.cmd"   "$target\startup\start.cmd"   -Force
Write-Host "✅ startup scripts deployed" -ForegroundColor Green

# Copy MPC-HC config
$mpcDir = "$target\Programs\MPC-HC"
if (Test-Path $mpcDir) {
    Copy-Item "$root\config\mpc-hc.ini" "$mpcDir\mpc-hc.ini" -Force
    Write-Host "✅ mpc-hc.ini deployed" -ForegroundColor Green
} else {
    Write-Warning "MPC-HC chưa có tại $mpcDir - copy thủ công vào thẻ"
}

Write-Host ""
Write-Host "=== Done ===" -ForegroundColor Cyan
Write-Host "Kiểm tra $target\startup\Starter.vbs đã đúng chưa"
Write-Host "Đảm bảo D:\video\background.mp4 tồn tại trên thẻ"
