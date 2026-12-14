test_that("ds.varSelLcm clusters one study", {
  skip_without_server()

  set.seed(1)
  res <- ds.varSelLcm(df = "D", num.clust = 2, datasources = conns_single)

  expect_equal(res, "The clusters have been successfully assigned on the server-side.")

  clusters <- server_object(conns_single, "ClusterFinal")$Server1

  expect_length(clusters, nrow(Mix1))
  # the two groups of the data are found
  expect_length(unique(clusters[1:40]), 1)
  expect_length(unique(clusters[41:80]), 1)
  expect_false(clusters[1] == clusters[41])
})

test_that("ds.varSelLcm clusters two studies and gives matching clusters the same number", {
  skip_without_server()

  set.seed(1)
  expect_message(
    res <- ds.varSelLcm(df = "D", num.clust = 2, num.iterations = 2, newobj = "clusters_matched", datasources = conns_mix),
    "2nd part completed.", fixed = TRUE)

  expect_length(res, 5)

  # the summary per cluster and study, with the cluster of the first study it was matched to
  summary_table <- res[[1]]
  expect_equal(summary_table$ServerName, rep(c("Server1", "Server2"), each = 2))
  expect_true(all(c("results_values", "Mean_X_x", "Mean_X_y", "CAT_X_f_X_0", "CAT_X_f_X_1", "Matching") %in% colnames(summary_table)))
  expect_setequal(summary_table$Matching[summary_table$ServerName == "Server1"], 1:2)
  expect_setequal(summary_table$Matching[summary_table$ServerName == "Server2"], 1:2)

  # the model fit per study
  expect_equal(res[[4]]$ServerName, c("Server1", "Server2"))
  expect_named(res[[4]], c("ServerName", "Loglikelihood", "AIC", "BIC", "ICL"))
  expect_false(anyNA(res[[4]]))

  # on the servers: one cluster per observation, and the group with the low
  # values has the same cluster number in both studies
  clusters <- server_object(conns_mix, "clusters_matched")

  expect_length(clusters$Server1, nrow(Mix1))
  expect_length(clusters$Server2, nrow(Mix2))
  expect_length(unique(clusters$Server1[1:40]), 1)
  expect_length(unique(clusters$Server2[1:40]), 1)
  expect_equal(clusters$Server1[1], clusters$Server2[1])
  expect_equal(clusters$Server1[41], clusters$Server2[41])
  expect_false(clusters$Server1[1] == clusters$Server1[41])
})

test_that("ds.varSelLcm checks its input", {
  skip_without_server()

  expect_error(ds.varSelLcm(num.clust = 2, datasources = conns_mix), "Please provide the name of the input object!", fixed = TRUE)
  expect_error(ds.varSelLcm(df = "D", datasources = conns_mix), "Please specify the number of clusters!", fixed = TRUE)
  expect_error(ds.varSelLcm(df = "D", num.clust = 2, num.iterations = 1, datasources = conns_mix), "The number of iterations should be more than 1.", fixed = TRUE)
  expect_error(ds.varSelLcm(df = "not_there", num.clust = 2, datasources = conns_mix), "The input object not_there is not defined in Server1, Server2!", fixed = TRUE)
  expect_error(ds.varSelLcm(df = "D$x", num.clust = 2, datasources = conns_mix), "Only objects of type 'data.frame' are allowed for the clustering.", fixed = TRUE)
})
