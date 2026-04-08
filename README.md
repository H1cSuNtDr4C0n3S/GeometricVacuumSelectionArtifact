# Geometric Vacuum Selection Project

[![CI](https://github.com/H1cSuNtDr4C0n3S/GeometricVacuumSelectionArtifact/actions/workflows/lean_action_ci.yml/badge.svg)](https://github.com/H1cSuNtDr4C0n3S/GeometricVacuumSelectionArtifact/actions/workflows/lean_action_ci.yml)
[![Release](https://img.shields.io/github/v/release/H1cSuNtDr4C0n3S/GeometricVacuumSelectionArtifact?display_name=tag)](https://github.com/H1cSuNtDr4C0n3S/GeometricVacuumSelectionArtifact/releases)
[![Lean](https://img.shields.io/badge/Lean-v4.27.0-blue)](https://github.com/leanprover/lean4)
[![mathlib](https://img.shields.io/badge/mathlib-a3a10db0-informational)](https://github.com/leanprover-community/mathlib4/commit/a3a10db0e9d66acbebf76c5e6a135066525ac900)
[![DOI](https://zenodo.org/badge/DOI/10.5281/zenodo.18671983.svg)](https://doi.org/10.5281/zenodo.18671983)

Lean 4 workspace for theorem-level checks of the analytical chain used in
`Paper/main.tex` and its supplementary notebook pipelines.

The repository no longer certifies only the old static sanity checks. It now
contains a workflow-split formalization covering the geometry bridge, the
symmetric causal-domain story, the non-FRW variational backbone, the
homogeneous FRW closure, the perturbative algebraic appendix, and the
black-hole analytical appendix.

## Current Formalization Scope

- `WF1 / Geometry`
  The spherical `K^2` package is derived from geometric definitions, and the
  repo now also contains a dedicated Ricci-scalar module with the paper-facing
  closed `R[A,B]` expression plus Schwarzschild and de Sitter sanity checks.
  The remaining `WF1` residual is narrower: the Ricci package is not yet
  derived from a full curvature operator built directly on the current
  connection layer.
- `WF2 / Causal`
  The covered symmetric sectors now have theorem-level Lorentzian versus
  quasi-local ownership, rather than only proxy-domain statements. What remains
  open is the fully general non-symmetric Lorentzian causal-curve library.
- `WF3 / Variational`
  The non-FRW theorem-level backbone is in Lean: `I0`, `I1`, `Q = I1 / I0`,
  constrained action variation, bulk/boundary split, shape derivatives,
  `lambda`/metric/Theta channels, and the minisuperspace Noether identity.
- `WF4 / Cosmology`
  The homogeneous FRW package is theorem-level in Lean: hard branch, barotropic
  hard branch, linearized freeze/no-drift block, effective soft closure, and
  the hard/soft bridge.
- `WF5 / Perturbative`
  The perturbative algebraic appendix is theorem-level in Lean: second
  variation, quadratic non-local kernel, Barnes-Rivers package, isotropic
  inversion, frozen-scalar reduction, covariant-to-spin coefficients, explicit
  ADM mode dictionary, and tensor/vector/scalar dispersion algebra.
- `WF6 / BlackHole`
  The analytical black-hole appendix is theorem-level in Lean: Kottler/PG
  crossing foliation, crossing-core asymptotics, singular-core no-go split,
  regularized-core consistency, and proxy-equivalence / IR-subleading logic.
- `M0 / Traceability`
  The root documentation layer now includes a claim inventory and workflow map
  under `StaticSanityCheck/Docs/`.

## Repository Layout

- `Paper/`
  LaTeX manuscript, PDF, figures, Mathematica notebooks, and supporting Python
  scripts.
- `StaticSanityCheck/Geometry/`
  First-principles spherical geometry, `K^2` bridge, and Ricci-scalar package.
- `StaticSanityCheck/Causal/`
  Leafwise domains, proxy domains, operational and Lorentzian reachability,
  and the symmetric Lorentzian/quasi-local split.
- `StaticSanityCheck/Variational/`
  Non-FRW action, ratio-variation, shape-derivative, and EOM-channel package.
- `StaticSanityCheck/Cosmology/`
  Homogeneous FRW minisuperspace, hard branch, soft closure, and hard/soft
  bridge.
- `StaticSanityCheck/Perturbative/`
  Second variation, perturbative kernels, Barnes-Rivers algebra, inversion,
  frozen-scalar reduction, and stability package.
- `StaticSanityCheck/BlackHole/`
  Kottler crossing foliation, core asymptotics, no-go, regularized core, and
  proxy-equivalence layer.
- `StaticSanityCheck/Docs/`
  Root traceability files and workflow-specific ownership notes.
- `StaticSanityCheck.lean`
  Top-level aggregator importing the current theorem-bearing modules.
- `Main.lean`
  Executable smoke-test entry point.

## Paper Coverage At A Glance

| Workflow | Paper-facing scope | Main Lean anchors | Current state | Explicit boundary |
| --- | --- | --- | --- | --- |
| `WF1` | spherical geometry, `X`, geometric `K^2` bridge, Ricci-scalar package, static/de Sitter sanity chain | `StaticSanityCheck/Geometry/K2Bridge.lean`, `StaticSanityCheck/Geometry/RicciScalar.lean`, `StaticSanityCheck/StaticLimit.lean`, `StaticSanityCheck/DeSitterPG.lean` | partially closed | Ricci is still packaged at coordinate-formula level rather than derived from a full curvature operator |
| `WF2` | symmetric de Sitter/Kottler causal-domain architecture | `StaticSanityCheck/Causal/DeSitterDomain.lean`, `KottlerDomain.lean`, `LorentzianReachability.lean`, `Equivalence.lean` | closed in paper-faithful symmetric scope | fully general non-symmetric Lorentzian causal-curve formalization remains open |
| `WF3` | non-FRW variational backbone and paper-facing EOM structure | `StaticSanityCheck/Variational/LeafFunctionals.lean`, `RatioVariation.lean`, `ShapeDerivative.lean`, `Action.lean`, `LambdaChannel.lean`, `MetricChannel.lean`, `ThetaChannel.lean`, `Noether.lean` | closed in paper-faithful non-FRW scope | long symbolic expansions and numeric spot checks remain external |
| `WF4` | homogeneous FRW minisuperspace, hard branch, soft closure, hard/soft bridge | `StaticSanityCheck/Cosmology/FRWBasic.lean`, `HardConstraint.lean`, `BarotropicMatter.lean`, `LinearizedConstraint.lean`, `SoftClosure.lean`, `SoftEOMConsistency.lean`, `EraBridge.lean` | closed in paper-faithful homogeneous scope | scans, residual tables, and any derivation of the soft closure from full finite-domain dynamics remain external |
| `WF5` | perturbative algebraic appendix and isotropic spin-projector package | `StaticSanityCheck/Perturbative/SecondVariation.lean`, `QuadraticKernel.lean`, `BarnesRivers.lean`, `Inversion.lean`, `FrozenScalar.lean`, `SpinCoefficients.lean`, `Stability.lean` | closed in paper-faithful perturbative algebraic scope | explicit gauge-fixing derivations, EFT proxy benchmarking, BRST/Faddeev-Popov, UV completion, and observational pipelines remain external or out of scope |
| `WF6` | analytical black-hole appendix logic | `StaticSanityCheck/BlackHole/KottlerPG.lean`, `Crossing.lean`, `CoreAsymptotics.lean`, `NoGo.lean`, `RegularizedCore.lean`, `ProxyEquivalence.lean` | closed in paper-faithful analytical scope | floating-point benchmark ratios, cutoff scans, `z2` sweeps, and Wolfram logs remain external numeric support |

## Traceability Documents

The current source-of-truth documentation is:

- `StaticSanityCheck/Docs/claim_inventory.md`
  Canonical claim inventory for `Paper/main.tex` and the supplementary notebook
  pipelines, with stable IDs and ownership/status labels.
- `StaticSanityCheck/Docs/traceability.md`
  Workflow-level map of what is theorem-level in Lean and what remains outside
  current closure scope.
- `StaticSanityCheck/Docs/WF1_GEOMETRY_TRACEABILITY.md`
- `StaticSanityCheck/Docs/WF2_CAUSAL_TRACEABILITY.md`
- `StaticSanityCheck/Docs/WF3_VARIATIONAL_TRACEABILITY.md`
- `StaticSanityCheck/Docs/WF4_COSMOLOGY_TRACEABILITY.md`
- `StaticSanityCheck/Docs/WF5_PERTURBATIVE_TRACEABILITY.md`
- `StaticSanityCheck/Docs/WF6_BLACKHOLE_TRACEABILITY.md`

## Formalization Boundaries

Current boundaries are explicit and conservative:

- `WF1`
  The `K2_general` bridge is theorem-level, but the Ricci package is not yet a
  full curvature-from-connection derivation.
- `WF2`
  The covered symmetric sectors are theorem-level; the fully general
  background-independent Lorentzian causal-curve library is not claimed.
- `WF3` through `WF6`
  Long symbolic support derivations, benchmark numerics, scans, EFT proxy
  windows, and observational pipelines remain external by design unless they
  are promoted to theorem-level claims in the traceability files.

Pragmatic rule:

- formalize analytical identities, reductions, closure arguments, and theorem-
  level symbolic structures;
- keep floating-point scans, fitted data products, benchmark windows, and
  notebook residual logs under `Paper/`.

## Build

```bash
lake build
lake exe staticsanitycheck
```

Optional cache bootstrap:

```bash
lake exe cache get
lake build
```

## Version Pinning

Versions currently pinned in this repository:

- Lean toolchain:
  `leanprover/lean4:v4.27.0`
  (file: `lean-toolchain`)
- Mathlib:
  `https://github.com/leanprover-community/mathlib4.git`
  with `inputRev = v4.27.0` and resolved commit
  `a3a10db0e9d66acbebf76c5e6a135066525ac900`
  (file: `lake-manifest.json`)

For referee-level reproducibility, treat `lean-toolchain` and
`lake-manifest.json` as canonical.

## Artifact Release

- Recommended release tag for review:
  `v3.0`
- Archive DOI:
  `10.5281/zenodo.18671983`
- Citation metadata:
  `CITATION.cff`
