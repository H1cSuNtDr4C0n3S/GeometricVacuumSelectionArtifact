import Mathlib.Algebra.BigOperators.Fin
import Mathlib.Data.Real.Basic
import Mathlib.Tactic

import StaticSanityCheck.Geometry.MetricAnsatz

namespace StaticSanityCheck.Geometry

open scoped BigOperators

set_option autoImplicit false
noncomputable section

/-- Covector components of `d Theta` for the ansatz `Theta(t,r) = t + psi(r)`. -/
def thetaGradientCov (psiP : Real) : Coord → Real
  | i =>
      match i.1 with
      | 0 => 1
      | 1 => psiP
      | _ => 0

@[simp] theorem thetaGradientCov_0 (psiP : Real) :
    thetaGradientCov psiP 0 = 1 := by
  rfl

@[simp] theorem thetaGradientCov_1 (psiP : Real) :
    thetaGradientCov psiP 1 = psiP := by
  rfl

@[simp] theorem thetaGradientCov_2 (psiP : Real) :
    thetaGradientCov psiP 2 = 0 := by
  rfl

@[simp] theorem thetaGradientCov_3 (psiP : Real) :
    thetaGradientCov psiP 3 = 0 := by
  rfl

/-- Contraction of two covectors with a contravariant metric. -/
def covectorPair (gInv : Coord → Coord → Real) (w z : Coord → Real) : Real :=
  ∑ i, ∑ j, gInv i j * w i * z j

/-- First-principles coordinate version of the invariant
`X = g^{mu nu} d_mu Theta d_nu Theta` for the spherical ansatz. -/
def XGeom (A B r vartheta psiP : Real) : Real :=
  covectorPair (sphericalInvMetric A B r vartheta) (thetaGradientCov psiP) (thetaGradientCov psiP)

/-- This recovers the closed expression quoted in the paper for the spherical ansatz. -/
theorem XGeom_eq_closedForm (A B r vartheta psiP : Real) :
    XGeom A B r vartheta psiP = 1 / A - psiP ^ 2 / B := by
  unfold XGeom covectorPair
  simp [Fin.sum_univ_four, sphericalInvMetric, thetaGradientCov]
  ring

@[simp] theorem XGeom_static (A B r vartheta : Real) :
    XGeom A B r vartheta 0 = 1 / A := by
  rw [XGeom_eq_closedForm]
  simp

end
