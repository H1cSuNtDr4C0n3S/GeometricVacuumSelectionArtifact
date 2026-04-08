# WF6 BlackHole Traceability

This note records the notebook-to-Lean ownership split for
`Paper/Black_Hole_Study`.

Scope rule:

- `WF6` owns the paper-faithful analytical black-hole appendix logic:
  the Kottler / PG crossing foliation, the geometric crossing-core asymptotic
  package, the normalized-channel no-go split, the regularized-core
  consistency layer, and the class-level proxy-equivalence /
  IR-subleading conclusion.
- Floating-point cutoff scans, benchmark ratios, `z2` sweeps, and raw Wolfram
  logs remain external by design.

Status labels:

- `lean_closed_elsewhere`: theorem-level content already closed in another
  workflow and only referenced here.
- `lean_closed`: theorem-level content closed in the current Lean repo.
- `lean_later`: genuine `WF6` Lean target for a later black-hole run.
- `external_numeric`: numerical benchmarking intentionally kept external.
- `external_support`: supporting notebook material not promoted to a standalone
  Lean closure claim.

## Notebook Mapping

| Notebook | Status | Lean owner / note |
| --- | --- | --- |
| `00_DTheta_Domain_SdS_Shape_Derivative` | `external_support` | `WF2` closes the Kottler proxy-domain and finite-interval layer in `StaticSanityCheck/Causal/KottlerDomain.lean`, and `WF3` closes the abstract shape-derivative machinery in `StaticSanityCheck/Variational/ShapeDerivative.lean`; the notebook's explicit Kottler boundary-derivative formulas are still external and are not a `WF6` theorem blocker |
| `01_Kottler_Global_Foliation_Crossing_Test` | `lean_closed` | `StaticSanityCheck/BlackHole/KottlerPG.lean`, `StaticSanityCheck/BlackHole/Crossing.lean` |
| `02_IR_Robustness_BH_Weight_On_Q` | `external_support` | the notebook's toy-model IR scans remain external; the abstract local-source IR-dominance principle is already available in `StaticSanityCheck/IRDominance.lean`, and the regularized / singular class split is now covered by `StaticSanityCheck/BlackHole/NoGo.lean` and `StaticSanityCheck/BlackHole/RegularizedCore.lean` |
| `03_Singularity_NoGo_Cutoff_Test` | `lean_closed` | `StaticSanityCheck/BlackHole/NoGo.lean` packages the abstract integrable / marginal / non-integrable split and the no-go theorem for `n >= 3` crossing cores |
| `04_BH_Non_Switches_Off_Selection_IR_Scaling_Test` | `external_numeric` | benchmark `H -> H/2` ratio checks remain external even if the later theorem-level IR class claim is closed abstractly |
| `05_Geometric_K2_Cutoff_Killer_Test` | `lean_closed` | `StaticSanityCheck/BlackHole/CoreAsymptotics.lean` packages the exact symbolic decomposition `r^3 K2 = 9 M / 2 + remainder`; `StaticSanityCheck/BlackHole/NoGo.lean` ties the marginal geometric core to the normalized no-go theorem |
| `06_Interior_Regularization_Consistency_Test` | `lean_closed` | `StaticSanityCheck/BlackHole/RegularizedCore.lean` packages the integrable regularized-core class, the no-go bypass, and the local-correction / preserved-IR-normalization theorem-level witness |
| `07_Domain_Proxy_IR_Class_Equivalence_Test` | `lean_closed` | `StaticSanityCheck/BlackHole/ProxyEquivalence.lean` packages the quasi-local proxy classification and the class-level `IR-suppressed / subleading` equivalence theorem |

## Run-1 Conservative Status Decision

After `Run1`, only the crossing-foliation foundation is closed theorem-level in
the black-hole namespace.

What is closed now:

- the Kottler static lapse / PG velocity package;
- the exact crossing slope `g'(r) = sqrt(1 - f) / f`;
- the unit-`X` identity for the crossing foliation;
- the regular `(T,r)` block witnesses `|g_rr| = 1` and `det_2 = -1`;
- the static-versus-crossing radial-coefficient split used later by the
  appendix logic.

What is not yet claimed closed at this stage:

- the geometric core asymptotics;
- the abstract no-go theorem;
- the regularized-core consistency package;
- the class-level proxy-equivalence / IR-subleading theorem.

## Run-2 Status Update

After `Run2`, the singular-core analytical backbone is now closed theorem-level.

What is closed now in addition to the Run-1 crossing layer:

- the exact symbolic decomposition of the geometric crossing core
  `r^3 K2 = 9 M / 2 + remainder`;
- the theorem-level marginal-core classification `n = 3` for the geometric
  Kottler crossing core;
- the abstract normalized-channel no-go theorem excluding every
  marginal-or-worse crossing core `n >= 3`;
- the tie from the geometric Kottler crossing core back to that no-go theorem.

What remains open after `Run2`:

- the regularized-core consistency package;
- the class-level proxy-equivalence / IR-subleading theorem;
- the final closure audit.

## Run-3 Status Update

After `Run3`, the regularized-core and proxy-equivalence analytical layer is
now closed theorem-level.

What is now closed in addition to the Run-1 and Run-2 layers:

- the regularized-core shift from the marginal singular class to the integrable
  class `n = 2`;
- the theorem-level statement that a consistent regularized core avoids the
  singular no-go obstruction and preserves the local-correction / IR-normalized
  form;
- the theorem-level statement that the redshift-threshold and
  apparent-horizon proxies are both quasi-local accessibility domains and, under
  the same abstract local-source IR hypotheses, lie in the same
  `IR-suppressed / subleading` class.

Notebook `04_BH_Non_Switches_Off_Selection_IR_Scaling_Test` remains
`external_numeric`, but its symbolic class-level claim is now subsumed by
`StaticSanityCheck/BlackHole/ProxyEquivalence.lean`.

## Final Conservative Closure Decision

`WF6` is now closed in the paper-faithful black-hole analytical scope.

Reason:

- the crossing foliation and its regularity package are closed in Lean;
- the geometric singular-core asymptotic package is closed in Lean;
- the theorem-level normalized no-go theorem and its geometric Kottler tie-in
  are closed in Lean;
- the regularized-core consistency package is closed in Lean;
- the class-level proxy-equivalence / IR-subleading conclusion is closed in
  Lean;
- what remains outside Lean is explicitly external by design rather than a
  missing theorem-level BH blocker.

## What Remains External By Design

- notebook `00`:
  explicit Kottler boundary-derivative formulas and notebook-side validation;
- notebook `02`:
  toy-model IR scans and benchmark examples;
- notebook `04`:
  explicit floating-point `H -> H/2` ratios and benchmark tables;
- any Wolfram logs, cutoff scan tables, and `z2` sweeps.

None of those remaining external items is required to keep the paper-faithful
black-hole appendix theorem-backed in Lean.
