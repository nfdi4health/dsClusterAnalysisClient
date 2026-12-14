test_that("ds.hclust assigns the hierarchical clustering of each study", {
  skip_without_server()

  ds.dist(df.name = "D", newobj = "diss", datasources = conns_num)
  ds.hclust(diss = "diss", datasources = conns_num)
  ds.hclust(diss = "diss", method = "average", newobj = "tree_average", datasources = conns_num)

  res <- server_object(conns_num, "hclust.newobj")
  res_average <- server_object(conns_num, "tree_average")
  expected <- stats::hclust(stats::dist(Num1), method = "ward.D2")

  expect_s3_class(res$Server1, "hclust")
  expect_equal(res$Server1$merge, expected$merge)
  expect_equal(res$Server1$height, expected$height)
  expect_equal(res_average$Server2$height, stats::hclust(stats::dist(Num2), method = "average")$height)
})

test_that("ds.hclust checks its input", {
  skip_without_server()

  expect_error(ds.hclust(datasources = conns_num), "Please provide the name of the input object!", fixed = TRUE)
  expect_error(ds.hclust(diss = "not_there", datasources = conns_num), "The input object not_there is not defined in Server1, Server2!", fixed = TRUE)
  expect_error(ds.hclust(diss = "D", datasources = conns_num), "Only objects of type 'dist' are allowed for the computation of the clustering.", fixed = TRUE)
  ds.dist(df.name = "D", newobj = "diss", datasources = conns_num)
  expect_error(ds.hclust(diss = "diss", method = "other", datasources = conns_num), "Method needs to be one of the following", fixed = TRUE)
})
