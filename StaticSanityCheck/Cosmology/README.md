# Cosmology

## Purpose

This folder formalizes the homogeneous FRW block of the paper. It packages the
homogeneous minisuperspace reduction, the hard constraint branch, the
barotropic hard-branch check, the linearized hard-branch freeze/no-drift
statements, the effective soft closure, the complete soft minisuperspace-EOM
witness, and the hard/soft bridge formulas.

## Relation To The Paper

This block covers the homogeneous cosmology material in `Paper/main.tex`,
especially the FRW minisuperspace consistency paragraph, the barotropic
hard-branch discussion, and the effective soft-closure paragraph. In the
current repo state, `WF4` is closed in the paper-faithful homogeneous FRW
theorem-level scope.

The exact notebook-to-Lean ownership split is recorded in
`StaticSanityCheck/Docs/WF4_COSMOLOGY_TRACEABILITY.md`. That note is the source
of truth for what counts as:

- hard-branch symbolic content already closed in Lean;
- soft-branch symbolic content already closed in Lean;
- theorem-level hard/soft bridge content already closed in Lean;
- external numeric support such as Planck/DESI anchors, scans, and residual
  tables.

One paper-facing ingredient is reused from outside this folder:
`StaticSanityCheck/Variational/Noether.lean` contains the abstract off-shell
Noether/Bianchi identity cited in the FRW paragraph, while the concrete
homogeneous FRW identities and branch packages live here.

## Module Map

- `FRWBasic.lean`
  Defines the homogeneous minisuperspace data, `H^2`, `K^2`, `I0`, `I1`, and
  `Q`.
- `HardConstraint.lean`
  Defines the hard residual and proves the de Sitter selection rule
  `H^2 = K0^2 / 3`.
- `BarotropicMatter.lean`
  Adds the barotropic matter term and proves that on the hard branch matter is
  absorbed into `lambda(t)` rather than reopening a generic `H(t)`.
- `LinearizedConstraint.lean`
  Packages the hard-branch linearized freeze relation, the de Sitter channel
  residuals, and the no-drift propagation results.
- `SoftClosure.lean`
  Defines the effective soft residual
  `3 H^2 - K0^2 = sigma / a^3`, the exact soft Hubble law, the LCDM-like
  rewrite, and the symbolic `w_eff(a)` package.
- `SoftEOMConsistency.lean`
  Proves the complete minisuperspace-EOM soft-branch witness:
  `EaSoft = 0`, `ENSoft = 0`, `ElamSoft = sigma`,
  `softConstraintResidual = 0`.
- `EraBridge.lean`
  Bridges the generic multiplier formula to the hard and soft branches, proves
  the zero-`sigma` hard/soft limit, and packages the exact transition-scale
  formulas.

## Main Definitions

- `FRWMinisuperspaceData`, `hubbleSq`, `homogeneousK2`, `homogeneousI0`,
  `homogeneousI1`, `homogeneousQ`
- `hardConstraintResidual`, `onHardBranch`
- `barotropicDensity`, `barotropicMatterLagrangianTerm`,
  `deSitterBarotropicDensity`, `deSitterHardBranchReducedLapseResidual`,
  `deSitterHardBranchLambdaProfile`
- `frwConstraintZerothOrderResidual`, `frwConstraintFirstOrderResidual`,
  `linearizedHardBranchResidual`, `deSitterVacuumLambdaValue`,
  `deSitterScaleFactorChannelResidual`, `deSitterLapseChannelResidual`,
  `deSitterConstraintChannelResidual`
- `softConstraintResidual`, `onSoftClosureBranch`, `softBranchHubbleSq`,
  `softBranchHubbleSqAtOne`, `softOmegaM0`, `softOmegaLambda0`,
  `softBranchEffectiveEOS`
- `softBranchHubbleDot`, `softScaleFactorChannelResidual`,
  `softLapseChannelResidual`, `softMultiplierChannelValue`,
  `softClosureBranchWitness`
- `genericMultiplierFormula`, `hardBranchLambdaProfile`,
  `hardBranchGenericMultiplier`, `softBranchMultiplierProfile`,
  `softBranchTransitionScale`

## Main Theorems

- `homogeneousK2_eq_three_mul_hubbleSq`, `homogeneousQ_eq_three_mul_hubbleSq`
- `hardConstraintResidual_eq_zero_iff_hubbleSq_eq_K0sq_div_three`,
  `hardBranch_selects_deSitterRate`
- `barotropicMatterLagrangianTerm_eq_minus_rho0_mul_a_negThreeW_mul_N`
- `hardBranchHubbleSq_eq_K0sq_div_three_independent_of_barotropicParameters`
- `deSitterHardBranchReducedLapseResidual_eq_zero_iff_lambda_eq_profile`
- `deriv_deSitterHardBranchLambdaProfile`,
  `deriv_deSitterHardBranchLambdaProfile_eq_zero_of_w_eq_neg_one`
- `barotropicMatter_is_encoded_in_lambda_not_hubble_on_hardBranch`
- `uDot_eq_zero_of_cosmicGauge_of_linearizedHardBranchResidual_eq_zero`
- `deSitterConstraintChannels_vanish`,
  `deSitterConstraintChannels_propagate_without_drift`
