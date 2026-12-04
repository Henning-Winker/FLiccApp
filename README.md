# FLiccApp

A step-by-step Shiny app for length-based stock assessment with **FLicc**, the
multi-gear length-interval catch-curve and per-recruit model in FLR
(<https://github.com/Henning-Winker/FLicc>). Load length compositions by gear
and year, enter life history, set selectivity and catch shares, fit and check
the model, compare runs and ensembles, and read the spawning potential ratio
(SPR), F relative to the SPR target and length-based indicators. The app calls
the FLicc functions, so every step can be repeated in a script.

Website: <https://sschirico.github.io/FLiccApp/>

![The FLicc workflow: inputs, the three model components of fiticc() and outputs.](man/figures/flicc-workflow.svg)

## Install

```r
repos <- c(hw   = "https://henning-winker.r-universe.dev",
           flr  = "https://flr.r-universe.dev",
           CRAN = "https://cloud.r-project.org")
install.packages("FLiccApp", repos = repos)   # also installs FLicc, FLCore and shiny
```

These are ready-made binaries for Windows, macOS and Linux: no Rtools, Xcode or
compiler needed. The development version from GitHub:
`remotes::install_github("sschirico/FLiccApp")` (FLicc then compiles TMB
code: Rtools on Windows, Xcode command-line tools on macOS).

## Start

```r
FLiccApp::run_app()
```

The app opens on **Start here**: what FLicc does, links to the user guides and
GitHub, and the FLicc workflow. The steps in the left panel are:

| Step | What happens |
|---|---|
| 1 Setup * | load length data; life history; selectivity and catch share by gear; model options |
| 2 Explore data | sample sizes, effective sample size, largest fish, trimming lengths |
| Run model | fit the model and save the run (up to six) |
| 3 Model results * | SPR by year, fits to the length compositions, residuals, convergence |
| 4 Compare models | runs side by side; combine runs (ensembles) or gears |
| 5 Selectivity (advanced) | refit with other selectivity shapes; dome sensitivity |
| 6 Test assumptions (advanced) | growth model, observation model and L∞ |
| 7 Management * | F relative to the SPR target, yield and biomass |
| 8 Indicators | length-based indicators alongside the model |

`fliccapp_templates("my_folder")` copies the length-frequency template and the
alfonsino example file.

## Guides

- [How the app works](https://sschirico.github.io/FLiccApp/articles/fliccapp-00-how-it-works.html): the app's guide, step by step.
- [Install and start the app](https://sschirico.github.io/FLiccApp/articles/fliccapp-01-install.html), with troubleshooting.
- [User guide](https://sschirico.github.io/FLiccApp/articles/fliccapp-02-user-guide.html): the app's alfonsino run repeated in a script.
- [FLicc user guide](https://henning-winker.github.io/FLicc/FLicc_user_guide.html): the model, its options and diagnostics.

## Files

- `R/`: the package functions, `run_app()` and `fliccapp_templates()`.
- `inst/app/app.R`: the app's entry point; `inst/app/R/` one file per step
  (`ui.R`, `helpers.R`, `guide.R`, `data.R`, `setup.R`, `explore.R`, `run.R`,
  `results.R`, `compare.R`, `selectivity.R`, `test.R`, `management.R`, `indicators.R`).
- `inst/app/guide/app-guide.md`: the app's guide (Start here), also the article *How the app works*.
- `inst/app/www/flicc-workflow.svg`: the workflow diagram.
- `inst/app/templates/`: length-frequency template and example.
- `vignettes/`, `_pkgdown.yml`, `pkgdown/`: the website; build with `source("dev/build_site.R")`.
