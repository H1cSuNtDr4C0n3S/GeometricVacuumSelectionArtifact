# WF3 Variational Traceability

This note closes the paper-faithful scope of `WF3` by mapping the
`Paper/Variational_Derivation` notebooks to their Lean coverage status.

Scope rule:

- `WF3` owns the non-local variational backbone, the bulk/boundary split, the
  shape-derivative packages, the `lambda`/metric/Theta channels, the IR bound,
  and the paper-facing Noether/Bianchi identity at theorem level.
- Concrete homogeneous FRW minisuperspace instantiations belong to `WF4`, even
  when they are produced inside the `Variational_Derivation` notebook chain.
- Pure numerical spot checks remain external by design and do not block `WF3`
  closure.

Status labels:

- `lean_closed`: theorem-level content covered in the current Lean repo.
- `wf4_owned`: concrete homogeneous/cosmological instantiation owned by `WF4`.
- `external_numeric`: numerical or machine-precision validation kept external.
- `external_support`: symbolic support/internal operator expansion not used as a
  standalone paper theorem claim once the corresponding structural theorem is in
  Lean.

## Notebook Mapping

| Notebooks | Status | Lean coverage / owner |
| --- | --- | --- |
| `00_Variational_Seed` | `lean_closed` | [`ConstraintVariation.lean`](/c:/lean/StaticSanityCheck/StaticSanityCheck/Variational/ConstraintVariation.lean), [`Action.lean`](/c:/lean/StaticSanityCheck/StaticSanityCheck/Variational/Action.lean), [`LambdaChannel.lean`](/c:/lean/StaticSanityCheck/StaticSanityCheck/Variational/LambdaChannel.lean) |
| `01_Ratio_FirstVariation` | `lean_closed` | [`RatioVariation.lean`](/c:/lean/StaticSanityCheck/StaticSanityCheck/Variational/RatioVariation.lean) |
| `02_Constraint_FirstVariation` | `lean_closed` | [`ConstraintVariation.lean`](/c:/lean/StaticSanityCheck/StaticSanityCheck/Variational/ConstraintVariation.lean), [`Action.lean`](/c:/lean/StaticSanityCheck/StaticSanityCheck/Variational/Action.lean) |
| `03_Theta_ChainRule` | `lean_closed` | absorbed into the theorem-level Theta/action packaging in [`Action.lean`](/c:/lean/StaticSanityCheck/StaticSanityCheck/Variational/Action.lean) and [`ThetaChannel.lean`](/c:/lean/StaticSanityCheck/StaticSanityCheck/Variational/ThetaChannel.lean) |
| `04_Ratio_Kernel_Form` | `lean_closed` | [`RatioVariation.lean`](/c:/lean/StaticSanityCheck/StaticSanityCheck/Variational/RatioVariation.lean) |
| `05_Metric_Variation_Spherical` | `lean_closed` | [`K2Bridge.lean`](/c:/lean/StaticSanityCheck/StaticSanityCheck/Geometry/K2Bridge.lean), [`K2General.lean`](/c:/lean/StaticSanityCheck/StaticSanityCheck/K2General.lean), [`MinkowskiLinearTilt.lean`](/c:/lean/StaticSanityCheck/StaticSanityCheck/MinkowskiLinearTilt.lean), [`DeSitterPG.lean`](/c:/lean/StaticSanityCheck/StaticSanityCheck/DeSitterPG.lean), [`DeSitterPG_FromGeneral.lean`](/c:/lean/StaticSanityCheck/StaticSanityCheck/DeSitterPG_FromGeneral.lean) |
| `06_SecondOrder_EL_Identity` | `lean_closed` | theorem-level second-order boundary/shape package in [`ShapeDerivative.lean`](/c:/lean/StaticSanityCheck/StaticSanityCheck/Variational/ShapeDerivative.lean) |
| `07_K2_Psi_Variation_Numeric` | `external_numeric` | numerical spot check only |
| `08_K2_Psi_EL_Operator` | `external_support` | symbolic operator expansion not cited as a standalone theorem in `Paper/main.tex`; supporting external algebra around the already formalized `K^2` structure |
| `09_Metric_Kernels_AB_Numeric` | `external_numeric` | numerical spot check only |
| `10_Full_Proxy_EOM_Operators` | `external_support` | symbolic proxy-operator assembly subsumed, at paper-claim level, by [`MetricChannel.lean`](/c:/lean/StaticSanityCheck/StaticSanityCheck/Variational/MetricChannel.lean) and [`ThetaChannel.lean`](/c:/lean/StaticSanityCheck/StaticSanityCheck/Variational/ThetaChannel.lean) |
| `11_Full_Proxy_Variational_Checks` | `external_numeric` | numerical consistency check only |
| `12_Finite_Domain_Ratio_Variation` | `lean_closed` | [`RatioVariation.lean`](/c:/lean/StaticSanityCheck/StaticSanityCheck/Variational/RatioVariation.lean), [`ShapeDerivative.lean`](/c:/lean/StaticSanityCheck/StaticSanityCheck/Variational/ShapeDerivative.lean) |
| `13_IR_Flow_Minkowski_DeSitter` | `lean_closed` | [`RatioVariation.lean`](/c:/lean/StaticSanityCheck/StaticSanityCheck/Variational/RatioVariation.lean), [`IRDominance.lean`](/c:/lean/StaticSanityCheck/StaticSanityCheck/IRDominance.lean), [`DeSitterDomain.lean`](/c:/lean/StaticSanityCheck/StaticSanityCheck/Causal/DeSitterDomain.lean) |
| `14_Constraint_Finite_Domain_Boundary` | `lean_closed` | [`ConstraintVariation.lean`](/c:/lean/StaticSanityCheck/StaticSanityCheck/Variational/ConstraintVariation.lean), [`ShapeDerivative.lean`](/c:/lean/StaticSanityCheck/StaticSanityCheck/Variational/ShapeDerivative.lean), [`Action.lean`](/c:/lean/StaticSanityCheck/StaticSanityCheck/Variational/Action.lean) |
| `15_FRW_K2_Leafwise_Average` | `wf4_owned` | homogeneous FRW instantiation belongs to `WF4` |
| `16_FRW_Minisuperspace_EOM` | `wf4_owned` | concrete FRW minisuperspace EOM belong to `WF4` |
| `17_FRW_Linearized_Constraint_Channel` | `wf4_owned` | cosmological linearized constraint channel belongs to `WF4` |
| `18_deSitter_Constraint_Propagation` | `wf4_owned` | homogeneous de Sitter minisuperspace propagation belongs to `WF4` |
| `19_FRW_Linearized_Full_EOM_Reduction` | `wf4_owned` | FRW linearized reduction belongs to `WF4` |
| `20_Minisuperspace_Noether_Bianchi_Identity` | `lean_closed` | theorem-level paper-facing identity in [`Noether.lean`](/c:/lean/StaticSanityCheck/StaticSanityCheck/Variational/Noether.lean); concrete FRW instantiation remains `WF4` |
| `21_FRW_Curvature_Minisuperspace_EOM` | `wf4_owned` | curved FRW minisuperspace belongs to `WF4` |
| `22_FRW_Curvature_Noether_Identity` | `wf4_owned` | curved FRW Noether instantiation belongs to `WF4` |
| `23_Covariant_Causal_Domain_Variation` | `lean_closed` | [`LeafFunctionals.lean`](/c:/lean/StaticSanityCheck/StaticSanityCheck/Variational/LeafFunctionals.lean), [`ShapeDerivative.lean`](/c:/lean/StaticSanityCheck/StaticSanityCheck/Variational/ShapeDerivative.lean), [`ConstraintVariation.lean`](/c:/lean/StaticSanityCheck/StaticSanityCheck/Variational/ConstraintVariation.lean) |
| `24_Covariant_Boundary_Shape_Derivative` | `lean_closed` | [`ShapeDerivative.lean`](/c:/lean/StaticSanityCheck/StaticSanityCheck/Variational/ShapeDerivative.lean) |
| `25_Covariant_Nonlocal_Action_Variation` | `lean_closed` | [`Action.lean`](/c:/lean/StaticSanityCheck/StaticSanityCheck/Variational/Action.lean), [`ConstraintVariation.lean`](/c:/lean/StaticSanityCheck/StaticSanityCheck/Variational/ConstraintVariation.lean), [`RatioVariation.lean`](/c:/lean/StaticSanityCheck/StaticSanityCheck/Variational/RatioVariation.lean) |
| `26_Covariant_General_EOM_Channels` | `lean_closed` | [`LambdaChannel.lean`](/c:/lean/StaticSanityCheck/StaticSanityCheck/Variational/LambdaChannel.lean), [`MetricChannel.lean`](/c:/lean/StaticSanityCheck/StaticSanityCheck/Variational/MetricChannel.lean), [`ThetaChannel.lean`](/c:/lean/StaticSanityCheck/StaticSanityCheck/Variational/ThetaChannel.lean), [`Noether.lean`](/c:/lean/StaticSanityCheck/StaticSanityCheck/Variational/Noether.lean) |

## Closure Statement

For paper-faithful scope, `WF3` is closed once the notebook chain is read as:

- non-FRW variational backbone and covariant EOM structure:
  `00-14`, `20`, `23-26`;
- pure numerical validation:
  `07`, `09`, `11`;
- external symbolic support/internal operator expansion that does not introduce
  an additional standalone paper theorem claim once the structural theorem is in
  Lean:
  `08`, `10`;
- concrete homogeneous FRW/cosmological instantiations moved to `WF4`:
  `15-19`, `21-22`.

Under this scope split, the Mathematica pipeline is no longer the primary
symbolic certification path for `WF3`; it remains supporting evidence for
numerical checks, long symbolic expansions, and the FRW instantiations that
belong to `WF4`.
