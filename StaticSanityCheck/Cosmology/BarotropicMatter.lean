import Mathlib.Analysis.Calculus.Deriv.Basic
import Mathlib.Analysis.SpecialFunctions.ExpDeriv
import Mathlib.Analysis.SpecialFunctions.Pow.Real
import Mathlib.Tactic

import StaticSanityCheck.Cosmology.HardConstraint

namespace StaticSanityCheck.Cosmology

set_option autoImplicit false
noncomputable section

/-- Paper barotropic density profile `rho(a) = rho0 * a^(-3 (1+w))`. -/
def barotropicDensity (rho0 w a : Real) : Real :=
  rho0 * a ^ (-3 * (1 + w))

/-- Minisuperspace matter term written as `-N a^3 rho(a)`. -/
def barotropicMatterLagrangianTerm (rho0 w a N : Real) : Real :=
  -(barotropicDensity rho0 w a * a ^ 3 * N)

/-- De Sitter scale factor `a(t) = e^(H t)`. -/
def deSitterScaleFactor (H t : Real) : Real :=
  Real.exp (H * t)

/-- Barotropic density on the de Sitter branch `a(t) = e^(H t)`. -/
def deSitterBarotropicDensity (rho0 w H t : Real) : Real :=
  rho0 * Real.exp (-3 * (1 + w) * H * t)

/--
Reduced hard-branch lapse residual on the de Sitter branch.

This is the paper lapse channel after imposing `H^2 = K0^2 / 3` and removing
the harmless nonvanishing overall de Sitter volume factor.
-/
def deSitterHardBranchReducedLapseResidual
    (K0 κ Λ rho0 w H t lam : Real) : Real :=
  -K0 ^ 2 + Λ + κ * deSitterBarotropicDensity rho0 w H t + 2 * κ * K0 ^ 2 * lam

/--
Paper multiplier profile on the de Sitter hard branch.

This is the explicit solution quoted in the barotropic FRW paragraph of
`Paper/main.tex`.
-/
def deSitterHardBranchLambdaProfile
    (K0 κ Λ rho0 w H : Real) : Real → Real :=
  fun t =>
    -((-K0 ^ 2 + Λ + κ * deSitterBarotropicDensity rho0 w H t) /
      (2 * K0 ^ 2 * κ))

/-- Exact barotropic minisuperspace matter term `-N a^3 rho(a)`. -/
theorem barotropicMatterLagrangianTerm_eq_minus_N_mul_aCube_mul_density
    (rho0 w a N : Real) :
    barotropicMatterLagrangianTerm rho0 w a N =
      -(N * a ^ 3 * barotropicDensity rho0 w a) := by
  unfold barotropicMatterLagrangianTerm
  ring

/--
Paper simplification `-N a^3 rho(a) = -rho0 a^(-3w) N` for a nondegenerate
scale factor.
-/
theorem barotropicMatterLagrangianTerm_eq_minus_rho0_mul_a_negThreeW_mul_N
    (rho0 w a N : Real) (ha : 0 < a) :
    barotropicMatterLagrangianTerm rho0 w a N =
      -rho0 * a ^ (-3 * w) * N := by
  have ha_ne : a ≠ 0 := ne_of_gt ha
  unfold barotropicMatterLagrangianTerm barotropicDensity
  calc
    -(rho0 * a ^ (-3 * (1 + w)) * a ^ 3 * N)
        = -(rho0 * (a ^ (-3 * (1 + w)) * a ^ 3) * N) := by ring
    _ = -(rho0 * a ^ ((-3 * (1 + w)) + ((3 : ℕ) : Real)) * N) := by
      rw [← Real.rpow_add_natCast ha_ne (-3 * (1 + w)) 3]
    _ = -(rho0 * a ^ ((-3 * (1 + w)) + (3 : Real)) * N) := by
      norm_num
    _ = -(rho0 * a ^ (-3 * w) * N) := by
      congr 3
      ring_nf
    _ = -rho0 * a ^ (-3 * w) * N := by ring_nf

/-- The de Sitter density is the barotropic density evaluated on `a(t) = e^(H t)`. -/
theorem deSitterBarotropicDensity_eq_barotropicDensity_of_expScaleFactor
    (rho0 w H t : Real) :
    deSitterBarotropicDensity rho0 w H t =
      barotropicDensity rho0 w (deSitterScaleFactor H t) := by
  unfold deSitterBarotropicDensity barotropicDensity deSitterScaleFactor
  rw [← Real.exp_mul (H * t) (-3 * (1 + w))]
  congr 2
  ring

