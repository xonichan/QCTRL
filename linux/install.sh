#!/bin/bash
# =============================================================================
# QCTRL – установка под Linux
# =============================================================================
set -e
CONF="$HOME/.qctrl.conf"
BIN_DIR="$HOME/.local/bin"
mkdir -p "$BIN_DIR"

echo "=== QCTRL: быстрая настройка ==="
read -p "Системный промпт (например, 'Ты полезный ассистент. Отвечай кратко.'): " SYSTEM_PROMPT
read -p "Команда вызова ИИ с {} (например, llm prompt \"{}\"): " AI_COMMAND

cat > "$CONF" <<EOF
SYSTEM_PROMPT=$SYSTEM_PROMPT
AI_COMMAND=$AI_COMMAND
EOF

# Копируем основной скрипт и делаем исполняемым
cp "$(dirname "$0")/qctrl-dialog.sh" "$BIN_DIR/"
chmod +x "$BIN_DIR/qctrl-dialog.sh"

# Регистрация горячей клавиши в GNOME
if command -v gsettings &> /dev/null; then
    # Назначаем одно собственное сочетание custom0
    gsettings set org.gnome.settings-daemon.plugins.media-keys custom-keybindings \
        "['/org/gnome/settings-daemon/plugins/media-keys/custom-keybindings/custom0/']"
    gsettings set org.gnome.settings-daemon.plugins.media-keys.custom-keybinding:/org/gnome/settings-daemon/plugins/media-keys/custom-keybindings/custom0/ \
        name 'QCTRL'
    gsettings set org.gnome.settings-daemon.plugins.media-keys.custom-keybinding:/org/gnome/settings-daemon/plugins/media-keys/custom-keybindings/custom0/ \
        command "$BIN_DIR/qctrl-dialog.sh"
    gsettings set org.gnome.settings-daemon.plugins.media-keys.custom-keybinding:/org/gnome/settings-daemon/plugins/media-keys/custom-keybindings/custom0/ \
        binding '<Ctrl>q'
    echo "Горячая клавиша Ctrl+Q зарегистрирована в GNOME."
else
    echo "Для завершения настройки вручную назначьте горячую клавишу Ctrl+Q на команду:"
    echo "  $BIN_DIR/qctrl-dialog.sh"
fi

echo "Установка завершена. Нажмите Ctrl+Q для вызова ассистента."