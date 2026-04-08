# WF5 Perturbative Traceability

This note records the final `WF5` perturbative ownership split after the
run-1 foundation pass, the run-2 Barnes-Rivers / inversion pass, the run-3
frozen-scalar / spin-coefficient / stability pass, and the run-4 closure pass.

Scope rule:

- `WF5` owns the perturbative algebraic backbone cited in
  `Paper/main.tex:920-949`, especially the normalized-channel second variation
  appendix `app:secondvar` and the isotropic Barnes-Rivers appendix `app:BR`.
- The theorem-level perturbative layer now landed in Lean includes:
  exact `q1` / `q2`, the abstract and first-principles quadratic non-local
  kernel packages, the Barnes-Rivers projector package, the closed-form
  isotropic inverse operator, the frozen-scalar elimination formulas, the
  covariant-to-spin coefficient package, the explicit ADM-style metric / Theta
  mode dictionary, and the exact tensor / vector / scalar dispersion algebra.
- Numerical scans, residual logs, EFT proxy benchmarking, and any non-theorem-
  level explicit gauge-fixing derivation remain external by design.

Status labels:

- `lean_closed_elsewhere`: theorem-level content already closed in a different
  workflow and only referenced here.
- `lean_closed`: theorem-level content closed in the current Lean repo.
- `lean_later`: genuine `WF5` Lean target for a later perturbative run.
- `external_numeric`: numerical or EFT-proxy material intentionally kept
  external to Lean.
- `external_support`: supporting external derivation that is not promoted to
  theorem-level Lean closure.

## Notebook Mapping

| Notebook | Status | Lean owner / note |
| --- | --- | --- |
| `00_Tensor_Channel_IR_Stability` | `lean_closed` | `StaticSanityCheck/Perturbative/SpinCoefficients.lean`, `StaticSanityCheck/Perturbative/Stability.lean` |
| `01_Scalar_Mixing_Stability_Matrix` | `lean_closed` | `StaticSanityCheck/Perturbative/FrozenScalar.lean`, `StaticSanityCheck/Perturbative/Stability.lean` |
| `02_Frozen_Scalar_Reduction` | `lean_closed` | `StaticSanityCheck/Perturbative/FrozenScalar.lean` |
| `03_FRW_Scalar_Constraint_Freeze_Map` | `lean_closed_elsewhere` | closed via `WF4` in `StaticSanityCheck/Cosmology/LinearizedConstraint.lean` |
| `04_Covariant_Ratio_Second_Variation` | `lean_closed` | `StaticSanityCheck/Perturbative/SecondVariation.lean` |
| `05_Nonlocal_Quadratic_Mixing_Kernel` | `lean_closed` | `StaticSanityCheck/Perturbative/QuadraticKernel.lean` |
| `06_Second_Order_Boundary_Shape_Derivative` | `lean_closed_elsewhere` | closed via `WF3` in `StaticSanityCheck/Variational/ShapeDerivative.lean` |
| `07_Spin_Projector_Quadratic_Operator` | `lean_closed` | `StaticSanityCheck/Perturbative/BarnesRivers.lean` |
| `08_Covariant_To_Spin_Coefficients_Map` | `lean_closed` | `StaticSanityCheck/Perturbative/SpinCoefficients.lean` |
| `09_Vector_Sector_Full_Stability_Map` | `lean_closed` | `StaticSanityCheck/Perturbative/Stability.lean` |
| `10_First_Principles_abAB_Map` | `lean_closed` | `StaticSanityCheck/Perturbative/QuadraticKernel.lean` |
| `11_Explicit_Metric_Theta_Mode_Dictionary` | `lean_closed` | `StaticSanityCheck/Perturbative/SpinCoefficients.lean`; run 4 lands the explicit ADM `m`, `c`, `p`, `k0`, `K2` package and its bridge into notebook `10` |
| `12_Full4D_Spin_Projector_Inversion` | `lean_closed` | `StaticSanityCheck/Perturbative/BarnesRivers.lean`, `StaticSanityCheck/Perturbative/Inversion.lean` |
| `13_Full_Spectrum_Dispersion_Residues` | `lean_closed` | `StaticSanityCheck/Perturbative/Stability.lean` |
| `14_Full4D_Covariant_GaugeFixed_Coefficients` | `lean_closed` | theorem-level coefficient formulas and the total operator identity are in `StaticSanityCheck/Perturbative/SpinCoefficients.lean`; any fully explicit gauge-fixing derivation not proved in Lean remains `external_support` by design |
| `15_EFT_Validity_Scales_Proxy` | `external_numeric` | EFT validity proxy, benchmark windows, and strong-coupling diagnostics remain external |

