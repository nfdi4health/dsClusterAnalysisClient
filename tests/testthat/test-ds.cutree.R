test_that("ds.cutree assigns the clusters of each study", {
  skip_without_server()

  ds.dist(df.name = "D", newobj = "diss", datasources = conns_num)
  ds.hclust(diss = "diss", newobj = "tree", datasources = conns_num)
  ds.cutree(tree = "tree", k = 3, datasources = conns_num)
  ds.cutree(tree = "tree", h = 200, newobj = "cut_height", datasources = conns_num)

  res <- server_object(conns_num, "cutree.newobj")
  res_height <- server_object(conns_num, "cut_height")
  expected_tree <- stats::hclust(stats::dist(Num1), method = "ward.D2")

  expect_equal(res$Server1, stats::cutree(expected_tree, k = 3), ignore_attr = TRUE)
  expect_length(res$Server2, nrow(Num2))
  expect_equal(res_height$Server1, stats::cutree(expected_tree, h = 200), ignore_attr = TRUE)
})

test_that("ds.cutree checks its input", {
  skip_without_server()

  ds.dist(df.name = "D", newobj = "diss", datasources = conns_num)
  ds.hclust(diss = "diss", newobj = "tree", datasources = conns_num)

  expect_error(ds.cutree(k = 2, datasources = conns_num), "Please provide the name of the input object!", fixed = TRUE)
  expect_error(ds.cutree(tree = "not_there", k = 2, datasources = conns_num), "The input object not_there is not defined in Server1, Server2!", fixed = TRUE)
  expect_error(ds.cutree(tree = "tree", datasources = conns_num), "Please provide a number for k or h for cutting the tree.", fixed = TRUE)
  expect_error(ds.cutree(tree = "diss", k = 2, datasources = conns_num), "Only objects of type 'hclust' are allowed.", fixed = TRUE)
})
