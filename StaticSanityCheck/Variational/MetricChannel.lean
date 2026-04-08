import Mathlib.MeasureTheory.Integral.Bochner.Basic
import Mathlib.Tactic

import StaticSanityCheck.Variational.ConstraintVariation

namespace StaticSanityCheck.Variational

open MeasureTheory

set_option autoImplicit false
noncomputable section

/--
Abstract bulk metric-channel data for a single tensor-component or probe type.

This packages only the ingredients needed for the paper formulas
`eq:dmu_metric_general`, `eq:dI_bulk_metric_general`, and
`eq:Tnl_bulk_explicit_general`, without pretending to formalize the full
covariant metric variation machinery.
-/
structure MetricChannelBulkData (theta tau : Type*) where
  mu : theta -> Real
  chi : theta -> Real
  K2 : theta -> Real
  h : theta -> tau -> Real
  piK2 : theta -> tau -> Real

/--
Metric-channel variation of the covariant leaf measure.

This is the theorem-level abstraction of paper equation
`eq:dmu_metric_general`: `delta mu = -(1/2) mu h`.
-/
def deltaMuMetricDensity {theta tau : Type*}
    (M : MetricChannelBulkData theta tau) (probe : tau) (theta0 : theta) : Real :=
  -((1 / 2 : Real) * M.mu theta0 * M.h theta0 probe)

/--
Paper-style effective bulk metric kernel
`(K2 - K0^2) * h - 2 * Pi^(K2)`.

This is the explicit combination appearing in paper equation
`eq:Tnl_bulk_explicit_general`.
-/
def effectiveBulkMetricKernel {theta tau : Type*}
    (K0 : Real) (M : MetricChannelBulkData theta tau) (probe : tau) (theta0 : theta) : Real :=
  (M.K2 theta0 - K0 ^ 2) * M.h theta0 probe - 2 * M.piK2 theta0 probe

/--
Metric-channel specialization of the covariant indicator first-variation
packaging when only the bulk metric terms are active.
-/
def toCovariantIndicatorFirstVariationOfBulkMetricChannel {theta tau : Type*}
    (M : MetricChannelBulkData theta tau) (probe : tau) :
    CovariantIndicatorFirstVariation theta where
  mu := M.mu
  chi := M.chi
  K2 := M.K2
  deltaMu := deltaMuMetricDensity M probe
  deltaChi := fun _ => 0
  deltaK2 := fun theta0 => M.piK2 theta0 probe

/--
Bulk metric-channel density in the `I0` sector.

Via the run-5 covariant packaging, this corresponds to paper equation
`delta I0^bulk = -(1/2) chi mu h`.
-/
def deltaI0BulkMetricDensity {theta tau : Type*}
    (M : MetricChannelBulkData theta tau) (probe : tau) (theta0 : theta) : Real :=
  bulkI0Density (toCovariantIndicatorFirstVariationOfBulkMetricChannel M probe) theta0

/--
Bulk metric-channel density in the `I1` sector.

Via the run-5 covariant packaging, this corresponds to paper equation
`delta I1^bulk = -(1/2) chi mu K2 h + chi mu Pi^(K2)`.
-/
def deltaI1BulkMetricDensity {theta tau : Type*}
    (M : MetricChannelBulkData theta tau) (probe : tau) (theta0 : theta) : Real :=
  bulkI1Density (toCovariantIndicatorFirstVariationOfBulkMetricChannel M probe) theta0

/--
Bulk metric-channel density in the constrained combination `I1 - K0^2 I0`.

This is the metric-channel specialization of the existing constrained bulk
variation scaffold.
-/
def deltaConstraintBulkMetricDensity {theta tau : Type*}
    (K0 : Real) (M : MetricChannelBulkData theta tau) (probe : tau) (theta0 : theta) : Real :=
  bulkConstraintDensity K0 (toCovariantIndicatorFirstVariationOfBulkMetricChannel M probe) theta0

/--
Bulk non-local metric-response integrand for a fixed tensor probe/component.

