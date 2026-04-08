import Mathlib.Tactic

import StaticSanityCheck.Perturbative.BarnesRivers

namespace StaticSanityCheck.Perturbative

set_option autoImplicit false
noncomputable section

/--
Coefficient package for the closed-form inverse operator in paper equation
`eq:BR_inv`.
-/
def inverseData (data : IsotropicOperatorData) : IsotropicOperatorData :=
  { c2 := 1 / data.c2
    c1 := 1 / data.c1
    cs := data.cw / scalarBlockDet data
    cw := data.cs / scalarBlockDet data
    cm := -data.cm / scalarBlockDet data }

/-- The closed-form inverse operator from paper equation `eq:BR_inv`. -/
def inverseOperator (data : IsotropicOperatorData) : BarnesRiversOperator :=
  toOperator (inverseData data)

/-- Exact coefficient form of `inverseData`. -/
theorem inverseData_eq_BR_inv_coeffs (data : IsotropicOperatorData) :
    inverseData data =
      { c2 := 1 / data.c2
        c1 := 1 / data.c1
        cs := data.cw / scalarBlockDet data
        cw := data.cs / scalarBlockDet data
        cm := -data.cm / scalarBlockDet data } := by
  rfl

/-- Exact coefficient form of the inverse operator. -/
theorem inverseOperator_eq_coeff_form (data : IsotropicOperatorData) :
    inverseOperator data =
      { c2 := 1 / data.c2
        c1 := 1 / data.c1
        cs := data.cw / scalarBlockDet data
        cw := data.cs / scalarBlockDet data
        csw := -data.cm / scalarBlockDet data
        cws := -data.cm / scalarBlockDet data } := by
  simpa [inverseOperator, inverseData] using
    (toOperator_eq_coeff_form (data := inverseData data))

/--
Exact abstract closed-form inverse matching paper equation `eq:BR_inv`.
-/
theorem inverseOperator_eq_BR_inv (data : IsotropicOperatorData) :
    inverseOperator data =
      (1 / data.c2) • spin2Projector +
        (1 / data.c1) • spin1Projector +
        (data.cw / scalarBlockDet data) • scalarSProjector +
        (data.cs / scalarBlockDet data) • scalarWProjector +
        ((-data.cm) / scalarBlockDet data) • scalarMixingProjector := by
  rfl

/--
The inverse scalar block is the adjugate-over-determinant package of the
run-1 symmetric scalar kernel.
-/
theorem scalarBlock_inverseData_eq_adjugate_over_det (data : IsotropicOperatorData) :
    scalarBlock (inverseData data) =
      { xx := data.cw / scalarBlockDet data
        xy := -data.cm / scalarBlockDet data
        yy := data.cs / scalarBlockDet data } := by
  rfl

/--
Left inverse theorem for the isotropic Barnes-Rivers operator under the paper's
non-degeneracy assumptions `c2 != 0`, `c1 != 0`, `det S != 0`.
-/
theorem toOperator_mul_inverseOperator_eq_identity
    (data : IsotropicOperatorData)
    (hc2 : data.c2 ≠ 0) (hc1 : data.c1 ≠ 0) (hdet : scalarBlockDet data ≠ 0) :
    toOperator data * inverseOperator data = identityOperator := by
  have hdet' : data.cs * data.cw - data.cm ^ 2 ≠ 0 := by
    simpa [scalarBlockDet] using hdet
  have hdet'' : -data.cm ^ 2 + data.cs * data.cw ≠ 0 := by
    simpa [scalarBlockDet, sub_eq_add_neg, add_comm, add_left_comm, add_assoc] using hdet
  rw [toOperator_eq_coeff_form, inverseOperator_eq_coeff_form, identityOperator_eq_coeff_form]
  ext
  · simpa using mul_inv_cancel₀ hc2
  · simpa using mul_inv_cancel₀ hc1
  · simp [scalarBlockDet]
    convert (mul_inv_cancel₀ hdet') using 1
    ring
  · simp [scalarBlockDet]
    convert (mul_inv_cancel₀ hdet'') using 1
    ring
  · simp [scalarBlockDet]
    ring
  · simp [scalarBlockDet]
    ring

/--
Right inverse theorem for the isotropic Barnes-Rivers operator under the same
non-degeneracy assumptions.
-/
theorem inverseOperator_mul_toOperator_eq_identity
    (data : IsotropicOperatorData)
    (hc2 : data.c2 ≠ 0) (hc1 : data.c1 ≠ 0) (hdet : scalarBlockDet data ≠ 0) :
    inverseOperator data * toOperator data = identityOperator := by
  have hdet' : data.cs * data.cw - data.cm ^ 2 ≠ 0 := by
    simpa [scalarBlockDet] using hdet
  have hdet'' : -data.cm ^ 2 + data.cs * data.cw ≠ 0 := by
    simpa [scalarBlockDet, sub_eq_add_neg, add_comm, add_left_comm, add_assoc] using hdet
  rw [toOperator_eq_coeff_form, inverseOperator_eq_coeff_form, identityOperator_eq_coeff_form]
  ext
  · simpa using inv_mul_cancel₀ hc2
  · simpa using inv_mul_cancel₀ hc1
  · simp [scalarBlockDet]
    have hdet''' : data.cw * data.cs - data.cm ^ 2 ≠ 0 := by
      simpa [scalarBlockDet, mul_comm, sub_eq_add_neg, add_comm, add_left_comm, add_assoc] using hdet
    convert (mul_inv_cancel₀ hdet''') using 1
    ring
  · simp [scalarBlockDet]
    convert (mul_inv_cancel₀ hdet'') using 1
    ring
  · simp [scalarBlockDet]
    ring
  · simp [scalarBlockDet]
    ring

end

end StaticSanityCheck.Perturbative
