import Mathlib.Tactic

import StaticSanityCheck.Perturbative.FrozenScalar
import StaticSanityCheck.Perturbative.SpinCoefficients

namespace StaticSanityCheck.Perturbative

set_option autoImplicit false
noncomputable section

/-- Single-channel kinetic / gradient data for tensor or vector perturbations. -/
structure SingleChannelStabilityData where
  kinetic : Real
  gradient : Real

/-- Tensor-channel stability data. -/
abbrev TensorChannelData := SingleChannelStabilityData

/-- Vector-channel stability data. -/
abbrev VectorChannelData := SingleChannelStabilityData

/-- Massive single-channel dispersion data for tensor or vector perturbations. -/
structure MassiveSingleChannelData where
  kinetic : Real
  gradient : Real
  mass : Real

/-- Tensor-channel massive dispersion data. -/
abbrev TensorMassiveChannelData := MassiveSingleChannelData

/-- Vector-channel massive dispersion data. -/
abbrev VectorMassiveChannelData := MassiveSingleChannelData

/-- Squared phase speed `c^2 = gradient / kinetic`. -/
def phaseSpeedSq (data : SingleChannelStabilityData) : Real :=
  data.gradient / data.kinetic

/-- Ghost freedom for a single perturbative channel. -/
def ghostFree (data : SingleChannelStabilityData) : Prop :=
  0 < data.kinetic

/-- Gradient stability for a single perturbative channel. -/
def gradientStable (data : SingleChannelStabilityData) : Prop :=
  0 < data.gradient

/-- Combined ghost / gradient stability for a single perturbative channel. -/
def stable (data : SingleChannelStabilityData) : Prop :=
  ghostFree data /\ gradientStable data

/-- Tensor channel with kinetic coefficient `G_T` and gradient coefficient `F_T`. -/
def tensorChannel (GT FT : Real) : TensorChannelData :=
  { kinetic := GT
    gradient := FT }

/-- Vector channel with kinetic coefficient `c1` and gradient coefficient `g1`. -/
def vectorChannel (c1 g1 : Real) : VectorChannelData :=
  { kinetic := c1
    gradient := g1 }

/--
Squared dispersion frequency for a massive single perturbative channel,
`omega^2 = (q^2 gradient + mass) / kinetic`.
-/
def dispersionFreqSq (data : MassiveSingleChannelData) (qSq : Real) : Real :=
  (qSq * data.gradient + data.mass) / data.kinetic

/-- Tensor channel with kinetic `G_T`, gradient `F_T`, and mass `M_T`. -/
def tensorMassiveChannel (GT FT MT : Real) : TensorMassiveChannelData :=
  { kinetic := GT
    gradient := FT
    mass := MT }

/-- Vector channel with kinetic `c1`, gradient `g1`, and mass `m1`. -/
def vectorMassiveChannel (c1 g1 m1 : Real) : VectorMassiveChannelData :=
  { kinetic := c1
    gradient := g1
    mass := m1 }

/-- Reduced single-field scalar channel induced by the frozen-scalar reduction. -/
def frozenScalarReducedChannel (data : FrozenScalarData) : SingleChannelStabilityData :=
  { kinetic := reducedKinetic data
    gradient := reducedGradient data }

/-- Large-`q^2` frozen-scalar scalar channel. -/
def frozenScalarUVChannel (data : FrozenScalarData) : SingleChannelStabilityData :=
  { kinetic := uvReducedKinetic data
    gradient := uvReducedGradient data }

/-- Exact tensor speed formula `c_T^2 = F_T / G_T`. -/
theorem tensorChannel_phaseSpeedSq_eq_ratio (GT FT : Real) :
    phaseSpeedSq (tensorChannel GT FT) = FT / GT := by
  rfl

/-- Exact vector speed formula `c_V^2 = g1 / c1`. -/
theorem vectorChannel_phaseSpeedSq_eq_ratio (c1 g1 : Real) :
    phaseSpeedSq (vectorChannel c1 g1) = g1 / c1 := by
  rfl

/-- Exact tensor dispersion formula `omega_T^2 = (q^2 F_T + M_T) / G_T`. -/
theorem tensorMassiveChannel_dispersionFreqSq_eq_formula
    (GT FT MT qSq : Real) :
    dispersionFreqSq (tensorMassiveChannel GT FT MT) qSq = (qSq * FT + MT) / GT := by
  rfl

