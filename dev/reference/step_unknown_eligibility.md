# Unknown-eligibility adjustment

Redistributes the weight of the cases whose eligibility was never
resolved onto the resolved cases of the same adjustment cell, so the
resolved units stand in for the unresolved share of the frame. Reach for
it as the first step of the cascade, while the known-ineligible units
are still in the data.

## Usage

``` r
step_unknown_eligibility(spec, unknown, by = NULL, cluster = NULL, id = NULL)
```

## Arguments

- spec:

  a weighting_spec.

- unknown:

  a 0/1 dummy column (1 = eligibility unknown) or any logical condition
  (unquoted) that is TRUE for unknown-eligibility cases. Evaluated on
  the data.

- by:

  character. Variables defining the adjustment cells (optional).

- cluster:

  character. Cluster (e.g. household) id column. If given, the
  redistribution is done at the cluster level: each cluster counts once
  with its (uniform) weight, the weight of unknown-eligibility clusters
  is redistributed among the known ones, and the adjusted weight is
  assigned to every member. Use this when unknown-eligibility units have
  no roster (one row per address) while resolved units are expanded by
  person.

- id:

  optional string: a stable identifier for this step, shown in the
  recipe print-out and usable to select it in
  [`collect_step_detail()`](https://jpferreira33.github.io/weightflow/dev/reference/collect_step_detail.md);
  defaults to a derived `"<class>_<k>"`.

## Value

The input `weighting_spec` with this step appended to its recipe. The
step is recorded only; it is evaluated when
[`prep()`](https://jpferreira33.github.io/weightflow/dev/reference/prep.md)
is called.

## Details

Within each cell \\c\\ the resolved cases are scaled up to also carry
the unresolved ones, \$\$w_i^{\mathrm{out}} = w_i \\ \frac{\sum\_{j \in
c} w_j}{\sum\_{j \in c,\\ \mathrm{resolved}} w_j},\$\$ with every weight
on the right the weight *entering* the step, so the ratio is one number
per cell, the cell total is conserved exactly, and the result does not
depend on the order in which units are updated.

## See also

Other weighting steps:
[`step_assert()`](https://jpferreira33.github.io/weightflow/dev/reference/step_assert.md),
[`step_calibrate()`](https://jpferreira33.github.io/weightflow/dev/reference/step_calibrate.md),
[`step_cre()`](https://jpferreira33.github.io/weightflow/dev/reference/step_cre.md),
[`step_drop_ineligible()`](https://jpferreira33.github.io/weightflow/dev/reference/step_drop_ineligible.md),
[`step_model_calibration()`](https://jpferreira33.github.io/weightflow/dev/reference/step_model_calibration.md),
[`step_nonresponse()`](https://jpferreira33.github.io/weightflow/dev/reference/step_nonresponse.md),
[`step_nr_sensitivity()`](https://jpferreira33.github.io/weightflow/dev/reference/step_nr_sensitivity.md),
[`step_pseudoweight()`](https://jpferreira33.github.io/weightflow/dev/reference/step_pseudoweight.md),
[`step_rescale()`](https://jpferreira33.github.io/weightflow/dev/reference/step_rescale.md),
[`step_round()`](https://jpferreira33.github.io/weightflow/dev/reference/step_round.md),
[`step_select_within()`](https://jpferreira33.github.io/weightflow/dev/reference/step_select_within.md),
[`step_subsample()`](https://jpferreira33.github.io/weightflow/dev/reference/step_subsample.md),
[`step_trim()`](https://jpferreira33.github.io/weightflow/dev/reference/step_trim.md),
[`step_trim_calibrated()`](https://jpferreira33.github.io/weightflow/dev/reference/step_trim_calibrated.md),
[`step_trim_weights()`](https://jpferreira33.github.io/weightflow/dev/reference/step_trim_weights.md)

## Examples

``` r
weighting_spec(sample_survey, base_weights = pw) |>
  step_unknown_eligibility(unknown = unknown_elig, by = "region")
#> 
#> == Weighting specification (weightflow) ==
#> Data    : 467 cases
#> Base wts: pw
#> Steps   :
#>   1. unknown eligibility  [unknown_eligibility_1]
#> Status  : not estimated
#> 

# household-level redistribution (unknown units without roster)
weighting_spec(sample_survey, base_weights = pw) |>
  step_unknown_eligibility(unknown = unknown_elig, by = "region",
                           cluster = "household_id")
#> 
#> == Weighting specification (weightflow) ==
#> Data    : 467 cases
#> Base wts: pw
#> Steps   :
#>   1. unknown eligibility (by household_id)  [unknown_eligibility_1]
#> Status  : not estimated
#> 
```
