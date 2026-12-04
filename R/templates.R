#' Copy the length-frequency template and example file
#'
#' Writes the csv files that the app reads to a folder. The same files can be
#' downloaded in the app's Setup step.
#'
#' * `FLicc_lfd_template.csv`: blank template, one row per length bin, year
#'   and gear, with the columns `len` (lower edge of the length bin, cm),
#'   `year`, `gear` and `count` (number of fish measured).
#' * `FLicc_lfd_example_alfonsino.csv`: splendid alfonsino, from the
#'   `alfonsino` dataset in FLicc (the app's example data).
#'
#' The app's reader, `FLicc::lfd_flicc()`, also accepts other layouts (for
#' example, FLOSS exports, wide tables and `.rds` files holding `FLQuants`).
#'
#' @param dir Folder to write to (created).
#' @param overwrite Replace existing files.
#' @return The paths of the files written, invisibly.
#' @export
#' @examples
#' fliccapp_templates(tempdir())
fliccapp_templates <- function(dir = ".", overwrite = FALSE) {
  src <- system.file("app", "templates", package = "FLiccApp")
  if (!nzchar(src)) stop("Templates not found: reinstall FLiccApp", call. = FALSE)
  f <- list.files(src, pattern = "\\.csv$", full.names = TRUE)
  dir.create(dir, showWarnings = FALSE, recursive = TRUE)
  out <- file.path(dir, basename(f))
  ok <- file.copy(f, out, overwrite = overwrite)
  if (any(!ok)) warning("Not copied (file exists; use overwrite = TRUE): ",
                        toString(basename(out[!ok])), call. = FALSE)
  invisible(out[ok])
}
