test_that("ds.kmeans assigns the k-means clustering of each study", {
  skip_without_server()

  ds.kmeans(df.name = "D", clusters = 3, datasources = conns_num)
  ds.kmeans(df.name = "D", clusters = 2, algorithm = "Lloyd", iter.max = 50, seed = 5, newobj = "kmeans_lloyd", datasources = conns_num)

  res <- server_object(conns_num, "kmeans.newobj")
  res_lloyd <- server_object(conns_num, "kmeans_lloyd")

  # the same clustering as the native R function with the same seed
  set.seed(123)
  expected <- stats::kmeans(Num1, 3, 10, 1, "Hartigan-Wong")$cluster
  set.seed(5)
  expected_lloyd <- stats::kmeans(Num2, 2, 50, 1, "Lloyd")$cluster

  expect_equal(res$Server1, expected, ignore_attr = TRUE)
  expect_equal(res_lloyd$Server2, expected_lloyd, ignore_attr = TRUE)
  expect_length(res$Server2, nrow(Num2))
})

test_that("ds.kmeans checks its input", {
  skip_without_server()

  expect_error(ds.kmeans(clusters = 2, datasources = conns_num), "Please provide the name of the input object!", fixed = TRUE)
  expect_error(ds.kmeans(df.name = "not_there", clusters = 2, datasources = conns_num), "The input object not_there is not defined in Server1, Server2!", fixed = TRUE)
  expect_error(ds.kmeans(df.name = "D", datasources = conns_num), "Please provide the number of clusters to be computed!", fixed = TRUE)
  expect_error(ds.kmeans(df.name = "D$Weight", clusters = 2, datasources = conns_num), "Only objects of type 'data.frame' or 'matrix' are allowed for the  k-means clustering.", fixed = TRUE)
  expect_error(ds.kmeans(df.name = "D", clusters = 2, algorithm = "other", datasources = conns_num), "The algorithm needs to be one of the following", fixed = TRUE)
})
