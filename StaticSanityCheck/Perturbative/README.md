# Perturbative

## Purpose

This folder formalizes the perturbative algebraic backbone of the paper at
theorem level. It packages the normalized second variation, the abstract and
first-principles quadratic non-local kernel, the Barnes-Rivers projector layer,
the closed-form isotropic inverse operator, the frozen-scalar reduction, the
covariant-to-spin coefficient package, the explicit ADM-style metric / Theta
mode dictionary, and the symbolic tensor/vector/scalar dispersion algebra.

The folder is intentionally algebraic. It does not try to turn Lean into a
numerical perturbation scanner, a BRST library, or a UV-completion framework.

## Relation To The Paper

This block covers the perturbative material of `Paper/main.tex:920-949`,
especially the normalized second-variation appendix `app:secondvar` and the
isotropic Barnes-Rivers appendix `app:BR`, together with the theorem-level part
of `Paper/Perturbative_Spectrum_Study`.

The exact notebook-to-Lean ownership split is recorded in
`StaticSanityCheck/Docs/WF5_PERTURBATIVE_TRACEABILITY.md`. In the current repo
state, `WF5` is closed in the paper-faithful perturbative algebraic scope.

## Module Map

- `SecondVariation.lean`
  Defines the exact normalized-channel second-variation quantities `q1`, `q2`,
  their branch formulas, and conservative `O(1 / I0)` suppression bounds.
- `QuadraticKernel.lean`
  Packages the two-field quadratic non-local kernel and the first-principles
  bridge from the supplementary `a,b,A,B` variables into that kernel.
- `BarnesRivers.lean`
  Defines the Barnes-Rivers projector basis, the scalar block, the isotropic
  operator package, and the key projector identities.
- `Inversion.lean`
  Gives the closed-form isotropic inverse operator and the left/right inverse
  theorems under the paper non-degeneracy hypotheses.
- `FrozenScalar.lean`
  Packages the frozen-scalar auxiliary solution, reduced kinetic/gradient
  formulas, UV gradient formula, and positivity criteria.
- `SpinCoefficients.lean`
  Packages the covariant-to-spin coefficient formulas, the total coefficient
  identity, the explicit ADM metric / Theta mode dictionary, and the bridge
  into the quadratic-kernel layer.
- `Stability.lean`
  Packages tensor/vector/scalar stability criteria, dispersion formulas,
  scalar-block trace/determinant/discriminant identities, and pole residues.

## Main Definitions

Important definitions in this folder include:

- `q1`, `q2`, `q1Mismatch`, `q2Mismatch`
- `SymmetricTwoFieldKernel`, `QuadraticKernelInput`, `FirstPrinciplesABInput`
- `nonlocalQuadraticKernel`, `nonlocalQuadraticKernelOfABBridge`
- `spin2Projector`, `spin1Projector`, `scalarSProjector`, `scalarWProjector`,
  `scalarSWProjector`, `scalarWSProjector`, `identityOperator`
- `scalarBlock`, `scalarBlockDet`, `toOperator`, `inverseOperator`
- `FrozenScalarData`, `auxiliarySolution`, `reducedKinetic`,
  `reducedGradient`, `uvReducedGradient`
- `CovariantSpinData`, `tensorCoeff`, `vectorCoeff`, `scalarSCoeff`,
  `scalarWCoeff`, `scalarMixCoeff`
- `MetricThetaModeDictionary`, `metricThetaMMode`, `metricThetaCMode`,
  `metricThetaPMode`, `metricThetaK0`, `metricThetaK2Kernel`
- `phaseSpeedSq`, `ghostFree`, `gradientStable`, `stable`,
  `scalarDispersionPoly`, `scalarDispersionFreqSqPlus`,
  `scalarDispersionFreqSqMinus`

## Main Theorems

Representative theorem-level outputs now landed here:

- `q1_eq_q1_exact`, `q2_eq_q2_exact`
- `q1_eq_branch_formula`, `q2_eq_branch_formula`
- `norm_q1_le_const_div_I0_of_norm_mismatch_le`,
  `norm_q2_le_const_div_I0_of_norm_mismatch_le`
- `q2_eq_eval_nonlocalQuadraticKernel`,
  `q2_eq_eval_nonlocalQuadraticKernel_ofABBridge`
