# BioEstatR: instala lo que falte y abre la aplicacion en el navegador.
# Lo llaman los instaladores de macOS, Windows y Linux:
#   Rscript iniciar.R <carpeta-raiz-del-proyecto>
#
# Para que la app funcione siempre igual:
# - Los paquetes se instalan desde una copia congelada de CRAN (FECHA_CRAN), asi
#   todos los estudiantes tienen exactamente las mismas versiones, probadas con la app.
# - Se guardan en una biblioteca privada de BioEstatR. Actualizar paquetes en R
#   (update.packages, RStudio...) no la toca, y la app no ve otras bibliotecas.
# - Cada arranque comprueba que todo carga y repara lo que este roto.
# Para pasar a versiones nuevas: probar la app con otra fecha y cambiar FECHA_CRAN.

FECHA_CRAN <- "2026-12-01"
PAQUETES <- c("shiny", "bslib", "officer", "readxl", "survival",
              "ggplot2", "ResourceSelection", "pROC")

invisible(suppressWarnings(Sys.setlocale("LC_ALL", if (.Platform$OS.type == "windows") "Spanish_Spain.utf8" else "en_US.UTF-8")))
options(encoding = "UTF-8", timeout = max(600, getOption("timeout")))

raiz <- normalizePath(commandArgs(trailingOnly = TRUE)[1])
app  <- file.path(raiz, "app")
tarball <- file.path(app, "BioEstatR_pkg", "BioEstatR_1.1.0.tar.gz")

version_r <- paste(R.version$major, strsplit(R.version$minor, ".", fixed = TRUE)[[1]][1], sep = ".")
lib <- file.path(tools::R_user_dir("BioEstatR", "data"), paste0("R-", version_r, "_CRAN-", FECHA_CRAN))
dir.create(lib, recursive = TRUE, showWarnings = FALSE)
.libPaths(c(lib, .Library))

# Repositorio: la copia congelada si tiene paquetes compilados para esta version de R;
# si no (por ejemplo, una version de R muy nueva en Mac), CRAN actual.
congelado <- paste0("https://packagemanager.posit.co/cran/", FECHA_CRAN)
repo <- NULL

# En Linux, Posit publica paquetes ya compilados para cada distribucion. Con ellos
# no hay que compilar nada; si la distribucion no esta cubierta, se compila desde
# el codigo fuente de la misma fecha (el instalador deja preparadas las librerias).
repo_linux <- function() {
  if (Sys.info()[["sysname"]] != "Linux" || !file.exists("/etc/os-release")) return(NULL)
  os <- readLines("/etc/os-release", warn = FALSE)
  campo <- function(k) {
    l <- grep(paste0("^", k, "="), os, value = TRUE)
    if (length(l)) gsub('"', "", sub("^[^=]*=", "", l[1])) else ""
  }
  id <- campo("ID"); similar <- campo("ID_LIKE"); version <- campo("VERSION_ID")
  distro <- if (nzchar(campo("UBUNTU_CODENAME"))) campo("UBUNTU_CODENAME")
    else if (id == "debian") campo("VERSION_CODENAME")
    else if (grepl("rhel|centos|fedora", paste(id, similar)) && id != "fedora" &&
             sub("\\..*", "", version) == "9") "rhel9"
    else if (id == "opensuse-leap") paste0("opensuse", gsub(".", "", version, fixed = TRUE))
    else ""
  if (!nzchar(distro)) return(NULL)
  url <- sprintf("https://packagemanager.posit.co/cran/__linux__/%s/%s", distro, FECHA_CRAN)
  # Posit decide si sirve paquetes compilados segun este identificador de R.
  options(HTTPUserAgent = sprintf("R/%s R (%s)", getRversion(),
    paste(getRversion(), R.version["platform"], R.version["arch"], R.version["os"])))
  ok <- tryCatch(nrow(available.packages(repos = url)) > 0, error = function(e) FALSE)
  if (ok) { cat("Usando paquetes ya compilados para", distro, "\n"); url } else NULL
}

elegir_repo <- function() {
  if (!is.null(repo)) return(repo)
  repo <<- congelado
  linux <- repo_linux()
  if (!is.null(linux)) { repo <<- linux; return(repo) }
  if (.Platform$pkgType != "source") {
    disp <- tryCatch(available.packages(repos = congelado, type = "binary"), error = function(e) NULL)
    if (is.null(disp) || !all(PAQUETES %in% rownames(disp))) {
      cat("Aviso: la copia congelada no tiene paquetes para R", version_r, "en este sistema; se usa CRAN actual.\n")
      repo <<- "https://cloud.r-project.org"
    }
  }
  repo
}

