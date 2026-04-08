import Mathlib.Analysis.Calculus.Deriv.Basic
import Mathlib.Analysis.SpecialFunctions.Pow.Real
import Mathlib.Tactic

import StaticSanityCheck.Cosmology.HardConstraint

namespace StaticSanityCheck.Cosmology

set_option autoImplicit false
noncomputable section

/--
Soft finite-domain inspired closure of the normalized FRW constraint channel.

This is the paper/notebook-07 residual
`(3 H^2 - K0^2) - sigma / a^3`.
-/
def softConstraintResidual (K0 sigma : Real) (F : FRWMinisuperspaceData) : Real :=
  hardConstraintResidual K0 F - sigma / F.a ^ 3

/-- Proposition that the FRW data lie on the effective soft-closure branch. -/
def onSoftClosureBranch (K0 sigma : Real) (F : FRWMinisuperspaceData) : Prop :=
  softConstraintResidual K0 sigma F = 0

/--
Explicit evolving soft branch
`H^2(a) = K0^2 / 3 + sigma / (3 a^3)`.

It is written using an inverse power so the later derivative theorem follows
the notebook identity exactly.
-/
def softBranchHubbleSq (K0 sigma a : Real) : Real :=
  K0 ^ 2 / 3 + (sigma / 3) * (a ^ 3)⁻¹

/-- Present-epoch soft-branch value `H0^2 = H^2(1) = (K0^2 + sigma) / 3`. -/
def softBranchHubbleSqAtOne (K0 sigma : Real) : Real :=
  softBranchHubbleSq K0 sigma 1

/-- LCDM-like matter fraction `Omega_m0 = sigma / (K0^2 + sigma)`. -/
def softOmegaM0 (K0 sigma : Real) : Real :=
  sigma / (K0 ^ 2 + sigma)

/-- LCDM-like vacuum fraction `Omega_L0 = K0^2 / (K0^2 + sigma)`. -/
def softOmegaLambda0 (K0 sigma : Real) : Real :=
  K0 ^ 2 / (K0 ^ 2 + sigma)

/--
Effective equation of state computed from the branch formula
`w_eff = -1 - (a / (3 H^2)) d(H^2)/da`.
-/
def softBranchEffectiveEOSFromHubbleSq (K0 sigma a : Real) : Real :=
  -1 - (a / (3 * softBranchHubbleSq K0 sigma a)) *
    deriv (softBranchHubbleSq K0 sigma) a

/-- Closed-form paper expression `w_eff(a) = -1 + sigma / (sigma + K0^2 a^3)`. -/
def softBranchEffectiveEOS (K0 sigma a : Real) : Real :=
  -1 + sigma / (sigma + K0 ^ 2 * a ^ 3)

/-- Paper form of the soft branch written with `sigma / (3 a^3)`. -/
theorem softBranchHubbleSq_eq_paperForm (K0 sigma a : Real) :
    softBranchHubbleSq K0 sigma a = K0 ^ 2 / 3 + sigma / (3 * a ^ 3) := by
  unfold softBranchHubbleSq
  by_cases ha : a = 0
  · simp [ha]
  · have ha3 : a ^ 3 ≠ 0 := pow_ne_zero 3 ha
    field_simp [ha3]

/--
The effective soft residual vanishes exactly when the Hubble law takes the
explicit evolving branch form.
-/
theorem softConstraintResidual_eq_zero_iff_hubbleSq_eq_softBranchHubbleSq
    (K0 sigma : Real) (F : FRWMinisuperspaceData) (ha : F.a ≠ 0) :
    softConstraintResidual K0 sigma F = 0 ↔
      hubbleSq F = softBranchHubbleSq K0 sigma F.a := by
  have ha3 : F.a ^ 3 ≠ 0 := pow_ne_zero 3 ha
  rw [softBranchHubbleSq_eq_paperForm]
  unfold softConstraintResidual hardConstraintResidual homogeneousK2
  constructor <;> intro h
  · field_simp [ha3] at h ⊢
    nlinarith
  · field_simp [ha3] at h ⊢
    nlinarith

