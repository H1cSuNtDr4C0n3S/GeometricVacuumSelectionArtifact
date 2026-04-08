import Mathlib.Analysis.Normed.Module.Basic
import Mathlib.Data.Real.Basic
import Mathlib.Tactic

import StaticSanityCheck.Causal.ProxyDomains
import StaticSanityCheck.Causal.KottlerDomain

namespace StaticSanityCheck.Causal

set_option autoImplicit false
noncomputable section

/-- Minimal symmetric-sector Lorentzian interior region determined by the static
metric function `f(r)`: radial causal witnesses are admitted only where `f(r) > 0`. -/
def radialLorentzInteriorSet (f : Real → Real) : Set Real :=
  {r | 0 < r ∧ 0 < f r}

/-- Minimal symmetric-sector Lorentzian reachability from the origin in a radial
static patch: every point on the radial segment stays in the Lorentzian interior region. -/
def originRadialLorentzReachable (f : Real → Real) (x : E3) : Prop :=
  ∀ t ∈ Set.Icc (0 : Real) 1, 0 < f ‖t • x‖

/-- Minimal symmetric-sector Lorentzian domain generated from the origin. -/
def originRadialLorentzDomain (f : Real → Real) : Set E3 :=
  {x | originRadialLorentzReachable f x}

/-- Minimal symmetric-sector Lorentzian reachability between radii:
the whole connecting radial interval stays in the Lorentzian interior region. -/
def intervalRadialLorentzReachable (f : Real → Real) (anchor r : Real) : Prop :=
  ∀ u ∈ Set.Icc (min anchor r) (max anchor r), u ∈ radialLorentzInteriorSet f

/-- Minimal symmetric-sector Lorentzian domain generated from an anchor radius. -/
def intervalRadialLorentzDomain (f : Real → Real) (anchor : Real) : Set Real :=
  {r | intervalRadialLorentzReachable f anchor r}

/-- Theorem-level classification predicate for the broader quasi-local
accessibility-functional class used in the paper appendix. -/
def IsQuasiLocalAccessibilityDomain (D : Set Real) (A : Real → Real) : Prop :=
  ∃ alpha : Real, D = radialSuperlevelDomain A alpha

@[simp] theorem mem_radialLorentzInteriorSet {f : Real → Real} {r : Real} :
    r ∈ radialLorentzInteriorSet f ↔ 0 < r ∧ 0 < f r := by
  rfl

@[simp] theorem mem_originRadialLorentzDomain {f : Real → Real} {x : E3} :
    x ∈ originRadialLorentzDomain f ↔ originRadialLorentzReachable f x := by
  rfl

@[simp] theorem mem_intervalRadialLorentzDomain {f : Real → Real} {anchor r : Real} :
    r ∈ intervalRadialLorentzDomain f anchor ↔ intervalRadialLorentzReachable f anchor r := by
  rfl

theorem intervalRadialLorentzDomain_eq_Ioo_of_interior_eq_Ioo
    {f : Real → Real} {rin rout anchor : Real}
    (hacc : radialLorentzInteriorSet f = Set.Ioo rin rout)
    (hanchor : anchor ∈ Set.Ioo rin rout) :
    intervalRadialLorentzDomain f anchor = Set.Ioo rin rout := by
  ext r
  constructor
  · intro hr
    have hr_mem := hr r ⟨min_le_right anchor r, le_max_right anchor r⟩
    simpa [hacc] using hr_mem
  · intro hr u hu
    have hleft : rin < u := by
      have hmin : rin < min anchor r := by
        exact lt_min hanchor.1 hr.1
      exact lt_of_lt_of_le hmin hu.1
    have hright : u < rout := by
      have hmax : max anchor r < rout := by
        exact max_lt hanchor.2 hr.2
      exact lt_of_le_of_lt hu.2 hmax
    simpa [hacc] using (show u ∈ Set.Ioo rin rout from ⟨hleft, hright⟩)

theorem kottlerRedshiftProxyDomain_isQuasiLocalAccessibilityDomain (M H z2 : Real) :
    IsQuasiLocalAccessibilityDomain (kottlerRedshiftProxyDomain M H z2) (kottlerPotential M H) := by
  exact ⟨z2, rfl⟩

theorem kottlerApparentHorizonProxyDomain_isQuasiLocalAccessibilityDomain (M H : Real) :
    IsQuasiLocalAccessibilityDomain (kottlerApparentHorizonProxyDomain M H) (kottlerPotential M H) := by
  exact ⟨0, rfl⟩

end

end StaticSanityCheck.Causal
