@echo off
echo Rodando a Agenda no celular conectado (release)...
cd /d %~dp0..
set SHEET=
if exist data_config.json (set SHEET=--dart-define-from-file=data_config.json)
flutter run --release %SHEET%
