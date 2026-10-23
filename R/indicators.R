# Step 8: Indicators (status zones, length indicators)

indicators_ui <- function() {
  tabsetPanel(
    id = "ind_tabs",
    tabPanel("Status zones",
      uiOutput("in_empty"),
      box(width = 12, title = "Are fishing levels sustainable?",
        tags$div(style = "display:flex; flex-wrap:wrap; border-radius:3px; overflow:hidden;",
          tags$div(style = "flex:2 1 200px; padding:12px 14px; background:#f5a623; color:#222;",
                   tags$strong("Overfished"), tags$br(), "SPR divided by target below 0.8"),
          tags$div(style = "flex:1 1 160px; padding:12px 14px; background:#1874cd; color:#fff;",
                   tags$strong("Sustainably fished"), tags$br(), "0.8 to 1.2"),
          tags$div(style = "flex:1 1 160px; padding:12px 14px; background:#1874cd; color:#fff; border-left:2px dashed #fff;",
                   tags$strong("Underfished"), tags$br(), "above 1.2")),
        fluidRow(
          column(4, uiOutput("in_status")),
          column(4, uiOutput("in_ratio")),
          column(4, uiOutput("in_target")))),
      box(width = 12, title = "Status over time",
        plotOutput("in_lbfao", height = 320),
        p(class = "note", "SPR divided by the target in each year, shaded by the status zones above."))),
    tabPanel("Length indicators",
      box(width = 12, title = "Large-fish indicator",
        p("The proportion of large fish in the catch compared with what is expected at the target SPR. Below 1 means fewer large fish than expected."),
        numericInput("lbi_thresh", "LBI threshold", value = 0.75, min = 0.1, max = 1, step = 0.05, width = "200px"),
        p(class = "note", "This is the default value (0.75) and it can be changed. It sets what counts as a large fish."),
        plotOutput("in_lbispr", height = 340)),
      box(width = 12, title = "Observed and expected length composition",
        fluidRow(
          column(3, uiOutput("in_gear_ui")),
          column(3, uiOutput("in_year_ui"))),
        p(class = "note", "Choose one gear and one year, one gear across all years, or all gears for one year."),
        plotOutput("in_lbip", height = "auto")),
      box(width = 12, title = "Mean-length indicator",
        p("The average length of the catch compared with the average expected at a reference level."),
        selectInput("lbm_ref", "Reference",
          choices = c("Fishing at M (F = M)" = "FM", "Fishing at the target SPR" = "spr"), width = "300px"),
        plotOutput("in_lbm", height = 320),
        p(class = "note", "The trend over time is more dependable than the level. These indicators use the same fitted model, so they are a cross-check, not independent confirmation.")))
  )
}

indicators_server <- function(input, output, session, rv, r) {

  output$in_empty <- renderUI({
    if (!length(rv$runs)) div(class = "infobox", "Run the model first, using the Run model button in the left panel.")
  })

  ratio <- reactive(as.numeric(sprcur_flicc(r$fit()))[1] / (r$mt() / 100))

  output$in_ratio <- renderUI(stat_box("SPR divided by target", round(ratio(), 2)))
  output$in_status <- renderUI({
    x <- ratio()
    stat_box("Current status", if (x < 0.8) "Overfished" else if (x <= 1.2) "Sustainably fished" else "Underfished")
  })
  output$in_target <- renderUI(stat_box("Target SPR (set in Management)", paste0(r$mt(), "%")))

  output$in_lbfao <- renderPlot(plot_lbfao(r$fit(), spr.tgt = r$mt()))

  # ---- length indicators ----
  output$in_gear_ui <- renderUI({
    selectInput("in_gear", "Gear", choices = c("All gears" = "__all__", setNames(r$gears(), r$gears())))
  })
  output$in_year_ui <- renderUI({
    fit <- r$fit()
    yrs <- tryCatch(dimnames(fit$report$obslen[[1]])$year, error = function(e) NULL)
    req(yrs)
    selectInput("in_year", "Year", choices = c("All years" = "__all__", setNames(rev(yrs), rev(yrs))),
                selected = yrs[length(yrs)])
  })

  thresh <- reactive({
    v <- input$lbi_thresh
    if (is.null(v) || is.na(v) || v <= 0 || v > 1) 0.75 else v
  })

  # all gears in the time series
  output$in_lbispr <- renderPlot({
    plot_LBIspr(r$fit(), spr = r$mt(), thresh = thresh())
  })

  # one gear / all gears, one year / all years: years in rows, gears in columns
  lbip_dims <- reactive({
    req(input$in_gear, input$in_year)
    ng <- if (identical(input$in_gear, "__all__")) length(r$gears()) else 1
    ny <- if (identical(input$in_year, "__all__")) {
      length(dimnames(r$fit()$report$obslen[[1]])$year)
    } else 1
    c(ng, ny)
  })
  output$in_lbip <- renderPlot({
    req(input$in_gear, input$in_year)
    gear <- if (identical(input$in_gear, "__all__")) NULL else input$in_gear
    year <- if (identical(input$in_year, "__all__")) NULL else as.numeric(input$in_year)
    plot_LBIp(r$fit(), year = year, gear = gear, spr = r$mt(), thresh = thresh())
  }, height = function() {
    d <- tryCatch(lbip_dims(), error = function(e) c(1, 1))
    max(300, min(3000, 200 * d[2] + 100))
  })

  # all gears, one colour per gear
  output$in_lbm <- renderPlot({
    fit <- r$fit()
    ref <- input$lbm_ref %||% "FM"
    lbm <- LBImean(fit, ref = ref, spr = r$mt())
    d <- do.call(rbind, lapply(names(lbm), function(g) {
      x <- as.data.frame(lbm[[g]]@index)
      data.frame(year = as.numeric(as.character(x$year)), value = x$data, gear = g)
    }))
    ggplot(d, aes(year, value, colour = gear)) +
      geom_hline(yintercept = 1, linetype = 2, colour = "darkgreen") +
      geom_line() + geom_point() +
      labs(x = "Year", y = "Mean length / reference mean length", colour = NULL) +
      theme_bw()
  })
}
