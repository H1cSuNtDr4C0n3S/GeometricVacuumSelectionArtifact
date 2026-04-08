import Mathlib.Tactic

import StaticSanityCheck.Variational.RatioVariation

namespace StaticSanityCheck.Variational

set_option autoImplicit false
noncomputable section

/--
Abstract first-order indicator/shape-variation data.

This packages the paper-level content of a first-order boundary displacement
`xi` together with the induced boundary injection densities `b0`, `b1`,
without pretending to have already formalized the full distributional identity
`dchi = rho * delta(boundary)`.
-/
structure FirstOrderShapeVariation (theta : Type*) where
  xi : theta → Real
  b0 : theta → Real
  b1 : theta → Real

/--
Abstract second-order indicator/shape-variation data.

This extends the first-order boundary displacement layer by adding:
- `sigma`, the second-order normal displacement coefficient;
- `b0Prime`, `b1Prime`, abstract placeholders for the derivative-type boundary
  coefficients induced by the `delta'(boundary)` part of `delta^2 chi`.

The goal is to capture the paper structure of equation `eq:dchi_second`
without pretending to have already formalized a full distribution theory.
-/
structure SecondOrderShapeVariation (theta : Type*) extends FirstOrderShapeVariation theta where
  sigma : theta → Real
  b0Prime : theta → Real
  b1Prime : theta → Real

/--
Abstract first-order covariant indicator-density data.

This packages the local ingredients appearing in the paper covariant formulas:
`mu`, `chi`, `K2` and their first variations, without introducing a full
distributional or manifold-level implementation.
-/
structure CovariantIndicatorFirstVariation (theta : Type*) where
  mu : theta → Real
  chi : theta → Real
  K2 : theta → Real
  deltaMu : theta → Real
  deltaChi : theta → Real
  deltaK2 : theta → Real

/-- Local density `mu * chi` underlying the denominator channel. -/
def i0Density {theta : Type*} (C : CovariantIndicatorFirstVariation theta) (theta0 : theta) :
    Real :=
  C.mu theta0 * C.chi theta0

/-- Local density `mu * chi * K2` underlying the numerator channel. -/
def i1Density {theta : Type*} (C : CovariantIndicatorFirstVariation theta) (theta0 : theta) :
    Real :=
  C.mu theta0 * C.chi theta0 * C.K2 theta0

/--
First-order variation density matching the paper formula
`delta(mu * chi) = chi * delta mu + mu * delta chi`.
-/
def deltaI0Density {theta : Type*} (C : CovariantIndicatorFirstVariation theta) (theta0 : theta) :
    Real :=
  C.chi theta0 * C.deltaMu theta0 + C.mu theta0 * C.deltaChi theta0

/--
First-order variation density matching the paper formula
`delta(mu * chi * K2) = chi * K2 * delta mu + chi * mu * delta K2 + mu * K2 * delta chi`.
-/
def deltaI1Density {theta : Type*} (C : CovariantIndicatorFirstVariation theta) (theta0 : theta) :
    Real :=
  C.chi theta0 * C.K2 theta0 * C.deltaMu theta0 +
    C.chi theta0 * C.mu theta0 * C.deltaK2 theta0 +
    C.mu theta0 * C.K2 theta0 * C.deltaChi theta0

/-- Bulk density piece in the `I0` channel. -/
def bulkI0Density {theta : Type*} (C : CovariantIndicatorFirstVariation theta) (theta0 : theta) :
    Real :=
  C.chi theta0 * C.deltaMu theta0

/-- Boundary density piece in the `I0` channel. -/
def boundaryI0Density {theta : Type*}
    (C : CovariantIndicatorFirstVariation theta) (theta0 : theta) : Real :=
  C.mu theta0 * C.deltaChi theta0

/-- Bulk density piece in the `I1` channel. -/
def bulkI1Density {theta : Type*} (C : CovariantIndicatorFirstVariation theta) (theta0 : theta) :
    Real :=
  C.chi theta0 * C.K2 theta0 * C.deltaMu theta0 +
    C.chi theta0 * C.mu theta0 * C.deltaK2 theta0

