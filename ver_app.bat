@echo off
cd /d "%~dp0"
echo Abriendo la app en Chrome. Todo lo que pase se guarda en flutter_app.log
echo Cuando termines, pulsa q en esta ventana.
powershell -NoProfile -Command "flutter run -d chrome 2>&1 | Tee-Object -FilePath flutter_app.log"
pause
