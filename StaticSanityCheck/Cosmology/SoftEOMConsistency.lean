import Mathlib.Analysis.SpecialFunctions.Sqrt
import Mathlib.Tactic

import StaticSanityCheck.Cosmology.SoftClosure

namespace StaticSanityCheck.Cosmology

set_option autoImplicit false
noncomputable section

/--
Notebook-07 soft-branch Hubble derivative
`HDot(a) = -sigma / (2 a^3)`.

This is the dust-like evolving branch used in the complete minisuperspace EOM
test behind `Paper/main.tex:904-905`.
-/
def softBranchHubbleDot (sigma a : Real) : Real :=
  -sigma / (2 * a ^ 3)

/--
Notebook-07 scale-factor channel `Ea` after imposing the soft branch data
`N = 1`, `lambda = 0`, `w = 0`, `Lambda = K0^2`, `rho0 = sigma / kappa`,
`aDot = a H`, and `aDDot = a (H^2 + HDot)`.
-/
def softScaleFactorChannelResidual (K0 kappa sigma a : Real) : Real :=
  (3 * a ^ 2 * (3 * softBranchHubbleSq K0 sigma a + 2 * softBranchHubbleDot sigma a - K0 ^ 2)) /
    kappa

/--
Notebook-07 lapse channel `EN` on the same soft branch.
-/
def softLapseChannelResidual (K0 kappa sigma a : Real) : Real :=
  (3 * softBranchHubbleSq K0 sigma a * a ^ 3 - K0 ^ 2 * a ^ 3 - sigma) / kappa

/--
Notebook-07 multiplier channel `Elam` on the same soft branch.
-/
def softMultiplierChannelValue (K0 sigma a : Real) : Real :=
  a ^ 3 * (3 * softBranchHubbleSq K0 sigma a - K0 ^ 2)

/--
Canonical FRW witness for the soft complete-EOM branch, in cosmic gauge.

The branch uses `aDot = a * sqrt(H^2(a))` and `N = 1`, so the existing
`softConstraintResidual` from `SoftClosure.lean` can be evaluated directly on a
paper-facing FRW state.
-/
def softClosureBranchWitness (K0 sigma a : Real) : FRWMinisuperspaceData where
  a := a
  aDot := a * Real.sqrt (softBranchHubbleSq K0 sigma a)
  N := 1
  comovingVolume := 1

/-- Notebook-07 scale-factor channel vanishes on the soft branch. -/
theorem softScaleFactorChannelResidual_eq_zero (K0 kappa sigma a : Real) :
    softScaleFactorChannelResidual K0 kappa sigma a = 0 := by
  unfold softScaleFactorChannelResidual softBranchHubbleSq softBranchHubbleDot
  ring_nf

/--
On the nondegenerate soft branch, the notebook-07 multiplier channel evaluates
to `ElamSoft = sigma`.
-/
theorem softMultiplierChannelValue_eq_sigma
    (K0 sigma a : Real) (ha : a ≠ 0) :
    softMultiplierChannelValue K0 sigma a = sigma := by
  have ha3 : a ^ 3 ≠ 0 := pow_ne_zero 3 ha
  unfold softMultiplierChannelValue
  rw [softBranchHubbleSq_eq_paperForm]
  field_simp [ha3]
  ring

/--
The notebook-07 lapse channel is exactly the scaled difference
`(ElamSoft - sigma) / kappa`.
-/
theorem softLapseChannelResidual_eq_multiplierShift
    (K0 kappa sigma a : Real) :
    softLapseChannelResidual K0 kappa sigma a =
      (softMultiplierChannelValue K0 sigma a - sigma) / kappa := by
  unfold softLapseChannelResidual softMultiplierChannelValue
  ring

/-- Notebook-07 lapse channel vanishes on the nondegenerate soft branch. -/
theorem softLapseChannelResidual_eq_zero
    (K0 kappa sigma a : Real) (ha : a ≠ 0) :
    softLapseChannelResidual K0 kappa sigma a = 0 := by
  rw [softLapseChannelResidual_eq_multiplierShift]
  rw [softMultiplierChannelValue_eq_sigma K0 sigma a ha]
  ring

