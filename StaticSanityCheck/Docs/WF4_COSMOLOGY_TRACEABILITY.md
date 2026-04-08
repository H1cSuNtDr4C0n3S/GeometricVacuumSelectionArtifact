# WF4 Cosmology Traceability

This note audits the current `WF4` cosmology coverage against the paper-facing
homogeneous FRW block and the supplementary notebook chains that feed it.

Scope rule:

- `WF4` owns the homogeneous FRW minisuperspace material cited in
  `Paper/main.tex:850-913`.
- The abstract minisuperspace Noether/Bianchi identity remains owned by `WF3`
  in `StaticSanityCheck/Variational/Noether.lean`, but it is part of the
  `WF4` traceability story because `Paper/main.tex:863-869` reuses it in the
  FRW block.
- Numerical scans, Planck/DESI anchoring, checksum validation, and
  machine-precision residual tables remain external by design.

Status labels:

- `lean_closed`: the paper-facing symbolic/theorem-level claim is covered in the
  current Lean repo.
- `external_support`: supporting external algebra, search packaging, or summary
  material still used around the Lean theorem package, but not itself the main
  unresolved paper theorem.
- `external_numeric`: parameter scans, benchmark matching, residual logs, or
  other numeric validation kept outside Lean by design.
- `out_of_scope`: supplementary material not used as a paper-faithful `WF4`
  theorem claim.

## Paper Claim Snapshot

`Paper/main.tex:850-869` is now theorem-level covered in the paper-faithful
hard-branch symbolic scope:

- `K^2 = 3 (\dot a / (a N))^2` and `Q = K^2`:
  `homogeneousK2_eq_three_mul_hubbleSq`,
  `homogeneousQ_eq_three_mul_hubbleSq`.
- hard selection rule `H^2 = K0^2 / 3`:
  `hardBranch_selects_deSitterRate`.
- hard-branch minisuperspace channel consistency / no drift:
  `deSitterConstraintChannels_vanish`,
  `deSitterConstraintChannels_propagate_without_drift`.
- frozen linear scalar channel in cosmic gauge:
  `uDot_eq_zero_of_cosmicGauge_of_linearizedHardBranchResidual_eq_zero`.
- off-shell minisuperspace Noether/Bianchi identity reused from `WF3`:
  `minisuperspaceNoetherIdentity_eq_zero_of_reparametrizationInvariance`.

`Paper/main.tex:874-899` is theorem-level covered for the hard-branch
barotropic check:

- barotropic density and matter term:
  `barotropicMatterLagrangianTerm_eq_minus_rho0_mul_a_negThreeW_mul_N`.
- hard branch still fixes `H^2 = K0^2 / 3`:
  `hardBranchHubbleSq_eq_K0sq_div_three_independent_of_barotropicParameters`.
- de Sitter hard-branch multiplier profile and derivative:
  `deSitterHardBranchReducedLapseResidual_eq_zero_iff_lambda_eq_profile`,
  `deriv_deSitterHardBranchLambdaProfile`,
  `deriv_deSitterHardBranchLambdaProfile_eq_zero_of_w_eq_neg_one`.
- structural matter-in-`lambda` statement:
  `barotropicMatter_is_encoded_in_lambda_not_hubble_on_hardBranch`.

`Paper/main.tex:902-913` is now theorem-level covered in the paper-faithful
symbolic scope:

- exact soft-closure identities, the LCDM-like rewrite, the exact
  `w_eff(a)` formula, symbolic positivity/monotonicity, the zero-`sigma`
  hard/soft bridge, the exact cube-root transition anchor, and the theorem-level
  soft complete-minisuperspace-EOM package are in Lean.
- the specific paper-facing statement that the effective soft closure admits an
  evolving solution in the complete minisuperspace EOM is now discharged by
  `StaticSanityCheck/Cosmology/SoftEOMConsistency.lean`.
- broad parameter-scan robustness and benchmark transition matching remain
  external numeric evidence by design.

## Notebook Mapping

### `Paper/Variational_Derivation`

| Notebook | Status | Lean coverage / note |
| --- | --- | --- |
| `15_FRW_K2_Leafwise_Average` | `lean_closed` | `StaticSanityCheck/Cosmology/FRWBasic.lean`, `StaticSanityCheck/Cosmology/HardConstraint.lean` |
| `16_FRW_Minisuperspace_EOM` | `lean_closed` | hard-branch FRW consistency is covered by `StaticSanityCheck/Cosmology/LinearizedConstraint.lean`; the off-shell identity reused in the paper is in `StaticSanityCheck/Variational/Noether.lean` |
| `17_FRW_Linearized_Constraint_Channel` | `lean_closed` | `frwConstraintFirstOrderResidual_eq_zero_iff_uDot_eq_H_mul_n`, `uDot_eq_zero_of_cosmicGauge_of_linearizedHardBranchResidual_eq_zero` in `StaticSanityCheck/Cosmology/LinearizedConstraint.lean` |
| `18_deSitter_Constraint_Propagation` | `lean_closed` | `deSitterConstraintChannels_vanish`, `deSitterConstraintChannels_propagate_without_drift` in `StaticSanityCheck/Cosmology/LinearizedConstraint.lean` |
| `19_FRW_Linearized_Full_EOM_Reduction` | `external_support` | exact elimination rules and reduced linearized packaging remain in the notebook chain; the paper-facing freeze/no-drift claims are already covered by notebooks `17-18` plus `StaticSanityCheck/Variational/Noether.lean` |
| `21_FRW_Curvature_Minisuperspace_EOM` | `out_of_scope` | curved-FRW supplementary extension not cited in `Paper/main.tex` as a `WF4` paper theorem claim |
| `22_FRW_Curvature_Noether_Identity` | `out_of_scope` | curved-FRW supplementary extension not cited in `Paper/main.tex` as a `WF4` paper theorem claim |

