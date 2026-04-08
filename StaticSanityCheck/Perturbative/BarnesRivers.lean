import Mathlib.Tactic

import StaticSanityCheck.Perturbative.QuadraticKernel

namespace StaticSanityCheck.Perturbative

set_option autoImplicit false
noncomputable section

/--
Abstract Barnes-Rivers operator coefficients for the isotropic projector basis.

The scalar block is represented as the `2 x 2` matrix
`[[cs, csw], [cws, cw]]`, while the spin-2 and spin-1 sectors stay diagonal.
-/
structure BarnesRiversOperator where
  c2 : Real
  c1 : Real
  cs : Real
  cw : Real
  csw : Real
  cws : Real

/-- Extensionality for Barnes-Rivers operators. -/
@[ext] theorem BarnesRiversOperator.ext
    {A B : BarnesRiversOperator}
    (hc2 : A.c2 = B.c2) (hc1 : A.c1 = B.c1) (hcs : A.cs = B.cs)
    (hcw : A.cw = B.cw) (hcsw : A.csw = B.csw) (hcws : A.cws = B.cws) :
    A = B := by
  cases A
  cases B
  cases hc2
  cases hc1
  cases hcs
  cases hcw
  cases hcsw
  cases hcws
  rfl

instance : Zero BarnesRiversOperator where
  zero :=
    { c2 := 0
      c1 := 0
      cs := 0
      cw := 0
      csw := 0
      cws := 0 }

instance : Add BarnesRiversOperator where
  add A B :=
    { c2 := A.c2 + B.c2
      c1 := A.c1 + B.c1
      cs := A.cs + B.cs
      cw := A.cw + B.cw
      csw := A.csw + B.csw
      cws := A.cws + B.cws }

instance : SMul Real BarnesRiversOperator where
  smul s A :=
    { c2 := s * A.c2
      c1 := s * A.c1
      cs := s * A.cs
      cw := s * A.cw
      csw := s * A.csw
      cws := s * A.cws }

/--
Multiplication in the abstract Barnes-Rivers basis.

This packages the projector algebra as blockwise multiplication:
- spin-2 and spin-1 are orthogonal idempotent blocks;
- the scalar sector multiplies as the `2 x 2` matrix
  `[[cs, csw], [cws, cw]]`.
-/
instance : Mul BarnesRiversOperator where
  mul A B :=
    { c2 := A.c2 * B.c2
      c1 := A.c1 * B.c1
      cs := A.cs * B.cs + A.csw * B.cws
      cw := A.cws * B.csw + A.cw * B.cw
      csw := A.cs * B.csw + A.csw * B.cw
      cws := A.cws * B.cs + A.cw * B.cws }

@[simp] theorem zero_c2 : (0 : BarnesRiversOperator).c2 = 0 := rfl
@[simp] theorem zero_c1 : (0 : BarnesRiversOperator).c1 = 0 := rfl
@[simp] theorem zero_cs : (0 : BarnesRiversOperator).cs = 0 := rfl
@[simp] theorem zero_cw : (0 : BarnesRiversOperator).cw = 0 := rfl
@[simp] theorem zero_csw : (0 : BarnesRiversOperator).csw = 0 := rfl
@[simp] theorem zero_cws : (0 : BarnesRiversOperator).cws = 0 := rfl

@[simp] theorem add_c2 (A B : BarnesRiversOperator) : (A + B).c2 = A.c2 + B.c2 := rfl
@[simp] theorem add_c1 (A B : BarnesRiversOperator) : (A + B).c1 = A.c1 + B.c1 := rfl
@[simp] theorem add_cs (A B : BarnesRiversOperator) : (A + B).cs = A.cs + B.cs := rfl
@[simp] theorem add_cw (A B : BarnesRiversOperator) : (A + B).cw = A.cw + B.cw := rfl
@[simp] theorem add_csw (A B : BarnesRiversOperator) : (A + B).csw = A.csw + B.csw := rfl
@[simp] theorem add_cws (A B : BarnesRiversOperator) : (A + B).cws = A.cws + B.cws := rfl