/--
The FRW witness realizes the exact soft Hubble law in the existing homogeneous
`hubbleSq` definition.
-/
theorem hubbleSq_softClosureBranchWitness_eq_softBranchHubbleSq
    (K0 sigma a : Real) (ha : 0 < a) (hSigma : 0 ≤ sigma) :
    hubbleSq (softClosureBranchWitness K0 sigma a) = softBranchHubbleSq K0 sigma a := by
  have ha_ne : a ≠ 0 := ne_of_gt ha
  have hHsq_nonneg : 0 ≤ softBranchHubbleSq K0 sigma a := by
    rw [softBranchHubbleSq_eq_paperForm]
    have hHead : 0 ≤ K0 ^ 2 / 3 := by positivity
    have hTail : 0 ≤ sigma / (3 * a ^ 3) := by positivity
    linarith
  unfold hubbleSq softClosureBranchWitness
  rw [mul_one]
  have hCancel :
      (a * Real.sqrt (softBranchHubbleSq K0 sigma a)) / a =
        Real.sqrt (softBranchHubbleSq K0 sigma a) := by
    field_simp [ha_ne]
  rw [hCancel]
  exact Real.sq_sqrt hHsq_nonneg

/--
The existing normalized soft constraint residual vanishes on the canonical
soft-branch FRW witness.
-/
theorem softConstraintResidual_eq_zero_on_softClosureBranchWitness
    (K0 sigma a : Real) (ha : 0 < a) (hSigma : 0 ≤ sigma) :
    softConstraintResidual K0 sigma (softClosureBranchWitness K0 sigma a) = 0 := by
  have hWitness :
      hubbleSq (softClosureBranchWitness K0 sigma a) = softBranchHubbleSq K0 sigma a :=
    hubbleSq_softClosureBranchWitness_eq_softBranchHubbleSq K0 sigma a ha hSigma
  exact
    (softConstraintResidual_eq_zero_iff_hubbleSq_eq_softBranchHubbleSq
      K0 sigma (softClosureBranchWitness K0 sigma a) (ne_of_gt ha)).2 hWitness

/-- Proposition-level version of the soft witness constraint closure. -/
theorem onSoftClosureBranch_softClosureBranchWitness
    (K0 sigma a : Real) (ha : 0 < a) (hSigma : 0 ≤ sigma) :
    onSoftClosureBranch K0 sigma (softClosureBranchWitness K0 sigma a) := by
  exact softConstraintResidual_eq_zero_on_softClosureBranchWitness K0 sigma a ha hSigma

/--
Notebook-07 theorem package: the effective soft closure admits a complete
minisuperspace-EOM solution with
`EaSoft = 0`, `ENSoft = 0`, `ElamSoft = sigma`, and `softConstraintResidual = 0`.
-/
theorem softClosureCompleteEOMSolution
    (K0 kappa sigma a : Real) (ha : 0 < a) (hSigma : 0 < sigma) :
    softScaleFactorChannelResidual K0 kappa sigma a = 0 ∧
      softLapseChannelResidual K0 kappa sigma a = 0 ∧
      softMultiplierChannelValue K0 sigma a = sigma ∧
      softConstraintResidual K0 sigma (softClosureBranchWitness K0 sigma a) = 0 := by
  constructor
  · exact softScaleFactorChannelResidual_eq_zero K0 kappa sigma a
  · constructor
    · exact softLapseChannelResidual_eq_zero K0 kappa sigma a (ne_of_gt ha)
    · constructor
      · exact softMultiplierChannelValue_eq_sigma K0 sigma a (ne_of_gt ha)
      · exact softConstraintResidual_eq_zero_on_softClosureBranchWitness
          K0 sigma a ha hSigma.le

end

end StaticSanityCheck.Cosmology
