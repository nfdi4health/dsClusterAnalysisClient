test_that("ds.nbclust returns the indices for the number of clusters per study", {
  skip_without_server()

  res <- ds.nbclust(df.name = "D", distance = "euclidean", min.nc = 2, max.nc = 5, method = "ward.D2", index = "silhouette", datasources = conns_num)

  set.seed(123)
  expected <- NbClust::NbClust(data = Num1, distance = "euclidean", min.nc = 2, max.nc = 5, method = "ward.D2", index = "silhouette")

  expect_named(res, c("Server1", "Server2"))
  expect_equal(res$Server1$All.index, expected$All.index)
  expect_equal(res$Server1$Best.nc, expected$Best.nc)

  # the cluster number of every individual does not leave the servers
  expect_length(expected$Best.partition, nrow(Num1))
  expect_named(res$Server1, c("All.index", "Best.nc"))
  expect_named(res$Server2, c("All.index", "Best.nc"))
})

test_that("ds.nbclust takes a dissimilarity structure by its name", {
  skip_without_server()

  ds.dist(df.name = "D", newobj = "diss", datasources = conns_num)

  with_diss <- ds.nbclust(df.name = "D", diss = "diss", distance = NULL, min.nc = 2, max.nc = 5, method = "ward.D2", index = "silhouette", datasources = conns_num)
  with_distance <- ds.nbclust(df.name = "D", distance = "euclidean", min.nc = 2, max.nc = 5, method = "ward.D2", index = "silhouette", datasources = conns_num)

  expect_equal(with_diss$Server2$Best.nc, with_distance$Server2$Best.nc)
  expect_equal(with_diss$Server2$All.index, with_distance$Server2$All.index)
})

test_that("ds.nbclust checks its input", {
  skip_without_server()

  expect_error(ds.nbclust(method = "ward.D2", datasources = conns_num), "Please provide the name of the input object!", fixed = TRUE)
  expect_error(ds.nbclust(df.name = "not_there", method = "ward.D2", datasources = conns_num), "The input object not_there is not defined in Server1, Server2!", fixed = TRUE)
  expect_error(ds.nbclust(df.name = "D", datasources = conns_num), "Please provide a method for the calculation!", fixed = TRUE)
  expect_error(ds.nbclust(df.name = "D", diss = "diss", method = "ward.D2", datasources = conns_num), "Both, diss and distance are not NULL! Only one argument needs to be given.", fixed = TRUE)
  expect_error(ds.nbclust(df.name = "D", distance = NULL, method = "ward.D2", datasources = conns_num), "Both, diss and distance are NULL! One argument needs to be given.", fixed = TRUE)
  expect_error(ds.nbclust(df.name = "D", diss = "D", distance = NULL, method = "ward.D2", datasources = conns_num), "The 'diss' argument is not of type 'dist'.", fixed = TRUE)
})