/-- Exact vector dispersion formula `omega_V^2 = (q^2 g1 + m1) / c1`. -/
theorem vectorMassiveChannel_dispersionFreqSq_eq_formula
    (c1 g1 m1 qSq : Real) :
    dispersionFreqSq (vectorMassiveChannel c1 g1 m1) qSq = (qSq * g1 + m1) / c1 := by
  rfl

/--
With positive kinetic coefficient, positivity of the squared phase speed is
equivalent to positivity of the gradient coefficient.
-/
theorem gradientStable_iff_phaseSpeedSq_pos
    (data : SingleChannelStabilityData) (hghost : ghostFree data) :
    gradientStable data <-> 0 < phaseSpeedSq data := by
  unfold ghostFree at hghost
  unfold gradientStable phaseSpeedSq
  exact (div_pos_iff_of_pos_right hghost).symm

/--
The frozen-scalar UV gradient criterion is exactly the positivity of
`D F - E^2` when `F > 0`.
-/
theorem frozenScalarUVChannel_gradient_pos_iff
    (data : FrozenScalarData) (hF : 0 < data.F) :
    gradientStable (frozenScalarUVChannel data) <->
      0 < data.D * data.F - data.E ^ 2 := by
  simpa [gradientStable, frozenScalarUVChannel] using
    uvReducedGradient_pos_iff (data := data) hF

/-- Determinant of a symmetric `2 x 2` scalar matrix. -/
def matrixDet (K : SymmetricTwoFieldKernel) : Real :=
  K.xx * K.yy - K.xy ^ 2

/-- Trace of a symmetric `2 x 2` scalar matrix. -/
def matrixTrace (K : SymmetricTwoFieldKernel) : Real :=
  K.xx + K.yy

/--
Trace of `K_s^{-1} G_s` for symmetric `2 x 2` kinetic and gradient matrices.
-/
def invMulTrace (K G : SymmetricTwoFieldKernel) : Real :=
  (K.yy * G.xx + K.xx * G.yy - 2 * K.xy * G.xy) / matrixDet K

/--
Determinant of `K_s^{-1} G_s` for symmetric `2 x 2` kinetic and gradient
matrices.
-/
def invMulDet (K G : SymmetricTwoFieldKernel) : Real :=
  matrixDet G / matrixDet K

/-- Discriminant of the scalar quadratic polynomial for the squared speeds. -/
def scalarDiscriminant (K G : SymmetricTwoFieldKernel) : Real :=
  invMulTrace K G ^ 2 - 4 * invMulDet K G

/-- Larger scalar squared speed. -/
def scalarWaveSpeedSqPlus (K G : SymmetricTwoFieldKernel) : Real :=
  (invMulTrace K G + Real.sqrt (scalarDiscriminant K G)) / 2

/-- Smaller scalar squared speed. -/
def scalarWaveSpeedSqMinus (K G : SymmetricTwoFieldKernel) : Real :=
  (invMulTrace K G - Real.sqrt (scalarDiscriminant K G)) / 2

/-- Positive definiteness criterion for a symmetric `2 x 2` matrix. -/
def positiveDefinite2x2 (K : SymmetricTwoFieldKernel) : Prop :=
  0 < K.xx /\ 0 < matrixDet K

/--
Algebraic scalar UV criterion from the paper: positive-definite kinetic matrix
plus positive eigenvalues of `K_s^{-1} G_s`.
-/
def scalarUVCriterion (K G : SymmetricTwoFieldKernel) : Prop :=
  positiveDefinite2x2 K /\
    0 < invMulTrace K G /\ 0 < invMulDet K G /\ 0 <= scalarDiscriminant K G

/-- The zero symmetric scalar kernel. -/
def zeroScalarKernel : SymmetricTwoFieldKernel :=
  { xx := 0
    xy := 0
    yy := 0 }

/-- Effective scalar gradient-plus-mass kernel `q^2 G_s + M_s`. -/
def scalarDispersionEffectiveKernel
    (qSq : Real) (G M : SymmetricTwoFieldKernel) : SymmetricTwoFieldKernel :=
  addKernel (scaleKernel qSq G) M