The normalization by `-2` is chosen so that the resulting explicit theorem is
exactly in the paper form `lambda chi mu [(K2 - K0^2) h - 2 Pi^(K2)]`.
-/
def nonlocalBulkMetricResponseIntegrand {theta tau : Type*}
    (K0 : Real) (lambdaFn : theta -> Real) (M : MetricChannelBulkData theta tau)
    (probe : tau) (theta0 : theta) : Real :=
  (-2 : Real) * lambdaFn theta0 * deltaConstraintBulkMetricDensity K0 M probe theta0

/--
Integrated bulk metric response for a fixed tensor probe/component.

This is the abstract theorem-level container for the paper bulk metric tensor
after integration over the leaf label `theta`.
-/
def nonlocalBulkMetricResponse {theta tau : Type*} [MeasurableSpace theta]
    (nu : Measure theta) (K0 : Real) (lambdaFn : theta -> Real)
    (M : MetricChannelBulkData theta tau) (probe : tau) : Real :=
  ∫ theta0, nonlocalBulkMetricResponseIntegrand K0 lambdaFn M probe theta0 ∂nu

/-- Exact metric-channel formula `delta mu = -(1/2) mu h`. -/
theorem deltaMuMetricDensity_eq_neg_half_mul_mu_mul_h {theta tau : Type*}
    (M : MetricChannelBulkData theta tau) (probe : tau) (theta0 : theta) :
    deltaMuMetricDensity M probe theta0 =
      -((1 / 2 : Real) * M.mu theta0 * M.h theta0 probe) := by
  rfl

/--
Bulk metric-channel formula for `I0`.

This is the theorem-level abstraction of the first identity in paper equation
`eq:dI_bulk_metric_general`.
-/
theorem deltaI0BulkMetricDensity_eq_neg_half_mul_chi_mu_h {theta tau : Type*}
    (M : MetricChannelBulkData theta tau) (probe : tau) (theta0 : theta) :
    deltaI0BulkMetricDensity M probe theta0 =
      -((1 / 2 : Real) * M.chi theta0 * M.mu theta0 * M.h theta0 probe) := by
  unfold deltaI0BulkMetricDensity bulkI0Density
    toCovariantIndicatorFirstVariationOfBulkMetricChannel deltaMuMetricDensity
  ring

/--
Bulk metric-channel formula for `I1`.

This is the theorem-level abstraction of the second identity in paper equation
`eq:dI_bulk_metric_general`.
-/
theorem deltaI1BulkMetricDensity_eq_neg_half_mul_chi_mu_K2_h_add_chi_mu_piK2
    {theta tau : Type*} (M : MetricChannelBulkData theta tau)
    (probe : tau) (theta0 : theta) :
    deltaI1BulkMetricDensity M probe theta0 =
      -((1 / 2 : Real) * M.chi theta0 * M.mu theta0 * M.K2 theta0 * M.h theta0 probe) +
        M.chi theta0 * M.mu theta0 * M.piK2 theta0 probe := by
  unfold deltaI1BulkMetricDensity bulkI1Density
    toCovariantIndicatorFirstVariationOfBulkMetricChannel deltaMuMetricDensity
  ring

/--
The boundary constrained density vanishes in the pure bulk metric packaging.
-/
theorem boundaryConstraintDensity_eq_zero_of_bulkMetricChannel {theta tau : Type*}
    (K0 : Real) (M : MetricChannelBulkData theta tau) (probe : tau) (theta0 : theta) :
    boundaryConstraintDensity K0
        (toCovariantIndicatorFirstVariationOfBulkMetricChannel M probe) theta0 = 0 := by
  unfold boundaryConstraintDensity boundaryI0Density boundaryI1Density
    toCovariantIndicatorFirstVariationOfBulkMetricChannel
  ring

/--
In the pure bulk metric specialization, the full constrained density collapses
to the bulk constrained density because the boundary channel is zero.
-/
theorem deltaConstraintDensity_eq_deltaConstraintBulkMetricDensity_of_bulkMetricChannel
    {theta tau : Type*} (K0 : Real) (M : MetricChannelBulkData theta tau)
    (probe : tau) (theta0 : theta) :
    deltaConstraintDensity K0
        (toCovariantIndicatorFirstVariationOfBulkMetricChannel M probe) theta0 =
      deltaConstraintBulkMetricDensity K0 M probe theta0 := by
  rw [deltaConstraintDensity_eq_bulk_add_boundary]
  rw [boundaryConstraintDensity_eq_zero_of_bulkMetricChannel
    (K0 := K0) (M := M) (probe := probe) (theta0 := theta0)]
  simp [deltaConstraintBulkMetricDensity]

