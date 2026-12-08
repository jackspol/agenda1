@echo off
echo Mostrando o log da Agenda (feche a janela para parar)...
echo Os erros aparecem aqui em tempo real.
echo.
"%LOCALAPPDATA%\Android\Sdk\platform-tools\adb.exe" logcat -c
"%LOCALAPPDATA%\Android\Sdk\platform-tools\adb.exe" logcat -s flutter