@[simp] theorem smul_c2 (s : Real) (A : BarnesRiversOperator) : (s • A).c2 = s * A.c2 := rfl
@[simp] theorem smul_c1 (s : Real) (A : BarnesRiversOperator) : (s • A).c1 = s * A.c1 := rfl
@[simp] theorem smul_cs (s : Real) (A : BarnesRiversOperator) : (s • A).cs = s * A.cs := rfl
@[simp] theorem smul_cw (s : Real) (A : BarnesRiversOperator) : (s • A).cw = s * A.cw := rfl
@[simp] theorem smul_csw (s : Real) (A : BarnesRiversOperator) : (s • A).csw = s * A.csw := rfl
@[simp] theorem smul_cws (s : Real) (A : BarnesRiversOperator) : (s • A).cws = s * A.cws := rfl

@[simp] theorem mul_c2 (A B : BarnesRiversOperator) : (A * B).c2 = A.c2 * B.c2 := rfl
@[simp] theorem mul_c1 (A B : BarnesRiversOperator) : (A * B).c1 = A.c1 * B.c1 := rfl
@[simp] theorem mul_cs (A B : BarnesRiversOperator) : (A * B).cs = A.cs * B.cs + A.csw * B.cws := rfl
@[simp] theorem mul_cw (A B : BarnesRiversOperator) : (A * B).cw = A.cws * B.csw + A.cw * B.cw := rfl
@[simp] theorem mul_csw (A B : BarnesRiversOperator) : (A * B).csw = A.cs * B.csw + A.csw * B.cw := rfl
@[simp] theorem mul_cws (A B : BarnesRiversOperator) : (A * B).cws = A.cws * B.cs + A.cw * B.cws := rfl

/-- The spin-2 projector `P^(2)`. -/
def spin2Projector : BarnesRiversOperator :=
  { c2 := 1
    c1 := 0
    cs := 0
    cw := 0
    csw := 0
    cws := 0 }

/-- The spin-1 projector `P^(1)`. -/
def spin1Projector : BarnesRiversOperator :=
  { c2 := 0
    c1 := 1
    cs := 0
    cw := 0
    csw := 0
    cws := 0 }

/-- The scalar projector `P^(0s)`. -/
def scalarSProjector : BarnesRiversOperator :=
  { c2 := 0
    c1 := 0
    cs := 1
    cw := 0
    csw := 0
    cws := 0 }

/-- The scalar projector `P^(0w)`. -/
def scalarWProjector : BarnesRiversOperator :=
  { c2 := 0
    c1 := 0
    cs := 0
    cw := 1
    csw := 0
    cws := 0 }

/-- The scalar mixing projector `P^(0sw)`. -/
def scalarSWProjector : BarnesRiversOperator :=
  { c2 := 0
    c1 := 0
    cs := 0
    cw := 0
    csw := 1
    cws := 0 }

/-- The scalar mixing projector `P^(0ws)`. -/
def scalarWSProjector : BarnesRiversOperator :=
  { c2 := 0
    c1 := 0
    cs := 0
    cw := 0
    csw := 0
    cws := 1 }

/-- The symmetric scalar mixing piece `P^(0sw) + P^(0ws)`. -/
def scalarMixingProjector : BarnesRiversOperator :=
  scalarSWProjector + scalarWSProjector

/-- The pure scalar block with arbitrary `2 x 2` coefficients. -/
def scalarBlockOperator (cs cw csw cws : Real) : BarnesRiversOperator :=
  { c2 := 0
    c1 := 0
    cs := cs
    cw := cw
    csw := csw
    cws := cws }

/-- The abstract identity operator `P^(2) + P^(1) + P^(0s) + P^(0w)`. -/
def identityOperator : BarnesRiversOperator :=
  spin2Projector + spin1Projector + scalarSProjector + scalarWProjector

/--
Symmetric isotropic operator data of the form used in paper equation
`eq:BR_decomp`.
-/
structure IsotropicOperatorData where
  c2 : Real
  c1 : Real
  cs : Real
  cw : Real
  cm : Real

/--
The scalar block of an isotropic operator, packaged using the run-1 symmetric
two-field kernel structure.
-/
def scalarBlock (data : IsotropicOperatorData) : SymmetricTwoFieldKernel :=
  { xx := data.cs
    xy := data.cm
    yy := data.cw }