# Los paquetes base y recomendados (MASS, Matrix, survival...) vienen con R en la
# version que le corresponde; no se reinstalan.
base_r <- rownames(installed.packages(.Library, priority = c("base", "recommended")))
instalados <- function() rownames(installed.packages(lib.loc = lib))
lista <- file.path(lib, "paquetes-bioestatr.txt")

# Todos los paquetes necesarios, con sus dependencias, se instalan en la biblioteca
# privada; asi nada depende de lo que haya en la biblioteca general de R.
necesarios <- function() {
  if (file.exists(lista)) return(readLines(lista))
  db <- available.packages(repos = elegir_repo())
  dep <- tools::package_dependencies(PAQUETES, db = db, recursive = TRUE,
                                     which = c("Depends", "Imports", "LinkingTo"))
  setdiff(unique(c(PAQUETES, unlist(dep))), base_r)
}

# Devuelve los paquetes que no cargan, comprobados en un proceso R aparte
# para no dejar nada cargado en esta sesion.
no_cargan <- function(pkgs) {
  guion <- tempfile(fileext = ".R")
  writeLines(c("a <- commandArgs(TRUE); .libPaths(c(a[1], .Library))",
               "for (p in a[-1]) if (!isTRUE(tryCatch({suppressPackageStartupMessages(library(p, character.only = TRUE)); TRUE}, error = function(e) FALSE))) cat(p, '\\n')"),
             guion)
  rs <- file.path(R.home("bin"), if (.Platform$OS.type == "windows") "Rscript.exe" else "Rscript")
  out <- suppressWarnings(system2(rs, c(shQuote(guion), shQuote(lib), pkgs), stdout = TRUE, stderr = FALSE))
  unlink(guion)
  intersect(trimws(out), pkgs)
}

instalar <- function(pkgs) {
  if (!length(pkgs)) return(invisible())
  cat("Instalando", length(pkgs), "paquetes de R...\n")
  install.packages(pkgs, lib = lib, repos = elegir_repo(), quiet = TRUE)
}
instalar_bioestatr <- function() {
  cat("Instalando el paquete BioEstatR...\n")
  install.packages(tarball, lib = lib, repos = NULL, type = "source", quiet = TRUE)
}
completar <- function() {
  req <- necesarios()
  instalar(setdiff(req, instalados()))
  if (!"BioEstatR" %in% instalados()) instalar_bioestatr()
  req
}

# 1. Lo que falta (la primera vez: todo).
if (!file.exists(lista)) cat("Preparando BioEstatR (solo la primera vez; necesita internet).\n")
req <- completar()

# 2. Lo que esta instalado pero no carga (descarga interrumpida, archivos danados...).
rotos <- no_cargan(c(PAQUETES, "BioEstatR"))
if (length(rotos)) {
  cat("Reparando la instalacion...\n")
  rotos <- union(rotos, no_cargan(req))
  unlink(file.path(lib, rotos), recursive = TRUE)
  req <- completar()
  rotos <- no_cargan(c(PAQUETES, "BioEstatR"))
}
if (length(rotos)) {
  cat("Reinstalando todo desde cero...\n")
  unlink(lib, recursive = TRUE); dir.create(lib, recursive = TRUE)
  req <- completar()
  rotos <- no_cargan(c(PAQUETES, "BioEstatR"))
}
if (length(rotos)) {
  stop("No se pudieron instalar: ", paste(rotos, collapse = ", "),
       ". Compruebe la conexion a internet y vuelva a abrir el instalador.", call. = FALSE)
}
writeLines(req, lista)

httpuv_libre <- function(p) {
  srv <- tryCatch(httpuv::startServer("127.0.0.1", p, list()), error = function(e) NULL)
  if (is.null(srv)) return(FALSE)
  httpuv::stopServer(srv); TRUE
}

# Puerto: 3838. Si BioEstatR ya esta abierto ahi, se muestra esa copia en el
# navegador; si lo ocupa otro programa, se usa un puerto libre.
puerto <- 3838L
ya_abierto <- function(p) {
  con <- url(sprintf("http://127.0.0.1:%d/", p))
  on.exit(try(close(con), silent = TRUE))
  tryCatch(suppressWarnings(any(grepl("BioEstatR", readLines(con, warn = FALSE)))), error = function(e) NA)
}
abierto <- ya_abierto(puerto)
if (isTRUE(abierto)) {
  cat("BioEstatR ya esta abierto. Se muestra en el navegador.\n")
  utils::browseURL(sprintf("http://127.0.0.1:%d/", puerto))
  quit(save = "no")
}
if (identical(abierto, FALSE) || !httpuv_libre(puerto)) puerto <- httpuv::randomPort()

cat(sprintf("\nBioEstatR se abre en el navegador: http://127.0.0.1:%d\n", puerto))
cat("Para cerrar la aplicacion, cierre esta ventana.\n\n")
shiny::runApp(app, host = "127.0.0.1", port = puerto, launch.browser = TRUE)
