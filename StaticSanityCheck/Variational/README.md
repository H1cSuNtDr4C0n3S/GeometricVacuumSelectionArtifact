# Variational

## Purpose

This folder formalizes the non-FRW variational backbone of the model at theorem
level. The modules package abstract leafwise functionals `I0`, `I1`,
`Q = I1 / I0`, the constrained non-local action with `lambda(theta)`, exact
bulk/boundary decompositions, first- and second-order shape/indicator data,
paper-facing metric and Theta channel packages, the pure `lambda` channel, and
the minisuperspace Noether/Bianchi identity reused later in the FRW discussion.

The folder is intentionally abstract. It does not attempt a full
manifold/distribution library, and it does not own the concrete homogeneous FRW
minisuperspace instantiations.

## Relation To The Paper

This block covers the variational content behind the leafwise constraint, the
covariant bulk/boundary split summarized around the non-local action and the
appendix covariant-variation formulas, and the off-shell identity cited in the
homogeneous FRW paragraph. In the current repo state, `WF3` is closed in the
paper-faithful non-FRW scope.

The exact closure split is recorded in
`StaticSanityCheck/Docs/WF3_VARIATIONAL_TRACEABILITY.md`:

- notebooks `00-14`, `20`, and `23-26` are theorem-level closed in Lean for
  `WF3`;
- notebooks `07`, `09`, `11` remain external numeric spot checks;
- notebooks `08`, `10` remain external symbolic support rather than standalone
  paper theorems;
- notebooks `15-19`, `21-22` are concrete FRW minisuperspace instantiations and
  belong to `WF4`, not this folder.

One adjacent `WF3` theorem file sits outside this folder:
`StaticSanityCheck/IRDominance.lean` carries the explicit normalized-channel IR
suppression estimate used in the paper-facing closure decision.

## Module Map

- `LeafFunctionals.lean`
  Abstracts leafwise `I0`, `I1`, `Q`, `I1 - K0^2 I0`, and the basic
  `FirstVariationSplit`.
- `RatioVariation.lean`
  Proves the first-variation formula for `Q`, the bulk/boundary split for
  `delta Q`, and the normalized mismatch bound behind IR suppression.
- `ShapeDerivative.lean`
  Packages first-order and second-order shape data, covariant indicator data,
  and the bridge from density-level bulk/boundary formulas to
  `FirstVariationSplit`.
- `Action.lean`
  Defines the non-local action
  `integral lambda(theta) (I1 - K0^2 I0)` and its first variation.
- `ConstraintVariation.lean`
  Specializes the action variation to the constrained boundary mismatch and
  covariant indicator density formulas.
- `LambdaChannel.lean`
  Isolates the pure `lambda`-variation channel and proves that the residual is
  exactly the constrained functional.
- `MetricChannel.lean`
  Packages the bulk metric kernel, the shape-derived boundary kernel, the
  effective non-local stress-tensor structure, and the residual/equation form
  of the metric channel.
- `ThetaChannel.lean`
  Packages the bulk Theta kernel, the shape-derived boundary source, and the
  residual/equation form of the scalar channel.
- `Noether.lean`
  Encodes the off-shell minisuperspace reparametrization identity used later in
  the FRW discussion.

## Main Definitions

- `LeafFunctionals`, `Q`, `constraintFunctional`, `FirstVariationSplit`
- `deltaQ`, `deltaQBulk`, `deltaQBoundary`, `normalizedChannelMismatch`
- `FirstOrderShapeVariation`, `SecondOrderShapeVariation`,
  `CovariantIndicatorFirstVariation`
- `deltaConstraintBoundary`, `deltaConstraintBulk`, `deltaConstraint`,
  `nonlocalAction`, `nonlocalActionFirstVariation`
- `boundaryConstraintInjection`, `inducedConstraintBoundary`,
  `deltaConstraintDensity`
- `lambdaChannelResidual`, `pureLambdaVariation`, `zeroGeometricVariation`
- `MetricChannelBulkData`, `MetricChannelData`, `ThetaStressTensorData`,
  `thetaStressTensor`, `effectiveBulkMetricKernel`,
  `effectiveBoundaryMetricKernel`, `metricChannelResidual`
- `ThetaChannelSourceData`, `deltaConstraintThetaKernel`,
  `scalarChannelResidual`
- `MinisuperspaceNoetherData`, `minisuperspaceEulerCore`,
  `minisuperspaceBoundaryCharge`, `minisuperspaceNoetherIdentityLHS`

## Main Theorems

- `deltaQ_eq_ratio_formula`, `deltaQ_eq_bulk_add_boundary`,
  `deltaQBoundary_eq_injection_formula`
- `deltaQBoundary_eq_boundaryDensityFormula_of_covariantIndicator`,
  `deltaQBoundary_eq_compact_of_firstOrderShapeVariation`
- `indicatorSecondBoundaryConstraint_eq_sigma_mul_boundaryMismatch_add_xi_sq_mul_boundaryMismatchPrime`
- `deltaConstraint_eq_bulk_add_boundary`,
  `deltaConstraint_eq_densityVariation_of_covariantIndicator`
