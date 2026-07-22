@echo off
setlocal

REM Eliminar la carpeta build si existe
if exist "%~dp0build" (
    echo Eliminando carpeta build...
    rmdir /s /q "%~dp0build"
)

REM Eliminar .dart_tool cache de dispositivos (opcional)
if exist "%~dp0.dart_tool\chrome-device" (
    rmdir /s /q "%~dp0.dart_tool\chrome-device"
)

echo Ejecutando Flutter...
flutter run -d edge %*