/-- Proposition-level version of the effective soft-closure branch rule. -/
theorem onSoftClosureBranch_iff_hubbleSq_eq_softBranchHubbleSq
    (K0 sigma : Real) (F : FRWMinisuperspaceData) (ha : F.a ≠ 0) :
    onSoftClosureBranch K0 sigma F ↔ hubbleSq F = softBranchHubbleSq K0 sigma F.a := by
  exact softConstraintResidual_eq_zero_iff_hubbleSq_eq_softBranchHubbleSq K0 sigma F ha

/-- At `a = 1`, the soft branch gives `H0^2 = (K0^2 + sigma) / 3`. -/
theorem softBranchHubbleSqAtOne_eq_K0sq_add_sigma_div_three (K0 sigma : Real) :
    softBranchHubbleSqAtOne K0 sigma = (K0 ^ 2 + sigma) / 3 := by
  unfold softBranchHubbleSqAtOne softBranchHubbleSq
  norm_num
  ring

/-- The LCDM-like soft fractions sum to one. -/
theorem softOmegaM0_add_softOmegaLambda0 (K0 sigma : Real)
    (hDen : K0 ^ 2 + sigma ≠ 0) :
    softOmegaM0 K0 sigma + softOmegaLambda0 K0 sigma = 1 := by
  unfold softOmegaM0 softOmegaLambda0
  field_simp [hDen]
  ring

/-- Positive soft matter fraction under positive soft residual. -/
theorem softOmegaM0_pos (K0 sigma : Real) (hSigma : 0 < sigma) :
    0 < softOmegaM0 K0 sigma := by
  unfold softOmegaM0
  have hDenPos : 0 < K0 ^ 2 + sigma := by
    nlinarith [sq_nonneg K0, hSigma]
  exact div_pos hSigma hDenPos

/-- Nondegenerate soft matter fraction stays below one. -/
theorem softOmegaM0_lt_one (K0 sigma : Real) (hSigma : 0 < sigma) (hK0 : K0 ≠ 0) :
    softOmegaM0 K0 sigma < 1 := by
  unfold softOmegaM0
  have hK0sqPos : 0 < K0 ^ 2 := sq_pos_of_ne_zero hK0
  have hDenPos : 0 < K0 ^ 2 + sigma := by
    linarith
  refine (div_lt_one hDenPos).2 ?_
  linarith

/-- Positive soft vacuum fraction on the nondegenerate branch. -/
theorem softOmegaLambda0_pos (K0 sigma : Real) (hSigma : 0 < sigma) (hK0 : K0 ≠ 0) :
    0 < softOmegaLambda0 K0 sigma := by
  unfold softOmegaLambda0
  have hK0sqPos : 0 < K0 ^ 2 := sq_pos_of_ne_zero hK0
  have hDenPos : 0 < K0 ^ 2 + sigma := by
    linarith
  exact div_pos hK0sqPos hDenPos

/-- Positive soft residual keeps the vacuum fraction below one. -/
theorem softOmegaLambda0_lt_one (K0 sigma : Real) (hSigma : 0 < sigma) :
    softOmegaLambda0 K0 sigma < 1 := by
  unfold softOmegaLambda0
  have hDenPos : 0 < K0 ^ 2 + sigma := by
    nlinarith [sq_nonneg K0, hSigma]
  refine (div_lt_one hDenPos).2 ?_
  linarith [hSigma, sq_nonneg K0]

/--
LCDM-like rewriting of the soft branch:
`H^2(a) = H0^2 (Omega_m0 a^(-3) + Omega_L0)`.
-/
theorem softBranchHubbleSq_eq_LCDMLike (K0 sigma a : Real)
    (ha : a ≠ 0) (hDen : K0 ^ 2 + sigma ≠ 0) :
    softBranchHubbleSq K0 sigma a =
      softBranchHubbleSqAtOne K0 sigma *
        (softOmegaM0 K0 sigma / a ^ 3 + softOmegaLambda0 K0 sigma) := by
  have ha3 : a ^ 3 ≠ 0 := pow_ne_zero 3 ha
  rw [softBranchHubbleSq_eq_paperForm, softBranchHubbleSqAtOne_eq_K0sq_add_sigma_div_three]
  unfold softOmegaM0 softOmegaLambda0
  field_simp [ha3, hDen]
  ring

