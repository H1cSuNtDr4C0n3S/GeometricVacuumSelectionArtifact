import Mathlib.Analysis.Calculus.Deriv.Basic
import Mathlib.Tactic

namespace StaticSanityCheck.Cosmology

set_option autoImplicit false
noncomputable section

/--
Zeroth-order FRW hard-constraint residual around a de Sitter background.

This is the notebook-17 quantity
`C0 = exp (3 H t) * (3 H^2 - K0^2)`.
-/
def frwConstraintZerothOrderResidual (H K0 t : Real) : Real :=
  Real.exp (3 * H * t) * (3 * H ^ 2 - K0 ^ 2)

/--
First-order FRW hard-constraint residual around the perturbed ansatz
`a = exp (H t) * (1 + eps * u)`, `N = 1 + eps * n`.

This is the notebook-17 coefficient
`C1 = -3 * exp (3 H t) * (2 H^2 n + (-3 H^2 + K0^2) u - 2 H uDot)`.
-/
def frwConstraintFirstOrderResidual
    (H K0 t n u uDot : Real) : Real :=
  -3 * Real.exp (3 * H * t) *
    (2 * H ^ 2 * n + (-3 * H ^ 2 + K0 ^ 2) * u - 2 * H * uDot)

/--
Linearized hard-branch residual after imposing `H^2 = K0^2 / 3`.

The vanishing relation
`linearizedHardBranchResidual H K0 n uDot = 0`
is exactly the paper/notebook relation `K0^2 * n - 3 * H * uDot = 0`.
-/
def linearizedHardBranchResidual (H K0 n uDot : Real) : Real :=
  K0 ^ 2 * n - 3 * H * uDot

/--
Constant de Sitter multiplier solving the homogeneous vacuum lapse channel.

This is the notebook-18 value
`lam0 = (K0^2 - Lambda) / (2 K0^2 kappa)`.
-/
def deSitterVacuumLambdaValue (K0 kappa Lambda : Real) : Real :=
  (K0 ^ 2 - Lambda) / (2 * K0 ^ 2 * kappa)

/--
De Sitter minisuperspace scale-factor channel evaluated on
`a(t) = exp (H t)`, `N = 1`, `lambda = lam0`.

This is the notebook-18 residual `EaDS`.
-/
def deSitterScaleFactorChannelResidual
    (K0 kappa Lambda H lam0 : Real) (t : Real) : Real :=
  (-3 * Real.exp (2 * H * t) *
      (K0 ^ 2 * kappa * lam0 + 3 * H ^ 2 * (-1 + kappa * lam0) + Lambda)) / kappa

/--
De Sitter minisuperspace lapse channel evaluated on
`a(t) = exp (H t)`, `N = 1`, `lambda = lam0`.

This is the notebook-18 residual `ENDS`.
-/
def deSitterLapseChannelResidual
    (kappa Lambda H lam0 : Real) (t : Real) : Real :=
  -(Real.exp (3 * H * t) * (H ^ 2 * (-3 + 6 * kappa * lam0) + Lambda)) / kappa

/-- De Sitter minisuperspace constraint channel `ElamDS = exp (3 H t) * (3 H^2 - K0^2)`. -/
def deSitterConstraintChannelResidual (H K0 : Real) (t : Real) : Real :=
  frwConstraintZerothOrderResidual H K0 t

/-- The background hard-constraint residual vanishes on the hard branch. -/
theorem frwConstraintZerothOrderResidual_eq_zero_of_hardBranch
    {H K0 t : Real} (hBranch : H ^ 2 = K0 ^ 2 / 3) :
    frwConstraintZerothOrderResidual H K0 t = 0 := by
  have hK0sq : K0 ^ 2 = 3 * H ^ 2 := by
    nlinarith [hBranch]
  unfold frwConstraintZerothOrderResidual
  rw [hK0sq]
  ring

/--
On the hard branch, the first-order residual reduces to the expected notebook
factor times `K0^2 * n - 3 * H * uDot`.
-/
theorem frwConstraintFirstOrderResidual_eq_onHardBranch
    {H K0 t n u uDot : Real} (hBranch : H ^ 2 = K0 ^ 2 / 3) :
    frwConstraintFirstOrderResidual H K0 t n u uDot =
      -2 * Real.exp (3 * H * t) * linearizedHardBranchResidual H K0 n uDot := by
  have hK0sq : K0 ^ 2 = 3 * H ^ 2 := by
    nlinarith [hBranch]
  unfold frwConstraintFirstOrderResidual linearizedHardBranchResidual
  rw [hK0sq]
  ring

