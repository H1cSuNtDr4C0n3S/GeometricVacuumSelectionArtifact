# Geometry

## Purpose

This folder replaces the earlier formula-first handling of the spherically
symmetric foliation geometry with an explicit Lean derivation from geometric
definitions. The main achievement of `WF1` is that the legacy closed expression
`K2_general` is no longer used as an unexplained starting point for the covered
results: the repo now contains a theorem-level bridge from the metric ansatz,
`Theta`, the unit normal, and the projected extrinsic curvature to the stored
closed form.

## Relation To The Paper

This block formalizes the geometric content of the main text sections
`Geometric setup` and `Spherically symmetric sector`, especially:

- the spherical metric ansatz `ds^2 = A(r) dt^2 - B(r) dr^2 - r^2 dΩ^2`;
- the foliation scalar `Theta = t + psi(r)`;
- the kinematic invariant `X`;
- the unit normal `u_mu`;
- the induced metric/projector `h_{mu nu}`;
- the extrinsic curvature `K_{mu nu}`;
- the scalar `K^2 = K_{mu nu} K^{mu nu}`.

In the current paper-facing scope, this folder closes the Lean gap on the
derivation of the explicit `K^2` formula and now also carries a dedicated
Ricci-scalar module with the closed `R[A,B]` expression plus Schwarzschild and
de Sitter sanity checks. What is still missing is the full first-principles
derivation of that Ricci package from the existing Christoffel/curvature layer.

## Module Map

- `MetricAnsatz.lean`
  Defines `Coord`, `sphericalMetric`, and `sphericalInvMetric`.
- `ThetaField.lean`
  Defines the covector `dTheta` via `thetaGradientCov`, the contraction helper
  `covectorPair`, and the invariant `XGeom`.
- `Normal.lean`
  Defines `unitNormalCov`, `raiseCovector`, and `unitNormalContr`.
- `Projector.lean`
  Defines the induced metric `inducedMetric`.
- `Compatibility.lean`
  Connects the geometry layer to legacy statements such as
  `XGeom_eq_legacy_XInvariant` and `deSitterPG_X_eq_one_from_geometry`.
- `Connection.lean`
  Encodes the needed Christoffel symbols for the spherical ansatz.
- `ExtrinsicCurvature.lean`
  Defines `covariantDerivativeUnitNormal`, `projectorMixed`, and
  `extrinsicCurvature`, and proves the angular components used later.
- `LeafBasis.lean`
  Introduces the leaf-adapted tangent basis and basis-level contractions used
  for the geometric `K^2` contraction.
- `K2Bridge.lean`
  Contains the final local algebra and the bridge theorems from the geometric
  contraction to `K2_general`.
- `RicciScalar.lean`
  Packages the coordinate Ricci tensor, the regularized Ricci-scalar
  contraction, the paper-facing closed form, and the local curvature sanity
  checks.

## Main Definitions

Key definitions in this folder:

- `sphericalMetric`
- `sphericalInvMetric`
- `thetaGradientCov`
- `XGeom`
- `unitNormalCov`
- `unitNormalContr`
- `inducedMetric`
- `christoffel`
- `covariantDerivativeUnitNormal`
- `extrinsicCurvature`
- `leafRadialTangent`
- `leafRadialExtrinsic`
- `leafK2Geom`
- `leafNumK2`
- `sphericalRicciTensor`
- `ricciScalar`
- `ricciScalarNumerator`

## Main Theorems

The main theorem-level outputs are:

- `XGeom_eq_closedForm`
  Derives the paper formula `X = 1/A - psi'^2/B`.
- `unitNormalCov_normSq_eq_one`
  Checks normalization of the geometric unit normal.
- `XGeom_eq_legacy_XInvariant`
  Bridges the new geometry layer to the legacy artifact for `X`.
- `deSitterPG_X_eq_one_from_geometry`
  Reobtains the de Sitter PG kinematic check from the geometric definitions.
