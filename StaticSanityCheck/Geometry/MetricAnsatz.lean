import Mathlib.Data.Real.Basic
import Mathlib.Data.Fin.Basic
import Mathlib.Tactic

namespace StaticSanityCheck.Geometry

set_option autoImplicit false
noncomputable section

/-- Coordinate indices for the four-dimensional spherical ansatz. -/
abbrev Coord := Fin 4

/-- Covariant metric components for the static spherically symmetric ansatz
`diag(A, -B, -r^2, -r^2 sin^2 vartheta)`. -/
def sphericalMetric (A B r vartheta : Real) (i j : Coord) : Real :=
  match i.1, j.1 with
  | 0, 0 => A
  | 1, 1 => -B
  | 2, 2 => -(r ^ 2)
  | 3, 3 => -(r ^ 2 * Real.sin vartheta ^ 2)
  | _, _ => 0

/-- Contravariant metric components for the diagonal inverse metric. -/
def sphericalInvMetric (A B r vartheta : Real) (i j : Coord) : Real :=
  match i.1, j.1 with
  | 0, 0 => 1 / A
  | 1, 1 => -(1 / B)
  | 2, 2 => -(1 / (r ^ 2))
  | 3, 3 => -(1 / (r ^ 2 * Real.sin vartheta ^ 2))
  | _, _ => 0

@[simp] theorem sphericalMetric_00 (A B r vartheta : Real) :
    sphericalMetric A B r vartheta 0 0 = A := by
  rfl

@[simp] theorem sphericalMetric_11 (A B r vartheta : Real) :
    sphericalMetric A B r vartheta 1 1 = -B := by
  rfl

@[simp] theorem sphericalMetric_22 (A B r vartheta : Real) :
    sphericalMetric A B r vartheta 2 2 = -(r ^ 2) := by
  rfl

@[simp] theorem sphericalMetric_33 (A B r vartheta : Real) :
    sphericalMetric A B r vartheta 3 3 = -(r ^ 2 * Real.sin vartheta ^ 2) := by
  rfl

@[simp] theorem sphericalInvMetric_00 (A B r vartheta : Real) :
    sphericalInvMetric A B r vartheta 0 0 = 1 / A := by
  rfl

@[simp] theorem sphericalInvMetric_11 (A B r vartheta : Real) :
    sphericalInvMetric A B r vartheta 1 1 = -(1 / B) := by
  rfl

@[simp] theorem sphericalInvMetric_22 (A B r vartheta : Real) :
    sphericalInvMetric A B r vartheta 2 2 = -(1 / (r ^ 2)) := by
  rfl

@[simp] theorem sphericalInvMetric_33 (A B r vartheta : Real) :
    sphericalInvMetric A B r vartheta 3 3 = -(1 / (r ^ 2 * Real.sin vartheta ^ 2)) := by
  rfl

theorem sphericalMetric_symm (A B r vartheta : Real) (i j : Coord) :
    sphericalMetric A B r vartheta i j = sphericalMetric A B r vartheta j i := by
  fin_cases i <;> fin_cases j <;> simp [sphericalMetric]

theorem sphericalInvMetric_symm (A B r vartheta : Real) (i j : Coord) :
    sphericalInvMetric A B r vartheta i j = sphericalInvMetric A B r vartheta j i := by
  fin_cases i <;> fin_cases j <;> simp [sphericalInvMetric]

end
