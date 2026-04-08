import Mathlib.Data.Real.Basic
import Mathlib.Tactic

import StaticSanityCheck.BlackHole.KottlerPG

namespace StaticSanityCheck.BlackHole

set_option autoImplicit false
noncomputable section

/-- Static `(t,r)` block coefficient `g_tt = f`. -/
def staticMetricTT (M H r : Real) : Real :=
  kottlerStaticA M H r

/-- Static `(t,r)` block coefficient `g_rr = -1/f`. -/
def staticMetricRR (M H r : Real) : Real :=
  -kottlerStaticB M H r

/-- Crossing `(T,r)` block coefficient `g_TT = f`. -/
def crossingMetricTT (M H r : Real) : Real :=
  kottlerStaticA M H r

/-- Crossing `(T,r)` block coefficient `g_Tr = -sqrt(1-f)`. -/
def crossingMetricTR (M H r : Real) : Real :=
  -kottlerPGVelocity M H r

/-- Crossing `(T,r)` block coefficient `g_rr = -1`. -/
def crossingMetricRR (_M _H _r : Real) : Real :=
  -1

/-- Determinant of the crossing `(T,r)` block. -/
def crossingMetricDet2D (M H r : Real) : Real :=
  crossingMetricTT M H r * crossingMetricRR M H r - (crossingMetricTR M H r) ^ 2

/-- The notebook-facing positive spatial coefficient `|g_rr| = 1`. -/
def crossingSpatialRR (M H r : Real) : Real :=
  -crossingMetricRR M H r

/-- Inverse crossing coefficient `g^{TT}`. -/
def crossingInvMetricTT (_M _H _r : Real) : Real :=
  1

/-- Inverse crossing coefficient `g^{Tr}`. -/
def crossingInvMetricTR (M H r : Real) : Real :=
  -kottlerPGVelocity M H r

/-- Inverse crossing coefficient `g^{rr}`. -/
def crossingInvMetricRR (M H r : Real) : Real :=
  -kottlerStaticA M H r

/-- `X = g^{TT}` for the crossing time function `Theta = T`. -/
def crossingGradientX (M H r : Real) : Real :=
  crossingInvMetricTT M H r

@[simp] theorem staticMetricRR_eq_neg_inv_lapse (M H r : Real) :
    staticMetricRR M H r = -(kottlerStaticA M H r)⁻¹ := by
  rfl

@[simp] theorem crossingMetricRR_eq_neg_one (M H r : Real) :
    crossingMetricRR M H r = -1 := by
  rfl

@[simp] theorem crossingSpatialRR_eq_one (M H r : Real) :
    crossingSpatialRR M H r = 1 := by
  unfold crossingSpatialRR crossingMetricRR
  ring

@[simp] theorem crossingGradientX_eq_one (M H r : Real) :
    crossingGradientX M H r = 1 := by
  unfold crossingGradientX crossingInvMetricTT
  rfl

/-- Regular crossing block determinant: `det_2 = -1`. -/
theorem crossingMetricDet2D_eq_neg_one {M H r : Real}
    (hadm : kottlerPGAdmissible M H r) :
    crossingMetricDet2D M H r = -1 := by
  unfold crossingMetricDet2D crossingMetricTT crossingMetricRR crossingMetricTR
  have hsq :
      (-kottlerPGVelocity M H r) ^ 2 = (kottlerPGVelocity M H r) ^ 2 := by
    ring
  rw [hsq, kottlerPGVelocity_sq_eq_mass_hubble (M := M) (H := H) (r := r) hadm]
  rw [kottlerStaticA_eq_formula]
  ring

/-- The crossing block packages the paper-facing regularity witnesses. -/
def crossingBlockRegular (M H r : Real) : Prop :=
  crossingSpatialRR M H r = 1 /\
    crossingMetricDet2D M H r = -1 /\
    crossingGradientX M H r = 1

theorem crossingBlockRegular_of_admissible {M H r : Real}
    (hadm : kottlerPGAdmissible M H r) :
    crossingBlockRegular M H r := by
  refine And.intro ?_ (And.intro ?_ ?_)
  · simp [crossingSpatialRR]
  · exact crossingMetricDet2D_eq_neg_one (M := M) (H := H) (r := r) hadm
  · simp [crossingGradientX, crossingInvMetricTT]

/-- The static radial block still carries the inverse lapse dependence. -/
theorem static_vs_crossing_radial_coefficients (M H r : Real) :
    staticMetricRR M H r = -(kottlerStaticA M H r)⁻¹ /\
      crossingMetricRR M H r = -1 := by
  exact And.intro (staticMetricRR_eq_neg_inv_lapse M H r) (crossingMetricRR_eq_neg_one M H r)

end

end StaticSanityCheck.BlackHole
