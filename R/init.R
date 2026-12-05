#' Get the libxml2 version
#'
#' Reports the version of libxml2 that xml2 was built against. The result can
#' be compared with another version when behavior differs between libxml2 releases.
#'
#' @return A [numeric_version()] of length one.
#' @export
#' @examples
#' libxml2_version()
libxml2_version <- function() {
  as.numeric_version(.Call(libxml2_version_))
}

xml_parse_options <- function() {
  .Call(xml_parse_options_)
}

xml_save_options <- function() {
  .Call(xml_save_options_)
}

download_file_callback <- function(url){
  tmp <- tempfile()
  on.exit(unlink(tmp))
  utils::download.file(url, tmp, quiet = TRUE)
  readBin(tmp, raw(), file.info(tmp)$size)
}
