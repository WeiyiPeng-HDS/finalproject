# Water Exposure and Reported Outbreak Size

## Research question

How does water exposure type relate to the number of reported illnesses
per waterborne outbreak in the United States?

## Data and preparation

CDC outbreak records were used to answer this question. The analysis was
restricted to use records with primary transmission mode “Water.” The
resulting dataset contains 3106 outbreak records between 1971 and 2023,
with no missing values in year, state, illness count, or exposure
category. Records listing multiple exposure types are grouped together,
retaining one observation per outbreak record to avoid repetitive
observations.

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
  mutate(
    year = as.integer(year),
    state = na_if(trimws(state), ""),
    illnesses = as.numeric(illnesses),
    exposure = if_else(
      grepl(";", water_exposure),
      "Multiple exposure types",
      water_exposure))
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
  ) |> knitr::kable(
    col.names = c("Exposure", "Outbreaks", "Median illnesses", "Mean illnesses", "Maximum illnesses"), 
    caption = "Reported illnesses per outbreak by water exposure.")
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
water. Illness counts were strongly skewed with drinking water outbreaks
having a mean of approximately 467 illnesses and a maximum of 403000.
The figure uses a logarithmic scale to display this wide range. These
comparisons are descriptive and did not adjust for year or location.

## Statistical analysis

### Methods

Geographic regions were assigned using built-in state-to-region mapping
in R. 25 records from locations outside this mapping or involving
multiple states were excluded while they were retained in the
descriptive results. The adjusted analysis included 3081 outbreak
records. Drinking water was the reference exposure category. Models
included geographic region, and year as a continuous variable.

``` r
water = water |>
  mutate(
    region = as.character(state.region[match(state, state.name)]),
    region = if_else(state == "District of Columbia","South", region))
water_model = water |>
  filter(!is.na(region)) |>
  mutate(
    exposure = relevel(factor(exposure), ref = "Drinking water"),
    region = factor(region))
```

An initial Poisson model showed substantial overdispersion, with a
Pearson dispersion statistic of approximately 33358. Therefore a
negative binomial model was fitted, allowing the conditional variance to
exceed the conditional mean.

``` r
poisson_model = glm(
  illnesses ~ exposure + year + region,
  family = poisson(),
  data = water_model
)

dispersion = sum(
  residuals(poisson_model, type = "pearson")^2
) / df.residual(poisson_model)

nb_model = MASS::glm.nb(
  illnesses ~ exposure + year + region,
  data = water_model,
  control = glm.control(maxit = 100)
)
```

### Sensitivity analysis

To assess the influence of the largest outbreak which are potential
outliers, I refitted the negative binomial model after excluding the
record with 403000 reported illnesses. The full dataset was retained for
the main analysis.

``` r
nb_sensitivity = update(
  nb_model,
  data = water_model[-which.max(water_model$illnesses), ]
)
```

### Adjusted results

The adjusted results are shown below. Exponential exposure coefficients
represent ratios of expected reported illnesses per outbreak, comparing
each exposure category with drinking water at the same year and region.
Values below 1 indicate a lower expected outbreak illness count. 95%
Wald confidence intervals are also reported.

``` r
exposure_results = function(model, label) {
  b = coef(summary(model))
  b = b[grepl("^exposure", rownames(b)), , drop = FALSE]
  data.frame(
    analysis = label,
    exposure = sub("^exposure", "", rownames(b)),
    ratio = exp(b[, "Estimate"]),
    lower = exp(b[, "Estimate"] - 1.96 * b[, "Std. Error"]),
    upper = exp(b[, "Estimate"] + 1.96 * b[, "Std. Error"]),
    row.names = NULL)}

bind_rows(
  exposure_results(nb_model, "Main analysis"),
  exposure_results(nb_sensitivity, "Excluding outliers")
) |>
  knitr::kable(
    digits = 3,
    col.names = c(
      "Analysis", "Exposure", "Mean count ratio",
      "95% CI lower", "95% CI upper"
    ), caption = "Adjusted comparisons with drinking water.")
```

| Analysis | Exposure | Mean count ratio | 95% CI lower | 95% CI upper |
|:---|:---|---:|---:|---:|
| Main analysis | Multiple exposure types | 0.113 | 0.060 | 0.210 |
| Main analysis | Other/Environmental water | 0.197 | 0.151 | 0.255 |
| Main analysis | Recreational water – treated | 0.455 | 0.395 | 0.525 |
| Main analysis | Recreational water – untreated | 0.394 | 0.322 | 0.481 |
| Main analysis | Undetermined water | 0.128 | 0.098 | 0.166 |
| Excluding outliers | Multiple exposure types | 0.217 | 0.124 | 0.379 |
| Excluding outliers | Other/Environmental water | 0.449 | 0.357 | 0.565 |
| Excluding outliers | Recreational water – treated | 1.005 | 0.886 | 1.139 |
| Excluding outliers | Recreational water – untreated | 1.013 | 0.850 | 1.207 |
| Excluding outliers | Undetermined water | 0.221 | 0.175 | 0.279 |

Adjusted comparisons with drinking water.

In the main analysis, the adjusted mean illness-count ratio was 0.455
(95% CI: 0.395-0.525) for treated recreational water and 0.394 (95% CI:
0.322-0.481) for untreated recreational water, compared with drinking
water. After excluding the largest outbreak, these ratios changed to
1.005 (95% CI: 0.886-1.139) and 1.013 (95% CI: 0.850-1.207), with both
intervals now included 1.

After excluding the largest outbreak, neither treated nor untreated
recreational water showed a statistically significant difference in
expected reported illnesses per outbreak compared with drinking water.
The substantial changes in the estimates indicate that the main
comparisons were strongly influenced by a single outbreak. These
sensitivity results do not establish that outbreak sizes are equivalent
across exposure categories.

## Limitations

These data describe reported outbreak sizes rather than individual
illness risk and may be affected by underreporting and surveillance
differences. Models adjusted for year and region but omitted factors
such as pathogens and outbreak settings, assumed a linear year trend on
the log mean scale and independent records, and were sensitive to one
exceptionally large outbreak. Confidence intervals do not capture
uncertainty about these modeling choices, and the findings should not be
interpreted as causal.