/--
Explicit paper-style bulk metric formula for the constrained channel.

This packages the combination of the `h` term from `delta mu` and the
`Pi^(K2)` term from `delta K2` into the exact structure
`-(1/2) chi mu [ (K2 - K0^2) h - 2 Pi^(K2) ]`.
-/
theorem deltaConstraintBulkMetricDensity_eq_neg_half_mul_chi_mu_effectiveKernel
    {theta tau : Type*} (K0 : Real) (M : MetricChannelBulkData theta tau)
    (probe : tau) (theta0 : theta) :
    deltaConstraintBulkMetricDensity K0 M probe theta0 =
      -((1 / 2 : Real) * M.chi theta0 * M.mu theta0 *
        effectiveBulkMetricKernel K0 M probe theta0) := by
  unfold deltaConstraintBulkMetricDensity bulkConstraintDensity effectiveBulkMetricKernel
  unfold bulkI1Density bulkI0Density
    toCovariantIndicatorFirstVariationOfBulkMetricChannel deltaMuMetricDensity
  ring

/--
Pointwise paper-form theorem for the bulk non-local metric response.

This is the theorem-level analogue of paper equation
`eq:Tnl_bulk_explicit_general`.
-/
theorem nonlocalBulkMetricResponseIntegrand_eq_lambda_chi_mu_effectiveKernel
    {theta tau : Type*} (K0 : Real) (lambdaFn : theta -> Real)
    (M : MetricChannelBulkData theta tau) (probe : tau) (theta0 : theta) :
    nonlocalBulkMetricResponseIntegrand K0 lambdaFn M probe theta0 =
      lambdaFn theta0 * M.chi theta0 * M.mu theta0 *
        effectiveBulkMetricKernel K0 M probe theta0 := by
  unfold nonlocalBulkMetricResponseIntegrand
  rw [deltaConstraintBulkMetricDensity_eq_neg_half_mul_chi_mu_effectiveKernel
    (K0 := K0) (M := M) (probe := probe) (theta0 := theta0)]
  ring

/--
Integrated paper-form theorem for the bulk non-local metric response.

The right-hand side matches the abstract integrated version of
`lambda chi mu [ (K2 - K0^2) h - 2 Pi^(K2) ]`.
-/
theorem nonlocalBulkMetricResponse_eq_integral_lambda_chi_mu_effectiveKernel
    {theta tau : Type*} [MeasurableSpace theta]
    (nu : Measure theta) (K0 : Real) (lambdaFn : theta -> Real)
    (M : MetricChannelBulkData theta tau) (probe : tau) :
    nonlocalBulkMetricResponse nu K0 lambdaFn M probe =
      ∫ theta0, lambdaFn theta0 * M.chi theta0 * M.mu theta0 *
        effectiveBulkMetricKernel K0 M probe theta0 ∂nu := by
  unfold nonlocalBulkMetricResponse
  refine integral_congr_ae ?_
  exact Filter.Eventually.of_forall (fun theta0 =>
    nonlocalBulkMetricResponseIntegrand_eq_lambda_chi_mu_effectiveKernel
      (K0 := K0) (lambdaFn := lambdaFn) (M := M) (probe := probe) (theta0 := theta0))

/--
Abstract local data for the paper stress tensor `T^(Theta)`.

The field `gradThetaTensor` packages the probe-level quantity
`partial_mu Theta * partial_nu Theta`, while `metricTensor` carries the probe
component of `g_{mu nu}`.
-/
structure ThetaStressTensorData (tau : Type*) where
  gradThetaTensor : tau -> Real
  metricTensor : tau -> Real
  X : tau -> Real

/--
Local Theta stress tensor in the paper form
`alpha (partial_mu Theta partial_nu Theta - (1/2) g_{mu nu} X)`.
-/
def thetaStressTensor {tau : Type*}
    (alpha : Real) (T : ThetaStressTensorData tau) (probe : tau) : Real :=
  alpha * (T.gradThetaTensor probe - (1 / 2 : Real) * T.metricTensor probe * T.X probe)

