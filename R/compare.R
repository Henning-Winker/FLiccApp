# Step 4: Compare models (saved runs)

compare_ui <- function() {
  tabsetPanel(
    id = "compare_tabs",
    tabPanel("Saved runs",
      box(width = 12, title = "Saved runs",
        uiOutput("cmp_empty"),
        tableOutput("cmp_table"),
        dl_btn("dl_cmp"),
        p(class = "note", "Group: runs with the same letter used the same data and likelihood (same sample size, trim and observation model). AIC and the difference in AIC (dAIC) are only meaningful within a group, and dAIC is measured from the best run in the group. For runs in different groups, compare the SPR instead."),
        fluidRow(
          column(4, uiOutput("cmp_remove_ui")),
          column(2, br(), actionButton("cmp_remove", "Remove run")),
          column(2, br(), actionButton("cmp_clear", "Clear table"))),
        p(class = "note", "The run currently shown cannot be removed. Up to 6 runs are kept."))),
    tabPanel("SPR comparison",
      box(width = 12, title = "Choose runs to show",
        uiOutput("cmp_pick_ui"),
        checkboxInput("cmp_ci", "Show 95% interval", FALSE),
        checkboxInput("cmp_ref", "Show reference lines", TRUE)),
      fluidRow(
        box(width = 6, title = "SPR for the selected runs", plotOutput("cmp_spr", height = 340)),
        box(width = 6, title = "Selectivity for the selected runs", plotOutput("cmp_sel", height = 340))))
  )
}

compare_server <- function(input, output, session, rv, r) {

  run_names <- reactive(vapply(rv$runs, function(x) x$name, character(1)))

  fits_list <- function(keep = NULL) {
    fl <- lapply(rv$runs, function(x) x$fit)
    names(fl) <- run_names()
    if (!is.null(keep)) fl <- fl[names(fl) %in% keep]
    fl
  }

  output$cmp_empty <- renderUI({
    if (!length(rv$runs)) div(class = "infobox", "Run the model first. Each run is saved here.")
  })

  cmp_df <- reactive({
    req(length(rv$runs) > 0)
    fs <- fits_summary(fits_list(), spr = r$mt())
    fsp <- grep("^Fspr", names(fs), value = TRUE)
    fsp_ratio <- grep("^F_Fspr", names(fs), value = TRUE)
    fsp <- setdiff(fsp, fsp_ratio)

    # runs that used the same data and likelihood share a group letter
    keys <- vapply(rv$runs, function(x) paste(deparse(x$snap$ess), deparse(x$snap$trim), x$snap$obs), character(1))
    grp <- match(keys, unique(keys))
    aic <- fs$AIC
    daic <- rep(NA_real_, length(aic))
    for (g in unique(grp)) {
      ix <- which(grp == g)
      if (length(ix) > 1) daic[ix] <- round(aic[ix] - min(aic[ix], na.rm = TRUE), 1)
    }
    data.frame(
      Run = paste0(fs$run, ifelse(seq_len(nrow(fs)) == rv$cur, " (shown)", "")),
      `What changed` = vapply(rv$runs, function(x) x$changed, character(1)),
      Convergence = fs$conv,
      `Last-year SPR (95% interval)` = sprintf("%.2f (%.2f to %.2f)", fs$SPR, fs$lwr, fs$upr),
      `F/M` = fs$FM,
      Fspr = fs[[fsp]],
      `F/Fspr` = fs[[fsp_ratio]],
      Group = LETTERS[grp],
      AIC = aic,
      dAIC = ifelse(is.na(daic), "", format(daic)),
      check.names = FALSE, stringsAsFactors = FALSE)
  })
  output$cmp_table <- renderTable(cmp_df(), digits = 3)
  csv_dl(output, "dl_cmp", cmp_df, "saved_runs")

  output$cmp_remove_ui <- renderUI({
    nm <- run_names()
    ch <- nm[-rv$cur]
    selectInput("cmp_which", "Remove which run?", choices = if (length(ch)) ch else "None")
  })

  observeEvent(input$cmp_remove, {
    nm <- run_names()
    k <- match(input$cmp_which, nm)
    if (is.na(k)) return()
    if (k == rv$cur) {
      showNotification("The run currently shown cannot be removed.", type = "warning"); return()
    }
    cur_name <- nm[rv$cur]
    rv$runs <- rv$runs[-k]
    rv$cur <- match(cur_name, run_names())
  })

  observeEvent(input$cmp_clear, {
    rv$runs <- list()
    rv$cur <- 0
  })

  output$cmp_pick_ui <- renderUI({
    nm <- run_names()
    req(length(nm) > 0)
    checkboxGroupInput("cmp_runs", "Runs", choices = nm, selected = nm, inline = TRUE)
  })

  output$cmp_spr <- renderPlot({
    req(length(rv$runs) > 0, length(input$cmp_runs) > 0)
    plot_spr(fits_list(input$cmp_runs), ci = isTRUE(input$cmp_ci), reflines = isTRUE(input$cmp_ref),
             ref_levels = c(r$mt() / 100, 0.2, 0.1))
  })

  output$cmp_sel <- renderPlot({
    req(length(rv$runs) > 0, length(input$cmp_runs) > 0)
    plot_compare_sel(fits_list(input$cmp_runs))
  })
}
