# Captura la pantalla del emulador Android a un PNG.
# Uso: powershell -File tools\capture_emulator.ps1 [salida.png]
param(
    [string]$Out = "screenshots\emulator.png"
)

$sdk = "$env:LOCALAPPDATA\Android\Sdk"
$adb = "$sdk\platform-tools\adb.exe"

New-Item -ItemType Directory -Force -Path (Split-Path $Out) | Out-Null

# Espera a que haya un dispositivo online
$deadline = (Get-Date).AddSeconds(30)
while ((Get-Date) -lt $deadline) {
    $state = (& $adb get-state 2>$null | Out-String).Trim()
    if ($state -eq "device") { break }
    Start-Sleep -Seconds 2
}

# Captura cruda (sin re-encoding para no romper PNG)
$bytes = & $adb exec-out screencap -p
[System.IO.File]::WriteAllBytes((Resolve-Path .).Path + "\" + $Out, $bytes)
Write-Host "Captura guardada en $Out ($($bytes.Length) bytes)"
