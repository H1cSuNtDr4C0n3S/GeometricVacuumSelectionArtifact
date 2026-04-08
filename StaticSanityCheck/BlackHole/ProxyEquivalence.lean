import Mathlib.Order.Filter.AtTopBot.Field
import Mathlib.Analysis.SpecificLimits.Basic
import Mathlib.Tactic

import StaticSanityCheck.IRDominance
import StaticSanityCheck.Causal.LorentzianReachability
import StaticSanityCheck.BlackHole.RegularizedCore

namespace StaticSanityCheck.BlackHole

open Filter
open StaticSanityCheck.Causal

set_option autoImplicit false
noncomputable section

/-- Two black-hole proxy prescriptions compared in the appendix. -/
inductive BHProxyKind
  | redshiftThreshold
  | apparentHorizon
  deriving DecidableEq, Repr

/-- Family of normalized black-hole corrections attached to a proxy prescription. -/
structure BHProxyIRFamily where
  numerator : Real -> Real
  normalization : Real -> Real

/-- Class-level statement that the BH correction is IR-suppressed / subleading. -/
def irSuppressedSubleading (family : BHProxyIRFamily) : Prop :=
  Tendsto (fun R => family.numerator R / family.normalization R) atTop (nhds 0)

/-- Two proxy prescriptions belong to the same IR class when they are both subleading. -/
def sameIRClass (redFamily ahFamily : BHProxyIRFamily) : Prop :=
  irSuppressedSubleading redFamily /\ irSuppressedSubleading ahFamily

/-- The redshift-threshold proxy is in the quasi-local accessibility class. -/
theorem redshiftProxy_is_quasiLocalAccessibilityDomain (M H z2 : Real) :
    IsQuasiLocalAccessibilityDomain (kottlerRedshiftProxyDomain M H z2) (kottlerPotential M H) := by
  exact kottlerRedshiftProxyDomain_isQuasiLocalAccessibilityDomain M H z2

/-- The apparent-horizon proxy is in the quasi-local accessibility class. -/
theorem apparentHorizonProxy_is_quasiLocalAccessibilityDomain (M H : Real) :
    IsQuasiLocalAccessibilityDomain (kottlerApparentHorizonProxyDomain M H) (kottlerPotential M H) := by
  exact kottlerApparentHorizonProxyDomain_isQuasiLocalAccessibilityDomain M H

/--
Abstract IR-suppression lemma for a proxy family: if the local numerator is
eventually constant while the normalization diverges, the BH correction is
subleading.
-/
theorem irSuppressedSubleading_of_eventuallyEq_const
    (family : BHProxyIRFamily) {C : Real}
    (hN : ∀ᶠ R in atTop, family.numerator R = C)
    (hD : Tendsto family.normalization atTop atTop) :
    irSuppressedSubleading family := by
  exact StaticSanityCheck.tendsto_div_atTop_zero_of_eventuallyEq_const
    (N := family.numerator) (D := family.normalization) (C := C) hN hD

/--
If both proxy prescriptions satisfy the abstract local-source IR-suppression
hypotheses, then both belong to the same paper-facing IR class.
-/
theorem proxyPair_sameIRClass_of_eventuallyEq_const
    (redFamily ahFamily : BHProxyIRFamily)
    {Cred Cah : Real}
    (hRedN : ∀ᶠ R in atTop, redFamily.numerator R = Cred)
    (hRedD : Tendsto redFamily.normalization atTop atTop)
    (hAhN : ∀ᶠ R in atTop, ahFamily.numerator R = Cah)
    (hAhD : Tendsto ahFamily.normalization atTop atTop) :
    sameIRClass redFamily ahFamily := by
  exact ⟨
    irSuppressedSubleading_of_eventuallyEq_const redFamily hRedN hRedD,
    irSuppressedSubleading_of_eventuallyEq_const ahFamily hAhN hAhD
  ⟩

/--
Paper-facing packaging of the proxy-equivalence claim:
both standard Kottler proxy prescriptions are quasi-local accessibility domains,
and under the same abstract local-source IR hypotheses they are both
IR-suppressed / subleading.
-/
theorem kottlerProxyPair_quasiLocal_and_sameIRClass
    (M H z2 : Real) (redFamily ahFamily : BHProxyIRFamily)
    {Cred Cah : Real}
    (hRedN : ∀ᶠ R in atTop, redFamily.numerator R = Cred)
    (hRedD : Tendsto redFamily.normalization atTop atTop)
    (hAhN : ∀ᶠ R in atTop, ahFamily.numerator R = Cah)
    (hAhD : Tendsto ahFamily.normalization atTop atTop) :
    IsQuasiLocalAccessibilityDomain (kottlerRedshiftProxyDomain M H z2) (kottlerPotential M H) /\
      IsQuasiLocalAccessibilityDomain (kottlerApparentHorizonProxyDomain M H) (kottlerPotential M H) /\
      sameIRClass redFamily ahFamily := by
  refine ⟨redshiftProxy_is_quasiLocalAccessibilityDomain M H z2, ?_, ?_⟩
  · exact apparentHorizonProxy_is_quasiLocalAccessibilityDomain M H
  · exact proxyPair_sameIRClass_of_eventuallyEq_const redFamily ahFamily hRedN hRedD hAhN hAhD

/-- The symbolic class claim behind notebook `04` is subsumed by subleading IR behavior. -/
theorem BH_selection_not_switched_off_of_sameIRClass
    {redFamily ahFamily : BHProxyIRFamily}
    (hclass : sameIRClass redFamily ahFamily) :
    irSuppressedSubleading redFamily /\ irSuppressedSubleading ahFamily := by
  exact hclass

end

end StaticSanityCheck.BlackHole
