import Mathlib.Tactic

import StaticSanityCheck.Cosmology.BarotropicMatter
import StaticSanityCheck.Cosmology.SoftClosure

namespace StaticSanityCheck.Cosmology

set_option autoImplicit false
noncomputable section

/--
Notebook-08 generic lapse-channel multiplier formula
`lamGeneric = -( -3 h2 + Lambda + kappa rh)/(6 h2 kappa)`.
-/
def genericMultiplierFormula (h2 kappa Lambda rho : Real) : Real :=
  -((-3 * h2 + Lambda + kappa * rho) / (6 * h2 * kappa))

/--
Hard-branch multiplier profile written in the same form as the existing
de Sitter hard-branch profile, but with an abstract matter density input.
-/
def hardBranchLambdaProfile (K0 kappa Lambda rho : Real) : Real :=
  -((-K0 ^ 2 + Lambda + kappa * rho) / (2 * K0 ^ 2 * kappa))

/-- Generic multiplier specialized to the hard branch `H^2 = K0^2 / 3`. -/
def hardBranchGenericMultiplier (K0 kappa Lambda rho : Real) : Real :=
  genericMultiplierFormula (K0 ^ 2 / 3) kappa Lambda rho

/-- Generic multiplier specialized to the soft branch `H^2(a)`. -/
def softBranchMultiplierProfile (K0 sigma kappa Lambda rho a : Real) : Real :=
  genericMultiplierFormula (softBranchHubbleSq K0 sigma a) kappa Lambda rho

/-- The abstract generic multiplier is exactly the notebook `lamGeneric` expression. -/
theorem genericMultiplierFormula_eq_notebookForm
    (h2 kappa Lambda rho : Real) :
    genericMultiplierFormula h2 kappa Lambda rho =
      -((-3 * h2 + Lambda + kappa * rho) / (6 * h2 * kappa)) := by
  rfl

/--
Paper form of the hard-branch multiplier:
`lambda_hard = (K0^2 - Lambda - kappa rho) / (2 kappa K0^2)`.
-/
theorem hardBranchLambdaProfile_eq_paperForm
    (K0 kappa Lambda rho : Real) (hK0 : K0 ≠ 0) (hKappa : kappa ≠ 0) :
    hardBranchLambdaProfile K0 kappa Lambda rho =
      (K0 ^ 2 - Lambda - kappa * rho) / (2 * kappa * K0 ^ 2) := by
  have hK0sq : K0 ^ 2 ≠ 0 := pow_ne_zero 2 hK0
  unfold hardBranchLambdaProfile
  field_simp [hK0sq, hKappa]
  ring

/--
Specializing the generic lapse-channel multiplier to the hard branch recovers
the paper hard-branch profile.
-/
theorem hardBranchGenericMultiplier_eq_hardBranchLambdaProfile
    (K0 kappa Lambda rho : Real) (hK0 : K0 ≠ 0) (hKappa : kappa ≠ 0) :
    hardBranchGenericMultiplier K0 kappa Lambda rho =
      hardBranchLambdaProfile K0 kappa Lambda rho := by
  have hK0sq : K0 ^ 2 ≠ 0 := pow_ne_zero 2 hK0
  unfold hardBranchGenericMultiplier genericMultiplierFormula hardBranchLambdaProfile
  field_simp [hK0sq, hKappa]
  ring

/--
On the hard branch, the generic multiplier evaluated on the actual FRW Hubble
rate coincides with the hard-branch profile.
-/
theorem genericMultiplierFormula_eq_hardBranchLambdaProfile_of_onHardBranch
    (K0 kappa Lambda rho : Real) (F : FRWMinisuperspaceData)
    (hHard : onHardBranch K0 F) (hK0 : K0 ≠ 0) (hKappa : kappa ≠ 0) :
    genericMultiplierFormula (hubbleSq F) kappa Lambda rho =
      hardBranchLambdaProfile K0 kappa Lambda rho := by
  rw [hardBranch_selects_deSitterRate K0 F hHard]
  exact hardBranchGenericMultiplier_eq_hardBranchLambdaProfile
    K0 kappa Lambda rho hK0 hKappa