## What Is Now Closed In Lean

- `Paper/main.tex:1448-1478` is represented theorem-level by
  `StaticSanityCheck/Perturbative/SecondVariation.lean`:
  exact `q1`, exact `q2`, the branch formulas, and conservative `O(1 / I0)`
  suppression statements for both normalized perturbative channels.
- `Paper/main.tex:1479-1480` is represented theorem-level by
  `StaticSanityCheck/Perturbative/QuadraticKernel.lean`:
  the abstract two-field non-local kernel derived from `q2`, plus the
  first-principles notebook `10` bridge
  `FirstPrinciplesABInput -> {a, b, A, B} -> qKernel`.
- `Paper/main.tex:1485-1498` is represented theorem-level by
  `StaticSanityCheck/Perturbative/BarnesRivers.lean`:
  the abstract Barnes-Rivers projector basis, the isotropic decomposition
  package, the scalar-block determinant, the key projector identities, and the
  no-mixing split between the tensor / vector sectors and the scalar block.
- `Paper/main.tex:1499-1505` is represented theorem-level by
  `StaticSanityCheck/Perturbative/Inversion.lean`:
  the closed-form isotropic inverse operator, with explicit left and right
  inverse theorems under the paper non-degeneracy hypotheses
  `c2 != 0`, `c1 != 0`, `det S != 0`.
- The frozen-scalar reduction formulas from notebook `02` are represented
  theorem-level by `StaticSanityCheck/Perturbative/FrozenScalar.lean`:
  the exact auxiliary solution, reduced kinetic / gradient formulas, the UV
  gradient formula, and positivity criteria written as exact Schur-complement
  inequalities.
- The covariant-to-spin coefficient map from notebook `08` and the explicit
  ADM-style metric / Theta dictionary from notebook `11` are represented
  theorem-level by `StaticSanityCheck/Perturbative/SpinCoefficients.lean`:
  exact formulas for `c2`, `c1`, `cs`, `cw`, `cm`, the total coefficient
  identity `cTot = l + g + cNL`, the explicit dictionary
  `mMode`, `cMode`, `pMode`, `k0`, `K2Kernel`, and the exact bridge theorem
  feeding notebook `10`.
- The tensor / vector / scalar stability algebra from
  `Paper/main.tex:927-944` and the supplementary notebook `13` dispersion layer
  are represented theorem-level by `StaticSanityCheck/Perturbative/Stability.lean`:
  `c_T^2 = F_T / G_T`, `c_V^2 = g1 / c1`, the mass-augmented tensor / vector
  dispersion formulas, the scalar polynomial
  `det[x K_s - (q^2 G_s + M_s)]`, its trace / determinant / discriminant
  package, exact root sum / product laws, decoupling factorization, pole
  residue identities, and the exact zero-mass UV bridge back to
  `K_s^{-1} G_s`.
- The second-order boundary-shape ingredient used by the appendix story is not
  re-opened here; it remains owned by `WF3` in
  `StaticSanityCheck/Variational/ShapeDerivative.lean`.
- The FRW frozen-scalar statement is not re-opened here; it remains owned by
  `WF4` in `StaticSanityCheck/Cosmology/LinearizedConstraint.lean`.

## What Remains External By Design

- notebook `14_Full4D_Covariant_GaugeFixed_Coefficients`:
  the theorem-level coefficient package is in Lean, but any end-to-end explicit
  derivation of the gauge-fixing contribution from `F_mu`, `G`, or an
  equivalent covariant source remains `external_support`;
- notebook `15_EFT_Validity_Scales_Proxy`:
  EFT validity windows, strong-coupling proxies, and benchmark cutoffs remain
  `external_numeric`;
- BRST / Faddeev-Popov gauge-independence proofs of physical residues remain
  outside `WF5` scope;
- UV completion and observational cosmological perturbation pipelines remain
  outside `WF5` scope.

## Conservative Status Decision

`WF5` is now closed in the paper-faithful perturbative algebraic scope.

Reason:

- the normalized second-variation backbone is in Lean;
- the abstract and first-principles quadratic-kernel algebra is in Lean;
- the Barnes-Rivers projector and inversion layer is in Lean;
- the frozen-scalar elimination, covariant-to-spin coefficient package, and
  explicit ADM mode dictionary are in Lean;
- the tensor / vector / scalar dispersion algebra, including the symbolic
  mass-augmented scalar block and residue identities, is in Lean;
- what remains outside Lean is already external by design rather than a missing
  theorem-level perturbative blocker.
