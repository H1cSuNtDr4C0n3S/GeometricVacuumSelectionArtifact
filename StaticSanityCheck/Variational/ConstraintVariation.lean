import Mathlib.MeasureTheory.Integral.Bochner.Basic
import Mathlib.Tactic

import StaticSanityCheck.Variational.ShapeDerivative
import StaticSanityCheck.Variational.Action

namespace StaticSanityCheck.Variational

open MeasureTheory

set_option autoImplicit false
noncomputable section

/--
Boundary mismatch density in the constrained channel.
This is the first-order shape-level coefficient `b1 - K0^2 b0`.
-/
def boundaryConstraintInjection {theta : Type*} (K0 : Real)
    (S : FirstOrderShapeVariation theta) (theta0 : theta) : Real :=
  S.b1 theta0 - K0 ^ 2 * S.b0 theta0

/--
Boundary contribution to `delta (I1 - K0^2 I0)` induced by the first-order
shape data.
-/
def inducedConstraintBoundary {theta : Type*} (K0 : Real)
    (S : FirstOrderShapeVariation theta) (theta0 : theta) : Real :=
  boundaryConstraintInjection K0 S theta0 * S.xi theta0

/--
Boundary-channel integrand of the non-local action variation.
This isolates the `lambda * deltaConstraintBoundary` piece from run 1.
-/
def nonlocalActionBoundaryIntegrand {theta : Type*} (K0 : Real)
    (lambdaFn : theta → Real) (deltaF : FirstVariationSplit theta) (theta0 : theta) : Real :=
  lambdaFn theta0 * deltaConstraintBoundary K0 deltaF theta0

/--
Total constrained variation density in the covariant indicator packaging.
This is the density-level analogue of `delta(I1 - K0^2 I0)`.
-/
def deltaConstraintDensity {theta : Type*} (K0 : Real)
    (C : CovariantIndicatorFirstVariation theta) (theta0 : theta) : Real :=
  deltaI1Density C theta0 - K0 ^ 2 * deltaI0Density C theta0

/-- Bulk constrained variation density in the covariant indicator packaging. -/
def bulkConstraintDensity {theta : Type*} (K0 : Real)
    (C : CovariantIndicatorFirstVariation theta) (theta0 : theta) : Real :=
  bulkI1Density C theta0 - K0 ^ 2 * bulkI0Density C theta0

/-- Boundary constrained variation density in the covariant indicator packaging. -/
def boundaryConstraintDensity {theta : Type*} (K0 : Real)
    (C : CovariantIndicatorFirstVariation theta) (theta0 : theta) : Real :=
  boundaryI1Density C theta0 - K0 ^ 2 * boundaryI0Density C theta0

/-- Exact first-order boundary formula in the constrained channel. -/
theorem deltaConstraintBoundary_eq_boundaryMismatch_mul_displacement {theta : Type*}
    (K0 : Real) (S : FirstOrderShapeVariation theta)
    (dI0Bulk dI1Bulk : theta → Real) (theta0 : theta) :
    deltaConstraintBoundary K0 (toFirstVariationSplit S dI0Bulk dI1Bulk) theta0 =
      (S.b1 theta0 - K0 ^ 2 * S.b0 theta0) * S.xi theta0 := by
  unfold deltaConstraintBoundary toFirstVariationSplit indicatorBoundaryI0 indicatorBoundaryI1
  ring

/--
Repackaging of the constrained boundary term using the dedicated
`inducedConstraintBoundary` definition.
-/
theorem deltaConstraintBoundary_eq_inducedConstraintBoundary {theta : Type*}
    (K0 : Real) (S : FirstOrderShapeVariation theta)
    (dI0Bulk dI1Bulk : theta → Real) (theta0 : theta) :
    deltaConstraintBoundary K0 (toFirstVariationSplit S dI0Bulk dI1Bulk) theta0 =
      inducedConstraintBoundary K0 S theta0 := by
  unfold inducedConstraintBoundary
  exact deltaConstraintBoundary_eq_boundaryMismatch_mul_displacement
    (K0 := K0) (S := S) (dI0Bulk := dI0Bulk) (dI1Bulk := dI1Bulk) (theta0 := theta0)

/-- Exact bulk/boundary split of the constrained variation density. -/
theorem deltaConstraintDensity_eq_bulk_add_boundary {theta : Type*}
    (K0 : Real) (C : CovariantIndicatorFirstVariation theta) (theta0 : theta) :
    deltaConstraintDensity K0 C theta0 =
      bulkConstraintDensity K0 C theta0 + boundaryConstraintDensity K0 C theta0 := by
  unfold deltaConstraintDensity bulkConstraintDensity boundaryConstraintDensity
    deltaI0Density deltaI1Density bulkI0Density bulkI1Density boundaryI0Density boundaryI1Density
  ring

