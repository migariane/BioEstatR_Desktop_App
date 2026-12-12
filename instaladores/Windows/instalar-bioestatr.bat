@echo off
rem BioEstatR para Windows: comprueba R, instala lo necesario y abre la aplicacion.
chcp 65001 >nul
setlocal EnableDelayedExpansion
title BioEstatR

set "DIR=%~dp0"
for %%I in ("%DIR%..\..") do set "RAIZ=%%~fI"

echo BioEstatR
echo Estadistica sin programar - Universidad de Granada
echo.

call :buscar_r
if not defined RSCRIPT (
  echo R no esta instalado. Instalandolo con winget...
  winget install -e --id RProject.R --accept-source-agreements --accept-package-agreements
  call :buscar_r
)
if not defined RSCRIPT (
  echo.
  echo No se pudo instalar R automaticamente.
  echo Se abrira la pagina oficial: instale R y vuelva a ejecutar este archivo.
  start "" "https://cloud.r-project.org/bin/windows/base/"
  pause
  exit /b 1
)

rem Accesos directos con el icono de BioEstatR en el escritorio y en el menu Inicio.
rem Apuntan a cmd.exe para que Windows permita anclarlos a la barra de tareas.
powershell -NoProfile -ExecutionPolicy Bypass -Command ^
  "$w=New-Object -ComObject WScript.Shell; $q=[char]34;" ^
  "foreach($d in @([Environment]::GetFolderPath('Desktop'),[Environment]::GetFolderPath('Programs'))){" ^
  "$s=$w.CreateShortcut($d+'\BioEstatR.lnk'); $s.TargetPath=$env:ComSpec;" ^
  "$s.Arguments='/c '+$q+$q+'%~f0'+$q+$q; $s.WorkingDirectory='%DIR%';" ^
  "$s.IconLocation='%RAIZ%\instaladores\iconos\bioestatr.ico'; $s.Description='BioEstatR - Estadistica sin programar'; $s.Save()}" >nul 2>&1

echo Usando R: !RSCRIPT!
echo La primera vez se descargan los paquetes necesarios (5-10 minutos).
echo.
"!RSCRIPT!" "%RAIZ%\instaladores\comun\iniciar.R" "%RAIZ%"
pause
exit /b

:buscar_r
set "RSCRIPT="
for /f "delims=" %%R in ('where Rscript 2^>nul') do if not defined RSCRIPT set "RSCRIPT=%%R"
if not defined RSCRIPT for /d %%D in ("%ProgramFiles%\R\R-*") do set "RSCRIPT=%%D\bin\Rscript.exe"
if defined RSCRIPT if not exist "!RSCRIPT!" set "RSCRIPT="
exit /b
