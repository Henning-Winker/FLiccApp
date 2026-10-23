# Step 2: Explore data

explore_ui <- function() {
  tabsetPanel(
    id = "explore_tabs",

    tabPanel("Raw data",
      box(width = 12, title = "Observed length-frequency data",
        plotOutput("plot_raw", height = 460),
        p(class = "note", "Number of fish measured at each length, by gear and year."))),

    tabPanel("Sample size",
      box(width = 12, title = "Samples by gear and year",
        uiOutput("data_warn"),
        plotOutput("plot_n", height = 360),
        p(class = "note", "Number of fish and number of length bins with fish, for each gear and year.")),
      box(width = 12, title = "Effective sample size",
        p("Rescales each gear-year to this total and keeps the proportions. Your data file is not changed. The model then gives every gear-year the weight of this many fish, whatever the real count."),
        numericInput("ess", "Effective sample size per gear-year", value = 500, min = 10, step = 50, width = "260px"),
        p(class = "note", "500 is the default value. Press Apply to use it in the model."),
        uiOutput("ess_warn"),
        actionButton("ess_apply", "Apply to model data"),
        actionButton("ess_reset", "Use raw counts"),
        textOutput("ess_status"))),

    tabPanel("Consistency",
      box(width = 12, title = "Are the length distributions consistent?",
        plotOutput("plot_rel", height = 420),
        p(class = "note", "Each year scaled to its highest bar."))),

    tabPanel("Largest fish",
      box(width = 12, title = "Largest fish compared with Linf",
        p("Try other Linf values here to see how the shares change. This does not change the value used in the model."),
        numericInput("linf_test", "Linf to test (cm)", value = 55.7, width = "200px"),
        uiOutput("linf_warn"),
        tableOutput("largest_table"),
        p(class = "note", "Share of the sampled fish near or beyond Linf, by gear.")),
      box(width = 12, title = "Trim the lengths shown",
        p("Set a smallest and a largest length to look at a subset of the data."),
        textOutput("len_range"),
        fluidRow(
          column(3, numericInput("Lmin", "Remove bins below Lmin (cm)", value = NA)),
          column(3, numericInput("Lmax", "Remove bins starting at or above Lmax (cm)", value = NA))),
        p(class = "note", "Leave a box blank to keep all lengths on that side."),
        uiOutput("trim_info"),
        plotOutput("plot_trim", height = 360),
        actionButton("trim_apply", "Apply to model data"),
        actionButton("trim_reset", "Use all lengths"),
        textOutput("trim_status"),
        p(class = "note", "Applying trims the data used by the model. SPR then refers to fish from Lmin upward. The model needs a re-run."))),

    tabPanel("Growth",
      box(width = 12, title = "Growth of the growth-type groups",
        checkboxInput("gr_comp", "Show the unfished length composition of each group", FALSE),
        plotOutput("plot_growth", height = 380),
        p(class = "note", "One growth curve per growth-type group, from the Linf, k and growth variability you entered, with the largest fish observed for each gear. Fish above the largest group cannot be produced by the model.")),
      box(width = 12, title = "Cohort tracks over the length compositions",
        checkboxInput("gr_band", "Show +/- 2 SD bands", TRUE),
        plotOutput("plot_growth_lfd", height = 420),
        p(class = "note", "Each track follows a year class from year to year. The spacing between tracks is the annual growth."))),

    tabPanel("Catch curves",
      box(width = 12, title = "Empirical catch curve",
        uiOutput("cc_gear_ui"),
        plotOutput("plot_cc", height = 380),
        p(class = "note", "Log of the number of fish at each length, by year."))),

    tabPanel("Data gaps test",
      box(width = 12, title = "Remove some samples and refit",
        p("Blank out the samples of chosen gear-years and compare the SPR trajectory with the full data. The model bridges gaps using neighbouring years, so intervals widen where data are missing. This tab does not look for missing data: the Sample size tab does that."),
        uiOutput("miss_rows"),
        actionButton("miss_add", "Add another"),
        actionButton("miss_del", "Remove last row"),
        tags$div(style = "margin-top:10px;", actionButton("miss_run", "Run data gaps test")),
        p(class = "note", "Each row removes the years you type for one gear, or for all gears. Fits the model with gaps and compares it with the main fit, so run the main model first."),
        uiOutput("miss_msg")),
      uiOutput("miss_out"))
  )
}

