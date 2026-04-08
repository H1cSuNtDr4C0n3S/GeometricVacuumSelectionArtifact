import Mathlib.Tactic

import StaticSanityCheck.Perturbative.BarnesRivers

namespace StaticSanityCheck.Perturbative

set_option autoImplicit false
noncomputable section

/--
Covariant coefficient package entering the perturbative spin decomposition.

The first-order data `a*`, `b*` and second-order data `A*`, `B*` are kept as
exact symbolic inputs, matching the theorem-level part of notebooks
`08_Covariant_To_Spin_Coefficients_Map` and
`14_Full4D_Covariant_GaugeFixed_Coefficients`.
-/
structure CovariantSpinData where
  I0 : Real
  q : Real
  aTensor : Real
  aVector : Real
  aScalarS : Real
  aScalarW : Real
  bTensor : Real
  bVector : Real
  bScalarS : Real
  bScalarW : Real
  ATensor : Real
  AVector : Real
  AScalarS : Real
  AScalarW : Real
  AMix : Real
  BTensor : Real
  BVector : Real
  BScalarS : Real
  BScalarW : Real
  BMix : Real

/-- Leading `1 / I0` coefficient `B - q A` for a diagonal spin channel. -/
def leadingCovariantCoeff (A B q : Real) : Real :=
  B - A * q

/-- Subleading `1 / I0^2` coefficient `-2 a b + 2 a^2 q` for a diagonal spin channel. -/
def subleadingCovariantCoeff (a b q : Real) : Real :=
  -2 * a * b + 2 * a ^ 2 * q

/--
Common diagonal spin-coefficient formula from notebook `08`, written as a
leading `1 / I0` term plus a subleading `1 / I0^2` correction.
-/
def diagSpinCoeff (I0 q a b A B : Real) : Real :=
  leadingCovariantCoeff A B q / I0 + subleadingCovariantCoeff a b q / I0 ^ 2

/-- Tensor coefficient `c2`. -/
def tensorCoeff (data : CovariantSpinData) : Real :=
  diagSpinCoeff data.I0 data.q
    data.aTensor data.bTensor data.ATensor data.BTensor

/-- Vector coefficient `c1`. -/
def vectorCoeff (data : CovariantSpinData) : Real :=
  diagSpinCoeff data.I0 data.q
    data.aVector data.bVector data.AVector data.BVector

/-- Scalar `P^(0s)` coefficient `cs`. -/
def scalarSCoeff (data : CovariantSpinData) : Real :=
  diagSpinCoeff data.I0 data.q
    data.aScalarS data.bScalarS data.AScalarS data.BScalarS

/-- Scalar `P^(0w)` coefficient `cw`. -/
def scalarWCoeff (data : CovariantSpinData) : Real :=
  diagSpinCoeff data.I0 data.q
    data.aScalarW data.bScalarW data.AScalarW data.BScalarW

/-- Leading `1 / I0` scalar-mixing coefficient. -/
def scalarMixLeading (data : CovariantSpinData) : Real :=
  leadingCovariantCoeff data.AMix data.BMix data.q

/-- Subleading `1 / I0^2` scalar-mixing correction. -/
def scalarMixSubleading (data : CovariantSpinData) : Real :=
  -(data.aScalarS * (data.bScalarW - data.q * data.aScalarW) +
      data.aScalarW * (data.bScalarS - data.q * data.aScalarS))

/-- Scalar mixing coefficient `cm`. -/
def scalarMixCoeff (data : CovariantSpinData) : Real :=
  scalarMixLeading data / data.I0 + scalarMixSubleading data / data.I0 ^ 2

/-- The non-local isotropic Barnes-Rivers data induced by the covariant package. -/
def nonlocalSpinData (data : CovariantSpinData) : IsotropicOperatorData :=
  { c2 := tensorCoeff data
    c1 := vectorCoeff data
    cs := scalarSCoeff data
    cw := scalarWCoeff data
    cm := scalarMixCoeff data }

/-- The corresponding non-local Barnes-Rivers operator. -/
def nonlocalSpinOperator (data : CovariantSpinData) : BarnesRiversOperator :=
  toOperator (nonlocalSpinData data)

/-- Add two isotropic coefficient packages componentwise. -/
def addIsotropicOperatorData
    (left right : IsotropicOperatorData) : IsotropicOperatorData :=
  { c2 := left.c2 + right.c2
    c1 := left.c1 + right.c1
    cs := left.cs + right.cs
    cw := left.cw + right.cw
    cm := left.cm + right.cm }

