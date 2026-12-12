#!/bin/bash

# BioEstatR Installer for Linux

echo "BioEstatR Installer for Linux"
echo "============================="
echo ""

# Detect Linux distribution
if [ -f /etc/os-release ]; then
    . /etc/os-release
    OS=$ID
else
    OS="unknown"
fi

# Check if R is installed
if ! command -v R &> /dev/null; then
    echo "R is not installed. Installing..."
    case "$OS" in
        ubuntu|debian)
            sudo apt-get update
            sudo apt-get install -y r-base r-base-dev
            ;;
        fedora|rhel|centos)
            sudo yum install -y R-core R-core-devel
            ;;
        arch)
            sudo pacman -S r
            ;;
        *)
            echo "Please install R from https://cran.r-project.org/"
            exit 1
            ;;
    esac
    echo "R installed successfully."
else
    echo "R is already installed."
fi

# Set UTF-8 locale
export LANG=en_US.UTF-8
export LC_ALL=en_US.UTF-8

echo "Installing required R packages..."
Rscript - <<'EOF'
Sys.setlocale("LC_ALL", "en_US.UTF-8")

packages <- c("shiny", "ggplot2", "dplyr", "tidyr", "readxl", "writexl", "DT")
for (pkg in packages) {
    if (!require(pkg, character.only = TRUE)) {
        install.packages(pkg, repos = "https://cran.r-project.org")
    }
}
EOF

echo "Starting BioEstatR..."
echo "The application will open in your default browser at http://127.0.0.1:3838"
echo ""

# Navigate to app directory and run Shiny app
cd "$(dirname "$0")/../.."
(sleep 3 && xdg-open "http://127.0.0.1:3838") &
Rscript app/app.R
