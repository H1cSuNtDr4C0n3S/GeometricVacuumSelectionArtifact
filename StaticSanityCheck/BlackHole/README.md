# BlackHole

## Purpose

This folder formalizes the paper-faithful analytical black-hole appendix logic.
It packages the Kottler / PG crossing foliation, the geometric crossing-core
asymptotics, the normalized-channel no-go split for marginal-or-worse singular
cores, the regularized-core consistency layer, and the class-level
proxy-equivalence / IR-subleading conclusion.

The folder is intentionally analytical. It does not try to reproduce Wolfram
benchmark scans, floating-point ratios, or parameter sweeps.

## Relation To The Paper

This block covers the black-hole appendix material of `Paper/main.tex`,
especially appendix subsection `app:finite_domain_bh`, together with the
paper-facing analytical part of `Paper/Black_Hole_Study`.

The exact notebook-to-Lean split is recorded in
`StaticSanityCheck/Docs/WF6_BLACKHOLE_TRACEABILITY.md`.

## Module Map

- `KottlerPG.lean`
  Defines the Kottler static lapse, the PG/crossing velocity, the crossing
  slope `g'(r) = sqrt(1 - f) / f`, and proves the unit-`X` identity.
- `Crossing.lean`
  Packages the regular `(T,r)` crossing block and the static-versus-crossing
  radial-coefficient split used later by the BH argument.
- `CoreAsymptotics.lean`
  Packages the geometric crossing-core quantity `K2`, the exact
  `r^3 K2 = 9 M / 2 + remainder` decomposition, and the marginal-core lower
  bound.
- `NoGo.lean`
  Packages the integrable / marginal / non-integrable split and the abstract
  no-go theorem for marginal-or-worse crossing cores.
- `RegularizedCore.lean`
  Packages the regularized-core consistency layer and the integrable-class
  replacement of the marginal singular core.
- `ProxyEquivalence.lean`
  Packages the class-level BH proxy-equivalence / IR-subleading result using
  the `WF2` Kottler proxy layer.

## Main Definitions

Important definitions in this folder include:

- `kottlerStaticA`, `kottlerStaticB`
- `kottlerPGVelocitySq`, `kottlerPGVelocity`, `kottlerPGPsi'`
- `kottlerPGAdmissible`
- `crossingMetricTT`, `crossingMetricTR`, `crossingMetricRR`
- `crossingMetricDet2D`, `crossingGradientX`
- `kottlerPGVelocityDeriv`, `kottlerCrossingK2`
- `singularCoreExponent`, `coreLeadingCoeff`, `coreRemainder`
- `CoreCutoffClass`, `normalizedCoreAdmissible`, `classifyCoreExponent`

## Main Theorems

Current theorem-level outputs now landed here:

- `kottlerPGVelocitySq_eq_mass_hubble`
- `kottlerPGPsi'_eq_sqrt_mass_hubble_div_lapse`
- `kottlerPG_X_eq_one`
- `crossingMetricDet2D_eq_neg_one`
- `crossingBlockRegular_of_admissible`
- `static_vs_crossing_radial_coefficients`
- `r_cubed_mul_kottlerCrossingK2_eq_leading_plus_remainder`
- `kottlerCrossingK2_ge_marginal_core`
- `kottlerGeometricCore_is_marginal`
- `kottlerGeometricCore_noGo`
- `crossingCore_noGo_of_marginalOrWorse`
- `regularizedCoreClass_eq_integrable`
- `regularizedCore_avoids_noGo`
- `regularizedCore_preserves_IRNormalization`
- `kottlerProxyPair_quasiLocal_and_sameIRClass`
- `BH_selection_not_switched_off_of_sameIRClass`

## Techniques Used

- Minimal symbolic packaging rather than a full black-hole geometry library.
- Exact algebraic identities for the crossing foliation and the crossing-core
  quantity.
- Explicit separation between theorem-level analytical claims and external
  notebook numerics.
- Reuse of `WF2` Kottler proxy definitions and accessibility classification
  rather than duplicating the causal-domain layer here.

## Conservative Closure Decision

`WF6` is now closed in the paper-faithful black-hole analytical scope.

Reason:

- the Kottler / PG crossing foliation is theorem-level in Lean;
- the exact unit-`X` identity and regular crossing-block witnesses are in Lean;
- the geometric crossing core is theorem-level in Lean, with an exact symbolic
  decomposition strong enough to certify the marginal `n = 3` class;
- the abstract normalized no-go theorem is in Lean, and the geometric Kottler
  crossing core is tied back to that no-go theorem;
- the regularized-core integrable-class replacement and the preserved
  local-correction / IR-normalization statement are in Lean;
- the two black-hole proxy prescriptions are theorem-level quasi-local
  accessibility domains via `WF2`, and their class-level
  `IR-suppressed / subleading` equivalence is in Lean.

## What Is Covered Theorem-Level

- Kottler lapse / PG crossing foliation and `X = 1`
- Regular crossing `(T,r)` block identities
- Geometric singular-core asymptotics for the crossing core
- Normalized-channel no-go for marginal-or-worse crossing cores
- Regularized-core consistency at theorem level
- Class-level proxy-equivalence / IR-subleading BH conclusion

## What Stays External By Design

- floating-point cutoff scans;
- benchmark numerical ratios such as the `~1/8` checks;
- `z2` parameter sweeps;
- Wolfram logs and notebook regeneration;
- any purely computational support not promoted to a theorem-level claim in
  `Paper/main.tex`.

More specifically:

- `Paper/Black_Hole_Study/00_DTheta_Domain_SdS_Shape_Derivative.nb` remains
  external support for explicit Kottler boundary-derivative formulas;
- `Paper/Black_Hole_Study/02_IR_Robustness_BH_Weight_On_Q.nb` remains external
  support as a toy-model scan, even though its qualitative IR role is subsumed
  by `StaticSanityCheck/IRDominance.lean` together with the `WF6` no-go and
  regularized-core theorems;
- `Paper/Black_Hole_Study/04_BH_Non_Switches_Off_Selection_IR_Scaling_Test.nb`
  remains external numeric support, while its symbolic class-level conclusion is
  subsumed by `StaticSanityCheck/BlackHole/ProxyEquivalence.lean`.
