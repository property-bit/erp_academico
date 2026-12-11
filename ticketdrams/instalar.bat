@echo off
title TicketDrams
cd /d "%~dp0"

echo =================================
echo       INSTALANDO TICKETDRAMS
echo =================================

where py >nul 2>nul
if errorlevel 1 (
    where python >nul 2>nul
    if errorlevel 1 (
        echo No se encontro Python. Instala Python 3.12 desde python.org y vuelve a abrir este archivo.
        pause
        exit /b 1
    )
)

if exist ".env" (
    echo Usando la configuracion del archivo .env
) else (
    echo No hay archivo .env: la aplicacion abrira en MODO DEMOSTRACION ^(base en memoria^).
)

if not exist ".venv\Scripts\activate.bat" (
    echo Creando entorno virtual, solo la primera vez...
    py -3.12 -m venv .venv 2>nul || py -m venv .venv 2>nul || python -m venv .venv
)

call .venv\Scripts\activate.bat

echo Instalando dependencias...
python -m pip install -q -r requirements.txt

echo.
echo Instalacion completada. Abriendo TicketDrams en http://127.0.0.1:8000
echo La primera carga puede tardar 1 o 2 minutos. No cierres esta ventana.
echo Para apagar la aplicacion presiona Ctrl + C.
echo.
start "" cmd /c "timeout /t 6 >nul & start http://127.0.0.1:8000"
python manage.py runserver
pause
