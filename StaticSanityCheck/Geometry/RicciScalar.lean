import Mathlib.Algebra.BigOperators.Fin
import Mathlib.Data.Real.Basic
import Mathlib.Tactic

import StaticSanityCheck.Geometry.Connection

namespace StaticSanityCheck.Geometry

open scoped BigOperators

set_option autoImplicit false
noncomputable section

/-- Coordinate Ricci-tensor components for the static spherically symmetric
ansatz. Only the diagonal entries are nonzero. -/
def sphericalRicciTensor
    (A B AAp AApp BBp r vartheta : Real) (i j : Coord) : Real :=
  match i.1, j.1 with
  | 0, 0 =>
      AApp / (2 * B) - AAp * BBp / (4 * B ^ 2) - AAp ^ 2 / (4 * A * B) + AAp / (r * B)
  | 1, 1 =>
      -(AApp / (2 * A)) + AAp * BBp / (4 * A * B) + AAp ^ 2 / (4 * A ^ 2) + BBp / (r * B)
  | 2, 2 =>
      r * BBp / (2 * B ^ 2) - r * AAp / (2 * A * B) + 1 - 1 / B
  | 3, 3 =>
      (r * BBp / (2 * B ^ 2) - r * AAp / (2 * A * B) + 1 - 1 / B) * Real.sin vartheta ^ 2
  | _, _ => 0

/-- Raw coordinate contraction of the Ricci tensor with the inverse spherical
metric. This agrees with the regularized scalar away from the axis
`sin(vartheta) = 0`. -/
def ricciScalarFullContraction (A B AAp AApp BBp r vartheta : Real) : Real :=
  ∑ i, ∑ j,
    sphericalInvMetric A B r vartheta i j *
      sphericalRicciTensor A B AAp AApp BBp r vartheta i j

/-- Ricci scalar for the spherical ansatz, using `R_{phiphi} = sin^2(vartheta)
R_{thetatheta}` to keep the angular contraction well behaved on the axis. -/
def ricciScalar (A B AAp AApp BBp r vartheta : Real) : Real :=
  sphericalInvMetric A B r vartheta 0 0 *
      sphericalRicciTensor A B AAp AApp BBp r vartheta 0 0 +
    sphericalInvMetric A B r vartheta 1 1 *
      sphericalRicciTensor A B AAp AApp BBp r vartheta 1 1 +
    (2 : Real) * sphericalInvMetric A B r vartheta 2 2 *
      sphericalRicciTensor A B AAp AApp BBp r vartheta 2 2

/-- Compact numerator matching the paper notebook closed form for the Ricci
scalar of the spherical ansatz. -/
def ricciScalarNumerator (A B AAp AApp BBp r : Real) : Real :=
  -(r ^ 2 * B * AAp ^ 2) -
    4 * A ^ 2 * (((-1 + B) * B) + r * BBp) +
    r * A * (AAp * (4 * B - r * BBp) + 2 * r * B * AApp)

@[simp] theorem sphericalRicciTensor_00
    (A B AAp AApp BBp r vartheta : Real) :
    sphericalRicciTensor A B AAp AApp BBp r vartheta 0 0 =
      AApp / (2 * B) - AAp * BBp / (4 * B ^ 2) - AAp ^ 2 / (4 * A * B) + AAp / (r * B) := by
  rfl

@[simp] theorem sphericalRicciTensor_11
    (A B AAp AApp BBp r vartheta : Real) :
    sphericalRicciTensor A B AAp AApp BBp r vartheta 1 1 =
      -(AApp / (2 * A)) + AAp * BBp / (4 * A * B) + AAp ^ 2 / (4 * A ^ 2) + BBp / (r * B) := by
  rfl

@[simp] theorem sphericalRicciTensor_22
    (A B AAp AApp BBp r vartheta : Real) :
    sphericalRicciTensor A B AAp AApp BBp r vartheta 2 2 =
      r * BBp / (2 * B ^ 2) - r * AAp / (2 * A * B) + 1 - 1 / B := by
  rfl

@[simp] theorem sphericalRicciTensor_33
    (A B AAp AApp BBp r vartheta : Real) :
    sphericalRicciTensor A B AAp AApp BBp r vartheta 3 3 =
      (r * BBp / (2 * B ^ 2) - r * AAp / (2 * A * B) + 1 - 1 / B) * Real.sin vartheta ^ 2 := by
  rfl

theorem sphericalRicciTensor_offDiag
    (A B AAp AApp BBp r vartheta : Real) (i j : Coord) (hij : i ≠ j) :
    sphericalRicciTensor A B AAp AApp BBp r vartheta i j = 0 := by
  fin_cases i <;> fin_cases j <;> simp [sphericalRicciTensor] at hij ⊢

theorem sphericalRicciTensor_phiphi_eq_sin_sq_mul_thetatheta
    (A B AAp AApp BBp r vartheta : Real) :
    sphericalRicciTensor A B AAp AApp BBp r vartheta 3 3 =
      (Real.sin vartheta ^ 2) *
        sphericalRicciTensor A B AAp AApp BBp r vartheta 2 2 := by
  rw [sphericalRicciTensor_33, sphericalRicciTensor_22]
  ring

