import Mathlib.MeasureTheory.Integral.Bochner.Set
import Mathlib.MeasureTheory.Measure.OpenPos
import Mathlib.MeasureTheory.Measure.Typeclasses.Finite
import Mathlib.Tactic

import StaticSanityCheck.Causal.ProxyDomains

namespace StaticSanityCheck.Causal

open Filter MeasureTheory
open scoped Topology

set_option autoImplicit false
noncomputable section

/-- Horizon radius of the de Sitter static patch proxy domain. -/
def dSHorizonRadius (H : Real) : Real := H⁻¹

/-- De Sitter proxy domain used by the current IR construction:
`D_Theta(R) = B_{min(R, H^-1)}(0)`. -/
def dSProxyDomain (H R : Real) : Set E3 :=
  cappedBallDomain (0 : E3) R (dSHorizonRadius H)

/-- Denominator functional of the leafwise normalized average on the de Sitter proxy family. -/
def I0 (H R : Real) : Real := volume.real (dSProxyDomain H R)

/-- Numerator functional of the leafwise normalized average on the de Sitter proxy family. -/
def I1 (H R : Real) (f : E3 → Real) : Real :=
  ∫ x in dSProxyDomain H R, f x

/-- Normalized average on the de Sitter proxy domain. -/
def leafAverage (H R : Real) (f : E3 → Real) : Real :=
  I1 H R f / I0 H R

theorem dSHorizonRadius_pos {H : Real} (hH : 0 < H) :
    0 < dSHorizonRadius H := by
  exact inv_pos.mpr hH

theorem dSProxyDomain_mono (H : Real) :
    Monotone (dSProxyDomain H) := by
  simpa [dSProxyDomain] using cappedBallDomain_mono (c := (0 : E3)) (Rc := dSHorizonRadius H)

theorem dSProxyDomain_measure_lt_top (H R : Real) :
    volume (dSProxyDomain H R) < ⊤ := by
  simpa [dSProxyDomain] using cappedBallDomain_measure_lt_top (c := (0 : E3)) R (dSHorizonRadius H)

theorem dSProxyDomain_eq_horizon_of_ge {H R : Real}
    (hR : dSHorizonRadius H ≤ R) :
    dSProxyDomain H R = ballDomain (0 : E3) (dSHorizonRadius H) := by
  simpa [dSProxyDomain] using
    (cappedBallDomain_eq_cap_of_ge (c := (0 : E3)) (R := R) (Rc := dSHorizonRadius H) hR)

theorem I0_pos_of_pos {H R : Real} (hH : 0 < H) (hR : 0 < R) :
    0 < I0 H R := by
  unfold I0 dSProxyDomain
  have hpos : 0 < volume (cappedBallDomain (0 : E3) R (dSHorizonRadius H)) :=
    cappedBallDomain_measure_pos (c := (0 : E3)) hR (dSHorizonRadius_pos hH)
  have htop : volume (cappedBallDomain (0 : E3) R (dSHorizonRadius H)) ≠ ⊤ :=
    (cappedBallDomain_measure_lt_top (c := (0 : E3)) R (dSHorizonRadius H)).ne
  exact ENNReal.toReal_pos hpos.ne' htop

theorem I0_eq_horizon_of_ge {H R : Real}
    (hR : dSHorizonRadius H ≤ R) :
    I0 H R = volume.real (ballDomain (0 : E3) (dSHorizonRadius H)) := by
  unfold I0
  rw [dSProxyDomain_eq_horizon_of_ge hR]

theorem I1_eq_horizon_of_ge {H R : Real} {f : E3 → Real}
    (hR : dSHorizonRadius H ≤ R) :
    I1 H R f = ∫ x in ballDomain (0 : E3) (dSHorizonRadius H), f x := by
  unfold I1
  rw [dSProxyDomain_eq_horizon_of_ge hR]

theorem leafAverage_eq_horizon_of_ge {H R : Real} {f : E3 → Real}
    (hR : dSHorizonRadius H ≤ R) :
    leafAverage H R f =
      (∫ x in ballDomain (0 : E3) (dSHorizonRadius H), f x) /
        volume.real (ballDomain (0 : E3) (dSHorizonRadius H)) := by
  unfold leafAverage
  rw [I1_eq_horizon_of_ge hR, I0_eq_horizon_of_ge hR]

theorem leafAverage_eventuallyEq_horizon (H : Real) (f : E3 → Real) :
    (fun R : Real => leafAverage H R f) =ᶠ[atTop]
      fun _ : Real =>
        (∫ x in ballDomain (0 : E3) (dSHorizonRadius H), f x) /
          volume.real (ballDomain (0 : E3) (dSHorizonRadius H)) := by
  exact (eventually_ge_atTop (dSHorizonRadius H)).mono
    (fun R hR => leafAverage_eq_horizon_of_ge (H := H) (R := R) (f := f) hR)

theorem leafAverage_tendsto_horizon (H : Real) (f : E3 → Real) :
    Tendsto (fun R : Real => leafAverage H R f) atTop
      (nhds
        ((∫ x in ballDomain (0 : E3) (dSHorizonRadius H), f x) /
          volume.real (ballDomain (0 : E3) (dSHorizonRadius H)))) := by
  refine Tendsto.congr' ?_ tendsto_const_nhds
  exact (leafAverage_eventuallyEq_horizon H f).symm

end
end StaticSanityCheck.Causal
