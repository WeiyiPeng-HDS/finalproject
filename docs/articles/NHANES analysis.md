# Nhanes Analysis

## Research question

How are BMI, age, and physical activity associated with systolic blood
pressure among adults, and does the BMI association differ by age or
physical activity?

## Data and preparation

This analysis uses the NHANES dataset from the NHANES. The analysis was
restricted to adults aged 20 or older with recorded systolic blood
pressure. After excluding 54 records with missing BMI or diabetes
information, 6,917 complete records were left for analysis. The outcome
was average systolic blood pressure, measured in mm Hg. The main
explanatory variables chosen for this study were age, BMI, and reported
participation in moderate or vigorous recreational physical activity.
Gender, race/ethnicity, diabetes, and survey cycle were included as
adjustment variables.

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
data("NHANES", package = "NHANES")
nhanes = NHANES |>
  filter(Age >= 20, !is.na(BPSysAve)) |>
  select(
    ID, SurveyYr, Age, BPSysAve, BMI,
    PhysActive, Gender, Race1, Diabetes
  )
nhanes_model = nhanes |>
  filter(!is.na(BMI), !is.na(Diabetes)) |>
  mutate(PhysActive = relevel(factor(PhysActive), ref = "No"))
```

## Descriptive results

``` r
nhanes_model |>
  group_by(PhysActive) |>
  summarise(
    n = n(),
    mean_age = mean(Age),
    mean_BMI = mean(BMI),
    mean_SBP = mean(BPSysAve),
    sd_SBP = sd(BPSysAve),
    .groups = "drop"
  ) |>
  knitr::kable(
    digits = 1,
    col.names = c(
      "Physically active", "Records", "Mean age",
      "Mean BMI", "Mean SBP", "SD of SBP"
    ), caption = "Characteristics by reported physical activity.")
```

| Physically active | Records | Mean age | Mean BMI | Mean SBP | SD of SBP |
|:------------------|--------:|---------:|---------:|---------:|----------:|
| No                |    3258 |     50.3 |     29.8 |    122.6 |      18.3 |
| Yes               |    3659 |     44.3 |     27.9 |    119.5 |      15.9 |

Characteristics by reported physical activity.

Before fitting the regression models, the characteristics of the study
sample and the relationships were examined among systolic blood
pressure, BMI, age, and physical activity. These provided context for
the adjusted comparisons and helped assess whether simple linear
relationships adequately represented the observed patterns. The analysis
included 3659 physically active and 3258 inactive records. Compared with
the inactive group, the active group was younger on average (44.3 versus
50.3 years) and had a lower mean BMI (27.9 versus 29.8). Mean systolic
blood pressure was lower in the active group (119.5 versus 122.6 mm Hg).
Because age and BMI also differed between groups, the lower average
blood pressure cannot be attributed to physical activity alone.

``` r
ggplot(nhanes_model, aes(
  x = BMI, y = BPSysAve, color = PhysActive
)) + geom_point(alpha = 0.15) +
  geom_smooth(method = "loess", se = FALSE) +
  labs(
    x = "BMI",
    y = "Systolic blood pressure (mm Hg)",
    color = "Physically active"
  ) + theme_minimal()
```

    `geom_smooth()` using formula = 'y ~ x'

![](NHANES-analysis_files/figure-html/unnamed-chunk-3-1.png)

To examine how systolic blood pressure varied across BMI values, the
observations and fitted smooth curves were plotted separately by
physical activity status, allowing assessment of whether the BMI
relationship appeared approximately linear and whether its pattern
differed between active and inactive groups, informing the consideration
of curved terms and a BMI-activity interaction. Most observations were
concentrated at BMI values between approximately 20 and 40, with
substantial variation in blood pressure at similar BMI values. The
smooth curves generally increased at lower BMI values, but the
relationship was not consistently linear across the full range. At
higher BMI values, the inactive group curve flattened, while the active
group curve continued to rise. However, observations at very high BMI
were sparse, making the curves in that range less reliable. The
considerable overlap between groups and the changing separation of their
curves suggest that any activity comparison should account for BMI and
potentially allow an interaction.

``` r
ggplot(nhanes_model, aes(
  x = Age, y = BPSysAve, color = PhysActive
)) + geom_point(alpha = 0.15) +
  geom_smooth(method = "loess", se = FALSE) +
  labs(
    x = "Age (years)",
    y = "Systolic blood pressure (mm Hg)",
    color = "Physically active"
  ) + theme_minimal()
