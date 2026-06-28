@echo off
cd /d "%~dp0"
set NODE_ENV=production
echo ============================================
echo   Panel de Buro Empresarial
echo   Abriendo en: http://localhost:3000
echo   Usuario: admin
echo ============================================
echo.
echo Deja esta ventana ABIERTA mientras uses el panel.
echo Para apagarlo, cierra esta ventana.
echo.
start "" http://localhost:3000
node dist/index.js
pause
