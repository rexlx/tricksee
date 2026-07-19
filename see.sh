#!/usr/bin/env bash

# Exit immediately if a command exits with a non-zero status
set -e

echo "=========================================="
echo " Starting Debian 13 System Setup Script"
echo "=========================================="

# 1. Update the OS
echo "--> Updating package lists and upgrading system packages..."
sudo apt update && sudo apt upgrade -y

# 2. Install Vim, VLC, and Torrent Client (Transmission)
echo "--> Installing Vim, VLC, and Transmission..."
sudo apt install -y vim vlc transmission-gtk curl wget git

# 3. Install the Latest Version of Go
echo "--> Fetching and installing the latest Go version..."
# Find the latest Go linux-amd64 tarball URL
LATEST_GO_VERSION=$(curl -s https://go.dev/VERSION?m=text | head -n 1)
GO_TARBALL="${LATEST_GO_VERSION}.linux-amd64.tar.gz"
GO_DOWNLOAD_URL="https://go.dev/dl/${GO_TARBALL}"

echo "    Downloading ${LATEST_GO_VERSION}..."
wget -q --show-progress "${GO_DOWNLOAD_URL}"

# Remove old installation if exists and extract
sudo rm -rf /usr/local/go
sudo tar -C /usr/local -xzf "${GO_TARBALL}"
rm "${GO_TARBALL}"

# Set up system-wide environment variables for Go if not already present
if ! grep -q "/usr/local/go/bin" /etc/profile; then
    echo 'export PATH=$PATH:/usr/local/go/bin' | sudo tee -a /etc/profile
fi

# Set up user paths for the current execution session
export PATH=$PATH:/usr/local/go/bin

# 4. Generate .vimrc for Go Development with Habamax
echo "--> Generating ~/.vimrc with Go development configurations..."
cat << 'EOF' > "$HOME/.vimrc"
" General Quality of Life Settings
set number
set relativenumber
set syntax=on
set hidden
set clipboard=unnamedplus

" Formatting & Tabs
set tabstop=4
set shiftwidth=4
set expandtab
set smartindent

" Go-Specific Configurations
autocmd BufNewFile,BufRead *.go setlocal noexpandtab tabstop=4 shiftwidth=4

" Color Scheme Setup
" habamax is built into Vim 9.0+. If fallback is needed, colorscheme stays clean.
silent! colorscheme habamax

" Optional: Enable filetype plugins and indentation for Go
filetype plugin indent on
EOF

# 5. Switch GNOME Desktop to Dark Mode
# Switches both the legacy GTK-3 themes and modern Libadwaita/GTK-4 color schemes
echo "--> Switching GNOME desktop environment to dark mode..."
if command -v gsettings &> /dev/null; then
    gsettings set org.gnome.desktop.interface color-scheme 'prefer-dark'
    gsettings set org.gnome.desktop.interface gtk-theme 'Adwaita-dark'
    echo "    GNOME dark mode options set successfully."
else
    echo "    gsettings not found or not in a graphical environment. Skipping dark mode."
fi

echo "=========================================="
echo " Setup complete! Please log out/log back "
echo " in or source /etc/profile to use 'go'."
su -c "vlc 'https://cdn-uw2-prod.tsv2.amagi.tv/linear/amg00488-foxdigital-livenowbyfox-lgus/playlist.m3u8'" user