/-- Exact paper-style formula for the local `Theta` stress tensor. -/
theorem thetaStressTensor_eq_alpha_mul_gradThetaTensor_sub_half_metricTensor_mul_X
    {tau : Type*} (alpha : Real) (T : ThetaStressTensorData tau) (probe : tau) :
    thetaStressTensor alpha T probe =
      alpha * (T.gradThetaTensor probe - (1 / 2 : Real) * T.metricTensor probe * T.X probe) := by
  rfl

/--
Metric-channel data including the shape-derived boundary variation of the
causal-domain indicator.

This is the run-2 tightening of the old boundary placeholder: the boundary
response is no longer an arbitrary kernel, but is derived from the same
covariant-indicator `deltaChi` scaffold already used elsewhere in WF3.
-/
structure MetricChannelData (theta tau : Type*) extends MetricChannelBulkData theta tau where
  deltaChi : theta -> tau -> Real

/--
Full covariant-indicator first-variation package for the metric channel.

The bulk pieces are the same as before; the new ingredient is the shape-driven
indicator variation `deltaChi`.
-/
def toCovariantIndicatorFirstVariationOfMetricChannel {theta tau : Type*}
    (M : MetricChannelData theta tau) (probe : tau) :
    CovariantIndicatorFirstVariation theta where
  mu := M.mu
  chi := M.chi
  K2 := M.K2
  deltaMu := deltaMuMetricDensity M.toMetricChannelBulkData probe
  deltaChi := fun theta0 => M.deltaChi theta0 probe
  deltaK2 := fun theta0 => M.piK2 theta0 probe

/-- Boundary metric density in the `I0` sector. -/
def deltaI0BoundaryMetricDensity {theta tau : Type*}
    (M : MetricChannelData theta tau) (probe : tau) (theta0 : theta) : Real :=
  boundaryI0Density (toCovariantIndicatorFirstVariationOfMetricChannel M probe) theta0

/-- Boundary metric density in the `I1` sector. -/
def deltaI1BoundaryMetricDensity {theta tau : Type*}
    (M : MetricChannelData theta tau) (probe : tau) (theta0 : theta) : Real :=
  boundaryI1Density (toCovariantIndicatorFirstVariationOfMetricChannel M probe) theta0

/-- Total constrained metric density from the covariant-indicator package. -/
def deltaConstraintMetricDensity {theta tau : Type*}
    (K0 : Real) (M : MetricChannelData theta tau) (probe : tau) (theta0 : theta) : Real :=
  deltaConstraintDensity K0 (toCovariantIndicatorFirstVariationOfMetricChannel M probe) theta0

/-- Shape-derived boundary constrained density in the metric channel. -/
def deltaConstraintBoundaryMetricDensity {theta tau : Type*}
    (K0 : Real) (M : MetricChannelData theta tau) (probe : tau) (theta0 : theta) : Real :=
  boundaryConstraintDensity K0 (toCovariantIndicatorFirstVariationOfMetricChannel M probe) theta0

/--
Explicit shape-derived boundary metric kernel.

The `-2` factor matches the normalization in `eq:Tnl_def_general`.
-/
def effectiveBoundaryMetricKernel {theta tau : Type*}
    (K0 : Real) (M : MetricChannelData theta tau) (probe : tau) (theta0 : theta) : Real :=
  (-2 : Real) * deltaConstraintBoundaryMetricDensity K0 M probe theta0

/-- Shape-derived boundary integrand in the non-local metric response. -/
def nonlocalMetricBoundaryResponseIntegrand {theta tau : Type*}
    (K0 : Real) (lambdaFn : theta -> Real) (M : MetricChannelData theta tau)
    (probe : tau) (theta0 : theta) : Real :=
  lambdaFn theta0 * effectiveBoundaryMetricKernel K0 M probe theta0

/-- Integrated shape-derived boundary contribution `T^{NL,∂D}`. -/
def nonlocalMetricBoundaryResponse {theta tau : Type*} [MeasurableSpace theta]
    (nu : Measure theta) (K0 : Real) (lambdaFn : theta -> Real)
    (M : MetricChannelData theta tau) (probe : tau) : Real :=
  ∫ theta0, nonlocalMetricBoundaryResponseIntegrand K0 lambdaFn M probe theta0 ∂nu

