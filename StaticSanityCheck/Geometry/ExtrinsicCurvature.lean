import Mathlib.Algebra.BigOperators.Fin
import Mathlib.Data.Real.Basic
import Mathlib.Tactic

import StaticSanityCheck.Geometry.Connection
import StaticSanityCheck.Geometry.Projector

namespace StaticSanityCheck.Geometry

open scoped BigOperators

set_option autoImplicit false
noncomputable section

/-- The radial derivative of `X = 1/A - psi'^2 / B` compatible with the
spherical ansatz and the derivative data `AAp`, `BBp`, `psiPP`. -/
def XRadialDeriv (A B AAp BBp psiP psiPP : Real) : Real :=
  -(AAp / (A ^ 2)) - (2 * psiP * psiPP) / B + (psiP ^ 2 * BBp) / (B ^ 2)

/-- Coordinate partials of the covariant unit normal compatible with the
spherical ansatz. Only the radial derivatives are nonzero. -/
def unitNormalCovPartial
    (A B AAp BBp r vartheta psiP psiPP : Real) (alpha beta : Coord) : Real :=
  match alpha.1, beta.1 with
  | 1, 0 =>
      -(XRadialDeriv A B AAp BBp psiP psiPP) /
        (2 * (Real.sqrt (XGeom A B r vartheta psiP) ^ 3))
  | 1, 1 =>
      psiPP / Real.sqrt (XGeom A B r vartheta psiP) -
        psiP * XRadialDeriv A B AAp BBp psiP psiPP /
          (2 * (Real.sqrt (XGeom A B r vartheta psiP) ^ 3))
  | _, _ => 0

/-- Covariant derivative of the covariant unit normal. -/
def covariantDerivativeUnitNormal
    (A B AAp BBp r vartheta psiP psiPP : Real) (alpha beta : Coord) : Real :=
  unitNormalCovPartial A B AAp BBp r vartheta psiP psiPP alpha beta -
    ∑ sigma,
      christoffel A B AAp BBp r vartheta sigma alpha beta *
        unitNormalCov A B r vartheta psiP sigma

/-- Mixed projector `h^alpha_mu = delta^alpha_mu - u^alpha u_mu`. -/
def projectorMixed (A B r vartheta psiP : Real) (alpha mu : Coord) : Real :=
  (if alpha = mu then (1 : Real) else 0) -
    unitNormalContr A B r vartheta psiP alpha *
      unitNormalCov A B r vartheta psiP mu

/-- Extrinsic curvature `K_{mu nu} = h^alpha_mu h^beta_nu nabla_alpha u_beta`. -/
def extrinsicCurvature
    (A B AAp BBp r vartheta psiP psiPP : Real) (mu nu : Coord) : Real :=
  ∑ alpha, ∑ beta,
    projectorMixed A B r vartheta psiP alpha mu *
      projectorMixed A B r vartheta psiP beta nu *
      covariantDerivativeUnitNormal A B AAp BBp r vartheta psiP psiPP alpha beta

theorem covariantDerivativeUnitNormal_thetatheta
    (A B AAp BBp r vartheta psiP psiPP : Real) :
    covariantDerivativeUnitNormal A B AAp BBp r vartheta psiP psiPP 2 2 =
      (1 / B : Real) * r * (psiP / Real.sqrt (XGeom A B r vartheta psiP)) := by
  unfold covariantDerivativeUnitNormal unitNormalCovPartial
  simp [Fin.sum_univ_four, christoffel_t_thetatheta, christoffel_r_thetatheta, unitNormalCov]

theorem covariantDerivativeUnitNormal_phiphi
    (A B AAp BBp r vartheta psiP psiPP : Real) :
    covariantDerivativeUnitNormal A B AAp BBp r vartheta psiP psiPP 3 3 =
      (1 / B : Real) * r * (Real.sin vartheta ^ 2) *
        (psiP / Real.sqrt (XGeom A B r vartheta psiP)) := by
  unfold covariantDerivativeUnitNormal unitNormalCovPartial
  simp [Fin.sum_univ_four, christoffel_t_phiphi, christoffel_r_phiphi, unitNormalCov]

theorem projectorMixed_on_theta
    (A B r vartheta psiP : Real) (alpha : Coord) :
    projectorMixed A B r vartheta psiP alpha 2 = if alpha = 2 then (1 : Real) else 0 := by
  unfold projectorMixed
  simp

theorem projectorMixed_on_phi
    (A B r vartheta psiP : Real) (alpha : Coord) :
    projectorMixed A B r vartheta psiP alpha 3 = if alpha = 3 then (1 : Real) else 0 := by
  unfold projectorMixed
  simp

theorem extrinsicCurvature_thetatheta
    (A B AAp BBp r vartheta psiP psiPP : Real) :
    extrinsicCurvature A B AAp BBp r vartheta psiP psiPP 2 2 =
      (1 / B : Real) * r * (psiP / Real.sqrt (XGeom A B r vartheta psiP)) := by
  unfold extrinsicCurvature
  simp [projectorMixed_on_theta, covariantDerivativeUnitNormal_thetatheta]

theorem extrinsicCurvature_phiphi
    (A B AAp BBp r vartheta psiP psiPP : Real) :
    extrinsicCurvature A B AAp BBp r vartheta psiP psiPP 3 3 =
      (1 / B : Real) * r * (Real.sin vartheta ^ 2) *
        (psiP / Real.sqrt (XGeom A B r vartheta psiP)) := by
  unfold extrinsicCurvature
  simp [projectorMixed_on_phi, covariantDerivativeUnitNormal_phiphi]

theorem extrinsicCurvature_phiphi_eq_sin_sq_mul_thetatheta
    (A B AAp BBp r vartheta psiP psiPP : Real) :
    extrinsicCurvature A B AAp BBp r vartheta psiP psiPP 3 3 =
      (Real.sin vartheta ^ 2) *
        extrinsicCurvature A B AAp BBp r vartheta psiP psiPP 2 2 := by
  rw [extrinsicCurvature_phiphi, extrinsicCurvature_thetatheta]
  ring

end