- `nonlocalActionFirstVariation_eq_lambda_bulk_boundary`
- `lambdaChannelResidual_eq_constraintFunctional`,
  `pureLambdaVariation_eq_integral_residual_of_unitProbe`
- `deltaMuMetricDensity_eq_neg_half_mul_mu_mul_h`
- `deltaConstraintBulkMetricDensity_eq_neg_half_mul_chi_mu_effectiveKernel`
- `thetaStressTensor_eq_alpha_mul_gradThetaTensor_sub_half_metricTensor_mul_X`
- `nonlocalMetricResponseIntegrand_eq_lambda_totalMetricKernel`
- `nonlocalMetricResponse_eq_bulkFormula_add_shapeBoundary`
- `metricChannelEquation_iff_residual_eq_zero`
- `deltaConstraintThetaKernel_eq_bulk_add_boundary`
- `nonlocalScalarSource_eq_integral_lambda_deltaConstraintThetaKernel`
- `scalarChannelResidual_eq_alpha_boxTheta_add_bulk_boundary`
- `scalarChannelEquation_iff_residual_eq_zero`
- `minisuperspaceNoetherIdentity_eq_zero_of_reparametrizationInvariance`

## Techniques Used

- Abstract theorem-level packaging instead of a full manifold-level or
  distribution-theoretic formalization.
- Exact bulk/boundary bookkeeping via `FirstVariationSplit` and covariant
  indicator density data.
- First-order and second-order shape-variation packages that keep the paper's
  `delta(boundary)` and `delta'(boundary)` structure explicit without
  overclaiming a general distribution library.
- Measure-theoretic integral packaging for the non-local action and integrated
  channel responses.
- Residual-first packaging of the metric and Theta equations, so the paper
  formulas appear as exact algebraic theorems.
- Coefficient-level handling of time-reparametrization to isolate the off-shell
  Noether/Bianchi identity.

## Internal Logical Workflow

1. `LeafFunctionals.lean` defines the abstract leafwise numerator/denominator
   data and the constrained combination.
2. `RatioVariation.lean` proves the exact first-variation formula for `Q` and
   isolates the bulk/boundary mismatch structure.
3. `ShapeDerivative.lean` upgrades that algebra to first-order and second-order
   shape data and to the covariant indicator-density package.
4. `Action.lean` packages the constrained non-local action and its first
   variation.
5. `ConstraintVariation.lean` specializes the action variation to the boundary
   mismatch `b1 - K0^2 b0` and the covariant density-level constrained
   variation.
6. `LambdaChannel.lean` extracts the pure `lambda` channel
   `I1 - K0^2 I0 = 0`.
7. `MetricChannel.lean` and `ThetaChannel.lean` package the paper-facing
   non-local metric kernel and scalar source, each with explicit bulk and
   shape-derived boundary pieces.
8. `Noether.lean` packages the abstract minisuperspace reparametrization
   identity reused in the FRW paragraph of `Paper/main.tex`.
9. The explicit normalized IR-suppression estimate used in the `WF3` closure
   call then lives in `StaticSanityCheck/IRDominance.lean`, outside this folder
   but inside the same theorem-level block.

## What Is Already Closed

- The folder closes the theorem-level non-FRW variational scaffold cited by the
  paper: `I0`, `I1`, `Q`, constrained action variation, shape/boundary
  packaging, `lambda`/metric/Theta channels, and the paper-facing
  Noether/Bianchi identity.
- `WF3` is closed in the paper-faithful non-FRW scope when this folder is read
  together with `StaticSanityCheck/IRDominance.lean` and the geometry/causal
  support files referenced in the traceability note.
- The external Mathematica notebooks are no longer the primary certification
  path for these non-FRW claims.

## What Is Still External Or Open

- Pure numerical spot checks remain external by design: notebooks `07`, `09`,
  `11`.
- Long symbolic operator expansions remain external support rather than
  standalone Lean theorem claims: notebooks `08`, `10`.
- Concrete homogeneous FRW minisuperspace instantiations belong to
  `StaticSanityCheck/Cosmology/`, not this folder: notebooks `15-19`, `21-22`.
- This folder does not claim a full manifold-level causal-domain or
  distribution-theoretic implementation; it packages the paper's theorem-level
  variational structure only.

## How To Cite This Block In main.tex

- Lean now certifies the abstract leafwise variational backbone of the
  non-local constraint: `I0`, `I1`, `Q = I1 / I0`, and the exact bulk/boundary
  splitting of the constrained first variation.
- Lean now certifies the paper-facing `lambda`, metric, and Theta channel
  packages, including the shape-derived boundary terms used in the covariant
  formulation.
- Lean now certifies the minisuperspace Noether/Bianchi identity used in the
  FRW discussion, while the concrete FRW hard/soft instantiations are
  formalized separately in `StaticSanityCheck/Cosmology/`.
