#'
#' @title Model-based clustering of mixed data with variable selection
#' @description Clusters the observations of a data frame with numeric and categorical variables,
#' in one study or across several studies. The clustering itself is done by the function
#' \code{VarSelCluster} of the VarSelLCM package on the servers.
#' @details With one study, the server-side function \code{varSelLcmSingleDS1} clusters the data
#' and assigns the cluster of each observation to \code{newobj}.
#'
#' With several studies, the function works in four steps:
#' \enumerate{
#'   \item Each study clusters its own data and returns a summary per cluster: mean and standard
#'   deviation of the numeric variables, counts of the levels of the categorical variables and
#'   the number of observations (\code{varSelLcmDS1}).
#'   \item Each study clusters its own data again, together with data simulated from the other
#'   studies' summaries, \code{num.iterations} times (\code{varSelLcmDS2}), and returns the
#'   summary and the fit of the resulting model (\code{varSelLcmDS3}).
#'   \item The client matches the clusters of every further study to those of the first study,
#'   by clustering the summaries.
#'   \item Each study renumbers its clusters accordingly and assigns them to \code{newobj}
#'   (\code{varSelLcmDS4}).
#' }
#' The servers stop when a cluster would have a level of a categorical variable with fewer
#' observations than the server's disclosure threshold allows.
#'
#' The data frame needs at least one numeric variable and one factor, the same columns in every
#' study, and factors whose levels are numbers (e.g. 0 and 1).
#' @param df a character string, the name of the data frame on the servers
#' @param num.clust the number of clusters
#' @param vbleSelec logical, whether variables are selected (\code{TRUE}, the default) or all variables
#' are taken as discriminative
#' @param crit.varsel the information criterion used for model selection: "AIC", "BIC" (default) or
#' "MICL" with variable selection, "AIC", "BIC" or "ICL" without
#' @param initModel the number of initialisations of the algorithm maximising the MICL criterion
#' (only used with \code{crit.varsel = "MICL"}); default is 50
#' @param nbcores the number of cores the servers use; default is 1
#' @param nbSmall the number of small EM algorithms run for the maximum likelihood inference; default is 250
#' @param iterSmall the number of iterations of each small EM algorithm; default is 20
#' @param nbKeep the number of chains kept for the final EM algorithm; default is 50
#' @param iterKeep the maximum number of iterations of each EM algorithm; default is 1000
#' @param tolKeep the gap between two successive iterations of the EM algorithm at which it stops; default is 1e-7
#' @param num.iterations with several studies, how often each study adds data simulated from the
#' other studies' summaries (step 2); must be more than 1, default is 5
#' @param newobj the name of the object the clusters are assigned to on the servers; default is \code{ClusterFinal}
#' @param datasources a list of \code{\link[DSI]{DSConnection-class}} objects obtained after login
#' @return With one study, a message that the clusters were assigned. With several studies, a list
#' of five elements: (1) the summary per cluster and study with the column \code{Matching}, the
#' cluster of the first study each cluster was matched to, (2) the discriminative power of the
#' variables per study, (3) the variables found irrelevant for the clustering per study, (4) the
#' model fit per study (log-likelihood, AIC, BIC, ICL) and (5) the model of the last matching.
#' In both cases the clusters themselves stay on the servers, in the object \code{newobj}.
#' @author Florian Schwarz for the German Institute of Human Nutrition
#' @import DSI
#' @import dsBaseClient
#' @import methods
#' @importFrom magrittr %>%
#' @import dplyr
#' @import VarSelLCM
#' @export
#' 


