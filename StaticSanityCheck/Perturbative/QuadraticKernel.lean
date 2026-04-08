import Mathlib.Tactic

import StaticSanityCheck.Perturbative.SecondVariation

namespace StaticSanityCheck.Perturbative

open StaticSanityCheck.Variational

set_option autoImplicit false
noncomputable section

/-- Two real perturbative mode amplitudes used for the initial kernel package. -/
abbrev TwoMode := Real × Real

/-- First mode amplitude. -/
def modeX (u : TwoMode) : Real := u.1

/-- Second mode amplitude. -/
def modeY (u : TwoMode) : Real := u.2

/--
Linearized first-variation coefficients for the denominator and numerator
channels.
-/
structure TwoFieldLinearData where
  i0x : Real
  i0y : Real
  i1x : Real
  i1y : Real

/--
Quadratic second-variation coefficients for the denominator and numerator
channels, stored in symmetric-kernel form
`xx * x^2 + 2 * xy * x * y + yy * y^2`.
-/
structure TwoFieldQuadraticData where
  i0xx : Real
  i0xy : Real
  i0yy : Real
  i1xx : Real
  i1xy : Real
  i1yy : Real

/--
Initial abstract data needed to build the quadratic non-local kernel from the
branch formula for `q2`.
-/
structure QuadraticKernelInput where
  I0 : Real
  q : Real
  linear : TwoFieldLinearData
  quadratic : TwoFieldQuadraticData

/-- Symmetric two-field kernel `Kxx x^2 + 2 Kxy x y + Kyy y^2`. -/
structure SymmetricTwoFieldKernel where
  xx : Real
  xy : Real
  yy : Real

/-- Extensionality for symmetric two-field kernels. -/
@[ext] theorem SymmetricTwoFieldKernel.ext
    {K L : SymmetricTwoFieldKernel}
    (hxx : K.xx = L.xx) (hxy : K.xy = L.xy) (hyy : K.yy = L.yy) : K = L := by
  cases K
  cases L
  cases hxx
  cases hxy
  cases hyy
  rfl

/-- Evaluate a symmetric two-field kernel on the two mode amplitudes. -/
def evalKernel (K : SymmetricTwoFieldKernel) (u : TwoMode) : Real :=
  K.xx * modeX u ^ 2 + 2 * K.xy * modeX u * modeY u + K.yy * modeY u ^ 2

/-- Kernel addition. -/
def addKernel (K L : SymmetricTwoFieldKernel) : SymmetricTwoFieldKernel where
  xx := K.xx + L.xx
  xy := K.xy + L.xy
  yy := K.yy + L.yy

/-- Scalar multiplication of a kernel. -/
def scaleKernel (s : Real) (K : SymmetricTwoFieldKernel) : SymmetricTwoFieldKernel where
  xx := s * K.xx
  xy := s * K.xy
  yy := s * K.yy

/-- Add two perturbative mode vectors componentwise. -/
def addMode (u v : TwoMode) : TwoMode :=
  (modeX u + modeX v, modeY u + modeY v)

/-- Scale a perturbative mode vector by a real coefficient. -/
def scaleMode (s : Real) (u : TwoMode) : TwoMode :=
  (s * modeX u, s * modeY u)

/--
The symmetric bilinear kernel corresponding to `u v^T + v u^T` in the
two-field basis.
-/
def symBilinearKernel (u v : TwoMode) : SymmetricTwoFieldKernel where
  xx := 2 * modeX u * modeX v
  xy := modeX u * modeY v + modeY u * modeX v
  yy := 2 * modeY u * modeY v

/--
First-principles symbolic input for the intermediate `{a, b, A, B}` bridge from
notebook `10_First_Principles_abAB_Map`.
-/
structure FirstPrinciplesABInput where
  I0 : Real
  q : Real
  chi : Real
  mu : Real
  k0 : Real
  mMode : TwoMode
  cMode : TwoMode
  pMode : TwoMode
  M2Kernel : SymmetricTwoFieldKernel
  C2Kernel : SymmetricTwoFieldKernel
  K2Kernel : SymmetricTwoFieldKernel

