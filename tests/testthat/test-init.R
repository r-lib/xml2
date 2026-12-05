test_that("libxml2 version is exported as a numeric version", {
  version <- xml2::libxml2_version()
  expect_s3_class(version, "numeric_version")
  expect_length(version, 1)
})