/--
Total probe-level metric kernel combining the explicit bulk tensor with the
shape-derived boundary term.
-/
def totalMetricKernel {theta tau : Type*}
    (K0 : Real) (M : MetricChannelData theta tau)
    (probe : tau) (theta0 : theta) : Real :=
  M.chi theta0 * M.mu theta0 *
      effectiveBulkMetricKernel K0 M.toMetricChannelBulkData probe theta0 +
    effectiveBoundaryMetricKernel K0 M probe theta0

/--
Total non-local metric-response integrand.

This is the paper-level abstract analogue of `T^NL_{mu nu}`, with both the
bulk and boundary terms tied to the covariant-indicator scaffold.
-/
def nonlocalMetricResponseIntegrand {theta tau : Type*}
    (K0 : Real) (lambdaFn : theta -> Real) (M : MetricChannelData theta tau)
    (probe : tau) (theta0 : theta) : Real :=
  (-2 : Real) * lambdaFn theta0 * deltaConstraintMetricDensity K0 M probe theta0

/-- Total non-local metric response `T^NL = T^NL,bulk + T^NL,∂D`. -/
def nonlocalMetricResponse {theta tau : Type*} [MeasurableSpace theta]
    (nu : Measure theta) (K0 : Real) (lambdaFn : theta -> Real)
    (M : MetricChannelData theta tau) (probe : tau) : Real :=
  ∫ theta0, nonlocalMetricResponseIntegrand K0 lambdaFn M probe theta0 ∂nu

/-- Exact shape-derived boundary formula in the `I0` sector. -/
theorem deltaI0BoundaryMetricDensity_eq_mu_mul_deltaChi {theta tau : Type*}
    (M : MetricChannelData theta tau) (probe : tau) (theta0 : theta) :
    deltaI0BoundaryMetricDensity M probe theta0 =
      M.mu theta0 * M.deltaChi theta0 probe := by
  rfl

/-- Exact shape-derived boundary formula in the `I1` sector. -/
theorem deltaI1BoundaryMetricDensity_eq_mu_mul_K2_mul_deltaChi {theta tau : Type*}
    (M : MetricChannelData theta tau) (probe : tau) (theta0 : theta) :
    deltaI1BoundaryMetricDensity M probe theta0 =
      M.mu theta0 * M.K2 theta0 * M.deltaChi theta0 probe := by
  rfl

/--
Boundary constrained metric density derived from the indicator shape variation.
-/
theorem deltaConstraintBoundaryMetricDensity_eq_mu_deltaChi_mul_constraintMismatch
    {theta tau : Type*} (K0 : Real) (M : MetricChannelData theta tau)
    (probe : tau) (theta0 : theta) :
    deltaConstraintBoundaryMetricDensity K0 M probe theta0 =
      M.mu theta0 * M.deltaChi theta0 probe * (M.K2 theta0 - K0 ^ 2) := by
  unfold deltaConstraintBoundaryMetricDensity boundaryConstraintDensity
    boundaryI0Density boundaryI1Density toCovariantIndicatorFirstVariationOfMetricChannel
  ring

/--
Explicit boundary metric kernel induced by the shape derivative of the domain
indicator.
-/
theorem effectiveBoundaryMetricKernel_eq_neg_two_mul_mu_deltaChi_mul_constraintMismatch
    {theta tau : Type*} (K0 : Real) (M : MetricChannelData theta tau)
    (probe : tau) (theta0 : theta) :
    effectiveBoundaryMetricKernel K0 M probe theta0 =
      (-2 : Real) * M.mu theta0 * M.deltaChi theta0 probe * (M.K2 theta0 - K0 ^ 2) := by
  unfold effectiveBoundaryMetricKernel
  rw [deltaConstraintBoundaryMetricDensity_eq_mu_deltaChi_mul_constraintMismatch
    (K0 := K0) (M := M) (probe := probe) (theta0 := theta0)]
  ring

