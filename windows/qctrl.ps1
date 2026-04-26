<#
.SYNOPSIS
    QCTRL – горячий вызов ИИ-ассистента (Windows)
.DESCRIPTION
    Читает конфиг qctrl.conf, показывает InputBox для ввода запроса,
    объединяет с системным промптом и выполняет команду AI в отдельном
    окне командной строки.
.NOTES
    Конфигурация: %USERPROFILE%\.qctrl\qctrl.conf
#>

$confFile = "$env:USERPROFILE\.qctrl\qctrl.conf"
if (-not (Test-Path $confFile)) {
    [System.Windows.MessageBox]::Show("Конфиг не найден. Запустите install.bat", "QCTRL")
    exit
}

# Чтение конфига
$conf = Get-Content $confFile -Raw
$conf -match 'SYSTEM_PROMPT=(.*)' | Out-Null
$systemPrompt = $Matches[1].Trim()
$conf -match 'AI_COMMAND=(.*)' | Out-Null
$aiCmd = $Matches[1].Trim()

# Диалог ввода
Add-Type -AssemblyName Microsoft.VisualBasic
$userPrompt = [Microsoft.VisualBasic.Interaction]::InputBox("Введите запрос:", "QCTRL", "")
if (-not $userPrompt) { exit }

# Склейка
$fullPrompt = "$systemPrompt`n$userPrompt"
# Экранирование двойных кавычек (удвоение)
$escapedPrompt = $fullPrompt.Replace('"', '""')
$command = $aiCmd.Replace("{}", $escapedPrompt)

# Запуск в новом окне cmd с ключом /k (окно останется после выполнения)
Start-Process cmd -ArgumentList "/k $command"