```

    `geom_smooth()` using formula = 'y ~ x'

![](NHANES-analysis_files/figure-html/unnamed-chunk-4-1.png)

Because the activity groups differed in mean age, the relationship
between age and systolic blood pressure was examined within each group.
Blood pressure generally increased with age, with the smooth curves
becoming steeper at older ages. The activity-group curves were close
together across much of the age range. These patterns support
considering a nonlinear age term, although the plotted comparisons do
not adjust for other characteristics.

## Statistical analysis

### Methods

An initial multiple linear regression included age, BMI, physical
activity, gender, race/ethnicity, diabetes, and survey cycle. Quadratic
age and BMI terms were then added to allow curvature, followed by the
age-BMI and BMI-physical activity interactions specified in the
proposal. Nested models were compared using exploratory ANOVA F-tests.

``` r
model_initial = lm(
  BPSysAve ~ Age + BMI + PhysActive +
    Gender + Race1 + Diabetes + SurveyYr, data = nhanes_model
)
model_curved = lm(
  BPSysAve ~ Age + I(Age^2) + BMI + I(BMI^2) +
    PhysActive + Gender + Race1 + Diabetes + SurveyYr, data = nhanes_model
)
anova(model_initial, model_curved)
```

    Analysis of Variance Table

    Model 1: BPSysAve ~ Age + BMI + PhysActive + Gender + Race1 + Diabetes +
        SurveyYr
    Model 2: BPSysAve ~ Age + I(Age^2) + BMI + I(BMI^2) + PhysActive + Gender +
        Race1 + Diabetes + SurveyYr
      Res.Df     RSS Df Sum of Sq      F    Pr(>F)
    1   6906 1608872
    2   6904 1591123  2     17749 38.507 < 2.2e-16 ***
    ---
    Signif. codes:  0 '***' 0.001 '**' 0.01 '*' 0.05 '.' 0.1 ' ' 1

``` r
model_interaction = update(
  model_curved, . ~ . + Age:BMI + BMI:PhysActive
)
anova(model_curved, model_interaction)
```

    Analysis of Variance Table

    Model 1: BPSysAve ~ Age + I(Age^2) + BMI + I(BMI^2) + PhysActive + Gender +
        Race1 + Diabetes + SurveyYr
    Model 2: BPSysAve ~ Age + I(Age^2) + BMI + I(BMI^2) + PhysActive + Gender +
        Race1 + Diabetes + SurveyYr + Age:BMI + BMI:PhysActive
      Res.Df     RSS Df Sum of Sq      F    Pr(>F)
    1   6904 1591123
    2   6902 1577320  2     13803 30.199 8.745e-14 ***
    ---
    Signif. codes:  0 '***' 0.001 '**' 0.01 '*' 0.05 '.' 0.1 ' ' 1

``` r
drop1(
  model_interaction,
  scope = c("Age:BMI", "BMI:PhysActive"),
  test = "F"
)
```

    Single term deletions

    Model:
    BPSysAve ~ Age + I(Age^2) + BMI + I(BMI^2) + PhysActive + Gender +
        Race1 + Diabetes + SurveyYr + Age:BMI + BMI:PhysActive
                   Df Sum of Sq     RSS   AIC F value    Pr(>F)
    <none>                      1577320 37586
    Age:BMI         1    9550.7 1586870 37626 41.7918 1.085e-10 ***
    BMI:PhysActive  1    2145.9 1579466 37593  9.3901   0.00219 **
    ---
    Signif. codes:  0 '***' 0.001 '**' 0.01 '*' 0.05 '.' 0.1 ' ' 1

The quadratic terms jointly improved fit in the exploratory comparison
(F = 38.507, p \< 0.05). The interactions also jointly improved fit (F =
30.20, p \< 0.05). For interpretation, age was centered at 50 years and
BMI at 30. Centering changes the interpretation of coefficients but does
not change the fitted predictions.

``` r
nhanes_model = nhanes_model |>
  mutate(
    Age_c = Age - 50,
    BMI_c = BMI - 30
  )

model_final = lm(
  BPSysAve ~ Age_c + I(Age_c^2) +
    BMI_c + I(BMI_c^2) + PhysActive +
    Gender + Race1 + Diabetes + SurveyYr +
    Age_c:BMI_c + BMI_c:PhysActive, data = nhanes_model
)
```

``` r
plot(model_initial, which = 1)
```

![](NHANES-analysis_files/figure-html/unnamed-chunk-7-1.png)

``` r
plot(model_initial, which = 2)
```

![](NHANES-analysis_files/figure-html/unnamed-chunk-7-2.png)

Residual plots from the initial model showed increasing residual
variance and a heavy upper tail. Therefore conventional F-tests and
confidence intervals need to be interpreted with caution.

### Sensitivity analysis

Cook’s distance was also used to identify the most influential record.
The final model was refitted after excluding that single record. The
complete dataset was retained for the main analysis.

``` r
influential = which.max(cooks.distance(model_final))
model_sensitivity = update(
  model_final,
  data = nhanes_model[-influential, ]
)
key_terms = c(
  "PhysActiveYes",
  "Age_c:BMI_c",
  "BMI_c:PhysActiveYes"
)
data.frame(
  term = key_terms,
  full_data = unname(coef(model_final)[key_terms]),
  without_most_influential = unname(
    coef(model_sensitivity)[key_terms]
  )) |>
  knitr::kable(
    digits = 3,
    col.names = c(
      "Term", "Main analysis",
      "Without most influential record"
    ),
    caption = "Sensitivity of key coefficients to one influential record."
  )
