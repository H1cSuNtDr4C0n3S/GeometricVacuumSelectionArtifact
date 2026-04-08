import Mathlib.Algebra.BigOperators.Fin
import Mathlib.Data.Real.Basic
import Mathlib.Tactic

import StaticSanityCheck.K2General
import StaticSanityCheck.Geometry.LeafBasis

namespace StaticSanityCheck.Geometry

open scoped BigOperators

set_option autoImplicit false
noncomputable section

/-- The recurring `t-r` numerator in the radial extrinsic-curvature sector. -/
def radialSectorNumerator (A B AAp BBp psiP psiPP : Real) : Real :=
  2 * A * B * psiPP - A * BBp * psiP + AAp * B * psiP

private theorem coeff_mul_invSqrt_eq_div_sqrtCube
    (c x : Real) (hx : 0 < x) :
    c * (Real.sqrt x)⁻¹ = c * x / (Real.sqrt x ^ 3) := by
  have hsqrt : Real.sqrt x ≠ 0 := Real.sqrt_ne_zero'.mpr hx
  field_simp [hsqrt]
  rw [Real.sq_sqrt (le_of_lt hx)]

private theorem sq_div_mul_sqrt_eq_div
    (c d x : Real) (hd : d ≠ 0) (hx : 0 < x) :
    (c / (d * Real.sqrt x)) ^ 2 = c ^ 2 / (d ^ 2 * x) := by
  have hsqrt : Real.sqrt x ≠ 0 := Real.sqrt_ne_zero'.mpr hx
  field_simp [hd, hsqrt]
  rw [Real.sq_sqrt (le_of_lt hx)]

private theorem sq_binom_den
    (A B psiP : Real) :
    -(A * psiP ^ 2 * B * 2) + A ^ 2 * psiP ^ 4 + B ^ 2 = (A * psiP ^ 2 - B) ^ 2 := by
  ring

private theorem cube_binom_den
    (A B psiP : Real) :
    A * psiP ^ 2 * B ^ 2 * 3 - A ^ 2 * psiP ^ 4 * B * 3 + (A ^ 3 * psiP ^ 6 - B ^ 3) =
      (A * psiP ^ 2 - B) ^ 3 := by
  ring

theorem covariantDerivativeUnitNormal_tt
    (A B AAp BBp r vartheta psiP psiPP : Real) :
    covariantDerivativeUnitNormal A B AAp BBp r vartheta psiP psiPP 0 0 =
      -(AAp * psiP) / (2 * B * Real.sqrt (XGeom A B r vartheta psiP)) := by
  unfold covariantDerivativeUnitNormal unitNormalCovPartial
  simp [Fin.sum_univ_four, christoffel_t_tt, christoffel_r_tt, unitNormalCov]
  ring

theorem covariantDerivativeUnitNormal_tr
    (A B AAp BBp r vartheta psiP psiPP : Real) :
    covariantDerivativeUnitNormal A B AAp BBp r vartheta psiP psiPP 0 1 =
      -(AAp) / (2 * A * Real.sqrt (XGeom A B r vartheta psiP)) := by
  unfold covariantDerivativeUnitNormal unitNormalCovPartial
  simp [Fin.sum_univ_four, christoffel_t_tr, christoffel_r_tr, unitNormalCov]
  ring

theorem covariantDerivativeUnitNormal_rt
    (A B AAp BBp r vartheta psiP psiPP : Real)
    (hA : A ≠ 0) (hB : B ≠ 0)
    (hX : 0 < XGeom A B r vartheta psiP) :
    covariantDerivativeUnitNormal A B AAp BBp r vartheta psiP psiPP 1 0 =
      psiP * radialSectorNumerator A B AAp BBp psiP psiPP /
        (2 * A * B ^ 2 * Real.sqrt (XGeom A B r vartheta psiP) ^ 3) := by
  have hsqrt : Real.sqrt (XGeom A B r vartheta psiP) ≠ 0 := Real.sqrt_ne_zero'.mpr hX
  have hcoeff :
      (2⁻¹ * A⁻¹ * AAp) * (Real.sqrt (XGeom A B r vartheta psiP))⁻¹ =
        (2⁻¹ * A⁻¹ * AAp) * XGeom A B r vartheta psiP /
          (Real.sqrt (XGeom A B r vartheta psiP) ^ 3) :=
    coeff_mul_invSqrt_eq_div_sqrtCube _ _ hX
  unfold covariantDerivativeUnitNormal unitNormalCovPartial radialSectorNumerator XRadialDeriv
  simp [Fin.sum_univ_four, christoffel_t_rt, christoffel_r_rt, unitNormalCov]
  rw [hcoeff]
  rw [XGeom_eq_closedForm]
  field_simp [hA, hB, hsqrt]
  ring_nf

