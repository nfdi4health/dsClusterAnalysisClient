#'
#' @title Checks that an object exists on every server
#' @description Asks every server whether an object of the given name exists and
#' stops when it is missing on at least one of them.
#' @details Does what the internal function \code{isDefined} of dsBaseClient does for one
#' object: it calls the server-side function \code{exists} of dsBase.
#' @param datasources a list of \code{\link[DSI]{DSConnection-class}} objects obtained after login
#' @param obj a character string, the name of the server-side object, or of a column in
#' the form 'D$column'
#' @return a list with one logical per server, invisibly
#' @author Florian Schwarz for the German Institute of Human Nutrition
#' @noRd
#'

internal_isDefined <- function(datasources, obj){

  if(!is.character(obj) || length(obj) != 1){
    stop("The name of the input object must be a single character string.", call. = FALSE)
  }

  # 'D$column': the column is looked for in the data frame
  parts <- strsplit(obj, "$", fixed = TRUE)[[1]]

  if(length(parts) == 2){
    cally <- call("exists", parts[2], as.name(parts[1]))
  }else{
    cally <- call("exists", obj)
  }

  defined <- DSI::datashield.aggregate(datasources, cally)
  missing_in <- names(defined)[!vapply(defined, isTRUE, logical(1))]

  if(length(missing_in) > 0){
    stop("The input object ", obj, " is not defined in ", paste(missing_in, collapse = ", "), "!", call. = FALSE)
  }

  invisible(defined)

}
