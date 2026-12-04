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

* Start here banner restyled in deep ocean blue with line-art sea life:
  tuna, a school of fish and a shrimp on the right (`inst/app/www/hero-sea.svg`)
  and a squid under the text (`hero-squid.svg`); the art is hidden on narrow
  screens.
* `dev/start_here_and_site_pattern.md`: the layout of the Start here page and
  the package website, for reuse in other apps.
