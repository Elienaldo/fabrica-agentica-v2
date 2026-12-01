@echo off
rem Sobe o servico local do painel de demandas em segundo plano (sem janela e sem icone na
rem barra de tarefas) e abre http://127.0.0.1:8790/ no navegador. Se ja estiver no ar, so abre
rem o navegador. Esta janela fecha sozinha. O servico desliga sozinho ~30 s depois que a
rem ultima aba do painel fecha; para parar antes: parar-painel.cmd.
cd /d "%~dp0"
powershell.exe -NoProfile -ExecutionPolicy Bypass -WindowStyle Hidden -Command "$ps1 = Join-Path '%~dp0' 'servico-painel.ps1'; $ativo = @(Get-CimInstance Win32_Process -Filter \"Name='powershell.exe'\" | Where-Object { $_.ProcessId -ne $PID -and $_.CommandLine -like '*-File*servico-painel.ps1*' }); if (-not $ativo.Count) { Start-Process powershell.exe -WindowStyle Hidden -WorkingDirectory '%~dp0' -ArgumentList '-NoProfile','-ExecutionPolicy','Bypass','-WindowStyle','Hidden','-File',('\"' + $ps1 + '\"'); Start-Sleep -Seconds 2 }; Start-Process 'http://127.0.0.1:8790/'"