/--
On the hard branch, the first-order FRW constraint channel vanishes exactly
when the notebook relation `K0^2 * n - 3 * H * uDot = 0` vanishes.
-/
theorem frwConstraintFirstOrderResidual_eq_zero_iff_linearizedHardBranchResidual_eq_zero
    {H K0 t n u uDot : Real} (hBranch : H ^ 2 = K0 ^ 2 / 3) :
    frwConstraintFirstOrderResidual H K0 t n u uDot = 0 ↔
      linearizedHardBranchResidual H K0 n uDot = 0 := by
  rw [frwConstraintFirstOrderResidual_eq_onHardBranch hBranch]
  have hPref : -2 * Real.exp (3 * H * t) ≠ 0 := by
    apply mul_ne_zero
    · norm_num
    · exact Real.exp_ne_zero (3 * H * t)
  constructor
  · intro hResidual
    exact (mul_eq_zero.mp hResidual).resolve_left hPref
  · intro hLinear
    rw [hLinear]
    ring

/--
Nondegenerate hard-branch form of the linearized constraint channel:
`K0^2 * n - 3 * H * uDot = 0` is equivalent to `uDot = H * n`.
-/
theorem linearizedHardBranchResidual_eq_zero_iff_uDot_eq_H_mul_n
    {H K0 n uDot : Real}
    (hBranch : H ^ 2 = K0 ^ 2 / 3) (hH : H ≠ 0) :
    linearizedHardBranchResidual H K0 n uDot = 0 ↔ uDot = H * n := by
  have hK0sq : K0 ^ 2 = 3 * H ^ 2 := by
    nlinarith [hBranch]
  constructor
  · intro hResidual
    unfold linearizedHardBranchResidual at hResidual
    rw [hK0sq] at hResidual
    have hCore : 3 * H * (H * n - uDot) = 0 := by
      linarith
    have hThreeH : 3 * H ≠ 0 := by
      exact mul_ne_zero (by norm_num) hH
    have hDiff : H * n - uDot = 0 := by
      exact (mul_eq_zero.mp hCore).resolve_left hThreeH
    nlinarith
  · intro hFreeze
    unfold linearizedHardBranchResidual
    rw [hK0sq, hFreeze]
    ring

/--
Gauge specialization of the linearized hard-branch constraint channel.

In cosmic gauge `n = 0`, the constrained scalar mode freezes: `uDot = 0`.
-/
theorem uDot_eq_zero_of_cosmicGauge_of_linearizedHardBranchResidual_eq_zero
    {H K0 n uDot : Real}
    (hBranch : H ^ 2 = K0 ^ 2 / 3) (hH : H ≠ 0)
    (hn : n = 0)
    (hResidual : linearizedHardBranchResidual H K0 n uDot = 0) :
    uDot = 0 := by
  have hFreeze :
      uDot = H * n :=
    (linearizedHardBranchResidual_eq_zero_iff_uDot_eq_H_mul_n hBranch hH).mp hResidual
  rw [hn] at hFreeze
  nlinarith

/--
Direct first-order notebook consequence: once `C1 = 0` on the hard branch and
`H` is nonzero, the perturbations satisfy `uDot = H * n`.
-/
theorem frwConstraintFirstOrderResidual_eq_zero_iff_uDot_eq_H_mul_n
    {H K0 t n u uDot : Real}
    (hBranch : H ^ 2 = K0 ^ 2 / 3) (hH : H ≠ 0) :
    frwConstraintFirstOrderResidual H K0 t n u uDot = 0 ↔ uDot = H * n := by
  rw [frwConstraintFirstOrderResidual_eq_zero_iff_linearizedHardBranchResidual_eq_zero hBranch]
  exact linearizedHardBranchResidual_eq_zero_iff_uDot_eq_H_mul_n hBranch hH

/--
Vacuum de Sitter scale-factor channel vanishes once the hard branch and the
background multiplier value are imposed.
-/
theorem deSitterScaleFactorChannelResidual_eq_zero_of_hardBranch_and_lambdaValue
    {K0 kappa Lambda H t : Real}
    (hBranch : H ^ 2 = K0 ^ 2 / 3) (hK0 : K0 ≠ 0) (hKappa : kappa ≠ 0) :
    deSitterScaleFactorChannelResidual K0 kappa Lambda H
      (deSitterVacuumLambdaValue K0 kappa Lambda) t = 0 := by
  have hK0sq : K0 ^ 2 ≠ 0 := pow_ne_zero 2 hK0
  have hK0sqEq : K0 ^ 2 = 3 * H ^ 2 := by
    nlinarith [hBranch]
  have hInner :
      K0 ^ 2 * kappa * deSitterVacuumLambdaValue K0 kappa Lambda +
          3 * H ^ 2 * (-1 + kappa * deSitterVacuumLambdaValue K0 kappa Lambda) + Lambda = 0 := by
    unfold deSitterVacuumLambdaValue
    field_simp [hK0sq, hKappa]
    rw [hK0sqEq]
    ring
  unfold deSitterScaleFactorChannelResidual
  rw [hInner]
  ring

