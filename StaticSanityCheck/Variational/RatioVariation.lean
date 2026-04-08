import Mathlib.Analysis.Calculus.Deriv.Basic
import Mathlib.Tactic

import StaticSanityCheck.Variational.LeafFunctionals

namespace StaticSanityCheck.Variational

set_option autoImplicit false
noncomputable section

/--
Quotient-rule theorem behind the paper identity `δQ = (I0 δI1 - I1 δI0) / I0^2`.
It packages the exact first variation of a real ratio along a one-parameter
variation whenever the denominator stays nonzero at the expansion point.
-/
theorem hasDerivAt_ratio
    {I0 I1 : Real → Real} {ε0 dI0 dI1 : Real}
    (h0 : I0 ε0 ≠ 0)
    (hI0 : HasDerivAt I0 dI0 ε0)
    (hI1 : HasDerivAt I1 dI1 ε0) :
    HasDerivAt (fun ε => I1 ε / I0 ε)
      ((I0 ε0 * dI1 - I1 ε0 * dI0) / (I0 ε0) ^ 2) ε0 := by
  convert hI1.div hI0 h0 using 1
  ring

/-- Abstract first variation of the normalized leafwise ratio. -/
def deltaQ {θ : Type*} (F : LeafFunctionals θ) (δF : FirstVariationSplit θ) (θ0 : θ) : Real :=
  (F.I0 θ0 * dI1 δF θ0 - F.I1 θ0 * dI0 δF θ0) / (F.I0 θ0) ^ 2

/-- Bulk contribution to the first variation of the normalized ratio. -/
def deltaQBulk {θ : Type*} (F : LeafFunctionals θ) (δF : FirstVariationSplit θ) (θ0 : θ) : Real :=
  (F.I0 θ0 * δF.dI1Bulk θ0 - F.I1 θ0 * δF.dI0Bulk θ0) / (F.I0 θ0) ^ 2

/-- Boundary contribution to the first variation of the normalized ratio. -/
def deltaQBoundary {θ : Type*} (F : LeafFunctionals θ) (δF : FirstVariationSplit θ) (θ0 : θ) :
    Real :=
  (F.I0 θ0 * δF.dI1Boundary θ0 - F.I1 θ0 * δF.dI0Boundary θ0) / (F.I0 θ0) ^ 2

/--
Mismatch controlling the normalized channel:
`δI1 - Q δI0`.

This is the exact quantity whose size governs the infrared suppression of
`δQ`, because `δQ = (δI1 - Q δI0) / I0` whenever `I0 ≠ 0`.
-/
def normalizedChannelMismatch {θ : Type*}
    (F : LeafFunctionals θ) (δF : FirstVariationSplit θ) (θ0 : θ) : Real :=
  dI1 δF θ0 - Q F θ0 * dI0 δF θ0

/-- Exact algebraic first-variation formula for the normalized ratio `Q`. -/
theorem deltaQ_eq_ratio_formula {θ : Type*}
    (F : LeafFunctionals θ) (δF : FirstVariationSplit θ) (θ0 : θ) :
    deltaQ F δF θ0 = (F.I0 θ0 * dI1 δF θ0 - F.I1 θ0 * dI0 δF θ0) / (F.I0 θ0) ^ 2 := by
  rfl

/--
Exact reformulation of the normalized first variation as
`(δI1 - Q δI0) / I0`.

This is the theorem-level algebraic identity behind the paper infrared
suppression statement for the normalized channel.
-/
theorem deltaQ_eq_mismatch_div_I0 {θ : Type*}
    (F : LeafFunctionals θ) (δF : FirstVariationSplit θ) (θ0 : θ)
    (h0 : F.I0 θ0 ≠ 0) :
    deltaQ F δF θ0 = normalizedChannelMismatch F δF θ0 / F.I0 θ0 := by
  unfold deltaQ normalizedChannelMismatch Q dI0 dI1
  field_simp [h0]

/--
Bulk/boundary decomposition of the normalized first variation.
This matches the paper split between interior response and induced domain-shape
response in the channel `δQ`.
-/
theorem deltaQ_eq_bulk_add_boundary {θ : Type*}
    (F : LeafFunctionals θ) (δF : FirstVariationSplit θ) (θ0 : θ)
    (h0 : F.I0 θ0 ≠ 0) :
    deltaQ F δF θ0 = deltaQBulk F δF θ0 + deltaQBoundary F δF θ0 := by
  unfold deltaQ deltaQBulk deltaQBoundary dI0 dI1
  field_simp [h0]
  ring

/--
Compact boundary formula for the normalized channel.
When the boundary injections are denoted `b0`, `b1`, the boundary piece is
`(b1 I0 - b0 I1) / I0^2`, matching the paper formula.
-/
theorem deltaQBoundary_eq_injection_formula {θ : Type*}
    (F : LeafFunctionals θ) (δF : FirstVariationSplit θ) (θ0 : θ)
    (b0 b1 : Real)
    (hb0 : b0 = δF.dI0Boundary θ0)
    (hb1 : b1 = δF.dI1Boundary θ0) :
    deltaQBoundary F δF θ0 = (b1 * F.I0 θ0 - b0 * F.I1 θ0) / (F.I0 θ0) ^ 2 := by
  simp [deltaQBoundary, hb0, hb1, mul_comm]

/--
Direct infrared-suppression bound for the normalized channel.

If the mismatch `δI1 - Q δI0` is bounded by a constant `C` while `I0 > 0`,
then the normalized response is bounded by `C / I0`.

This is the honest theorem-level form of the paper scaling statement
`δQ = O(1 / I0)`.
-/
theorem norm_deltaQ_le_const_div_I0_of_norm_mismatch_le {θ : Type*}
    (F : LeafFunctionals θ) (δF : FirstVariationSplit θ) (θ0 : θ) {C : Real}
    (hI0 : 0 < F.I0 θ0)
    (hMismatch : ‖normalizedChannelMismatch F δF θ0‖ ≤ C) :
    ‖deltaQ F δF θ0‖ ≤ C / F.I0 θ0 := by
  have h0 : F.I0 θ0 ≠ 0 := ne_of_gt hI0
  rw [deltaQ_eq_mismatch_div_I0 (F := F) (δF := δF) (θ0 := θ0) h0]
  have hNorm :
      ‖normalizedChannelMismatch F δF θ0 / F.I0 θ0‖ =
        ‖normalizedChannelMismatch F δF θ0‖ / F.I0 θ0 := by
    simp [norm_div, Real.norm_eq_abs, abs_of_pos hI0]
  rw [hNorm]
  exact div_le_div_of_nonneg_right hMismatch (le_of_lt hI0)

end

end StaticSanityCheck.Variational