theorem covariantDerivativeUnitNormal_rr
    (A B AAp BBp r vartheta psiP psiPP : Real)
    (hA : A ≠ 0) (hB : B ≠ 0)
    (hX : 0 < XGeom A B r vartheta psiP) :
    covariantDerivativeUnitNormal A B AAp BBp r vartheta psiP psiPP 1 1 =
      radialSectorNumerator A B AAp BBp psiP psiPP /
        (2 * A ^ 2 * B * Real.sqrt (XGeom A B r vartheta psiP) ^ 3) := by
  have hsqrt : Real.sqrt (XGeom A B r vartheta psiP) ≠ 0 := Real.sqrt_ne_zero'.mpr hX
  have hcoeff1 :
      psiPP * (Real.sqrt (XGeom A B r vartheta psiP))⁻¹ =
        psiPP * XGeom A B r vartheta psiP /
          (Real.sqrt (XGeom A B r vartheta psiP) ^ 3) :=
    coeff_mul_invSqrt_eq_div_sqrtCube _ _ hX
  have hcoeff2 :
      (2⁻¹ * B⁻¹ * BBp * psiP) * (Real.sqrt (XGeom A B r vartheta psiP))⁻¹ =
        (2⁻¹ * B⁻¹ * BBp * psiP) * XGeom A B r vartheta psiP /
          (Real.sqrt (XGeom A B r vartheta psiP) ^ 3) :=
    coeff_mul_invSqrt_eq_div_sqrtCube _ _ hX
  unfold covariantDerivativeUnitNormal unitNormalCovPartial radialSectorNumerator XRadialDeriv
  simp [Fin.sum_univ_four, christoffel_t_rr, christoffel_r_rr, unitNormalCov]
  rw [show psiPP / Real.sqrt (XGeom A B r vartheta psiP) =
      psiPP * (Real.sqrt (XGeom A B r vartheta psiP))⁻¹ by ring]
  rw [hcoeff1]
  rw [show 2⁻¹ * B⁻¹ * BBp * (psiP / Real.sqrt (XGeom A B r vartheta psiP)) =
      (2⁻¹ * B⁻¹ * BBp * psiP) * (Real.sqrt (XGeom A B r vartheta psiP))⁻¹ by ring]
  rw [hcoeff2]
  rw [XGeom_eq_closedForm]
  field_simp [hA, hB, hsqrt]
  ring_nf

