# Water Exposure and Reported Outbreak Size

## Research question

How does water exposure type relate to the number of reported illnesses
per waterborne outbreak in the United States?

## Data and preparation

CDC outbreak records supplied with the finalproject package were used to
answer this question. The package documentation identifies the source as
the [CDC National Outbreak Reporting System
(NORS)](https://data.cdc.gov/d/5xkq-dg7x). This analysis uses the
supplied data snapshot. I restricted the analysis to records with
primary transmission mode “Water.” The resulting dataset contains 3,106
outbreak records between 1971 and 2023, with no missing values in year,
state, illness count, or exposure category. Records listing multiple
exposure types are grouped together, retaining one observation per
outbreak record to avoid counting an outbreak more than once.

``` r
library(dplyr)
```

    Attaching package: 'dplyr'

    The following objects are masked from 'package:stats':

        filter, lag

    The following objects are masked from 'package:base':

        intersect, setdiff, setequal, union

``` r
library(ggplot2)
load("../data/waterborne.rda")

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
```

## Descriptive results

``` r
water |>
  group_by(exposure) |>
  summarise(
    outbreaks = n(),
    median_illnesses = median(illnesses),
    mean_illnesses = round(mean(illnesses), 1),
    max_illnesses = max(illnesses),
    .groups = "drop"
  ) |>
  knitr::kable(
    col.names = c("Exposure", "Outbreaks", "Median illnesses",
                  "Mean illnesses", "Maximum illnesses"),
    caption = "Reported illnesses per outbreak by water exposure."
  )
```

| Exposure | Outbreaks | Median illnesses | Mean illnesses | Maximum illnesses |
|:---|---:|---:|---:|---:|
| Drinking water | 1256 | 14 | 467.2 | 403000 |
| Multiple exposure types | 32 | 2 | 3.9 | 19 |
| Other/Environmental water | 180 | 7 | 17.0 | 121 |
| Recreational water – treated | 1085 | 8 | 44.5 | 5697 |
| Recreational water – untreated | 361 | 10 | 40.9 | 1341 |
| Undetermined water | 192 | 3 | 8.0 | 182 |

Reported illnesses per outbreak by water exposure.

``` r
ggplot(water, aes(
  x = illnesses,
  y = reorder(exposure, illnesses, FUN = median)
)) + geom_boxplot() + scale_x_log10() + labs(
    title = "Reported outbreak size by water exposure",
    x = "Illnesses per outbreak (log scale)",
    y = NULL
  ) + theme_minimal()
```

![](waterborne_analysis_files/figure-html/unnamed-chunk-3-1.png)

Drinking water outbreaks had a median of 14 reported illnesses, compared
with 10 for untreated recreational water and 8 for treated recreational
water. Illness counts were strongly skewed: drinking water outbreaks had
a mean of approximately 467 illnesses and a maximum of 403,000. The
figure uses a logarithmic scale to display this wide range. These
comparisons are descriptive and do not adjust for year or location.

## Statistical analysis

To be completed.

## Limitations

These data describe reported outbreaks and cannot estimate an
individual’s risk of illness. Differences between exposure categories
may also reflect reporting practices, time period, location, and
pathogens.
