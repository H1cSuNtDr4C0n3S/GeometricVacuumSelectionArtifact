import Mathlib.Tactic

import StaticSanityCheck.Causal.DeSitterDomain
import StaticSanityCheck.DeSitterWellPosed

namespace StaticSanityCheck.Causal

open Filter

set_option autoImplicit false
noncomputable section

theorem dSHorizonRadius_eq_legacy (H : Real) :
    dSHorizonRadius H = StaticSanityCheck.DeSitterWellPosed.dSHorizonRadius H := by
  rfl

theorem dSProxyDomain_eq_legacy (H R : Real) :
    dSProxyDomain H R = StaticSanityCheck.DeSitterWellPosed.dSDomain H R := by
  unfold dSProxyDomain StaticSanityCheck.DeSitterWellPosed.dSDomain
  rfl

theorem I0_eq_legacy (H R : Real) :
    I0 H R = StaticSanityCheck.DeSitterWellPosed.I0 H R := by
  unfold I0 StaticSanityCheck.DeSitterWellPosed.I0
  rw [dSProxyDomain_eq_legacy]

theorem I1_eq_legacy (H R : Real) (f : E3 → Real) :
    I1 H R f = StaticSanityCheck.DeSitterWellPosed.I1 H R f := by
  unfold I1 StaticSanityCheck.DeSitterWellPosed.I1
  rw [dSProxyDomain_eq_legacy]

theorem leafAverage_eq_legacy (H R : Real) (f : E3 → Real) :
    leafAverage H R f = StaticSanityCheck.DeSitterWellPosed.leafAverage H R f := by
  unfold leafAverage StaticSanityCheck.DeSitterWellPosed.leafAverage
  rw [I0_eq_legacy, I1_eq_legacy]

end
end StaticSanityCheck.Causal
