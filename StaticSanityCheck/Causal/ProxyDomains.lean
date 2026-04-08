import Mathlib.MeasureTheory.Measure.OpenPos
import Mathlib.MeasureTheory.Measure.Typeclasses.Finite
import Mathlib.Tactic

namespace StaticSanityCheck.Causal

open MeasureTheory
open scoped Topology

set_option autoImplicit false
noncomputable section

/-- Three-dimensional Euclidean leaf model used by the current proxy-domain layer. -/
abbrev E3 := EuclideanSpace ℝ (Fin 3)

/-- Proxy ball domain `B_R(c)`. -/
def ballDomain {α : Type*} [PseudoMetricSpace α] (c : α) (R : Real) : Set α :=
  Metric.ball c R

/-- Capped proxy family `B_{min(R, Rc)}(c)`. -/
def cappedBallDomain {α : Type*} [PseudoMetricSpace α] (c : α) (R Rc : Real) : Set α :=
  ballDomain c (min R Rc)

theorem ballDomain_mono {α : Type*} [PseudoMetricSpace α] (c : α) :
    Monotone (ballDomain c) := by
  intro R1 R2 hR x hx
  simp [ballDomain, Metric.mem_ball] at hx ⊢
  exact lt_of_lt_of_le hx hR

theorem cappedBallDomain_mono {α : Type*} [PseudoMetricSpace α] (c : α) (Rc : Real) :
    Monotone (fun R => cappedBallDomain c R Rc) := by
  intro R1 R2 hR x hx
  simp [cappedBallDomain, ballDomain, Metric.mem_ball] at hx ⊢
  constructor
  · exact lt_of_lt_of_le hx.1 hR
  · exact hx.2

theorem cappedBallDomain_eq_cap_of_ge {α : Type*} [PseudoMetricSpace α] {c : α} {R Rc : Real}
    (hR : Rc ≤ R) :
    cappedBallDomain c R Rc = ballDomain c Rc := by
  unfold cappedBallDomain ballDomain
  simp [min_eq_right hR]

theorem cappedBallDomain_eq_uncapped_of_le {α : Type*} [PseudoMetricSpace α] {c : α} {R Rc : Real}
    (hR : R ≤ Rc) :
    cappedBallDomain c R Rc = ballDomain c R := by
  unfold cappedBallDomain ballDomain
  simp [min_eq_left hR]

theorem cappedBallDomain_measure_lt_top (c : E3) (R Rc : Real) :
    volume (cappedBallDomain c R Rc) < ⊤ := by
  unfold cappedBallDomain ballDomain
  exact measure_ball_lt_top (μ := volume) (x := c) (r := min R Rc)

theorem cappedBallDomain_measure_pos {c : E3} {R Rc : Real}
    (hR : 0 < R) (hRc : 0 < Rc) :
    0 < volume (cappedBallDomain c R Rc) := by
  have hmin : 0 < min R Rc := lt_min hR hRc
  unfold cappedBallDomain ballDomain
  exact Metric.measure_ball_pos (μ := volume) (x := c) hmin

end
end StaticSanityCheck.Causal
