library(dplyr)
library(ggplot2)
load("data/waterborne.rda")

water = bind_rows(waterborne) |>
  filter(primary_mode == "Water") |>
  transmute(
    year = as.integer(year),
    state = na_if(trimws(state), ""),
    illnesses = as.numeric(illnesses),
    exposure = if_else(
      grepl(";", water_exposure),
      "Multiple exposure types",
      water_exposure
    )
  )

colSums(is.na(water))
range(water$year)

water |>
  group_by(exposure) |>
  summarise(
    outbreaks = n(),
    median_illnesses = median(illnesses),
    mean_illnesses = round(mean(illnesses), 1),
    max_illnesses = max(illnesses),
    .groups = "drop"
  ) |>
  print(width = Inf)

ggplot(water, aes(
  x = illnesses,
  y = reorder(exposure, illnesses, FUN = median)
)) + geom_boxplot() + scale_x_log10() + labs(
    title = "Reported outbreak size by water exposure",
    x = "Illnesses per outbreak (log scale)",
    y = NULL
  ) + theme_minimal()

)
