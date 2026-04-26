@echo off
setlocal enabledelayedexpansion
set "QCTRL_DIR=%USERPROFILE%\.qctrl"
mkdir "%QCTRL_DIR%" 2>nul

echo === QCTRL: быстрая настройка ===
set /p SYSTEM_PROMPT="Системный промпт (например, Ты полезный ассистент. Отвечай кратко.): "
set /p AI_COMMAND="Команда вызова ИИ с {} (например, tgpt ""{}""): "

(
echo SYSTEM_PROMPT=!SYSTEM_PROMPT!
echo AI_COMMAND=!AI_COMMAND!
) > "%QCTRL_DIR%\qctrl.conf"

copy /y "%~dp0qctrl.ps1" "%QCTRL_DIR%\qctrl.ps1" >nul

:: Создаём ярлык в меню "Пуск" и назначаем горячую клавишу Ctrl+Q
set "LINK=%APPDATA%\Microsoft\Windows\Start Menu\Programs\QCTRL.lnk"
powershell -Command ^
"$ws = New-Object -ComObject WScript.Shell; $s = $ws.CreateShortcut('%LINK%'); $s.TargetPath = 'powershell.exe'; $s.Arguments = '-WindowStyle Hidden -File \"%QCTRL_DIR%\qctrl.ps1\"'; $s.Hotkey = 'Ctrl+Q'; $s.Save()"

echo.
echo Ярлык QCTRL создан в меню Пуск с горячей клавишей Ctrl+Q.
echo Теперь из любого приложения нажмите Ctrl+Q для вызова ассистента.
pause