- `softConstraintResidual_eq_zero_iff_hubbleSq_eq_softBranchHubbleSq`
- `softBranchHubbleSq_eq_LCDMLike`
- `softBranchEffectiveEOSFromHubbleSq_eq_closedForm`
- `softBranchEffectiveEOS_strictAntiOn_Ioi`,
  `softBranchEffectiveEOS_eq_neg_one_half_iff`
- `softClosureCompleteEOMSolution`
- `softClosure_selects_evolvingRate`
- `genericMultiplierFormula_eq_softBranchMultiplierProfile_of_onSoftClosureBranch`
- `hardBranch_is_zeroSigma_soft_limit`
- `softBranchTransitionScale_satisfies_transitionCondition`
- `softBranchEffectiveEOS_eq_neg_one_half_at_transitionScale`

## Techniques Used

- Minimal algebraic FRW minisuperspace packaging instead of a full spacetime
  cosmology library.
- Residual-first theorem statements that mirror the paper/notebook quantities
  `Ea`, `EN`, `Elam`, the freeze relation, and the no-drift package.
- Exact symbolic separation between hard-branch, soft-branch, and bridge
  statements.
- Reuse of the abstract Noether identity from the variational block rather than
  duplicating that proof in FRW-specific files.
- Explicit separation between theorem-level symbolic content and external
  numeric support.

## Internal Logical Workflow

1. `FRWBasic.lean` defines the homogeneous FRW data and proves
   `K^2 = 3 H^2`, `I1 = K^2 I0`, and `Q = 3 H^2`.
2. `HardConstraint.lean` turns the homogeneous residual into the hard branch
   selection rule `H^2 = K0^2 / 3`.
3. `BarotropicMatter.lean` adds matter, proves the hard branch still fixes the
   Hubble rate, and solves the lapse channel for `lambda(t)`.
4. `LinearizedConstraint.lean` linearizes the hard branch, proves the cosmic
   gauge freeze relation, and packages de Sitter channel consistency and
   no-drift propagation.
5. `SoftClosure.lean` defines the effective soft closure
   `3 H^2 - K0^2 = sigma / a^3`, derives the exact evolving `H^2(a)` law, the
   LCDM-like rewrite, and the symbolic `w_eff(a)` formulas.
6. `SoftEOMConsistency.lean` proves the complete soft-branch witness with
   `EaSoft = 0`, `ENSoft = 0`, `ElamSoft = sigma`, and
   `softConstraintResidual = 0`.
7. `EraBridge.lean` connects the generic multiplier formula to the hard and
   soft branches, proves the zero-`sigma` hard/soft limit, and packages the
   exact transition-scale statements.
8. When citing the FRW paragraph of `Paper/main.tex`, the off-shell
   Noether/Bianchi identity is reused from `StaticSanityCheck/Variational/Noether.lean`.

## What Is Already Closed

- Hard-branch symbolic results are theorem-level in Lean:
  `FRWBasic.lean`, `HardConstraint.lean`, and `LinearizedConstraint.lean`.
- Hard-branch barotropic symbolic results are theorem-level in Lean:
  `BarotropicMatter.lean`.
- Soft-branch symbolic results are theorem-level in Lean:
  `SoftClosure.lean` and `SoftEOMConsistency.lean`.
- Theorem-level hard/soft bridge results are in Lean:
  `EraBridge.lean`, together with the reused off-shell identity in
  `StaticSanityCheck/Variational/Noether.lean`.
- `WF4` is therefore closed in the paper-faithful homogeneous FRW theorem-level
  scope, exactly as audited in
  `StaticSanityCheck/Docs/WF4_COSMOLOGY_TRACEABILITY.md`.

## What Is Still External Or Open

- Planck/DESI ingestion and checksum validation remain external numeric support
  by design.
- Broad parameter scans, benchmark transition matching, and machine-precision
  residual logs remain external numeric support by design.
- `Paper/Variational_Derivation/19` remains external symbolic support rather
  than a missing theorem-level blocker.
- `Paper/Variational_Derivation/21-22` are curved-FRW supplementary extensions
  and are not claimed here as paper-faithful `WF4` theorem coverage.
- The paper still does not claim a derivation of the soft closure from the full
  finite-domain/causal dynamics, and this README does not overclaim one.

## How To Cite This Block In main.tex

- Lean now certifies the homogeneous FRW identities `K^2 = 3 H^2`,
  `Q = 3 H^2`, and the hard selection rule `H^2 = K0^2 / 3`.
- Lean now certifies that on the hard barotropic branch matter is absorbed into
  the leafwise multiplier `lambda(t)` rather than reopening a generic `H(t)`.
- Lean now certifies the symbolic soft branch
  `3 H^2 - K0^2 = sigma / a^3`, the exact LCDM-like rewrite, the closed-form
  `w_eff(a)`, and the complete soft minisuperspace-EOM witness.
- Planck/DESI anchoring, parameter scans, and residual tables should still be
  cited as external numeric support rather than Lean theorems.
