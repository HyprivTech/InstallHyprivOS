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
- **Domain & Hosting + Nginx & SSL**: Deploy static, Node.js, or Python apps to custom domains with automated Nginx configs and Let's Encrypt SSL certificates.
- **File Manager & Web Project IDE**: Full server file explorer, archive extraction, permissions management, code editor, and live terminal.
- **PM2 & Process Supervision**: Manage Node.js / app processes with live port detection, resource metrics, and logs.
- **Multi-Engine Database Suite**: Manage MariaDB/MySQL, PostgreSQL, MongoDB, and Redis with 1-click backups and connection strings.
- **Ports & UFW Firewall**: Control open ports, LAN rules, and UFW policies visually.
- **GitHub Manager & Hypriv Mailbox**: Connect GitHub tokens for commit/push workflows and administer local mailboxes & cron jobs.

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

- ⚡ **Lightning Fast Setup**: Get your server management dashboard up and running in under a minute with a single command.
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
3. You will be prompted to choose a **Port** (default: `3456`) and set your **Admin Username** (default: `admin`) & **Admin Password** (default: `admin123`).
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
