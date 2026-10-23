@echo off
setlocal
cd /d "%~dp0"
flutter create --platforms=android,web --project-name=viontria --no-overwrite .
if errorlevel 1 goto fail
flutter pub get
if errorlevel 1 goto fail
flutter analyze
if errorlevel 1 goto fail
flutter test
if errorlevel 1 goto fail
echo.
echo Verificacion completada.
pause
exit /b 0
:fail
echo.
echo La verificacion encontro un error.
pause
exit /b 1
