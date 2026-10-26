# Step 6: Test assumptions (advanced). Each tab refits the model under other assumptions.
# A test never changes the main model unless you press Apply, then run the model.

# Table and plot shown under every test
test_results_ui <- function(id) {
  tagList(
    uiOutput(paste0(id, "_msg")),
    box(width = 12, title = "Change from the main model", status = "warning",
        tableOutput(paste0(id, "_table")), dl_btn(paste0(id, "_dl")), uiOutput(paste0(id, "_note"))),
    box(width = 12, title = "SPR: main model vs each test", status = "warning",
        plotOutput(paste0(id, "_plot"), height = 340))
  )
}

test_ui <- function() {
  tabsetPanel(
    id = "test_tabs",
    tabPanel("Natural mortality",
      uiOutput("t_empty"),
      box(width = 12, title = "Models to compare",
        p("The same data fitted with different natural mortality assumptions. Each model gets a convergence check, because some can fail to fit with some data."),
        checkboxGroupInput("t_mm_pick", NULL, inline = TRUE,
          choices = c("Constant" = "constant", "Inverse" = "inverse", "Lorenzen" = "Lorenzen", "Gislason" = "Gislason"),
          selected = c("constant", "inverse", "Lorenzen", "Gislason")),
        actionButton("t_mm_run", "Run comparison"),
        textOutput("t_mm_note"),
        fluidRow(column(4, selectInput("t_mm_apply_to", "Use this model in Setup", choices = c("constant", "inverse", "Lorenzen", "Gislason"))),
                 column(4, br(), actionButton("t_mm_apply", "Apply to Setup")))),
      test_results_ui("t_mm")),

    tabPanel("CVL and tail options",
      box(width = 12, title = "Growth variability and ways to limit the largest fish",
        p("Tick the options to test. Each is compared with your main model."),
        textInput("t_cvl_vals", "CVL values to try (blank for none)", value = "0.07, 0.10, 0.13"),
        checkboxInput("t_plus_on", "Plus group: pool the longest lengths into one bin", TRUE),
        numericInput("t_plus", "Plus group starts at (cm)", value = NA, width = "220px"),
        checkboxInput("t_rob_on", "Robust likelihood: limit the cost of a few unexpected fish", TRUE),
        numericInput("t_rob", "Robustness (a small number, e.g. 0.001)", value = 0.001, width = "220px"),
        checkboxInput("t_tail_on", "Tail cut: ignore the longest lengths", TRUE),
        numericInput("t_tail", "Tail cut at (cm)", value = NA, width = "220px"),
        p(class = "note", "Blank length boxes start at 85% of Linf."),
        actionButton("t_cvl_run", "Run tests"),
        p(class = "note", "Refits the model once per ticked option and CVL value."),
        fluidRow(column(4, selectInput("t_cvl_apply_to", "Apply this test to Setup",
                   choices = c("Plus group" = "plus", "Robust likelihood" = "rob", "Tail cut" = "tail", "Clear these options" = "clear"))),
                 column(4, br(), actionButton("t_cvl_apply", "Apply to Setup")))),
      test_results_ui("t_cvl")),

    tabPanel("F over time",
      box(width = 12, title = "Fishing mortality over time",
        p("Fishing mortality is allowed to drift from year to year. Small values give a smooth line, large values follow each year's data."),
        checkboxInput("t_f_re", "Random effects (slow, about 10 seconds)", FALSE),
        textInput("t_f_vals", "Fixed values to try", value = "0.05, 0.1, 0.6, 1"),
        p(class = "note", "The default, 0.3, is the main model."),
        actionButton("t_f_run", "Run comparison"),
        fluidRow(column(4, numericInput("t_f_apply_to", "Use this fixed value in Setup", value = 0.3, min = 0.01, step = 0.05)),
                 column(4, br(), actionButton("t_f_apply", "Apply to Setup")))),
      test_results_ui("t_f")),

    tabPanel("Priors",
      box(width = 12, title = "Let the data adjust Linf and M/k",
        p("Normally these are fixed at your inputs. Here each can move, within limits set by a prior. A standard deviation of 0.05 allows about +/-10% at 95%. Fill in one box, or both. A blank box keeps that value fixed."),
        fluidRow(column(3, numericInput("t_linf_sd", "Linf prior SD", value = 0.05, min = 0, step = 0.01)),
                 column(3, numericInput("t_mk_sd", "M/k prior SD", value = 0.1, min = 0, step = 0.01))),
        actionButton("t_pri_run", "Estimate with priors"),
        fluidRow(column(4, br(), actionButton("t_pri_apply", "Apply to Setup")))),
      box(width = 12, title = "Estimates", tableOutput("t_pri_est")),
      test_results_ui("t_pri")),

    tabPanel("Model type",
      box(width = 12, title = "Growth and observation model options",
        p("Compare how the growth approximation (gtg or gamma) and the way sample counts are treated (multinomial, Dirichlet-multinomial, negative binomial) change the answer."),
        checkboxGroupInput("t_mod_pick", NULL,
          choices = c("gtg + multinomial" = "gtg|mn", "gtg + Dirichlet-multinomial (recommended)" = "gtg|dm",
                      "gtg + negative binomial" = "gtg|nb", "gamma + negative binomial (slower)" = "gamma|nb"),
          selected = c("gtg|mn", "gtg|dm", "gtg|nb")),
        actionButton("t_mod_run", "Run comparison"),
        fluidRow(column(4, selectInput("t_mod_apply_to", "Use this option in Setup",
                   choices = c("gtg + multinomial" = "gtg|mn", "gtg + Dirichlet-multinomial" = "gtg|dm",
                               "gtg + negative binomial" = "gtg|nb", "gamma + negative binomial" = "gamma|nb"))),
                 column(4, br(), actionButton("t_mod_apply", "Apply to Setup")))),
      test_results_ui("t_mod"))
  )
}