theorem ricciScalar_eq_fullContraction
    (A B AAp AApp BBp r vartheta : Real)
    (hsin : Real.sin vartheta ≠ 0) :
    ricciScalar A B AAp AApp BBp r vartheta =
      ricciScalarFullContraction A B AAp AApp BBp r vartheta := by
  have hsin2 : Real.sin vartheta ^ 2 ≠ 0 := pow_ne_zero 2 hsin
  unfold ricciScalar ricciScalarFullContraction
  simp [Fin.sum_univ_four, sphericalInvMetric, sphericalRicciTensor]
  field_simp [hsin2]
  ring

theorem ricciScalar_eq_expanded
    (A B AAp AApp BBp r vartheta : Real)
    (hA : A ≠ 0) (hB : B ≠ 0) (hr : r ≠ 0) :
    ricciScalar A B AAp AApp BBp r vartheta =
      -(2 / r ^ 2) + 2 / (B * r ^ 2) - 2 * BBp / (B ^ 2 * r) +
        2 * AAp / (A * B * r) - AAp * BBp / (2 * A * B ^ 2) +
        AApp / (A * B) - AAp ^ 2 / (2 * A ^ 2 * B) := by
  have hA2 : A ^ 2 ≠ 0 := pow_ne_zero 2 hA
  have hB2 : B ^ 2 ≠ 0 := pow_ne_zero 2 hB
  have hr2 : r ^ 2 ≠ 0 := pow_ne_zero 2 hr
  unfold ricciScalar
  simp [sphericalInvMetric, sphericalRicciTensor]
  field_simp [hA, hB, hr, hA2, hB2, hr2]
  ring_nf

theorem ricciScalar_eq_closedForm
    (A B AAp AApp BBp r vartheta : Real)
    (hA : A ≠ 0) (hB : B ≠ 0) (hr : r ≠ 0) :
    ricciScalar A B AAp AApp BBp r vartheta =
      ricciScalarNumerator A B AAp AApp BBp r / (2 * r ^ 2 * A ^ 2 * B ^ 2) := by
  have hA2 : A ^ 2 ≠ 0 := pow_ne_zero 2 hA
  have hB2 : B ^ 2 ≠ 0 := pow_ne_zero 2 hB
  have hr2 : r ^ 2 ≠ 0 := pow_ne_zero 2 hr
  rw [ricciScalar_eq_expanded A B AAp AApp BBp r vartheta hA hB hr]
  unfold ricciScalarNumerator
  field_simp [hA, hB, hr, hA2, hB2, hr2]
  ring_nf

theorem ricciScalar_schwarzschild_eq_zero
    (M r vartheta : Real)
    (hA : 1 - 2 * M / r ≠ 0) (hr : r ≠ 0) :
    ricciScalar (1 - 2 * M / r) (1 / (1 - 2 * M / r))
      (2 * M / r ^ 2) (-(4 * M / r ^ 3))
      (-(2 * M) / (r ^ 2 * (1 - 2 * M / r) ^ 2)) r vartheta = 0 := by
  have hB : (1 / (1 - 2 * M / r) : Real) ≠ 0 := one_div_ne_zero hA
  rw [ricciScalar_eq_expanded
    (1 - 2 * M / r) (1 / (1 - 2 * M / r))
    (2 * M / r ^ 2) (-(4 * M / r ^ 3))
    (-(2 * M) / (r ^ 2 * (1 - 2 * M / r) ^ 2)) r vartheta hA hB hr]
  have hrepr : 1 - 2 * M / r = (r - 2 * M) / r := by
    field_simp [hr]
  have hden : r - 2 * M ≠ 0 := by
    intro hzero
    apply hA
    rw [hrepr, hzero]
    simp
  field_simp [hA, hr, hden]
  ring_nf

theorem ricciScalar_deSitter_eq_neg_twelve_mul_sq
    (H r vartheta : Real)
    (hA : 1 - H ^ 2 * r ^ 2 ≠ 0) (hr : r ≠ 0) :
    ricciScalar (1 - H ^ 2 * r ^ 2) (1 / (1 - H ^ 2 * r ^ 2))
      (-(2 * H ^ 2 * r)) (-(2 * H ^ 2))
      ((2 * H ^ 2 * r) / (1 - H ^ 2 * r ^ 2) ^ 2) r vartheta = -(12 * H ^ 2) := by
  have hB : (1 / (1 - H ^ 2 * r ^ 2) : Real) ≠ 0 := one_div_ne_zero hA
  rw [ricciScalar_eq_expanded
    (1 - H ^ 2 * r ^ 2) (1 / (1 - H ^ 2 * r ^ 2))
    (-(2 * H ^ 2 * r)) (-(2 * H ^ 2))
    ((2 * H ^ 2 * r) / (1 - H ^ 2 * r ^ 2) ^ 2) r vartheta hA hB hr]
  have hden : 1 - r ^ 2 * H ^ 2 ≠ 0 := by
    simpa [pow_two, mul_assoc, mul_left_comm, mul_comm] using hA
  field_simp [hA, hr, hden]
  ring_nf

end