/--
Total coefficient package `cTot = l + g + cNL`, where the explicit
gauge-fixing derivation of `g` may remain external support.
-/
def totalGaugeFixedData
    (localData gaugeData : IsotropicOperatorData) (nonlocalData : CovariantSpinData) :
    IsotropicOperatorData :=
  addIsotropicOperatorData localData
    (addIsotropicOperatorData gaugeData (nonlocalSpinData nonlocalData))

/-- The corresponding total gauge-fixed operator. -/
def totalGaugeFixedOperator
    (localData gaugeData : IsotropicOperatorData) (nonlocalData : CovariantSpinData) :
    BarnesRiversOperator :=
  toOperator (totalGaugeFixedData localData gaugeData nonlocalData)

/--
Abstract metric / Theta mode dictionary used to feed the scalar two-mode kernel
without claiming a full first-principles ADM derivation.
-/
structure MetricThetaModeDictionary where
  tensorMode : Real
  vectorMode : Real
  metricScalarMode : Real
  thetaScalarMode : Real

/-- The scalar pair extracted from the metric / Theta mode dictionary. -/
def scalarModes (dict : MetricThetaModeDictionary) : TwoMode :=
  (dict.metricScalarMode, dict.thetaScalarMode)

/--
Explicit ADM-style metric / Theta dictionary from notebook `11`, keeping only
the theorem-level scalar data needed by the perturbative bridge.
-/
structure ExplicitMetricThetaADMData where
  scaleFactor : Real
  hubble0 : Real
  scalarVelocity : Real

/-- Exact scalar `m` mode from the ADM dictionary. -/
def metricThetaMMode (data : ExplicitMetricThetaADMData) : TwoMode :=
  (3 * Real.sqrt (data.scaleFactor ^ 6), Real.sqrt (data.scaleFactor ^ 6))

/-- Exact scalar `c` mode from the ADM dictionary. -/
def metricThetaCMode (_data : ExplicitMetricThetaADMData) : TwoMode :=
  (-3, 3)

/-- Exact scalar `p` mode from the ADM dictionary. -/
def metricThetaPMode (_data : ExplicitMetricThetaADMData) : TwoMode :=
  (0, 0)

/-- Exact background coefficient `k0 = 3 H0^2` from the ADM dictionary. -/
def metricThetaK0 (data : ExplicitMetricThetaADMData) : Real :=
  3 * data.hubble0 ^ 2

/--
Exact quadratic `K2` block from the ADM dictionary, with only the `yy` entry
nonzero.
-/
def metricThetaK2Kernel (data : ExplicitMetricThetaADMData) : SymmetricTwoFieldKernel :=
  { xx := 0
    xy := 0
    yy := 4 * data.scalarVelocity ^ 2 / data.scaleFactor ^ 4 }

/--
Concrete realization of the run-3 abstract scalar dictionary using the ADM
metric / Theta `m` mode.
-/
def toMetricThetaModeDictionary
    (data : ExplicitMetricThetaADMData) : MetricThetaModeDictionary :=
  { tensorMode := 0
    vectorMode := 0
    metricScalarMode := modeX (metricThetaMMode data)
    thetaScalarMode := modeY (metricThetaMMode data) }

/--
Package the explicit ADM dictionary into the first-principles `{a, b, A, B}`
bridge, leaving the remaining quadratic `M2` and `C2` kernels symbolic.
-/
def explicitADMABInput
    (dict : ExplicitMetricThetaADMData) (I0 q chi mu : Real)
    (M2Kernel C2Kernel : SymmetricTwoFieldKernel) : FirstPrinciplesABInput :=
  { I0 := I0
    q := q
    chi := chi
    mu := mu
    k0 := metricThetaK0 dict
    mMode := metricThetaMMode dict
    cMode := metricThetaCMode dict
    pMode := metricThetaPMode dict
    M2Kernel := M2Kernel
    C2Kernel := C2Kernel
    K2Kernel := metricThetaK2Kernel dict }

/-- Exact scalar-pair projection from the abstract mode dictionary. -/
theorem scalarModes_eq (dict : MetricThetaModeDictionary) :
    scalarModes dict = (dict.metricScalarMode, dict.thetaScalarMode) := by
  rfl

/-- Exact ADM formula for the scalar `m` mode. -/
theorem metricThetaMMode_eq_formula (data : ExplicitMetricThetaADMData) :
    metricThetaMMode data =
      (3 * Real.sqrt (data.scaleFactor ^ 6), Real.sqrt (data.scaleFactor ^ 6)) := by
  rfl

