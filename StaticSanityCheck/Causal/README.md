# Causal

## Purpose

This folder formalizes the leafwise domain side of the paper, starting from
proxy domains and progressively upgrading them through operational reachability,
ambient-path reachability, and finally a theorem-level split between minimal
symmetric Lorentzian causal domains and the broader quasi-local accessibility
class explicitly allowed by the paper.

The net result of `WF2` is that the covered symmetric sectors are no longer
proxy-only. The repository now distinguishes clearly between:

- true Lorentzian causal-domain statements in the symmetric static sectors;
- boundary criteria such as the apparent-horizon closure;
- broader quasi-local accessibility-functional families such as redshift
  thresholds.

## Relation To The Paper

This block formalizes the causal-domain content of:

- the `Leafwise geometric constraint` section of `Paper/main.tex`;
- the `Causal IR domain prescription`;
- the appendix discussion of quasi-local accessibility functionals
  `D_theta(alpha) = { x | A_theta(x) >= alpha }`;
- the Kottler proxy pair
  `D_theta^red = { r | f(r;M,H) >= z2 }` and
  `D_theta^AH = { r | f(r;M,H) >= 0 }`.

In the current Lean scope, `WF2` is closed for the paper-faithful symmetric
sectors. What is not attempted here is a fully general non-symmetric
Lorentzian causal-curve library.

## Module Map

- `Leaves.lean`
  Abstract leaf labels, leaf families, and leaf subdomains.
- `Indicator.lean`
  The indicator `chi_theta` modelled as `domainIndicator`, with basic
  measurability/nonnegativity lemmas.
- `ProxyDomains.lean`
  Generic Euclidean proxy families `ballDomain` and `cappedBallDomain`.
- `DeSitterDomain.lean`
  The de Sitter proxy family `dSProxyDomain`, its normalization integrals
  `I0`, `I1`, `leafAverage`, and horizon saturation theorems.
- `KottlerDomain.lean`
  The Kottler potential `kottlerPotential`, redshift and apparent-horizon
  proxies, peak-radius machinery, and parameter-to-roots / finite-interval
  theorems.
- `Reachability.lean`
  Operational reachability and ambient-path reachability layers.
- `LorentzianReachability.lean`
  Minimal static-metric Lorentzian interior/reachability objects plus the
  classification predicate `IsQuasiLocalAccessibilityDomain`.
- `Equivalence.lean`
  Bridge theorems between proxy, operational, ambient-path, and Lorentzian
  domain notions.
- `BridgeToLegacy.lean`
  Compatibility results back to the older `DeSitterWellPosed` namespace.

## Main Definitions

Important definitions in this folder include:

- `LeafLabel`, `Leaf`, `LeafFamily`, `leafSubdomain`
- `domainIndicator`
- `ballDomain`, `cappedBallDomain`
- `dSHorizonRadius`, `dSProxyDomain`, `I0`, `I1`, `leafAverage`
- `kottlerPotential`
- `kottlerRedshiftProxyDomain`
- `kottlerApparentHorizonProxyDomain`
- `openAccessibilitySet`
- `positiveClosedAccessibilitySet`
- `originSegmentReachable`
- `intervalReachable`
- `ambientPathReachableWithin`
- `radialLorentzInteriorSet`
- `originRadialLorentzReachable`
- `intervalRadialLorentzReachable`
- `IsQuasiLocalAccessibilityDomain`
- `dSOperationalDomain`
- `dSAmbientCausalDomain`
- `dSTrueLorentzianDomain`
- `kottlerOperationalDomain`
- `kottlerAmbientCausalDomain`
- `kottlerTrueLorentzianDomain`

## Main Theorems

Core theorem-level outputs are:

- `dSProxyDomain_eq_horizon_of_ge`
- `leafAverage_tendsto_horizon`
  De Sitter proxy well-posedness and saturation.
- `exists_kottlerRedshift_roots_around_peak_of_parameters`
- `kottlerRedshiftProxyDomain_eq_Icc_of_parameters`
  Kottler finite-interval theorem under explicit parameter assumptions.
- `dSOperationalDomain_eq_proxyDomain`
- `dSAmbientCausalDomain_eq_proxyDomain`
  Proxy-to-reachability bridges in de Sitter.