/--
Pointwise paper-facing formula for the shape-derived boundary metric response.
-/
theorem nonlocalMetricBoundaryResponseIntegrand_eq_neg_two_lambda_mu_deltaChi_mul_constraintMismatch
    {theta tau : Type*} (K0 : Real) (lambdaFn : theta -> Real)
    (M : MetricChannelData theta tau) (probe : tau) (theta0 : theta) :
    nonlocalMetricBoundaryResponseIntegrand K0 lambdaFn M probe theta0 =
      (-2 : Real) * lambdaFn theta0 * M.mu theta0 * M.deltaChi theta0 probe *
        (M.K2 theta0 - K0 ^ 2) := by
  unfold nonlocalMetricBoundaryResponseIntegrand
  rw [effectiveBoundaryMetricKernel_eq_neg_two_mul_mu_deltaChi_mul_constraintMismatch
    (K0 := K0) (M := M) (probe := probe) (theta0 := theta0)]
  ring

/--
Pointwise bulk/boundary split of the total non-local metric-response integrand.

This is the theorem-level analogue of paper equation `eq:Tnl_split_general`.
-/
theorem nonlocalMetricResponseIntegrand_eq_bulk_add_boundary
    {theta tau : Type*} (K0 : Real) (lambdaFn : theta -> Real)
    (M : MetricChannelData theta tau) (probe : tau) (theta0 : theta) :
    nonlocalMetricResponseIntegrand K0 lambdaFn M probe theta0 =
      nonlocalBulkMetricResponseIntegrand K0 lambdaFn M.toMetricChannelBulkData probe theta0 +
        nonlocalMetricBoundaryResponseIntegrand K0 lambdaFn M probe theta0 := by
  unfold nonlocalMetricResponseIntegrand nonlocalBulkMetricResponseIntegrand
    nonlocalMetricBoundaryResponseIntegrand deltaConstraintMetricDensity
    deltaConstraintBulkMetricDensity effectiveBoundaryMetricKernel
    deltaConstraintBoundaryMetricDensity
  rw [deltaConstraintDensity_eq_bulk_add_boundary
    (K0 := K0) (C := toCovariantIndicatorFirstVariationOfMetricChannel M probe) (theta0 := theta0)]
  unfold bulkConstraintDensity bulkI0Density bulkI1Density
    toCovariantIndicatorFirstVariationOfMetricChannel
    toCovariantIndicatorFirstVariationOfBulkMetricChannel deltaMuMetricDensity
  ring

/-- Exact paper-style formula for the total metric-response integrand. -/
theorem nonlocalMetricResponseIntegrand_eq_lambda_totalMetricKernel
    {theta tau : Type*} (K0 : Real) (lambdaFn : theta -> Real)
    (M : MetricChannelData theta tau) (probe : tau) (theta0 : theta) :
    nonlocalMetricResponseIntegrand K0 lambdaFn M probe theta0 =
      lambdaFn theta0 * totalMetricKernel K0 M probe theta0 := by
  rw [nonlocalMetricResponseIntegrand_eq_bulk_add_boundary
    (K0 := K0) (lambdaFn := lambdaFn) (M := M) (probe := probe) (theta0 := theta0)]
  rw [nonlocalBulkMetricResponseIntegrand_eq_lambda_chi_mu_effectiveKernel
    (K0 := K0) (lambdaFn := lambdaFn) (M := M.toMetricChannelBulkData)
    (probe := probe) (theta0 := theta0)]
  unfold nonlocalMetricBoundaryResponseIntegrand totalMetricKernel
  ring

/--
Integrated bulk/boundary split of the non-local metric response.

The bulk term is exactly the explicit tensor already landed earlier; the
boundary term is now the shape-derived `deltaChi` package rather than an
arbitrary placeholder kernel.
-/
theorem nonlocalMetricResponse_eq_bulk_add_boundary
    {theta tau : Type*} [MeasurableSpace theta]
    (nu : Measure theta) (K0 : Real) (lambdaFn : theta -> Real)
    (M : MetricChannelData theta tau) (probe : tau)
    (hBulk :
      Integrable
        (fun theta0 =>
          nonlocalBulkMetricResponseIntegrand K0 lambdaFn M.toMetricChannelBulkData probe theta0)
        nu)
    (hBoundary :
      Integrable (fun theta0 => nonlocalMetricBoundaryResponseIntegrand K0 lambdaFn M probe theta0) nu) :
    nonlocalMetricResponse nu K0 lambdaFn M probe =
      nonlocalBulkMetricResponse nu K0 lambdaFn M.toMetricChannelBulkData probe +
        nonlocalMetricBoundaryResponse nu K0 lambdaFn M probe := by
  unfold nonlocalMetricResponse nonlocalBulkMetricResponse nonlocalMetricBoundaryResponse
  have hPointwise :
      (fun theta0 => nonlocalMetricResponseIntegrand K0 lambdaFn M probe theta0) =
        (fun theta0 =>
          nonlocalBulkMetricResponseIntegrand K0 lambdaFn M.toMetricChannelBulkData probe theta0 +
            nonlocalMetricBoundaryResponseIntegrand K0 lambdaFn M probe theta0) := by
    funext theta0
    exact nonlocalMetricResponseIntegrand_eq_bulk_add_boundary
      (K0 := K0) (lambdaFn := lambdaFn) (M := M) (probe := probe) (theta0 := theta0)
  rw [hPointwise]
  rw [integral_add hBulk hBoundary]

