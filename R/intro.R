# Introduction page: background about the tool. Sits on the first item of the left panel.
# Blank sections are marked TO FILL; they show only a heading.

intro_ui <- function() {
  div(style = "max-width: 1000px; padding: 0 6px 30px 6px; font-size: 16px; line-height: 1.5;",
    h2(style = "font-weight:700;", "Length-interval catch curves (FLicc)"),
    p("This method allows to estimate stock status, expressed as the spawning potential ratio (SPR), ",
      "from annual length-frequency samples from catches and life-history parameters."),

    h3("Method description"),
    p("FLicc estimates stock status based on the spawning potential ratio (SPR), that is the proportion of the unfished ",
      "spawning output left under current fishing. An SPR of 100% indicates an unfished stock, while a value of 0 indicates a ",
      "stock without any spawning output left. FLicc compares the length compositions observed in each year and gear with those ",
      "expected from an equilibrium model that combines growth, natural mortality, maturity, gear selectivity and fishing mortality, ",
      "and adjusts selectivity and fishing mortality until the two agree as closely as possible. ",
      "It requires length composition data by gear and year (counts per length bin), information about the asymptotic length of the ",
      "von Bertalanffy growth equation (L∞), the von Bertalanffy growth coefficient (k), natural mortality (M), length at 50% ",
      "maturity (L50), and the parameters of the length-weight relationship of the species. ",
      "Results are shown as SPR by year with a 95% interval, together with fishing mortality compared with a target-based reference, ",
      "and length-based indicators that can be read alongside the model."),

    h3("Assumptions of FLicc"),
    p("FLicc makes specific assumptions about the data, the stock and the fisheries targeting the stock. It is important to be ",
      "aware of these assumptions and, thus, the limitations of the results."),
    tags$ul(
      tags$li(tags$b("Representative length measurements: "),
        "The routine assumes that samples represent the length distribution of the catch of each gear. Where several gears are used, ",
        "gear shares of the catch must come from catch or landings, not from the number of fish measured."),
      tags$li(tags$b("Equilibrium conditions: "),
        "Within each year the stock is assumed to be in a steady state under that year's fishing pressure. Fishing mortality may ",
        "change from year to year, but the model does not follow cohorts through time."),
      tags$li(tags$b("Density dependence: "),
        "The routine assumes density-independent growth and maturity. Reference points are based on a per-recruit model, thus no ",
        "assumptions are made about the stock-recruitment relationship."),
      tags$li(tags$b("Life-history values treated as known: "),
        "Growth, natural mortality and maturity values are taken as given, so the 95% interval does not include any error in them. ",
        "Alternative values can be tested in the tool."),
      tags$li(tags$b("Somatic growth follows von Bertalanffy: "),
        "Growth of individuals in length follows the von Bertalanffy equation, with variation among individuals described by growth-type groups."),
      tags$li(tags$b("Selectivity is estimated, not observed: "),
        "Selectivity of each gear follows a chosen shape and is estimated from the length data, so different shapes can give different results."),
      tags$li(tags$b("Closed population: "),
        "The routine assumes that the stock under study is closed, meaning that there is no immigration or emigration taking place.")),

    h3("Workflow considerations"),
    p("To run this length-based workflow:"),
    tags$ol(
      tags$li("Open the 'Tool' menu in the left panel. The 'Setup' step opens first."),
      tags$li("In Setup, on the 'Data' tab, upload a length-frequency data set (one row per length bin, year and gear) or tick 'Use example data'. Loading new data resets the app and clears saved runs."),
      tags$li("On the 'Life history' tab, specify the life-history values (L∞, k, M, L50 and the length-weight parameters) and choose a natural mortality model. The boxes start blank, so no values are assumed for a species."),
      tags$li("On the 'Fishery' tab, set selectivity shape and share of catch for each gear, in the order of the data file. Optionally review the 'Model options' tab."),
      tags$li("Optionally use 'Explore data' to check sample sizes, set effective sample sizes, find the largest fish, or trim lengths."),
      tags$li("Name the run in the left panel and press 'Run model'."),
      tags$li("Check the fit under 'Model results': convergence, fitted compared with observed length compositions, and residuals. A well-fitting model can still be wrong if the data or assumptions are."),
      tags$li("Optionally change one setting at a time and run again, then use 'Compare models' to see how far the answer moves. Up to six runs are kept. 'Selectivity' and 'Test assumptions' refit the model under other assumptions, and the Combine runs and Combine gears tabs show the spread across runs or the effect of merging gears."),
      tags$li("Read 'Management' and 'Indicators' alongside other evidence, never alone."),
      tags$li("Download tables ('Download CSV') and plots ('Download PNG') with the buttons beside each result."),
      tags$li("The 'Start over' button removes the loaded data and resets the settings to default values.")),
    p("Steps marked * are required; all others are optional. Error messages may display in place of figures where an error has occurred."),

    h3("Run time"),
    # TO FILL

    h3("References")
    # TO FILL
  )
}
