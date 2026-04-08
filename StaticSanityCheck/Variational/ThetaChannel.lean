import Mathlib.MeasureTheory.Integral.Bochner.Basic
import Mathlib.Tactic

import StaticSanityCheck.Variational.ConstraintVariation

namespace StaticSanityCheck.Variational

open MeasureTheory

set_option autoImplicit false
noncomputable section

/--
Abstract source data for the Theta/scalar channel.

This packages only the ingredients needed for the paper formulas
`eq:deltaK2_kernel_general`, `eq:Jnl_def_general`, and
`eq:scalar_channel_general`, without pretending to have already formalized the
full functional derivatives with respect to `Theta(x)`.

The intended reading is:
- `sqrtNegG x` models the local normalization factor `sqrt(-g(x))`;
- `bulkI0ThetaKernel` is the abstract bulk kernel for `delta I0 / delta Theta`;
- `piThetaK2` is the `Pi^(K2)_Theta` contribution coming from `delta K2`;
- `mu` and `deltaChiTheta` provide the shape-derived boundary package
  `mu * deltaChiTheta` coming from the covariant indicator variation.
-/
structure ThetaChannelSourceData (theta x : Type*) where
  sqrtNegG : x -> Real
  K2 : theta -> Real
  chiMu : theta -> x -> Real
  bulkI0ThetaKernel : theta -> x -> Real
  piThetaK2 : theta -> x -> Real
  mu : theta -> x -> Real
  deltaChiTheta : theta -> x -> Real

/--
Bulk Theta-channel kernel in the `I0` sector.

This is kept abstract on purpose: the run does not pretend to derive the full
bulk functional derivative `delta I0 / delta Theta(x)`.
-/
def deltaI0BulkThetaKernel {theta x : Type*}
    (S : ThetaChannelSourceData theta x) (theta0 : theta) (x0 : x) : Real :=
  S.bulkI0ThetaKernel theta0 x0

/--
Paper-style effective bulk scalar kernel in the constrained channel.

This isolates the Theta-channel counterpart of the metric bulk packaging:
the constrained bulk source is driven by `(K2 - K0^2) * delta I0/dTheta`
together with the dedicated `Pi^(K2)_Theta` term.
-/
def effectiveBulkThetaKernel {theta x : Type*}
    (K0 : Real) (S : ThetaChannelSourceData theta x) (theta0 : theta) (x0 : x) : Real :=
  (S.K2 theta0 - K0 ^ 2) * deltaI0BulkThetaKernel S theta0 x0 +
    S.chiMu theta0 x0 * S.piThetaK2 theta0 x0

/--
Covariant-indicator first-variation package for the Theta boundary channel at a
fixed spacetime probe `x0`.
-/
def toCovariantIndicatorFirstVariationOfThetaBoundary {theta x : Type*}
    (S : ThetaChannelSourceData theta x) (x0 : x) :
    CovariantIndicatorFirstVariation theta where
  mu := fun theta0 => S.mu theta0 x0
  chi := fun _ => 0
  K2 := S.K2
  deltaMu := fun _ => 0
  deltaChi := fun theta0 => S.deltaChiTheta theta0 x0
  deltaK2 := fun _ => 0

/-- Shape-derived boundary Theta-channel kernel in the `I0` sector. -/
def deltaI0BoundaryThetaKernel {theta x : Type*}
    (S : ThetaChannelSourceData theta x) (theta0 : theta) (x0 : x) : Real :=
  boundaryI0Density (toCovariantIndicatorFirstVariationOfThetaBoundary S x0) theta0

/-- Shape-derived boundary Theta-channel kernel in the `I1` sector. -/
def deltaI1BoundaryThetaKernel {theta x : Type*}
    (S : ThetaChannelSourceData theta x) (theta0 : theta) (x0 : x) : Real :=
  boundaryI1Density (toCovariantIndicatorFirstVariationOfThetaBoundary S x0) theta0

/--
Bulk Theta-channel kernel in the `I1` sector.

This is the honest theorem-level packaging of the `Pi^(K2)_Theta` contribution
from paper equation `eq:deltaK2_kernel_general`:

`delta I1^bulk / delta Theta = K2 * delta I0^bulk / delta Theta + chi mu Pi^(K2)_Theta`.
-/
def deltaI1BulkThetaKernel {theta x : Type*}
    (S : ThetaChannelSourceData theta x) (theta0 : theta) (x0 : x) : Real :=
  S.K2 theta0 * deltaI0BulkThetaKernel S theta0 x0 +
    S.chiMu theta0 x0 * S.piThetaK2 theta0 x0

