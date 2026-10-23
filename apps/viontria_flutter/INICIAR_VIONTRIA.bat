@echo off
setlocal
cd /d "%~dp0"
echo.
echo ==========================================
echo  VIONTRIA - Preparar Android y Web
echo ==========================================
echo.
where flutter >nul 2>&1
if errorlevel 1 (
  echo ERROR: Flutter no esta disponible en el PATH.
  echo Comprueba: flutter doctor
  pause
  exit /b 1
)
echo [1/4] Completar carpetas de plataforma segun tu Flutter...
flutter create --platforms=android,web --project-name=viontria --no-overwrite .
if errorlevel 1 goto fail
echo [2/4] Resolver dependencias...
flutter pub get
if errorlevel 1 goto fail
echo [3/4] Analizar el codigo...
flutter analyze
if errorlevel 1 goto fail
echo [4/4] Iniciar VIONTRIA en Chrome...
flutter run -d chrome
if errorlevel 1 goto fail
exit /b 0
:fail
echo.
echo Ocurrio un error. Copia el mensaje y envialo en el chat.
pause
exit /b 1