/-- Scalar dispersion matrix `x K_s - (q^2 G_s + M_s)`. -/
def scalarDispersionMatrix
    (x qSq : Real) (K G M : SymmetricTwoFieldKernel) : SymmetricTwoFieldKernel :=
  addKernel (scaleKernel x K) (scaleKernel (-1) (scalarDispersionEffectiveKernel qSq G M))

/-- Unnormalized scalar dispersion polynomial `det[x K_s - (q^2 G_s + M_s)]`. -/
def scalarDispersionPoly
    (K G M : SymmetricTwoFieldKernel) (qSq x : Real) : Real :=
  matrixDet (scalarDispersionMatrix x qSq K G M)

/-- Mixed determinant term for two symmetric `2 x 2` matrices. -/
def mixedDetTerm (A B : SymmetricTwoFieldKernel) : Real :=
  A.xx * B.yy + A.yy * B.xx - 2 * A.xy * B.xy

/-- Normalized scalar dispersion trace coefficient. -/
def scalarDispersionTrace
    (K G M : SymmetricTwoFieldKernel) (qSq : Real) : Real :=
  invMulTrace K (scalarDispersionEffectiveKernel qSq G M)

/-- Normalized scalar dispersion determinant coefficient. -/
def scalarDispersionDet
    (K G M : SymmetricTwoFieldKernel) (qSq : Real) : Real :=
  invMulDet K (scalarDispersionEffectiveKernel qSq G M)

/-- Discriminant of the normalized scalar dispersion polynomial. -/
def scalarDispersionDiscriminant
    (K G M : SymmetricTwoFieldKernel) (qSq : Real) : Real :=
  scalarDispersionTrace K G M qSq ^ 2 - 4 * scalarDispersionDet K G M qSq

/-- Larger scalar dispersion root. -/
def scalarDispersionFreqSqPlus
    (K G M : SymmetricTwoFieldKernel) (qSq : Real) : Real :=
  (scalarDispersionTrace K G M qSq +
      Real.sqrt (scalarDispersionDiscriminant K G M qSq)) / 2

/-- Smaller scalar dispersion root. -/
def scalarDispersionFreqSqMinus
    (K G M : SymmetricTwoFieldKernel) (qSq : Real) : Real :=
  (scalarDispersionTrace K G M qSq -
      Real.sqrt (scalarDispersionDiscriminant K G M qSq)) / 2

/-- Residue of the normalized scalar resolvent at the larger pole. -/
def scalarPoleResiduePlus
    (K G M : SymmetricTwoFieldKernel) (qSq : Real) : Real :=
  1 / (scalarDispersionFreqSqPlus K G M qSq - scalarDispersionFreqSqMinus K G M qSq)

/-- Residue of the normalized scalar resolvent at the smaller pole. -/
def scalarPoleResidueMinus
    (K G M : SymmetricTwoFieldKernel) (qSq : Real) : Real :=
  1 / (scalarDispersionFreqSqMinus K G M qSq - scalarDispersionFreqSqPlus K G M qSq)

/-- Scalar sector packaged from Barnes-Rivers kinetic and gradient data. -/
structure ScalarSectorData where
  kinetic : SymmetricTwoFieldKernel
  gradient : SymmetricTwoFieldKernel

/-- The scalar block extracted from isotropic Barnes-Rivers data. -/
def scalarSectorOfIsotropicData
    (kinetic gradient : IsotropicOperatorData) : ScalarSectorData :=
  { kinetic := scalarBlock kinetic
    gradient := scalarBlock gradient }

/-- Exact determinant formula for the scalar block of isotropic data. -/
theorem matrixDet_scalarBlock_eq_scalarBlockDet (data : IsotropicOperatorData) :
    matrixDet (scalarBlock data) = scalarBlockDet data := by
  simp [matrixDet, scalarBlockDet, scalarBlock]

/-- Exact trace formula for `K_s^{-1} G_s`. -/
theorem invMulTrace_eq_formula (K G : SymmetricTwoFieldKernel) :
    invMulTrace K G =
      (K.yy * G.xx + K.xx * G.yy - 2 * K.xy * G.xy) / matrixDet K := by
  rfl