- `leafRadialExtrinsic_closedForm`
  Gives the radial leaf-basis extrinsic-curvature component in closed form.
- `leafThetaExtrinsic_closedForm`
- `leafPhiExtrinsic_closedForm`
- `leafK2Geom_eq_leafClosedForm`
  Identifies the geometric leaf-basis contraction with the explicit rational
  closed form.
- `leafClosedForm_eq_K2_general`
  Identifies that closed form with the legacy `K2_general`.
- `leafK2Geom_eq_K2_general`
- `K2_general_eq_from_geometry`
  Final `WF1` bridge theorem: the stored `K2_general` is now reachable from the
  geometric construction.
- `ricciScalar_eq_closedForm`
  Gives the explicit closed `R[A,B]` expression used by the paper.
- `ricciScalar_schwarzschild_eq_zero`
  Recovers Ricci-flatness for the Schwarzschild specialization.
- `ricciScalar_deSitter_eq_neg_twelve_mul_sq`
  Recovers the static-patch de Sitter value with the repo sign convention.

## Techniques Used

- Coordinate-level tensor encoding on `Fin 4` rather than an abstract manifold
  library.
- Explicit metric and inverse-metric definitions for the spherical ansatz.
- Explicit Christoffel-symbol formulas only for the components needed by the
  foliation problem.
- Projection-based definition of `K_{mu nu}` rather than starting from a stored
  closed formula.
- Leaf-adapted basis contraction to reduce the final `K^2` proof to a controlled
  set of component identities.
- Compatibility lemmas that connect the new geometry namespace to the legacy
  sanity-check artifact.

## Internal Logical Workflow

The internal proof pipeline is:

1. define the metric ansatz and its inverse;
2. define `Theta = t + psi(r)` and derive `XGeom`;
3. define and normalize the unit normal;
4. define the induced metric/projector;
5. build the needed Levi-Civita data;
6. define projected `nabla u` and angular extrinsic-curvature components;
7. move to a leaf-adapted basis;
8. construct `leafK2Geom`;
9. prove `leafK2Geom_eq_leafClosedForm`;
10. identify the result with `K2_general`.

This is the key logical route later worth summarizing in `main.tex`.

## What Is Already Closed

- `WF1` is closed for the `K^2` geometry bridge.
- The geometric derivation now reaches the stored `K2_general` through
  theorem-level lemmas instead of relying on it as a black box.
- The folder now also contains a dedicated Ricci-scalar package with the
  paper-facing closed form and the standard Schwarzschild/de Sitter checks.
- The static-limit and de Sitter PG sanity checks are now connected to this
  geometry layer rather than standing only on legacy formulas.

## What Is Still Open

- `RicciScalar.lean` is currently coordinate-formula level rather than a full
  curvature derivation from `christoffel`.
- The explicit `R[A,B]` formula is now formalized, but the current module does
  not yet derive the Ricci tensor directly from a first-principles curvature
  operator built on the existing connection layer.
- `StaticSanityCheck/K2General.lean` still exists as a legacy foundational file;
  the checklist still treats the full downgrade to a purely derived artifact as
  future work.
- The tensor encoding is intentionally local to spherical symmetry and is not
  yet abstracted for wider reuse.

## How To Cite This Block In main.tex

Useful paper-editing phrasing from this folder is:

- Lean now certifies the spherical-symmetry derivation of `X` from
  `g^{mu nu} d_mu Theta d_nu Theta`.
- Lean now certifies the bridge from first-principles geometric definitions of
  `K_{mu nu}` and `K^2` to the stored closed expression `K2_general`.
- Lean now certifies a dedicated Ricci-scalar package for the spherical ansatz,
  including the explicit closed form and Schwarzschild Ricci-flatness.
- The geometry-side future work is now narrow:
  deriving the Ricci package directly from the connection layer and fully
  downgrading the legacy `K2General` artifact.
