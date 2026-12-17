@echo off
cd /d "%~dp0"
call flutter pub get || (pause & exit /b 1)
call flutter analyze --no-fatal-infos --no-fatal-warnings || (pause & exit /b 1)
call flutter test || (pause & exit /b 1)
git add -A || (pause & exit /b 1)
git diff --cached --quiet && echo No hay cambios nuevos que guardar. || git commit -m "Plan semanal, zonas, animaciones y mejoras de diseno" || (pause & exit /b 1)
git push || (pause & exit /b 1)
echo Listo. La app ya esta en GitHub.
pause
