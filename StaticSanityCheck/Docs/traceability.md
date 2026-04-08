# Root Traceability

This is the root workflow-level map for `Paper/main.tex`.

Purpose of this note:

- tell a future editor where the paper-faithful `WF1`-`WF6` closures now live;
- distinguish theorem-level Lean closure from external numeric/computational
  support;
- record the remaining global documentation work under `M0` without claiming
  full `M0` completion.

Current global status:

- `WF2` through `WF6` are closed in their paper-faithful scopes.
- `WF1` is closed for the first-principles `K^2` bridge and now has the
  paper-facing Ricci-scalar package, but the curvature-derivation residual is
  still open.
- `M0` is the remaining global documentation/refactor workflow.
- The main theorem-level residual outside the closed `WF2`-`WF6` scopes is
  the first-principles curvature derivation behind the `WF1` Ricci package.

## Workflow Map

| Workflow | Paper-facing scope | Current state | Main Lean anchors | Local doc or note | Explicit remaining boundary |
| --- | --- | --- | --- | --- | --- |
| `WF1` | Geometry and first-principles bridge to the spherical `K^2` formula, plus the static/de Sitter sanity chain built on it | partially closed | `StaticSanityCheck/Geometry/K2Bridge.lean: leafK2Geom_eq_K2_general; K2_general_eq_from_geometry`; `StaticSanityCheck/Geometry/RicciScalar.lean: ricciScalar_eq_closedForm; ricciScalar_schwarzschild_eq_zero; ricciScalar_deSitter_eq_neg_twelve_mul_sq`; `StaticSanityCheck/StaticLimit.lean`; `StaticSanityCheck/DeSitterPG.lean`; `StaticSanityCheck/DeSitterPG_FromGeneral.lean` | `StaticSanityCheck/Geometry/README.md`; `StaticSanityCheck/Docs/WF1_GEOMETRY_TRACEABILITY.md`; `AgentRuns/WF1_Geometry_K2_Run5/SUMMARY.md`; `AgentRuns/WF1_RicciScalar_Run1/SUMMARY.md` | The paper-facing `R[A,B]` package is landed, but it is still introduced at coordinate-formula level rather than derived from a full curvature operator built on the existing connection layer |
| `WF2` | Causal-domain architecture for the symmetric de Sitter/Kottler sectors, including the Lorentzian-vs-quasi-local split | closed in paper-faithful symmetric scope | `StaticSanityCheck/Causal/Equivalence.lean`; `StaticSanityCheck/Causal/LorentzianReachability.lean`; `StaticSanityCheck/Causal/DeSitterDomain.lean`; `StaticSanityCheck/Causal/KottlerDomain.lean` | `StaticSanityCheck/Causal/README.md`; `StaticSanityCheck/Docs/WF2_CAUSAL_TRACEABILITY.md` | the fully general non-symmetric Lorentzian causal-curve formalization remains future work |
| `WF3` | Non-FRW variational backbone: `I0`, `I1`, `Q`, constrained action, bulk/boundary split, shape derivatives, `lambda`/metric/Theta channels, Noether/Bianchi identity | closed in paper-faithful non-FRW scope | `StaticSanityCheck/Variational/LeafFunctionals.lean`; `RatioVariation.lean`; `ShapeDerivative.lean`; `Action.lean`; `LambdaChannel.lean`; `MetricChannel.lean`; `ThetaChannel.lean`; `Noether.lean`; `StaticSanityCheck/IRDominance.lean` | `StaticSanityCheck/Variational/README.md`; `StaticSanityCheck/Docs/WF3_VARIATIONAL_TRACEABILITY.md`; `AgentRuns/WF3_Final_Closure/SUMMARY.md` | long symbolic operator expansions and numeric spot checks remain external; concrete FRW notebooks belong to `WF4` |
| `WF4` | Homogeneous FRW minisuperspace: hard branch, barotropic hard branch, linearized no-drift package, effective soft closure, hard/soft bridge, complete soft minisuperspace-EOM witness | closed in paper-faithful homogeneous FRW scope | `StaticSanityCheck/Cosmology/FRWBasic.lean`; `HardConstraint.lean`; `BarotropicMatter.lean`; `LinearizedConstraint.lean`; `SoftClosure.lean`; `SoftEOMConsistency.lean`; `EraBridge.lean` | `StaticSanityCheck/Cosmology/README.md`; `StaticSanityCheck/Docs/WF4_COSMOLOGY_TRACEABILITY.md`; `AgentRuns/WF4_Cosmology_Run7/SUMMARY.md` | Planck/DESI anchors, broad scans, residual tables, and any derivation of the soft closure from full finite-domain dynamics remain external |
| `WF5` | Perturbative algebraic backbone: normalized second variation, quadratic non-local kernel, Barnes-Rivers package, closed-form inversion, frozen-scalar reduction, explicit coefficient dictionary, dispersion algebra | closed in paper-faithful perturbative algebraic scope | `StaticSanityCheck/Perturbative/SecondVariation.lean`; `QuadraticKernel.lean`; `BarnesRivers.lean`; `Inversion.lean`; `FrozenScalar.lean`; `SpinCoefficients.lean`; `Stability.lean` | `StaticSanityCheck/Docs/WF5_PERTURBATIVE_TRACEABILITY.md`; `AgentRuns/WF5_Perturbative_Run4/SUMMARY.md` | explicit gauge-fixing derivations, EFT proxy benchmarking, BRST/Faddeev-Popov proofs, UV completion, and observational pipelines remain external or out of scope |
| `WF6` | Black-hole analytical appendix logic: Kottler/PG crossing foliation, singular-core asymptotics, no-go split, regularized-core consistency, proxy-equivalence / IR-subleading conclusion | closed in paper-faithful black-hole analytical scope | `StaticSanityCheck/BlackHole/KottlerPG.lean`; `Crossing.lean`; `CoreAsymptotics.lean`; `NoGo.lean`; `RegularizedCore.lean`; `ProxyEquivalence.lean` | `StaticSanityCheck/BlackHole/README.md`; `StaticSanityCheck/Docs/WF6_BLACKHOLE_TRACEABILITY.md`; `AgentRuns/WF6_BlackHole_Run4/SUMMARY.md` | floating-point benchmark ratios, cutoff scans, `z2` sweeps, and Wolfram logs remain external numeric support |
| `M0` | Global claim inventory, root traceability layer, later paper/README cleanup, and any eventual namespace/refactor coordination | in progress | `StaticSanityCheck/Docs/claim_inventory.md`; `StaticSanityCheck/Docs/traceability.md` | `AgentRuns/M0_Traceability_Run1/SUMMARY.md`; `AgentRuns/M0_Traceability_Run2/SUMMARY.md` | supplementary-family claim IDs are now populated at notebook/script level; no broad refactor is claimed here |

