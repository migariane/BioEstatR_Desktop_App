<p align="center"><img src="instaladores/iconos/bioestatr.png" width="120" alt="BioEstatR"></p>

# BioEstatR Desktop App

Análisis bioestadístico sin escribir código, para macOS, Windows y Linux.
Biostatistical analysis without writing code, for macOS, Windows and Linux.

**[Guía de instalación / Installation guide](https://migariane.github.io/BioEstatR_Desktop_App/GUIA_COMPLETA.html)**

Creada por / Created by **[Miguel Ángel Luque Fernández](https://maluque.netlify.app)**, Universidad de Granada · [ORCID](https://orcid.org/0000-0001-6683-5164)

[Usar en línea sin instalar / Use online](https://watzile.shinyapps.io/bioestatr/) · Versión 1.0.0 · Licencia MIT

[Español](#español) | [English](#english)

---

## Español

BioEstatR es una aplicación para hacer bioestadística desde el navegador. Cargas tus datos, eliges el análisis con el ratón y obtienes tablas, gráficos e informes en Word. Está pensada para estudiantes de ciencias de la salud de la Universidad de Granada, pero sirve a cualquiera que quiera usar R sin programar.

### Instalación

La [guía de instalación](https://migariane.github.io/BioEstatR_Desktop_App/GUIA_COMPLETA.html) explica cada paso con detalle. En resumen:

**macOS:** [descarga el instalador](https://migariane.github.io/BioEstatR_Desktop_App/descargas/Instalar-BioEstatR-Mac.zip) y ábrelo con doble clic. La primera vez macOS lo bloquea porque no está firmado por Apple: permítelo en Ajustes del Sistema, Privacidad y seguridad, **Abrir igualmente**. El instalador hace el resto y deja BioEstatR en el Dock y en el escritorio.

Si sabes usar Terminal, este comando hace lo mismo sin ningún aviso:

```bash
curl -fsSL https://migariane.github.io/BioEstatR_Desktop_App/instalar-mac.sh | bash
```

**Windows y Linux:**

1. [Descarga el proyecto](https://github.com/migariane/BioEstatR_Desktop_App/archive/refs/heads/main.zip) y descomprímelo.
2. Abre el instalador de tu sistema:
   - **Windows:** en `instaladores\Windows`, doble clic en `instalar-bioestatr.bat`.
   - **Linux:** en una terminal, `bash instaladores/Linux/instalar-bioestatr.sh`.
3. Espera a que termine. La primera vez instala R si hace falta y los paquetes necesarios (de 5 a 10 minutos).
4. BioEstatR se abre en tu navegador en `http://127.0.0.1:3838`.

Después de la primera vez, BioEstatR se abre desde su icono en el escritorio, en los tres sistemas. En Mac también está en el Dock, y en Windows se puede anclar a la barra de tareas.

Los paquetes de R se instalan con versiones fijas, probadas con la app, en una biblioteca propia de BioEstatR. Si actualizas tus paquetes de R o los de otro proyecto, la app no se ve afectada, y si alguno se daña, se repara solo al arrancar.

### Requisitos

macOS 10.13 o posterior, Windows 10 u 11, o una distribución Linux reciente. Unos 500 MB de disco y 2 GB de memoria. Hace falta internet solo la primera vez.

### Contenido

| Carpeta | Qué contiene |
|---|---|
| `app/` | La aplicación Shiny y el paquete BioEstatR |
| `instaladores/` | Un instalador por sistema, el script común en R y los iconos |
| `GUIA_COMPLETA.html` | La guía de instalación bilingüe |

### Para seguir aprendiendo

- **[Paquete BioEstatR](https://migariane.github.io/BioEstatR/)**. Documentación de las rutinas de bioestadística que usa la aplicación, con ejemplos para usarlas directamente en R.
- **[Matemática Estadística en Medicina con R](https://migariane.github.io/MatematicaEstadisticaMedicinaR/)**. Libro abierto con los fundamentos de probabilidad e inferencia para ciencias de la salud, con código en R.
- **[Bioestadística](https://migariane.github.io/Bioestadistica/)**. Curso de bioestadística aplicada: descriptiva, contrastes de hipótesis, datos categóricos, regresión y supervivencia.

---

## English

BioEstatR is an app for doing biostatistics in your browser. Load your data, pick an analysis with the mouse and get tables, plots and Word reports. It was built for health sciences students at the University of Granada, and works for anyone who wants to use R without programming.

### Installation

The [installation guide](https://migariane.github.io/BioEstatR_Desktop_App/GUIA_COMPLETA.html?lang=en) covers each step in detail. In short:

**macOS:** [download the installer](https://migariane.github.io/BioEstatR_Desktop_App/descargas/Instalar-BioEstatR-Mac.zip) and double-click it. The first time, macOS blocks it because it isn't signed by Apple: allow it in System Settings, Privacy & Security, **Open Anyway**. The installer does the rest and puts BioEstatR in the Dock and on the desktop.

If you're comfortable with Terminal, this command does the same without any warning:

```bash
curl -fsSL https://migariane.github.io/BioEstatR_Desktop_App/instalar-mac.sh | bash
```

**Windows and Linux:**

1. [Download the project](https://github.com/migariane/BioEstatR_Desktop_App/archive/refs/heads/main.zip) and unzip it.
2. Open the installer for your system:
   - **Windows:** in `instaladores\Windows`, double-click `instalar-bioestatr.bat`.
   - **Linux:** in a terminal, run `bash instaladores/Linux/instalar-bioestatr.sh`.
3. Wait for it to finish. The first run installs R if needed, plus the required packages (5 to 10 minutes).
4. BioEstatR opens in your browser at `http://127.0.0.1:3838`.

After the first run, BioEstatR opens from its desktop icon on all three systems. On a Mac it is also in the Dock, and on Windows it can be pinned to the taskbar.

R packages are installed at fixed versions, tested with the app, in BioEstatR's own library. Updating your R packages, or those of another project, doesn't affect the app, and a damaged package is repaired automatically at start-up.

### Requirements

macOS 10.13 or later, Windows 10 or 11, or a recent Linux distribution. About 500 MB of disk space and 2 GB of memory. Internet is only needed the first time.

### Contents

| Folder | What it holds |
|---|---|
| `app/` | The Shiny app and the BioEstatR package |
| `instaladores/` | One installer per system, the shared R script and the icons |
| `GUIA_COMPLETA.html` | The bilingual installation guide |

### Keep learning

- **[BioEstatR package](https://migariane.github.io/BioEstatR/)**. Documentation for the biostatistics routines behind the app, with examples for using them directly in R.
- **[Matemática Estadística en Medicina con R](https://migariane.github.io/MatematicaEstadisticaMedicinaR/)**. Open book (in Spanish) covering the foundations of probability and inference for the health sciences, with R code.
- **[Bioestadística](https://migariane.github.io/Bioestadistica/)**. Applied biostatistics course (in Spanish): descriptive statistics, hypothesis tests, categorical data, regression and survival.

---

## Autor / Author

**Miguel Ángel Luque Fernández**
Departamento de Estadística e Investigación Operativa y Ciencia de Datos
Unidad de Bioestadística, Facultad de Medicina, Universidad de Granada

mluquefe at ugr.es · [maluque.netlify.app](https://maluque.netlify.app) · [ORCID 0000-0001-6683-5164](https://orcid.org/0000-0001-6683-5164) · [Google Scholar](https://scholar.google.com/citations?user=lA11XToAAAAJ)

Autor de la aplicación. El paquete de R BioEstatR es de Pedro Femia Marzo y Miguel Ángel Luque Fernández; la aplicación reconoce además como coautores del paquete a Miguel Ángel Montero Alonso, Juan Manuel Melchor Rodríguez, Pedro Carmona Sáez y Manuela Expósito Ruiz.

Author of the app. The BioEstatR R package is by Pedro Femia Marzo and Miguel Ángel Luque Fernández; the app also credits the four people named above as co-authors of the package.

## Cómo citar / How to cite

La aplicación / The app:

> Luque Fernández, M. Á. (2026). *BioEstatR Desktop App* (versión 1.0.0) [Software]. Universidad de Granada. https://github.com/migariane/BioEstatR_Desktop_App

El paquete / The package:

> Femia, P., & Luque Fernández, M. Á. (2026). *BioEstatR: Biostatistics Routines in R* [Software]. Zenodo. https://doi.org/10.5281/zenodo.25128246

El icono procede del logo de la aplicación Collider. / The icon is based on the Collider app logo.

## Licencia / License

[MIT](LICENSE)