theorem leafRadialExtrinsic_closedForm
    (A B AAp BBp r vartheta psiP psiPP : Real)
    (hA : A ≠ 0) (hB : B ≠ 0)
    (hX : 0 < XGeom A B r vartheta psiP) :
    leafRadialExtrinsic A B AAp BBp r vartheta psiP psiPP =
      (-A * AAp * psiP ^ 3 / 2 + A * B * psiPP - A * BBp * psiP / 2 + AAp * B * psiP) /
        (A * B * Real.sqrt (XGeom A B r vartheta psiP)) := by
  have hsqrt : Real.sqrt (XGeom A B r vartheta psiP) ≠ 0 := Real.sqrt_ne_zero'.mpr hX
  have hcoeff1 :
      (psiP ^ 2 * (-(AAp * psiP) / (2 * B))) * (Real.sqrt (XGeom A B r vartheta psiP))⁻¹ =
        (psiP ^ 2 * (-(AAp * psiP) / (2 * B))) * XGeom A B r vartheta psiP /
          (Real.sqrt (XGeom A B r vartheta psiP) ^ 3) :=
    coeff_mul_invSqrt_eq_div_sqrtCube _ _ hX
  have hcoeff2 :
      (-(psiP * (-(AAp) / (2 * A)))) * (Real.sqrt (XGeom A B r vartheta psiP))⁻¹ =
        (-(psiP * (-(AAp) / (2 * A)))) * XGeom A B r vartheta psiP /
          (Real.sqrt (XGeom A B r vartheta psiP) ^ 3) :=
    coeff_mul_invSqrt_eq_div_sqrtCube _ _ hX
  have hcoeffR :
      (((-A * AAp * psiP ^ 3 / 2 + A * B * psiPP - A * BBp * psiP / 2 + AAp * B * psiP) / (A * B)) *
          (Real.sqrt (XGeom A B r vartheta psiP))⁻¹) =
        ((-A * AAp * psiP ^ 3 / 2 + A * B * psiPP - A * BBp * psiP / 2 + AAp * B * psiP) / (A * B)) *
          XGeom A B r vartheta psiP / (Real.sqrt (XGeom A B r vartheta psiP) ^ 3) :=
    coeff_mul_invSqrt_eq_div_sqrtCube _ _ hX
  unfold leafRadialExtrinsic leafRadialTangent
  simp [Fin.sum_univ_four, covariantDerivativeUnitNormal_tt, covariantDerivativeUnitNormal_tr,
    covariantDerivativeUnitNormal_rt _ _ _ _ _ _ _ _ hA hB hX,
    covariantDerivativeUnitNormal_rr _ _ _ _ _ _ _ _ hA hB hX, radialSectorNumerator]
  rw [show psiP * psiP * (-(AAp * psiP) / (2 * B * Real.sqrt (XGeom A B r vartheta psiP))) =
      (psiP ^ 2 * (-(AAp * psiP) / (2 * B))) * (Real.sqrt (XGeom A B r vartheta psiP))⁻¹ by ring]
  rw [hcoeff1]
  rw [show -(psiP * (-(AAp) / (2 * A * Real.sqrt (XGeom A B r vartheta psiP)))) =
      (-(psiP * (-(AAp) / (2 * A)))) * (Real.sqrt (XGeom A B r vartheta psiP))⁻¹ by ring]
  rw [hcoeff2]
  rw [show
      ((-(A * AAp * psiP ^ 3) / 2 + A * B * psiPP - A * BBp * psiP / 2 + AAp * B * psiP) /
        (A * B * Real.sqrt (XGeom A B r vartheta psiP))) =
      (((-A * AAp * psiP ^ 3 / 2 + A * B * psiPP - A * BBp * psiP / 2 + AAp * B * psiP) / (A * B)) *
        (Real.sqrt (XGeom A B r vartheta psiP))⁻¹) by
      ring]
  rw [hcoeffR]
  rw [XGeom_eq_closedForm]
  field_simp [hA, hB, hsqrt]
  ring_nf

theorem leafThetaExtrinsic_eq_geometry
    (A B AAp BBp r vartheta psiP psiPP : Real) :
    leafThetaExtrinsic A B AAp BBp r vartheta psiP psiPP =
      extrinsicCurvature A B AAp BBp r vartheta psiP psiPP 2 2 := by
  unfold leafThetaExtrinsic extrinsicCurvature
  simp [Fin.sum_univ_four, leafThetaTangent, projectorMixed_on_theta]

theorem leafPhiExtrinsic_eq_geometry
    (A B AAp BBp r vartheta psiP psiPP : Real) :
    leafPhiExtrinsic A B AAp BBp r vartheta psiP psiPP =
      extrinsicCurvature A B AAp BBp r vartheta psiP psiPP 3 3 := by
  unfold leafPhiExtrinsic extrinsicCurvature
  simp [Fin.sum_univ_four, leafPhiTangent, projectorMixed_on_phi]

theorem leafThetaExtrinsic_closedForm
    (A B AAp BBp r vartheta psiP psiPP : Real) :
    leafThetaExtrinsic A B AAp BBp r vartheta psiP psiPP =
      (1 / B : Real) * r * (psiP / Real.sqrt (XGeom A B r vartheta psiP)) := by
  rw [leafThetaExtrinsic_eq_geometry, extrinsicCurvature_thetatheta]

