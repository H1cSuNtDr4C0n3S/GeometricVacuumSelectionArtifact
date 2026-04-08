import Mathlib.Data.Real.Basic
import Mathlib.Tactic

import StaticSanityCheck.Geometry.Normal

namespace StaticSanityCheck.Geometry

set_option autoImplicit false
noncomputable section

/-- Induced metric `h_{mu nu} = g_{mu nu} - u_mu u_nu`. -/
def inducedMetric (A B r vartheta psiP : Real) (i j : Coord) : Real :=
  sphericalMetric A B r vartheta i j -
    unitNormalCov A B r vartheta psiP i * unitNormalCov A B r vartheta psiP j

theorem inducedMetric_symm (A B r vartheta psiP : Real) (i j : Coord) :
    inducedMetric A B r vartheta psiP i j = inducedMetric A B r vartheta psiP j i := by
  unfold inducedMetric
  rw [sphericalMetric_symm]
  ring

end
