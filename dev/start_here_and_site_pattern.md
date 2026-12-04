# Start here page and package website: a pattern for FLR Shiny apps

How FLiccApp is built, so that other apps (JABBA3App, FLOSS, FLRef …) can share its layout. FLiccApp follows the package layout of JABBA3App and adds a **Start here** landing page. Last updated 4 Dec 2026 (FLiccApp PR #1, plus the restyled banner on branch `start-here-style`).

---

## 1. Package layout

```
DESCRIPTION            Imports: the model package + FLCore; Suggests: shiny, shinydashboard, commonmark, knitr, rmarkdown
NAMESPACE              roxygen2: export(run_app), export(<app>_templates)
R/run_app.R            run_app(...): checks Suggests, then shiny::runApp(system.file("app", package = ...))
R/templates.R          <app>_templates(dir): copies inst/app/templates/*.csv
R/<App>-package.R      "_PACKAGE" + one @importFrom per Imports package (so R CMD check sees them used)
inst/app/app.R         entry point: ui <- dashboardPage(...); server calls one *_server() per step
inst/app/R/            one file per step: ui.R, helpers.R, guide.R, data.R, setup.R, ... (Shiny sources all of them)
inst/app/guide/app-guide.md   the guide text: shared by Start here AND the article "How the app works"
inst/app/www/          static files served at the app root: workflow diagram, banner art
inst/app/templates/    blank csv template + example file (also downloadable in Setup)
vignettes/             <app>-00-how-it-works.Rmd, <app>-01-install.Rmd, <app>-02-user-guide.Rmd
vignettes/figures/, man/figures/   copies of the diagram (refreshed by dev/build_site.R)
_pkgdown.yml, pkgdown/extra.css    website
dev/build_site.R       builds docs/ (committed; GitHub Pages serves main /docs)
.Rbuildignore          ^dev$ ^docs$ ^pkgdown$ ^_pkgdown\.yml$ ^LICENSE\.md$ ...
```

Rules:
- The app files in `inst/app/R/` are **not** package code: Shiny sources them when the app starts. Package code (`R/`) holds only the launcher and helpers that users call.
- `inst/app/www/` is served only when the app runs with `shiny::runApp(dir)`, so refer to its files as `src = "file.svg"`, with no folder.
- Files in `inst/app` (guide, templates) are found with a fallback: first the path relative to the app folder, then `system.file("app", ..., package = ...)`.

## 2. The Start here step

**Sidebar:** `menuItem("Start here", tabName = "guide", icon = icon("book-open"), selected = TRUE)` is the first item. Any `conditionalPanel` that hides the run controls on the landing page uses `input.step != 'guide'`.

**Tabs** (`guide_ui()` in `inst/app/R/guide.R`):

| Tab | Content |
|---|---|
| Start here | banner (hero) → [What the model does (col 7) • Links (col 5)] → workflow diagram (full width) → The app: step table + second Start button |
| Method and assumptions | `## Assumptions` section of the guide |
| Workflow | `## Workflow` and `## Data format` |
| References | `## References` |

**Functions in guide.R** (copy the file and change the text and links):
- `links`: a named list of every URL (model GitHub, model user guide, app GitHub, app website, app user guide, intro vignette). It's the only place URLs are kept.
- `guide_sections()`: reads `app-guide.md` and splits it on `## ` headings into a named list.
- `guide_pick(s, patterns, headings = TRUE)`: renders the sections whose heading matches, using `commonmark::markdown_html(extensions = TRUE)` (tables need the extensions).
- `link_card(href, icon, title, text)`: a clickable card with a round icon, title and one-line text (opens in a new tab).
- `start_here_ui(s)`, `guide_ui()`.
- `guide_server()`: `observeEvent(input$go_setup, updateTabItems(session, "step", "setup"))`, plus the same for the second button.

**Banner (hero):**
- A small capitals kicker (field), an H1 naming the model, one sentence saying what it estimates from what, and two buttons: a white pill "Start: 1 Setup" (`actionButton`) and a ghost pill linking to the app website.
- **Colour:** deep ocean blue, in the style of the NFIFM Toolbox concept note. A vertical gradient `#0f5a92 → #0b4a7d → #083a64` with a soft light patch upper right. Kicker `#93c5fd`, lead text `#dbeafe`.
- **Art (two background layers, both white line art, `stroke="#dbeafe"`, about 1.5–2 px, varying opacity):**
  - `www/hero-sea.svg`, anchored right-bottom at 100% of the banner's height (`preserveAspectRatio="xMaxYMax meet"`). It holds a tuna facing right, a school of four small fish above it, a shrimp facing left, seaweed, coral, waves, bubbles and dots.
    - **Tuna:** both dorsal fins and the anal fin rise at the front and sweep back toward the tail, with finlets along the back and belly of the tail stalk, a crescent (lunate) tail, and a long pectoral fin pointing back.
    - **Shrimp:** long antennae sweeping up and to the left, a serrated rostrum, a segmented abdomen curling down to a tail fan, walking legs and swimmerets.
  - `www/hero-squid.svg`, placed in the open space under the lead text, right of the buttons: `no-repeat 48% 92% / auto 38%`. The mantle tip points right and the arms trail left.
  - The text is limited to 62% of the width so it never overlaps the main art.
  - The art follows the NFIFM Toolbox concept note's banner (Nov 2026) in style only; all drawings are new.
- **Narrow screens:** below 1100 px the art layer is dropped (gradient only) and the text uses the full width.
- **No FAO or UN logo for now** (the user's decision, 4 Dec 2026). If one is added later, it needs FAO clearance and goes in its own layer, not in the art SVG.
- To change the art for another app, swap the creatures (for example tuna and shark for JABBA, a sampling boat and measuring board for FLOSS) and keep the same stroke colour and line weights.

**Workflow diagram:** `www/flicc-workflow.svg`, viewBox 1120×560, three columns.
- **INPUTS:** white cards with a teal accent bar and a round icon (`#0d9488`).
- **MODEL:** a panel with a navy gradient header showing the function name in monospace, and numbered layer cards (`#e8f0fb` fill, `#2b5c9e` border) joined by dotted lines.
- **OUTPUTS:** violet accents (`#7c3aed`).
- Curved bezier arrows in the colour of their column. Dashed border = optional input (legend lower left); source credit lower right.
- Subscripts use `<tspan baseline-shift="sub" font-size="10">`.
- Check by rendering: `rsvg-convert -w 1400 file.svg -o check.png`.
- State under the diagram which inputs the app does not take yet (for FLicc: sexed data and ALKs).

**The guide (`app-guide.md`)**, sections in this order:
- `## What <model> does`
- `## The app` (with the step table: Step | What happens | <model> functions)
- `## Assumptions`
- `## Workflow`
- `## Data format`
- `## References`

The app finds sections by heading, so keep the names. Start the file with an HTML comment saying that both the app and the article read it.

**CSS** (in `ui.R`, inside `tags$style(HTML("..."))`):

```css
/* Start here */
.start { max-width: 1280px; margin: 0 auto; }
.hero { position: relative; overflow: hidden; color: #fff; border-radius: 10px; padding: 30px 34px 28px; margin: 4px 0 18px;
        background: url('hero-sea.svg') no-repeat right bottom / auto 100%,
                      url('hero-squid.svg') no-repeat 48% 92% / auto 38%,
                    radial-gradient(ellipse at 78% 20%, rgba(96,165,250,0.28) 0%, rgba(96,165,250,0) 55%),
                    linear-gradient(180deg, #0f5a92 0%, #0b4a7d 55%, #083a64 100%);
        box-shadow: 0 2px 6px rgba(15,23,42,0.22); min-height: 210px; }
.hero > * { position: relative; max-width: 62%; }
@media (max-width: 1100px) { .hero { background: radial-gradient(ellipse at 78% 20%, rgba(96,165,250,0.28) 0%, rgba(96,165,250,0) 55%),
                                                linear-gradient(180deg, #0f5a92 0%, #0b4a7d 55%, #083a64 100%); }
                             .hero > * { max-width: 100%; } }
.hero h1 { font-size: 30px; font-weight: 700; margin: 4px 0 10px; letter-spacing: -0.3px; }
.hero-kicker { text-transform: uppercase; letter-spacing: 2px; font-size: 12px; font-weight: 700; color: #93c5fd; }
.hero-lead { font-size: 17px; line-height: 1.5; color: #dbeafe; margin-bottom: 18px; }
.hero-actions { display: flex; flex-wrap: wrap; gap: 12px; align-items: center; }
.btn-hero { background: #fff; color: #0b4a7d; border: 0; font-weight: 700; height: 44px; padding: 0 24px; border-radius: 22px; }
.btn-hero:hover, .btn-hero:focus { background: #dbeafe; color: #0b4a7d; }
.btn-ghost { color: #fff; border: 1px solid rgba(255,255,255,0.6); height: 44px; line-height: 42px; padding: 0 20px;
             border-radius: 22px; font-weight: 600; text-decoration: none; }
.btn-ghost:hover, .btn-ghost:focus { color: #fff; background: rgba(255,255,255,0.12); text-decoration: none; }
.start .box { border-radius: 8px; }
.start .guide { font-size: 15px; line-height: 1.55; }
.lcards { display: flex; flex-direction: column; gap: 8px; }
.lcard { display: flex; gap: 12px; align-items: center; padding: 10px 12px; border: 1px solid #e2e8f0; border-radius: 8px;
         color: #0f172a; text-decoration: none; transition: border-color .15s, background .15s; }
.lcard:hover, .lcard:focus { border-color: #2b5c9e; background: #f1f6fd; text-decoration: none; color: #0f172a; }
.lcard-icon { flex: 0 0 36px; height: 36px; border-radius: 50%; background: #e8f0fb; color: #1e3a5f;
              display: flex; align-items: center; justify-content: center; font-size: 16px; }
.lcard-title { font-weight: 700; font-size: 14.5px; }
.lcard-text { font-size: 13px; color: #475569; }
.wf { text-align: center; }
.wf img { width: 100%; max-width: 1120px; height: auto; }
.guide h3 { font-size: 19px; margin-top: 18px; }
.guide table { border-collapse: collapse; margin: 8px 0; }
.guide th, .guide td { border: 1px solid #d8dee2; padding: 5px 9px; font-size: 13.5px; vertical-align: top; }
.guide th { background: #f3f6f8; }
.guide code { color: #22404f; background: #f3f6f8; }
```

**Template images** (`dev/templates/`):
- `start_here_banner_template.png`: the banner with placeholder text (field, title, one-sentence lead, the two buttons) at 2× resolution.
- `start_here_banner_template.html`: the source of that PNG. Open it in a browser and edit the text for a mock-up of another app.
- `start_here_banner_art.png` and `start_here_banner_squid.png`: the two art layers on a transparent background (for slides, posters, or other apps).
- `start_here_page_layout.png`: the full FLicc Start here page, as the layout reference (banner → What it does + Links → workflow → The app + Start button).

## 3. Website (pkgdown)

- **pkgdown 2.0.7** (`remotes::install_version("pkgdown", "2.0.7")`), the same as JABBA3App. Pages link Bootstrap and other JS from CDNs, and nothing is downloaded at build time. pkgdown ≥ 2.1 downloads the JS dependencies while building, which fails behind a proxy.
- Bootstrap 5 with the `flatly` theme, plus `pkgdown/extra.css`. The `url:` in `_pkgdown.yml` = `https://henning-winker.github.io/<App>/`.
- **Navbar:** `[intro, guide, articles, reference, news]` + `[search, github]`. The `guide` item is "How the app works". The Guides menu lists the three articles, a divider, then external links (the model's user guide and intro vignette). The home page links to the model's user guide and GitHub.
- **Articles:**
  - **00 How the app works:** the diagram (`figures/flicc-workflow.svg`) plus `app-guide.md`, included with an `asis` chunk:
    ```r
    f <- "../inst/app/guide/app-guide.md"
    if (!file.exists(f)) f <- system.file("app", "guide", "app-guide.md", package = "<App>")
    cat(readLines(f, warn = FALSE, encoding = "UTF-8"), sep = "\n")
    ```
    Do **not** use `child = "../inst/..."`: R CMD check runs vignettes from a copy where that path doesn't exist.
  - **01 Install and start:** install commands (`eval = FALSE`), toolchain (Rtools / Xcode for TMB), `run_app()`, templates, update, and a troubleshooting table.
  - **02 User guide:** the app's example run with default settings, repeated in a script with the same calls the app makes and **evaluated**, so the site shows real output. Read the defaults from the app code (`setup.R` inputs, `helpers.R` reactives), not from memory.
- **Reference:** `run_app`, `<app>_templates`.
- **Build:** `source("dev/build_site.R")` after installing the package. It copies the diagram to `man/figures` and `vignettes/figures`, runs `pkgdown::build_site(install = FALSE, new_process = FALSE)`, points MathJax to the CDN and writes `docs/.nojekyll`.
- **Publish:** commit `docs/`, then go to Settings → Pages → Deploy from a branch → `main` / `/docs`. The repo must be public, or on a paid plan.

## 4. Checklist for porting to another app

1. Copy `R/run_app.R`, `R/templates.R`, `R/<App>-package.R`, `dev/build_site.R`, `_pkgdown.yml`, `pkgdown/extra.css`, `.Rbuildignore`, `LICENSE.md`, and add the Rproj build settings.
2. Move `app.R` + `R/*.R` to `inst/app/`, and rename the intro step to `guide.R` with `tabName = "guide"`.
3. Write `app-guide.md` with the six sections, and fill in `links` in `guide.R`.
4. Draw the workflow SVG (three columns), and the banner art if the creatures should differ.
5. Add the Start here CSS block, and remove scripts left over from old menus.
6. Write vignettes 00/01/02; run 02 against the real defaults.
7. `roxygen2::roxygenise()`, `R CMD INSTALL .`, then `run_app()` and screenshot at 1500 px and at 820 px.
8. `source("dev/build_site.R")`; screenshot the home page and the articles.
9. `R CMD build` + `R CMD check --no-manual` (aim for Status: OK).
10. Commit `docs/`, open the PR, and enable Pages after merging.

## 5. Gotchas

- **Quotes in the CSS:** inside `HTML("...")`, any `"` ends the R string. Use single quotes in CSS, e.g. `url('hero-sea.svg')`. One stray `"` stops the whole app with "Error sourcing ui.R".
- **Non-ASCII in R files:** write `\u2013`, `\u203a` and similar escapes, not the characters themselves. Markdown and SVG files can stay UTF-8.
- **R CMD check:** a locale warning ("cannot set en_US.UTF-8") comes from the container, not the package. Run with `LANG=C.UTF-8`.
- **FLR packages:** `flr.r-universe.dev` redirects to a host that some proxies block. Fallback: `git clone github.com/flr/FLCore` (and ggplotFL), then `R CMD INSTALL`. The install vignette still tells users to use r-universe.
- **Headless screenshots:** `google-chrome --headless=new --no-sandbox --window-size=1500,900 --virtual-time-budget=8000 --screenshot=out.png http://localhost:3838`.
- **Text claims:** check every function named in the step table against the app's code (`grep` in `inst/app/R`), and every reference against the paper's bibliography.
