import Mathlib.Algebra.BigOperators.Fin
import Mathlib.Data.Real.Basic
import Mathlib.Tactic

import StaticSanityCheck.Geometry.MetricAnsatz

namespace StaticSanityCheck.Geometry

open scoped BigOperators

set_option autoImplicit false
noncomputable section

/-- Coordinate partials of the spherical metric compatible with the ansatz
`A = A(r)`, `B = B(r)`. The parameters `AAp`, `BBp` represent `dA/dr`, `dB/dr`. -/
def metricPartial (AAp BBp r vartheta : Real) (k i j : Coord) : Real :=
  match k.1, i.1, j.1 with
  | 1, 0, 0 => AAp
  | 1, 1, 1 => -BBp
  | 1, 2, 2 => -(2 * r)
  | 1, 3, 3 => -(2 * r * Real.sin vartheta ^ 2)
  | 2, 3, 3 => -(2 * r ^ 2 * Real.sin vartheta * Real.cos vartheta)
  | _, _, _ => 0

theorem metricPartial_symm (AAp BBp r vartheta : Real) (k i j : Coord) :
    metricPartial AAp BBp r vartheta k i j = metricPartial AAp BBp r vartheta k j i := by
  fin_cases k <;> fin_cases i <;> fin_cases j <;> simp [metricPartial]

/-- Levi-Civita symbols for the spherical ansatz, derived from the metric and
its coordinate partials. -/
def christoffel (A B AAp BBp r vartheta : Real) (rho mu nu : Coord) : Real :=
  (1 / 2 : Real) *
    ∑ sigma, sphericalInvMetric A B r vartheta rho sigma *
      ( metricPartial AAp BBp r vartheta mu nu sigma
      + metricPartial AAp BBp r vartheta nu mu sigma
      - metricPartial AAp BBp r vartheta sigma mu nu )

theorem christoffel_lower_symm
    (A B AAp BBp r vartheta : Real) (rho mu nu : Coord) :
    christoffel A B AAp BBp r vartheta rho mu nu =
      christoffel A B AAp BBp r vartheta rho nu mu := by
  unfold christoffel
  congr 1
  apply Finset.sum_congr rfl
  intro sigma hsigma
  rw [metricPartial_symm AAp BBp r vartheta sigma mu nu]
  ring

theorem christoffel_t_tr (A B AAp BBp r vartheta : Real) :
    christoffel A B AAp BBp r vartheta 0 0 1 = (1 / 2 : Real) * (1 / A) * AAp := by
  unfold christoffel
  simp [Fin.sum_univ_four, metricPartial, sphericalInvMetric]
  ring

theorem christoffel_t_tt (A B AAp BBp r vartheta : Real) :
    christoffel A B AAp BBp r vartheta 0 0 0 = 0 := by
  unfold christoffel
  simp [Fin.sum_univ_four, metricPartial, sphericalInvMetric]

theorem christoffel_t_rt (A B AAp BBp r vartheta : Real) :
    christoffel A B AAp BBp r vartheta 0 1 0 = (1 / 2 : Real) * (1 / A) * AAp := by
  rw [christoffel_lower_symm]
  exact christoffel_t_tr A B AAp BBp r vartheta

theorem christoffel_r_tt (A B AAp BBp r vartheta : Real) :
    christoffel A B AAp BBp r vartheta 1 0 0 = (1 / 2 : Real) * (1 / B) * AAp := by
  unfold christoffel
  simp [Fin.sum_univ_four, metricPartial, sphericalInvMetric]
  ring

theorem christoffel_r_tr (A B AAp BBp r vartheta : Real) :
    christoffel A B AAp BBp r vartheta 1 0 1 = 0 := by
  unfold christoffel
  simp [Fin.sum_univ_four, metricPartial, sphericalInvMetric]

theorem christoffel_r_rt (A B AAp BBp r vartheta : Real) :
    christoffel A B AAp BBp r vartheta 1 1 0 = 0 := by
  rw [christoffel_lower_symm]
  exact christoffel_r_tr A B AAp BBp r vartheta

theorem christoffel_r_rr (A B AAp BBp r vartheta : Real) :
    christoffel A B AAp BBp r vartheta 1 1 1 = (1 / 2 : Real) * (1 / B) * BBp := by
  unfold christoffel
  simp [Fin.sum_univ_four, metricPartial, sphericalInvMetric]
  ring

theorem christoffel_t_rr (A B AAp BBp r vartheta : Real) :
    christoffel A B AAp BBp r vartheta 0 1 1 = 0 := by
  unfold christoffel
  simp [Fin.sum_univ_four, metricPartial, sphericalInvMetric]

theorem christoffel_r_thetatheta (A B AAp BBp r vartheta : Real) :
    christoffel A B AAp BBp r vartheta 1 2 2 = -(1 / B) * r := by
  unfold christoffel
  simp [Fin.sum_univ_four, metricPartial, sphericalInvMetric]
  ring

theorem christoffel_t_thetatheta (A B AAp BBp r vartheta : Real) :
    christoffel A B AAp BBp r vartheta 0 2 2 = 0 := by
  unfold christoffel
  simp [Fin.sum_univ_four, metricPartial, sphericalInvMetric]

theorem christoffel_r_phiphi (A B AAp BBp r vartheta : Real) :
    christoffel A B AAp BBp r vartheta 1 3 3 = -(1 / B) * r * (Real.sin vartheta ^ 2) := by
  unfold christoffel
  simp [Fin.sum_univ_four, metricPartial, sphericalInvMetric]
  ring

theorem christoffel_t_phiphi (A B AAp BBp r vartheta : Real) :
    christoffel A B AAp BBp r vartheta 0 3 3 = 0 := by
  unfold christoffel
  simp [Fin.sum_univ_four, metricPartial, sphericalInvMetric]

theorem christoffel_theta_rtheta
    (A B AAp BBp r vartheta : Real) (hr : r ≠ 0) :
    christoffel A B AAp BBp r vartheta 2 1 2 = (1 / r : Real) := by
  unfold christoffel
  simp [Fin.sum_univ_four, metricPartial, sphericalInvMetric]
  field_simp [hr]

theorem christoffel_theta_thetar
    (A B AAp BBp r vartheta : Real) (hr : r ≠ 0) :
    christoffel A B AAp BBp r vartheta 2 2 1 = (1 / r : Real) := by
  rw [christoffel_lower_symm]
  exact christoffel_theta_rtheta A B AAp BBp r vartheta hr

theorem christoffel_phi_rphi
    (A B AAp BBp r vartheta : Real)
    (hr : r ≠ 0) (hsin : Real.sin vartheta ≠ 0) :
    christoffel A B AAp BBp r vartheta 3 1 3 = (1 / r : Real) := by
  unfold christoffel
  simp [Fin.sum_univ_four, metricPartial, sphericalInvMetric]
  field_simp [hr, hsin]

theorem christoffel_phi_phir
    (A B AAp BBp r vartheta : Real)
    (hr : r ≠ 0) (hsin : Real.sin vartheta ≠ 0) :
    christoffel A B AAp BBp r vartheta 3 3 1 = (1 / r : Real) := by
  rw [christoffel_lower_symm]
  exact christoffel_phi_rphi A B AAp BBp r vartheta hr hsin

end
