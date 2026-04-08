import Mathlib.Data.Real.Basic

namespace StaticSanityCheck.Causal

set_option autoImplicit false
noncomputable section

/-- Leaf labels are represented by the scalar foliation value `theta`. -/
abbrev LeafLabel := Real

/-- A leaf is modeled at this stage as the subset selected by a fixed label. -/
abbrev Leaf (α : Type*) := Set α

/-- A leaf family associates to each label `theta` a subset of the ambient space. -/
abbrev LeafFamily (α : Type*) := LeafLabel → Leaf α

/-- Restrict an ambient subset to a given leaf. -/
def leafSubdomain {α : Type*} (Sigma : Leaf α) (D : Set α) : Set α := Sigma ∩ D

theorem leafSubdomain_subset_leaf {α : Type*} (Sigma : Leaf α) (D : Set α) :
    leafSubdomain Sigma D ⊆ Sigma := by
  intro x hx
  exact hx.1

theorem leafSubdomain_subset_domain {α : Type*} (Sigma : Leaf α) (D : Set α) :
    leafSubdomain Sigma D ⊆ D := by
  intro x hx
  exact hx.2

/-- A scalar quantity is leafwise constant if it depends only on the leaf label. -/
def leafwiseConstant {α β : Type*} (g : LeafLabel → β) : LeafLabel → α → β :=
  fun theta _ => g theta

@[simp] theorem leafwiseConstant_apply {α β : Type*} (g : LeafLabel → β)
    (theta : LeafLabel) (x : α) :
    leafwiseConstant g theta x = g theta := by
  rfl

end
end StaticSanityCheck.Causal
