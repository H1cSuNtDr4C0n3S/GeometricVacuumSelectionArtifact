import Mathlib.Data.Real.Basic
import Mathlib.Tactic

import StaticSanityCheck.StaticLimit
import StaticSanityCheck.DeSitterPG
import StaticSanityCheck.Geometry.Projector

namespace StaticSanityCheck.Geometry

set_option autoImplicit false
noncomputable section

/-- The new geometric `X` invariant matches the legacy closed expression used in
the current artifact. -/
theorem XGeom_eq_legacy_XInvariant (A B r vartheta psiP : Real) :
    XGeom A B r vartheta psiP = StaticSanityCheck.XInvariant A B psiP := by
  rw [XGeom_eq_closedForm]
  rfl

/-- Static foliation check recovered from the new geometry layer. -/
theorem XGeom_static_eq_legacy (A B r vartheta : Real) :
    XGeom A B r vartheta 0 = 1 / A := by
  rw [XGeom_eq_legacy_XInvariant]
  exact StaticSanityCheck.XInvariant_static A B

/-- De Sitter PG slicing now factors through the new geometric `X` layer. -/
theorem deSitterPG_X_eq_one_from_geometry {H r vartheta : Real}
    (hA : StaticSanityCheck.dS_A H r ≠ 0) :
    XGeom (StaticSanityCheck.dS_A H r) (StaticSanityCheck.dS_B H r) r vartheta
      (StaticSanityCheck.dS_PG_psi' H r) = 1 := by
  rw [XGeom_eq_legacy_XInvariant]
  exact StaticSanityCheck.deSitterPG_X_eq_one hA

end
