#!/usr/bin/env bash
# ==============================================================================
# Hypriv OS — 1-Line Universal Installer & Deployment Engine
# Usage:
#   curl -sL https://raw.githubusercontent.com/HyprivTech/InstallHyprivOS/main/install.sh | sudo bash
# ==============================================================================

set -euo pipefail

COLOR_RESET="\033[0m"
COLOR_CYAN="\033[1;36m"
COLOR_GREEN="\033[1;32m"
COLOR_YELLOW="\033[1;33m"
COLOR_RED="\033[1;31m"

echo -e "${COLOR_CYAN}"
cat << "EOF"
  ██╗  ██╗██╗   ██╗██████╗ ██████╗ ██╗██╗   ██╗
  ██║  ██║╚██╗ ██╔╝██╔══██╗██╔══██╗██║██║   ██║
  ███████║ ╚████╔╝ ██████╔╝██████╔╝██║██║   ██║
  ██╔══██║  ╚██╔╝  ██╔═══╝ ██╔══██╗██║╚██╗ ██╔╝
  ██║  ██║   ██║   ██║     ██║  ██║██║ ╚████╔╝ 
  ╚═╝  ╚═╝   ╚═╝   ╚═╝     ╚═╝  ╚═╝╚═╝  ╚═══╝  OS
      Universal Linux Server Management Platform
EOF
echo -e "${COLOR_RESET}"

INSTALL_DIR="/opt/hypriv-os"
SERVICE_NAME="hypriv-os"
REPO_RAW="https://raw.githubusercontent.com/HyprivTech/InstallHyprivOS/main"
GITHUB_RELEASE_API="https://api.github.com/repos/HyprivTech/InstallHyprivOS/releases/latest"
DEFAULT_PORT="${HYPRIV_PORT:-3456}"
LOG_FILE="/tmp/hypriv-install.log"
: > "$LOG_FILE"

# Verify root permissions
if [ "$EUID" -ne 0 ]; then
  echo -e "${COLOR_RED}Error: Please run as root or with sudo:${COLOR_RESET}"
  echo "  curl -sL ${REPO_RAW}/install.sh | sudo bash"
  exit 1
fi

CURRENT_PCT=0
draw_bar() {
  local pct=$1
  local label=$2
  local width=30
  local filled=$((pct * width / 100))
  local empty=$((width - filled))
  local bar=""
  for ((i=0; i<filled; i++)); do bar+="█"; done
  for ((i=0; i<empty; i++)); do bar+="░"; done
  printf "\r\033[2K  \033[1;36m[\033[1;32m%s\033[1;36m]\033[0m \033[1;33m%3d%%\033[0m  %s" "$bar" "$pct" "$label"
}

progress_bar() {
  local target=$1
  local label=$2
  if [ "$target" -lt "$CURRENT_PCT" ]; then
    target=$CURRENT_PCT
  fi
  if [ -t 1 ]; then
    while [ "$CURRENT_PCT" -lt "$target" ]; do
      CURRENT_PCT=$((CURRENT_PCT + 1))
      draw_bar "$CURRENT_PCT" "$label"
      sleep 0.015
    done
    draw_bar "$target" "$label"
  else
    CURRENT_PCT=$target
    draw_bar "$target" "$label"
  fi
  if [ "$target" -ge 100 ]; then
    printf "\n"
  fi
}

progress_bar 0 "Starting Hypriv OS installer..."
progress_bar 10 "Checking system architecture & updating apt..."
ARCH=$(uname -m)
if [ "$ARCH" != "x86_64" ] && [ "$ARCH" != "amd64" ]; then
  echo "" >> "$LOG_FILE"
  echo "Warning: Detected architecture is ${ARCH}. Currently optimized for x86_64 / AMD64." >> "$LOG_FILE"
fi

apt-get update -qq >>"$LOG_FILE" 2>&1 || true
progress_bar 30 "Installing core packages (Nginx, Certbot, UFW, SSH, NetworkManager)..."
DEBIAN_FRONTEND=noninteractive apt-get install -y -qq \
  curl \
  wget \
  tar \
  gzip \
  unzip \
  zip \
  ufw \
  nginx \
  certbot \
  python3-certbot-nginx \
  openssh-server \
  network-manager \
  x11-xserver-utils \
  iproute2 \
  net-tools \
  ca-certificates >>"$LOG_FILE" 2>&1 || true

