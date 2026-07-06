#!/bin/bash

# Ensure script is run as root
if [ "$EUID" -ne 0 ]; then
    echo "This installation script must be run as root (using sudo)."
    exit 1
fi

SCRIPT_DIR="$(dirname "$(readlink -f "$0")")"
REPO_RAW_URL="https://raw.githubusercontent.com/bywarmx/ram-monitor-linux/main"

# Function to download file if not exists locally
get_file() {
    local filename="$1"
    local dest="$2"
    if [ -f "$SCRIPT_DIR/$filename" ]; then
        echo "Using local $filename"
        cp "$SCRIPT_DIR/$filename" "$dest"
    else
        echo "Downloading $filename from GitHub..."
        if command -v curl >/dev/null 2>&1; then
            curl -fsSL "$REPO_RAW_URL/$filename" -o "$dest"
        elif command -v wget >/dev/null 2>&1; then
            wget -qO "$dest" "$REPO_RAW_URL/$filename"
        else
            echo "Error: Neither curl nor wget is installed. Cannot download files."
            exit 1
        fi
    fi
}

echo "Installing RAM Monitor script..."
get_file "ram_monitor.sh" "/usr/local/bin/ram_monitor.sh"
chmod +x /usr/local/bin/ram_monitor.sh

echo "Installing systemd service..."
get_file "ram_monitor.service" "/etc/systemd/system/ram_monitor.service"

echo "Reloading systemd and enabling service..."
systemctl daemon-reload
systemctl enable ram_monitor.service
systemctl restart ram_monitor.service

echo "Checking service status..."
systemctl status ram_monitor.service --no-pager

echo "RAM Monitor installed and running successfully!"
echo "You can check the logs using: tail -f /var/log/ram_monitor.log"
