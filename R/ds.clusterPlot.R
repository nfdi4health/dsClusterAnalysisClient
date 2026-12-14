#'
#' @title Draws the dendrogram of a hierarchical clustering
#' @description This function is similar to the function 'fviz_dend' from the factoextra package
#' @details The function calls the server-side function \code{clusterPlotDS}, which draws the dendrogram
#' of an object of class 'hclust' (as created by \code{ds.hclust}) and returns the plot.
#' The dendrogram is drawn without any labels to prevent disclosure.
#' @param tree is a string character specifying the name of the hclust object
#' @param k specifies the number of clusters in which the tree should be cut 
#' @param h specifies the height of a tree at which the tree should be cut
#' @param k_colors is a vector containing colors to be used for groups
#' @param palette a vector containing colors to be used for groups
#' @param show_labels will always be set to false on the server-side for disclosure reasons 
#' @param color_labels_by_k is a logical value which colors the branches by group when k is not NULL
#' @param datasources a list of \code{\link[DSI]{DSConnection-class}} objects obtained after login
#' @return a list with one plot (class 'ggplot') per study
#' @author Florian Schwarz for the German Institute of Human Nutrition
#' @import DSI
#' @import dsBaseClient
#' @import methods
#' @export
#' 


ds.clusterPlot <- function(tree=NULL, k = NULL, h = NULL, k_colors = NULL, palette = NULL, show_labels = TRUE, color_labels_by_k = FALSE, datasources=NULL){
  
  # look for DS connections
  if(is.null(datasources)){
    datasources <- datashield.connections_find()
  }
  
  
  # ensure datasources is a list of DSConnection-class
  if(!(is.list(datasources) && all(unlist(lapply(datasources, function(d) {methods::is(d,"DSConnection")}))))){
    stop("The 'datasources' were expected to be a list of DSConnection-class objects", call.=FALSE)
  }
  
  if(is.null(tree)){
    stop("Please provide the name of the input object!", call.=FALSE)
  }
  
  
  defined <- internal_isDefined(datasources, tree)
  
  
  
  if(!(is.null(k)) && !(is.null(h))){
    stop("Please specify only one of 'k' or 'h'.", call.=FALSE)
  }
  
  
  # call the internal function that checks the input object is of the same class in all studies.
  typ <- internal_checkClass(datasources, tree)
  
  # Check whether the input is either of type data frame or matrix
  if(!('hclust' %in% typ)){
    stop("Only objects of type 'hclust' are allowed.", call.=FALSE)
  }
  
  

  # call the server side function that does the operation
  cally <- call("clusterPlotDS", tree, k, h, k_colors, palette, show_labels, color_labels_by_k)
  outcome <- DSI::datashield.aggregate(datasources, cally)
  
  return(outcome)
  
  
}



















