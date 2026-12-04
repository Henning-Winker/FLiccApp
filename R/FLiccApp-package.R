#' @keywords internal
"_PACKAGE"

# The app (inst/app) attaches FLCore, FLicc and ggplot2 and calls these
# packages; importing one function from each records them as used by the
# package.
#' @importFrom FLicc fiticc
#' @importFrom FLCore FLQuant
#' @importFrom ggplot2 ggplot
#' @importFrom grDevices png
#' @importFrom stats median
#' @importFrom utils head
NULL