/-- Boundary density piece in the `I1` channel. -/
def boundaryI1Density {theta : Type*}
    (C : CovariantIndicatorFirstVariation theta) (theta0 : theta) : Real :=
  C.mu theta0 * C.K2 theta0 * C.deltaChi theta0

/--
Bridge from the covariant indicator-density layer to the existing run-1
`FirstVariationSplit` scaffold.
-/
def toFirstVariationSplitFromCovariantIndicator {theta : Type*}
    (C : CovariantIndicatorFirstVariation theta) : FirstVariationSplit theta where
  dI0Bulk := bulkI0Density C
  dI0Boundary := boundaryI0Density C
  dI1Bulk := bulkI1Density C
  dI1Boundary := boundaryI1Density C

/--
Forget the second-order data and recover the existing first-order shape layer.
-/
def toFirstOrderShapeVariation {theta : Type*}
    (S : SecondOrderShapeVariation theta) : FirstOrderShapeVariation theta where
  xi := S.xi
  b0 := S.b0
  b1 := S.b1

/--
First-order boundary contribution to `I0` induced by the shape data.
This is the abstract theorem-level analogue of `delta I0^∂D = b0 * xi`.
-/
def indicatorBoundaryI0 {theta : Type*} (S : FirstOrderShapeVariation theta) (theta0 : theta) :
    Real :=
  S.b0 theta0 * S.xi theta0

/--
First-order boundary contribution to `I1` induced by the shape data.
This is the abstract theorem-level analogue of `delta I1^∂D = b1 * xi`.
-/
def indicatorBoundaryI1 {theta : Type*} (S : FirstOrderShapeVariation theta) (theta0 : theta) :
    Real :=
  S.b1 theta0 * S.xi theta0

/--
`sigma * delta(boundary)` piece of the second-order indicator variation.

This is the theorem-level abstract counterpart of the first term in
paper equation `eq:dchi_second`.
-/
def secondOrderIndicatorDeltaPiece {theta : Type*}
    (sigma boundaryDelta : theta → Real) (theta0 : theta) : Real :=
  sigma theta0 * boundaryDelta theta0

/--
`xi^2 * delta'(boundary)` piece of the second-order indicator variation.

This is the theorem-level abstract counterpart of the second term in
paper equation `eq:dchi_second`.
-/
def secondOrderIndicatorDeltaPrimePiece {theta : Type*}
    (xi boundaryDeltaPrime : theta → Real) (theta0 : theta) : Real :=
  xi theta0 ^ 2 * boundaryDeltaPrime theta0

/--
Abstract second-order boundary kernel
`sigma * delta(boundary) + xi^2 * delta'(boundary)`.

This packages the paper identity `delta^2 chi = sigma delta + rho^2 delta'`,
with the existing first-order displacement `xi` playing the role of `rho`.
-/
def secondOrderIndicatorBoundaryKernel {theta : Type*}
    (xi sigma boundaryDelta boundaryDeltaPrime : theta → Real) (theta0 : theta) : Real :=
  secondOrderIndicatorDeltaPiece sigma boundaryDelta theta0 +
    secondOrderIndicatorDeltaPrimePiece xi boundaryDeltaPrime theta0

/--
Second-order boundary contribution to `I0` induced by the shape data.

This is the abstract theorem-level analogue of inserting `delta^2 chi` into the
`I0` channel, with separate `delta(boundary)` and `delta'(boundary)` pieces.
-/
def indicatorSecondBoundaryI0 {theta : Type*}
    (S : SecondOrderShapeVariation theta) (theta0 : theta) : Real :=
  secondOrderIndicatorBoundaryKernel S.xi S.sigma S.b0 S.b0Prime theta0

/--
Second-order boundary contribution to `I1` induced by the shape data.

This is the abstract theorem-level analogue of inserting `delta^2 chi` into the
`I1` channel, with separate `delta(boundary)` and `delta'(boundary)` pieces.
-/
def indicatorSecondBoundaryI1 {theta : Type*}
    (S : SecondOrderShapeVariation theta) (theta0 : theta) : Real :=
  secondOrderIndicatorBoundaryKernel S.xi S.sigma S.b1 S.b1Prime theta0

