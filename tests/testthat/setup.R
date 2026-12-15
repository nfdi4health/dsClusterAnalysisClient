# The tests run the client-side functions against DSLite servers that have the
# server-side package dsCluster, in this R session.

server_available <- requireNamespace("DSLite", quietly = TRUE) &&
  requireNamespace("dsBase", quietly = TRUE) &&
  requireNamespace("dsCluster", quietly = TRUE)

# In CI the server-side package has to be there. Without it every test against
# the servers is skipped, and the check is green although nothing was tested.
# Elsewhere (CRAN, a computer without the server-side package) they are skipped.
if (!server_available && identical(tolower(Sys.getenv("CI")), "true")) {
  stop("DSLite, dsBase or dsCluster is not installed. In CI the tests against the servers must run, not be skipped.",
       call. = FALSE)
}

skip_without_server <- function(){
  testthat::skip_if_not(server_available, "DSLite, dsBase or dsCluster is not installed")
}

# Two well separated groups with two numeric variables and one factor, for the
# model-based clustering. `prob` is the share of level 1 in the two groups.
make_cluster_data <- function(seed, n = 40, prob = c(0.3, 0.7)){
  set.seed(seed)
  data.frame(x = c(stats::rnorm(n, 10, 1), stats::rnorm(n, 30, 1)),
             y = c(stats::rnorm(n, 5, 1), stats::rnorm(n, 50, 2)),
             f = factor(c(stats::rbinom(n, 1, prob[1]), stats::rbinom(n, 1, prob[2]))))
}

if(server_available){

  #### The made-up test data of the package: its numeric columns, 100 rows per study
  FullData <- utils::read.csv("testsets/TestData_Clustering.csv", sep = ",", dec = ".")
  numeric_columns <- c("Weight", "Height", "Age", "Sport", "Lab_1", "Lab_2")

  Num1 <- FullData[1:100, numeric_columns]
  Num2 <- FullData[101:200, numeric_columns]

  #### Data with a factor, for the model-based clustering
  Mix1 <- make_cluster_data(seed = 1)
  Mix2 <- make_cluster_data(seed = 2)

  #### Defining the server-side data and packages
  # DSLite looks the server up by its name in the global environment
  dslite.server <<- DSLite::newDSLiteServer(tables = list(Num1 = Num1, Num2 = Num2, Mix1 = Mix1, Mix2 = Mix2))
  dslite.server$config(DSLite::defaultDSConfiguration(include = c("dsBase", "dsCluster")))

  login_dslite <- function(tables, symbol = "D"){
    logindata <- data.frame(server = paste0("Server", seq_along(tables)),
                            url = "dslite.server",
                            user = "",
                            password = "",
                            table = tables,
                            options = "",
                            driver = "DSLiteDriver")
    DSI::datashield.login(logindata, assign = TRUE, symbol = symbol)
  }

  #### Two studies with the numeric data, two with the mixed data, one with the mixed data
  conns_num <- login_dslite(c("Num1", "Num2"))
  conns_mix <- login_dslite(c("Mix1", "Mix2"))
  conns_single <- login_dslite("Mix1")

  # the server-side object of a study
  server_object <- function(conns, name){
    DSLite::getDSLiteData(conns, name)
  }

  withr::defer({
    DSI::datashield.logout(conns_num)
    DSI::datashield.logout(conns_mix)
    DSI::datashield.logout(conns_single)
    rm("dslite.server", envir = globalenv())
  }, testthat::teardown_env())

}