/--
Constrained bulk Theta-channel kernel
`delta I1^bulk / delta Theta - K0^2 delta I0^bulk / delta Theta`.
-/
def deltaConstraintBulkThetaKernel {theta x : Type*}
    (K0 : Real) (S : ThetaChannelSourceData theta x) (theta0 : theta) (x0 : x) : Real :=
  deltaI1BulkThetaKernel S theta0 x0 - K0 ^ 2 * deltaI0BulkThetaKernel S theta0 x0

/--
Constrained boundary Theta-channel kernel induced by the indicator shape
variation.
-/
def effectiveBoundaryThetaKernel {theta x : Type*}
    (K0 : Real) (S : ThetaChannelSourceData theta x) (theta0 : theta) (x0 : x) : Real :=
  deltaI1BoundaryThetaKernel S theta0 x0 - K0 ^ 2 * deltaI0BoundaryThetaKernel S theta0 x0

/-- Total constrained Theta-channel kernel. -/
def deltaConstraintThetaKernel {theta x : Type*}
    (K0 : Real) (S : ThetaChannelSourceData theta x) (theta0 : theta) (x0 : x) : Real :=
  deltaConstraintBulkThetaKernel K0 S theta0 x0 + effectiveBoundaryThetaKernel K0 S theta0 x0

/--
Bulk leafwise integrand entering the non-local scalar source numerator.

This is the bulk piece of paper equation `eq:Jnl_def_general`.
-/
def nonlocalScalarBulkSourceIntegrand {theta x : Type*}
    (K0 : Real) (lambdaFn : theta -> Real) (S : ThetaChannelSourceData theta x)
    (x0 : x) (theta0 : theta) : Real :=
  lambdaFn theta0 * deltaConstraintBulkThetaKernel K0 S theta0 x0

/--
Boundary leafwise integrand entering the non-local scalar source numerator.

This is the shape-derived boundary piece of paper equation `eq:Jnl_def_general`.
-/
def nonlocalScalarBoundarySourceIntegrand {theta x : Type*}
    (K0 : Real) (lambdaFn : theta -> Real) (S : ThetaChannelSourceData theta x)
    (x0 : x) (theta0 : theta) : Real :=
  lambdaFn theta0 * effectiveBoundaryThetaKernel K0 S theta0 x0

/-- Total leafwise integrand entering the non-local scalar source numerator. -/
def nonlocalScalarSourceIntegrand {theta x : Type*}
    (K0 : Real) (lambdaFn : theta -> Real) (S : ThetaChannelSourceData theta x)
    (x0 : x) (theta0 : theta) : Real :=
  lambdaFn theta0 * deltaConstraintThetaKernel K0 S theta0 x0

/--
Bulk non-local scalar source `J_NL^bulk`.

The factor `(sqrtNegG x)^(-1)` is the abstract stand-in for the paper
normalization `1 / sqrt(-g(x))`.
-/
def nonlocalScalarBulkSource {theta x : Type*} [MeasurableSpace theta]
    (nu : Measure theta) (K0 : Real) (lambdaFn : theta -> Real)
    (S : ThetaChannelSourceData theta x) (x0 : x) : Real :=
  (S.sqrtNegG x0)⁻¹ * ∫ theta0, nonlocalScalarBulkSourceIntegrand K0 lambdaFn S x0 theta0 ∂nu

/-- Boundary non-local scalar source `J_NL^boundary`. -/
def nonlocalScalarBoundarySource {theta x : Type*} [MeasurableSpace theta]
    (nu : Measure theta) (K0 : Real) (lambdaFn : theta -> Real)
    (S : ThetaChannelSourceData theta x) (x0 : x) : Real :=
  (S.sqrtNegG x0)⁻¹ * ∫ theta0, nonlocalScalarBoundarySourceIntegrand K0 lambdaFn S x0 theta0 ∂nu

/--
Total non-local scalar source `J_NL`.

This is the theorem-level abstract analogue of paper equation
`eq:Jnl_def_general`.
-/
def nonlocalScalarSource {theta x : Type*} [MeasurableSpace theta]
    (nu : Measure theta) (K0 : Real) (lambdaFn : theta -> Real)
    (S : ThetaChannelSourceData theta x) (x0 : x) : Real :=
  (S.sqrtNegG x0)⁻¹ * ∫ theta0, nonlocalScalarSourceIntegrand K0 lambdaFn S x0 theta0 ∂nu

