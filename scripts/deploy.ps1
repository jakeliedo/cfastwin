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

# Take ownership + grant full control cho các folder cần ghi
function Grant-Access {
    param([string]$Path)
    if (-not (Test-Path $Path -ErrorAction SilentlyContinue)) { return }
    Write-Host "  Lấy quyền: $Path" -ForegroundColor DarkGray
    takeown /F $Path /A /R /D Y 2>&1 | Out-Null
    icacls $Path /grant "Administrators:(OI)(CI)F" /T /Q 2>&1 | Out-Null
}

Write-Host "--- Lấy quyền ghi trên thẻ ---" -ForegroundColor Yellow
Grant-Access "$target\startup"
Grant-Access "$target\Programs"
Write-Host "✅ Đã có quyền ghi" -ForegroundColor Green
Write-Host ""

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

# Copy IrfanView config
$ivDir = "$target\Programs\IrfanView"
if (Test-Path $ivDir) {
    Copy-Item "$root\config\i_view64.ini" "$ivDir\i_view64.ini" -Force
    Write-Host "✅ i_view64.ini deployed" -ForegroundColor Green
} else {
    Write-Warning "IrfanView chưa có tại $ivDir - copy thủ công vào thẻ trước"
}

Write-Host ""
Write-Host "=== Done ===" -ForegroundColor Cyan
Write-Host "Kiểm tra $target\startup\Starter.vbs đã đúng chưa"
Write-Host "Đảm bảo D:\video\background.mp4 tồn tại trên thẻ"
