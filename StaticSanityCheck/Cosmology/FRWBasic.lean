import Mathlib.Tactic

namespace StaticSanityCheck.Cosmology

set_option autoImplicit false
noncomputable section

/--
Minimal homogeneous FRW minisuperspace data used in the paper cosmology block.

`comovingVolume` is the coordinate-volume prefactor of the homogeneous leafwise
integral. For a comoving ball it specializes to the usual constant volume
factor, but the first theorem-level identities only need it as a scalar weight.
-/
structure FRWMinisuperspaceData where
  a : Real
  aDot : Real
  N : Real
  comovingVolume : Real

/-- Homogeneous Hubble-squared combination `(aDot / (a N))^2`. -/
def hubbleSq (F : FRWMinisuperspaceData) : Real :=
  (F.aDot / (F.a * F.N)) ^ 2

/-- Paper FRW formula `K^2 = 3 H^2`. -/
def homogeneousK2 (F : FRWMinisuperspaceData) : Real :=
  3 * hubbleSq F

/-- Homogeneous leafwise volume `I0`. -/
def homogeneousI0 (F : FRWMinisuperspaceData) : Real :=
  F.comovingVolume * F.a ^ 3

/-- Homogeneous geometric numerator `I1 = K^2 I0`. -/
def homogeneousI1 (F : FRWMinisuperspaceData) : Real :=
  homogeneousK2 F * homogeneousI0 F

/-- Homogeneous normalized average `Q = I1 / I0`. -/
def homogeneousQ (F : FRWMinisuperspaceData) : Real :=
  homogeneousI1 F / homogeneousI0 F

/-- Exact FRW identity `K^2 = 3 H^2`. -/
theorem homogeneousK2_eq_three_mul_hubbleSq (F : FRWMinisuperspaceData) :
    homogeneousK2 F = 3 * hubbleSq F := by
  rfl

/-- Exact homogeneous numerator formula `I1 = K^2 I0`. -/
theorem homogeneousI1_eq_homogeneousK2_mul_homogeneousI0 (F : FRWMinisuperspaceData) :
    homogeneousI1 F = homogeneousK2 F * homogeneousI0 F := by
  rfl

/-- On homogeneous FRW leaves, `Q = K^2` whenever `I0` is nonzero. -/
theorem homogeneousQ_eq_homogeneousK2 (F : FRWMinisuperspaceData)
    (hI0 : homogeneousI0 F ≠ 0) :
    homogeneousQ F = homogeneousK2 F := by
  unfold homogeneousQ homogeneousI1
  field_simp [hI0]

/-- Paper FRW identity `Q = 3 H^2` on a non-degenerate homogeneous leaf. -/
theorem homogeneousQ_eq_three_mul_hubbleSq (F : FRWMinisuperspaceData)
    (hI0 : homogeneousI0 F ≠ 0) :
    homogeneousQ F = 3 * hubbleSq F := by
  rw [homogeneousQ_eq_homogeneousK2 (F := F) hI0]
  rfl

end

end StaticSanityCheck.Cosmology