- `kottlerAmbientCausalDomain_eq_proxy_of_parameters`
- `kottlerOperationalDomain_eq_proxy_of_parameters`
  Proxy-to-reachability bridges in Kottler.
- `dSTrueLorentzianDomain_eq_staticPatch`
- `dSProxyDomain_eq_trueLorentzian_of_ge`
- `dSAmbientCausalDomain_eq_trueLorentzian_of_ge`
  De Sitter true-Lorentzian closure in the symmetric static patch.
- `kottlerTrueLorentzianDomain_eq_Ioo_of_parameters`
  Kottler strict Lorentzian interior `f > 0`.
- `kottlerApparentHorizonProxyDomain_eq_boundaryClosedLorentzianSector`
  Exact split between Lorentzian interior and apparent-horizon boundary
  criterion.
- `kottlerRedshiftProxyDomain_isQuasiLocalAccessibilityDomain`
- `kottlerApparentHorizonProxyDomain_isQuasiLocalAccessibilityDomain`
  Theorem-level classification of the broader accessibility-functional class.
- `dSProxyDomain_eq_legacy`
- `leafAverage_eq_legacy`
  Compatibility with the earlier artifact.

## Techniques Used

- Set-theoretic domain definitions rather than full spacetime manifold objects.
- Measure-theoretic well-posedness for `I0`, `I1`, and normalized averages in
  the de Sitter proxy family.
- One-dimensional reduction of the Kottler problem to explicit root/peak
  structure for `f(r;M,H)`.
- Operational reachability via segment/interval predicates.
- Ambient-path reachability via existence of continuous path witnesses inside an
  accessibility region.
- Minimal static-metric Lorentzian layer driven by the sign of the metric
  function `f(r)`.
- Explicit theorem-level separation between:
  - Lorentzian interior,
  - boundary-closed criteria,
  - quasi-local accessibility-functional families.

## Internal Logical Workflow

The causal workflow is:

1. define abstract leaves and indicator functions;
2. define generic proxy-domain infrastructure;
3. build the de Sitter proxy and prove its horizon saturation and average
   well-posedness;
4. define the Kottler potential and proxy families;
5. prove the Kottler peak/radius/root structure and interval theorems;
6. add operational reachability domains;
7. add ambient-path domains and prove proxy equivalences;
8. add the minimal Lorentzian layer tied to the static metric function;
9. split theorem-level statements into:
   - true Lorentzian causal domain,
   - boundary criterion,
   - broader accessibility-functional class;
10. keep legacy compatibility explicit.

This is the logical sequence later worth condensing in the paper narrative.

## What Is Already Closed

- `WF2` is closed in the paper-faithful symmetric sectors.
- De Sitter now has theorem-level proxy, operational, ambient-path, and minimal
  Lorentzian domain layers, with the expected horizon saturation.
- Kottler now has:
  - finite-interval proxy theorems,
  - operational and ambient-path bridges,
  - a theorem-level split between strict Lorentzian interior `f > 0` and the
    boundary-closed apparent-horizon criterion `f >= 0`.
- The redshift-threshold family `z2 > 0` is no longer left ambiguous: it is
  classified as part of the broader quasi-local accessibility-functional class.

## What Is Still Open

- There is still no fully general non-symmetric Lorentzian causal-curve
  formalization for arbitrary ambient spacetimes.
- The current Lorentzian layer is intentionally symmetric-sector specific and
  radial.
- A background-independent causal-reachability library remains future work and
  would belong to a broader extension, not to the already closed paper-facing
  `WF2` scope.

## How To Cite This Block In main.tex

Useful paper-editing phrasing from this folder is:

- Lean now certifies the de Sitter proxy-domain layer, its finite-radius
  saturation, and the well-posedness of the normalized averages used later.
- Lean now certifies the Kottler parameter-to-roots and finite-interval
  structure for the proxy domains used in the manuscript.
- In the covered symmetric sectors, Lean now distinguishes theorem-level:
  - true Lorentzian causal domains,
  - apparent-horizon boundary criteria,
  - and broader quasi-local accessibility-functional domains.
- The remaining future work is the fully general non-symmetric Lorentzian
  causal-curve formalization, not the symmetric-sector architecture actually
  used by the paper.
