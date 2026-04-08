import Mathlib.Algebra.BigOperators.Fin
import Mathlib.Data.Real.Basic
import Mathlib.Tactic

import StaticSanityCheck.Geometry.ThetaField

namespace StaticSanityCheck.Geometry

open scoped BigOperators

set_option autoImplicit false
noncomputable section

/-- Covariant unit normal `u_mu = d_mu Theta / sqrt(X)`. -/
def unitNormalCov (A B r vartheta psiP : Real) : Coord → Real :=
  fun i => thetaGradientCov psiP i / Real.sqrt (XGeom A B r vartheta psiP)

/-- Raising a covector with the inverse metric. -/
def raiseCovector (gInv : Coord → Coord → Real) (w : Coord → Real) : Coord → Real :=
  fun i => ∑ j, gInv i j * w j

/-- Contravariant unit normal obtained by raising the covariant one. -/
def unitNormalContr (A B r vartheta psiP : Real) : Coord → Real :=
  raiseCovector (sphericalInvMetric A B r vartheta) (unitNormalCov A B r vartheta psiP)

@[simp] theorem unitNormalCov_0 (A B r vartheta psiP : Real) :
    unitNormalCov A B r vartheta psiP 0 = 1 / Real.sqrt (XGeom A B r vartheta psiP) := by
  simp [unitNormalCov]

@[simp] theorem unitNormalCov_1 (A B r vartheta psiP : Real) :
    unitNormalCov A B r vartheta psiP 1 = psiP / Real.sqrt (XGeom A B r vartheta psiP) := by
  simp [unitNormalCov]

@[simp] theorem unitNormalCov_2 (A B r vartheta psiP : Real) :
    unitNormalCov A B r vartheta psiP 2 = 0 := by
  simp [unitNormalCov]

@[simp] theorem unitNormalCov_3 (A B r vartheta psiP : Real) :
    unitNormalCov A B r vartheta psiP 3 = 0 := by
  simp [unitNormalCov]

@[simp] theorem unitNormalContr_0 (A B r vartheta psiP : Real) :
    unitNormalContr A B r vartheta psiP 0 =
      (1 / A) / Real.sqrt (XGeom A B r vartheta psiP) := by
  unfold unitNormalContr raiseCovector
  simp [Fin.sum_univ_four, sphericalInvMetric, unitNormalCov, thetaGradientCov]
  ring

@[simp] theorem unitNormalContr_1 (A B r vartheta psiP : Real) :
    unitNormalContr A B r vartheta psiP 1 =
      -(psiP / B) / Real.sqrt (XGeom A B r vartheta psiP) := by
  unfold unitNormalContr raiseCovector
  simp [Fin.sum_univ_four, sphericalInvMetric, unitNormalCov, thetaGradientCov]
  ring

@[simp] theorem unitNormalContr_2 (A B r vartheta psiP : Real) :
    unitNormalContr A B r vartheta psiP 2 = 0 := by
  unfold unitNormalContr raiseCovector
  simp [Fin.sum_univ_four, sphericalInvMetric, unitNormalCov, thetaGradientCov]

@[simp] theorem unitNormalContr_3 (A B r vartheta psiP : Real) :
    unitNormalContr A B r vartheta psiP 3 = 0 := by
  unfold unitNormalContr raiseCovector
  simp [Fin.sum_univ_four, sphericalInvMetric, unitNormalCov, thetaGradientCov]

/-- The normalization check corresponding to `g^{mu nu} u_mu u_nu = 1`. -/
theorem unitNormalCov_normSq_eq_one
    (A B r vartheta psiP : Real)
    (hX : 0 < XGeom A B r vartheta psiP) :
    covectorPair (sphericalInvMetric A B r vartheta)
      (unitNormalCov A B r vartheta psiP)
      (unitNormalCov A B r vartheta psiP) = 1 := by
  have hXne : XGeom A B r vartheta psiP ≠ 0 := ne_of_gt hX
  calc
    covectorPair (sphericalInvMetric A B r vartheta)
        (unitNormalCov A B r vartheta psiP)
        (unitNormalCov A B r vartheta psiP)
        =
      (1 / A - psiP ^ 2 / B) / (Real.sqrt (XGeom A B r vartheta psiP) ^ 2) := by
          unfold covectorPair unitNormalCov
          simp [Fin.sum_univ_four, sphericalInvMetric, thetaGradientCov]
          ring
    _ = XGeom A B r vartheta psiP / (Real.sqrt (XGeom A B r vartheta psiP) ^ 2) := by
          rw [XGeom_eq_closedForm]
    _ = XGeom A B r vartheta psiP / XGeom A B r vartheta psiP := by
          rw [Real.sq_sqrt (le_of_lt hX)]
    _ = 1 := by
          field_simp [hXne]

end
