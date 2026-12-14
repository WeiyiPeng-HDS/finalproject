# BST260 Final Project Proposal

To: BST260 Teaching Team, Fall 2026

## Vignette 1:

What are some potential factors associated with systolic blood presures
among US adults, and how might these factors influence the relationship
between each of them and the systolic blood pressure?

## Data source 1:

NHANES dataset from the NHANES package. The study population will be
people with age \>= 20 with systolic blood presure recorded not as NA in
this dataset

## Variables and methods 1:

The outcome variable is systolic blood presure which is BPSysAve in the
dataset, measured in mm Hg. The main explanatory variables will be age,
BMI, and participation in moderate or vigorous recreational physical
activity. Other variables such as gender, race and ethinic group,
diabetes will also be included as covariates. I will summarize the study
population and plot systolic blood pressure against age, BMI, and box
plot by physical activity participation to visualize individual
relationship between main explainatory variables and predictors. Then a
multi linear regression model will be fitted to estimate the
associations with some interactions terms such as age by BMI and BMI by
physical activity to see if these associations differ within different
groups. I will check model assumptions using residual plots and report
estimates with 95% confidence intervals.

## Interpretation and limitation 1:

The analysis will describe associations, not causal effects, because the
data are cross-sectional. Other unmeasured factors, such as medication
use, may affect the results. The package dataset was adapted for
teaching, so findings should be presented as an educational analysis
rather than definitive population estimates.

## Motivation 1

Prior research suggests that body weight and physical activity are
relevant to blood pressure. A meta-analysis found that weight reduction
lowered systolic blood pressure ([Neter et al. 2003](#ref-Neter2003)),
and another found that several forms of exercise training lowered
resting blood pressure in adults ([Cornelissen and Smart
2013](#ref-Cornelissen2013)).

## Vignette 2:

How does the type of water exposure relate to the number of illnesses
reported per waterborne disease outbreak in the United States?

## Data source 2:

CDC national outbreak reporting system data from waterborne object,
accessible through(data(waterborne, package=“finalproject”))

## Variables and methods 2:

The primary exposure will be water exposure type which is a categorical
variable. And the outcome variable will be reported number of illnesses
per outbreak. Other variable, such as year and geographic region will
also be considered as adjustment variables. I will first perform
preprocessing by examining NA and outliers, then summarize outbreak
frequencies and illness counts across exposure categories, years, and
regions to see if there is difference between groups. Then the temporal
and geographical pattern will be visualized, and eventually poisson
regression will be used to analyze the association between water
exposure type and illnesses per outbreak, adjusting for year and region.
I will also check for overdispersion to see if the use of negative
binomial regression is necessary.

## Interpretation and limitation 2:

This will compare number of illnesses per outbreak across water exposure
type. This will not be an analysis of individual risk of illness. It
should be noted that outbreaks can be missing and not reported, all of
which can affect the comparison. Thus the result should not be
interpreted as causal effects.

## Motivation 2

CDC surveillance reports outbreaks and associated illness counts by type
of water exposure ([Lawinger et al. 2023](#ref-Lawinger2023)). Research
has also found that the estimated burden of waterborne disease differs
across recreational, drinking, and other water exposure routes ([Gerdes
et al. 2023](#ref-Gerdes2023)).

Cornelissen, Veronique A., and Neil A. Smart. 2013. “Exercise Training
for Blood Pressure: A Systematic Review and Meta-Analysis.” *Journal of
the American Heart Association* 2 (1): e004473.
<https://doi.org/10.1161/JAHA.112.004473>.

Gerdes, Megan E., Shanna Miko, Jasen M. Kunz, Elizabeth J. Hannapel,
Michele C. Hlavsa, Michael J. Hughes, Matthew J. Stuckey, et al. 2023.
“Estimating Waterborne Infectious Disease Burden by Exposure Route,
United States, 2014.” *Emerging Infectious Diseases* 29 (7): 1357–66.
<https://doi.org/10.3201/eid2907.230231>.

Lawinger, H., M. Hlavsa, S. Miko, J. Kunz, M. Thuneibat, M. Gerdes, M.
Gleason, and V. Roberts. 2023. “Waterborne Disease and Outbreak
Surveillance System (WBDOSS) Summary Report, United States, 2021.”
Centers for Disease Control; Prevention.
<https://www.cdc.gov/healthy-water-data/media/pdfs/2024/04/2021_Annual_Waterborne_Disease_Surveillance_Report.pdf>.

Neter, Judith E., Bianca E. Stam, Frans J. Kok, Diederick E. Grobbee,
and Johanna M. Geleijnse. 2003. “Influence of Weight Reduction on Blood
Pressure: A Meta-Analysis of Randomized Controlled Trials.”
*Hypertension* 42 (5): 878–84.
<https://doi.org/10.1161/01.HYP.0000094221.86888.AE>.
