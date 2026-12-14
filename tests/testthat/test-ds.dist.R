test_that("ds.dist assigns the distance matrix of each study", {
  skip_without_server()

  ds.dist(df.name = "D", datasources = conns_num)
  ds.dist(df.name = "D", method = "manhattan", newobj = "dist_manhattan", datasources = conns_num)

  res <- server_object(conns_num, "dist.newobj")
  res_manhattan <- server_object(conns_num, "dist_manhattan")

  expect_equal(res$Server1, stats::dist(Num1), ignore_attr = TRUE)
  expect_equal(res$Server2, stats::dist(Num2), ignore_attr = TRUE)
  expect_s3_class(res$Server1, "dist")
  expect_equal(res_manhattan$Server2, stats::dist(Num2, method = "manhattan"), ignore_attr = TRUE)
})

test_that("ds.dist checks its input", {
  skip_without_server()

  expect_error(ds.dist(datasources = conns_num), "Please provide the name of the input object!", fixed = TRUE)
  expect_error(ds.dist(df.name = "not_there", datasources = conns_num), "The input object not_there is not defined in Server1, Server2!", fixed = TRUE)
  expect_error(ds.dist(df.name = "D$Weight", datasources = conns_num), "Only objects of type 'data frame' or 'matrix' are allowed.", fixed = TRUE)
  expect_error(ds.dist(df.name = "D", method = "other", datasources = conns_num), "Method needs to be one of the following", fixed = TRUE)
  expect_error(ds.dist(df.name = "D", datasources = "conns_num"), "The 'datasources' were expected to be a list of DSConnection-class objects", fixed = TRUE)
})
