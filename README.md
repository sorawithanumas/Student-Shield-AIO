# 🛡️ Student Shield AIO

![Platform](https://img.shields.io/badge/Platform-Windows%2010%2F11-blue?logo=windows)
![License](https://img.shields.io/badge/License-MIT-green)
![Version](https://img.shields.io/badge/Version-1.0.0-orange)

**Student Shield AIO** เป็นชุดเครื่องมือจัดการระบบปฏิบัติการ Windows แบบเบ็ดเสร็จ (All-In-One) ที่ออกแบบมาสำหรับผู้ดูแลห้องปฏิบัติการคอมพิวเตอร์ เพื่อควบคุมและจำกัดการใช้งานคอมพิวเตอร์ของนักเรียนให้เป็นไปอย่างมีประสิทธิภาพ ป้องกันการเล่นเกม การปรับแต่งระบบ และการเข้าถึงเว็บไซต์ที่ไม่เหมาะสมในระหว่างการเรียนการสอน

---

## ✨ Feature Matrix

| Module | Description | Method |
|---|---|---|
| 🚫 **App Blocking** | บล็อก .exe เกม, Emulators, และเครื่องมือโกง (120+ รายการ) | Registry `DisallowRun` Policy |
| 🌐 **Web Filtering** | ปิดกั้นเว็บเกม, Cloud Gaming, และโซเชียล (200+ โดเมน) | DNS/Hosts file redirect |
| 🖼️ **Wallpaper Lock** | บังคับ Desktop/Lock Screen ของสถาบัน | Registry Group Policy |
| 🔒 **System Hardening** | ปิด TaskMgr, CMD, RegEdit, Control Panel | Registry Policy Keys |
| 🔌 **USB Control** | ปิด USB Storage (Mouse/KB ยังใช้ได้) | USBSTOR Service |
| ⏰ **Auto-Startup** | รันอัตโนมัติเมื่อ Logon | Task Scheduler |
| 🎨 **Adobe Blocker** | บล็อก Adobe Telemetry (3,500+ domains) | Hosts file merge |
| 🔑 **PIN Protection** | ป้องกัน Unlock ด้วยรหัส PIN | Config file |
| 📝 **Activity Logging** | บันทึกทุก action พร้อม timestamp | Log file |
| 📁 **Stealth Mode** | ซ่อนโฟลเดอร์ระบบจากนักเรียน | Hidden attribute |

---

## 📋 Comprehensive Blocklists
สคริปต์นี้มาพร้อมกับฐานข้อมูลการบล็อกที่ครอบคลุมถึง:
*   **Games:** Steam, Epic Games, Valorant, Garena (ROV, Free Fire), Roblox, Minecraft, Call of Duty, Apex Legends, ฯลฯ
*   **Emulators:** BlueStacks, LDPlayer, Nox, MEmu, GameLoop
*   **Websites:** เว็บเกม Browser (Y8, Poki, CrazyGames), Cloud Gaming (Xbox, Geforce Now), เว็บไซต์ที่ไม่เหมาะสม
*   **Tools:** โปรแกรมบันทึกหน้าจอ (OBS), โปรแกรมโกง (Cheat Engine), VPN และ Remote Desktop ต่างๆ

---

## 📂 โครงสร้างโปรเจค

```text
Student-Shield-AIO/
├── AIO_Student_Shield.bat       # ไฟล์หลักสำหรับ Admin (รันตัวนี้ตัวเดียว)
├── assets/
│   ├── hosts                    # Adobe Blocklist (3,500+ domains)
│   └── images/
│       ├── desktop.png          # ภาพ Desktop ของสถาบัน
│       └── lockscreen.png       # ภาพ Lock Screen ของสถาบัน
├── config/
│   ├── admin_pin.txt            # รหัส PIN สำหรับ Unlock (default: 1234)
│   ├── blacklist_apps.txt       # รายชื่อ .exe ที่ต้องบล็อก
│   └── blacklist_domains.txt    # รายชื่อเว็บที่ต้องบล็อก
├── logs/
│   └── shield.log               # บันทึกการทำงาน (สร้างอัตโนมัติ)
├── scripts/                     # สคริปต์ย่อยสำหรับใช้งานแบบแยกส่วน
│   ├── Block_Games_Apps.bat
│   ├── Block_WebGames.bat
│   ├── Lock_Wallpaper.bat
│   ├── System_Hardening.bat
│   ├── Unblock_All_Games.bat
│   └── Unlock_Wallpaper.bat
├── .gitignore
├── CHANGELOG.md
├── LICENSE
└── README.md
```

---

## 🚀 วิธีการใช้งาน

### 1. การเตรียมการ
*   ระบบปฏิบัติการ **Windows 10/11**
*   ต้องรันสคริปต์ด้วยสิทธิ์ **Administrator** เท่านั้น
*   เปลี่ยนรหัส PIN ใน `config/admin_pin.txt` ก่อนใช้งานจริง

### 2. การตั้งค่า
แก้ไขรายชื่อโปรแกรมหรือเว็บไซต์ที่ต้องการบล็อกได้ง่ายๆ:
*   `config/blacklist_apps.txt` — เพิ่มรายชื่อไฟล์ `.exe`
*   `config/blacklist_domains.txt` — เพิ่มรายชื่อเว็บไซต์
*   `config/admin_pin.txt` — เปลี่ยนรหัส PIN (default: `1234`)

### 3. การรันระบบ
1.  คลิกขวาที่ `AIO_Student_Shield.bat` → **Run as Administrator**
2.  เลือกโหมดที่ต้องการ:

| Option | Action |
|---|---|
| **[1]** | Lock Basics — ใช้มาตรการป้องกันพื้นฐานทั้งหมด |
| **[2]** | Unlock Basics — ปลดล็อกทั้งหมด (ต้องใส่ PIN) |
| **[3]** | จัดการ Wallpaper & Themes แยก |
| **[4]** | จัดการ Games & Apps แยก |
| **[5]** | จัดการ System Hardening & USB แยก |
| **[6]** | ตั้งค่า Auto-Startup |
| **[7]** | Adobe Telemetry Blocker |
| **[8]** | Exit |

### 4. สคริปต์แยกส่วน (Standalone)
สามารถใช้สคริปต์ใน `scripts/` แยกเดี่ยวได้ โดยไม่ต้องผ่าน AIO:
```
scripts/Block_Games_Apps.bat    → บล็อกเกมทั้งหมด
scripts/Block_WebGames.bat      → บล็อกเว็บเกม
scripts/Lock_Wallpaper.bat      → ล็อก Wallpaper
scripts/System_Hardening.bat    → Hardening ระบบ
scripts/Unblock_All_Games.bat   → ปลดบล็อกทั้งหมด
scripts/Unlock_Wallpaper.bat    → ปลดล็อก Wallpaper
```

---

## 🔧 Troubleshooting

| ปัญหา | วิธีแก้ |
|---|---|
| สคริปต์ไม่ทำงาน | คลิกขวา → Run as Administrator |
| ลืมรหัส PIN | แก้ไขไฟล์ `config/admin_pin.txt` |
| Wallpaper ไม่เปลี่ยน | ตรวจสอบว่ามีรูปใน `assets/images/` |
| เว็บยังเข้าได้ | รอ DNS cache flush หรือเปิด browser ใหม่ |
| Log file อยู่ไหน | `logs/shield.log` |

---

## ⚠️ คำเตือน

เครื่องมือนี้มีการแก้ไขค่า **Registry** และไฟล์ **Hosts** ของระบบ โปรดใช้งานด้วยความระมัดระวัง ผู้พัฒนาจะไม่รับผิดชอบต่อความเสียหายใดๆ ที่เกิดขึ้นจากการใช้งานที่ผิดพลาด

---

## 🤝 Contributing

1. Fork the repository
2. Create your feature branch (`git checkout -b feature/amazing-feature`)
3. Commit your changes (`git commit -m 'Add amazing feature'`)
4. Push to the branch (`git push origin feature/amazing-feature`)
5. Open a Pull Request

---

## 📝 License

Distributed under the MIT License. See [LICENSE](LICENSE) for more information.

---

**Developed with ❤️ for Educators.**