# Keep SSH & Internet active even when logged out or idle
systemctl enable --now ssh >/dev/null 2>&1 || systemctl enable --now sshd >/dev/null 2>&1 || true
systemctl enable --now NetworkManager >/dev/null 2>&1 || true

mkdir -p /etc/NetworkManager/conf.d
cat << 'NMEOF' > /etc/NetworkManager/conf.d/hypriv-always-online.conf
[connection]
wifi.powersave = 2
NMEOF

if command -v nmcli >/dev/null 2>&1; then
  while IFS= read -r uuid; do
    [ -n "$uuid" ] || continue
    nmcli con mod "$uuid" connection.permissions "" connection.autoconnect yes >/dev/null 2>&1 || true
  done < <(nmcli -t -f UUID con show 2>/dev/null || true)
fi

mkdir -p /etc/systemd/logind.conf.d
cat << 'LGEOF' > /etc/systemd/logind.conf.d/hypriv-server.conf
[Login]
KillUserProcesses=no
HandleLidSwitch=ignore
HandleLidSwitchExternalPower=ignore
HandleLidSwitchDocked=ignore
IdleAction=ignore
LGEOF
systemctl mask sleep.target suspend.target hibernate.target hybrid-sleep.target >/dev/null 2>&1 || true
loginctl enable-linger root >/dev/null 2>&1 || true
systemctl reload systemd-logind >/dev/null 2>&1 || true

if [ -d /etc/ssh/sshd_config.d ]; then
  cat << 'SSHEOF' > /etc/ssh/sshd_config.d/hypriv-keepalive.conf
ClientAliveInterval 60
ClientAliveCountMax 10
TCPKeepAlive yes
SSHEOF
  systemctl reload ssh >/dev/null 2>&1 || systemctl reload sshd >/dev/null 2>&1 || true
fi

progress_bar 50 "Setting up Node.js LTS & PM2 process manager..."
# Ensure Node.js and PM2 are available for multi-tenant users
if ! command -v node >/dev/null 2>&1; then
  curl -fsSL https://deb.nodesource.com/setup_20.x 2>/dev/null | bash - >/dev/null 2>&1
  DEBIAN_FRONTEND=noninteractive apt-get install -y -qq nodejs >/dev/null 2>&1
fi

if ! command -v pm2 >/dev/null 2>&1; then
  npm install -g pm2 --silent >/dev/null 2>&1 || true
  ln -sf "$(which pm2)" /usr/bin/pm2 2>/dev/null || true
fi

progress_bar 65 "Preparing Hypriv OS directory at ${INSTALL_DIR}..."
mkdir -p "${INSTALL_DIR}"
mkdir -p "${INSTALL_DIR}/data"
mkdir -p "${INSTALL_DIR}/data/nginx"
mkdir -p "${INSTALL_DIR}/data/users"
mkdir -p "${INSTALL_DIR}/data/backups"
mkdir -p /var/www

# Check if installing from local directory or downloading release
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" 2>/dev/null && pwd || echo "")"
if [ -n "$SCRIPT_DIR" ] && [ -f "${SCRIPT_DIR}/hypriv-os" ] && [ -d "${SCRIPT_DIR}/public" ]; then
  progress_bar 75 "Deploying Hypriv OS from local release bundle..."
  cp -f "${SCRIPT_DIR}/hypriv-os" "${INSTALL_DIR}/hypriv-os"
  rm -rf "${INSTALL_DIR}/public"
  cp -r "${SCRIPT_DIR}/public" "${INSTALL_DIR}/public"