/-- Exact ADM formula for the scalar `c` mode. -/
theorem metricThetaCMode_eq_formula (data : ExplicitMetricThetaADMData) :
    metricThetaCMode data = (-3, 3) := by
  rfl

/-- Exact ADM formula for the scalar `p` mode. -/
theorem metricThetaPMode_eq_formula (data : ExplicitMetricThetaADMData) :
    metricThetaPMode data = (0, 0) := by
  rfl

/-- Exact ADM formula `k0 = 3 H0^2`. -/
theorem metricThetaK0_eq_formula (data : ExplicitMetricThetaADMData) :
    metricThetaK0 data = 3 * data.hubble0 ^ 2 := by
  rfl

/-- Exact ADM formula for the quadratic `K2` block. -/
theorem metricThetaK2Kernel_eq_formula (data : ExplicitMetricThetaADMData) :
    metricThetaK2Kernel data =
      { xx := 0
        xy := 0
        yy := 4 * data.scalarVelocity ^ 2 / data.scaleFactor ^ 4 } := by
  rfl

/-- The explicit ADM `K2` block has vanishing `xx` entry. -/
theorem metricThetaK2Kernel_xx_eq_zero (data : ExplicitMetricThetaADMData) :
    (metricThetaK2Kernel data).xx = 0 := by
  rfl

/-- The explicit ADM `K2` block has vanishing `xy` entry. -/
theorem metricThetaK2Kernel_xy_eq_zero (data : ExplicitMetricThetaADMData) :
    (metricThetaK2Kernel data).xy = 0 := by
  rfl

/-- The explicit ADM `K2` block has the exact `yy` entry from notebook `11`. -/
theorem metricThetaK2Kernel_yy_eq_formula (data : ExplicitMetricThetaADMData) :
    (metricThetaK2Kernel data).yy = 4 * data.scalarVelocity ^ 2 / data.scaleFactor ^ 4 := by
  rfl

/-- The explicit ADM dictionary realizes the abstract scalar pair as `mMode`. -/
theorem scalarModes_toMetricThetaModeDictionary_eq_mMode
    (data : ExplicitMetricThetaADMData) :
    scalarModes (toMetricThetaModeDictionary data) = metricThetaMMode data := by
  rfl

/-- Exact `mMode` field of the explicit ADM bridge package. -/
theorem explicitADMABInput_mMode_eq
    (dict : ExplicitMetricThetaADMData) (I0 q chi mu : Real)
    (M2Kernel C2Kernel : SymmetricTwoFieldKernel) :
    (explicitADMABInput dict I0 q chi mu M2Kernel C2Kernel).mMode =
      metricThetaMMode dict := by
  rfl

/-- Exact `cMode` field of the explicit ADM bridge package. -/
theorem explicitADMABInput_cMode_eq
    (dict : ExplicitMetricThetaADMData) (I0 q chi mu : Real)
    (M2Kernel C2Kernel : SymmetricTwoFieldKernel) :
    (explicitADMABInput dict I0 q chi mu M2Kernel C2Kernel).cMode =
      metricThetaCMode dict := by
  rfl

/-- Exact `pMode` field of the explicit ADM bridge package. -/
theorem explicitADMABInput_pMode_eq
    (dict : ExplicitMetricThetaADMData) (I0 q chi mu : Real)
    (M2Kernel C2Kernel : SymmetricTwoFieldKernel) :
    (explicitADMABInput dict I0 q chi mu M2Kernel C2Kernel).pMode =
      metricThetaPMode dict := by
  rfl

/-- Exact `k0` field of the explicit ADM bridge package. -/
theorem explicitADMABInput_k0_eq
    (dict : ExplicitMetricThetaADMData) (I0 q chi mu : Real)
    (M2Kernel C2Kernel : SymmetricTwoFieldKernel) :
    (explicitADMABInput dict I0 q chi mu M2Kernel C2Kernel).k0 =
      metricThetaK0 dict := by
  rfl

/-- Exact `K2Kernel` field of the explicit ADM bridge package. -/
theorem explicitADMABInput_K2Kernel_eq
    (dict : ExplicitMetricThetaADMData) (I0 q chi mu : Real)
    (M2Kernel C2Kernel : SymmetricTwoFieldKernel) :
    (explicitADMABInput dict I0 q chi mu M2Kernel C2Kernel).K2Kernel =
      metricThetaK2Kernel dict := by
  rfl

