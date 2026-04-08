import Mathlib.Data.Real.Basic
import Mathlib.Tactic

import StaticSanityCheck.Causal.KottlerDomain
import StaticSanityCheck.DeSitterPG

namespace StaticSanityCheck.BlackHole

open StaticSanityCheck.Causal

set_option autoImplicit false
noncomputable section

/-- Kottler lapse function `f(r; M, H) = 1 - 2M/r - H^2 r^2`. -/
def kottlerStaticA (M H r : Real) : Real :=
  kottlerPotential M H r

/-- Static radial metric coefficient `B = 1 / f`. -/
def kottlerStaticB (M H r : Real) : Real :=
  (kottlerStaticA M H r)⁻¹

/-- Squared PG/crossing velocity `v^2 = 1 - f`. -/
def kottlerPGVelocitySq (M H r : Real) : Real :=
  1 - kottlerStaticA M H r

/-- PG/crossing velocity `v = sqrt (1 - f)`. -/
def kottlerPGVelocity (M H r : Real) : Real :=
  Real.sqrt (kottlerPGVelocitySq M H r)

/-- Crossing slope `g'(r) = sqrt (1 - f) / f`. -/
def kottlerPGPsi' (M H r : Real) : Real :=
  kottlerPGVelocity M H r / kottlerStaticA M H r

/-- Basic admissibility region for the real crossing velocity. -/
def kottlerPGAdmissible (M H r : Real) : Prop :=
  0 <= kottlerPGVelocitySq M H r

@[simp] theorem kottlerStaticA_eq_formula (M H r : Real) :
    kottlerStaticA M H r = 1 - (2 * M) / r - H ^ 2 * r ^ 2 := by
  rfl

@[simp] theorem kottlerStaticB_eq_inv_lapse (M H r : Real) :
    kottlerStaticB M H r = (kottlerStaticA M H r)⁻¹ := by
  rfl

@[simp] theorem kottlerPGVelocitySq_eq_one_sub_lapse (M H r : Real) :
    kottlerPGVelocitySq M H r = 1 - kottlerStaticA M H r := by
  rfl

/-- Exact rewrite `1 - f = 2M/r + H^2 r^2`. -/
theorem kottlerPGVelocitySq_eq_mass_hubble (M H r : Real) :
    kottlerPGVelocitySq M H r = (2 * M) / r + H ^ 2 * r ^ 2 := by
  unfold kottlerPGVelocitySq kottlerStaticA kottlerPotential
  ring

/-- Squared crossing velocity in closed form. -/
theorem kottlerPGVelocity_sq_eq_mass_hubble {M H r : Real}
    (hadm : kottlerPGAdmissible M H r) :
    (kottlerPGVelocity M H r) ^ 2 = (2 * M) / r + H ^ 2 * r ^ 2 := by
  unfold kottlerPGVelocity
  rw [Real.sq_sqrt hadm]
  exact kottlerPGVelocitySq_eq_mass_hubble M H r

@[simp] theorem kottlerPGPsi'_eq_velocity_div_lapse (M H r : Real) :
    kottlerPGPsi' M H r = kottlerPGVelocity M H r / kottlerStaticA M H r := by
  rfl

/-- Exact crossing slope in terms of `sqrt (2M/r + H^2 r^2) / f`. -/
theorem kottlerPGPsi'_eq_sqrt_mass_hubble_div_lapse {M H r : Real} :
    kottlerPGPsi' M H r =
      Real.sqrt ((2 * M) / r + H ^ 2 * r ^ 2) / kottlerStaticA M H r := by
  unfold kottlerPGPsi' kottlerPGVelocity
  rw [kottlerPGVelocitySq_eq_mass_hubble M H r]

/-- If the mass term is positive and `r > 0`, the crossing radicand is positive. -/
theorem kottlerPGAdmissible_of_mass_pos {M H r : Real}
    (hM : 0 < M) (hr : 0 < r) :
    kottlerPGAdmissible M H r := by
  unfold kottlerPGAdmissible
  rw [kottlerPGVelocitySq_eq_mass_hubble]
  positivity

/-- In the positive-mass radial sector the crossing velocity is nonzero. -/
theorem kottlerPGVelocity_ne_zero_of_mass_pos {M H r : Real}
    (hM : 0 < M) (hr : 0 < r) :
    kottlerPGVelocity M H r ≠ 0 := by
  have hrad : 0 < kottlerPGVelocitySq M H r := by
    rw [kottlerPGVelocitySq_eq_mass_hubble]
    positivity
  have hpos : 0 < kottlerPGVelocity M H r := by
    unfold kottlerPGVelocity
    exact Real.sqrt_pos.2 hrad
  exact ne_of_gt hpos

/-- The crossing foliation has unit `X` invariant in the static Kottler ansatz. -/
theorem kottlerPG_X_eq_one {M H r : Real}
    (hA : kottlerStaticA M H r ≠ 0)
    (hadm : kottlerPGAdmissible M H r) :
    StaticSanityCheck.X_of (kottlerStaticA M H r) (kottlerStaticB M H r)
        (kottlerPGPsi' M H r) = 1 := by
  unfold StaticSanityCheck.X_of kottlerStaticB kottlerPGPsi' kottlerPGVelocity
  have hsqrt : (Real.sqrt (kottlerPGVelocitySq M H r)) ^ 2 = kottlerPGVelocitySq M H r := by
    rw [Real.sq_sqrt hadm]
  field_simp [hA]
  rw [hsqrt]
  unfold kottlerPGVelocitySq kottlerStaticA kottlerPotential
  ring_nf

end

end StaticSanityCheck.BlackHole
