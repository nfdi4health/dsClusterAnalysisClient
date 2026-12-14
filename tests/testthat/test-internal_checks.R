test_that("internal_isDefined names the studies an object is missing in", {
  skip_without_server()

  DSI::datashield.assign.expr(conns_num["Server1"], "only_first", quote(c(1, 2, 3)))
  on.exit(DSI::datashield.rm(conns_num["Server1"], "only_first"))

  expect_true(all(unlist(internal_isDefined(conns_num, "D"))))
  expect_error(internal_isDefined(conns_num, "only_first"), "The input object only_first is not defined in Server2!", fixed = TRUE)
  expect_error(internal_isDefined(conns_num, c("D", "E")), "The name of the input object must be a single character string.", fixed = TRUE)
})

test_that("internal_checkClass returns the class and stops when the studies differ", {
  skip_without_server()

  DSI::datashield.assign.expr(conns_num["Server1"], "differs", quote(c(1, 2, 3)))
  DSI::datashield.assign.expr(conns_num["Server2"], "differs", quote(c("a", "b")))
  on.exit(DSI::datashield.rm(conns_num, "differs"))

  expect_equal(internal_checkClass(conns_num, "D"), "data.frame")
  expect_equal(internal_checkClass(conns_num, "D$Weight"), "numeric")
  expect_error(internal_checkClass(conns_num, "differs"), "The input object differs is not of the same class in all studies!", fixed = TRUE)
})

test_that("internal_isDefined looks for a column inside its data frame", {
  skip_without_server()

  expect_true(all(unlist(internal_isDefined(conns_num, "D$Weight"))))
  expect_error(internal_isDefined(conns_num, "D$not_a_column"), "The input object D$not_a_column is not defined in Server1, Server2!", fixed = TRUE)
  expect_error(internal_isDefined(conns_num, "not_there$Weight"))
})
