# cfastwin

Custom Win7 Embedded build cho màn hình hiển thị Dragon-Tiger Baccarat.
Base: OPSA 4GB CFA V19.24 (AEWIN MB-8390, Win7e SP1)

## Cấu trúc

```
cfastwin/
├── startup/
│   ├── Starter.vbs          ← Script khởi động chính (đã sửa)
│   ├── start.cmd            ← Entry point autologon
│   ├── setIP.vbe            ← Set IP tự động (giữ nguyên)
│   ├── setARP.vbe           ← Set ARP table (giữ nguyên)
│   ├── logrotate.cmd        ← Xoay log (giữ nguyên)
│   ├── Starter.vbs.original ← Bản gốc OPSA để tham chiếu
│   └── start.cmd.original   ← Bản gốc OPSA để tham chiếu
├── config/
│   └── mpc-hc.ini           ← MPC-HC kiosk mode config
├── scripts/
│   └── deploy.ps1           ← Script copy files vào thẻ CFast
└── docs/
    └── build-guide.md       ← Hướng dẫn tạo thẻ
```

## Yêu cầu phần cứng

- Thẻ CFast 4GB (AEWIN MB-8390 platform)
- MPC-HC portable x64 đặt tại `C:\Programs\MPC-HC\mpc-hc64.exe` trên thẻ
- Video file tại `D:\video\background.mp4` (partition D: của thẻ)

## Cấu hình

Sửa `D:\Data\Startup.ini` trên thẻ:

```ini
[machine]
playstationID=1          ; ID máy, quyết định IP: 192.168.1.(20+ID)
displayParameters=       ; Tham số dc.exe nếu cần
```

## Deploy lên thẻ

Chạy (PowerShell Admin):

```powershell
.\scripts\deploy.ps1 -TargetDrive I
```
