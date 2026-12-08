@echo off
echo Gerando o APP DE TESTE (AGENDA TESTE)...
cd /d %~dp0..
set SHEET=
if exist data_config.teste.json (set SHEET=--dart-define-from-file=data_config.teste.json) else (echo Aviso: sem data_config.teste.json, o app usa os dados de exemplo.)
set AGENDA_TESTE=1
flutter build apk --release --split-per-abi --target-platform android-arm64 %SHEET% --dart-define=APP_ENV=teste
set RESULT=%errorlevel%
set AGENDA_TESTE=
if %RESULT% neq 0 (
    echo Falha ao gerar o APK de teste.
    pause
    exit /b 1
)
echo.
echo APK de teste: build\app\outputs\flutter-apk\app-arm64-v8a-release.apk
echo Instale com scripts\install-apk-teste.bat (fica ao lado do app real).
pause