/-- Exact determinant formula for `K_s^{-1} G_s`. -/
theorem invMulDet_eq_formula (K G : SymmetricTwoFieldKernel) :
    invMulDet K G = matrixDet G / matrixDet K := by
  rfl

/-- Exact scalar discriminant formula. -/
theorem scalarDiscriminant_eq_formula (K G : SymmetricTwoFieldKernel) :
    scalarDiscriminant K G = invMulTrace K G ^ 2 - 4 * invMulDet K G := by
  rfl

/-- The scalar squared speeds sum to `trace(K_s^{-1} G_s)`. -/
theorem scalarWaveSpeedSq_sum (K G : SymmetricTwoFieldKernel) :
    scalarWaveSpeedSqPlus K G + scalarWaveSpeedSqMinus K G = invMulTrace K G := by
  unfold scalarWaveSpeedSqPlus scalarWaveSpeedSqMinus
  ring

/--
When the scalar discriminant is nonnegative, the scalar squared speeds multiply
to `det(K_s^{-1} G_s)`.
-/
theorem scalarWaveSpeedSq_product
    (K G : SymmetricTwoFieldKernel) (hdisc : 0 <= scalarDiscriminant K G) :
    scalarWaveSpeedSqPlus K G * scalarWaveSpeedSqMinus K G = invMulDet K G := by
  have hsquare :
      (Real.sqrt (scalarDiscriminant K G)) ^ 2 = scalarDiscriminant K G := by
    rw [Real.sq_sqrt hdisc]
  unfold scalarWaveSpeedSqPlus scalarWaveSpeedSqMinus
  calc
    ((invMulTrace K G + Real.sqrt (scalarDiscriminant K G)) / 2) *
        ((invMulTrace K G - Real.sqrt (scalarDiscriminant K G)) / 2)
        =
      ((invMulTrace K G) ^ 2 - (Real.sqrt (scalarDiscriminant K G)) ^ 2) / 4 := by
        ring
    _ = ((invMulTrace K G) ^ 2 - scalarDiscriminant K G) / 4 := by
      rw [hsquare]
    _ = invMulDet K G := by
      unfold scalarDiscriminant
      ring

/--
Positive trace, determinant, and nonnegative discriminant imply positive scalar
squared speeds.
-/
theorem scalarWaveSpeedSq_pos_of_trace_det_discriminant
    (K G : SymmetricTwoFieldKernel)
    (htrace : 0 < invMulTrace K G)
    (hdet : 0 < invMulDet K G)
    (hdisc : 0 <= scalarDiscriminant K G) :
    0 < scalarWaveSpeedSqMinus K G /\ 0 < scalarWaveSpeedSqPlus K G := by
  have hdisc_lt : scalarDiscriminant K G < (invMulTrace K G) ^ 2 := by
    unfold scalarDiscriminant
    nlinarith
  have hsqrt_lt : Real.sqrt (scalarDiscriminant K G) < invMulTrace K G := by
    nlinarith [Real.sq_sqrt hdisc, Real.sqrt_nonneg (scalarDiscriminant K G), hdisc_lt]
  constructor
  · unfold scalarWaveSpeedSqMinus
    nlinarith
  · unfold scalarWaveSpeedSqPlus
    have hsqrt_nonneg : 0 <= Real.sqrt (scalarDiscriminant K G) := by
      exact Real.sqrt_nonneg (scalarDiscriminant K G)
    nlinarith

/--
The paper's scalar UV criterion yields positive scalar squared speeds for the
coupled scalar block.
-/
theorem scalarWaveSpeedSq_pos_of_scalarUVCriterion
    (K G : SymmetricTwoFieldKernel)
    (hcrit : scalarUVCriterion K G) :
    0 < scalarWaveSpeedSqMinus K G /\ 0 < scalarWaveSpeedSqPlus K G := by
  exact scalarWaveSpeedSq_pos_of_trace_det_discriminant K G hcrit.2.1 hcrit.2.2.1 hcrit.2.2.2

/-- Exact effective scalar kernel formula `q^2 G_s + M_s`. -/
theorem scalarDispersionEffectiveKernel_eq_formula
    (qSq : Real) (G M : SymmetricTwoFieldKernel) :
    scalarDispersionEffectiveKernel qSq G M =
      addKernel (scaleKernel qSq G) M := by
  rfl

