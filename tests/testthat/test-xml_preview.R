legacy_node_preview <- function(x, width, max_n = 20L) {
  n <- min(length(x), max_n)
  preview <- x[seq_len(n)]
  labels <- format(paste0("[", seq_len(n), "]"), justify = "right")
  contents <- vapply(preview, as.character, character(1L))
  lines <- encode_with_width(paste(labels, contents), width)
  if (length(x) > max_n) c(lines, "...") else lines
}

test_that("previews preserve console text and UTF-8 boundaries", {
  sample <- paste0(
    "<root xmlns:x='urn:example'><short>yes &amp; no</short>",
    "<x:entry care='true'>", strrep("x", 34), strrep("\U0001F642\u6F22\u00E9", 600),
    "<x:nested>text</x:nested></x:entry></root>"
  )
  doc <- read_xml(sample)
  nodes <- xml_children(doc)
  for (width in c(0:18, 24, 36, 51, 80, 10001)) {
    expected <- c("{xml_document}", format(doc), legacy_node_preview(nodes, width))
    expect_identical(
      capture.output(print(doc, width = width)),
      capture.output(cat(expected, sep = "\n"))
    )
  }
  expect_identical(
    capture.output(print(nodes, width = 55, max_n = 1L)),
    capture.output(cat(c("{xml_nodeset (2)}", legacy_node_preview(nodes, 55, max_n = 1L)), sep = "\n"))
  )
})

test_that("previews keep missing nodes and HTML formatting", {
  html <- read_html("<!doctype html><html><head><title>Example</title></head><body><p>One</p></body></html>")
  nodes <- xml_children(html)
  expect_identical(
    capture.output(print(html, width = 20)),
    capture.output(cat(c("{html_document}", format(html), legacy_node_preview(nodes, 20)), sep = "\n"))
  )

  missing <- xml_nodeset(list(xml_missing()))
  expect_identical(capture.output(show_nodes(missing)), legacy_node_preview(missing, getOption("width")))
})

test_that("preview truncates at a complete UTF-8 character", {
  prefix <- paste0("<entry>", strrep("a", 31L))
  node <- read_xml(paste0(prefix, strrep("\U0001F642", 1024L), "</entry>"))
  preview <- .Call(node_write_preview, node$node, 40L)

  expect_identical(preview, prefix)
  expect_true(validUTF8(preview))
})

test_that("native preview requires an in-range integer byte limit", {
  node <- read_xml("<entry/>")

  expect_identical(.Call(node_write_preview, node$node, 0L), "")
  expect_error(.Call(node_write_preview, node$node, integer()), "single integer")
  expect_error(.Call(node_write_preview, node$node, NA_integer_), "between 0 and")
  expect_error(.Call(node_write_preview, node$node, 40005L), "between 0 and")
})
