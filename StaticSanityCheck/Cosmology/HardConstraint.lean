import Mathlib.Tactic

import StaticSanityCheck.Cosmology.FRWBasic

namespace StaticSanityCheck.Cosmology

set_option autoImplicit false
noncomputable section

/-- Homogeneous hard-constraint residual `K^2 - K0^2`. -/
def hardConstraintResidual (K0 : Real) (F : FRWMinisuperspaceData) : Real :=
  homogeneousK2 F - K0 ^ 2

/-- Proposition that the homogeneous FRW data lie on the hard branch. -/
def onHardBranch (K0 : Real) (F : FRWMinisuperspaceData) : Prop :=
  hardConstraintResidual K0 F = 0

/-- Exact paper selection rule `K^2 = K0^2 <-> H^2 = K0^2 / 3`. -/
theorem hardConstraintResidual_eq_zero_iff_hubbleSq_eq_K0sq_div_three
    (K0 : Real) (F : FRWMinisuperspaceData) :
    hardConstraintResidual K0 F = 0 ↔ hubbleSq F = K0 ^ 2 / 3 := by
  unfold hardConstraintResidual homogeneousK2 hubbleSq
  constructor <;> intro h <;> nlinarith

/-- Proposition-level version of the homogeneous hard-branch selection rule. -/
theorem onHardBranch_iff_hubbleSq_eq_K0sq_div_three
    (K0 : Real) (F : FRWMinisuperspaceData) :
    onHardBranch K0 F ↔ hubbleSq F = K0 ^ 2 / 3 := by
  exact hardConstraintResidual_eq_zero_iff_hubbleSq_eq_K0sq_div_three K0 F

/-- On the hard branch, the normalized homogeneous average equals `K0^2`. -/
theorem homogeneousQ_eq_K0sq_of_onHardBranch
    (K0 : Real) (F : FRWMinisuperspaceData)
    (hI0 : homogeneousI0 F ≠ 0) (hHard : onHardBranch K0 F) :
    homogeneousQ F = K0 ^ 2 := by
  rw [homogeneousQ_eq_homogeneousK2 (F := F) hI0]
  unfold onHardBranch hardConstraintResidual at hHard
  linarith

/-- Paper de Sitter selection rule `H^2 = K0^2 / 3` on the hard branch. -/
theorem hardBranch_selects_deSitterRate
    (K0 : Real) (F : FRWMinisuperspaceData) (hHard : onHardBranch K0 F) :
    hubbleSq F = K0 ^ 2 / 3 := by
  exact (onHardBranch_iff_hubbleSq_eq_K0sq_div_three K0 F).mp hHard

end

end StaticSanityCheck.Cosmology
