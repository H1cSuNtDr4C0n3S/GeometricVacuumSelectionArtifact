import Mathlib.Algebra.BigOperators.Fin
import Mathlib.Data.Real.Basic
import Mathlib.Tactic

import StaticSanityCheck.Geometry.ExtrinsicCurvature

namespace StaticSanityCheck.Geometry

open scoped BigOperators

set_option autoImplicit false
noncomputable section

/-- Contraction of two vectors with a covariant metric. -/
def vectorPair (g : Coord → Coord → Real) (v w : Coord → Real) : Real :=
  ∑ i, ∑ j, g i j * v i * w j

/-- The adapted radial tangent vector to the leaf `Theta = const`, represented
in the coordinate basis by `dt/dr = -psi'`. -/
def leafRadialTangent (psiP : Real) : Coord → Real
  | 0 => -psiP
  | 1 => 1
  | _ => 0

/-- The angular coordinate tangent vector `∂_vartheta`. -/
def leafThetaTangent : Coord → Real
  | 2 => 1
  | _ => 0

/-- The angular coordinate tangent vector `∂_varphi`. -/
def leafPhiTangent : Coord → Real
  | 3 => 1
  | _ => 0

/-- Evaluation of a covector on a vector. -/
def covectorOnVector (w v : Coord → Real) : Real := ∑ i, w i * v i

theorem leafRadialTangent_tangent_to_leaf (psiP : Real) :
    covectorOnVector (thetaGradientCov psiP) (leafRadialTangent psiP) = 0 := by
  unfold covectorOnVector leafRadialTangent
  simp [Fin.sum_univ_four, thetaGradientCov]

theorem leafMetric_rr (A B r vartheta psiP : Real) :
    vectorPair (sphericalMetric A B r vartheta)
      (leafRadialTangent psiP) (leafRadialTangent psiP) = A * psiP ^ 2 - B := by
  unfold vectorPair leafRadialTangent
  simp [Fin.sum_univ_four, sphericalMetric]
  ring

theorem leafMetric_thetatheta (A B r vartheta _psiP : Real) :
    vectorPair (sphericalMetric A B r vartheta) leafThetaTangent leafThetaTangent = -(r ^ 2) := by
  unfold vectorPair leafThetaTangent
  simp [Fin.sum_univ_four, sphericalMetric]

theorem leafMetric_phiphi (A B r vartheta _psiP : Real) :
    vectorPair (sphericalMetric A B r vartheta) leafPhiTangent leafPhiTangent =
      -(r ^ 2 * Real.sin vartheta ^ 2) := by
  unfold vectorPair leafPhiTangent
  simp [Fin.sum_univ_four, sphericalMetric]

/-- The geometric leaf-radial extrinsic-curvature component in the adapted
leaf basis. -/
def leafRadialExtrinsic
    (A B AAp BBp r vartheta psiP psiPP : Real) : Real :=
  ∑ alpha, ∑ beta,
    leafRadialTangent psiP alpha *
      leafRadialTangent psiP beta *
      covariantDerivativeUnitNormal A B AAp BBp r vartheta psiP psiPP alpha beta

/-- The geometric `vartheta vartheta` component in the adapted leaf basis. -/
def leafThetaExtrinsic
    (A B AAp BBp r vartheta psiP psiPP : Real) : Real :=
  ∑ alpha, ∑ beta,
    leafThetaTangent alpha *
      leafThetaTangent beta *
      covariantDerivativeUnitNormal A B AAp BBp r vartheta psiP psiPP alpha beta

/-- The geometric `varphi varphi` component in the adapted leaf basis. -/
def leafPhiExtrinsic
    (A B AAp BBp r vartheta psiP psiPP : Real) : Real :=
  ∑ alpha, ∑ beta,
    leafPhiTangent alpha *
      leafPhiTangent beta *
      covariantDerivativeUnitNormal A B AAp BBp r vartheta psiP psiPP alpha beta

end