else
  progress_bar 75 "Downloading latest Hypriv OS binary from GitHub..."
  TMP_DIR=$(mktemp -d)
  TAR_URL=""
  
  # Try GitHub Release asset first
  RELEASE_TAR=$(curl -sL "${GITHUB_RELEASE_API}" 2>/dev/null | grep -o 'https://[^"]*hypriv-os-linux-x86_64\.tar\.gz' | head -n 1 || true)
  if [ -n "$RELEASE_TAR" ]; then
    TAR_URL="$RELEASE_TAR"
  else
    # Fallback to main branch tarball in InstallHyprivOS
    TAR_URL="${REPO_RAW}/hypriv-os-linux-x86_64.tar.gz"
  fi

  if curl -sL --fail -o "${TMP_DIR}/hypriv-os.tar.gz" "$TAR_URL" >>"$LOG_FILE" 2>&1; then
    tar -xzf "${TMP_DIR}/hypriv-os.tar.gz" -C "${TMP_DIR}" >>"$LOG_FILE" 2>&1
    EXTRACTED_DIR=$(find "${TMP_DIR}" -maxdepth 1 -type d -name "hypriv-os*" | head -n 1)
    if [ -n "$EXTRACTED_DIR" ] && [ -f "${EXTRACTED_DIR}/hypriv-os" ]; then
      cp -f "${EXTRACTED_DIR}/hypriv-os" "${INSTALL_DIR}/hypriv-os"
      rm -rf "${INSTALL_DIR}/public"
      cp -r "${EXTRACTED_DIR}/public" "${INSTALL_DIR}/public"
    fi
  else
    mkdir -p "${INSTALL_DIR}/public"
    curl -sL -o "${INSTALL_DIR}/public/index.html" "${REPO_RAW}/public/index.html" >>"$LOG_FILE" 2>&1 || true
  fi
  rm -rf "${TMP_DIR}"
fi

# Ensure executable permissions
chmod +x "${INSTALL_DIR}/hypriv-os" 2>/dev/null || true
chmod -R 755 "${INSTALL_DIR}"
chmod -R 777 "${INSTALL_DIR}/data"
chmod -R 777 /var/www

# Configure admin credentials cleanly via hypriv-os binary (preserves existing users unless overridden)
HAD_EXISTING_USERS=0
if [ -f "${INSTALL_DIR}/data/users.json" ] && [ -s "${INSTALL_DIR}/data/users.json" ]; then
  HAD_EXISTING_USERS=1
fi

SETUP_USER="${HYPRIV_ADMIN_USER:-${HYPRIV_USER:-${ADMIN_USER:-admin}}}"
SETUP_PASS="${HYPRIV_ADMIN_PASS:-${HYPRIV_PASS:-${ADMIN_PASS:-admin123}}}"
CRED_PASSWORD_DISPLAY="${SETUP_PASS}"

if [ "$HAD_EXISTING_USERS" -eq 0 ] || [ -n "${HYPRIV_ADMIN_PASS:-}" ] || [ -n "${HYPRIV_PASS:-}" ] || [ -n "${ADMIN_PASS:-}" ] || [ -n "${HYPRIV_ADMIN_USER:-}" ] || [ -n "${HYPRIV_USER:-}" ] || [ -n "${ADMIN_USER:-}" ]; then
  if [ -x "${INSTALL_DIR}/hypriv-os" ]; then
    "${INSTALL_DIR}/hypriv-os" set-admin "${SETUP_USER}" "${SETUP_PASS}" >>"$LOG_FILE" 2>&1 || true
  fi
else
  # Read existing admin username from users.json
  EXISTING_ADMIN=$(python3 -c 'import json; d=json.load(open("'"${INSTALL_DIR}/data/users.json"'")); a=[u["username"] for u in d if u.get("role")=="admin"]; print(a[0] if a else "admin")' 2>/dev/null || echo "admin")
  SETUP_USER="${EXISTING_ADMIN:-admin}"
  CRED_PASSWORD_DISPLAY="(existing password kept — default was admin123; run 'sudo hypriv reset-password' to reset)"
fi

# Create Multi-Monitor Auto-Mirror Helper (/usr/local/bin/hypriv-mirror-displays)
cat << 'MDEOF' > /usr/local/bin/hypriv-mirror-displays
#!/usr/bin/env bash
# Automatically mirrors/duplicates screen across ALL connected monitors
command -v xrandr >/dev/null 2>&1 || exit 0

