# finalproject

Weiyi Peng’s BST260 final project examines patterns in two public health
datasets using descriptive statistics, visualizations, regression
models, and sensitivity analyses.

## Analyses

- [Waterborne outbreak
  analysis](https://weiyipeng-hds.github.io/finalproject/articles/waterborne_analysis.html):
  examines reported illnesses per outbreak across water exposure types
  using CDC records from 1971–2023. Negative binomial models adjust for
  year and region, with a sensitivity analysis assessing the influence
  of the largest outbreak.

- [NHANES blood pressure
  analysis](https://weiyipeng-hds.github.io/finalproject/articles/NHANES%20analysis.html):
  examines associations of systolic blood pressure with BMI, age, and
  physical activity among adults aged 20 or older. Linear regression
  models include curved relationships, interactions, adjustment
  variables, and an influential-record sensitivity analysis.

## Repository structure

- `vignettes/`: Quarto analysis documents.
- `data/`: datasets included in the R package.
- `inst/scripts/`: supporting exploration scripts.
- `docs/`: generated GitHub Pages website.

## Build the website

From the project directory, run:

``` r
pkgdown::build_site()
```

The published website is available at
[weiyipeng-hds.github.io/finalproject](https://weiyipeng-hds.github.io/finalproject/).