/--
Abstract scalar-channel residual.

This is the theorem-level packaging of paper equation
`alpha Box Theta + J_NL = 0`, without pretending to have formalized the full
differential operator behind `Box Theta`.
-/
def scalarChannelResidual {theta x : Type*} [MeasurableSpace theta]
    (nu : Measure theta) (alpha : Real) (boxThetaFn : x -> Real) (K0 : Real)
    (lambdaFn : theta -> Real) (S : ThetaChannelSourceData theta x) (x0 : x) : Real :=
  alpha * boxThetaFn x0 + nonlocalScalarSource nu K0 lambdaFn S x0

/--
Scalar-channel equation in the paper form `alpha BoxTheta + J_NL = 0`.

This is kept proposition-level so that the module stays honest about what is
theorem-level algebraic packaging versus what would require a fuller
PDE/distributional closure.
-/
def scalarChannelEquation {theta x : Type*} [MeasurableSpace theta]
    (nu : Measure theta) (alpha : Real) (boxThetaFn : x -> Real) (K0 : Real)
    (lambdaFn : theta -> Real) (S : ThetaChannelSourceData theta x) : Prop :=
  ∀ x0, scalarChannelResidual nu alpha boxThetaFn K0 lambdaFn S x0 = 0

/--
Bulk `I1` Theta-kernel formula exposing the `Pi^(K2)_Theta` contribution.
-/
theorem deltaI1BulkThetaKernel_eq_K2_mul_deltaI0BulkThetaKernel_add_chiMu_piThetaK2
    {theta x : Type*} (S : ThetaChannelSourceData theta x) (theta0 : theta) (x0 : x) :
    deltaI1BulkThetaKernel S theta0 x0 =
      S.K2 theta0 * deltaI0BulkThetaKernel S theta0 x0 +
        S.chiMu theta0 x0 * S.piThetaK2 theta0 x0 := by
  rfl

/--
Explicit constrained bulk Theta-channel kernel.

This is the scalar/Theta analogue of the metric bulk packaging.
-/
theorem deltaConstraintBulkThetaKernel_eq_effectiveBulkThetaKernel
    {theta x : Type*} (K0 : Real) (S : ThetaChannelSourceData theta x)
    (theta0 : theta) (x0 : x) :
    deltaConstraintBulkThetaKernel K0 S theta0 x0 =
      effectiveBulkThetaKernel K0 S theta0 x0 := by
  unfold deltaConstraintBulkThetaKernel effectiveBulkThetaKernel deltaI1BulkThetaKernel
    deltaI0BulkThetaKernel
  ring

/-- Exact shape-derived boundary Theta-channel kernel in the `I0` sector. -/
theorem deltaI0BoundaryThetaKernel_eq_mu_mul_deltaChiTheta
    {theta x : Type*} (S : ThetaChannelSourceData theta x) (theta0 : theta) (x0 : x) :
    deltaI0BoundaryThetaKernel S theta0 x0 =
      S.mu theta0 x0 * S.deltaChiTheta theta0 x0 := by
  rfl

/-- Exact shape-derived boundary Theta-channel kernel in the `I1` sector. -/
theorem deltaI1BoundaryThetaKernel_eq_mu_mul_K2_mul_deltaChiTheta
    {theta x : Type*} (S : ThetaChannelSourceData theta x) (theta0 : theta) (x0 : x) :
    deltaI1BoundaryThetaKernel S theta0 x0 =
      S.mu theta0 x0 * S.K2 theta0 * S.deltaChiTheta theta0 x0 := by
  rfl

/-- Exact boundary Theta-channel kernel formula in the constrained channel. -/
theorem effectiveBoundaryThetaKernel_eq_boundaryI1_sub_K0sq_boundaryI0
    {theta x : Type*} (K0 : Real) (S : ThetaChannelSourceData theta x)
    (theta0 : theta) (x0 : x) :
    effectiveBoundaryThetaKernel K0 S theta0 x0 =
      deltaI1BoundaryThetaKernel S theta0 x0 - K0 ^ 2 * deltaI0BoundaryThetaKernel S theta0 x0 := by
  rfl

