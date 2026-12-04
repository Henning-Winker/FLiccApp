# Start here: landing page (what FLicc is, links, workflow diagram) and the
# app's own guide (guide/app-guide.md, also the package article
# "How the app works"), one tab per group of sections.

links <- list(
  flicc_gh   = "https://github.com/Henning-Winker/FLicc",
  flicc_ug   = "https://henning-winker.github.io/FLicc/FLicc_user_guide.html",
  flicc_intro = "https://henning-winker.github.io/FLicc/FLicc_intro_vignette.html",
  app_gh     = "https://github.com/Henning-Winker/FLiccApp",
  app_site   = "https://henning-winker.github.io/FLiccApp/",
  app_ug     = "https://henning-winker.github.io/FLiccApp/articles/fliccapp-02-user-guide.html"
)

guide_sections <- function() {
  f <- c(file.path("guide", "app-guide.md"),
         system.file("app", "guide", "app-guide.md", package = "FLiccApp"))
  f <- f[nzchar(f) & file.exists(f)][1]
  if (is.na(f)) return(list())
  x <- readLines(f, warn = FALSE, encoding = "UTF-8")
  starts <- grep("^## ", x)
  ends <- c(starts[-1] - 1, length(x))
  secs <- Map(function(a, b) paste(x[(a + 1):b], collapse = "\n"), starts, ends)
  names(secs) <- sub("^## +", "", x[starts])
  secs
}

md_html <- function(txt) HTML(commonmark::markdown_html(txt, extensions = TRUE))

# Sections whose heading matches the patterns, each under its own heading
guide_pick <- function(s, patterns, headings = TRUE) {
  hit <- unique(unlist(lapply(patterns, function(p) grep(p, names(s), ignore.case = TRUE))))
  div(class = "guide", lapply(hit, function(i)
    tagList(if (headings) h3(names(s)[i]), md_html(s[[i]]))))
}

link_card <- function(href, icon_name, title, text) {
  tags$a(class = "lcard", href = href, target = "_blank", rel = "noopener",
    div(class = "lcard-icon", icon(icon_name)),
    div(div(class = "lcard-title", title), div(class = "lcard-text", text)))
}

# Banner: text, links and buttons are native HTML/Shiny elements; the art is
# www/marine-banner.webp (www/marine.svg is a line-art alternative), styled by
# www/marine.css.
marine_hero <- function(family, title, description, start_id = "start", website = NULL,
                        art = "marine-banner.webp") {
  tags$section(class = "marine-hero",
    tags$div(class = "marine-copy",
      tags$div(class = "marine-family", family),
      tags$h1(title), tags$p(description),
      tags$div(class = "marine-actions",
        actionButton(start_id, "Start: 1 Setup", icon = icon("play"), class = "marine-start"),
        if (!is.null(website)) tags$a(class = "marine-link", href = website,
          target = "_blank", rel = "noopener noreferrer", icon("book-open"), "App website"))),
    tags$img(class = "marine-art", src = art, alt = "", `aria-hidden` = "true"))
}

start_here_ui <- function(s) {
  div(class = "start",
    marine_hero("Length-based stock assessment",
      "FLicc: integrated length-interval catch curves",
      paste("Estimate the spawning potential ratio (SPR) and fishing pressure from length compositions",
            "of the catch and life history, for one or several gears and years."),
      start_id = "go_setup", website = links$app_site),

    fluidRow(
      column(7, box(width = 12, title = "What FLicc does", status = "primary",
        guide_pick(s, "^What FLicc does", headings = FALSE))),
      column(5,
        box(width = 12, title = "Links", status = "primary",
          div(class = "lcards",
            link_card(links$flicc_ug, "book", "FLicc user guide",
                      "The model, its options and diagnostics, from data to advice"),
            link_card(links$app_ug, "laptop-code", "App user guide",
                      "The app's example run repeated step by step in a script"),
            link_card(links$flicc_gh, "github", "FLicc on GitHub",
                      "R package (TMB, FLR): source, issues and installation"),
            link_card(links$app_gh, "github", "FLiccApp on GitHub",
                      "This app: source, issues and installation"),
            link_card(links$flicc_intro, "graduation-cap", "Introductory vignette",
                      "A first walk-through of a multi-gear analysis in FLR"))))),

    fluidRow(column(12, box(width = 12, title = "The FLicc workflow", status = "primary",
      div(class = "wf",
        tags$img(src = "flicc-workflow.svg", alt = "FLicc workflow: inputs, the three model components of fiticc() and outputs")),
      p(class = "note", style = "text-align:center;",
        "Inputs, the three model components of ", tags$code("fiticc()"), " and outputs. ",
        "Sexed data and age\u2013length keys are used in FLicc scripts; the app does not take them yet.")))),

    fluidRow(column(12, box(width = 12, title = "The app", status = "primary",
      guide_pick(s, "^The app$", headings = FALSE),
      div(style = "text-align:center; margin-top:14px;",
          actionButton("go_setup2", "Start: 1 Setup", class = "btn-primary",
                       style = "height:44px; font-weight:600; padding:0 28px;"))))))
}

guide_ui <- function() {
  s <- guide_sections()
  tabsetPanel(
    id = "guide_tabs",
    tabPanel("Start here", start_here_ui(s)),
    tabPanel("Method and assumptions", box(width = 12, guide_pick(s, "^Assumptions"))),
    tabPanel("Workflow", box(width = 12, guide_pick(s, c("^Workflow", "^Data format")))),
    tabPanel("References", box(width = 12, guide_pick(s, "^References"))))
}

guide_server <- function(input, output, session, rv, r) {
  observeEvent(input$go_setup, updateTabItems(session, "step", "setup"))
  observeEvent(input$go_setup2, updateTabItems(session, "step", "setup"))
}
