@echo off
cd /d "%~dp0"
echo Probando la app, espera unos minutos...
(call flutter pub get && call flutter analyze --no-fatal-infos --no-fatal-warnings && call flutter test) > resultado_pruebas.txt 2>&1
if errorlevel 1 (type resultado_pruebas.txt & echo. & echo Algo fallo. No se subio nada. & pause & exit /b 1)
del resultado_pruebas.txt
git add -A || (pause & exit /b 1)
git diff --cached --quiet && echo No hay cambios nuevos que guardar. || git commit -m "Plan semanal, zonas, animaciones y mejoras de diseno" || (pause & exit /b 1)
git push || (pause & exit /b 1)
echo Listo. La app ya esta en GitHub.
pause