/--
Shape-derived constrained boundary kernel in the Theta channel.
-/
theorem effectiveBoundaryThetaKernel_eq_mu_deltaChiTheta_mul_constraintMismatch
    {theta x : Type*} (K0 : Real) (S : ThetaChannelSourceData theta x)
    (theta0 : theta) (x0 : x) :
    effectiveBoundaryThetaKernel K0 S theta0 x0 =
      S.mu theta0 x0 * S.deltaChiTheta theta0 x0 * (S.K2 theta0 - K0 ^ 2) := by
  unfold effectiveBoundaryThetaKernel
  rw [deltaI1BoundaryThetaKernel_eq_mu_mul_K2_mul_deltaChiTheta
    (S := S) (theta0 := theta0) (x0 := x0)]
  rw [deltaI0BoundaryThetaKernel_eq_mu_mul_deltaChiTheta
    (S := S) (theta0 := theta0) (x0 := x0)]
  ring

/-- Total Theta-channel source kernel splits exactly into bulk and boundary pieces. -/
theorem deltaConstraintThetaKernel_eq_bulk_add_boundary {theta x : Type*}
    (K0 : Real) (S : ThetaChannelSourceData theta x) (theta0 : theta) (x0 : x) :
    deltaConstraintThetaKernel K0 S theta0 x0 =
      deltaConstraintBulkThetaKernel K0 S theta0 x0 + effectiveBoundaryThetaKernel K0 S theta0 x0 := by
  rfl

/--
Pointwise bulk scalar-source integrand in explicit paper-style form.

This isolates the constrained combination
`(K2 - K0^2) * delta I0 / delta Theta + chi mu Pi^(K2)_Theta`.
-/
theorem nonlocalScalarBulkSourceIntegrand_eq_lambda_effectiveBulkThetaKernel
    {theta x : Type*} (K0 : Real) (lambdaFn : theta -> Real)
    (S : ThetaChannelSourceData theta x) (x0 : x) (theta0 : theta) :
    nonlocalScalarBulkSourceIntegrand K0 lambdaFn S x0 theta0 =
      lambdaFn theta0 * effectiveBulkThetaKernel K0 S theta0 x0 := by
  unfold nonlocalScalarBulkSourceIntegrand
  rw [deltaConstraintBulkThetaKernel_eq_effectiveBulkThetaKernel
    (K0 := K0) (S := S) (theta0 := theta0) (x0 := x0)]

/-- Pointwise boundary scalar-source integrand in constrained form. -/
theorem nonlocalScalarBoundarySourceIntegrand_eq_lambda_effectiveBoundaryThetaKernel
    {theta x : Type*} (K0 : Real) (lambdaFn : theta -> Real)
    (S : ThetaChannelSourceData theta x) (x0 : x) (theta0 : theta) :
    nonlocalScalarBoundarySourceIntegrand K0 lambdaFn S x0 theta0 =
      lambdaFn theta0 * effectiveBoundaryThetaKernel K0 S theta0 x0 := by
  rfl

/--
Pointwise paper-form formula for the total `J_NL` integrand.

This is the direct theorem-level analogue of the integrand inside
paper equation `eq:Jnl_def_general`.
-/
theorem nonlocalScalarSourceIntegrand_eq_lambda_deltaConstraintThetaKernel
    {theta x : Type*} (K0 : Real) (lambdaFn : theta -> Real)
    (S : ThetaChannelSourceData theta x) (x0 : x) (theta0 : theta) :
    nonlocalScalarSourceIntegrand K0 lambdaFn S x0 theta0 =
      lambdaFn theta0 * deltaConstraintThetaKernel K0 S theta0 x0 := by
  rfl

/--
Pointwise bulk/boundary split of the scalar-source numerator integrand.

This is the theorem-level abstract analogue of the paper decomposition
`J_NL = J_NL^bulk + J_NL^boundary`.
-/
theorem nonlocalScalarSourceIntegrand_eq_lambda_bulk_add_boundary
    {theta x : Type*} (K0 : Real) (lambdaFn : theta -> Real)
    (S : ThetaChannelSourceData theta x) (x0 : x) (theta0 : theta) :
    nonlocalScalarSourceIntegrand K0 lambdaFn S x0 theta0 =
      nonlocalScalarBulkSourceIntegrand K0 lambdaFn S x0 theta0 +
        nonlocalScalarBoundarySourceIntegrand K0 lambdaFn S x0 theta0 := by
  unfold nonlocalScalarSourceIntegrand nonlocalScalarBulkSourceIntegrand
    nonlocalScalarBoundarySourceIntegrand
  rw [deltaConstraintThetaKernel_eq_bulk_add_boundary
    (K0 := K0) (S := S) (theta0 := theta0) (x0 := x0)]
  ring

