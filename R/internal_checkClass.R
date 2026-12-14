#'
#' @title Checks that an object has the same class on every server
#' @description Asks every server for the class of an object and stops when the
#' servers disagree.
#' @details Does what the internal function \code{checkClass} of dsBaseClient does,
#' through the exported \code{dsBaseClient::ds.class}.
#' @param datasources a list of \code{\link[DSI]{DSConnection-class}} objects obtained after login
#' @param obj a character string, the name of the server-side object
#' @return a character vector, the class of the object
#' @author Florian Schwarz for the German Institute of Human Nutrition
#' @noRd
#'

internal_checkClass <- function(datasources, obj){

  classesBy <- dsBaseClient::ds.class(x = obj, datasources = datasources)
  classes <- unique(unlist(classesBy))

  for(n in names(classesBy)){
    if(!setequal(classes, classesBy[[n]])){
      stop("The input object ", obj, " is not of the same class in all studies! ",
           "Use the function 'ds.class' to verify the class of the input object in each study.", call. = FALSE)
    }
  }

  return(classes)

}
