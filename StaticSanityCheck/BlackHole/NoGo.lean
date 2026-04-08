import Mathlib.Data.Real.Basic
import Mathlib.Tactic

import StaticSanityCheck.BlackHole.CoreAsymptotics

namespace StaticSanityCheck.BlackHole

set_option autoImplicit false
noncomputable section

/-- Integrable / marginal / nonintegrable cutoff classes for `K2 ~ r^{-n}`. -/
inductive CoreCutoffClass
  | integrable
  | marginal
  | nonintegrable
  deriving DecidableEq, Repr

/-- Power-law exponent attached to a core profile. -/
def normalizedCoreAdmissible (n : Real) : Prop :=
  n < 3

/-- Marginal-or-worse cores are excluded by the normalized channel. -/
def marginalOrWorse (n : Real) : Prop :=
  3 <= n

/-- Classification function for the cutoff exponent. -/
def classifyCoreExponent (n : Real) : CoreCutoffClass :=
  if _ : n < 3 then
    CoreCutoffClass.integrable
  else if _ : n = 3 then
    CoreCutoffClass.marginal
  else
    CoreCutoffClass.nonintegrable

theorem classifyCoreExponent_eq_integrable_iff {n : Real} :
    classifyCoreExponent n = CoreCutoffClass.integrable <-> n < 3 := by
  constructor
  · intro hcls
    by_cases hlt : n < 3
    · exact hlt
    · have hne : classifyCoreExponent n ≠ CoreCutoffClass.integrable := by
        unfold classifyCoreExponent
        split_ifs <;> simp_all
      exact False.elim (hne hcls)
  · intro hlt
    unfold classifyCoreExponent
    simp [hlt]

theorem classifyCoreExponent_eq_marginal_of_eq_three {n : Real} (hn : n = 3) :
    classifyCoreExponent n = CoreCutoffClass.marginal := by
  subst n
  unfold classifyCoreExponent
  norm_num

theorem classifyCoreExponent_eq_nonintegrable_of_gt_three {n : Real} (hn : 3 < n) :
    classifyCoreExponent n = CoreCutoffClass.nonintegrable := by
  unfold classifyCoreExponent
  have hnot : ¬ n < 3 := by linarith
  have hneq : n ≠ 3 := by linarith
  simp [hnot, hneq]

/-- Marginal or worse means the normalized channel is not admissible. -/
theorem marginalOrWorse_not_normalizedCoreAdmissible {n : Real}
    (hn : marginalOrWorse n) :
    ¬ normalizedCoreAdmissible n := by
  intro hadm
  unfold marginalOrWorse normalizedCoreAdmissible at *
  linarith

/-- The geometric Kottler crossing core is exactly marginal. -/
theorem kottlerGeometricCore_is_marginal :
    classifyCoreExponent singularCoreExponent = CoreCutoffClass.marginal := by
  exact classifyCoreExponent_eq_marginal_of_eq_three singularCoreExponent_eq_three

/-- The geometric Kottler crossing core fails the normalized-core admissibility test. -/
theorem kottlerGeometricCore_noGo :
    ¬ normalizedCoreAdmissible singularCoreExponent := by
  apply marginalOrWorse_not_normalizedCoreAdmissible
  unfold marginalOrWorse
  simp [singularCoreExponent]

/--
Abstract no-go theorem: any singular or marginal crossing core with exponent
`n >= 3` is excluded by the normalized channel.
-/
theorem crossingCore_noGo_of_marginalOrWorse {n : Real}
    (hn : 3 <= n) :
    ¬ normalizedCoreAdmissible n := by
  exact marginalOrWorse_not_normalizedCoreAdmissible hn

end

end StaticSanityCheck.BlackHole
