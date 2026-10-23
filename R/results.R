# Step 3: Model results (Model estimates, Check the fit)

results_ui <- function() {
  tagList(
    uiOutput("res_empty"),
    tabsetPanel(
      id = "results_tabs",
      tabPanel("Model estimates",
        box(width = 12, title = "Fitted vs observed length composition",
          fluidRow(
            column(3, radioButtons("res_by", "Show", c("By gear" = "gear", "All gears pooled" = "all"))),
            column(5, uiOutput("res_years_ui"))
          ),
          plotOutput("plot_len_fit", height = 460),
          p(class = "note", "The line is the model and the bars are the data.")),
        fluidRow(
          box(width = 6, title = "Selectivity by gear",
            plotOutput("plot_sel_fit", height = 300),
            p(class = "note", "Share of fish caught at each length."),
            tableOutput("sel_table")),
          box(width = 6, title = "Spawning potential ratio (SPR) by year",
            checkboxInput("spr_ref", "Show reference lines (target from Setup, 20% and 10%)", TRUE),
            checkboxInput("spr_ci", "Show 95% interval", TRUE),
            plotOutput("plot_spr_fit", height = 340),
            p(class = "note", "Spawning output per recruit at each year's fishing level, relative to the unfished stock."))
        )
      ),
      tabPanel("Check the fit",
        box(width = 12, title = "Model convergence",
          uiOutput("conv_banner"),
          tableOutput("conv_table"),
          p(class = "note", "Overall should read ok. If it does not, do not rely on the results.")),
        box(width = 12, title = "Residuals by length and year (3 or more years)",
          checkboxInput("res_coh", "Show year-class growth tracks", TRUE),
          plotOutput("plot_res_bubble", height = 360),
          p(class = "note", "One-step-ahead (OSA) residuals. Blue: more fish than expected. Red: fewer.")),
        box(width = 12, title = "Residuals by length, by year and gear",
          fluidRow(
            column(5, uiOutput("res_len_years_ui")),
            column(3, checkboxInput("res_pool", "Pool years", FALSE))),
          plotOutput("plot_res_len", height = 420),
          p(class = "note", "Bars above zero: more fish than expected at that length."))
      )
    )
  )
}

results_server <- function(input, output, session, rv, r) {

  output$res_empty <- renderUI({
    if (length(rv$runs) > 0) return(NULL)
    div(class = "infobox", "Run the model first, using the Run model button in the left panel.")
  })

  output$res_years_ui <- renderUI({
    fit <- r$fit()
    yrs <- tryCatch(dimnames(fit$report$obslen[[1]])$year, error = function(e) NULL)
    req(yrs)
    selectInput("res_years", "Years", choices = yrs, selected = utils::tail(yrs, 4), multiple = TRUE)
  })

  output$plot_len_fit <- renderPlot({
    fit <- r$fit()
    yrs <- if (length(input$res_years)) as.numeric(input$res_years) else NULL
    plot_len(fit, year = yrs, by_gear = identical(input$res_by, "gear"))
  })

  output$plot_sel_fit <- renderPlot(plot_sel(r$fit()))

  output$sel_table <- renderTable({
    fit <- r$fit()
    tryCatch({
      sp <- selpars_flicc(fit)
      do.call(rbind, lapply(names(sp), function(g) {
        p <- sp[[g]]
        nm <- dimnames(p)$params
        v <- as.numeric(p)
        data.frame(Gear = g, Parameter = nm, Meaning = unname(sel_meaning[nm]),
                   Value = round(v, ifelse(nm == "h", 2, 1)), stringsAsFactors = FALSE)
      }))
    }, error = function(e) data.frame(Note = "Fitted selectivity values are not available."))
  })

  output$plot_spr_fit <- renderPlot({
    fit <- r$fit()
    tg <- (input$target %||% 40) / 100
    plot_spr(fit, ci = isTRUE(input$spr_ci), reflines = isTRUE(input$spr_ref),
             ref_levels = c(tg, 0.2, 0.1))
  })

  conv <- reactive({
    fit <- r$fit()
    flicc_convergence(fit)
  })

  output$conv_banner <- renderUI({
    cv <- conv()
    tier <- cv$value[cv$check == "Overall"]
    if (identical(tier, "ok")) div(class = "infobox", "Overall: ok. The model converged.")
    else div(class = "warnbox", paste0("Overall: ", tier, ". Treat the results with care."))
  })

  output$conv_table <- renderTable({
    cv <- conv()
    data.frame(Check = cv$check, Value = as.character(cv$value),
               Passed = ifelse(is.na(cv$passed), "", ifelse(cv$passed, "yes", "no")))
  })

  # ---- residuals (OSA only) ----
  resid_osa <- reactive({
    fit <- r$fit()
    resid_flicc(fit, type = "osa")
  })

  output$plot_res_bubble <- renderPlot({
    fit <- r$fit()
    res <- resid_osa()
    nyr <- length(unique(res$year))
    validate(need(nyr >= 3, "The bubble plot needs 3 or more years of data."))
    plot_resid_bubble(res, fit = fit, cohorts = isTRUE(input$res_coh))
  })

  output$res_len_years_ui <- renderUI({
    res <- resid_osa()
    yrs <- sort(unique(as.character(res$year)))
    selectInput("res_len_years", "Years", choices = yrs, selected = utils::tail(yrs, 3), multiple = TRUE)
  })

  output$plot_res_len <- renderPlot({
    res <- resid_osa()
    yrs <- if (length(input$res_len_years)) as.numeric(input$res_len_years) else NULL
    plot_resid_len(res, year = yrs, by_gear = TRUE, pool_years = isTRUE(input$res_pool))
  })
}
