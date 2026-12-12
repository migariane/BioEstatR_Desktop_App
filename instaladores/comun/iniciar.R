# BioEstatR: instala lo que falte y abre la aplicacion en el navegador.
# Lo llaman los instaladores de macOS, Windows y Linux:
#   Rscript iniciar.R <carpeta-raiz-del-proyecto>

invisible(suppressWarnings(Sys.setlocale("LC_ALL", if (.Platform$OS.type == "windows") "Spanish_Spain.utf8" else "en_US.UTF-8")))
options(repos = c(CRAN = "https://cloud.r-project.org"), encoding = "UTF-8")

args <- commandArgs(trailingOnly = TRUE)
raiz <- normalizePath(args[1])
app  <- file.path(raiz, "app")

lib <- Sys.getenv("R_LIBS_USER")
dir.create(lib, recursive = TRUE, showWarnings = FALSE)
.libPaths(c(lib, .libPaths()))

paquetes <- c("shiny", "bslib", "officer", "readxl", "survival",
              "ggplot2", "ResourceSelection", "pROC")
faltan <- paquetes[!vapply(paquetes, requireNamespace, logical(1), quietly = TRUE)]
if (length(faltan)) {
  cat("Instalando paquetes de R (solo la primera vez):", paste(faltan, collapse = ", "), "\n")
  install.packages(faltan, lib = lib)
}

if (!requireNamespace("BioEstatR", quietly = TRUE)) {
  cat("Instalando el paquete BioEstatR...\n")
  install.packages(file.path(app, "BioEstatR_pkg", "BioEstatR_1.1.0.tar.gz"),
                   lib = lib, repos = NULL, type = "source")
}

cat("\nBioEstatR se abre en el navegador: http://127.0.0.1:3838\n")
cat("Para cerrar la aplicacion, cierre esta ventana.\n\n")
shiny::runApp(app, host = "127.0.0.1", port = 3838, launch.browser = TRUE)
