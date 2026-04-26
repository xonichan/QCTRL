#!/bin/bash
# =============================================================================
# QCTRL – горячий вызов ИИ-ассистента (Linux)
# =============================================================================
#
# Скрипт открывает диалоговое окно для ввода запроса, склеивает его с
# системным промптом из ~/.qctrl.conf и выполняет команду ИИ в новом
# окне терминала. Предназначен для запуска по глобальной горячей клавише.
#
# Конфигурация: ~/.qctrl.conf
#   SYSTEM_PROMPT  - автоматически подставляемый текст
#   AI_COMMAND     - команда с плейсхолдером {}, например: llm prompt "{}"
# Зависимости: zenity (рекомендуется) или python3-tk; любой терминал.

CONF="$HOME/.qctrl.conf"
if [ ! -f "$CONF" ]; then
    notify-send "QCTRL" "Конфиг не найден. Запустите install.sh"
    exit 1
fi
source "$CONF"

# Диалог ввода
if command -v zenity &>/dev/null; then
    USER_PROMPT=$(zenity --entry --title="QCTRL" --text="Введите запрос:" --width=400)
elif python3 -c "import tkinter" &>/dev/null; then
    USER_PROMPT=$(python3 - <<EOF
import tkinter as tk
from tkinter import simpledialog
root = tk.Tk()
root.withdraw()
p = simpledialog.askstring("QCTRL", "Введите запрос:")
print(p if p else "")
EOF
)
else
    notify-send "QCTRL" "Нет инструмента для диалога (установите zenity или python3-tk)"
    exit 1
fi

[ -z "$USER_PROMPT" ] && exit 0

FULL_PROMPT="$SYSTEM_PROMPT
$USER_PROMPT"
# Экранируем двойные кавычки для безопасной подстановки в командную строку
FULL_PROMPT_ESC=$(echo "$FULL_PROMPT" | sed 's/"/\\"/g')
COMMAND=$(echo "$AI_COMMAND" | sed "s|{}|$FULL_PROMPT_ESC|g")

# Поиск доступного терминала
TERM=$(which gnome-terminal 2>/dev/null || which xfce4-terminal 2>/dev/null || \
       which konsole 2>/dev/null || which xterm 2>/dev/null)
if [ -n "$TERM" ]; then
    $TERM -e bash -c "$COMMAND; echo; read -p 'Нажмите Enter для закрытия...'"
else
    notify-send "QCTRL" "Терминал не найден, команда запущена в фоне."
    bash -c "$COMMAND" &
fi