test_server <- function(input, output, session, rv, r) {

  output$t_empty <- renderUI({
    if (!length(rv$runs)) div(class = "infobox", "Run the model first, using the Run model button in the left panel.")
  })

  need_run <- function() {
    if (!length(rv$runs)) { showNotification("Run the main model first.", type = "warning"); FALSE } else TRUE
  }

  # Fill the shared table / plot / message outputs of one test
  wire <- function(id, aic, note = NULL) {
    output[[paste0(id, "_msg")]] <- renderUI({
      t <- rv$tests[[id]]
      if (is.null(t) || !length(t$errs)) return(NULL)
      div(class = "warnbox", tags$ul(lapply(names(t$errs), function(n) tags$li(paste0(n, " could not be fitted: ", t$errs[[n]])))))
    })
    output[[paste0(id, "_table")]] <- renderTable({
      t <- rv$tests[[id]]; req(t)
      summ_table(c(list(`Main model` = t$main), t$fits), spr = r$mt(), aic = aic)
    }, digits = 3)
    csv_dl(output, paste0(id, "_dl"), function() {
      t <- rv$tests[[id]]; req(t)
      summ_table(c(list(`Main model` = t$main), t$fits), spr = r$mt(), aic = aic)
    }, function() paste0(run_tag(rv), "_", id))
    output[[paste0(id, "_note")]] <- renderUI({
      if (!aic) p(class = "note", "AIC is left out on purpose: these options change the data or the likelihood, so compare the SPR instead.")
      else if (!is.null(note)) p(class = "note", note)
    })
    output[[paste0(id, "_plot")]] <- renderPlot({
      t <- rv$tests[[id]]; req(t)
      plot_spr(c(list(`Main model` = t$main), t$fits), ci = TRUE, ref_levels = c(r$mt() / 100, 0.2, 0.1))
    })
  }
  wire("t_mm", TRUE, "All natural mortality models use the same data and likelihood, so AIC can be compared.")
  wire("t_cvl", FALSE)
  wire("t_f", TRUE, "The fixed values and the random-effects option use the same data, so AIC can be compared.")
  wire("t_pri", FALSE)
  wire("t_mod", FALSE)

  parse_nums <- function(txt) {
    v <- suppressWarnings(as.numeric(strsplit(trimws(txt %||% ""), "[,; ]+")[[1]]))
    v[!is.na(v)]
  }

  # ---- Natural mortality ----
  observeEvent(input$t_mm_run, {
    if (!need_run()) return()
    run <- rv$runs[[rv$cur]]
    main_m <- run$snap$mm
    pick <- setdiff(input$t_mm_pick, main_m)
    specs <- lapply(setNames(pick, pick), function(m)
      list(stk = stocklen(run$args$lfd, run$args$stk@lhpar, m_model = m)))
    t <- do_tests(run, specs, "Refitting with other natural mortality models.")
    names(t$fits) <- names(t$fits)
    rv$tests$t_mm <- t
  })
  output$t_mm_note <- renderText({
    if (!length(rv$runs)) return("")
    n <- length(setdiff(input$t_mm_pick, rv$runs[[rv$cur]]$snap$mm))
    if (n == 0) "No new fits needed. The selected model was fitted by the main run."
    else paste0(n, if (n == 1) " new fit to run." else " new fits to run.")
  })
  observeEvent(input$t_mm_apply, updateRadioButtons(session, "mm", selected = input$t_mm_apply_to))

  # ---- CVL and tail options ----
  observeEvent(input$t_cvl_run, {
    if (!need_run()) return()
    run <- rv$runs[[rv$cur]]
    linf <- as.numeric(run$fit$stklen@lhpar["linf"])
    def <- round(0.85 * linf, 1)
    specs <- list()
    for (v in parse_nums(input$t_cvl_vals)) specs[[paste0("CVL ", v)]] <- list(settings = list(CVL = v))
    if (isTRUE(input$t_plus_on)) {
      L <- if (is.finite(input$t_plus %||% NA)) input$t_plus else def
      specs[[paste0("Plus group at ", L, " cm")]] <- list(settings = list(Lplus = L))
    }
    if (isTRUE(input$t_rob_on)) {
      e <- if (is.finite(input$t_rob %||% NA)) input$t_rob else 0.001
      specs[[paste0("Robust likelihood (", e, ")")]] <- list(settings = list(rob_eps = e))
    }
    if (isTRUE(input$t_tail_on)) {
      L <- if (is.finite(input$t_tail %||% NA)) input$t_tail else def
      specs[[paste0("Tail cut at ", L, " cm")]] <- list(settings = list(tail_cut = L))
    }
    if (!length(specs)) { showNotification("Tick at least one option or enter CVL values.", type = "warning"); return() }
    rv$tests$t_cvl <- do_tests(run, specs, "Refitting.")
  })
  observeEvent(input$t_cvl_apply, {
    t <- rv$tests$t_cvl
    if (is.null(t)) { showNotification("Run the tests first.", type = "warning"); return() }
    key <- input$t_cvl_apply_to
    ex <- rv$extra
    if (key == "clear") { rv$extra <- NULL; return() }
    nm <- names(t$fits)
    hit <- switch(key, plus = grep("^Plus group", nm), rob = grep("^Robust", nm), tail = grep("^Tail cut", nm))
    if (!length(hit)) { showNotification("That option was not part of the last test.", type = "warning"); return() }
    s <- t$fits[[nm[hit[1]]]]$settings
    ex <- modifyList(if (is.null(ex)) list() else ex,
                     switch(key, plus = list(Lplus = s$Lplus), rob = list(rob_eps = s$rob_eps), tail = list(tail_cut = s$tail_cut)))
    rv$extra <- ex
  })

  # ---- F over time ----
  observeEvent(input$t_f_run, {
    if (!need_run()) return()
    run <- rv$runs[[rv$cur]]
    specs <- list()
    if (isTRUE(input$t_f_re)) specs[["Random effects"]] <- list(settings = list(sigmaF = NULL, F_re = TRUE))
    for (v in parse_nums(input$t_f_vals)) specs[[paste0("Fixed ", v)]] <- list(settings = list(sigmaF = v))
    if (!length(specs)) { showNotification("Tick random effects or enter fixed values.", type = "warning"); return() }
    rv$tests$t_f <- do_tests(run, specs, "Refitting with other F variation.")
  })
  observeEvent(input$t_f_apply, {
    v <- input$t_f_apply_to
    if (!is.null(v) && !is.na(v) && v > 0) updateNumericInput(session, "sigmaF", value = v)
  })

  # ---- Priors ----
  observeEvent(input$t_pri_run, {
    if (!need_run()) return()
    run <- rv$runs[[rv$cur]]
    s <- list()
    if (is.finite(input$t_linf_sd %||% NA) && input$t_linf_sd > 0) s$linf.sd <- input$t_linf_sd
    if (is.finite(input$t_mk_sd %||% NA) && input$t_mk_sd > 0) s$Mk.sd <- input$t_mk_sd
    if (!length(s)) { showNotification("Fill in at least one prior SD.", type = "warning"); return() }
    rv$tests$t_pri <- do_tests(run, list(`Estimated with priors` = list(settings = s)), "Estimating with priors.")
    rv$tests$t_pri$sd <- s
  })
  output$t_pri_est <- renderTable({
    t <- rv$tests$t_pri; req(t, length(t$fits) > 0)
    f <- t$fits[[1]]
    lm <- t$main$report$lhpar; le <- f$report$lhpar
    data.frame(Parameter = c("Linf (cm)", "M/k"),
               `Your input` = c(as.numeric(lm["linf"]), as.numeric(lm["M"]) / as.numeric(lm["k"])),
               Estimated = c(as.numeric(le["linf"]), as.numeric(le["M"]) / as.numeric(le["k"])),
               check.names = FALSE)
  }, digits = 3)
  observeEvent(input$t_pri_apply, {
    t <- rv$tests$t_pri
    if (is.null(t)) { showNotification("Run the test first.", type = "warning"); return() }
    ex <- if (is.null(rv$extra)) list() else rv$extra
    rv$extra <- modifyList(ex, t$sd)
  })

  # ---- Model type ----
  observeEvent(input$t_mod_run, {
    if (!need_run()) return()
    run <- rv$runs[[rv$cur]]
    pick <- input$t_mod_pick
    if (!length(pick)) { showNotification("Tick at least one option.", type = "warning"); return() }
    lab <- c("gtg|mn" = "gtg + multinomial", "gtg|dm" = "gtg + Dirichlet-multinomial",
             "gtg|nb" = "gtg + negative binomial", "gamma|nb" = "gamma + negative binomial")
    specs <- lapply(setNames(pick, lab[pick]), function(p) {
      parts <- strsplit(p, "|", fixed = TRUE)[[1]]
      list(settings = list(pop_model = parts[1], obs_model = parts[2]))
    })
    rv$tests$t_mod <- do_tests(run, specs, "Refitting with other model types.")
  })
  observeEvent(input$t_mod_apply, {
    parts <- strsplit(input$t_mod_apply_to, "|", fixed = TRUE)[[1]]
    updateSelectInput(session, "pop", selected = parts[1])
    updateSelectInput(session, "obs", selected = parts[2])
  })
}
