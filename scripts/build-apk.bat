@echo off
echo Gerando APK de release (arm64)...
cd /d %~dp0..
set SHEET=
if exist data_config.json (set SHEET=--dart-define-from-file=data_config.json) else (echo Aviso: sem data_config.json, o app usa os dados de exemplo.)
flutter build apk --release --split-per-abi --target-platform android-arm64 %SHEET%
if %errorlevel% neq 0 (
    echo Falha ao gerar o APK.
    pause
    exit /b 1
)
echo.
echo APK gerado em build\app\outputs\flutter-apk\app-arm64-v8a-release.apk
pause