mirror_for_display() {
  local disp="$1"
  local auth="$2"
  export DISPLAY="$disp"
  [ -n "$auth" ] && [ -f "$auth" ] && export XAUTHORITY="$auth"

  local q
  q=$(xrandr --query 2>/dev/null) || return 1
  local outputs
  outputs=$(printf '%s\n' "$q" | awk '/ connected/{print $1}')
  local count
  count=$(printf '%s\n' "$outputs" | grep -c . || true)
  [ "$count" -eq 0 ] && return 0

  local primary
  primary=$(printf '%s\n' "$q" | awk '/ connected primary/{print $1; exit}')
  if [ -z "$primary" ]; then
    primary=$(printf '%s\n' "$outputs" | head -n 1)
  fi

  if [ "$count" -eq 1 ]; then
    xrandr --output "$primary" --primary --auto >/dev/null 2>&1 || true
    return 0
  fi

  # Turn all connected outputs on first so modes initialize
  while IFS= read -r out; do
    [ -n "$out" ] || continue
    xrandr --output "$out" --auto >/dev/null 2>&1 || true
  done <<< "$outputs"

  q=$(xrandr --query 2>/dev/null) || return 1

  # Find highest resolution common to all connected outputs
  local common_mode
  common_mode=$(printf '%s\n' "$q" | awk '
    / connected/ { out=$1; outs[out]=1; n++; next }
    / disconnected/ { out=""; next }
    out != "" && /^[[:space:]]+[0-9]+x[0-9]+/ {
      mode=$1
      if (!(out SUBSEP mode in seen)) {
        seen[out, mode]=1
        cnt[mode]++
      }
    }
    END {
      best=""; best_area=0
      for (m in cnt) {
        if (cnt[m] == n) {
          split(m, a, "x")
          area = a[1] * a[2]
          if (area > best_area) { best_area = area; best = m }
        }
      }
      print best
    }
  ')

  if [ -n "$common_mode" ]; then
    local args=(--output "$primary" --primary --mode "$common_mode")
    while IFS= read -r out; do
      [ -n "$out" ] || continue
      [ "$out" = "$primary" ] && continue
      args+=(--output "$out" --mode "$common_mode" --same-as "$primary")
    done <<< "$outputs"
    xrandr "${args[@]}" >/dev/null 2>&1 || true
  else
    # Fallback: use primary native mode and scale other monitors to match
    local pmode
    pmode=$(printf '%s\n' "$q" | awk -v p="$primary" '
      $1 == p && / connected/ { in_p=1; next }
      in_p && /connected|disconnected/ { in_p=0 }
      in_p && /^[[:space:]]+[0-9]+x[0-9]+/ { print $1; exit }
    ')
    if [ -n "$pmode" ]; then
      local args=(--output "$primary" --primary --mode "$pmode")
      while IFS= read -r out; do
        [ -n "$out" ] || continue
        [ "$out" = "$primary" ] && continue
        args+=(--output "$out" --auto --same-as "$primary" --scale-from "$pmode")
      done <<< "$outputs"
      xrandr "${args[@]}" >/dev/null 2>&1 || true
    fi
  fi
}

if [ -n "${DISPLAY:-}" ]; then
  mirror_for_display "$DISPLAY" "${XAUTHORITY:-}"
  exit 0
fi

for sock in /tmp/.X11-unix/X*; do
  [ -e "$sock" ] || continue
  dnum="${sock##*/X}"
  auth=""
  for cand in /root/.Xauthority /home/*/.Xauthority /run/user/*/gdm/Xauthority; do
    if [ -f "$cand" ]; then
      auth="$cand"
      break
    fi
  done
  mirror_for_display ":${dnum}" "$auth"
done
MDEOF
chmod +x /usr/local/bin/hypriv-mirror-displays

# Udev rule for monitor hotplug (HDMI/DP/VGA) + XDG autostart
mkdir -p /etc/udev/rules.d /etc/xdg/autostart
cat << 'UDEOF' > /etc/udev/rules.d/95-hypriv-monitor-hotplug.rules
ACTION=="change", SUBSYSTEM=="drm", RUN+="/bin/bash -c 'sleep 1; /usr/local/bin/hypriv-mirror-displays >/dev/null 2>&1 &'"
UDEOF
udevadm control --reload-rules >/dev/null 2>&1 || true

cat << 'DEOF' > /etc/xdg/autostart/hypriv-mirror-displays.desktop
[Desktop Entry]
Type=Application
Name=Hypriv Monitor Mirror
Exec=/usr/local/bin/hypriv-mirror-displays
Hidden=false
NoDisplay=true
X-GNOME-Autostart-enabled=true
DEOF

# Create dedicated CLI helper (/usr/local/bin/hypriv)
cat << 'EOF' > /usr/local/bin/hypriv
#!/usr/bin/env bash
set -e
CMD="${1:-help}"
case "$CMD" in
  status)
    systemctl status hypriv-os
    ;;
  restart)
    systemctl restart hypriv-os
    echo "Hypriv OS restarted."
    ;;
  stop)
    systemctl stop hypriv-os
    echo "Hypriv OS stopped."
    ;;
  start)
    systemctl start hypriv-os
    echo "Hypriv OS started."
    ;;
  logs)
    journalctl -u hypriv-os -f
    ;;
  mirror-displays)
    /usr/local/bin/hypriv-mirror-displays
    echo "Mirrored all connected monitors."
    ;;
  enable-kiosk)
    echo "Enabling Hypriv OS Kiosk Boot Display on tty1..."
    apt-get update -y
    DEBIAN_FRONTEND=noninteractive apt-get install -y xorg openbox x11-xserver-utils unclutter || true
    DEBIAN_FRONTEND=noninteractive apt-get install -y chromium-browser || DEBIAN_FRONTEND=noninteractive apt-get install -y chromium || true
    mkdir -p /etc/systemd/system/getty@tty1.service.d
    cat << 'KEOF' > /etc/systemd/system/getty@tty1.service.d/autologin.conf