/--
The abstract scalar dictionary evaluates the run-1 non-local kernel exactly on
the stored scalar pair.
-/
theorem q2_eq_eval_nonlocalQuadraticKernel_of_dictionary
    (data : QuadraticKernelInput) (dict : MetricThetaModeDictionary)
    (h0 : data.I0 ≠ 0) :
    q2 (toLeafFunctionals data) (toSecondVariationSplit data) (scalarModes dict) =
      evalKernel (nonlocalQuadraticKernel data) (scalarModes dict) := by
  simpa [scalarModes] using
    q2_eq_eval_nonlocalQuadraticKernel (data := data) (u := scalarModes dict) h0

/--
The explicit ADM dictionary feeds the notebook `10` bridge without any further
numerical assumptions: the resulting `q2` kernel is exactly the first-
principles `abAB` package.
-/
theorem q2_eq_eval_nonlocalQuadraticKernel_of_explicitADMABInput
    (dict : ExplicitMetricThetaADMData) (I0 q chi mu : Real)
    (M2Kernel C2Kernel : SymmetricTwoFieldKernel)
    (u : TwoMode) (h0 : I0 ≠ 0) :
    q2 (toLeafFunctionals (toQuadraticKernelInputOfABBridge
          (explicitADMABInput dict I0 q chi mu M2Kernel C2Kernel)))
        (toSecondVariationSplit (toQuadraticKernelInputOfABBridge
          (explicitADMABInput dict I0 q chi mu M2Kernel C2Kernel))) u =
      evalKernel
        (nonlocalQuadraticKernelOfABBridge
          (explicitADMABInput dict I0 q chi mu M2Kernel C2Kernel)) u := by
  simpa [explicitADMABInput] using
    q2_eq_eval_nonlocalQuadraticKernel_ofABBridge
      (data := explicitADMABInput dict I0 q chi mu M2Kernel C2Kernel)
      (u := u) h0

/-- Single-fraction form of the diagonal spin-coefficient formula from notebook `08`. -/
theorem diagSpinCoeff_eq_singleFraction
    (I0 q a b A B : Real) :
    diagSpinCoeff I0 q a b A B =
      (-2 * a * b + 2 * a ^ 2 * q + I0 * (B - A * q)) / I0 ^ 2 := by
  by_cases h0 : I0 = 0
  · simp [diagSpinCoeff, h0]
  · unfold diagSpinCoeff leadingCovariantCoeff subleadingCovariantCoeff
    field_simp [h0]
    ring

/--
After multiplying by `I0`, each diagonal spin coefficient splits into its
leading covariant piece plus a `1 / I0` correction.
-/
theorem I0_mul_diagSpinCoeff_eq_leading_plus_subleading_over_I0
    (I0 q a b A B : Real) (h0 : I0 ≠ 0) :
    I0 * diagSpinCoeff I0 q a b A B =
      leadingCovariantCoeff A B q + subleadingCovariantCoeff a b q / I0 := by
  unfold diagSpinCoeff leadingCovariantCoeff subleadingCovariantCoeff
  field_simp [h0]

/-- Exact tensor coefficient formula from notebook `08`. -/
theorem tensorCoeff_eq_covariantFormula (data : CovariantSpinData) :
    tensorCoeff data =
      (-2 * data.aTensor * data.bTensor + 2 * data.aTensor ^ 2 * data.q +
        data.I0 * (data.BTensor - data.ATensor * data.q)) / data.I0 ^ 2 := by
  simpa [tensorCoeff] using
    diagSpinCoeff_eq_singleFraction
      data.I0 data.q data.aTensor data.bTensor data.ATensor data.BTensor

/-- Exact vector coefficient formula from notebook `08`. -/
theorem vectorCoeff_eq_covariantFormula (data : CovariantSpinData) :
    vectorCoeff data =
      (-2 * data.aVector * data.bVector + 2 * data.aVector ^ 2 * data.q +
        data.I0 * (data.BVector - data.AVector * data.q)) / data.I0 ^ 2 := by
  simpa [vectorCoeff] using
    diagSpinCoeff_eq_singleFraction
      data.I0 data.q data.aVector data.bVector data.AVector data.BVector

/-- Exact `cs` coefficient formula from notebook `08`. -/
theorem scalarSCoeff_eq_covariantFormula (data : CovariantSpinData) :
    scalarSCoeff data =
      (-2 * data.aScalarS * data.bScalarS + 2 * data.aScalarS ^ 2 * data.q +
        data.I0 * (data.BScalarS - data.AScalarS * data.q)) / data.I0 ^ 2 := by
  simpa [scalarSCoeff] using
    diagSpinCoeff_eq_singleFraction
      data.I0 data.q data.aScalarS data.bScalarS data.AScalarS data.BScalarS