/--
Integrated bulk scalar source in explicit paper-style form.
-/
theorem nonlocalScalarBulkSource_eq_integral_lambda_effectiveBulkThetaKernel
    {theta x : Type*} [MeasurableSpace theta]
    (nu : Measure theta) (K0 : Real) (lambdaFn : theta -> Real)
    (S : ThetaChannelSourceData theta x) (x0 : x) :
    nonlocalScalarBulkSource nu K0 lambdaFn S x0 =
      (S.sqrtNegG x0)⁻¹ *
        ∫ theta0, lambdaFn theta0 * effectiveBulkThetaKernel K0 S theta0 x0 ∂nu := by
  unfold nonlocalScalarBulkSource
  congr 1
  refine integral_congr_ae ?_
  exact Filter.Eventually.of_forall (fun theta0 =>
    nonlocalScalarBulkSourceIntegrand_eq_lambda_effectiveBulkThetaKernel
      (K0 := K0) (lambdaFn := lambdaFn) (S := S) (x0 := x0) (theta0 := theta0))

/--
Integrated paper-form formula for the boundary source `J_NL^∂D`.
-/
theorem nonlocalScalarBoundarySource_eq_integral_lambda_effectiveBoundaryThetaKernel
    {theta x : Type*} [MeasurableSpace theta]
    (nu : Measure theta) (K0 : Real) (lambdaFn : theta -> Real)
    (S : ThetaChannelSourceData theta x) (x0 : x) :
    nonlocalScalarBoundarySource nu K0 lambdaFn S x0 =
      (S.sqrtNegG x0)⁻¹ *
        ∫ theta0, lambdaFn theta0 * effectiveBoundaryThetaKernel K0 S theta0 x0 ∂nu := by
  rfl

/--
Integrated paper-form formula for the total non-local source `J_NL`.

This is the direct theorem-level analogue of paper equation
`eq:Jnl_def_general`.
-/
theorem nonlocalScalarSource_eq_integral_lambda_deltaConstraintThetaKernel
    {theta x : Type*} [MeasurableSpace theta]
    (nu : Measure theta) (K0 : Real) (lambdaFn : theta -> Real)
    (S : ThetaChannelSourceData theta x) (x0 : x) :
    nonlocalScalarSource nu K0 lambdaFn S x0 =
      (S.sqrtNegG x0)⁻¹ *
        ∫ theta0, lambdaFn theta0 * deltaConstraintThetaKernel K0 S theta0 x0 ∂nu := by
  rfl

/--
Integrated bulk/boundary split of the non-local scalar source.

Visible integrability assumptions are kept explicit, mirroring the discipline
used earlier for the action-level split.
-/
theorem nonlocalScalarSource_eq_bulk_add_boundary {theta x : Type*} [MeasurableSpace theta]
    (nu : Measure theta) (K0 : Real) (lambdaFn : theta -> Real)
    (S : ThetaChannelSourceData theta x) (x0 : x)
    (hBulk :
      Integrable (fun theta0 => nonlocalScalarBulkSourceIntegrand K0 lambdaFn S x0 theta0) nu)
    (hBoundary :
      Integrable (fun theta0 => nonlocalScalarBoundarySourceIntegrand K0 lambdaFn S x0 theta0) nu) :
    nonlocalScalarSource nu K0 lambdaFn S x0 =
      nonlocalScalarBulkSource nu K0 lambdaFn S x0 +
        nonlocalScalarBoundarySource nu K0 lambdaFn S x0 := by
  unfold nonlocalScalarSource nonlocalScalarBulkSource nonlocalScalarBoundarySource
  have hPointwise :
      (fun theta0 => nonlocalScalarSourceIntegrand K0 lambdaFn S x0 theta0) =
        (fun theta0 =>
          nonlocalScalarBulkSourceIntegrand K0 lambdaFn S x0 theta0 +
            nonlocalScalarBoundarySourceIntegrand K0 lambdaFn S x0 theta0) := by
    funext theta0
    exact nonlocalScalarSourceIntegrand_eq_lambda_bulk_add_boundary
      (K0 := K0) (lambdaFn := lambdaFn) (S := S) (x0 := x0) (theta0 := theta0)
  rw [hPointwise]
  rw [integral_add hBulk hBoundary]
  ring