[Service]
ExecStart=
ExecStart=-/sbin/agetty --autologin root --noclear %I $TERM
KEOF
    cat << 'XEOF' > /root/.xinitrc
#!/usr/bin/env bash
xset s off
xset -dpms
xset s noblank
unclutter -idle 3 -root &
openbox-session &
sleep 1
/usr/local/bin/hypriv-mirror-displays || true

# Background hotplug watcher: mirror any newly connected monitors automatically
(
  last_sig=""
  while true; do
    sig=$(xrandr --query 2>/dev/null | awk '/ connected/{printf "%s,", $1}')
    if [ -n "$sig" ] && [ "$sig" != "$last_sig" ]; then
      /usr/local/bin/hypriv-mirror-displays || true
      last_sig="$sig"
    fi
    sleep 3
  done
) &

BROWSER=$(command -v chromium-browser || command -v chromium || command -v google-chrome)
while true; do
  "$BROWSER" --no-sandbox --user-data-dir=/tmp/hypriv-kiosk --kiosk --noerrdialogs --disable-infobars --no-first-run --check-for-update-interval=31536000 "http://127.0.0.1:3456"
  sleep 2
done
XEOF
    chmod +x /root/.xinitrc
    if ! grep -q "Hypriv OS Kiosk" /root/.bash_profile 2>/dev/null; then
      cat << 'BEOF' >> /root/.bash_profile
# Hypriv OS Kiosk Auto-Start
if [ -z "$DISPLAY" ] && [ "$(tty)" = "/dev/tty1" ]; then
  exec startx
fi
BEOF
    fi
    systemctl daemon-reload
    echo "✔ Kiosk mode enabled! Reboot to boot directly into Hypriv OS."
    ;;
  disable-kiosk)
    rm -f /etc/systemd/system/getty@tty1.service.d/autologin.conf
    sed -i '/# Hypriv OS Kiosk Auto-Start/,+3d' /root/.bash_profile 2>/dev/null || true
    systemctl daemon-reload
    echo "✔ Kiosk mode disabled. Traditional terminal login restored."
    ;;
  uninstall)
    echo "Uninstalling Hypriv OS and restoring traditional terminal..."
    rm -f /etc/systemd/system/getty@tty1.service.d/autologin.conf
    sed -i '/# Hypriv OS Kiosk Auto-Start/,+3d' /root/.bash_profile 2>/dev/null || true
    systemctl stop hypriv-os 2>/dev/null || true
    systemctl disable hypriv-os 2>/dev/null || true
    rm -f /etc/systemd/system/hypriv-os.service
    systemctl daemon-reload
    rm -rf /opt/hypriv-os
    rm -f /usr/local/bin/hypriv /usr/bin/hypriv
    systemctl restart getty@tty1 2>/dev/null || true
    echo "✔ Hypriv OS uninstalled. Traditional terminal restored."
    ;;
  reset-password)
    echo "Resetting Admin Password..."
    read -sp "Enter New Admin Password: " NEW_PASS
    echo ""
    if [ -n "$NEW_PASS" ]; then
      /opt/hypriv-os/hypriv-os reset-password "$NEW_PASS"
      systemctl restart hypriv-os
      echo "✔ Admin password updated and service restarted."
    else
      echo "Error: Password cannot be empty."
      exit 1
    fi
    ;;
  *)
    echo "Hypriv OS CLI Tool"
    echo "Commands:"
    echo "  hypriv status          - Check service status"
    echo "  hypriv restart         - Restart Hypriv OS"
    echo "  hypriv stop            - Stop Hypriv OS"
    echo "  hypriv logs            - View live system logs"
    echo "  hypriv mirror-displays - Duplicate screen across all connected monitors"
    echo "  hypriv enable-kiosk    - Boot Ubuntu Server directly into Hypriv OS UI"
    echo "  hypriv disable-kiosk   - Restore traditional terminal login"
    echo "  hypriv uninstall       - Uninstall Hypriv OS & auto-restore terminal"
    echo "  hypriv reset-password  - Reset admin credentials"
    ;;