theorem leafPhiExtrinsic_closedForm
    (A B AAp BBp r vartheta psiP psiPP : Real) :
    leafPhiExtrinsic A B AAp BBp r vartheta psiP psiPP =
      (1 / B : Real) * r * (Real.sin vartheta ^ 2) *
        (psiP / Real.sqrt (XGeom A B r vartheta psiP)) := by
  rw [leafPhiExtrinsic_eq_geometry, extrinsicCurvature_phiphi]

/-- Geometric `K^2` computed from the extrinsic-curvature components in the
adapted leaf basis. -/
def leafK2Geom (A B AAp BBp r vartheta psiP psiPP : Real) : Real :=
  (leafRadialExtrinsic A B AAp BBp r vartheta psiP psiPP) ^ 2 /
      ((A * psiP ^ 2 - B) ^ 2) +
    (leafThetaExtrinsic A B AAp BBp r vartheta psiP psiPP) ^ 2 / (r ^ 4) +
    (leafPhiExtrinsic A B AAp BBp r vartheta psiP psiPP) ^ 2 /
      (r ^ 4 * Real.sin vartheta ^ 4)

/-- Compact numerator for the leaf-basis contraction of `K^2`. -/
def leafNumK2 (A B AAp BBp r psiP psiPP : Real) : Real :=
  -( 8 * A ^ 4 * psiP ^ 6
    - 16 * A ^ 3 * B * psiP ^ 4
    + A ^ 2 * AAp ^ 2 * psiP ^ 6 * r ^ 2
    - 4 * A ^ 2 * AAp * B * psiP ^ 3 * psiPP * r ^ 2
    + 2 * A ^ 2 * AAp * BBp * psiP ^ 4 * r ^ 2
    + 8 * A ^ 2 * B ^ 2 * psiP ^ 2
    + 4 * A ^ 2 * B ^ 2 * psiPP ^ 2 * r ^ 2
    - 4 * A ^ 2 * B * BBp * psiP * psiPP * r ^ 2
    + A ^ 2 * BBp ^ 2 * psiP ^ 2 * r ^ 2
    - 4 * A * AAp ^ 2 * B * psiP ^ 4 * r ^ 2
    + 8 * A * AAp * B ^ 2 * psiP * psiPP * r ^ 2
    - 4 * A * AAp * B * BBp * psiP ^ 2 * r ^ 2
    + 4 * AAp ^ 2 * B ^ 2 * psiP ^ 2 * r ^ 2 )