/-- Derivative of the soft branch `H^2(a) = K0^2/3 + sigma/(3 a^3)`. -/
theorem softBranchHubbleSq_hasDerivAt (K0 sigma a : Real) (ha : a ≠ 0) :
    HasDerivAt (softBranchHubbleSq K0 sigma) (-sigma / a ^ 4) a := by
  have hRewrite :
      softBranchHubbleSq K0 sigma =
        fun x : Real => K0 ^ 2 / 3 + (sigma / 3) * (x ^ 3)⁻¹ := by
    funext x
    unfold softBranchHubbleSq
    rfl
  rw [hRewrite]
  have hConst : HasDerivAt (fun _ : Real => K0 ^ 2 / 3) 0 a := by
    simpa using hasDerivAt_const a (K0 ^ 2 / 3)
  have hPow : HasDerivAt (fun x : Real => x ^ 3) (3 * a ^ 2) a := by
    simpa using (hasDerivAt_id a).pow 3
  have ha3 : a ^ 3 ≠ 0 := pow_ne_zero 3 ha
  have hInv : HasDerivAt (fun x : Real => (x ^ 3)⁻¹) (-(3 * a ^ 2) / (a ^ 3) ^ 2) a := by
    simpa using hPow.inv ha3
  have hScaled :
      HasDerivAt (fun x : Real => (sigma / 3) * (x ^ 3)⁻¹)
        ((sigma / 3) * (-(3 * a ^ 2) / (a ^ 3) ^ 2)) a := by
    simpa [mul_comm, mul_left_comm, mul_assoc] using hInv.const_mul (sigma / 3)
  have hAdd := hConst.add hScaled
  convert hAdd using 1
  · field_simp [ha3]
    ring

/-- Exact derivative formula for the soft branch. -/
theorem deriv_softBranchHubbleSq (K0 sigma a : Real) (ha : a ≠ 0) :
    deriv (softBranchHubbleSq K0 sigma) a = -sigma / a ^ 4 := by
  exact (softBranchHubbleSq_hasDerivAt K0 sigma a ha).deriv

/--
The derivative definition of the soft-branch effective equation of state
reduces to the closed paper formula.
-/
theorem softBranchEffectiveEOSFromHubbleSq_eq_closedForm
    (K0 sigma a : Real) (ha : 0 < a) (hSigma : 0 < sigma) :
    softBranchEffectiveEOSFromHubbleSq K0 sigma a =
      softBranchEffectiveEOS K0 sigma a := by
  have ha_ne : a ≠ 0 := ne_of_gt ha
  have ha3_pos : 0 < a ^ 3 := by positivity
  have hDenPos : 0 < sigma + K0 ^ 2 * a ^ 3 := by
    have hNonneg : 0 ≤ K0 ^ 2 * a ^ 3 := by positivity
    linarith
  have hDen : sigma + K0 ^ 2 * a ^ 3 ≠ 0 := ne_of_gt hDenPos
  rw [softBranchEffectiveEOSFromHubbleSq, deriv_softBranchHubbleSq K0 sigma a ha_ne,
    softBranchEffectiveEOS, softBranchHubbleSq_eq_paperForm]
  field_simp [ha_ne, hDen]
  ring

/-- The soft branch has strictly positive `H^2(a)` for positive `a` and `sigma`. -/
theorem softBranchHubbleSq_pos_of_pos (K0 sigma a : Real) (ha : 0 < a) (hSigma : 0 < sigma) :
    0 < softBranchHubbleSq K0 sigma a := by
  rw [softBranchHubbleSq_eq_paperForm]
  have hConstNonneg : 0 ≤ K0 ^ 2 / 3 := by positivity
  have hTailPos : 0 < sigma / (3 * a ^ 3) := by positivity
  nlinarith

