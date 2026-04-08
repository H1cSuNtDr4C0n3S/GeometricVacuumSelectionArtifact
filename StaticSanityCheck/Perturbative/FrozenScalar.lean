import Mathlib.Tactic

namespace StaticSanityCheck.Perturbative

set_option autoImplicit false
noncomputable section

/--
Abstract coefficient package for the frozen scalar elimination formulas from
notebook `02_Frozen_Scalar_Reduction`.
-/
structure FrozenScalarData where
  A : Real
  B : Real
  C : Real
  D : Real
  E : Real
  F : Real
  q2 : Real

/-- The auxiliary denominator `C + F q^2`. -/
def auxiliaryDenominator (data : FrozenScalarData) : Real :=
  data.C + data.F * data.q2

/-- The numerator of the auxiliary solution `pi`. -/
def auxiliaryNumerator (data : FrozenScalarData) (z zd : Real) : Real :=
  data.B * zd - data.E * data.q2 * z

/--
Exact algebraic auxiliary solution
`pi = (B zd - E q^2 z) / (C + F q^2)`.
-/
def auxiliarySolution (data : FrozenScalarData) (z zd : Real) : Real :=
  auxiliaryNumerator data z zd / auxiliaryDenominator data

/-- Reduced kinetic coefficient after eliminating the frozen auxiliary mode. -/
def reducedKinetic (data : FrozenScalarData) : Real :=
  data.A + data.B ^ 2 / auxiliaryDenominator data

/-- Reduced gradient coefficient after eliminating the frozen auxiliary mode. -/
def reducedGradient (data : FrozenScalarData) : Real :=
  data.D - data.E ^ 2 * data.q2 / auxiliaryDenominator data

/-- UV kinetic coefficient in the large-`q^2` reduction. -/
def uvReducedKinetic (data : FrozenScalarData) : Real :=
  data.A

/-- UV gradient coefficient in the large-`q^2` reduction. -/
def uvReducedGradient (data : FrozenScalarData) : Real :=
  data.D - data.E ^ 2 / data.F

/-- Reduced single-field kinetic / gradient package. -/
structure ReducedScalarPackage where
  kinetic : Real
  gradient : Real

/-- The exact reduced scalar package after eliminating the auxiliary mode. -/
def reducedPackage (data : FrozenScalarData) : ReducedScalarPackage :=
  { kinetic := reducedKinetic data
    gradient := reducedGradient data }

/-- The large-`q^2` reduced scalar package. -/
def uvReducedPackage (data : FrozenScalarData) : ReducedScalarPackage :=
  { kinetic := uvReducedKinetic data
    gradient := uvReducedGradient data }

/-- Exact formula for the auxiliary denominator. -/
theorem auxiliaryDenominator_eq (data : FrozenScalarData) :
    auxiliaryDenominator data = data.C + data.F * data.q2 := by
  rfl

/-- Exact numerator formula for the auxiliary solution. -/
theorem auxiliaryNumerator_eq (data : FrozenScalarData) (z zd : Real) :
    auxiliaryNumerator data z zd = data.B * zd - data.E * data.q2 * z := by
  rfl

/-- Exact auxiliary solution formula matching notebook `02`. -/
theorem auxiliarySolution_eq_piRule (data : FrozenScalarData) (z zd : Real) :
    auxiliarySolution data z zd =
      (data.B * zd - data.E * data.q2 * z) / (data.C + data.F * data.q2) := by
  rfl

/-- Exact reduced kinetic formula matching notebook `02`. -/
theorem reducedKinetic_eq_Keff (data : FrozenScalarData) :
    reducedKinetic data = data.A + data.B ^ 2 / (data.C + data.F * data.q2) := by
  rfl

/-- Exact reduced gradient formula matching notebook `02`. -/
theorem reducedGradient_eq_Geff (data : FrozenScalarData) :
    reducedGradient data =
      data.D - data.E ^ 2 * data.q2 / (data.C + data.F * data.q2) := by
  rfl

/-- Exact UV gradient formula matching notebook `02`. -/
theorem uvReducedGradient_eq_uvCriterion (data : FrozenScalarData) :
    uvReducedGradient data = data.D - data.E ^ 2 / data.F := by
  rfl

/-- Exact reduced-package projection to the kinetic coefficient. -/
theorem reducedPackage_kinetic_eq (data : FrozenScalarData) :
    (reducedPackage data).kinetic = reducedKinetic data := by
  rfl

/-- Exact reduced-package projection to the gradient coefficient. -/
theorem reducedPackage_gradient_eq (data : FrozenScalarData) :
    (reducedPackage data).gradient = reducedGradient data := by
  rfl

/-- Exact UV reduced-package projection to the kinetic coefficient. -/
theorem uvReducedPackage_kinetic_eq (data : FrozenScalarData) :
    (uvReducedPackage data).kinetic = uvReducedKinetic data := by
  rfl

