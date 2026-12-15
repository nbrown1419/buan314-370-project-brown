# data_input.R
# Helper sourced by scripts 01, 02, 03 and 05 (not run on its own). It decides
# which copy of the food inspection data those scripts read:
#
#   1. data/raw/Food_Inspections.csv, the 2 December 2026 file, when it is on this
#      computer. It is kept off GitHub because its InspectorComments column holds
#      staff names and contact details.
#   2. Otherwise data/processed/Food_Inspections_no_comments.csv.gz, the shareable
#      copy that scripts/01_download_data.R makes from that file: the same rows, in
#      the same order, with every column except InspectorComments. It is on GitHub,
#      so a fresh copy of the repository reproduces the results by itself.
#
# The shareable copy's record (data/processed/Food_Inspections_no_comments_record.csv)
# holds the checksum of the file it was made from and the count of InspectorComments
# values in it, measured when the copy was made, because the copy cannot show them.

raw_data_path    <- file.path("data", "raw", "Food_Inspections.csv")
shared_data_path <- file.path("data", "processed", "Food_Inspections_no_comments.csv.gz")
shared_record    <- file.path("data", "processed", "Food_Inspections_no_comments_record.csv")

read_shared_record <- function() {
  if (!file.exists(shared_record)) return(NULL)
  r <- utils::read.csv(shared_record, stringsAsFactors = FALSE, colClasses = "character")
  stats::setNames(as.list(r$value), r$item)
}

# Returns list(path, label, shared, record). Stops if neither copy is usable.
data_input <- function() {
  if (file.exists(raw_data_path)) {
    return(list(path = raw_data_path, label = "data/raw/Food_Inspections.csv",
                shared = FALSE, record = read_shared_record()))
  }
  rec <- read_shared_record()
  if (!file.exists(shared_data_path) || is.null(rec)) {
    stop("Neither data/raw/Food_Inspections.csv nor the shareable copy ",
         "(data/processed/Food_Inspections_no_comments.csv.gz and its record) is here.", call. = FALSE)
  }
  actual <- digest::digest(file = shared_data_path, algo = "sha256")
  if (!identical(actual, rec$shared_sha256)) {
    stop("The shareable copy's checksum (", actual, ") does not match its record (",
         rec$shared_sha256, "). The file is not the one made from the 2 December 2026 data.", call. = FALSE)
  }
  list(path = shared_data_path, label = "data/processed/Food_Inspections_no_comments.csv.gz",
       shared = TRUE, record = rec)
}
