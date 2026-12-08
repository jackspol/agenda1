@echo off
echo Instalando o APK DE TESTE no celular conectado...
cd /d %~dp0..
"%LOCALAPPDATA%\Android\Sdk\platform-tools\adb.exe" install -r build\app\outputs\flutter-apk\app-arm64-v8a-release.apk
if %errorlevel% neq 0 (
    echo Falha na instalacao. O celular esta conectado e com depuracao USB?
    pause
    exit /b 1
)
"%LOCALAPPDATA%\Android\Sdk\platform-tools\adb.exe" shell monkey -p br.com.spolavori.agenda.teste -c android.intent.category.LAUNCHER 1 >nul
echo App de teste instalado e aberto no celular.
pause
