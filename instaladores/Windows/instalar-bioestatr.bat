@echo off
REM BioEstatR Installer for Windows

setlocal enabledelayedexpansion

echo BioEstatR Installer for Windows
echo ==============================
echo.

REM UTF-8 Support
chcp 65001 >nul

REM Check if R is installed
where R >nul 2>nul
if %ERRORLEVEL% NEQ 0 (
    echo R is not installed. Please install R from https://cran.r-project.org/
    pause
    exit /b 1
) else (
    echo R is already installed.
)

echo Installing required R packages...
Rscript.exe - <<EOF
Sys.setlocale("LC_ALL", "en_US.UTF-8")

packages <- c("shiny", "ggplot2", "dplyr", "tidyr", "readxl", "writexl", "DT")
for (pkg in packages) {
    if (!require(pkg, character.only = TRUE)) {
        install.packages(pkg, repos = "https://cran.r-project.org")
    }
}
EOF

echo Starting BioEstatR...
echo The application will open in your default browser at http://127.0.0.1:3838
echo.

REM Navigate to app directory and run Shiny app
cd /d "%~dp0..\.."
start http://127.0.0.1:3838
Rscript.exe app/app.R

pause