/--
The abstract hard-branch profile reproduces the existing barotropic de Sitter
profile once the density input is taken to be `rho(a(t))`.
-/
theorem hardBranchLambdaProfile_eq_deSitterHardBranchLambdaProfile
    (K0 kappa Lambda rho0 w H t : Real) :
    hardBranchLambdaProfile K0 kappa Lambda
        (deSitterBarotropicDensity rho0 w H t) =
      deSitterHardBranchLambdaProfile K0 kappa Lambda rho0 w H t := by
  rfl

/--
Direct bridge from the generic multiplier on the hard branch to the existing
de Sitter hard-branch profile.
-/
theorem genericMultiplierFormula_eq_deSitterHardBranchLambdaProfile_of_onHardBranch
    (K0 kappa Lambda rho0 w H t : Real) (F : FRWMinisuperspaceData)
    (hHard : onHardBranch K0 F) (hK0 : K0 ≠ 0) (hKappa : kappa ≠ 0) :
    genericMultiplierFormula (hubbleSq F) kappa Lambda
        (deSitterBarotropicDensity rho0 w H t) =
      deSitterHardBranchLambdaProfile K0 kappa Lambda rho0 w H t := by
  rw [genericMultiplierFormula_eq_hardBranchLambdaProfile_of_onHardBranch
    K0 kappa Lambda (deSitterBarotropicDensity rho0 w H t) F hHard hK0 hKappa]
  exact hardBranchLambdaProfile_eq_deSitterHardBranchLambdaProfile
    K0 kappa Lambda rho0 w H t

/-- On the soft branch, the FRW Hubble rate is exactly the evolving soft law. -/
theorem softClosure_selects_evolvingRate
    (K0 sigma : Real) (F : FRWMinisuperspaceData) (ha : F.a ≠ 0)
    (hSoft : onSoftClosureBranch K0 sigma F) :
    hubbleSq F = softBranchHubbleSq K0 sigma F.a := by
  exact (onSoftClosureBranch_iff_hubbleSq_eq_softBranchHubbleSq
    K0 sigma F ha).mp hSoft

/--
Once the soft branch is imposed, the generic multiplier can be rewritten using
the exact soft-branch `H^2(a)` formula.
-/
theorem genericMultiplierFormula_eq_softBranchMultiplierProfile_of_onSoftClosureBranch
    (K0 sigma kappa Lambda rho : Real) (F : FRWMinisuperspaceData) (ha : F.a ≠ 0)
    (hSoft : onSoftClosureBranch K0 sigma F) :
    genericMultiplierFormula (hubbleSq F) kappa Lambda rho =
      softBranchMultiplierProfile K0 sigma kappa Lambda rho F.a := by
  unfold softBranchMultiplierProfile
  rw [softClosure_selects_evolvingRate K0 sigma F ha hSoft]

/-- The soft Hubble law reduces to the hard de Sitter value when `sigma = 0`. -/
theorem softBranchHubbleSq_zeroSigma_eq_hardRate (K0 a : Real) :
    softBranchHubbleSq K0 0 a = K0 ^ 2 / 3 := by
  unfold softBranchHubbleSq
  ring

/-- At zero soft residual, the soft constraint residual is exactly the hard one. -/
theorem softConstraintResidual_zero_eq_hardConstraintResidual
    (K0 : Real) (F : FRWMinisuperspaceData) :
    softConstraintResidual K0 0 F = hardConstraintResidual K0 F := by
  unfold softConstraintResidual
  ring

/-- The proposition-level soft branch at `sigma = 0` is exactly the hard branch. -/
theorem onSoftClosureBranch_zero_iff_onHardBranch
    (K0 : Real) (F : FRWMinisuperspaceData) :
    onSoftClosureBranch K0 0 F ↔ onHardBranch K0 F := by
  unfold onSoftClosureBranch onHardBranch
  rw [softConstraintResidual_zero_eq_hardConstraintResidual]

/--
At `sigma = 0`, the soft multiplier package collapses to the hard-branch
generic specialization.
-/
theorem softBranchMultiplierProfile_zeroSigma_eq_hardBranchGenericMultiplier
    (K0 kappa Lambda rho a : Real) :
    softBranchMultiplierProfile K0 0 kappa Lambda rho a =
      hardBranchGenericMultiplier K0 kappa Lambda rho := by
  unfold softBranchMultiplierProfile hardBranchGenericMultiplier
  rw [softBranchHubbleSq_zeroSigma_eq_hardRate]

