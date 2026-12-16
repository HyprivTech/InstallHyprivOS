<p align="center">
  <img src="assets/logo.png" alt="Hypriv OS Logo" width="110" />
</p>

<h1 align="center">Hypriv OS</h1>
<p align="center">
  <strong>Universal Linux Server Management Platform</strong><br/>
  Lightweight, High-Performance Rust Core & Interactive Desktop Web Environment
</p>

---

## 🚀 What is Hypriv OS?

**Hypriv OS** is a lightweight, powerful, and secure **Universal Linux Server Management Platform**. Engineered with a native **Rust (Axum + Tokio)** backend and an intuitive browser-based OS desktop, it simplifies Linux server administration into a single unified dashboard.

Whether you manage a single VPS or client hosting infrastructure, **Hypriv OS** puts complete control at your fingertips:
- **Domain & Hosting + Nginx & SSL**: Adding a domain automatically creates Nginx config for that domain serving `projects/<domain>/dist` statically, with manual Nginx editing, proxy port switching, reload, and Let's Encrypt Certbot SSL.
- **File Manager & VS Code-Style IDE**: Full server file explorer with file preview (images, PDF, audio, video, code), download, copy/cut/paste, and delete; code editor with VS Code Dark+/Light+ themes, Run/Build commands, drag-resizable terminal height, and automatic folder `cwd` sync.
- **PM2 & System Service Control**: Complete PM2 table (Name, Port, Project Directory, per-row Restart/Logs/Flush/Delete + bulk Restart All, Delete All, Flush All, PM2 Save) plus System Monitor views for running servers/apps and startup boot services.
- **Multi-Engine Database Suite + Cron Backups**: Install MariaDB, PostgreSQL, or MongoDB; manage databases/users, reset passwords, view/download/restore backups, and schedule daily automated backup cron jobs.
- **Day & Night Theme + Hardware Controls**: Instant Start-menu Day/Night theme toggle, responsive mobile layout, multi-monitor mirror support, and admin-only taskbar hardware controls (Windows-style Wi-Fi flyout, LAN status, and accurate battery/AC telemetry).
- **Ports & UFW Firewall + Persistence**: Open-port firewall defaults with visual UFW policy management, plus persistent SSH and network connectivity even when logged out.

---

## 📸 Screenshots

### 🔐 Secure Login Screen
<p align="center">
  <img src="assets/login.png" alt="Hypriv OS Login Page" width="100%" />
</p>

### 🖥️ Desktop Dashboard & Live Telemetry
<p align="center">
  <img src="assets/dashboard.png" alt="Hypriv OS Desktop Dashboard" width="100%" />
</p>

### ℹ️ About Hypriv OS & Auto Updates
<p align="center">
  <img src="assets/about.png" alt="About Hypriv OS and Updates" width="100%" />
</p>

---

## ✨ Key Features & Benefits

- ⚡ **Lightning Fast Setup**: Get your server management dashboard up and running in under a minute with a single command and clean 0–100% progress bar.
- 🌓 **Day & Night Themes + Mobile-Ready UI**: Switch seamlessly between polished Day and Night themes directly from the Start menu on desktop or mobile browsers.
- 🛡️ **Highly Secure**: Built-in bcrypt authentication, JWT sessions, optional 2-Step Verification (SMTP OTP), and integrated UFW firewall management.
- 📊 **Real-Time Monitoring**: Live telemetry gauges for CPU load, RAM usage, Disk storage, Server IPv4/IPv6, and active processes.
- 📦 **Zero Source Exposure**: Ships as a single self-contained native binary with embedded web assets for maximum speed and security.
- 🛠️ **Built-in CLI Tool**: Comes with a dedicated `hypriv` CLI tool for quick administrative tasks like password resets and log inspection directly from your terminal.
- 🔧 **Native SystemD Integration**: Runs persistently as `hypriv-os.service` — automatically starts on boot and restarts on failure without external core process managers.

---

## ⚙️ System Requirements

Before installing, ensure your server meets the following requirements:

- **Operating System**: Ubuntu (`20.04` / `22.04` / `24.04` LTS) or Debian (`11` / `12`)
- **Architecture**: AMD64 (`x86_64`)
- **Permissions**: Root access or `sudo` privileges

---

## 📥 Installation

Installing **Hypriv OS** is quick and straightforward. Connect to your server via SSH and run:

```bash
curl -sL https://raw.githubusercontent.com/HyprivTech/InstallHyprivOS/main/install.sh | sudo bash
```

### During Installation:
1. The script automatically verifies your OS and system architecture (`x86_64`).
2. It installs all required background dependencies (`nginx`, `certbot`, `ufw`, `nodejs`, `pm2`, `openssl`, etc.).
3. You will be prompted to choose a **Port** (default: `3456`) and set your **Admin Username** (default: `admin`) & **Admin Password** (default: `admin123`), and your exact login credentials & URL are displayed clearly once installation completes.
4. A random production `JWT_SECRET` is generated, firewall rules are configured, and `hypriv-os.service` is enabled and started immediately.

> **Non-interactive / Automated Install:**
> ```bash
> curl -sL https://raw.githubusercontent.com/HyprivTech/InstallHyprivOS/main/install.sh | sudo HYPRIV_PORT=3456 HYPRIV_ADMIN_USER=admin HYPRIV_ADMIN_PASS='YourStrongPass' bash
> ```

---

## 🖥️ Getting Started

After installation finishes, open your web browser and navigate to your server IP and configured port (default `3456`):

```text
http://<YOUR-SERVER-IP>:3456
```

Log in with the **Admin Username** and **Password** you configured during installation.

---

## 🔧 Native System Management (No PM2 Required for Core)

Hypriv OS runs as a **Native SystemD Service** (`hypriv-os.service`), so it starts automatically whenever your server boots or reboots.

### Standard SystemD Commands

```bash
# Check service status
sudo systemctl status hypriv-os

# Restart the platform
sudo systemctl restart hypriv-os

# Stop the platform
sudo systemctl stop hypriv-os

# View live server logs
sudo journalctl -u hypriv-os -f
```

### Built-in `hypriv` CLI Commands

```bash
sudo hypriv status           # Check service status
sudo hypriv restart          # Restart Hypriv OS
sudo hypriv stop             # Stop Hypriv OS
sudo hypriv start            # Start Hypriv OS
sudo hypriv logs             # View live logs
sudo hypriv reset-password   # Reset admin password interactively
sudo hypriv version          # Show installed version
```

---

## 🤝 Support & Feedback

If you encounter any issues or have feature requests, please feel free to open an issue in this repository.

---


## ☕ Support Hypriv OS

### Fuel the Future of Server Management 🚀

If Hypriv OS makes your server management easier, consider supporting its development.

Every contribution helps us build better tools, introduce new features, and make Linux server management more powerful.

<p align="center">
  <img src="assets/upi-qr.png" alt="Hypriv OS UPI Payment QR Code" width="260" />
  <br/>
  <strong>SCAN • PAY • SUPPORT</strong>
  <br/><br/>
  <strong>UPI ID</strong>
  <br/>
  <code>hyprivos@nyes</code>
  <br/><br/>
  <sub>Thank you for supporting independent development ❤️</sub>
</p>


---

<p align="center">
  Built with ❤️ for Linux Administrators.
</p>
