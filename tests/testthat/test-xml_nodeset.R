test_that("methods work on empty nodesets", {
  x <- read_xml("<a><b/></a>")
  empty <- xml_find_all(x, "//c")

  expect_error(empty[[1]], "subscript out of bounds")
  expect_identical(empty[1], empty)
  test <- empty

  xml_attr(test, "test") <- 1
  expect_identical(test, empty)

  xml_attrs(test) <- c("test" = 1)
  expect_identical(test, empty)

  xml_name(test) <- "test"
  expect_identical(test, empty)

  xml_text(test) <- "test"
  expect_identical(test, empty)

  expect_identical(as.character(empty), character(0))
  expect_identical(as_list(empty), list())
  expect_identical(nodeset_apply(empty, identical), empty)
  expect_output(print(empty), "\\{xml_nodeset \\(0\\)\\}")
  expect_silent(tree_structure(empty))

  xml_add_child(test, "test")
  expect_identical(test, empty)

  xml_add_sibling(test, "test")
  expect_identical(test, empty)

  expect_identical(xml_attr(empty, "test"), character())
  expect_identical(xml_attrs(empty), list())
  expect_identical(xml_double(empty), numeric())
  expect_identical(xml_find_all(empty), empty)
  expect_identical(xml_find_chr(empty), character())
  expect_identical(xml_find_first(empty), empty)
  expect_identical(xml_find_lgl(empty), logical())
  expect_identical(xml_find_num(empty), numeric())
  expect_identical(xml_integer(empty), integer())
  expect_identical(xml_length(empty), 0L)
  expect_identical(xml_name(empty), character())
  expect_identical(xml_ns(empty), character())
  expect_identical(xml_parent(empty), empty)
  expect_identical(xml_path(empty), character())

  xml_remove(test)
  expect_identical(test, empty)

  xml_replace(test)
  expect_identical(test, empty)

  xml_set_attr(test, "test", 1)
  expect_identical(test, empty)

  xml_set_attrs(test, c("test" = 1))
  expect_identical(test, empty)

  xml_set_name(test, "test")
  expect_identical(test, empty)

  xml_set_text(test, "test")
  expect_identical(test, empty)

  expect_identical(xml_siblings(empty), empty)
  expect_silent(xml_structure(empty))

  expect_identical(xml_text(empty), character())
  expect_identical(xml_url(empty), character())
})

test_that("empty and single-node xml_nodeset operations preserve names and deduplication", {
  x <- read_xml("<root><a/><b/></root>")
  empty <- xml_find_all(x, "//missing")
  ns1 <- xml_find_all(x, "//a")
  names(ns1) <- "a"

  expect_identical(names(ns1[TRUE]), "a")
  expect_identical(names(ns1[FALSE]), character())
  expect_identical(length(ns1[FALSE]), 0L)

  named_empty <- ns1[FALSE]
  expect_identical(xml_find_all(named_empty, "//a"), empty)
  expect_identical(xml_find_first(named_empty, "//a"), empty)
  expect_identical(xml_parent(named_empty), empty)
  expect_identical(xml_children(named_empty), empty)
  expect_identical(xml_children(ns1), empty)
  expect_identical(xml_children(xml_new_document()), empty)

  # Deduplication still applies when 2+ nodes are combined
  expect_length(xml_parent(xml_children(x)), 1L)
})

test_that("print method is correct", {
  skip_if(getOption("width") < 20L, "Screen too narrow")

  x <- read_html(test_path("lego.html.bz2"))
  body <- xml_find_first(x, "//body")
  divs <- xml_find_all(body, ".//div")[1:10]
  expect_snapshot(print(divs))

  # double-substring() logic
  s <- c(
    "123456789\\", # always too wide, '\' never encoded
    "12345", # always fits
    "12\\45" # doesn't fit when '\' is encoded
  )
  # embed as text on nodes <a>,<b>,<c>
  s <- sprintf("<%1$s>%2$s</%1$s>", letters[1:3], s)
  x <- read_xml(sprintf("<doc>%s</doc>", paste(s, collapse = "")))
  expect_snapshot({
    print(x, width = 13L)
    print(x, width = 14L)
  })
})

test_that("concatenated nodesets still support XML operations", {
  doc <- read_xml("<root><ship><name>Alice</name></ship><bill><name>Robert</name></bill></root>")
  shipping <- xml_find_all(doc, ".//ship")
  billing <- xml_find_all(doc, ".//bill")
  empty <- xml_find_all(doc, ".//none")

  both <- c(shipping, billing)
  expect_s3_class(both, "xml_nodeset")
  expect_identical(xml_text(xml_find_all(both, "name")), c("Alice", "Robert"))
  overseas <- xml_children(read_xml("<root><bill><name>Eve</name></bill></root>"))
  expect_identical(xml_text(xml_find_all(c(shipping, overseas), "name")), c("Alice", "Eve"))
  expect_identical(c(empty, shipping, NULL), shipping)
  expect_identical(c(empty, empty), empty)
  expect_identical(unclass(c(shipping, shipping)), rep(unclass(shipping), 2L))
  expect_identical(names(c(ship = shipping, bill = billing)), c("ship", "bill"))
  expect_null(names(c(ship = shipping, bill = billing, use.names = FALSE)))
})

test_that("recursive and mixed concatenation keeps base behavior", {
  doc <- read_xml("<root><node>one</node></root>")
  nodes <- xml_children(doc)

  expect_identical(c(nodes, list(1L)), c(unclass(nodes), list(1L)))
  expect_identical(c(NULL, nodes), c(NULL, unclass(nodes)))
  expect_identical(c(nodes, recursive = TRUE), c(unclass(nodes), recursive = TRUE))
})