/-- First-principles denominator linear mode `a = chi m + mu c`. -/
def aBridge (data : FirstPrinciplesABInput) : TwoMode :=
  addMode (scaleMode data.chi data.mMode) (scaleMode data.mu data.cMode)

/-- First-principles numerator linear mode `b = chi k0 m + mu k0 c + chi mu p`. -/
def bBridge (data : FirstPrinciplesABInput) : TwoMode :=
  addMode
    (addMode
      (scaleMode (data.chi * data.k0) data.mMode)
      (scaleMode (data.mu * data.k0) data.cMode))
    (scaleMode (data.chi * data.mu) data.pMode)

/--
First-principles denominator quadratic kernel
`A = chi M2 + mu C2 + m c^T + c m^T`.
-/
def ABridgeKernel (data : FirstPrinciplesABInput) : SymmetricTwoFieldKernel :=
  addKernel
    (addKernel
      (scaleKernel data.chi data.M2Kernel)
      (scaleKernel data.mu data.C2Kernel))
    (symBilinearKernel data.mMode data.cMode)

/--
First-principles numerator quadratic kernel
`B = chi k0 M2 + mu k0 C2 + chi mu K2 + k0 (m c^T + c m^T)
    + mu (c p^T + p c^T) + chi (m p^T + p m^T)`.
-/
def BBridgeKernel (data : FirstPrinciplesABInput) : SymmetricTwoFieldKernel :=
  addKernel
    (addKernel
      (addKernel
        (scaleKernel (data.chi * data.k0) data.M2Kernel)
        (scaleKernel (data.mu * data.k0) data.C2Kernel))
      (scaleKernel (data.chi * data.mu) data.K2Kernel))
    (addKernel
      (addKernel
        (scaleKernel data.k0 (symBilinearKernel data.mMode data.cMode))
        (scaleKernel data.mu (symBilinearKernel data.cMode data.pMode)))
      (scaleKernel data.chi (symBilinearKernel data.mMode data.pMode)))

/-- The run-1 linear data extracted from the first-principles `{a, b}` bridge. -/
def linearDataOfABBridge (data : FirstPrinciplesABInput) : TwoFieldLinearData :=
  { i0x := modeX (aBridge data)
    i0y := modeY (aBridge data)
    i1x := modeX (bBridge data)
    i1y := modeY (bBridge data) }

/-- The run-1 quadratic data extracted from the first-principles `{A, B}` bridge. -/
def quadraticDataOfABBridge (data : FirstPrinciplesABInput) : TwoFieldQuadraticData :=
  { i0xx := (ABridgeKernel data).xx
    i0xy := (ABridgeKernel data).xy
    i0yy := (ABridgeKernel data).yy
    i1xx := (BBridgeKernel data).xx
    i1xy := (BBridgeKernel data).xy
    i1yy := (BBridgeKernel data).yy }

/-- The run-1 quadratic-kernel input induced by the first-principles bridge. -/
def toQuadraticKernelInputOfABBridge (data : FirstPrinciplesABInput) : QuadraticKernelInput :=
  { I0 := data.I0
    q := data.q
    linear := linearDataOfABBridge data
    quadratic := quadraticDataOfABBridge data }

/--
Subleading `1 / I0^2` kernel written directly in terms of the first-principles
linear bridge modes `{a, b}`.
-/
def subleadingKernelOfABBridge (data : FirstPrinciplesABInput) : SymmetricTwoFieldKernel where
  xx := -2 * modeX (aBridge data) * modeX (bBridge data) +
    2 * modeX (aBridge data) ^ 2 * data.q
  xy :=
    -(modeX (aBridge data) * modeY (bBridge data) +
        modeY (aBridge data) * modeX (bBridge data)) +
      2 * modeX (aBridge data) * modeY (aBridge data) * data.q
  yy := -2 * modeY (aBridge data) * modeY (bBridge data) +
    2 * modeY (aBridge data) ^ 2 * data.q