/-- Exact determinant expansion of the effective scalar kernel. -/
theorem matrixDet_scalarDispersionEffectiveKernel_eq_formula
    (qSq : Real) (G M : SymmetricTwoFieldKernel) :
    matrixDet (scalarDispersionEffectiveKernel qSq G M) =
      qSq ^ 2 * matrixDet G + qSq * mixedDetTerm G M + matrixDet M := by
  simp [scalarDispersionEffectiveKernel, matrixDet, addKernel, scaleKernel, mixedDetTerm]
  ring

/--
Exact coefficient form of the scalar dispersion polynomial
`det[x K_s - (q^2 G_s + M_s)]`.
-/
theorem scalarDispersionPoly_eq_coeff_form
    (K G M : SymmetricTwoFieldKernel) (qSq x : Real) :
    scalarDispersionPoly K G M qSq x =
      matrixDet K * x ^ 2 -
        (K.yy * (scalarDispersionEffectiveKernel qSq G M).xx +
          K.xx * (scalarDispersionEffectiveKernel qSq G M).yy -
          2 * K.xy * (scalarDispersionEffectiveKernel qSq G M).xy) * x +
        matrixDet (scalarDispersionEffectiveKernel qSq G M) := by
  simp [scalarDispersionPoly, scalarDispersionMatrix, scalarDispersionEffectiveKernel,
    matrixDet, addKernel, scaleKernel]
  ring

/--
When all scalar mixing entries vanish, the scalar dispersion polynomial
factorizes into the two diagonal channels.
-/
theorem scalarDispersionPoly_decoupled_eq_factor
    (K G M : SymmetricTwoFieldKernel) (qSq x : Real)
    (hK : K.xy = 0) (hG : G.xy = 0) (hM : M.xy = 0) :
    scalarDispersionPoly K G M qSq x =
      (K.xx * x - (qSq * G.xx + M.xx)) *
        (K.yy * x - (qSq * G.yy + M.yy)) := by
  simp [scalarDispersionPoly, scalarDispersionMatrix, scalarDispersionEffectiveKernel,
    matrixDet, addKernel, scaleKernel, hK, hG, hM]
  ring

/-- Exact split of the scalar dispersion trace into gradient and mass pieces. -/
theorem scalarDispersionTrace_eq_qSq_mul_invMulTrace_add_mass
    (K G M : SymmetricTwoFieldKernel) (qSq : Real) :
    scalarDispersionTrace K G M qSq =
      qSq * invMulTrace K G + invMulTrace K M := by
  simp [scalarDispersionTrace, scalarDispersionEffectiveKernel, invMulTrace,
    matrixDet, addKernel, scaleKernel]
  ring

/-- Exact determinant coefficient of the normalized scalar dispersion polynomial. -/
theorem scalarDispersionDet_eq_formula
    (K G M : SymmetricTwoFieldKernel) (qSq : Real) :
    scalarDispersionDet K G M qSq =
      (qSq ^ 2 * matrixDet G + qSq * mixedDetTerm G M + matrixDet M) / matrixDet K := by
  unfold scalarDispersionDet invMulDet
  rw [matrixDet_scalarDispersionEffectiveKernel_eq_formula]

/-- The scalar dispersion roots sum to the normalized trace coefficient. -/
theorem scalarDispersionFreqSq_sum
    (K G M : SymmetricTwoFieldKernel) (qSq : Real) :
    scalarDispersionFreqSqPlus K G M qSq + scalarDispersionFreqSqMinus K G M qSq =
      scalarDispersionTrace K G M qSq := by
  unfold scalarDispersionFreqSqPlus scalarDispersionFreqSqMinus
  ring

