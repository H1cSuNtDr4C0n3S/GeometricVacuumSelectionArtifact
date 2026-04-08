import Mathlib.Tactic

namespace StaticSanityCheck.Variational

set_option autoImplicit false
noncomputable section

/--
Abstract leafwise denominator/numerator data for a single label type `θ`.
This is the minimal theorem-level scaffold behind the paper functionals
`I0[θ]`, `I1[θ]`, and their normalized ratio.
-/
structure LeafFunctionals (θ : Type*) where
  I0 : θ → Real
  I1 : θ → Real

/-- The normalized leafwise ratio `Q[θ] = I1[θ] / I0[θ]`. -/
def Q {θ : Type*} (F : LeafFunctionals θ) (θ0 : θ) : Real :=
  F.I1 θ0 / F.I0 θ0

/-- The leafwise constrained combination `C[θ] = I1[θ] - K0^2 I0[θ]`. -/
def constraintFunctional {θ : Type*} (K0 : Real) (F : LeafFunctionals θ) (θ0 : θ) : Real :=
  F.I1 θ0 - K0^2 * F.I0 θ0

/--
Abstract first-order bulk/boundary split for the variations of `I0` and `I1`.
This packages the algebraic data behind the paper schematic
`δI_a = δI_a^bulk + δI_a^∂D`.
-/
structure FirstVariationSplit (θ : Type*) where
  dI0Bulk : θ → Real
  dI0Boundary : θ → Real
  dI1Bulk : θ → Real
  dI1Boundary : θ → Real

/-- Total first-order variation of `I0`. -/
def dI0 {θ : Type*} (δF : FirstVariationSplit θ) (θ0 : θ) : Real :=
  δF.dI0Bulk θ0 + δF.dI0Boundary θ0

/-- Total first-order variation of `I1`. -/
def dI1 {θ : Type*} (δF : FirstVariationSplit θ) (θ0 : θ) : Real :=
  δF.dI1Bulk θ0 + δF.dI1Boundary θ0

/-- Exact bulk/boundary split of the total variation of `I0`. -/
theorem dI0_eq_bulk_add_boundary {θ : Type*} (δF : FirstVariationSplit θ) (θ0 : θ) :
    dI0 δF θ0 = δF.dI0Bulk θ0 + δF.dI0Boundary θ0 := by
  rfl

/-- Exact bulk/boundary split of the total variation of `I1`. -/
theorem dI1_eq_bulk_add_boundary {θ : Type*} (δF : FirstVariationSplit θ) (θ0 : θ) :
    dI1 δF θ0 = δF.dI1Bulk θ0 + δF.dI1Boundary θ0 := by
  rfl

end

end StaticSanityCheck.Variational