- `scaled_nonlocalQuadraticKernel_eq_leading_add_subleading_over_I0`
- `spin2Projector_mul_spin2Projector`,
  `spin1Projector_mul_spin1Projector`,
  `identityOperator_eq_projectorSum`,
  `toOperator_eq_BR_decomp`
- `toOperator_mul_inverseOperator_eq_identity`,
  `inverseOperator_mul_toOperator_eq_identity`
- `auxiliarySolution_eq_piRule`,
  `reducedKinetic_eq_schurRatio`,
  `reducedGradient_eq_schurRatio`,
  `uvReducedGradient_eq_ratio`
- `tensorCoeff_eq_covariantFormula`,
  `vectorCoeff_eq_covariantFormula`,
  `scalarMixCoeff_eq_covariantFormula`,
  `totalGaugeFixedOperator_eq_sum`
- `metricThetaMMode_eq_formula`,
  `metricThetaCMode_eq_formula`,
  `metricThetaPMode_eq_formula`,
  `metricThetaK2Kernel_eq_formula`
- `tensorMassiveChannel_dispersionFreqSq_eq_formula`,
  `vectorMassiveChannel_dispersionFreqSq_eq_formula`
- `scalarDispersionPoly_eq_coeff_form`,
  `scalarDispersionFreqSqPlus_zeroMass_eq`,
  `scalarDispersionFreqSqMinus_zeroMass_eq`,
  `scalarPoleResidue_sum_eq_zero`,
  `scalarPoleResidue_weighted_sum_eq_one`

## Techniques Used

- Exact algebraic packaging rather than a numerical perturbation workflow.
- Two-field symmetric kernels as the common interface between second variation,
  first-principles `a,b,A,B` inputs, and the final spin-projector language.
- Barnes-Rivers projector algebra to isolate the tensor/vector sectors and the
  scalar block without overclaiming a full covariant gauge-fixing derivation.
- Residual-first and coefficient-first formulations, so the paper's symbolic
  formulas appear as exact Lean theorems.
- Explicit separation between theorem-level symbolic closure and external EFT or
  benchmark numerics.

## Conservative Closure Decision

`WF5` is now closed in the paper-faithful perturbative algebraic scope.

Reason:

- the normalized second-variation backbone is theorem-level in Lean;
- the abstract and first-principles quadratic-kernel layers are theorem-level
  in Lean;
- the Barnes-Rivers projector and isotropic inversion package is theorem-level
  in Lean;
- the frozen-scalar elimination and the covariant-to-spin / ADM dictionary
  package are theorem-level in Lean;
- the tensor/vector/scalar dispersion algebra and residue package is theorem-
  level in Lean;
- the remaining non-Lean material is already external by design rather than a
  missing perturbative theorem blocker.

## What Is Covered Theorem-Level

- the exact `q1` / `q2` second-variation identities and branch formulas;
- the `O(1 / I0)` suppression package for normalized perturbative channels;
- the abstract and first-principles quadratic non-local kernel;
- the Barnes-Rivers projector basis, scalar block, and determinant package;
- the closed-form isotropic inverse operator;
- the frozen-scalar reduction formulas and positivity criteria;
- the covariant-to-spin coefficient map and explicit metric / Theta ADM mode
  dictionary;
- the symbolic tensor/vector/scalar dispersion algebra, including scalar roots
  and residue identities.

## What Stays External By Design

- the fully explicit gauge-fixing derivation behind the theorem-level
  coefficient package;
- EFT validity windows, strong-coupling proxies, and benchmark cutoffs;
- BRST / Faddeev-Popov gauge-independence proofs of physical residues;
- UV completion;
- observational cosmological perturbation pipelines and scan-heavy outputs.

More specifically:

- notebook `14_Full4D_Covariant_GaugeFixed_Coefficients` is only partially
  theorem-level in Lean: the coefficient package and total operator identity
  are landed, while an end-to-end explicit gauge-fixing derivation remains
  external support;
- notebook `15_EFT_Validity_Scales_Proxy` remains `external_numeric` by
  design.

## How To Cite This Block In main.tex

- Lean now certifies the normalized second-variation backbone of the
  perturbative appendix, including exact `q1` / `q2` formulas and conservative
  `O(1 / I0)` suppression statements.
- Lean now certifies the first-principles `a,b,A,B` bridge into the quadratic
  non-local kernel used by the perturbative package.
- Lean now certifies the isotropic Barnes-Rivers projector and inversion layer,
  together with the explicit symbolic tensor/vector/scalar dispersion algebra.
