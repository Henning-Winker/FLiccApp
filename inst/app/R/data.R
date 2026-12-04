# Loading data: example data, uploaded files, and "Start over".

data_server <- function(input, output, session, rv, r) {

  # The app starts with no data loaded: tick "Use example data" or upload a file in Setup

  lh_example <- c(55.7, 0.08, 0.162, 31.1859, 4.721956e-06, 3.146168)
  lh_ids <- c("lh_linf", "lh_k", "lh_M", "lh_L50", "lh_a", "lh_b")

  # Put all settings back to their starting values (example data) or blank (own data)
  reset_settings <- function(example) {
    vals <- if (example) lh_example else rep(NA_real_, 6)
    for (i in 1:6) updateNumericInput(session, lh_ids[i], value = vals[i])
    updateRadioButtons(session, "mm", selected = "constant")
    updateSelectInput(session, "obs", selected = "dm")
    updateSelectInput(session, "dm_theta", selected = "saturating")
    updateSelectInput(session, "pop", selected = "gtg")
    updateNumericInput(session, "cvl", value = 0.1)
    updateNumericInput(session, "sigmaF", value = 0.3)
    updateSelectInput(session, "units", selected = "weight")
    updateNumericInput(session, "target", value = 40)
    updateNumericInput(session, "linf_test", value = vals[1])
    updateTextInput(session, "run_name", value = "")
    rv$runs <- list()
    rv$cur <- 0
    rv$explored <- FALSE
    rv$ess_applied <- NULL
    rv$trim <- NULL
    rv$miss <- NULL
    rv$tests <- list()
    rv$ens <- NULL
    rv$fleet <- NULL
    rv$extra <- NULL
    rv$loaded_run <- NULL
    for (i in 1:10) updateNumericInput(session, paste0("ess_", i), value = 500)
    updateNumericInput(session, "Lmin", value = NA)
    updateNumericInput(session, "Lmax", value = NA)
  }

  # Uploading a file replaces the data and resets the app
  observeEvent(input$file, {
    res <- read_upload(input$file$datapath)
    if (!res$ok) {
      showNotification(res$msg, type = "error", duration = 12)
      return()
    }
    rv$long <- res$df
    if (length(res$notes))
      showNotification(paste(res$notes, collapse = "\n"), type = "message", duration = 20)
    rv$source <- "upload"
    rv$file_name <- input$file$name
    updateCheckboxInput(session, "use_example", value = FALSE)
    reset_settings(example = FALSE)
  })

  # The example tick box: ticking loads the example; unticking only matters if the example is in use
  observeEvent(input$use_example, {
    if (isTRUE(input$use_example)) {
      rv$long <- example_long()
      rv$source <- "example"
      reset_settings(example = TRUE)
    } else if (identical(rv$source, "example")) {
      rv$long <- NULL
      rv$source <- "none"
      reset_settings(example = FALSE)
    }
  }, ignoreInit = TRUE)

  # Start over goes back to how the app opens: no data loaded
  observeEvent(input$start_over, {
    rv$long <- NULL
    rv$source <- "none"
    rv$file_name <- ""
    updateCheckboxInput(session, "use_example", value = FALSE)
    reset_settings(example = FALSE)
  })

  # Templates (also copied by fliccapp_templates())
  template_file <- function(name) {
    f <- c(file.path("templates", name), system.file("app", "templates", name, package = "FLiccApp"))
    f[nzchar(f) & file.exists(f)][1]
  }
  for (k in list(c("dl_template", "FLicc_lfd_template.csv"), c("dl_example", "FLicc_lfd_example_alfonsino.csv"))) local({
    id <- k[1]; name <- k[2]
    output[[id]] <- downloadHandler(filename = name, content = function(file) file.copy(template_file(name), file))
  })

  output$data_label <- renderText({
    paste("Using:", switch(rv$source, example = "example data (alfonsino)",
                           upload = rv$file_name, "no data"))
  })

  output$data_preview <- renderUI({
    req(rv$long)
    div(class = "infobox", tags$strong("Preview. "), preview_text(rv$long))
  })
}
