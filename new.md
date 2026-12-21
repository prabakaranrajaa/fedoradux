FedoraDux 🐧

My personal Fedora Linux setup — automated, minimal, and beautiful.

FedoraDux is my personal Fedora Minimal installation and dotfiles project. It automates the installation and configuration of my favorite Linux applications, development tools, terminal utilities, fonts, and desktop environment.

Built around Hyprland + DUX Modular Shell + Kitty + Zsh + Neovim.

✨ Features
OS: Fedora Linux Minimal
Window Manager: Hyprland
Desktop Shell: DUX Modular Shell (DMS)
Terminal: Kitty
Browser: Zen Browser
Shell: Zsh
Editor: Neovim
File Manager: Yazi
Font: JetBrainsMono Nerd Font
Dotfiles Manager: GNU Stow
System Information: Fastfetch
File Utilities: Eza, Zoxide, Ripgrep
Media Player: MPV
System Monitoring: Btop and Htop
🖥️ Applications
Application	Purpose
Hyprland	Wayland compositor
DUX Modular Shell	Desktop shell and widgets
Kitty	GPU-accelerated terminal
Zen Browser	Web browser
Neovim	Text editor
Yazi	Terminal file manager
Zsh	Shell
Fastfetch	System information
Eza	Modern ls replacement
Zoxide	Smart directory navigation
Ripgrep	Fast text search
MPV	Media player
Btop	System monitor
Htop	Process monitor
Cmatrix	Terminal animation
GNU Stow	Dotfiles manager
🚀 Installation
1. Install Fedora Minimal

Perform a fresh Fedora Minimal installation and boot into your user account.

2. Install Git
bash
sudo dnf upgrade --refresh -y
sudo dnf install git -y

3. Clone FedoraDux
bash
git clone https://github.com/prabakaranrajaa/fedoradux.git

4. Enter the directory
bash
cd fedoradux

5. Run the installer
bash
chmod +x install.sh
./install.sh


The installer will configure your Fedora environment and install the selected applications.

6. Reboot
bash
sudo reboot

📦 COPR Repositories

FedoraDux uses the following COPR repositories:

sneexy/zen-browser
lihaohong/yazi
🔤 Fonts

FedoraDux uses JetBrainsMono Nerd Font.

Install manually:

bash
mkdir -p ~/.local/share/fonts/JetBrainsMono

cd /tmp

curl -fLo JetBrainsMono.zip \
  https://github.com/ryanoasis/nerd-fonts/releases/latest/download/JetBrainsMono.zip

unzip -o JetBrainsMono.zip \
  -d ~/.local/share/fonts/JetBrainsMono

fc-cache -fv


Verify installation:

bash
fc-list | grep -i "JetBrainsMono Nerd Font"

🗂️ Dotfiles Structure
text
fedoradux/
├── install.sh
├── README.md
├── fastfetch/
├── kitty/
├── nvim/
├── zsh/
├── yazi/
└── hyprland/


Each configuration directory is managed using GNU Stow.

Apply dotfiles manually
bash
stow fastfetch
stow kitty
stow nvim
stow zsh
stow yazi
stow hyprland

🛠️ Useful Commands
Update Fedora
bash
sudo dnf upgrade --refresh -y

Update FedoraDux
bash
cd ~/fedoradux
git pull

Reapply dotfiles
bash
stow --restow fastfetch kitty nvim zsh yazi hyprland

Check Hyprland
bash
hyprctl version

Check Kitty
bash
kitty --version

Check DUX Modular Shell
bash
dms --version

⚙️ Philosophy
Keep Fedora minimal.
Install only the applications I need.
Manage configurations with GNU Stow.
Automate repetitive installation tasks.
Keep everything reproducible.
Build a clean, fast, and beautiful Linux desktop.
📸 Screenshots

Screenshots of my FedoraDux desktop will be added here.

<!-- Add screenshots here -->

⚠️ Disclaimer

This is my personal Fedora configuration and dotfiles project.

The installation script may modify system packages, repositories, shell settings, and user configuration files. Review the scripts before running them.

Tested Configuration
Fedora Linux Minimal
Hyprland 0.57.2
Kitty 0.51.1
DUX Modular Shell 2.1.2
AMD Radeon Graphics

Other Fedora versions and hardware configurations may require adjustments.

📜 License

This project is licensed under the MIT License. See LICENSE for details.

Made with ❤️ on Fedora Linux.
