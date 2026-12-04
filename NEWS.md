# FLiccApp 0.1.0

* First release as an R package. The app, previously a folder with `app.R`,
  now lives in `inst/app` and starts with `FLiccApp::run_app()`.
* New **Start here** step (replaces Introduction): a landing page with what
  FLicc does, links to the FLicc and app user guides and GitHub, and the FLicc
  workflow diagram; tabs for method and assumptions, workflow and data format,
  and references. The text comes from `inst/app/guide/app-guide.md`, which is
  also the package article *How the app works*.
* `fliccapp_templates()` copies the length-frequency template and the
  alfonsino example; both can be downloaded in Setup.
* Package website (pkgdown) with the app guide, install notes and a user guide
  that repeats the app's example run in a script.

# FLiccApp 0.1.1

* New Start here banner (`marine_hero()`, `www/marine.css`): deep-blue picture of
  a tuna, a prawn and a squid (`www/marine-banner.webp`) to the right of the
  text, fading in from the left and top; text and buttons stay live HTML; the
  picture moves under the text on narrow screens. `www/marine.svg` is a
  line-art alternative (`art = "marine.svg"`).
* `dev/templates/`: banner template (PNG and HTML), the banner picture, the
  line-art version and the full Start here page layout.
* Install from the R-universe (`install.packages("FLiccApp", repos = ...)`,
  binaries, no compiler needed); shiny, shinydashboard and commonmark are now
  imported, so they install with the package.
* Authors: Sophia Chirico and Henning Winker (FAO). Home repository and
  website moved to `sschirico/FLiccApp` and <https://sschirico.github.io/FLiccApp/>.
* `dev/start_here_and_site_pattern.md`: the layout of the Start here page and
  the package website, for reuse in other apps.
