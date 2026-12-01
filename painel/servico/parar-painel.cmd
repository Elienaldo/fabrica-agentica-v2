@echo off
rem Encerra so o processo do servico do painel (powershell com -File ...servico-painel.ps1 na
rem linha de comando). Nao mexe em outros PowerShell. Esta janela fecha sozinha.
powershell.exe -NoProfile -ExecutionPolicy Bypass -WindowStyle Hidden -Command "Get-CimInstance Win32_Process -Filter \"Name='powershell.exe'\" | Where-Object { $_.ProcessId -ne $PID -and $_.CommandLine -like '*-File*servico-painel.ps1*' } | ForEach-Object { Stop-Process -Id $_.ProcessId -Force }"
