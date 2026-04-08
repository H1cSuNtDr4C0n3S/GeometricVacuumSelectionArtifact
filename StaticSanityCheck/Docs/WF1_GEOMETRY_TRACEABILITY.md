# WF1 Geometry Traceability

This note records the paper-facing ownership split for the geometry-side
workflow `WF1`.

Scope rule:

- `WF1` owns the spherical geometry content of `Paper/main.tex:195-225`,
  the local static sanity checks around `540-579`, and the non-cosmological
  vacuum-selection sanity chain around `604-732`.
- `WF1` now also owns the paper-facing Ricci-scalar package for the spherical
  ansatz.
- The de Sitter causal-domain saturation claim belongs to `WF2`, not `WF1`,
  even when it supports the same vacuum-selection narrative.
- Fully general asymptotically flat foliation theorems and a full
  curvature-from-connection derivation of Ricci remain future work.

Status labels:

- `lean_closed`: theorem-level paper-facing claim is covered in the current
  Lean repo.
- `lean_later`: broader future theorem not yet closed in Lean.

## Paper Claim Snapshot

| Claim ID | Status | Lean coverage / note |
| --- | --- | --- |
| `MAIN-GEOM-01` | `lean_closed` | `StaticSanityCheck/Geometry/ThetaField.lean`: `XGeom_eq_closedForm` |
| `MAIN-GEOM-02` | `lean_closed` | `StaticSanityCheck/Geometry/RicciScalar.lean`: `ricciScalar_eq_closedForm`; paper-facing Ricci closed form is in Lean, but the deeper curvature derivation remains open |
| `MAIN-GEOM-03` | `lean_closed` | `StaticSanityCheck/Geometry/K2Bridge.lean`: `leafK2Geom_eq_K2_general`, `K2_general_eq_from_geometry` |
| `MAIN-REC-01` | `lean_closed` | `StaticSanityCheck/Geometry/RicciScalar.lean`: `ricciScalar_schwarzschild_eq_zero` |
| `MAIN-REC-02` | `lean_closed` | `StaticSanityCheck/StaticLimit.lean`: `XInvariant_static`, `K2Invariant_static` |
| `MAIN-VAC-01` | `lean_closed` | `StaticSanityCheck/MinkowskiLinearTilt.lean`: `minkowskiInfraredAverage_tendsto_zero` |
| `MAIN-VAC-02` | `lean_later` | the linear-tilt IR test is in Lean, but no fully general asymptotically flat foliation theorem is claimed yet |
| `MAIN-VAC-03` | `lean_closed` | `StaticSanityCheck/DeSitterPG.lean`: `deSitterPG_X_eq_one`, `deSitterPG_leafwiseAverage_eq`; `StaticSanityCheck/DeSitterPG_FromGeneral.lean`: `deSitterPG_K2_eq_threeH2_from_general` |
| `MAIN-VAC-05` | `lean_closed` | `StaticSanityCheck/DeSitterPG.lean`: `deSitter_selection_rule`; `StaticSanityCheck/DeSitterPG_FromGeneral.lean`: `deSitter_selection_rule_from_general` |

## Module Ownership

| Module | Role in `WF1` |
| --- | --- |
| `StaticSanityCheck/Geometry/MetricAnsatz.lean` | spherical metric and inverse-metric ansatz |
| `StaticSanityCheck/Geometry/ThetaField.lean` | `Theta = t + psi(r)` and geometry-side `X` |
| `StaticSanityCheck/Geometry/Normal.lean` | unit normal construction |
| `StaticSanityCheck/Geometry/Projector.lean` | induced metric/projector |
| `StaticSanityCheck/Geometry/Connection.lean` | Christoffel-symbol layer used by the geometry package |
| `StaticSanityCheck/Geometry/ExtrinsicCurvature.lean` | projected `nabla u` and geometric `K_{mu nu}` ingredients |
| `StaticSanityCheck/Geometry/LeafBasis.lean` | leaf-adapted basis for the final `K^2` contraction |
| `StaticSanityCheck/Geometry/K2Bridge.lean` | first-principles bridge from geometry to `K2_general` |
| `StaticSanityCheck/Geometry/RicciScalar.lean` | paper-facing Ricci tensor/scalar package and Schwarzschild/de Sitter specializations |
| `StaticSanityCheck/StaticLimit.lean` | static foliation sanity check |
| `StaticSanityCheck/MinkowskiLinearTilt.lean` | Minkowski linear-tilt IR witness |
| `StaticSanityCheck/DeSitterPG.lean` | direct de Sitter PG branch and selection rule |
| `StaticSanityCheck/DeSitterPG_FromGeneral.lean` | cross-check by substitution into the legacy `K2_general` formula |
| `StaticSanityCheck/K2General.lean` | legacy closed-form artifact still referenced by the current bridge |

## What Is Now Theorem-Level In Lean

- the geometry-side derivation of `X = 1/A - psi'^2/B`;
- the first-principles bridge from metric/normal/projector/extrinsic-curvature
  data to the stored closed expression `K2_general`;
- the paper-facing Ricci-scalar package for the spherical ansatz, including the
  explicit closed form and the Schwarzschild / de Sitter specializations;
- the static-foliation sanity check `X = 1/A`, `K^2 = 0`;
- the Minkowski linear-tilt IR decay witness;
- the de Sitter PG kinematic chain and the vacuum-selection rule
  `H^2 = K0^2 / 3`.

## What Is Still Open

- the current Ricci package is introduced at coordinate-formula level rather
  than derived from a full curvature operator built directly on the current
  connection layer;
- `StaticSanityCheck/K2General.lean` remains a legacy foundational artifact
  rather than a purely derived byproduct;
- the repo does not yet claim a fully general asymptotically flat foliation
  theorem behind the broader wording of `MAIN-VAC-02`;
- the tensor encoding is still local to spherical symmetry and not abstracted
  for wider reuse.

## Conservative Status Decision

`WF1` is partially closed.

Reason:

- the `K^2` bridge is theorem-level in Lean;
- the paper-facing Ricci closed form and the Schwarzschild/de Sitter Ricci
  specializations are theorem-level in Lean;
- the static, Minkowski, and de Sitter sanity chain used by the paper is
  theorem-level in Lean;
- the remaining blocker is no longer the absence of a Ricci module, but the
  narrower first-principles curvature derivation behind that Ricci package.