theorem leafK2Geom_eq_leafClosedForm
    (A B AAp BBp r vartheta psiP psiPP : Real)
    (hA : A ≠ 0) (hB : B ≠ 0) (hr : r ≠ 0) (hsin : Real.sin vartheta ≠ 0)
    (hX : 0 < XGeom A B r vartheta psiP) :
    leafK2Geom A B AAp BBp r vartheta psiP psiPP =
      leafNumK2 A B AAp BBp r psiP psiPP /
        (4 * A * B * r ^ 2 * (A * psiP ^ 2 - B) ^ 3) := by
  let N : Real :=
    -A * AAp * psiP ^ 3 / 2 + A * B * psiPP - A * BBp * psiP / 2 + AAp * B * psiP
  have hAB : A * B ≠ 0 := mul_ne_zero hA hB
  have hsqrt : Real.sqrt (XGeom A B r vartheta psiP) ≠ 0 := Real.sqrt_ne_zero'.mpr hX
  have hDelta_ne : A * psiP ^ 2 - B ≠ 0 := by
    intro hDelta
    have hzero : XGeom A B r vartheta psiP = 0 := by
      rw [XGeom_eq_closedForm]
      have hnum : B - A * psiP ^ 2 = 0 := by
        linarith
      rw [show 1 / A - psiP ^ 2 / B = (B - A * psiP ^ 2) / (A * B) by
        field_simp [hA, hB]]
      simp [hnum]
    exact (ne_of_gt hX) hzero
  have hrad :
      (N / (A * B * Real.sqrt (XGeom A B r vartheta psiP))) ^ 2 /
        (A * psiP ^ 2 - B) ^ 2 =
      N ^ 2 / ((A * B) ^ 2 * XGeom A B r vartheta psiP * (A * psiP ^ 2 - B) ^ 2) := by
    rw [sq_div_mul_sqrt_eq_div N (A * B) (XGeom A B r vartheta psiP) hAB hX]
    field_simp [hAB, hsqrt]
  have htheta :
      ((1 / B : Real) * r * (psiP / Real.sqrt (XGeom A B r vartheta psiP))) ^ 2 / r ^ 4 =
      psiP ^ 2 / (B ^ 2 * XGeom A B r vartheta psiP * r ^ 2) := by
    have hrepr :
        (1 / B : Real) * r * (psiP / Real.sqrt (XGeom A B r vartheta psiP)) =
          (r * psiP) / (B * Real.sqrt (XGeom A B r vartheta psiP)) := by
      field_simp [hB, hsqrt]
    rw [hrepr, sq_div_mul_sqrt_eq_div (r * psiP) B (XGeom A B r vartheta psiP) hB hX]
    field_simp [hB, hr, hsqrt]
  have hphi :
      ((1 / B : Real) * r * (Real.sin vartheta ^ 2) *
          (psiP / Real.sqrt (XGeom A B r vartheta psiP))) ^ 2 /
        (r ^ 4 * Real.sin vartheta ^ 4) =
      psiP ^ 2 / (B ^ 2 * XGeom A B r vartheta psiP * r ^ 2) := by
    have hrepr :
        (1 / B : Real) * r * (Real.sin vartheta ^ 2) *
            (psiP / Real.sqrt (XGeom A B r vartheta psiP)) =
          (r * (Real.sin vartheta ^ 2) * psiP) /
            (B * Real.sqrt (XGeom A B r vartheta psiP)) := by
      field_simp [hB, hsqrt]
    rw [hrepr, sq_div_mul_sqrt_eq_div (r * (Real.sin vartheta ^ 2) * psiP) B
      (XGeom A B r vartheta psiP) hB hX]
    field_simp [hB, hr, hsin, hsqrt]
  unfold leafK2Geom leafNumK2
  rw [leafRadialExtrinsic_closedForm _ _ _ _ _ _ _ _ hA hB hX,
    leafThetaExtrinsic_closedForm, leafPhiExtrinsic_closedForm]
  rw [hrad, htheta, hphi]
  rw [XGeom_eq_closedForm]
  field_simp [hA, hB, hr]
  have hDelta : B - A * psiP ^ 2 = -(A * psiP ^ 2 - B) := by
    ring
  rw [hDelta]
  subst N
  field_simp [hDelta_ne]
  ring_nf

theorem leafClosedForm_eq_K2_general
    (A B AAp BBp r psiP psiPP : Real) :
    leafNumK2 A B AAp BBp r psiP psiPP /
      (4 * A * B * r ^ 2 * (A * psiP ^ 2 - B) ^ 3) =
      StaticSanityCheck.K2_general r A B AAp BBp psiP psiPP := by
  unfold leafNumK2 StaticSanityCheck.K2_general StaticSanityCheck.NumK2 StaticSanityCheck.DenK2
  ring_nf

theorem leafK2Geom_eq_K2_general
    (A B AAp BBp r vartheta psiP psiPP : Real)
    (hA : A ≠ 0) (hB : B ≠ 0) (hr : r ≠ 0) (hsin : Real.sin vartheta ≠ 0)
    (hX : 0 < XGeom A B r vartheta psiP) :
    leafK2Geom A B AAp BBp r vartheta psiP psiPP =
      StaticSanityCheck.K2_general r A B AAp BBp psiP psiPP := by
  rw [leafK2Geom_eq_leafClosedForm _ _ _ _ _ _ _ _ hA hB hr hsin hX]
  exact leafClosedForm_eq_K2_general A B AAp BBp r psiP psiPP

theorem K2_general_eq_from_geometry
    (A B AAp BBp r vartheta psiP psiPP : Real)
    (hA : A ≠ 0) (hB : B ≠ 0) (hr : r ≠ 0) (hsin : Real.sin vartheta ≠ 0)
    (hX : 0 < XGeom A B r vartheta psiP) :
    leafK2Geom A B AAp BBp r vartheta psiP psiPP =
      StaticSanityCheck.K2_general r A B AAp BBp psiP psiPP :=
  leafK2Geom_eq_K2_general A B AAp BBp r vartheta psiP psiPP hA hB hr hsin hX

end