explore_server <- function(input, output, session, rv, r) {

  need_data <- function() validate(need(!is.null(rv$long), "Load data in Setup first."))

  # ---- Raw data ----
  output$plot_raw <- renderPlot({ need_data(); plot_lfd(r$lfd()) })

  # ---- Sample size ----
  output$data_warn <- renderUI({
    need_data()
    w <- data_warnings(r$lfd())
    if (!length(w)) return(NULL)
    div(class = "warnbox", tags$strong("Check the samples. "), "You can still run the model.",
        tags$ul(lapply(w, tags$li)))
  })
  output$plot_n <- renderPlot({ need_data(); plot_lfdn(r$lfd(), ess = rv$ess_applied) })

  output$ess_warn <- renderUI({
    if (identical(input$obs, "mn") && isTRUE((input$ess %||% 0) > 200))
      div(class = "warnbox", "With the multinomial model, 150 to 200 is advised.")
  })
  observeEvent(input$ess_apply, {
    req(input$ess > 0)
    rv$ess_applied <- input$ess
  })
  observeEvent(input$ess_reset, rv$ess_applied <- NULL)
  output$ess_status <- renderText({
    if (is.null(rv$ess_applied)) "The model uses the raw counts."
    else paste0("The model uses an effective sample size of ", rv$ess_applied, " per gear-year.")
  })

  # ---- Consistency ----
  output$plot_rel <- renderPlot({ need_data(); plot_lfd(r$lfd(), type = "relmax") })

  # ---- Largest fish ----
  observeEvent(input$lh_linf, updateNumericInput(session, "linf_test", value = input$lh_linf))

  output$largest_table <- renderTable({
    need_data()
    req(input$linf_test)
    largest_fish_table(r$lfd(), input$linf_test)
  })

  output$linf_warn <- renderUI({
    need_data()
    req(input$linf_test)
    tb <- largest_fish_table(r$lfd(), input$linf_test)
    hi <- tb[tb[["% at or above Linf"]] > 1, ]
    if (!nrow(hi)) return(NULL)
    div(class = "warnbox", tags$ul(lapply(seq_len(nrow(hi)), function(i)
      tags$li(paste0(hi$Gear[i], ": ", hi[["% at or above Linf"]][i],
                     "% of fish are at or above Linf (more than 1%). Re-check Linf, trim extreme lengths, or try a tail cut in Test assumptions.")))))
  })

  output$len_range <- renderText({
    need_data()
    lr <- length_range(r$lfd())
    paste0("Lengths in your data: bins start from ", lr$min, " cm to ", lr$max, " cm (bin width ", lr$step, " cm). Bins are named by their lower edge.")
  })

  trimmed <- reactive({
    need_data()
    lmin <- if (is.finite(input$Lmin %||% NA)) input$Lmin else NULL
    lmax <- if (is.finite(input$Lmax %||% NA)) input$Lmax else NULL
    validate(need(!is.null(lmin) || !is.null(lmax), "Enter Lmin, Lmax or both to see the trimmed data."))
    lfd_trim(r$lfd(), Lmin = lmin, Lmax = lmax, verbose = FALSE)
  })
  output$plot_trim <- renderPlot(plot_lfd(trimmed()))
  output$trim_info <- renderUI({
    tr <- tryCatch(trimmed(), error = function(e) NULL)
    rm <- if (!is.null(tr)) attr(tr, "removed") else NULL
    if (is.null(rm)) return(NULL)
    div(class = "infobox", "Fish removed: ",
        paste0(rm$gear, " ", round(100 * rm$share, 1), "%", collapse = ", "), ".")
  })
  observeEvent(input$trim_apply, {
    lmin <- if (is.finite(input$Lmin %||% NA)) input$Lmin else NULL
    lmax <- if (is.finite(input$Lmax %||% NA)) input$Lmax else NULL
    if (is.null(lmin) && is.null(lmax)) {
      showNotification("Enter Lmin, Lmax or both first.", type = "warning"); return()
    }
    ok <- tryCatch({ lfd_trim(r$lfd(), Lmin = lmin, Lmax = lmax, verbose = FALSE); TRUE },
                   error = function(e) { showNotification(conditionMessage(e), type = "error"); FALSE })
    if (ok) rv$trim <- list(Lmin = lmin, Lmax = lmax)
  })
  observeEvent(input$trim_reset, rv$trim <- NULL)
  output$trim_status <- renderText({
    tr <- rv$trim
    if (is.null(tr)) return("The model uses all lengths.")
    paste0("The model uses lengths from ", tr$Lmin %||% "the smallest", " to ", tr$Lmax %||% "the largest", " cm.")
  })

  # ---- Growth ----
  output$plot_growth <- renderPlot({
    need_data()
    plot_growth(r$lhpar(), CVL = input$cvl, lfd = r$lfd(), composition = isTRUE(input$gr_comp))
  })
  # calculated once and reused, so ticking the band box does not recalculate
  gp_tracks <- reactive({
    need_data()
    withProgress(message = "Calculating cohort tracks. This can take a moment.", value = 0.5, {
      growth_phase_flicc(r$lhpar(), lfd = r$lfd(), CVL = input$cvl)
    })
  })
  output$plot_growth_lfd <- renderPlot({
    plot_growth_lfd(gp_tracks(), band = isTRUE(input$gr_band))
  })

  # ---- Catch curves ----
  output$cc_gear_ui <- renderUI({
    selectInput("cc_gear", "Gear", choices = r$gears(), width = "260px")
  })
  output$plot_cc <- renderPlot({
    need_data()
    req(input$cc_gear)
    plot_zlcc(r$lfd()[[input$cc_gear]], r$lhpar())
  })

  # ---- Data gaps test ----
  miss_n <- reactiveVal(1)
  observeEvent(input$miss_add, if (miss_n() < 6) miss_n(miss_n() + 1))
  observeEvent(input$miss_del, if (miss_n() > 1) miss_n(miss_n() - 1))

  output$miss_rows <- renderUI({
    n <- miss_n()
    g <- r$gears()
    lapply(seq_len(n), function(i) {
      gid <- paste0("miss_gear_", i); yid <- paste0("miss_years_", i)
      fluidRow(
        column(4, selectInput(gid, if (i == 1) "Gear" else NULL,
          choices = c("All gears" = "__all__", setNames(g, g)),
          selected = isolate(input[[gid]]))),
        column(5, textInput(yid, if (i == 1) "Years to remove" else NULL,
          value = isolate(input[[yid]]) %||% (if (i == 1) "2016, 2017" else ""))))
    })
  })

  observeEvent(input$miss_run, {
    if (!length(rv$runs)) {
      showNotification("Run the main model first.", type = "warning"); return()
    }
    run <- rv$runs[[rv$cur]]
    a <- run$args
    lfd2 <- a$lfd
    removed <- character(0)
    for (i in seq_len(miss_n())) {
      yrs <- suppressWarnings(as.numeric(strsplit(trimws(input[[paste0("miss_years_", i)]] %||% ""), "[,; ]+")[[1]]))
      yrs <- yrs[!is.na(yrs)]
      if (!length(yrs)) next
      gsel <- input[[paste0("miss_gear_", i)]] %||% "__all__"
      gs <- if (identical(gsel, "__all__")) names(lfd2) else gsel
      for (g in gs) {
        use <- as.character(yrs)[as.character(yrs) %in% dimnames(lfd2[[g]])$year]
        if (length(use)) {
          q <- lfd2[[g]]
          q[, use] <- 0
          lfd2[[g]] <- q
          removed <- c(removed, paste0(g, ": ", paste(use, collapse = ", ")))
        }
      }
    }
    if (!length(removed)) {
      showNotification("No samples to remove. Check the gears and years (they must be in the data).", type = "warning"); return()
    }
    fit2 <- NULL
    withProgress(message = "Refitting with gaps.", value = 0.5, {
      fit2 <- tryCatch(
        suppressWarnings(fiticc(lfd2, a$stk, sel_fun = a$sel_fun, catch_by_gear = a$catch_by_gear,
                                settings = a$settings, n_restart = 5, verbose = FALSE)),
        error = function(e) e)
    })
    if (inherits(fit2, "error")) {
      showNotification(paste("The test could not be fitted:", conditionMessage(fit2)), type = "error", duration = 12)
      return()
    }
    rv$miss <- list(fit = fit2, lfd = lfd2, run = run$name, removed = removed)
  })

  output$miss_msg <- renderUI({
    if (!length(rv$runs)) div(class = "infobox", "Run the main model first.")
  })

  output$miss_out <- renderUI({
    req(rv$miss)
    tagList(
      div(class = "infobox", "Removed: ", paste(rv$miss$removed, collapse = "; "), "."),
      box(width = 6, title = "Samples left after removal", plotOutput("plot_miss_n", height = 280)),
      box(width = 6, title = "SPR with and without the gaps", plotOutput("plot_miss_spr", height = 280)))
  })
  output$plot_miss_n <- renderPlot(plot_lfdn(rv$miss$lfd))
  output$plot_miss_spr <- renderPlot({
    req(rv$miss, length(rv$runs) > 0)
    plot_spr(list(main = rv$runs[[rv$cur]]$fit, gaps = rv$miss$fit), ci = TRUE)
  })
}
