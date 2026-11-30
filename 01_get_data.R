# 01_get_data.R — read the Global CMT catalogue (1976-2020) into a tidy table
library(tidyverse)

ndk_file <- "data/jan76_dec20.ndk"

# ---- Step 3: get the raw file ----
# The GCMT server's certificate isn't trusted by R on some Macs, so if this
# download fails, open the URL in Chrome, press Cmd+S, and save the file as
# data/jan76_dec20.ndk. The script skips the download once the file exists.
if (!file.exists(ndk_file)) {
  options(timeout = 300)
  url <- "https://www.ldeo.columbia.edu/~gcmt/projects/CMT/catalog/jan76_dec20.ndk"
  download.file(url, ndk_file)
}

lines <- read_lines(ndk_file)
lines <- lines[lines != ""]          # drop any blank lines
print(length(lines) / 5)             # number of earthquakes (5 lines each)

# ---- Step 4: turn lines into a table ----
l1 <- lines[seq(1, length(lines), by = 5)]   # hypocenter line
l4 <- lines[seq(4, length(lines), by = 5)]   # exponent + moment tensor
l5 <- lines[seq(5, length(lines), by = 5)]   # scalar moment + fault planes

planes <- str_split_fixed(str_squish(substr(l5, 58, 80)), " ", 6)

quakes <- tibble(
  date     = ymd(substr(l1, 6, 15)),
  lat      = as.numeric(substr(l1, 28, 33)),
  lon      = as.numeric(substr(l1, 35, 41)),
  depth    = as.numeric(substr(l1, 43, 47)),
  region   = str_trim(substr(l1, 57, 80)),
  exponent = as.numeric(substr(l4, 1, 2)),
  m0       = as.numeric(substr(l5, 50, 56)) * 10^exponent,   # dyne-cm
  strike   = as.numeric(planes[, 1]),
  dip      = as.numeric(planes[, 2]),
  rake     = as.numeric(planes[, 3])
) |>
  mutate(
    mw    = (2/3) * (log10(m0) - 16.1),                       # moment magnitude
    year  = year(date),
    fault = case_when(
      rake >   45 & rake <  135 ~ "thrust",
      rake < -45  & rake > -135 ~ "normal",
      TRUE                      ~ "strike-slip"
    )
  )

write_csv(quakes, "data/quakes.csv")

# ---- Step 5: sanity checks ----
print(summary(quakes$mw))      # expect mostly ~5 to 9
print(summary(quakes$depth))   # expect 0 to ~700 km
print(count(quakes, fault))