/--
Paper-direct full metric-response formula: explicit bulk tensor plus the
shape-derived boundary package.
-/
theorem nonlocalMetricResponse_eq_bulkFormula_add_shapeBoundary
    {theta tau : Type*} [MeasurableSpace theta]
    (nu : Measure theta) (K0 : Real) (lambdaFn : theta -> Real)
    (M : MetricChannelData theta tau) (probe : tau)
    (hBulk :
      Integrable
        (fun theta0 =>
          nonlocalBulkMetricResponseIntegrand K0 lambdaFn M.toMetricChannelBulkData probe theta0)
        nu)
    (hBoundary :
      Integrable (fun theta0 => nonlocalMetricBoundaryResponseIntegrand K0 lambdaFn M probe theta0) nu) :
    nonlocalMetricResponse nu K0 lambdaFn M probe =
      (∫ theta0, lambdaFn theta0 * M.chi theta0 * M.mu theta0 *
        effectiveBulkMetricKernel K0 M.toMetricChannelBulkData probe theta0 ∂nu) +
        nonlocalMetricBoundaryResponse nu K0 lambdaFn M probe := by
  rw [nonlocalMetricResponse_eq_bulk_add_boundary
    (nu := nu) (K0 := K0) (lambdaFn := lambdaFn) (M := M) (probe := probe)
    (hBulk := hBulk) (hBoundary := hBoundary)]
  rw [nonlocalBulkMetricResponse_eq_integral_lambda_chi_mu_effectiveKernel
    (nu := nu) (K0 := K0) (lambdaFn := lambdaFn) (M := M.toMetricChannelBulkData)
    (probe := probe)]

/--
Metric-channel equation in the paper form
`G + Lambda g = kappa (T^(Theta) + T^NL)`.
-/
def metricChannelEquation {tau : Type*}
    (kappa Lambda : Real) (einsteinTensor metricTensor localStress nonlocalStress : tau -> Real) :
    Prop :=
  ∀ probe, einsteinTensor probe + Lambda * metricTensor probe =
    kappa * (localStress probe + nonlocalStress probe)

/--
Residual form of the metric channel.

Vanishing of this residual is equivalent to the paper equation
`G + Lambda g = kappa (T^(Theta) + T^NL)`.
-/
def metricChannelResidual {tau : Type*}
    (kappa Lambda : Real) (einsteinTensor metricTensor localStress nonlocalStress : tau -> Real)
    (probe : tau) : Real :=
  einsteinTensor probe + Lambda * metricTensor probe -
    kappa * (localStress probe + nonlocalStress probe)

/--
Residual form and equation form of the metric channel are equivalent.

This is the theorem-level abstract analogue of paper equation
`eq:metric_channel_general`.
-/
theorem metricChannelEquation_iff_residual_eq_zero {tau : Type*}
    (kappa Lambda : Real) (einsteinTensor metricTensor localStress nonlocalStress : tau -> Real) :
    metricChannelEquation kappa Lambda einsteinTensor metricTensor localStress nonlocalStress ↔
      ∀ probe,
        metricChannelResidual kappa Lambda
          einsteinTensor metricTensor localStress nonlocalStress probe = 0 := by
  constructor
  · intro hEq probe
    unfold metricChannelResidual
    specialize hEq probe
    linarith
  · intro hZero probe
    specialize hZero probe
    unfold metricChannelResidual at hZero
    linarith

end

end StaticSanityCheck.Variational