/--
Boundary mismatch coefficient multiplying the `sigma * delta(boundary)` piece
in the constrained second-order channel.
-/
def secondOrderBoundaryConstraintInjection {theta : Type*} (K0 : Real)
    (S : SecondOrderShapeVariation theta) (theta0 : theta) : Real :=
  S.b1 theta0 - K0 ^ 2 * S.b0 theta0

/--
Boundary mismatch coefficient multiplying the `xi^2 * delta'(boundary)` piece
in the constrained second-order channel.
-/
def secondOrderBoundaryConstraintPrimeInjection {theta : Type*} (K0 : Real)
    (S : SecondOrderShapeVariation theta) (theta0 : theta) : Real :=
  S.b1Prime theta0 - K0 ^ 2 * S.b0Prime theta0

/--
Second-order boundary contribution to the constrained combination
`I1 - K0^2 I0`.
-/
def indicatorSecondBoundaryConstraint {theta : Type*} (K0 : Real)
    (S : SecondOrderShapeVariation theta) (theta0 : theta) : Real :=
  indicatorSecondBoundaryI1 S theta0 - K0 ^ 2 * indicatorSecondBoundaryI0 S theta0

/--
Attach the indicator-induced boundary terms to arbitrary bulk variation data.
This bridges the run-2 shape layer back to the run-1 first-variation scaffold.
-/
def toFirstVariationSplit {theta : Type*} (S : FirstOrderShapeVariation theta)
    (dI0Bulk dI1Bulk : theta → Real) : FirstVariationSplit theta where
  dI0Bulk := dI0Bulk
  dI0Boundary := indicatorBoundaryI0 S
  dI1Bulk := dI1Bulk
  dI1Boundary := indicatorBoundaryI1 S

/-- Exact first-order indicator boundary formula for `I0`. -/
theorem indicatorBoundaryI0_eq_injection_mul_displacement {theta : Type*}
    (S : FirstOrderShapeVariation theta) (theta0 : theta) :
    indicatorBoundaryI0 S theta0 = S.b0 theta0 * S.xi theta0 := by
  rfl

/-- Exact first-order indicator boundary formula for `I1`. -/
theorem indicatorBoundaryI1_eq_injection_mul_displacement {theta : Type*}
    (S : FirstOrderShapeVariation theta) (theta0 : theta) :
    indicatorBoundaryI1 S theta0 = S.b1 theta0 * S.xi theta0 := by
  rfl

/--
Forgetting the second-order data recovers the original first-order boundary
term in the `I0` channel.
-/
theorem toFirstOrderShapeVariation_indicatorBoundaryI0_eq_injection_mul_displacement
    {theta : Type*} (S : SecondOrderShapeVariation theta) (theta0 : theta) :
    indicatorBoundaryI0 (toFirstOrderShapeVariation S) theta0 = S.b0 theta0 * S.xi theta0 := by
  rfl

/--
Forgetting the second-order data recovers the original first-order boundary
term in the `I1` channel.
-/
theorem toFirstOrderShapeVariation_indicatorBoundaryI1_eq_injection_mul_displacement
    {theta : Type*} (S : SecondOrderShapeVariation theta) (theta0 : theta) :
    indicatorBoundaryI1 (toFirstOrderShapeVariation S) theta0 = S.b1 theta0 * S.xi theta0 := by
  rfl

/--
Explicit second-order indicator kernel formula.

This is the theorem-level abstract counterpart of paper equation
`eq:dchi_second`.
-/
theorem secondOrderIndicatorBoundaryKernel_eq_sigma_mul_delta_add_xi_sq_mul_deltaPrime
    {theta : Type*} (xi sigma boundaryDelta boundaryDeltaPrime : theta → Real) (theta0 : theta) :
    secondOrderIndicatorBoundaryKernel xi sigma boundaryDelta boundaryDeltaPrime theta0 =
      sigma theta0 * boundaryDelta theta0 + xi theta0 ^ 2 * boundaryDeltaPrime theta0 := by
  rfl

