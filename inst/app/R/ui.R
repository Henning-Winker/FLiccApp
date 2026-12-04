# The layout: left panel (steps + Run block) and the page for each step.

app_sidebar <- function() {
  dashboardSidebar(
    width = 280,
    sidebarMenu(
      id = "step",
      menuItem("Start here", tabName = "guide", icon = icon("book-open"), selected = TRUE),
      menuItem("1  Setup *", tabName = "setup"),
      menuItem("2  Explore data", tabName = "explore"),
      menuItem("3  Model results *", tabName = "results"),
      menuItem("4  Compare models", tabName = "compare"),
      menuItem("5  Selectivity (advanced)", tabName = "selectivity"),
      menuItem("6  Test assumptions (advanced)", tabName = "test"),
      menuItem("7  Management *", tabName = "management"),
      menuItem("8  Indicators", tabName = "indicators")
    ),
    conditionalPanel(condition = "input.step != 'guide'",
      div(style = "padding: 4px 16px;",
        tags$p(style = "font-size:12px; color:#8aa4af;", "* required. All other steps are optional."),
        tags$hr(style = "border-color:#4b646f; margin: 8px 0;"),
        textInput("run_name", "Name this run", placeholder = "Run 1 (e.g. Lorenzen M)"),
        uiOutput("save_mode_ui"),
        tags$div(style = "font-size:12px; font-weight:600; color:#8aa4af; text-transform:uppercase;", "Before you run"),
        uiOutput("checklist"),
        actionButton("run", "Run model", class = "btn-primary", width = "100%",
                     style = "margin-top:10px; height:44px; font-weight:600;"),
        tags$p(style = "margin-top:8px; font-size:13px;", textOutput("run_help", inline = TRUE)),
        tags$p(style = "font-size:12px; color:#8aa4af;", textOutput("saved_line", inline = TRUE)),
        actionButton("start_over", "Start over", width = "100%",
                     style = "margin-top:10px; height:40px; background:transparent; color:#7fc0e8; border:1px solid #5d7480;")
      ))
  )
}

coming_soon <- function(title, text = "This step is built in a later stage.") {
  fluidRow(box(width = 12, title = title, status = "primary", solidHeader = FALSE, text))
}

app_body <- function() {
  dashboardBody(
    tags$head(tags$style(HTML("
      .box { border-top-color: #3c8dbc; }
      .content-wrapper { background: #ecf0f5; }
      .skin-blue .main-header .logo { font-weight: 700; }
      .note { font-size: 13px; color: #555; margin-top: 6px; }
      .warnbox { border: 1px solid #f5a623; background: #fff4e0; color: #5c3b00; padding: 10px 12px; border-radius: 3px; margin: 8px 0; font-size: 14px; }
      .infobox { border: 1px solid #9cc3dc; background: #eef6fb; color: #22404f; padding: 10px 12px; border-radius: 3px; margin: 8px 0; font-size: 14px; }
      .statbox { background:#fff; border-radius:3px; box-shadow:0 1px 1px rgba(0,0,0,0.1); padding:10px 14px; margin-bottom:10px; }
      .statbox .lab { font-size:13px; color:#555; }
      .statbox .val { font-size:26px; font-weight:700; color:#333; }
      .formatbox { border: 1px dashed #b9c3c9; background: #fafbfc; padding: 10px 12px; font-size: 13px; margin-top: 10px; }
      /* Start here */
      .start { max-width: 1280px; margin: 0 auto; }
      .hero { background: linear-gradient(120deg, #1e3a5f 0%, #2b5c9e 55%, #0d9488 100%); color: #fff;
              border-radius: 10px; padding: 30px 34px 26px; margin: 4px 0 18px; box-shadow: 0 2px 6px rgba(15,23,42,0.18); }
      .hero h1 { font-size: 30px; font-weight: 700; margin: 4px 0 10px; letter-spacing: -0.3px; }
      .hero-kicker { text-transform: uppercase; letter-spacing: 2px; font-size: 12px; font-weight: 700; color: #a7f3d0; }
      .hero-lead { font-size: 17px; line-height: 1.5; max-width: 820px; color: #e2e8f0; margin-bottom: 18px; }
      .hero-actions { display: flex; flex-wrap: wrap; gap: 12px; align-items: center; }
      .btn-hero { background: #fff; color: #1e3a5f; border: 0; font-weight: 700; height: 44px; padding: 0 24px; border-radius: 22px; }
      .btn-hero:hover, .btn-hero:focus { background: #ccfbf1; color: #134e4a; }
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
    "))),
    conditionalPanel(condition = "input.step != 'guide'",
      div(style = "display:flex; flex-wrap:wrap; align-items:center; justify-content:flex-end; gap:14px; margin-bottom:6px;",
          uiOutput("run_selector"), uiOutput("status_pill"))),
    tabItems(
      tabItem("guide", guide_ui()),
      tabItem("setup", setup_ui()),
      tabItem("explore", explore_ui()),
      tabItem("results", results_ui()),
      tabItem("compare", compare_ui()),
      tabItem("selectivity", selectivity_ui()),
      tabItem("test", test_ui()),
      tabItem("management", management_ui()),
      tabItem("indicators", indicators_ui())
    )
  )
}
