# Dependencias de la aplicacion Shiny para shinyapps.io
# (rsconnect las detecta automaticamente al desplegar; se listan aqui como
#  documentacion y para instalaciones manuales)

library(BioEstatR)   # paquete analizado; se instala desde BioEstatR_pkg/
library(shiny)       # framework de la aplicacion
library(bslib)       # tema Bootstrap 5, tipografia y componentes
library(officer)     # exportacion de informes a Word (.docx)
library(readxl)      # lectura de ficheros Excel (.xlsx, .xls)
library(survival)    # necesario para rcox, km, ci (supervivencia)
