@echo off
rem Sobe o servico local do painel de demandas e abre http://127.0.0.1:8790/ no navegador.
rem Para parar: feche esta janela ou aperte Ctrl+C.
cd /d "%~dp0"
start "" /b powershell.exe -NoProfile -WindowStyle Hidden -Command "Start-Sleep -Seconds 2; Start-Process 'http://127.0.0.1:8790/'"
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0servico-painel.ps1"
echo.
pause