/--
Build isotropic Barnes-Rivers data from a run-1 symmetric two-field scalar
block and independent spin-2 / spin-1 coefficients.
-/
def ofScalarBlock (c2 c1 : Real) (K : SymmetricTwoFieldKernel) : IsotropicOperatorData :=
  { c2 := c2
    c1 := c1
    cs := K.xx
    cw := K.yy
    cm := K.xy }

/--
The isotropic Barnes-Rivers operator corresponding to paper equation
`eq:BR_decomp`.
-/
def toOperator (data : IsotropicOperatorData) : BarnesRiversOperator :=
  data.c2 • spin2Projector +
    data.c1 • spin1Projector +
    data.cs • scalarSProjector +
    data.cw • scalarWProjector +
    data.cm • scalarMixingProjector

/-- The scalar-block determinant `det S = cs * cw - cm^2`. -/
def scalarBlockDet (data : IsotropicOperatorData) : Real :=
  data.cs * data.cw - data.cm ^ 2

/-- `P^(2)` is idempotent. -/
theorem spin2Projector_mul_spin2Projector :
    spin2Projector * spin2Projector = spin2Projector := by
  ext <;> norm_num [spin2Projector]

/-- `P^(1)` is idempotent. -/
theorem spin1Projector_mul_spin1Projector :
    spin1Projector * spin1Projector = spin1Projector := by
  ext <;> norm_num [spin1Projector]

/-- `P^(0s)` is idempotent. -/
theorem scalarSProjector_mul_scalarSProjector :
    scalarSProjector * scalarSProjector = scalarSProjector := by
  ext <;> norm_num [scalarSProjector]

/-- `P^(0w)` is idempotent. -/
theorem scalarWProjector_mul_scalarWProjector :
    scalarWProjector * scalarWProjector = scalarWProjector := by
  ext <;> norm_num [scalarWProjector]

/-- `P^(0s) P^(0sw) = P^(0sw)`. -/
theorem scalarSProjector_mul_scalarSWProjector :
    scalarSProjector * scalarSWProjector = scalarSWProjector := by
  ext <;> norm_num [scalarSProjector, scalarSWProjector]

/-- `P^(0ws) P^(0s) = P^(0ws)`. -/
theorem scalarWSProjector_mul_scalarSProjector :
    scalarWSProjector * scalarSProjector = scalarWSProjector := by
  ext <;> norm_num [scalarWSProjector, scalarSProjector]

/-- `P^(0sw) P^(0w) = P^(0sw)`. -/
theorem scalarSWProjector_mul_scalarWProjector :
    scalarSWProjector * scalarWProjector = scalarSWProjector := by
  ext <;> norm_num [scalarSWProjector, scalarWProjector]

/-- `P^(0w) P^(0ws) = P^(0ws)`. -/
theorem scalarWProjector_mul_scalarWSProjector :
    scalarWProjector * scalarWSProjector = scalarWSProjector := by
  ext <;> norm_num [scalarWProjector, scalarWSProjector]

/-- `P^(0sw) P^(0ws) = P^(0s)`. -/
theorem scalarSWProjector_mul_scalarWSProjector :
    scalarSWProjector * scalarWSProjector = scalarSProjector := by
  ext <;> norm_num [scalarSWProjector, scalarWSProjector, scalarSProjector]

/-- `P^(0ws) P^(0sw) = P^(0w)`. -/
theorem scalarWSProjector_mul_scalarSWProjector :
    scalarWSProjector * scalarSWProjector = scalarWProjector := by
  ext <;> norm_num [scalarWSProjector, scalarSWProjector, scalarWProjector]

/--
The spin-2 block is orthogonal to the whole scalar block, matching the paper
statement that tensor modes do not mix with the scalar sector in the isotropic
decomposition.
-/
theorem spin2Projector_mul_scalarBlockOperator_eq_zero
    (cs cw csw cws : Real) :
    spin2Projector * scalarBlockOperator cs cw csw cws = 0 := by
  ext <;> simp [spin2Projector, scalarBlockOperator]

/-- The scalar block is orthogonal to the spin-2 projector on the right. -/
theorem scalarBlockOperator_mul_spin2Projector_eq_zero
    (cs cw csw cws : Real) :
    scalarBlockOperator cs cw csw cws * spin2Projector = 0 := by
  ext <;> simp [spin2Projector, scalarBlockOperator]