/--
The explicit first-principles non-local kernel
`(B - q A) / I0 + subleading(a, b) / I0^2`.
-/
def nonlocalQuadraticKernelOfABBridge
    (data : FirstPrinciplesABInput) : SymmetricTwoFieldKernel :=
  addKernel
    (scaleKernel (1 / data.I0)
      (addKernel (BBridgeKernel data) (scaleKernel (-data.q) (ABridgeKernel data))))
    (scaleKernel (1 / data.I0 ^ 2) (subleadingKernelOfABBridge data))

/-- First-order denominator variation induced by the two mode amplitudes. -/
def linearI0Variation (L : TwoFieldLinearData) (u : TwoMode) : Real :=
  L.i0x * modeX u + L.i0y * modeY u

/-- First-order numerator variation induced by the two mode amplitudes. -/
def linearI1Variation (L : TwoFieldLinearData) (u : TwoMode) : Real :=
  L.i1x * modeX u + L.i1y * modeY u

/-- Second-order denominator variation induced by the two mode amplitudes. -/
def quadraticI0Variation (Q : TwoFieldQuadraticData) (u : TwoMode) : Real :=
  Q.i0xx * modeX u ^ 2 + 2 * Q.i0xy * modeX u * modeY u + Q.i0yy * modeY u ^ 2

/-- Second-order numerator variation induced by the two mode amplitudes. -/
def quadraticI1Variation (Q : TwoFieldQuadraticData) (u : TwoMode) : Real :=
  Q.i1xx * modeX u ^ 2 + 2 * Q.i1xy * modeX u * modeY u + Q.i1yy * modeY u ^ 2

/--
The unperturbed leafwise functionals for the kernel calculation, fixed on the
branch `I1 = q I0`.
-/
def toLeafFunctionals (data : QuadraticKernelInput) : LeafFunctionals TwoMode where
  I0 := fun _ => data.I0
  I1 := fun _ => data.q * data.I0

/--
The first- and second-order variations induced by the two mode amplitudes.

For this run the entire perturbative content is kept in the bulk piece; no
separate boundary decomposition is claimed inside the kernel module itself.
-/
def toSecondVariationSplit (data : QuadraticKernelInput) : SecondVariationSplit TwoMode where
  dI0Bulk := linearI0Variation data.linear
  dI0Boundary := fun _ => 0
  dI1Bulk := linearI1Variation data.linear
  dI1Boundary := fun _ => 0
  d2I0 := quadraticI0Variation data.quadratic
  d2I1 := quadraticI1Variation data.quadratic

/--
Leading `1 / I0` kernel extracted from the second-order mismatch
`d2I1 - q d2I0`.
-/
def leadingKernel (data : QuadraticKernelInput) : SymmetricTwoFieldKernel where
  xx := data.quadratic.i1xx - data.q * data.quadratic.i0xx
  xy := data.quadratic.i1xy - data.q * data.quadratic.i0xy
  yy := data.quadratic.i1yy - data.q * data.quadratic.i0yy

/--
Subleading `1 / I0^2` kernel coming from the first-order product terms in the
branch formula for `q2`.
-/
def subleadingKernel (data : QuadraticKernelInput) : SymmetricTwoFieldKernel where
  xx := -2 * data.linear.i0x * data.linear.i1x + 2 * data.linear.i0x ^ 2 * data.q
  xy :=
    -(data.linear.i0x * data.linear.i1y + data.linear.i0y * data.linear.i1x) +
      2 * data.linear.i0x * data.linear.i0y * data.q
  yy := -2 * data.linear.i0y * data.linear.i1y + 2 * data.linear.i0y ^ 2 * data.q

/--
Initial abstract quadratic non-local kernel derived from the branch formula for
`q2`.

This is the paper-faithful stopping point for run 1: the kernel is packaged in
explicit two-field symmetric form, but no Barnes-Rivers or inversion algebra is
attempted here.
-/
def nonlocalQuadraticKernel (data : QuadraticKernelInput) : SymmetricTwoFieldKernel where
  xx := (leadingKernel data).xx / data.I0 + (subleadingKernel data).xx / data.I0 ^ 2
  xy := (leadingKernel data).xy / data.I0 + (subleadingKernel data).xy / data.I0 ^ 2
  yy := (leadingKernel data).yy / data.I0 + (subleadingKernel data).yy / data.I0 ^ 2

