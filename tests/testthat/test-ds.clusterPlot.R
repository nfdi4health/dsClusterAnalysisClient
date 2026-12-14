test_that("ds.clusterPlot returns a dendrogram per study", {
  skip_without_server()

  ds.dist(df.name = "D", newobj = "diss", datasources = conns_num)
  ds.hclust(diss = "diss", newobj = "tree", datasources = conns_num)

  res <- ds.clusterPlot(tree = "tree", k = 3, datasources = conns_num)

  expect_named(res, c("Server1", "Server2"))
  expect_s3_class(res$Server1, "ggplot")
  expect_s3_class(res$Server2, "ggplot")
})

test_that("ds.clusterPlot checks its input", {
  skip_without_server()

  ds.dist(df.name = "D", newobj = "diss", datasources = conns_num)
  ds.hclust(diss = "diss", newobj = "tree", datasources = conns_num)

  expect_error(ds.clusterPlot(k = 2, datasources = conns_num), "Please provide the name of the input object!", fixed = TRUE)
  expect_error(ds.clusterPlot(tree = "not_there", k = 2, datasources = conns_num), "The input object not_there is not defined in Server1, Server2!", fixed = TRUE)
  expect_error(ds.clusterPlot(tree = "tree", k = 2, h = 100, datasources = conns_num), "Please specify only one of 'k' or 'h'.", fixed = TRUE)
  expect_error(ds.clusterPlot(tree = "diss", k = 2, datasources = conns_num), "Only objects of type 'hclust' are allowed.", fixed = TRUE)
})
