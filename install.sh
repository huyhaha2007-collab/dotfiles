#!/usr/bin/env bash
set -e

cd "$(dirname "$0")"

echo "==> 1. Cập nhật hệ thống và cài đặt các gói từ pkglist.txt..."
sudo pacman -Syu --needed --noconfirm - < pkglist.txt

if command -v yay &> /dev/null && [ -s aurlist.txt ]; then
    echo "==> 2. Cài đặt các gói AUR từ aurlist.txt..."
    yay -S --needed --noconfirm - < aurlist.txt
fi

echo "==> 3. Cài đặt giao diện đăng nhập SDDM hyprisland..."
sudo mkdir -p /usr/share/sddm/themes /etc/sddm.conf.d
sudo cp -rf sddm/hyprisland /usr/share/sddm/themes/
echo -e "[Theme]\nCurrent=hyprisland" | sudo tee /etc/sddm.conf.d/99-hyprisland.conf > /dev/null

echo "==> 4. Dọn cấu hình mặc định và bung dotfiles bằng GNU Stow..."
rm -rf ~/.config/hypr ~/.config/kitty ~/.config/fastfetch ~/.zshrc
stow .

echo "==> 5. Kích hoạt SDDM và làm sạch biến môi trường..."
sudo systemctl enable sddm.service
echo "Hoàn tất! Hãy khởi động lại máy (reboot) để áp dụng toàn bộ giao diện."