## Paper-Faithful Closure Boundaries

- `WF2`-`WF6` being "closed" does not mean every notebook cell, benchmark
  table, or pipeline log is now a Lean theorem.
- External numeric support stays external:
  era scans, perturbative spot checks, black-hole ratio tables, and similar
  outputs should not be upgraded into Lean closure language.
- The paper-faithful causal closure is narrower than a full general
  Lorentzian-causal library.
  What is closed now is the symmetric-sector architecture actually used by the
  manuscript.
- The paper-faithful cosmology closure is narrower than a full derivation of the
  soft closure from finite-domain dynamics.
  What is closed now is the symbolic homogeneous FRW package cited by the
  manuscript.
- The paper-faithful perturbative closure is narrower than a full gauge-fixed
  or observational cosmological perturbation program.
- The black-hole appendix is theorem-backed at the analytic/class level, not at
  the benchmark-table level.

## Where To Cite Each Paper Block

Use the following routing when editing `Paper/main.tex`:

| Paper block | Primary workflow | Best local source |
| --- | --- | --- |
| `Geometric setup`, `Spherically symmetric sector`, static/de Sitter sanity chain | `WF1` | `StaticSanityCheck/Docs/WF1_GEOMETRY_TRACEABILITY.md` and `StaticSanityCheck/Geometry/README.md` |
| `Leafwise geometric constraint`, causal-domain prescription, de Sitter/Kottler domain story | `WF2` | `StaticSanityCheck/Docs/WF2_CAUSAL_TRACEABILITY.md` and `StaticSanityCheck/Causal/README.md` |
| Covariant field equations, ratio variation, shape/boundary story | `WF3` | `StaticSanityCheck/Variational/README.md` and `StaticSanityCheck/Docs/WF3_VARIATIONAL_TRACEABILITY.md` |
| Homogeneous minisuperspace, barotropic hard branch, effective soft closure | `WF4` | `StaticSanityCheck/Cosmology/README.md` and `StaticSanityCheck/Docs/WF4_COSMOLOGY_TRACEABILITY.md` |
| Perturbative appendix and perturbative summary subsection | `WF5` | `StaticSanityCheck/Docs/WF5_PERTURBATIVE_TRACEABILITY.md` |
| Black-hole finite-domain appendix subsection | `WF6` | `StaticSanityCheck/BlackHole/README.md` and `StaticSanityCheck/Docs/WF6_BLACKHOLE_TRACEABILITY.md` |

## `Paper/main.tex` Sections Now Needing Refresh

The current repo has overtaken part of the paper's traceability/boundary prose.
These are the highest-priority places to update in a future manuscript pass.

| Paper location | Why it is stale now | Current repo-faithful replacement |
| --- | --- | --- |
| `Paper/main.tex:1038-1049` | the paper still says Lean starts from the stored `K2_general` formula without a first-principles derivation | cite `WF1` geometry closure and narrow the remaining boundary to the first-principles curvature derivation behind the Ricci package |
| `Paper/main.tex:1051-1058` | the paper still describes the causal-domain story as proxy-only | cite the `WF2` symmetric-sector Lorentzian/quasi-local split while keeping the fully general non-symmetric theorem open |
| `Paper/main.tex:1075-1076` | the paper still places the variational backbone only in the supplementary Mathematica pipeline | cite `WF3` as the current theorem-level Lean home for the non-FRW variational scaffold |

## Immediate `M0` Follow-On Work

This run is only the first global documentation pass.

Still deferred under `M0`:

- decide, in a later documentation run, whether the root `README.md` and
  `Paper/main.tex` should be refreshed to reflect the now-closed `WF2`-`WF6`
  scopes;
- keep any future namespace/refactor work separate from this claim-inventory
  layer unless explicitly assigned.