```

| Term                | Main analysis | Without most influential record |
|:--------------------|--------------:|--------------------------------:|
| PhysActiveYes       |         0.102 |                           0.119 |
| Age_c:BMI_c         |        -0.011 |                          -0.011 |
| BMI_c:PhysActiveYes |         0.178 |                           0.185 |

Sensitivity of key coefficients to one influential record.

Removing this record produced little change in the key coefficients. The
activity coefficient at BMI 30 changed from 0.102 to 0.119 mm Hg, the
age-BMI coefficient remained approximately -0.011, and the BMI-activity
coefficient changed from 0.178 to 0.185.

### Adjusted results

The final model explained approximately 22.1% of the variation in
systolic blood pressure. The coefficient estimates and conventional 95%
confidence intervals are shown below. Coefficients involving
interactions must be interpreted together rather than as overall
effects.

``` r
coefficient_table = cbind(
  Estimate = coef(model_final),
  confint(model_final)
)

knitr::kable(
  coefficient_table,
  digits = 3,
  col.names = c("Estimate", "95% CI lower", "95% CI upper"),
  caption = "Final model coefficients."
)
```

|                     | Estimate | 95% CI lower | 95% CI upper |
|:--------------------|---------:|-------------:|-------------:|
| (Intercept)         |  121.129 |      119.803 |      122.455 |
| Age_c               |    0.401 |        0.377 |        0.426 |
| I(Age_c^2)          |    0.006 |        0.004 |        0.007 |
| BMI_c               |    0.137 |        0.054 |        0.220 |
| I(BMI_c^2)          |    0.000 |       -0.005 |        0.004 |
| PhysActiveYes       |    0.102 |       -0.655 |        0.860 |
| Gendermale          |    4.527 |        3.805 |        5.249 |
| Race1Hispanic       |   -3.538 |       -5.380 |       -1.696 |
| Race1Mexican        |   -3.491 |       -5.139 |       -1.844 |
| Race1White          |   -3.481 |       -4.656 |       -2.307 |
| Race1Other          |   -4.416 |       -6.124 |       -2.708 |
| DiabetesYes         |    1.337 |        0.079 |        2.595 |
| SurveyYr2011_12     |    1.142 |        0.428 |        1.856 |
| Age_c:BMI_c         |   -0.011 |       -0.014 |       -0.008 |
| BMI_c:PhysActiveYes |    0.178 |        0.064 |        0.292 |

Final model coefficients.

The negative age-BMI interaction indicated that the modeled BMI slope
decreased with age. The positive BMI-physical activity interaction
indicated that the adjusted difference between active and inactive
increased with BMI. To illustrate the activity interaction, adjusted
activity differences were calculated at BMI 25, 30, and 35. Positive
values indicate higher expected systolic blood pressure among active
participants, holding the other predictors constant.

``` r
bmi_values = c(25, 30, 35)

L = matrix(
  0,
  nrow = length(bmi_values),
  ncol = length(coef(model_final)),
  dimnames = list(NULL, names(coef(model_final)))
)

L[, "PhysActiveYes"] = 1
L[, "BMI_c:PhysActiveYes"] = bmi_values - 30

difference = drop(L %*% coef(model_final))
se = sqrt(diag(L %*% vcov(model_final) %*% t(L)))
critical = qt(0.975, df.residual(model_final))

data.frame(
  BMI = bmi_values,
  difference_mmHg = difference,
  lower_95 = difference - critical * se,
  upper_95 = difference + critical * se
) |>
  knitr::kable(
    digits = 2,
    col.names = c(
      "BMI", "Active minus inactive (mm Hg)",
      "95% CI lower", "95% CI upper"
    ),
    caption = "Adjusted physical activity differences at selected BMI values."
  )
```

| BMI | Active minus inactive (mm Hg) | 95% CI lower | 95% CI upper |
|----:|------------------------------:|-------------:|-------------:|
|  25 |                         -0.79 |        -1.64 |         0.06 |
|  30 |                          0.10 |        -0.66 |         0.86 |
|  35 |                          0.99 |        -0.04 |         2.03 |

Adjusted physical activity differences at selected BMI values.

The adjusted active-minus-inactive blood pressure difference was -0.79
mm Hg at BMI 25, 0.10 mm Hg at BMI 30, and 0.99 mm Hg at BMI 35. All of
95% confidence intervals included zero. Therefore, although the
BMI–activity interaction contributed in the exploratory comparison, the
activity difference was not statistically distinguishable from zero at
these selected BMI values.

## Limitations

This dataset supports an educational analysis rather than definitive
population estimates or causal conclusions. Complete-case exclusions may
introduce selection bias, and unmeasured factors such as blood pressure
medication use may affect the associations. Residual plots showed
unequal variance and a heavy upper tail, so conventional confidence
intervals and F-tests should be interpreted cautiously. The
single-record sensitivity check does not establish robustness to all
influential observations or modeling choices.
