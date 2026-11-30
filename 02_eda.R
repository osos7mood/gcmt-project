# 02_eda.R — exploratory plots for the midpoint presentation
# Run 01_get_data.R first (it creates data/quakes.csv).
# One-time setup: install.packages("maps")
library(tidyverse)

quakes <- read_csv("data/quakes.csv")

# Depth classes geologists use: shallow < 70 km, intermediate 70-300, deep > 300
quakes <- quakes |>
  mutate(depth_class = cut(depth, breaks = c(-Inf, 70, 300, Inf),
                           labels = c("Shallow (<70 km)",
                                      "Intermediate (70-300 km)",
                                      "Deep (>300 km)")))

# ---- Plot 1: WHERE are the earthquakes, and how deep? ----
p1 <- ggplot(quakes, aes(lon, lat, colour = depth)) +
  borders("world", colour = "grey70", fill = "grey95") +
  geom_point(size = 0.3, alpha = 0.5) +
  scale_colour_viridis_c(option = "plasma", direction = -1, name = "Depth (km)") +
  coord_quickmap() +
  labs(title = "Global CMT earthquakes, 1976-2020",
       subtitle = paste(format(nrow(quakes), big.mark = ","), "events"),
       x = NULL, y = NULL) +
  theme_minimal()
print(p1)
ggsave("fig_map.png", p1, width = 10, height = 5.5, dpi = 200)

# ---- Plot 2: does DEPTH relate to MAGNITUDE? ----
p2 <- ggplot(quakes, aes(depth, mw)) +
  geom_point(alpha = 0.08, size = 0.5) +
  geom_smooth(colour = "red") +
  labs(title = "Magnitude vs depth",
       x = "Depth (km)", y = "Moment magnitude (Mw)") +
  theme_minimal()
print(p2)
ggsave("fig_depth_mw.png", p2, width = 7, height = 4.5, dpi = 200)

# ---- Plot 3: do FAULT TYPES differ by depth? ----
p3 <- ggplot(quakes, aes(depth_class, fill = fault)) +
  geom_bar(position = "fill") +
  scale_y_continuous(labels = scales::percent) +
  labs(title = "Fault type by depth class",
       x = NULL, y = "Share of earthquakes", fill = "Fault type") +
  theme_minimal()
print(p3)
ggsave("fig_fault_depth.png", p3, width = 7, height = 4.5, dpi = 200)

# ---- Quick numbers to quote on slides ----
print(count(quakes, depth_class))
print(quakes |> group_by(depth_class) |>
        summarise(n = n(), mean_mw = mean(mw), median_mw = median(mw)))
