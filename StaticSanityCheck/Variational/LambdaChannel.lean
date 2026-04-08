import Mathlib.MeasureTheory.Integral.Bochner.Basic
import Mathlib.Tactic

import StaticSanityCheck.Variational.Action

namespace StaticSanityCheck.Variational

open MeasureTheory

set_option autoImplicit false
noncomputable section

/--
Dedicated residual for the `lambda` channel.
This is the standalone run-3 object corresponding to the paper leafwise
constraint `I1[theta] - K0^2 I0[theta]`.
-/
def lambdaChannelResidual {theta : Type*} (K0 : Real) (F : LeafFunctionals theta)
    (theta0 : theta) : Real :=
  constraintFunctional K0 F theta0

/--
Pure-`lambda` first-variation integrand of the non-local action.
This captures only the `eta(theta) * (I1 - K0^2 I0)` part of the paper formula.
-/
def pureLambdaVariationIntegrand {theta : Type*} (K0 : Real) (F : LeafFunctionals theta)
    (eta : theta → Real) (theta0 : theta) : Real :=
  eta theta0 * lambdaChannelResidual K0 F theta0

/-- Integrated pure-`lambda` first variation of the non-local action. -/
def pureLambdaVariation {theta : Type*} [MeasurableSpace theta]
    (nu : Measure theta) (K0 : Real) (F : LeafFunctionals theta) (eta : theta → Real) : Real :=
  ∫ theta0, pureLambdaVariationIntegrand K0 F eta theta0 ∂nu

/--
First-variation data with vanishing geometric/domain response.
This is the run-3 abstraction of the regime where only the `lambda` probe is varied.
-/
def zeroGeometricVariation {theta : Type*} : FirstVariationSplit theta where
  dI0Bulk := fun _ => 0
  dI0Boundary := fun _ => 0
  dI1Bulk := fun _ => 0
  dI1Boundary := fun _ => 0

/-- The standalone `lambda`-channel residual is exactly the constrained combination. -/
theorem lambdaChannelResidual_eq_constraintFunctional {theta : Type*}
    (K0 : Real) (F : LeafFunctionals theta) (theta0 : theta) :
    lambdaChannelResidual K0 F theta0 = constraintFunctional K0 F theta0 := by
  rfl

/-- With zero geometric response, the constrained variation part vanishes identically. -/
theorem deltaConstraint_eq_zero_of_zeroGeometricVariation {theta : Type*}
    (K0 : Real) (theta0 : theta) :
    deltaConstraint K0 (zeroGeometricVariation (theta := theta)) theta0 = 0 := by
  unfold deltaConstraint zeroGeometricVariation dI0 dI1
  ring

/--
If the geometric/domain response vanishes, the full first variation reduces to
the pure-`lambda` channel `eta(theta) * (I1 - K0^2 I0)`.
-/
theorem nonlocalActionFirstVariationIntegrand_eq_pureLambda_of_zeroGeometricVariation
    {theta : Type*} (K0 : Real) (F : LeafFunctionals theta)
    (lambdaFn eta : theta → Real) (theta0 : theta) :
    nonlocalActionFirstVariationIntegrand K0 F lambdaFn eta
        (zeroGeometricVariation (theta := theta)) theta0 =
      pureLambdaVariationIntegrand K0 F eta theta0 := by
  unfold nonlocalActionFirstVariationIntegrand pureLambdaVariationIntegrand
    lambdaChannelResidual
  rw [deltaConstraint_eq_zero_of_zeroGeometricVariation (K0 := K0) (theta0 := theta0)]
  ring

/--
Integrated version of the pure-`lambda` reduction when the geometric response
is identically zero.
-/
theorem nonlocalActionFirstVariation_eq_pureLambda_of_zeroGeometricVariation
    {theta : Type*} [MeasurableSpace theta]
    (nu : Measure theta) (K0 : Real) (F : LeafFunctionals theta)
    (lambdaFn eta : theta → Real) :
    nonlocalActionFirstVariation nu K0 F lambdaFn eta
        (zeroGeometricVariation (theta := theta)) =
      pureLambdaVariation nu K0 F eta := by
  unfold nonlocalActionFirstVariation pureLambdaVariation
  refine integral_congr_ae ?_
  exact Filter.Eventually.of_forall (fun theta0 =>
    nonlocalActionFirstVariationIntegrand_eq_pureLambda_of_zeroGeometricVariation
      (K0 := K0) (F := F) (lambdaFn := lambdaFn) (eta := eta) (theta0 := theta0))

/-- A unit `eta` probe recovers the residual directly at integrand level. -/
theorem pureLambdaVariationIntegrand_eq_residual_of_unitProbe {theta : Type*}
    (K0 : Real) (F : LeafFunctionals theta) (theta0 : theta) :
    pureLambdaVariationIntegrand K0 F (fun _ => (1 : Real)) theta0 =
      lambdaChannelResidual K0 F theta0 := by
  unfold pureLambdaVariationIntegrand
  ring

/--
Integrated unit-probe formula for the pure-`lambda` variation.
This is the lightweight run-3 sense in which a unit probe recovers the
`lambda`-channel residual.
-/
theorem pureLambdaVariation_eq_integral_residual_of_unitProbe
    {theta : Type*} [MeasurableSpace theta]
    (nu : Measure theta) (K0 : Real) (F : LeafFunctionals theta) :
    pureLambdaVariation nu K0 F (fun _ => (1 : Real)) =
      ∫ theta0, lambdaChannelResidual K0 F theta0 ∂nu := by
  unfold pureLambdaVariation
  refine integral_congr_ae ?_
  exact Filter.Eventually.of_forall (fun theta0 =>
    pureLambdaVariationIntegrand_eq_residual_of_unitProbe
      (K0 := K0) (F := F) (theta0 := theta0))

/--
Visible-assumptions recovery theorem for the constraint residual.
If a chosen probe satisfies `eta(theta0) = 1` and the pure-`lambda` variation
vanishes at that same point, then the residual vanishes at that point as well.
-/
theorem lambdaChannelResidual_eq_zero_of_pureLambdaVariationIntegrand_eq_zero_of_unitProbe
    {theta : Type*} (K0 : Real) (F : LeafFunctionals theta)
    (eta : theta → Real) (theta0 : theta)
    (hProbe : eta theta0 = 1)
    (hPure : pureLambdaVariationIntegrand K0 F eta theta0 = 0) :
    lambdaChannelResidual K0 F theta0 = 0 := by
  unfold pureLambdaVariationIntegrand at hPure
  rw [hProbe] at hPure
  change constraintFunctional K0 F theta0 = 0
  simpa [lambdaChannelResidual] using hPure

end

end StaticSanityCheck.Variational