/--
On the hard branch the barotropic parameters do not alter the Hubble-rate
selection rule `H^2 = K0^2 / 3`.
-/
theorem hardBranchHubbleSq_eq_K0sq_div_three_independent_of_barotropicParameters
    (K0 : Real) (F : FRWMinisuperspaceData) (hHard : onHardBranch K0 F) :
    ∀ _ _ : Real, hubbleSq F = K0 ^ 2 / 3 := by
  intro _ _
  exact hardBranch_selects_deSitterRate K0 F hHard

/--
The reduced de Sitter lapse channel fixes the multiplier profile on the hard
branch.
-/
theorem deSitterHardBranchReducedLapseResidual_eq_zero_iff_lambda_eq_profile
    (K0 κ Λ rho0 w H t lam : Real) (hK0 : K0 ≠ 0) (hκ : κ ≠ 0) :
    deSitterHardBranchReducedLapseResidual K0 κ Λ rho0 w H t lam = 0 ↔
      lam = deSitterHardBranchLambdaProfile K0 κ Λ rho0 w H t := by
  have hK0sq : K0 ^ 2 ≠ 0 := pow_ne_zero 2 hK0
  unfold deSitterHardBranchReducedLapseResidual deSitterHardBranchLambdaProfile
  constructor <;> intro h
  · field_simp [hK0sq, hκ] at h ⊢
    linarith
  · field_simp [hK0sq, hκ] at h ⊢
    linarith

/-- Split form of the hard-branch multiplier profile into vacuum and matter pieces. -/
theorem deSitterHardBranchLambdaProfile_eq_split
    (K0 κ Λ rho0 w H t : Real) (hK0 : K0 ≠ 0) (hκ : κ ≠ 0) :
    deSitterHardBranchLambdaProfile K0 κ Λ rho0 w H t =
      -(-K0 ^ 2 + Λ) / (2 * K0 ^ 2 * κ) -
        deSitterBarotropicDensity rho0 w H t / (2 * K0 ^ 2) := by
  have hK0sq : K0 ^ 2 ≠ 0 := pow_ne_zero 2 hK0
  unfold deSitterHardBranchLambdaProfile
  field_simp [hK0sq, hκ]
  ring