/-- The branch ratio `Q` of `toLeafFunctionals` is exactly the stored `q`. -/
theorem Q_toLeafFunctionals_eq_q (data : QuadraticKernelInput) (u : TwoMode)
    (h0 : data.I0 ≠ 0) :
    Q (toLeafFunctionals data) u = data.q := by
  unfold Q toLeafFunctionals
  field_simp [h0]

/-- Exact leading `xx` entry. -/
theorem leadingKernel_xx_eq (data : QuadraticKernelInput) :
    (leadingKernel data).xx = data.quadratic.i1xx - data.q * data.quadratic.i0xx := by
  rfl

/-- Exact leading `xy` entry. -/
theorem leadingKernel_xy_eq (data : QuadraticKernelInput) :
    (leadingKernel data).xy = data.quadratic.i1xy - data.q * data.quadratic.i0xy := by
  rfl

/-- Exact leading `yy` entry. -/
theorem leadingKernel_yy_eq (data : QuadraticKernelInput) :
    (leadingKernel data).yy = data.quadratic.i1yy - data.q * data.quadratic.i0yy := by
  rfl

/-- Exact `xx` entry of the run-1 quadratic kernel. -/
theorem nonlocalQuadraticKernel_xx_eq (data : QuadraticKernelInput) :
    (nonlocalQuadraticKernel data).xx =
      (leadingKernel data).xx / data.I0 + (subleadingKernel data).xx / data.I0 ^ 2 := by
  rfl

/-- Exact `xy` entry of the run-1 quadratic kernel. -/
theorem nonlocalQuadraticKernel_xy_eq (data : QuadraticKernelInput) :
    (nonlocalQuadraticKernel data).xy =
      (leadingKernel data).xy / data.I0 + (subleadingKernel data).xy / data.I0 ^ 2 := by
  rfl

/-- Exact `yy` entry of the run-1 quadratic kernel. -/
theorem nonlocalQuadraticKernel_yy_eq (data : QuadraticKernelInput) :
    (nonlocalQuadraticKernel data).yy =
      (leadingKernel data).yy / data.I0 + (subleadingKernel data).yy / data.I0 ^ 2 := by
  rfl

/--
After multiplying by `I0`, the run-1 kernel splits into the leading mismatch
kernel plus a `1 / I0` correction.
-/
theorem scaled_nonlocalQuadraticKernel_eq_leading_add_subleading_over_I0
    (data : QuadraticKernelInput) (h0 : data.I0 ≠ 0) :
    scaleKernel data.I0 (nonlocalQuadraticKernel data) =
      addKernel (leadingKernel data) (scaleKernel (1 / data.I0) (subleadingKernel data)) := by
  ext
  · simp [scaleKernel, addKernel, nonlocalQuadraticKernel]
    field_simp [h0]
  · simp [scaleKernel, addKernel, nonlocalQuadraticKernel]
    field_simp [h0]
  · simp [scaleKernel, addKernel, nonlocalQuadraticKernel]
    field_simp [h0]

/--
Evaluating the run-1 quadratic kernel reproduces the branch formula for `q2`
specialized to the initial two-mode perturbative ansatz.
-/
theorem q2_eq_eval_nonlocalQuadraticKernel (data : QuadraticKernelInput) (u : TwoMode)
    (h0 : data.I0 ≠ 0) :
    q2 (toLeafFunctionals data) (toSecondVariationSplit data) u =
      evalKernel (nonlocalQuadraticKernel data) u := by
  rcases u with ⟨x, y⟩
  have hI0 : (toLeafFunctionals data).I0 (x, y) ≠ 0 := by
    simpa [toLeafFunctionals] using h0
  rw [q2_eq_branch_formula
    (F := toLeafFunctionals data) (d2F := toSecondVariationSplit data) (theta0 := (x, y)) hI0]
  rw [Q_toLeafFunctionals_eq_q (data := data) (u := (x, y)) h0]
  unfold evalKernel nonlocalQuadraticKernel leadingKernel subleadingKernel
    toSecondVariationSplit toLeafFunctionals linearI0Variation linearI1Variation
    quadraticI0Variation quadraticI1Variation toFirstVariationSplit dI0 dI1 modeX modeY
  field_simp [h0]
  ring_nf

