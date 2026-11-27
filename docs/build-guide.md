# Build Guide - CFast Win7e MPC-HC Kiosk

## Yêu cầu

| Thành phần | Chi tiết |
|------------|---------|
| Hardware | AEWIN MB-8390 |
| Thẻ | CFast 4GB (2 partition: C: system, D: data) |
| OS base | OPSA 4GB CFA V19.24 (Win7 Embedded SP1) |
| Player | MPC-HC portable x64 (1.9.x) |

## Cấu trúc thẻ CFast

```
C:\                         ← partition system (Win7e)
├── Programs\
│   └── MPC-HC\
│       ├── mpc-hc64.exe   ← portable, không install
│       └── mpc-hc.ini     ← copy từ config/mpc-hc.ini của repo
├── startup\
│   ├── Starter.vbs        ← copy từ startup/Starter.vbs
│   ├── start.cmd          ← copy từ startup/start.cmd
│   ├── setIP.vbe          ← giữ nguyên từ OPSA gốc
│   ├── setARP.vbe         ← giữ nguyên từ OPSA gốc
│   └── logrotate.cmd      ← giữ nguyên từ OPSA gốc

D:\                         ← partition data
├── video\
│   └── background.mp4     ← video vòng lặp (H.264, không giới hạn độ dài)
├── Data\
│   ├── Startup.ini        ← config chính (playstationID, IP, display)
│   └── param.ini          ← ARP/delay config
└── StartupLogs\           ← tạo tự động, chứa startupLog.txt
```

## Bước 1 — Chuẩn bị MPC-HC

1. Tải MPC-HC portable x64 từ https://github.com/clsid2/mpc-hc/releases
2. Giải nén vào `C:\Programs\MPC-HC\` trên thẻ
3. **Không** cần cài đặt — chỉ copy folder
4. Deploy config từ repo:
   ```powershell
   .\scripts\deploy.ps1 -TargetDrive I
   ```

## Bước 2 — Cấu hình Startup.ini

Tạo `D:\Data\Startup.ini` trên thẻ:

```ini
[machine]
playstationID=1
; IP sẽ là 192.168.1.21 (20 + playstationID)

; Tuỳ chọn - nếu cần thay đổi resolution/vị trí màn hình:
displayParameters=
; Ví dụ: displayParameters=/resolution=1920x1080 /refresh=60
```

## Bước 3 — Video

- Đặt video tại `D:\video\background.mp4`
- Codec khuyến nghị: **H.264 (AVC)**, container MP4
- Bitrate: tuỳ, nhưng thẻ CFast đọc ~100-200 MB/s nên không lo
- MPC-HC sẽ loop vô hạn theo setting trong `mpc-hc.ini`

## Bước 4 — Deploy

```powershell
# Chạy PowerShell với quyền Admin
.\scripts\deploy.ps1 -TargetDrive I
```

Script sẽ:
- Backup file gốc vào `I:\startup\_backup\`
- Copy `Starter.vbs`, `start.cmd` vào `I:\startup\`
- Copy `mpc-hc.ini` vào `I:\Programs\MPC-HC\` (nếu folder tồn tại)

## MPC-HC — Giải thích config

### Renderer
```ini
VideoRenderer=7     ; EVR Custom Presenter - tốt nhất trên Win7
D3DFullscreen=1     ; Exclusive D3D fullscreen: mượt hơn, chặn taskbar bị lộ
```
Trên Win7e, EVR CP + D3D exclusive cho playback ổn định nhất với H.264.

### Luôn trên cùng
```ini
OnTop=2             ; Always on top - video không bị che
FullScreen=1        ; Tự vào fullscreen, không cần arg /fullscreen
```

### Tắt hoàn toàn UI
```ini
HideCaptionMenu=1
HideWindowedControls=1
FullScreenCtrls=0
ShowOSD=0
SubtitlesEnable=0
```

## Troubleshooting

| Triệu chứng | Nguyên nhân | Giải pháp |
|-------------|-------------|-----------|
| Video không chạy, máy reboot sau 30s | MPC-HC hoặc video không tìm thấy | Kiểm tra path trong `Starter.vbs` |
| Màn hình nhấp nháy khi loop | Renderer không tương thích | Thử `VideoRenderer=6` (EVR) thay vì 7 |
| Video bị tearing | D3DFullscreen tắt | Đảm bảo `D3DFullscreen=1` trong ini |
| IP không set được | `playstationID` ngoài 1-230 | Kiểm tra `Startup.ini` |
| Log không ghi | `D:\StartupLogs\` chưa tồn tại | Tạo thư mục thủ công trên thẻ |
