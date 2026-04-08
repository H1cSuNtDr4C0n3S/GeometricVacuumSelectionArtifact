# WF2 Causal Traceability

This note records the paper-facing ownership split for the causal-domain
workflow `WF2`.

Scope rule:

- `WF2` owns the causal-domain content of `Paper/main.tex:270-331`, the
  de Sitter horizon-saturation claim at `697-707`, and the quasi-local
  accessibility split used again in the black-hole appendix around
  `1338-1364`.
- `WF2` closes the symmetric de Sitter/Kottler sectors actually used by the
  paper.
- `WF2` does not claim a fully general non-symmetric Lorentzian causal-curve
  library.

Status labels:

- `lean_closed`: theorem-level paper-facing claim is covered in the current
  Lean repo.
- `lean_later`: broader future theorem not yet closed in Lean.

## Paper Claim Snapshot

| Claim ID | Status | Lean coverage / note |
| --- | --- | --- |
| `MAIN-ACT-02` | `lean_later` | the fully general background-independent wording remains open; current Lean closes only the symmetric sectors used by the paper |
| `MAIN-ACT-03` | `lean_closed` | `StaticSanityCheck/Causal/Equivalence.lean`: `dSTrueLorentzianDomain_eq_staticPatch`, `dSProxyDomain_eq_trueLorentzian_of_ge`, `kottlerApparentHorizonProxyDomain_eq_boundaryClosedLorentzianSector`; `StaticSanityCheck/Causal/LorentzianReachability.lean`: `kottlerRedshiftProxyDomain_isQuasiLocalAccessibilityDomain` |
| `MAIN-ACT-04` | `lean_closed` | `StaticSanityCheck/Causal/DeSitterDomain.lean`: `dSProxyDomain_eq_horizon_of_ge`, `leafAverage_tendsto_horizon` |
| `MAIN-VAC-04` | `lean_closed` | `StaticSanityCheck/Causal/DeSitterDomain.lean`: `dSProxyDomain_eq_horizon_of_ge`, `leafAverage_tendsto_horizon`; `StaticSanityCheck/Causal/Equivalence.lean`: `dSTrueLorentzianDomain_eq_staticPatch` |
| `MAIN-APPBH-01` | `lean_closed` | `StaticSanityCheck/Causal/LorentzianReachability.lean`: `kottlerRedshiftProxyDomain_isQuasiLocalAccessibilityDomain`; `StaticSanityCheck/Causal/KottlerDomain.lean`: `kottlerRedshiftProxyDomain_eq_Icc_of_parameters` |

## Module Ownership

| Module | Role in `WF2` |
| --- | --- |
| `StaticSanityCheck/Causal/Leaves.lean` | abstract leaf labels, families, and subdomains |
| `StaticSanityCheck/Causal/Indicator.lean` | indicator-function layer for `chi_theta` |
| `StaticSanityCheck/Causal/ProxyDomains.lean` | generic Euclidean proxy families |
| `StaticSanityCheck/Causal/DeSitterDomain.lean` | de Sitter proxy family, `I0`, `I1`, `leafAverage`, and horizon saturation |
| `StaticSanityCheck/Causal/KottlerDomain.lean` | Kottler potential, proxy families, roots/interval structure |
| `StaticSanityCheck/Causal/Reachability.lean` | operational and ambient-path reachability layers |
| `StaticSanityCheck/Causal/LorentzianReachability.lean` | minimal static-metric Lorentzian layer and quasi-local accessibility classification |
| `StaticSanityCheck/Causal/Equivalence.lean` | proxy-to-operational / ambient / Lorentzian bridge theorems |
| `StaticSanityCheck/Causal/BridgeToLegacy.lean` | compatibility back to the older de Sitter artifact |

## What Is Now Theorem-Level In Lean

- de Sitter proxy-domain well-posedness and finite-radius horizon saturation;
- Kottler parameter-to-roots and finite-interval proxy theorems;
- de Sitter operational and ambient-path bridges back to the proxy domain;
- Kottler operational and ambient-path bridges back to the proxy domain under
  the covered parameter assumptions;
- the theorem-level split between:
  - true Lorentzian interior statements,
  - apparent-horizon boundary criteria,
  - broader quasi-local accessibility-functional families;
- the classification of redshift-threshold domains as quasi-local
  accessibility functionals rather than literal Lorentzian domains.

## What Is Still Open

- the fully general non-symmetric Lorentzian causal-curve formalization;
- a background-independent causal-reachability library suitable for arbitrary
  ambient spacetimes;
- any claim that the current radial/symmetric Lorentzian layer already covers
  the general wording of `D_Theta` without sector restrictions.

## Conservative Closure Decision

`WF2` is closed in the paper-faithful symmetric scope.

Reason:

- the de Sitter and Kottler sectors used by the paper now have theorem-level
  proxy, operational, ambient-path, and minimal Lorentzian ownership where
  appropriate;
- the de Sitter horizon-bounded causal-domain and saturation story is
  theorem-level in Lean;
- the Kottler apparent-horizon versus redshift-threshold split is theorem-level
  in Lean;
- the only remaining gap is the broader fully general causal-curve library,
  which is future work rather than a blocker for the symmetric-sector claims
  actually used by the manuscript.
