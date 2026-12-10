
@echo off
title Instalador TicketDrams

echo =================================
echo       INSTALANDO TICKETDRAMS
echo =================================

if not exist ".env" (
    echo Creando archivo de configuracion...
    copy ".env.example" ".env"
    echo Archivo .env creado correctamente.
) else (
    echo El archivo .env ya existe.
)

if not exist ".venv" (
    echo Creando entorno virtual...
    py -3.12 -m venv .venv
)

call .venv\Scripts\activate.bat

echo Instalando dependencias...
python -m pip install -r requirements.txt

echo.
echo Instalacion completada.
pause