/--
Vacuum de Sitter lapse channel vanishes once the hard branch and the
background multiplier value are imposed.
-/
theorem deSitterLapseChannelResidual_eq_zero_of_hardBranch_and_lambdaValue
    {K0 kappa Lambda H t : Real}
    (hBranch : H ^ 2 = K0 ^ 2 / 3) (hK0 : K0 ≠ 0) (hKappa : kappa ≠ 0) :
    deSitterLapseChannelResidual kappa Lambda H
      (deSitterVacuumLambdaValue K0 kappa Lambda) t = 0 := by
  have hK0sq : K0 ^ 2 ≠ 0 := pow_ne_zero 2 hK0
  have hK0sqEq : K0 ^ 2 = 3 * H ^ 2 := by
    nlinarith [hBranch]
  have hInner :
      H ^ 2 * (-3 + 6 * kappa * deSitterVacuumLambdaValue K0 kappa Lambda) + Lambda = 0 := by
    unfold deSitterVacuumLambdaValue
    field_simp [hK0sq, hKappa]
    rw [hK0sqEq]
    ring
  unfold deSitterLapseChannelResidual
  rw [hInner]
  ring

/-- Vacuum de Sitter constraint channel vanishes on the hard branch. -/
theorem deSitterConstraintChannelResidual_eq_zero_of_hardBranch
    {H K0 t : Real} (hBranch : H ^ 2 = K0 ^ 2 / 3) :
    deSitterConstraintChannelResidual H K0 t = 0 := by
  exact frwConstraintZerothOrderResidual_eq_zero_of_hardBranch hBranch

/--
Notebook-18 theorem package: on the hard de Sitter branch with the background
multiplier value, all three homogeneous minisuperspace channels vanish.
-/
theorem deSitterConstraintChannels_vanish
    {K0 kappa Lambda H t : Real}
    (hBranch : H ^ 2 = K0 ^ 2 / 3) (hK0 : K0 ≠ 0) (hKappa : kappa ≠ 0) :
    deSitterScaleFactorChannelResidual K0 kappa Lambda H
        (deSitterVacuumLambdaValue K0 kappa Lambda) t = 0 ∧
      deSitterLapseChannelResidual kappa Lambda H
        (deSitterVacuumLambdaValue K0 kappa Lambda) t = 0 ∧
      deSitterConstraintChannelResidual H K0 t = 0 := by
  constructor
  · exact deSitterScaleFactorChannelResidual_eq_zero_of_hardBranch_and_lambdaValue
      hBranch hK0 hKappa
  · constructor
    · exact deSitterLapseChannelResidual_eq_zero_of_hardBranch_and_lambdaValue
        hBranch hK0 hKappa
    · exact deSitterConstraintChannelResidual_eq_zero_of_hardBranch hBranch

/--
Hard-branch de Sitter no-drift theorem mirroring notebook 18.

Because all three homogeneous channels are identically zero as functions of
time, their time derivatives vanish as well.
-/
theorem deSitterConstraintChannels_propagate_without_drift
    {K0 kappa Lambda H t : Real}
    (hBranch : H ^ 2 = K0 ^ 2 / 3) (hK0 : K0 ≠ 0) (hKappa : kappa ≠ 0) :
    deriv
        (deSitterScaleFactorChannelResidual K0 kappa Lambda H
          (deSitterVacuumLambdaValue K0 kappa Lambda)) t = 0 ∧
    deriv
        (deSitterLapseChannelResidual kappa Lambda H
          (deSitterVacuumLambdaValue K0 kappa Lambda)) t = 0 ∧
      deriv (deSitterConstraintChannelResidual H K0) t = 0 := by
  have hEaFun :
      deSitterScaleFactorChannelResidual K0 kappa Lambda H
          (deSitterVacuumLambdaValue K0 kappa Lambda) =
        fun _ : Real => 0 := by
    funext s
    exact deSitterScaleFactorChannelResidual_eq_zero_of_hardBranch_and_lambdaValue
      (t := s) hBranch hK0 hKappa
  have hENFun :
      deSitterLapseChannelResidual kappa Lambda H
          (deSitterVacuumLambdaValue K0 kappa Lambda) =
        fun _ : Real => 0 := by
    funext s
    exact deSitterLapseChannelResidual_eq_zero_of_hardBranch_and_lambdaValue
      (t := s) hBranch hK0 hKappa
  have hElamFun :
      deSitterConstraintChannelResidual H K0 = fun _ : Real => 0 := by
    funext s
    exact deSitterConstraintChannelResidual_eq_zero_of_hardBranch (t := s) hBranch
  constructor
  · rw [hEaFun]
    simp
  · constructor
    · rw [hENFun]
      simp
    · rw [hElamFun]
      simp

end

end StaticSanityCheck.Cosmology