ds.varSelLcm <- function(df = NULL, num.clust = NULL, vbleSelec = TRUE, crit.varsel = "BIC", initModel = 50, nbcores = 1, nbSmall = 250, iterSmall = 20, nbKeep = 50, iterKeep = 1000, tolKeep = 1e-7, num.iterations = 5, newobj = NULL, datasources = NULL){
  
  # look for DS connections
  if(is.null(datasources)){
    datasources <- datashield.connections_find()
  }
  
  
  # ensure datasources is a list of DSConnection-class
  if(!(is.list(datasources) && all(unlist(lapply(datasources, function(d) {methods::is(d,"DSConnection")}))))){
    stop("The 'datasources' were expected to be a list of DSConnection-class objects", call.=FALSE)
  }
  
  if(is.null(df)){
    stop("Please provide the name of the input object!", call.=FALSE)
  }
  
  if(is.null(num.clust)){
    stop("Please specify the number of clusters!", call.=FALSE)
  }
  
  if(!(num.iterations > 1)){
    stop("The number of iterations should be more than 1.", call.=FALSE)
  }
  
  defined <- internal_isDefined(datasources, df)
  
  
  # call the internal function that checks the input object is of the same class in all studies.
  typ <- internal_checkClass(datasources, df)
  
  # Check whether the input is of type 'data.frame'
  if(!('data.frame' %in% typ)){
    stop("Only objects of type 'data.frame' are allowed for the clustering.", call.=FALSE)
  }
  
  studies_in_analysis <- length(datasources)
  
  if(is.null(newobj)){
    
    newobj <- "ClusterFinal"
    
  }
  
  if(studies_in_analysis == 1){
    
    call_single <- call("varSelLcmSingleDS1", df, num.clust, vbleSelec, crit.varsel, initModel, nbcores, nbSmall, iterSmall, nbKeep, iterKeep, tolKeep)
    DSI::datashield.assign(datasources, newobj, call_single)
    
    message <- paste0("The clusters have been successfully assigned on the server-side.")
    return(message)
    

  } else if(studies_in_analysis > 1){
    
  

  
  # call the server side function that does the operation
  cally <- call("varSelLcmDS1", df, num.clust, vbleSelec, crit.varsel, initModel, nbcores, nbSmall, iterSmall, nbKeep, iterKeep, tolKeep)
  initialRun <- DSI::datashield.aggregate(datasources, cally)
  
  
  message("1st part completed.")
  
  
  
  server_col_names <- list()
  
  for (i in 1:length(datasources)){
    
    server_col_names[[i]] <- names(initialRun[[datasources[[i]]@name]])
    
  }
  
  server_col_names_comb <- unique(unlist(server_col_names))
  
  initialRun_mod <- data.frame(matrix(nrow = num.clust, ncol = length(server_col_names_comb)))
  colnames(initialRun_mod) <- server_col_names_comb
  
  initialRun_mod_list <- list()
  
  for (i in 1:length(datasources)){
    
    initialRun_mod_list[[i]] <- initialRun_mod
  }
  
  names(initialRun_mod_list) <- names(initialRun)
  
  for (k in 1:length(initialRun_mod_list)){
    for (i in 1:length(server_col_names_comb)){
      if(server_col_names_comb[i] %in% server_col_names[[k]]){
        
        initialRun_mod_list[[k]][,server_col_names_comb[i]] <- initialRun[[k]][,server_col_names_comb[i]]
        
      }
    }
  }
  
  
  
  ######################################
  ######################################
  ######################################
  ######################################
  
  variables_number <- dsBaseClient::ds.dim(x = df, type = "combine", datasources = datasources)[[1]][2]
  
  initialRun_char_vect <- paste0(as.character(unlist(initialRun_mod_list)), collapse = ",")
  colnames_char_vect <- paste0(as.character(colnames(initialRun_mod_list[[1]])), collapse = ",")
  entries_per_study <- variables_number * num.clust
  
  ######################################
  ######################################
  ######################################
  ######################################
  ######################################
  
  newobj_pre <- "cluster_pre"
  callz <- call("varSelLcmDS2", df, num.clust, vbleSelec, crit.varsel, initModel, nbcores, nbSmall, iterSmall, nbKeep, iterKeep, tolKeep, num.iterations, initialRun_char_vect, colnames_char_vect, entries_per_study)
  DSI::datashield.assign(datasources, newobj_pre, callz)
  
  
  callww <- call("varSelLcmDS3", df)
  results_obj <- DSI::datashield.aggregate(datasources, callww)
  
  message("2nd part completed.")
  
  
  
  ######################################
  ######################################
  ######################################
  ### can still be improved 
  
  summary_data <- list()
  model_data <- list()
  discrim_data <- list()
  irrelevant_names <- list()
  
  performance <- as.data.frame(matrix(nrow = studies_in_analysis, ncol = 5))
  colnames(performance) <- c("ServerName", "Loglikelihood", "AIC", "BIC", "ICL")
  
  for (i in 1:length(results_obj)){
    
    results_obj[[i]][[1]]$ServerName <- names(results_obj)[i]
    summary_data[i] <- results_obj[[i]][1]
    irrelevant_names[[i]] <- results_obj[[i]][2]
    discrim_data[[i]] <- results_obj[[i]][3]
    performance[i, "ServerName"] <- names(results_obj)[i]
    performance[i, "Loglikelihood"] <- results_obj[[i]][[4]]
    performance[i, "AIC"] <- results_obj[[i]][[5]]
    performance[i, "BIC"] <- results_obj[[i]][[6]]
    performance[i, "ICL"] <- results_obj[[i]][[7]]

  }
  
  #message(paste0("Irrelevant Names: ", irrelevant_names))
  
  
  comparison_obj <- dplyr::bind_rows(summary_data)
  
  order_object <- comparison_obj %>%
    dplyr::relocate(dplyr::all_of(c("ServerName", "results_values")))
  
  
  exclude_list <- c("ServerName", "results_values")
  
  
  # variable_to_be_excluded <- unique(unlist(irrelevant_names))
  # position_col <- c()
  # 
  # for (e in 1:length(colnames(order_object))){
  #   
  #   
  #   logi_int <- strsplit(colnames(order_object), "_X_")[[e]][2] %in% variable_to_be_excluded
  #   position_col[e] <- logi_int
  #   
  # }
  # 
  # final_exclude_list <- c(exclude_list,
  #                         colnames(order_object)[position_col])
  
  final_exclude_list <- c(exclude_list)
  
  #message("works until before matching.")
  
  variable_importance <- dplyr::bind_rows(discrim_data)
  #variable_irrelevance <- bind_rows(irrelevant_names)
  
  
  matching_vector <- rep(NA, dim(order_object)[1])
  
  for (n in 2:studies_in_analysis){
    
    first_server <- seq(from = 1, to = num.clust, by = 1)
    additional_server <- seq(from = (n-1)*num.clust + 1, to = (n)*num.clust, by = 1)
    
    #### needs adjustment which columns to take into account
    
    # message(paste0("First Server: ", as.character(first_server)))
    # message(paste0("Additional Server:", as.character(additional_server)))
    # message(paste0("Colnames Order Object:", as.character(colnames(order_object))))
    # message(paste0("Final Exclude List:", as.character(final_exclude_list)))
    

    status <- TRUE
    count <- 0
    while(status){
      
      count <- count + 1
      
      matching_cluster <- VarSelLCM::VarSelCluster(x = order_object[c(first_server, additional_server), !(colnames(order_object) %in% final_exclude_list)],
                                                   gvals = num.clust)
      
      matching_indiv <- matching_cluster@partitions@zMAP
      
      
      matching_vector[first_server] <- 1:num.clust
      
      serv1 <- matching_indiv[seq(from = 1, to = num.clust, by = 1)]
      serv2 <- matching_indiv[seq(from = num.clust + 1, to = 2*num.clust, by = 1)]
      
      status1 <- all(seq(1:num.clust) %in% serv1)
      status2 <- all(seq(1:num.clust) %in% serv2)
      
      if(all(status1, status2)){
        status <- FALSE
      }
      
      if(count > 250){
        status <- FALSE
      }
      
    }  
    
    
    # no assignment found in which both studies have every cluster once
    if(!all(status1, status2)){
      stop("The clusters of ", datasources[[n]]@name, " could not be matched to the clusters of ", datasources[[1]]@name,
           ". The clusters of the studies may differ too much; try another number of clusters.", call.=FALSE)
    }
    
    pos <- c()
    for (ll in 1:length(serv2)){
      
      pos[ll] <- which(serv1 == serv2[ll])
      
    }
    matching_vector[additional_server] <- pos
  }
  
  order_object$Matching <- matching_vector
  matching_object <- subset(order_object, select = c("ServerName", "results_values", "Matching"))
  

  
  for (zz in 1:length(datasources)){
    
    final_match_df <- matching_object %>%
      dplyr::filter(.data$ServerName == datasources[[zz]]@name) %>%
      dplyr::select(dplyr::all_of(c("results_values", "Matching")))
    
    final_match_char <- paste0(as.character(unlist(as.vector(final_match_df))), collapse = ",")
    final_colnames_char <- paste0(as.character(colnames(final_match_df)), collapse = ",")
    
    callx <- call("varSelLcmDS4", num.clust, final_match_char, final_colnames_char)
    
    #current_datasource <- datasources[[zz]]@name
    
    DSI::datashield.assign(datasources[[zz]], newobj, callx)
    
    
  }
  
  
  
  model_information <- list(order_object,
                            variable_importance,
                            irrelevant_names,
                            performance,
                            matching_cluster)
  
  
  outcome <- model_information
  
  
  
  
  
  return(outcome)
  
  }
  
}
