import Mathlib.MeasureTheory.Integral.Bochner.Basic
import Mathlib.Tactic

import StaticSanityCheck.Variational.RatioVariation

namespace StaticSanityCheck.Variational

open MeasureTheory

set_option autoImplicit false
noncomputable section

/-- Boundary contribution to the first variation of the constrained combination. -/
def deltaConstraintBoundary {θ : Type*} (K0 : Real) (δF : FirstVariationSplit θ) (θ0 : θ) : Real :=
  δF.dI1Boundary θ0 - K0 ^ 2 * δF.dI0Boundary θ0

/-- Bulk contribution to the first variation of the constrained combination. -/
def deltaConstraintBulk {θ : Type*} (K0 : Real) (δF : FirstVariationSplit θ) (θ0 : θ) : Real :=
  δF.dI1Bulk θ0 - K0 ^ 2 * δF.dI0Bulk θ0

/-- Total first variation of the constrained combination `I1 - K0^2 I0`. -/
def deltaConstraint {θ : Type*} (K0 : Real) (δF : FirstVariationSplit θ) (θ0 : θ) : Real :=
  dI1 δF θ0 - K0 ^ 2 * dI0 δF θ0

/-- Pointwise non-local action density `λ(θ) (I1[θ] - K0^2 I0[θ])`. -/
def nonlocalActionIntegrand {θ : Type*}
    (K0 : Real) (F : LeafFunctionals θ) (lambdaFn : θ → Real) (θ0 : θ) : Real :=
  lambdaFn θ0 * constraintFunctional K0 F θ0

/--
Abstract non-local action `∫ dθ λ(θ) (I1[θ] - K0^2 I0[θ])`.
This is the theorem-level Lean scaffold behind the paper action term.
-/
def nonlocalAction {θ : Type*} [MeasurableSpace θ]
    (ν : Measure θ) (K0 : Real) (F : LeafFunctionals θ) (lambdaFn : θ → Real) : Real :=
  ∫ θ0, nonlocalActionIntegrand K0 F lambdaFn θ0 ∂ν

/-- Pointwise first variation of the non-local action density. -/
def nonlocalActionFirstVariationIntegrand {θ : Type*}
    (K0 : Real) (F : LeafFunctionals θ) (lambdaFn η : θ → Real)
    (δF : FirstVariationSplit θ) (θ0 : θ) : Real :=
  η θ0 * constraintFunctional K0 F θ0 + lambdaFn θ0 * deltaConstraint K0 δF θ0

/-- Integrated first variation of the non-local action. -/
def nonlocalActionFirstVariation {θ : Type*} [MeasurableSpace θ]
    (ν : Measure θ) (K0 : Real) (F : LeafFunctionals θ) (lambdaFn η : θ → Real)
    (δF : FirstVariationSplit θ) : Real :=
  ∫ θ0, nonlocalActionFirstVariationIntegrand K0 F lambdaFn η δF θ0 ∂ν

/--
Exact bulk/boundary split of the first variation of the constrained
combination `I1 - K0^2 I0`.
-/
theorem deltaConstraint_eq_bulk_add_boundary {θ : Type*}
    (K0 : Real) (δF : FirstVariationSplit θ) (θ0 : θ) :
    deltaConstraint K0 δF θ0 =
      deltaConstraintBulk K0 δF θ0 + deltaConstraintBoundary K0 δF θ0 := by
  unfold deltaConstraint deltaConstraintBulk deltaConstraintBoundary dI0 dI1
  ring

/--
Pointwise lambda-channel variation identity for the non-local action.
This matches the paper decomposition into the `η` constraint-enforcement term
plus the geometric response term proportional to `λ`.
-/
theorem nonlocalActionFirstVariationIntegrand_eq_lambda_add_response {θ : Type*}
    (K0 : Real) (F : LeafFunctionals θ) (lambdaFn η : θ → Real)
    (δF : FirstVariationSplit θ) (θ0 : θ) :
    nonlocalActionFirstVariationIntegrand K0 F lambdaFn η δF θ0 =
      η θ0 * constraintFunctional K0 F θ0 + lambdaFn θ0 * deltaConstraint K0 δF θ0 := by
  rfl

/--
Pointwise bulk/boundary split of the action variation.
This is the abstract Lean analogue of the paper formula separating
`δS_NL` into lambda, bulk, and boundary channels.
-/
theorem nonlocalActionFirstVariationIntegrand_eq_lambda_bulk_boundary {θ : Type*}
    (K0 : Real) (F : LeafFunctionals θ) (lambdaFn η : θ → Real)
    (δF : FirstVariationSplit θ) (θ0 : θ) :
    nonlocalActionFirstVariationIntegrand K0 F lambdaFn η δF θ0 =
      (η θ0 * constraintFunctional K0 F θ0 + lambdaFn θ0 * deltaConstraintBulk K0 δF θ0) +
        lambdaFn θ0 * deltaConstraintBoundary K0 δF θ0 := by
  rw [nonlocalActionFirstVariationIntegrand_eq_lambda_add_response]
  rw [deltaConstraint_eq_bulk_add_boundary]
  ring

/--
Integrated bulk/boundary split of the first variation of the non-local action.
This packages the abstract content of the paper identity for `δS_NL`.
-/
theorem nonlocalActionFirstVariation_eq_lambda_bulk_boundary {θ : Type*} [MeasurableSpace θ]
    (ν : Measure θ) (K0 : Real) (F : LeafFunctionals θ) (lambdaFn η : θ → Real)
    (δF : FirstVariationSplit θ)
    (hMain :
      Integrable
        (fun θ0 =>
          η θ0 * constraintFunctional K0 F θ0 + lambdaFn θ0 * deltaConstraintBulk K0 δF θ0)
        ν)
    (hBoundary :
      Integrable (fun θ0 => lambdaFn θ0 * deltaConstraintBoundary K0 δF θ0) ν) :
    nonlocalActionFirstVariation ν K0 F lambdaFn η δF =
      (∫ θ0, η θ0 * constraintFunctional K0 F θ0 + lambdaFn θ0 * deltaConstraintBulk K0 δF θ0 ∂ν) +
        ∫ θ0, lambdaFn θ0 * deltaConstraintBoundary K0 δF θ0 ∂ν := by
  unfold nonlocalActionFirstVariation
  have hPointwise :
      (fun θ0 => nonlocalActionFirstVariationIntegrand K0 F lambdaFn η δF θ0) =
        (fun θ0 =>
          (η θ0 * constraintFunctional K0 F θ0 + lambdaFn θ0 * deltaConstraintBulk K0 δF θ0) +
            lambdaFn θ0 * deltaConstraintBoundary K0 δF θ0) := by
    funext θ0
    exact nonlocalActionFirstVariationIntegrand_eq_lambda_bulk_boundary
      (K0 := K0) (F := F) (lambdaFn := lambdaFn) (η := η) (δF := δF) (θ0 := θ0)
  rw [hPointwise]
  simpa using integral_add hMain hBoundary

end

end StaticSanityCheck.Variational