/--
The covariant indicator-density packaging reproduces the existing constrained
variation in the run-1 scaffold.
-/
theorem deltaConstraint_eq_densityVariation_of_covariantIndicator {theta : Type*}
    (K0 : Real) (C : CovariantIndicatorFirstVariation theta) (theta0 : theta) :
    deltaConstraint K0 (toFirstVariationSplitFromCovariantIndicator C) theta0 =
      deltaConstraintDensity K0 C theta0 := by
  unfold deltaConstraint deltaConstraintDensity
  rw [toFirstVariationSplitFromCovariantIndicator_dI1_eq_densityVariation
    (C := C) (theta0 := theta0)]
  rw [toFirstVariationSplitFromCovariantIndicator_dI0_eq_densityVariation
    (C := C) (theta0 := theta0)]

/--
The boundary part of the constrained variation is exactly the boundary density
piece induced by the covariant indicator split.
-/
theorem deltaConstraintBoundary_eq_boundaryConstraintDensity_of_covariantIndicator {theta : Type*}
    (K0 : Real) (C : CovariantIndicatorFirstVariation theta) (theta0 : theta) :
    deltaConstraintBoundary K0 (toFirstVariationSplitFromCovariantIndicator C) theta0 =
      boundaryConstraintDensity K0 C theta0 := by
  rfl

/--
Boundary-channel integrand formula induced by the first-order shape data.
This is the abstract theorem-level analogue of the paper boundary contribution
`lambda(theta) (delta I1^∂D - K0^2 delta I0^∂D)`.
-/
theorem nonlocalActionBoundaryIntegrand_eq_lambda_boundaryMismatch_mul_displacement
    {theta : Type*} (K0 : Real) (lambdaFn : theta → Real)
    (S : FirstOrderShapeVariation theta)
    (dI0Bulk dI1Bulk : theta → Real) (theta0 : theta) :
    nonlocalActionBoundaryIntegrand K0 lambdaFn
        (toFirstVariationSplit S dI0Bulk dI1Bulk) theta0 =
      lambdaFn theta0 * (S.b1 theta0 - K0 ^ 2 * S.b0 theta0) * S.xi theta0 := by
  unfold nonlocalActionBoundaryIntegrand
  rw [deltaConstraintBoundary_eq_boundaryMismatch_mul_displacement
    (K0 := K0) (S := S) (dI0Bulk := dI0Bulk) (dI1Bulk := dI1Bulk) (theta0 := theta0)]
  ring

/--
Integrated boundary-channel formula for the non-local action variation under
the run-2 shape data.
-/
theorem nonlocalActionBoundaryChannel_eq_shapeIntegral {theta : Type*} [MeasurableSpace theta]
    (nu : Measure theta) (K0 : Real) (lambdaFn : theta → Real)
    (S : FirstOrderShapeVariation theta)
    (dI0Bulk dI1Bulk : theta → Real) :
    (∫ theta0,
        nonlocalActionBoundaryIntegrand K0 lambdaFn
          (toFirstVariationSplit S dI0Bulk dI1Bulk) theta0 ∂nu) =
      ∫ theta0, lambdaFn theta0 * inducedConstraintBoundary K0 S theta0 ∂nu := by
  refine integral_congr_ae ?_
  exact Filter.Eventually.of_forall (fun theta0 => by
    rw [nonlocalActionBoundaryIntegrand_eq_lambda_boundaryMismatch_mul_displacement
      (K0 := K0) (lambdaFn := lambdaFn) (S := S)
      (dI0Bulk := dI0Bulk) (dI1Bulk := dI1Bulk) (theta0 := theta0)]
    unfold inducedConstraintBoundary boundaryConstraintInjection
    ring)

/--
Boundary-channel integrand formula in the covariant indicator-density
packaging.
-/
theorem nonlocalActionBoundaryIntegrand_eq_lambda_boundaryConstraintDensity_of_covariantIndicator
    {theta : Type*} (K0 : Real) (lambdaFn : theta → Real)
    (C : CovariantIndicatorFirstVariation theta) (theta0 : theta) :
    nonlocalActionBoundaryIntegrand K0 lambdaFn
        (toFirstVariationSplitFromCovariantIndicator C) theta0 =
      lambdaFn theta0 * boundaryConstraintDensity K0 C theta0 := by
  rfl

end

end StaticSanityCheck.Variational