esac
EOF
chmod +x /usr/local/bin/hypriv
ln -sf /usr/local/bin/hypriv /usr/bin/hypriv 2>/dev/null || true

progress_bar 85 "Configuring firewall (all ports 1-65535 open) & multi-monitor display..."
ufw status >>"$LOG_FILE" 2>&1 || true
ufw default allow incoming >>"$LOG_FILE" 2>&1 || true
ufw default allow outgoing >>"$LOG_FILE" 2>&1 || true
ufw allow 1:65535/tcp comment 'All TCP Ports Open' >>"$LOG_FILE" 2>&1 || true
ufw allow 1:65535/udp comment 'All UDP Ports Open' >>"$LOG_FILE" 2>&1 || true
ufw --force enable >>"$LOG_FILE" 2>&1 || true

progress_bar 95 "Starting Hypriv OS SystemD service (${SERVICE_NAME})..."
cat << EOF > /etc/systemd/system/${SERVICE_NAME}.service
[Unit]
Description=Hypriv OS — Universal Linux Server Management Platform
After=network.target

[Service]
Type=simple
User=root
WorkingDirectory=${INSTALL_DIR}
ExecStart=${INSTALL_DIR}/hypriv-os
Restart=always
RestartSec=3
Environment=PORT=${DEFAULT_PORT}
Environment=NODE_ENV=production

[Install]
WantedBy=multi-user.target
EOF

systemctl daemon-reload >>"$LOG_FILE" 2>&1
systemctl enable ${SERVICE_NAME} >>"$LOG_FILE" 2>&1
systemctl restart ${SERVICE_NAME} >>"$LOG_FILE" 2>&1
progress_bar 100 "Hypriv OS installation complete!"

# Resolve server IP
SERVER_IP=$(curl -s -4 --connect-timeout 2 https://api.ipify.org 2>/dev/null || ip route get 8.8.8.8 2>/dev/null | awk '{print $7}' || echo "YOUR_SERVER_IP")

echo ""
echo -e "${COLOR_CYAN}================================================================${COLOR_RESET}"
echo -e "${COLOR_GREEN}✔ Hypriv OS has been successfully installed & running on port ${DEFAULT_PORT}!${COLOR_RESET}"
echo -e "${COLOR_CYAN}================================================================${COLOR_RESET}"
echo ""
echo -e "  🌐 Dashboard URL:   ${COLOR_YELLOW}http://${SERVER_IP}:${DEFAULT_PORT}${COLOR_RESET}"
echo -e "  👤 Admin Username:  ${COLOR_GREEN}${SETUP_USER}${COLOR_RESET}"
echo -e "  🔑 Admin Password:  ${COLOR_GREEN}${CRED_PASSWORD_DISPLAY}${COLOR_RESET}"
echo ""
echo -e "  ⚙️ Native SystemD Management:"
echo -e "     sudo hypriv status          - Check server status"
echo -e "     sudo hypriv restart         - Restart platform"
echo -e "     sudo hypriv reset-password  - Change admin password"
echo -e "     sudo hypriv logs            - Live logs"
echo -e "  📄 Install Log:     ${LOG_FILE}"
echo ""