/-- Exact first-principles formula for the linear denominator bridge `a`. -/
theorem aBridge_eq_formula (data : FirstPrinciplesABInput) :
    aBridge data =
      addMode (scaleMode data.chi data.mMode) (scaleMode data.mu data.cMode) := by
  rfl

/-- Exact first-principles formula for the linear numerator bridge `b`. -/
theorem bBridge_eq_formula (data : FirstPrinciplesABInput) :
    bBridge data =
      addMode
        (addMode
          (scaleMode (data.chi * data.k0) data.mMode)
          (scaleMode (data.mu * data.k0) data.cMode))
        (scaleMode (data.chi * data.mu) data.pMode) := by
  rfl

/-- Exact first-principles formula for the denominator quadratic kernel `A`. -/
theorem ABridgeKernel_eq_formula (data : FirstPrinciplesABInput) :
    ABridgeKernel data =
      addKernel
        (addKernel
          (scaleKernel data.chi data.M2Kernel)
          (scaleKernel data.mu data.C2Kernel))
        (symBilinearKernel data.mMode data.cMode) := by
  rfl

/-- Exact first-principles formula for the numerator quadratic kernel `B`. -/
theorem BBridgeKernel_eq_formula (data : FirstPrinciplesABInput) :
    BBridgeKernel data =
      addKernel
        (addKernel
          (addKernel
            (scaleKernel (data.chi * data.k0) data.M2Kernel)
            (scaleKernel (data.mu * data.k0) data.C2Kernel))
          (scaleKernel (data.chi * data.mu) data.K2Kernel))
        (addKernel
          (addKernel
            (scaleKernel data.k0 (symBilinearKernel data.mMode data.cMode))
            (scaleKernel data.mu (symBilinearKernel data.cMode data.pMode)))
          (scaleKernel data.chi (symBilinearKernel data.mMode data.pMode))) := by
  rfl

/-- The leading run-1 kernel from the `abAB` bridge is exactly `B - q A`. -/
theorem leadingKernel_ofABBridge_eq (data : FirstPrinciplesABInput) :
    leadingKernel (toQuadraticKernelInputOfABBridge data) =
      addKernel (BBridgeKernel data) (scaleKernel (-data.q) (ABridgeKernel data)) := by
  ext <;> simp [leadingKernel, toQuadraticKernelInputOfABBridge,
    quadraticDataOfABBridge, addKernel, scaleKernel, sub_eq_add_neg]

/--
The subleading run-1 kernel from the `abAB` bridge is exactly the product-term
correction built from the first-principles linear modes `{a, b}`.
-/
theorem subleadingKernel_ofABBridge_eq (data : FirstPrinciplesABInput) :
    subleadingKernel (toQuadraticKernelInputOfABBridge data) =
      subleadingKernelOfABBridge data := by
  ext <;> rfl