/--
Exact second-order boundary formula for `I0`.

This packages the two pieces corresponding to `sigma * delta(boundary)` and
`xi^2 * delta'(boundary)`.
-/
theorem indicatorSecondBoundaryI0_eq_sigma_mul_b0_add_xi_sq_mul_b0Prime
    {theta : Type*} (S : SecondOrderShapeVariation theta) (theta0 : theta) :
    indicatorSecondBoundaryI0 S theta0 =
      S.sigma theta0 * S.b0 theta0 + S.xi theta0 ^ 2 * S.b0Prime theta0 := by
  rfl

/--
Exact second-order boundary formula for `I1`.

This packages the two pieces corresponding to `sigma * delta(boundary)` and
`xi^2 * delta'(boundary)`.
-/
theorem indicatorSecondBoundaryI1_eq_sigma_mul_b1_add_xi_sq_mul_b1Prime
    {theta : Type*} (S : SecondOrderShapeVariation theta) (theta0 : theta) :
    indicatorSecondBoundaryI1 S theta0 =
      S.sigma theta0 * S.b1 theta0 + S.xi theta0 ^ 2 * S.b1Prime theta0 := by
  rfl

/--
Exact second-order boundary formula in the constrained channel.

This is the abstract theorem-level packaging of the second-order boundary
response induced by `delta^2 chi`.
-/
theorem indicatorSecondBoundaryConstraint_eq_sigma_mul_boundaryMismatch_add_xi_sq_mul_boundaryMismatchPrime
    {theta : Type*} (K0 : Real) (S : SecondOrderShapeVariation theta) (theta0 : theta) :
    indicatorSecondBoundaryConstraint K0 S theta0 =
      S.sigma theta0 * secondOrderBoundaryConstraintInjection K0 S theta0 +
        S.xi theta0 ^ 2 * secondOrderBoundaryConstraintPrimeInjection K0 S theta0 := by
  unfold indicatorSecondBoundaryConstraint secondOrderBoundaryConstraintInjection
    secondOrderBoundaryConstraintPrimeInjection
  rw [indicatorSecondBoundaryI1_eq_sigma_mul_b1_add_xi_sq_mul_b1Prime
    (S := S) (theta0 := theta0)]
  rw [indicatorSecondBoundaryI0_eq_sigma_mul_b0_add_xi_sq_mul_b0Prime
    (S := S) (theta0 := theta0)]
  ring

/--
Integrand-level product-rule identity for the denominator density.
This is the abstract theorem-level version of paper equation `delta(mu * chi)`.
-/
theorem deltaI0Density_eq_product_rule {theta : Type*}
    (C : CovariantIndicatorFirstVariation theta) (theta0 : theta) :
    deltaI0Density C theta0 =
      C.chi theta0 * C.deltaMu theta0 + C.mu theta0 * C.deltaChi theta0 := by
  rfl

/--
Integrand-level product-rule identity for the numerator density.
This is the abstract theorem-level version of paper equation
`delta(mu * chi * K2)`.
-/
theorem deltaI1Density_eq_product_rule {theta : Type*}
    (C : CovariantIndicatorFirstVariation theta) (theta0 : theta) :
    deltaI1Density C theta0 =
      C.chi theta0 * C.K2 theta0 * C.deltaMu theta0 +
        C.chi theta0 * C.mu theta0 * C.deltaK2 theta0 +
        C.mu theta0 * C.K2 theta0 * C.deltaChi theta0 := by
  rfl

/-- Exact bulk/boundary split of the denominator variation density. -/
theorem deltaI0Density_eq_bulk_add_boundary {theta : Type*}
    (C : CovariantIndicatorFirstVariation theta) (theta0 : theta) :
    deltaI0Density C theta0 = bulkI0Density C theta0 + boundaryI0Density C theta0 := by
  rfl

