import Mathlib.MeasureTheory.Constructions.BorelSpace.Basic
import Mathlib.Algebra.Group.Indicator
import Mathlib.Data.Real.Basic

namespace StaticSanityCheck.Causal

set_option autoImplicit false
noncomputable section

variable {α : Type*}

/-- Real-valued indicator of a proxy domain, matching the `chi_theta` notation in the paper. -/
def domainIndicator (s : Set α) : α → Real :=
  Set.indicator s (fun _ => (1 : Real))

@[simp] theorem domainIndicator_of_mem {s : Set α} {x : α} (hx : x ∈ s) :
    domainIndicator s x = 1 := by
  simp [domainIndicator, hx]

@[simp] theorem domainIndicator_of_not_mem {s : Set α} {x : α} (hx : x ∉ s) :
    domainIndicator s x = 0 := by
  simp [domainIndicator, hx]

theorem domainIndicator_nonneg (s : Set α) (x : α) :
    0 ≤ domainIndicator s x := by
  by_cases hx : x ∈ s
  · simp [domainIndicator_of_mem hx]
  · simp [domainIndicator_of_not_mem hx]

theorem measurable_domainIndicator {α : Type*} [MeasurableSpace α] {s : Set α} (hs : MeasurableSet s) :
    Measurable (domainIndicator s) := by
  simpa [domainIndicator] using (measurable_const.indicator hs)

end
end StaticSanityCheck.Causal