/--
Bridge theorem: the hard branch is exactly the zero-soft-residual
specialization of the soft package, both at the constraint level and at the
generic multiplier level.
-/
theorem hardBranch_is_zeroSigma_soft_limit
    (K0 kappa Lambda rho : Real) (F : FRWMinisuperspaceData) (ha : F.a ≠ 0)
    (hSoft : onSoftClosureBranch K0 0 F) :
    onHardBranch K0 F ∧
      genericMultiplierFormula (hubbleSq F) kappa Lambda rho =
        hardBranchGenericMultiplier K0 kappa Lambda rho := by
  constructor
  · exact (onSoftClosureBranch_zero_iff_onHardBranch K0 F).mp hSoft
  · rw [genericMultiplierFormula_eq_softBranchMultiplierProfile_of_onSoftClosureBranch
      K0 0 kappa Lambda rho F ha hSoft]
    exact softBranchMultiplierProfile_zeroSigma_eq_hardBranchGenericMultiplier
      K0 kappa Lambda rho F.a

/--
Exact symbolic transition anchor from notebook 09:
at the algebraic condition `sigma = K0^2 a^3`, the effective equation of state
hits `-1/2`.
-/
theorem softBranchEffectiveEOS_eq_neg_one_half_of_transitionCondition
    (K0 sigma a : Real) (ha : 0 < a) (hSigma : 0 < sigma)
    (hTransition : sigma = K0 ^ 2 * a ^ 3) :
    softBranchEffectiveEOS K0 sigma a = -(1 : Real) / 2 := by
  exact (softBranchEffectiveEOS_eq_neg_one_half_iff K0 sigma a ha hSigma).mpr
    hTransition

/-- Exact transition-scale anchor `aTransition = (sigma / K0^2)^(1/3)`. -/
def softBranchTransitionScale (K0 sigma : Real) : Real :=
  (sigma / K0 ^ 2) ^ ((3 : Real)⁻¹)

/-- The exact transition scale is positive for positive `sigma` and nonzero `K0`. -/
theorem softBranchTransitionScale_pos (K0 sigma : Real)
    (hSigma : 0 < sigma) (hK0 : K0 ≠ 0) :
    0 < softBranchTransitionScale K0 sigma := by
  unfold softBranchTransitionScale
  have hRatioPos : 0 < sigma / K0 ^ 2 := by
    exact div_pos hSigma (sq_pos_of_ne_zero hK0)
  exact Real.rpow_pos_of_pos hRatioPos _

/-- Cubing the transition anchor recovers the exact ratio `sigma / K0^2`. -/
theorem softBranchTransitionScale_pow_three (K0 sigma : Real)
    (hSigma : 0 < sigma) :
    softBranchTransitionScale K0 sigma ^ 3 = sigma / K0 ^ 2 := by
  unfold softBranchTransitionScale
  have hRatioNonneg : 0 ≤ sigma / K0 ^ 2 := by
    exact div_nonneg hSigma.le (sq_nonneg K0)
  simpa using Real.rpow_inv_natCast_pow hRatioNonneg (by norm_num : (3 : Nat) ≠ 0)

/-- The exact transition anchor satisfies the notebook-09 transition condition. -/
theorem softBranchTransitionScale_satisfies_transitionCondition (K0 sigma : Real)
    (hSigma : 0 < sigma) (hK0 : K0 ≠ 0) :
    sigma = K0 ^ 2 * softBranchTransitionScale K0 sigma ^ 3 := by
  have hK0sq : K0 ^ 2 ≠ 0 := pow_ne_zero 2 hK0
  rw [softBranchTransitionScale_pow_three K0 sigma hSigma]
  field_simp [hK0sq]

/-- At the exact cube-root transition anchor, `w_eff = -1/2`. -/
theorem softBranchEffectiveEOS_eq_neg_one_half_at_transitionScale
    (K0 sigma : Real) (hSigma : 0 < sigma) (hK0 : K0 ≠ 0) :
    softBranchEffectiveEOS K0 sigma (softBranchTransitionScale K0 sigma) = -(1 : Real) / 2 := by
  apply softBranchEffectiveEOS_eq_neg_one_half_of_transitionCondition K0 sigma
    (softBranchTransitionScale K0 sigma)
  · exact softBranchTransitionScale_pos K0 sigma hSigma hK0
  · exact hSigma
  · exact softBranchTransitionScale_satisfies_transitionCondition K0 sigma hSigma hK0

end

end StaticSanityCheck.Cosmology