/-- Time derivative of the de Sitter barotropic density profile. -/
theorem deSitterBarotropicDensity_hasDerivAt
    (rho0 w H t : Real) :
    HasDerivAt (deSitterBarotropicDensity rho0 w H)
      (rho0 * (Real.exp (-3 * (1 + w) * H * t) * (-3 * (1 + w) * H))) t := by
  unfold deSitterBarotropicDensity
  have hInner :
      HasDerivAt (fun t : Real => (-3 * (1 + w) * H) * t)
        (-3 * (1 + w) * H) t := by
    simpa [mul_assoc, mul_left_comm, mul_comm] using
      (HasDerivAt.const_mul (-3 * (1 + w) * H) (hasDerivAt_id' t))
  have hExp :
      HasDerivAt (fun t : Real => Real.exp (-3 * (1 + w) * H * t))
        (Real.exp (-3 * (1 + w) * H * t) * (-3 * (1 + w) * H)) t := by
    simpa [mul_assoc, mul_left_comm, mul_comm] using hInner.exp
  simpa [mul_assoc, mul_left_comm, mul_comm] using hExp.const_mul rho0

/-- The paper derivative of the hard-branch multiplier profile. -/
theorem deSitterHardBranchLambdaProfile_hasDerivAt
    (K0 κ Λ rho0 w H t : Real) (hK0 : K0 ≠ 0) (hκ : κ ≠ 0) :
    HasDerivAt (deSitterHardBranchLambdaProfile K0 κ Λ rho0 w H)
      (((3 * H * rho0 * (1 + w)) / (2 * K0 ^ 2)) *
        Real.exp (-3 * (1 + w) * H * t)) t := by
  have hK0sq : K0 ^ 2 ≠ 0 := pow_ne_zero 2 hK0
  let c : Real := (2 * K0 ^ 2)⁻¹
  have hFun :
      deSitterHardBranchLambdaProfile K0 κ Λ rho0 w H =
        fun t =>
          -(-K0 ^ 2 + Λ) / (2 * K0 ^ 2 * κ) -
            deSitterBarotropicDensity rho0 w H t * c := by
    funext u
    rw [deSitterHardBranchLambdaProfile_eq_split K0 κ Λ rho0 w H u hK0 hκ]
    simp [c, div_eq_mul_inv]
  rw [hFun]
  have hDensity :
      HasDerivAt (deSitterBarotropicDensity rho0 w H)
        (rho0 * (Real.exp (-3 * (1 + w) * H * t) * (-3 * (1 + w) * H))) t :=
    deSitterBarotropicDensity_hasDerivAt rho0 w H t
  have hScaled :
      HasDerivAt (fun t => deSitterBarotropicDensity rho0 w H t * c)
        (rho0 * (Real.exp (-3 * (1 + w) * H * t) * (-3 * (1 + w) * H)) * c) t := by
    exact hDensity.mul_const c
  have hConst :
      HasDerivAt (fun _ : Real => -(-K0 ^ 2 + Λ) / (2 * K0 ^ 2 * κ)) 0 t := by
    exact hasDerivAt_const t (-(-K0 ^ 2 + Λ) / (2 * K0 ^ 2 * κ))
  have hSplit :
      HasDerivAt
        (fun t =>
          -(-K0 ^ 2 + Λ) / (2 * K0 ^ 2 * κ) -
            deSitterBarotropicDensity rho0 w H t * c)
        (0 -
          rho0 * (Real.exp (-3 * (1 + w) * H * t) * (-3 * (1 + w) * H)) * c) t := by
    exact hConst.sub hScaled
  convert hSplit using 1
  · dsimp [c]
    field_simp [hK0sq]
    ring

/-- Exact paper derivative formula for the de Sitter hard-branch multiplier. -/
theorem deriv_deSitterHardBranchLambdaProfile
    (K0 κ Λ rho0 w H t : Real) (hK0 : K0 ≠ 0) (hκ : κ ≠ 0) :
    deriv (deSitterHardBranchLambdaProfile K0 κ Λ rho0 w H) t =
      ((3 * H * rho0 * (1 + w)) / (2 * K0 ^ 2)) *
        Real.exp (-3 * (1 + w) * H * t) := by
  exact (deSitterHardBranchLambdaProfile_hasDerivAt
    K0 κ Λ rho0 w H t hK0 hκ).deriv

/-- Special case `w = -1`: the hard-branch multiplier becomes time independent. -/
theorem deriv_deSitterHardBranchLambdaProfile_eq_zero_of_w_eq_neg_one
    (K0 κ Λ rho0 H t : Real) (hK0 : K0 ≠ 0) (hκ : κ ≠ 0) :
    deriv (deSitterHardBranchLambdaProfile K0 κ Λ rho0 (-1) H) t = 0 := by
  rw [deriv_deSitterHardBranchLambdaProfile K0 κ Λ rho0 (-1) H t hK0 hκ]
  ring

/--
Structural paper claim for the hard branch with barotropic matter:
`H^2` stays fixed by the hard selection rule while the lapse channel fixes the
matter-dependent multiplier profile.
-/
theorem barotropicMatter_is_encoded_in_lambda_not_hubble_on_hardBranch
    (K0 κ Λ rho0 w H t lam : Real) (F : FRWMinisuperspaceData)
    (hHard : onHardBranch K0 F)
    (hLapse : deSitterHardBranchReducedLapseResidual K0 κ Λ rho0 w H t lam = 0)
    (hK0 : K0 ≠ 0) (hκ : κ ≠ 0) :
    hubbleSq F = K0 ^ 2 / 3 ∧
      lam = deSitterHardBranchLambdaProfile K0 κ Λ rho0 w H t := by
  constructor
  · exact
      hardBranchHubbleSq_eq_K0sq_div_three_independent_of_barotropicParameters
        K0 F hHard rho0 w
  · exact
      (deSitterHardBranchReducedLapseResidual_eq_zero_iff_lambda_eq_profile
        K0 κ Λ rho0 w H t lam hK0 hκ).mp hLapse

end

end StaticSanityCheck.Cosmology