/-- The scalar-channel residual is exactly `alpha * BoxTheta + J_NL`. -/
theorem scalarChannelResidual_eq_alpha_boxTheta_add_nonlocalScalarSource
    {theta x : Type*} [MeasurableSpace theta]
    (nu : Measure theta) (alpha : Real) (boxThetaFn : x -> Real) (K0 : Real)
    (lambdaFn : theta -> Real) (S : ThetaChannelSourceData theta x) (x0 : x) :
    scalarChannelResidual nu alpha boxThetaFn K0 lambdaFn S x0 =
      alpha * boxThetaFn x0 + nonlocalScalarSource nu K0 lambdaFn S x0 := by
  rfl

/--
Paper-direct form of the scalar-channel residual using the integrated
`delta I1 - K0^2 delta I0` kernel.
-/
theorem scalarChannelResidual_eq_alpha_boxTheta_add_integral_lambda_deltaConstraintThetaKernel
    {theta x : Type*} [MeasurableSpace theta]
    (nu : Measure theta) (alpha : Real) (boxThetaFn : x -> Real) (K0 : Real)
    (lambdaFn : theta -> Real) (S : ThetaChannelSourceData theta x) (x0 : x) :
    scalarChannelResidual nu alpha boxThetaFn K0 lambdaFn S x0 =
      alpha * boxThetaFn x0 +
        (S.sqrtNegG x0)⁻¹ *
          ∫ theta0, lambdaFn theta0 * deltaConstraintThetaKernel K0 S theta0 x0 ∂nu := by
  rw [scalarChannelResidual_eq_alpha_boxTheta_add_nonlocalScalarSource
    (nu := nu) (alpha := alpha) (boxThetaFn := boxThetaFn) (K0 := K0)
    (lambdaFn := lambdaFn) (S := S) (x0 := x0)]
  rw [nonlocalScalarSource_eq_integral_lambda_deltaConstraintThetaKernel
    (nu := nu) (K0 := K0) (lambdaFn := lambdaFn) (S := S) (x0 := x0)]

/--
Bulk/boundary split of the full scalar-channel residual.

This is the abstract theorem-level version of the paper scalar equation
`alpha BoxTheta + J_NL^bulk + J_NL^boundary = 0`.
-/
theorem scalarChannelResidual_eq_alpha_boxTheta_add_bulk_boundary
    {theta x : Type*} [MeasurableSpace theta]
    (nu : Measure theta) (alpha : Real) (boxThetaFn : x -> Real) (K0 : Real)
    (lambdaFn : theta -> Real) (S : ThetaChannelSourceData theta x) (x0 : x)
    (hBulk :
      Integrable (fun theta0 => nonlocalScalarBulkSourceIntegrand K0 lambdaFn S x0 theta0) nu)
    (hBoundary :
      Integrable (fun theta0 => nonlocalScalarBoundarySourceIntegrand K0 lambdaFn S x0 theta0) nu) :
    scalarChannelResidual nu alpha boxThetaFn K0 lambdaFn S x0 =
      alpha * boxThetaFn x0 + nonlocalScalarBulkSource nu K0 lambdaFn S x0 +
        nonlocalScalarBoundarySource nu K0 lambdaFn S x0 := by
  rw [scalarChannelResidual_eq_alpha_boxTheta_add_nonlocalScalarSource
    (nu := nu) (alpha := alpha) (boxThetaFn := boxThetaFn) (K0 := K0)
    (lambdaFn := lambdaFn) (S := S) (x0 := x0)]
  rw [nonlocalScalarSource_eq_bulk_add_boundary
    (nu := nu) (K0 := K0) (lambdaFn := lambdaFn) (S := S) (x0 := x0)
    (hBulk := hBulk) (hBoundary := hBoundary)]
  ring

/--
Residual form and equation form of the scalar channel are equivalent.

This is the theorem-level abstract analogue of paper equation
`eq:scalar_channel_general`.
-/
theorem scalarChannelEquation_iff_residual_eq_zero
    {theta x : Type*} [MeasurableSpace theta]
    (nu : Measure theta) (alpha : Real) (boxThetaFn : x -> Real) (K0 : Real)
    (lambdaFn : theta -> Real) (S : ThetaChannelSourceData theta x) :
    scalarChannelEquation nu alpha boxThetaFn K0 lambdaFn S ↔
      ∀ x0, scalarChannelResidual nu alpha boxThetaFn K0 lambdaFn S x0 = 0 := by
  rfl

end

end StaticSanityCheck.Variational
