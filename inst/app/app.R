# FLicc Shiny app: entry point. Start it with FLiccApp::run_app().
# Shiny loads every file in the R/ folder next to this file before it runs,
# so the functions defined there (one file per step) are available here.

library(shiny)
library(shinydashboard)
library(ggplot2)
library(FLCore)
library(FLicc)

ui <- dashboardPage(
  skin = "blue",
  dashboardHeader(title = "FLicc", titleWidth = 280),
  app_sidebar(),
  app_body()
)

server <- function(input, output, session) {
  # rv holds the app's shared state (data, saved runs, which run is shown)
  rv <- reactiveValues(long = NULL, source = "none", file_name = "",
                       runs = list(), cur = 0,
                       ess_applied = NULL, trim = NULL, miss = NULL, mt_edited = FALSE,
                       tests = list(), extra = NULL, loaded_run = NULL,
                       ens = NULL, fleet = NULL)

  # r holds the reactive objects (lfd, life history, snapshot, ...) used by several steps
  r <- make_reactives(input, rv)

  guide_server(input, output, session, rv, r)
  data_server(input, output, session, rv, r)
  setup_server(input, output, session, rv, r)
  run_server(input, output, session, rv, r)
  explore_server(input, output, session, rv, r)
  results_server(input, output, session, rv, r)
  compare_server(input, output, session, rv, r)
  management_server(input, output, session, rv, r)
  indicators_server(input, output, session, rv, r)
  selectivity_server(input, output, session, rv, r)
  test_server(input, output, session, rv, r)
}

shinyApp(ui, server)