### `Paper/Barotropic_Cosmology_Study`

| Notebook | Status | Lean coverage / note |
| --- | --- | --- |
| `00_Barotropic_Hard_Constraint_Consistency` | `lean_closed` | `StaticSanityCheck/Cosmology/BarotropicMatter.lean` and `StaticSanityCheck/Cosmology/HardConstraint.lean`; residual logs stay external numeric support |

### `Paper/Cosmological_Eras_Study`

| Notebook | Status | Lean coverage / note |
| --- | --- | --- |
| `06_Complete_EOM_With_Matter_Selfconsistent_Branch_Search` | `lean_closed` | the hard-branch symbolic core is covered by `StaticSanityCheck/Cosmology/HardConstraint.lean`, `StaticSanityCheck/Cosmology/BarotropicMatter.lean`, and `StaticSanityCheck/Cosmology/LinearizedConstraint.lean`; search packaging and residual tables remain external |
| `07_Complete_EOM_Soft_Closure_Evolving_Branch_Test` | `lean_closed` | `StaticSanityCheck/Cosmology/SoftClosure.lean` and `StaticSanityCheck/Cosmology/SoftEOMConsistency.lean` cover the exact soft residual, `H^2(a)`, `w_eff(a)`, and the complete-EOM soft-branch package `EaSoft = 0`, `ENSoft = 0`, `ElamSoft = sigma`, `softConstraintResidual = 0` |
| `08_Paper_Ready_Hard_Soft_EOM_Bridge_Test` | `lean_closed` | `StaticSanityCheck/Cosmology/EraBridge.lean` and `StaticSanityCheck/Cosmology/SoftEOMConsistency.lean` cover the generic multiplier formula, hard/soft symbolic bridge, LCDM-like rewrite, exact transition condition, and the paper-facing soft complete-EOM bridge narrative |
| `09_Complete_EOM_Soft_Branch_Parameter_Robustness_Test` | `external_numeric` | exact symbolic pieces are in `StaticSanityCheck/Cosmology/SoftClosure.lean` and `StaticSanityCheck/Cosmology/EraBridge.lean`, but broad parameter scans and benchmark transition matching remain external by design |
| `10_Pipeline_06_09_Appendix_Ready_Summary_Test` | `external_support` | appendix-ready aggregate only; no new independent theorem beyond the already split `06-09` content |
| `11_Section_Closure_Referee_Ready_Test` | `external_support` | closure artifact aggregating already split claims; exact transition-anchor content is in Lean, but scan-backed anti-fine-tuning packaging remains external |

## What Is Now In Lean

The current repo already certifies the following `WF4` symbolic core:

- homogeneous FRW `K^2`, `I0`, `I1`, `Q`, and the hard de Sitter selection rule;
- hard-branch de Sitter minisuperspace channel consistency, no-drift
  propagation, and the frozen linear scalar channel in cosmic gauge;
- hard-branch barotropic matter absorption into `lambda(t)` with the explicit
  multiplier profile and derivative;
- the effective soft closure identity
  `3 H^2 - K0^2 = sigma / a^3` together with
  `H^2(a) = K0^2 / 3 + sigma / (3 a^3)`;
- the LCDM-like rewrite with exact `Omega_m0`, `Omega_L0`;
- the exact effective equation of state `w_eff(a)` and its symbolic monotonic /
  positivity package;
- the soft complete-minisuperspace-EOM solution package
  `EaSoft = 0`, `ENSoft = 0`, `ElamSoft = sigma`, and
  `softConstraintResidual = 0`;
- the exact hard/soft zero-`sigma` bridge;
- the exact transition anchor
  `aTransition = (sigma / K0^2)^(1/3)` and the theorem
  `w_eff(aTransition) = -1/2`.

## What Remains External By Design

- Planck/DESI ingestion and checksum validation;
- machine-precision residual logs;
- broad parameter scans and robustness tables;
- benchmark transition matching used as a data-facing anchor;
- a derivation of the soft closure from the full finite-domain / causal
  dynamics, which the paper itself explicitly says is not yet available.

## Closure Decision

`WF4` is now closed in the paper-faithful homogeneous FRW theorem-level scope.

Reason:

- the hard-branch symbolic package is theorem-level in Lean;
- the barotropic hard-branch package is theorem-level in Lean;
- the exact symbolic soft-branch identities, bridge formulas, symbolic
  robustness package, and transition anchor are theorem-level in Lean;
- the former blocker at `Paper/main.tex:904-905` is now discharged by the
  soft complete-minisuperspace-EOM theorem package in
  `StaticSanityCheck/Cosmology/SoftEOMConsistency.lean`.

The honest split is therefore:

- `WF4` is closed for the paper-faithful symbolic/theorem-level cosmology
  claims;
- Planck/DESI anchoring, parameter scans, residual tables, and any derivation
  of the soft closure from full finite-domain dynamics remain external by
  design rather than `WF4` blockers.
