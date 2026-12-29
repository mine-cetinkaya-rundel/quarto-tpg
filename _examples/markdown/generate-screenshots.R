library(here)
library(fs)
library(dplyr)

source(here("R", "htmlshot.R"))

source_dir <- here("_examples", "markdown")
image_dir <- here("images")


# Input list of file, ID pairs
# fmt: skip
screenshots <- tribble(
  ~file,                      ~id,
  "tables/markdown-table.qmd"          , "tbl-perf",
  "math/macros.qmd"                    , "math-macros",
)

# Padding around the element, in CSS px (top, right, bottom, left). These
# reproduce the element's CSS margins, which the original screenshots included.
# fmt: skip
overrides <- tribble(
  ~id,        ~expand,
  "tbl-perf", c(0, 0, 17, 0),
)

screenshots <- screenshots |>
  left_join(overrides, by = "id") |>
  mutate(
    expand = purrr::map(expand, \(e) e %||% 0),
    document = fs::path(source_dir, file),
    html = fs::path_ext_set(document, "html"),
    filename = fs::path(image_dir, paste0("markdown-", id), ext = "png"),
    selector = paste0("#", id)
  )

# quarto_render() rather than the quarto CLI, so the project's renv library is used
for (doc in unique(screenshots$document)) {
  quarto::quarto_render(doc, output_format = "html", quiet = TRUE)
}

# width and scale match the other chapter screenshots (see
# _examples/figures-tables/generate-screenshots.R)
for (i in seq_len(nrow(screenshots))) {
  with(
    screenshots[i, ],
    htmlshot(
      html, filename,
      selector = selector, expand = expand[[1]],
      width = 992, scale = 1
    )
  )
}