/-- Positive soft residual keeps `w_eff(a)` strictly above `-1`. -/
theorem neg_one_lt_softBranchEffectiveEOS (K0 sigma a : Real)
    (ha : 0 < a) (hSigma : 0 < sigma) :
    -(1 : Real) < softBranchEffectiveEOS K0 sigma a := by
  have hDenPos : 0 < sigma + K0 ^ 2 * a ^ 3 := by
    have hNonneg : 0 ≤ K0 ^ 2 * a ^ 3 := by positivity
    linarith
  have hFracPos : 0 < sigma / (sigma + K0 ^ 2 * a ^ 3) := by
    exact div_pos hSigma hDenPos
  unfold softBranchEffectiveEOS
  linarith

/-- On the nondegenerate soft branch, `w_eff(a)` stays strictly below zero. -/
theorem softBranchEffectiveEOS_lt_zero (K0 sigma a : Real)
    (ha : 0 < a) (hSigma : 0 < sigma) (hK0 : K0 ≠ 0) :
    softBranchEffectiveEOS K0 sigma a < 0 := by
  have hK0sqPos : 0 < K0 ^ 2 := sq_pos_of_ne_zero hK0
  have ha3Pos : 0 < a ^ 3 := by positivity
  have hDenPos : 0 < sigma + K0 ^ 2 * a ^ 3 := by
    positivity
  have hFracLtOne : sigma / (sigma + K0 ^ 2 * a ^ 3) < 1 := by
    refine (div_lt_one hDenPos).2 ?_
    nlinarith
  unfold softBranchEffectiveEOS
  linarith

/-- The effective soft equation of state decreases strictly with `a` on `a > 0`. -/
theorem softBranchEffectiveEOS_strictAntiOn_Ioi (K0 sigma : Real)
    (hSigma : 0 < sigma) (hK0 : K0 ≠ 0) :
    StrictAntiOn (softBranchEffectiveEOS K0 sigma) (Set.Ioi (0 : Real)) := by
  intro a₁ ha₁ a₂ ha₂ hlt
  have ha₁' : 0 < a₁ := by simpa using ha₁
  have ha₂' : 0 < a₂ := by simpa using ha₂
  have hPow : a₁ ^ 3 < a₂ ^ 3 := by
    exact pow_lt_pow_left₀ hlt ha₁'.le (by norm_num)
  have hK0sqPos : 0 < K0 ^ 2 := sq_pos_of_ne_zero hK0
  have hDen1Pos : 0 < sigma + K0 ^ 2 * a₁ ^ 3 := by
    positivity
  have hDenLt : sigma + K0 ^ 2 * a₁ ^ 3 < sigma + K0 ^ 2 * a₂ ^ 3 := by
    nlinarith
  have hFrac :
      sigma / (sigma + K0 ^ 2 * a₂ ^ 3) <
        sigma / (sigma + K0 ^ 2 * a₁ ^ 3) := by
    exact div_lt_div_of_pos_left hSigma hDen1Pos hDenLt
  simpa [softBranchEffectiveEOS] using add_lt_add_left hFrac (-1 : Real)

/--
Transition criterion for the soft branch: the effective equation of state hits
`-1/2` exactly when the matter-like and vacuum-like pieces are equal.
-/
theorem softBranchEffectiveEOS_eq_neg_one_half_iff
    (K0 sigma a : Real) (ha : 0 < a) (hSigma : 0 < sigma) :
    softBranchEffectiveEOS K0 sigma a = -(1 : Real) / 2 ↔
      sigma = K0 ^ 2 * a ^ 3 := by
  have hDenPos : 0 < sigma + K0 ^ 2 * a ^ 3 := by
    have hNonneg : 0 ≤ K0 ^ 2 * a ^ 3 := by positivity
    linarith
  have hDen : sigma + K0 ^ 2 * a ^ 3 ≠ 0 := ne_of_gt hDenPos
  unfold softBranchEffectiveEOS
  constructor <;> intro h
  · field_simp [hDen] at h
    linarith
  · field_simp [hDen]
    linarith

end

end StaticSanityCheck.Cosmology
