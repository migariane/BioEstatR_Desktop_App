#!/bin/bash

# BioEstatR Installer for macOS
# Installs R (if needed), dependencies, and launches the Shiny app

set -e

echo "BioEstatR Installer for macOS"
echo "=============================="
echo ""

# Check if R is installed
if ! command -v R &> /dev/null; then
    echo "R is not installed. Installing via Homebrew..."
    if ! command -v brew &> /dev/null; then
        echo "Installing Homebrew first..."
        /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
    fi
    brew install r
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
(sleep 3 && open "http://127.0.0.1:3838") &
Rscript app/app.R