/-- Exact UV reduced-package projection to the gradient coefficient. -/
theorem uvReducedPackage_gradient_eq (data : FrozenScalarData) :
    (uvReducedPackage data).gradient = uvReducedGradient data := by
  rfl

/--
When `C + F q^2 != 0`, the reduced kinetic coefficient is the exact Schur
complement ratio `(A (C + F q^2) + B^2) / (C + F q^2)`.
-/
theorem reducedKinetic_eq_schurRatio
    (data : FrozenScalarData) (hden : auxiliaryDenominator data ≠ 0) :
    reducedKinetic data =
      (data.A * auxiliaryDenominator data + data.B ^ 2) / auxiliaryDenominator data := by
  calc
    reducedKinetic data
      = data.A * auxiliaryDenominator data / auxiliaryDenominator data +
          data.B ^ 2 / auxiliaryDenominator data := by
          unfold reducedKinetic
          field_simp [hden]
    _ = (data.A * auxiliaryDenominator data + data.B ^ 2) / auxiliaryDenominator data := by
          field_simp [hden]

/--
When `C + F q^2 != 0`, the reduced gradient coefficient is the exact Schur
complement ratio `(D (C + F q^2) - E^2 q^2) / (C + F q^2)`.
-/
theorem reducedGradient_eq_schurRatio
    (data : FrozenScalarData) (hden : auxiliaryDenominator data ≠ 0) :
    reducedGradient data =
      (data.D * auxiliaryDenominator data - data.E ^ 2 * data.q2) /
        auxiliaryDenominator data := by
  calc
    reducedGradient data
      = data.D * auxiliaryDenominator data / auxiliaryDenominator data -
          data.E ^ 2 * data.q2 / auxiliaryDenominator data := by
          unfold reducedGradient
          field_simp [hden]
    _ = (data.D * auxiliaryDenominator data - data.E ^ 2 * data.q2) /
          auxiliaryDenominator data := by
          field_simp [hden]

/--
When `F != 0`, the UV reduced gradient coefficient is exactly
`(D F - E^2) / F`.
-/
theorem uvReducedGradient_eq_ratio
    (data : FrozenScalarData) (hF : data.F ≠ 0) :
    uvReducedGradient data = (data.D * data.F - data.E ^ 2) / data.F := by
  calc
    uvReducedGradient data
      = data.D * data.F / data.F - data.E ^ 2 / data.F := by
          unfold uvReducedGradient
          field_simp [hF]
    _ = (data.D * data.F - data.E ^ 2) / data.F := by
          field_simp [hF]

/--
Exact split of the auxiliary solution into its `zd` and `z` pieces whenever the
denominator is nonzero.
-/
theorem auxiliarySolution_eq_split
    (data : FrozenScalarData) (z zd : Real) (hden : auxiliaryDenominator data ≠ 0) :
    auxiliarySolution data z zd =
      data.B * zd / auxiliaryDenominator data -
        data.E * data.q2 * z / auxiliaryDenominator data := by
  unfold auxiliarySolution auxiliaryNumerator
  field_simp [hden]

/--
Positivity of the reduced kinetic coefficient with positive denominator is
equivalent to positivity of the Schur-complement numerator.
-/
theorem reducedKinetic_pos_iff
    (data : FrozenScalarData) (hden : 0 < auxiliaryDenominator data) :
    0 < reducedKinetic data <->
      0 < data.A * auxiliaryDenominator data + data.B ^ 2 := by
  have hden0 : auxiliaryDenominator data ≠ 0 := by linarith
  rw [reducedKinetic_eq_schurRatio (data := data) hden0]
  exact div_pos_iff_of_pos_right hden

/--
Positivity of the reduced gradient coefficient with positive denominator is
equivalent to positivity of the Schur-complement numerator.
-/
theorem reducedGradient_pos_iff
    (data : FrozenScalarData) (hden : 0 < auxiliaryDenominator data) :
    0 < reducedGradient data <->
      0 < data.D * auxiliaryDenominator data - data.E ^ 2 * data.q2 := by
  have hden0 : auxiliaryDenominator data ≠ 0 := by linarith
  rw [reducedGradient_eq_schurRatio (data := data) hden0]
  exact div_pos_iff_of_pos_right hden

/--
With `F > 0`, positivity of the UV reduced gradient coefficient is equivalent
to the exact UV criterion `D F - E^2 > 0`.
-/
theorem uvReducedGradient_pos_iff
    (data : FrozenScalarData) (hF : 0 < data.F) :
    0 < uvReducedGradient data <->
      0 < data.D * data.F - data.E ^ 2 := by
  have hF0 : data.F ≠ 0 := by linarith
  rw [uvReducedGradient_eq_ratio (data := data) hF0]
  exact div_pos_iff_of_pos_right hF

end

end StaticSanityCheck.Perturbative