/-- Exact `cw` coefficient formula from notebook `08`. -/
theorem scalarWCoeff_eq_covariantFormula (data : CovariantSpinData) :
    scalarWCoeff data =
      (-2 * data.aScalarW * data.bScalarW + 2 * data.aScalarW ^ 2 * data.q +
        data.I0 * (data.BScalarW - data.AScalarW * data.q)) / data.I0 ^ 2 := by
  simpa [scalarWCoeff] using
    diagSpinCoeff_eq_singleFraction
      data.I0 data.q data.aScalarW data.bScalarW data.AScalarW data.BScalarW

/-- Exact scalar-mixing coefficient formula from notebook `08`. -/
theorem scalarMixCoeff_eq_covariantFormula (data : CovariantSpinData) :
    scalarMixCoeff data =
      (data.BMix - data.AMix * data.q) / data.I0 -
        (data.aScalarS * (data.bScalarW - data.q * data.aScalarW) +
          data.aScalarW * (data.bScalarS - data.q * data.aScalarS)) / data.I0 ^ 2 := by
  unfold scalarMixCoeff scalarMixLeading scalarMixSubleading leadingCovariantCoeff
  ring

/--
The scalar-mixing coefficient already comes split into leading `1 / I0` and
subleading `1 / I0^2` pieces.
-/
theorem I0_mul_scalarMixCoeff_eq_leading_plus_subleading_over_I0
    (data : CovariantSpinData) (h0 : data.I0 ≠ 0) :
    data.I0 * scalarMixCoeff data =
      scalarMixLeading data + scalarMixSubleading data / data.I0 := by
  unfold scalarMixCoeff scalarMixLeading scalarMixSubleading leadingCovariantCoeff
  field_simp [h0]

/-- Exact coefficient package produced by the covariant-to-spin map. -/
theorem nonlocalSpinData_eq_coeffs (data : CovariantSpinData) :
    nonlocalSpinData data =
      { c2 := tensorCoeff data
        c1 := vectorCoeff data
        cs := scalarSCoeff data
        cw := scalarWCoeff data
        cm := scalarMixCoeff data } := by
  rfl

/-- Exact scalar block induced by the covariant-to-spin map. -/
theorem scalarBlock_nonlocalSpinData_eq (data : CovariantSpinData) :
    scalarBlock (nonlocalSpinData data) =
      { xx := scalarSCoeff data
        xy := scalarMixCoeff data
        yy := scalarWCoeff data } := by
  rfl

/-- Exact Barnes-Rivers decomposition of the covariant non-local operator. -/
theorem nonlocalSpinOperator_eq_BR_decomp (data : CovariantSpinData) :
    nonlocalSpinOperator data =
      tensorCoeff data • spin2Projector +
        vectorCoeff data • spin1Projector +
        scalarSCoeff data • scalarSProjector +
        scalarWCoeff data • scalarWProjector +
        scalarMixCoeff data • scalarMixingProjector := by
  rfl

/-- Linearity of the Barnes-Rivers operator map on isotropic coefficient packages. -/
theorem toOperator_addIsotropicOperatorData_eq
    (left right : IsotropicOperatorData) :
    toOperator (addIsotropicOperatorData left right) =
      toOperator left + toOperator right := by
  rw [toOperator_eq_coeff_form (data := addIsotropicOperatorData left right)]
  rw [toOperator_eq_coeff_form (data := left)]
  rw [toOperator_eq_coeff_form (data := right)]
  ext <;> simp [addIsotropicOperatorData]

/--
Exact total operator identity `cTot = l + g + cNL`, recording the theorem-level
part of notebook `14`.
-/
theorem totalGaugeFixedOperator_eq_sum
    (localData gaugeData : IsotropicOperatorData) (nonlocalData : CovariantSpinData) :
    totalGaugeFixedOperator localData gaugeData nonlocalData =
      toOperator localData + toOperator gaugeData + nonlocalSpinOperator nonlocalData := by
  rw [totalGaugeFixedOperator]
  rw [toOperator_eq_coeff_form
    (data := totalGaugeFixedData localData gaugeData nonlocalData)]
  rw [toOperator_eq_coeff_form (data := localData)]
  rw [toOperator_eq_coeff_form (data := gaugeData)]
  rw [nonlocalSpinOperator]
  rw [toOperator_eq_coeff_form (data := nonlocalSpinData nonlocalData)]
  ext <;> simp [totalGaugeFixedData, addIsotropicOperatorData, nonlocalSpinData, add_assoc]

end

end StaticSanityCheck.Perturbative