/--
When the scalar dispersion discriminant is nonnegative, the scalar roots
multiply to the normalized determinant coefficient.
-/
theorem scalarDispersionFreqSq_product
    (K G M : SymmetricTwoFieldKernel) (qSq : Real)
    (hdisc : 0 <= scalarDispersionDiscriminant K G M qSq) :
    scalarDispersionFreqSqPlus K G M qSq *
        scalarDispersionFreqSqMinus K G M qSq =
      scalarDispersionDet K G M qSq := by
  have hsquare :
      (Real.sqrt (scalarDispersionDiscriminant K G M qSq)) ^ 2 =
        scalarDispersionDiscriminant K G M qSq := by
    rw [Real.sq_sqrt hdisc]
  unfold scalarDispersionFreqSqPlus scalarDispersionFreqSqMinus
    scalarDispersionDiscriminant
  calc
    ((scalarDispersionTrace K G M qSq +
          Real.sqrt (scalarDispersionDiscriminant K G M qSq)) / 2) *
        ((scalarDispersionTrace K G M qSq -
            Real.sqrt (scalarDispersionDiscriminant K G M qSq)) / 2)
        =
      ((scalarDispersionTrace K G M qSq) ^ 2 -
          (Real.sqrt (scalarDispersionDiscriminant K G M qSq)) ^ 2) / 4 := by
        ring
    _ = ((scalarDispersionTrace K G M qSq) ^ 2 -
          scalarDispersionDiscriminant K G M qSq) / 4 := by
      rw [hsquare]
    _ = scalarDispersionDet K G M qSq := by
      unfold scalarDispersionDiscriminant
      ring_nf

/-- Exact gap between the two scalar dispersion roots. -/
theorem scalarDispersionFreqSq_gap_eq_sqrt
    (K G M : SymmetricTwoFieldKernel) (qSq : Real) :
    scalarDispersionFreqSqPlus K G M qSq -
        scalarDispersionFreqSqMinus K G M qSq =
      Real.sqrt (scalarDispersionDiscriminant K G M qSq) := by
  unfold scalarDispersionFreqSqPlus scalarDispersionFreqSqMinus
  ring

/-- The two normalized scalar pole residues always sum to zero. -/
theorem scalarPoleResidue_sum_eq_zero
    (K G M : SymmetricTwoFieldKernel) (qSq : Real) :
    scalarPoleResiduePlus K G M qSq + scalarPoleResidueMinus K G M qSq = 0 := by
  let gap :=
    scalarDispersionFreqSqPlus K G M qSq - scalarDispersionFreqSqMinus K G M qSq
  have hminus :
      scalarDispersionFreqSqMinus K G M qSq - scalarDispersionFreqSqPlus K G M qSq = -gap := by
    simp [gap]
  have hplusDiv :
      1 / (scalarDispersionFreqSqPlus K G M qSq - scalarDispersionFreqSqMinus K G M qSq) =
        1 / gap := by
    simp [gap]
  have hminusDiv :
      1 / (scalarDispersionFreqSqMinus K G M qSq - scalarDispersionFreqSqPlus K G M qSq) =
        -(1 / gap) := by
    rw [hminus]
    simp [one_div]
  rw [scalarPoleResiduePlus, scalarPoleResidueMinus]
  rw [hplusDiv, hminusDiv]
  simp [gap]

/--
With distinct scalar poles, the weighted sum of normalized scalar residues is
exactly one.
-/
theorem scalarPoleResidue_weighted_sum_eq_one
    (K G M : SymmetricTwoFieldKernel) (qSq : Real)
    (hdisc : 0 < scalarDispersionDiscriminant K G M qSq) :
    scalarPoleResiduePlus K G M qSq * scalarDispersionFreqSqPlus K G M qSq +
      scalarPoleResidueMinus K G M qSq * scalarDispersionFreqSqMinus K G M qSq = 1 := by
  let gap :=
    scalarDispersionFreqSqPlus K G M qSq - scalarDispersionFreqSqMinus K G M qSq
  have hgap :
      gap ≠ 0 := by
    change scalarDispersionFreqSqPlus K G M qSq -
        scalarDispersionFreqSqMinus K G M qSq ≠ 0
    rw [scalarDispersionFreqSq_gap_eq_sqrt]
    exact ne_of_gt (Real.sqrt_pos.2 hdisc)
  have hminus :
      scalarDispersionFreqSqMinus K G M qSq - scalarDispersionFreqSqPlus K G M qSq = -gap := by
    simp [gap]
  have hplusDiv :
      1 / (scalarDispersionFreqSqPlus K G M qSq - scalarDispersionFreqSqMinus K G M qSq) =
        1 / gap := by
    simp [gap]
  have hminusDiv :
      1 / (scalarDispersionFreqSqMinus K G M qSq - scalarDispersionFreqSqPlus K G M qSq) =
        -(1 / gap) := by
    rw [hminus]
    simp [one_div]
  unfold scalarPoleResiduePlus scalarPoleResidueMinus
  rw [hplusDiv, hminusDiv]
  calc
    (1 / gap) * scalarDispersionFreqSqPlus K G M qSq +
        (-(1 / gap)) * scalarDispersionFreqSqMinus K G M qSq
        =
      (scalarDispersionFreqSqPlus K G M qSq - scalarDispersionFreqSqMinus K G M qSq) * (1 / gap) := by
        ring
    _ = gap * (1 / gap) := by rfl
    _ = 1 := by
      field_simp [hgap]