/-- Exact bulk/boundary split of the numerator variation density. -/
theorem deltaI1Density_eq_bulk_add_boundary {theta : Type*}
    (C : CovariantIndicatorFirstVariation theta) (theta0 : theta) :
    deltaI1Density C theta0 = bulkI1Density C theta0 + boundaryI1Density C theta0 := by
  unfold deltaI1Density bulkI1Density boundaryI1Density
  ring

/--
The covariant indicator-density split reproduces the expected total variation
in the existing run-1 scaffold for the `I0` channel.
-/
theorem toFirstVariationSplitFromCovariantIndicator_dI0_eq_densityVariation {theta : Type*}
    (C : CovariantIndicatorFirstVariation theta) (theta0 : theta) :
    dI0 (toFirstVariationSplitFromCovariantIndicator C) theta0 = deltaI0Density C theta0 := by
  rw [dI0_eq_bulk_add_boundary]
  exact (deltaI0Density_eq_bulk_add_boundary (C := C) (theta0 := theta0)).symm

/--
The covariant indicator-density split reproduces the expected total variation
in the existing run-1 scaffold for the `I1` channel.
-/
theorem toFirstVariationSplitFromCovariantIndicator_dI1_eq_densityVariation {theta : Type*}
    (C : CovariantIndicatorFirstVariation theta) (theta0 : theta) :
    dI1 (toFirstVariationSplitFromCovariantIndicator C) theta0 = deltaI1Density C theta0 := by
  rw [dI1_eq_bulk_add_boundary]
  exact (deltaI1Density_eq_bulk_add_boundary (C := C) (theta0 := theta0)).symm

/--
Boundary contribution to the normalized channel coming directly from the
covariant indicator-density boundary term.
-/
theorem deltaQBoundary_eq_boundaryDensityFormula_of_covariantIndicator {theta : Type*}
    (F : LeafFunctionals theta) (C : CovariantIndicatorFirstVariation theta) (theta0 : theta) :
    deltaQBoundary F (toFirstVariationSplitFromCovariantIndicator C) theta0 =
      (F.I0 theta0 * boundaryI1Density C theta0 - F.I1 theta0 * boundaryI0Density C theta0) /
        (F.I0 theta0) ^ 2 := by
  rfl

/--
The run-2 shape data induces the expected boundary contribution inside the
run-1 split object for `I0`.
-/
theorem toFirstVariationSplit_dI0Boundary_eq_indicatorBoundary {theta : Type*}
    (S : FirstOrderShapeVariation theta) (dI0Bulk dI1Bulk : theta → Real) (theta0 : theta) :
    (toFirstVariationSplit S dI0Bulk dI1Bulk).dI0Boundary theta0 =
      S.b0 theta0 * S.xi theta0 := by
  rfl

/--
The run-2 shape data induces the expected boundary contribution inside the
run-1 split object for `I1`.
-/
theorem toFirstVariationSplit_dI1Boundary_eq_indicatorBoundary {theta : Type*}
    (S : FirstOrderShapeVariation theta) (dI0Bulk dI1Bulk : theta → Real) (theta0 : theta) :
    (toFirstVariationSplit S dI0Bulk dI1Bulk).dI1Boundary theta0 =
      S.b1 theta0 * S.xi theta0 := by
  rfl

/--
Boundary contribution to the normalized channel produced by the first-order
shape data. This is the abstract compact formula
`delta Q|∂D = ((b1 I0 - b0 I1) / I0^2) * xi`.
-/
theorem deltaQBoundary_eq_compact_of_firstOrderShapeVariation {theta : Type*}
    (F : LeafFunctionals theta) (S : FirstOrderShapeVariation theta)
    (dI0Bulk dI1Bulk : theta → Real) (theta0 : theta) :
    deltaQBoundary F (toFirstVariationSplit S dI0Bulk dI1Bulk) theta0 =
      ((S.b1 theta0 * F.I0 theta0 - S.b0 theta0 * F.I1 theta0) / (F.I0 theta0) ^ 2) *
        S.xi theta0 := by
  unfold deltaQBoundary toFirstVariationSplit indicatorBoundaryI0 indicatorBoundaryI1
  ring

end

end StaticSanityCheck.Variational