/--
The run-1 non-local kernel induced by the first-principles bridge is exactly
`(B - q A) / I0 + subleading(a, b) / I0^2`.
-/
theorem nonlocalQuadraticKernel_ofABBridge_eq (data : FirstPrinciplesABInput) :
    nonlocalQuadraticKernel (toQuadraticKernelInputOfABBridge data) =
      nonlocalQuadraticKernelOfABBridge data := by
  ext
  · have hLead := congrArg SymmetricTwoFieldKernel.xx (leadingKernel_ofABBridge_eq data)
    have hSub := congrArg SymmetricTwoFieldKernel.xx (subleadingKernel_ofABBridge_eq data)
    have hLead' :
        (leadingKernel
            { I0 := data.I0
              q := data.q
              linear := linearDataOfABBridge data
              quadratic := quadraticDataOfABBridge data }).xx =
          (addKernel (BBridgeKernel data) (scaleKernel (-data.q) (ABridgeKernel data))).xx := by
      simpa [toQuadraticKernelInputOfABBridge] using hLead
    have hSub' :
        (subleadingKernel
            { I0 := data.I0
              q := data.q
              linear := linearDataOfABBridge data
              quadratic := quadraticDataOfABBridge data }).xx =
          (subleadingKernelOfABBridge data).xx := by
      simpa [toQuadraticKernelInputOfABBridge] using hSub
    simp [nonlocalQuadraticKernelOfABBridge, nonlocalQuadraticKernel, addKernel,
      scaleKernel, div_eq_mul_inv, toQuadraticKernelInputOfABBridge]
    rw [hLead', hSub']
    simp [addKernel, scaleKernel]
    ring_nf
  · have hLead := congrArg SymmetricTwoFieldKernel.xy (leadingKernel_ofABBridge_eq data)
    have hSub := congrArg SymmetricTwoFieldKernel.xy (subleadingKernel_ofABBridge_eq data)
    have hLead' :
        (leadingKernel
            { I0 := data.I0
              q := data.q
              linear := linearDataOfABBridge data
              quadratic := quadraticDataOfABBridge data }).xy =
          (addKernel (BBridgeKernel data) (scaleKernel (-data.q) (ABridgeKernel data))).xy := by
      simpa [toQuadraticKernelInputOfABBridge] using hLead
    have hSub' :
        (subleadingKernel
            { I0 := data.I0
              q := data.q
              linear := linearDataOfABBridge data
              quadratic := quadraticDataOfABBridge data }).xy =
          (subleadingKernelOfABBridge data).xy := by
      simpa [toQuadraticKernelInputOfABBridge] using hSub
    simp [nonlocalQuadraticKernelOfABBridge, nonlocalQuadraticKernel, addKernel,
      scaleKernel, div_eq_mul_inv, toQuadraticKernelInputOfABBridge]
    rw [hLead', hSub']
    simp [addKernel, scaleKernel]
    ring_nf
  · have hLead := congrArg SymmetricTwoFieldKernel.yy (leadingKernel_ofABBridge_eq data)
    have hSub := congrArg SymmetricTwoFieldKernel.yy (subleadingKernel_ofABBridge_eq data)
    have hLead' :
        (leadingKernel
            { I0 := data.I0
              q := data.q
              linear := linearDataOfABBridge data
              quadratic := quadraticDataOfABBridge data }).yy =
          (addKernel (BBridgeKernel data) (scaleKernel (-data.q) (ABridgeKernel data))).yy := by
      simpa [toQuadraticKernelInputOfABBridge] using hLead
    have hSub' :
        (subleadingKernel
            { I0 := data.I0
              q := data.q
              linear := linearDataOfABBridge data
              quadratic := quadraticDataOfABBridge data }).yy =
          (subleadingKernelOfABBridge data).yy := by
      simpa [toQuadraticKernelInputOfABBridge] using hSub
    simp [nonlocalQuadraticKernelOfABBridge, nonlocalQuadraticKernel, addKernel,
      scaleKernel, div_eq_mul_inv, toQuadraticKernelInputOfABBridge]
    rw [hLead', hSub']
    simp [addKernel, scaleKernel]
    ring_nf

/--
Evaluating the branch `q2` formula on the first-principles bridge agrees
exactly with the explicit `abAB` kernel package.
-/
theorem q2_eq_eval_nonlocalQuadraticKernel_ofABBridge
    (data : FirstPrinciplesABInput) (u : TwoMode) (h0 : data.I0 ≠ 0) :
    q2 (toLeafFunctionals (toQuadraticKernelInputOfABBridge data))
        (toSecondVariationSplit (toQuadraticKernelInputOfABBridge data)) u =
      evalKernel (nonlocalQuadraticKernelOfABBridge data) u := by
  rw [q2_eq_eval_nonlocalQuadraticKernel
    (data := toQuadraticKernelInputOfABBridge data) (u := u) h0]
  simp [nonlocalQuadraticKernel_ofABBridge_eq]

end

end StaticSanityCheck.Perturbative