/-- Exact zero-mass trace formula for the scalar dispersion package. -/
theorem scalarDispersionTrace_zeroMass_eq
    (K G : SymmetricTwoFieldKernel) (qSq : Real) :
    scalarDispersionTrace K G zeroScalarKernel qSq = qSq * invMulTrace K G := by
  simp [scalarDispersionTrace, scalarDispersionEffectiveKernel, zeroScalarKernel,
    invMulTrace, matrixDet, addKernel, scaleKernel]
  ring

/-- Exact zero-mass determinant formula for the scalar dispersion package. -/
theorem scalarDispersionDet_zeroMass_eq
    (K G : SymmetricTwoFieldKernel) (qSq : Real) :
    scalarDispersionDet K G zeroScalarKernel qSq = qSq ^ 2 * invMulDet K G := by
  rw [scalarDispersionDet_eq_formula]
  simp [zeroScalarKernel, mixedDetTerm, matrixDet, invMulDet]
  ring

/-- Exact zero-mass discriminant scaling for the scalar dispersion package. -/
theorem scalarDispersionDiscriminant_zeroMass_eq
    (K G : SymmetricTwoFieldKernel) (qSq : Real) :
    scalarDispersionDiscriminant K G zeroScalarKernel qSq =
      qSq ^ 2 * scalarDiscriminant K G := by
  rw [scalarDispersionDiscriminant, scalarDispersionTrace_zeroMass_eq,
    scalarDispersionDet_zeroMass_eq, scalarDiscriminant]
  ring

/--
For nonnegative `q^2`, the zero-mass upper scalar dispersion root is exactly
`q^2` times the UV squared-speed root.
-/
theorem scalarDispersionFreqSqPlus_zeroMass_eq
    (K G : SymmetricTwoFieldKernel) (qSq : Real) (hq : 0 <= qSq) :
    scalarDispersionFreqSqPlus K G zeroScalarKernel qSq =
      qSq * scalarWaveSpeedSqPlus K G := by
  unfold scalarDispersionFreqSqPlus scalarWaveSpeedSqPlus
  rw [scalarDispersionTrace_zeroMass_eq, scalarDispersionDiscriminant_zeroMass_eq]
  have hsqrt :
      Real.sqrt (qSq ^ 2 * scalarDiscriminant K G) =
        qSq * Real.sqrt (scalarDiscriminant K G) := by
    rw [Real.sqrt_mul (show 0 <= qSq ^ 2 by positivity)]
    rw [Real.sqrt_sq hq]
  rw [hsqrt]
  ring

/--
For nonnegative `q^2`, the zero-mass lower scalar dispersion root is exactly
`q^2` times the UV squared-speed root.
-/
theorem scalarDispersionFreqSqMinus_zeroMass_eq
    (K G : SymmetricTwoFieldKernel) (qSq : Real) (hq : 0 <= qSq) :
    scalarDispersionFreqSqMinus K G zeroScalarKernel qSq =
      qSq * scalarWaveSpeedSqMinus K G := by
  unfold scalarDispersionFreqSqMinus scalarWaveSpeedSqMinus
  rw [scalarDispersionTrace_zeroMass_eq, scalarDispersionDiscriminant_zeroMass_eq]
  have hsqrt :
      Real.sqrt (qSq ^ 2 * scalarDiscriminant K G) =
        qSq * Real.sqrt (scalarDiscriminant K G) := by
    rw [Real.sqrt_mul (show 0 <= qSq ^ 2 by positivity)]
    rw [Real.sqrt_sq hq]
  rw [hsqrt]
  ring

end

end StaticSanityCheck.Perturbative