/-- The spin-1 block is orthogonal to the whole scalar block. -/
theorem spin1Projector_mul_scalarBlockOperator_eq_zero
    (cs cw csw cws : Real) :
    spin1Projector * scalarBlockOperator cs cw csw cws = 0 := by
  ext <;> simp [spin1Projector, scalarBlockOperator]

/-- The scalar block is orthogonal to the spin-1 projector on the right. -/
theorem scalarBlockOperator_mul_spin1Projector_eq_zero
    (cs cw csw cws : Real) :
    scalarBlockOperator cs cw csw cws * spin1Projector = 0 := by
  ext <;> simp [spin1Projector, scalarBlockOperator]

/-- The Barnes-Rivers completeness relation in this abstract package. -/
theorem identityOperator_eq_projectorSum :
    identityOperator =
      spin2Projector + spin1Projector + scalarSProjector + scalarWProjector := by
  rfl

/-- The reverse projector-sum completeness identity. -/
theorem projectorSum_eq_identityOperator :
    spin2Projector + spin1Projector + scalarSProjector + scalarWProjector =
      identityOperator := by
  rfl

/-- Coefficient form of the abstract Barnes-Rivers identity operator. -/
theorem identityOperator_eq_coeff_form :
    identityOperator =
      { c2 := 1
        c1 := 1
        cs := 1
        cw := 1
        csw := 0
        cws := 0 } := by
  ext <;> norm_num [identityOperator, spin2Projector, spin1Projector,
    scalarSProjector, scalarWProjector]

/-- Exact coefficient form of the isotropic decomposition `eq:BR_decomp`. -/
theorem toOperator_eq_coeff_form (data : IsotropicOperatorData) :
    toOperator data =
      { c2 := data.c2
        c1 := data.c1
        cs := data.cs
        cw := data.cw
        csw := data.cm
        cws := data.cm } := by
  ext <;> simp [toOperator, scalarMixingProjector, spin2Projector, spin1Projector,
    scalarSProjector, scalarWProjector, scalarSWProjector, scalarWSProjector]

/-- Exact abstract decomposition theorem matching paper equation `eq:BR_decomp`. -/
theorem toOperator_eq_BR_decomp (data : IsotropicOperatorData) :
    toOperator data =
      data.c2 • spin2Projector +
        data.c1 • spin1Projector +
        data.cs • scalarSProjector +
        data.cw • scalarWProjector +
        data.cm • scalarMixingProjector := by
  rfl

/-- Exact scalar-block determinant formula matching paper equation `eq:BR_detS`. -/
theorem scalarBlockDet_eq_BR_detS (data : IsotropicOperatorData) :
    scalarBlockDet data = data.cs * data.cw - data.cm ^ 2 := by
  rfl

/-- The scalar-block determinant is exactly the determinant of `scalarBlock`. -/
theorem scalarBlockDet_eq_scalarBlock_entries (data : IsotropicOperatorData) :
    scalarBlockDet data =
      (scalarBlock data).xx * (scalarBlock data).yy - (scalarBlock data).xy ^ 2 := by
  rfl

/-- Repacking from a run-1 scalar block preserves that block exactly. -/
theorem scalarBlock_ofScalarBlock (c2 c1 : Real) (K : SymmetricTwoFieldKernel) :
    scalarBlock (ofScalarBlock c2 c1 K) = K := by
  cases K
  rfl

/-- Repacking from a run-1 scalar block gives the expected isotropic operator. -/
theorem toOperator_ofScalarBlock_eq_coeff_form
    (c2 c1 : Real) (K : SymmetricTwoFieldKernel) :
    toOperator (ofScalarBlock c2 c1 K) =
      { c2 := c2
        c1 := c1
        cs := K.xx
        cw := K.yy
        csw := K.xy
        cws := K.xy } := by
  ext <;> simp [toOperator, ofScalarBlock, scalarMixingProjector, spin2Projector,
    spin1Projector, scalarSProjector, scalarWProjector, scalarSWProjector, scalarWSProjector]

end

end StaticSanityCheck.Perturbative
