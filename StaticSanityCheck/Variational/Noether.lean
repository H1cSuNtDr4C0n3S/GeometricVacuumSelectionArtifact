import Mathlib.Tactic

namespace StaticSanityCheck.Variational

set_option autoImplicit false
noncomputable section

/--
Abstract minisuperspace data for the paper FRW residual identity
`eq:Noether_identity`.

The package stays intentionally local to the `(a, N, lambda)` reduction used in
the manuscript: it only records the three Euler-Lagrange residuals, the
corresponding first time derivatives, and the total-derivative pieces coming
from the reparametrization charges `N * E_N` and `lambda * E_lambda`.
-/
structure MinisuperspaceNoetherData where
  Ea : Real
  EN : Real
  Elambda : Real
  aDot : Real
  N : Real
  NDot : Real
  lambdaVal : Real
  lambdaDot : Real
  dDtNE_N : Real
  dDtLambdaElambda : Real

/--
Coefficient pair in the minisuperspace reparametrization variation.

The paper formulas separate the probe `xi` from its first derivative `xiDot`,
so the same two-slot packaging is used on both the Euler-Lagrange side and the
boundary side.
-/
structure ReparametrizationCoefficientPair where
  xiCoeff : Real
  xiDotCoeff : Real

/-- Evaluate a coefficient pair on a probe `(xi, xiDot)`. -/
def applyReparametrizationCoefficientPair
    (C : ReparametrizationCoefficientPair) (xi xiDot : Real) : Real :=
  xi * C.xiCoeff + xiDot * C.xiDotCoeff

/--
The Euler-Lagrange part of the infinitesimal reparametrization variation.

This is the coefficient of the probe `xi` appearing in the paper Noether
combination `E_a a_dot + E_N N_dot + E_lambda lambda_dot`.
-/
def minisuperspaceEulerCore (M : MinisuperspaceNoetherData) : Real :=
  M.Ea * M.aDot + M.EN * M.NDot + M.Elambda * M.lambdaDot

/--
Reparametrization charge multiplying `xiDot`.

For the paper residual structure this is exactly `N E_N + lambda E_lambda`.
-/
def minisuperspaceBoundaryCharge (M : MinisuperspaceNoetherData) : Real :=
  M.N * M.EN + M.lambdaVal * M.Elambda

/--
Time derivative of the minisuperspace reparametrization charge.

This packages the paper combination `d/dt (N E_N) + d/dt (lambda E_lambda)`.
-/
def minisuperspaceBoundaryChargeDeriv (M : MinisuperspaceNoetherData) : Real :=
  M.dDtNE_N + M.dDtLambdaElambda

/--
Left-hand side of the minisuperspace Noether/Bianchi identity from
paper equation `eq:Noether_identity`.
-/
def minisuperspaceNoetherIdentityLHS (M : MinisuperspaceNoetherData) : Real :=
  minisuperspaceEulerCore M - minisuperspaceBoundaryChargeDeriv M

/--
Coefficient-level Euler-Lagrange decomposition of the infinitesimal
time-reparametrization variation.
-/
def reparametrizationVariationCoefficients
    (M : MinisuperspaceNoetherData) : ReparametrizationCoefficientPair where
  xiCoeff := minisuperspaceEulerCore M
  xiDotCoeff := minisuperspaceBoundaryCharge M

/--
Coefficient-level boundary decomposition of the infinitesimal
time-reparametrization variation.
-/
def reparametrizationBoundaryCoefficients
    (M : MinisuperspaceNoetherData) : ReparametrizationCoefficientPair where
  xiCoeff := minisuperspaceBoundaryChargeDeriv M
  xiDotCoeff := minisuperspaceBoundaryCharge M

/--
Coefficient-level mismatch between the Euler-Lagrange variation and the pure
boundary term.

The `xiDot` coefficient vanishes identically, so the full mismatch is carried
entirely by the `xi` coefficient `eq:Noether_identity`.
-/
def reparametrizationMismatchCoefficients
    (M : MinisuperspaceNoetherData) : ReparametrizationCoefficientPair where
  xiCoeff := minisuperspaceNoetherIdentityLHS M
  xiDotCoeff := 0

/--
Euler-Lagrange form of the infinitesimal time-reparametrization variation.

The `xiDot` coefficient is the usual reparametrization charge
`N E_N + lambda E_lambda`.
-/
def reparametrizationVariationDensity
    (M : MinisuperspaceNoetherData) (xi xiDot : Real) : Real :=
  applyReparametrizationCoefficientPair (reparametrizationVariationCoefficients M) xi xiDot

/--
Boundary-term form of the infinitesimal time-reparametrization variation.

This is the coefficient-level expansion of the total derivative
`d/dt [ xi (N E_N + lambda E_lambda) ]`.
-/
def reparametrizationBoundaryDensity
    (M : MinisuperspaceNoetherData) (xi xiDot : Real) : Real :=
  applyReparametrizationCoefficientPair (reparametrizationBoundaryCoefficients M) xi xiDot

/-- Exact paper-style formula for the reparametrization charge. -/
theorem minisuperspaceBoundaryCharge_eq_N_mul_EN_add_lambda_mul_Elambda
    (M : MinisuperspaceNoetherData) :
    minisuperspaceBoundaryCharge M = M.N * M.EN + M.lambdaVal * M.Elambda := by
  rfl

/-- Exact paper-style formula for the derivative of the reparametrization charge. -/
theorem minisuperspaceBoundaryChargeDeriv_eq_dDtNE_N_add_dDtLambdaElambda
    (M : MinisuperspaceNoetherData) :
    minisuperspaceBoundaryChargeDeriv M = M.dDtNE_N + M.dDtLambdaElambda := by
  rfl

/--
Exact paper-form expression for the minisuperspace Noether/Bianchi combination.
-/
theorem minisuperspaceNoetherIdentityLHS_eq_paperFormula
    (M : MinisuperspaceNoetherData) :
    minisuperspaceNoetherIdentityLHS M =
      M.Ea * M.aDot + M.EN * M.NDot + M.Elambda * M.lambdaDot -
        M.dDtNE_N - M.dDtLambdaElambda := by
  unfold minisuperspaceNoetherIdentityLHS minisuperspaceEulerCore
    minisuperspaceBoundaryChargeDeriv
  ring

/-- Exact coefficient-level form of the Euler-Lagrange reparametrization variation. -/
theorem reparametrizationVariationDensity_eq_xi_mul_core_add_xiDot_mul_charge
    (M : MinisuperspaceNoetherData) (xi xiDot : Real) :
    reparametrizationVariationDensity M xi xiDot =
      xi * minisuperspaceEulerCore M + xiDot * minisuperspaceBoundaryCharge M := by
  rfl

/-- Exact coefficient-level form of the boundary reparametrization variation. -/
theorem reparametrizationBoundaryDensity_eq_xi_mul_chargeDeriv_add_xiDot_mul_charge
    (M : MinisuperspaceNoetherData) (xi xiDot : Real) :
    reparametrizationBoundaryDensity M xi xiDot =
      xi * minisuperspaceBoundaryChargeDeriv M + xiDot * minisuperspaceBoundaryCharge M := by
  rfl

/-- The `xiDot` coefficient matches on the Euler-Lagrange and boundary sides. -/
theorem reparametrizationXiDotCoefficient_eq_on_variation_and_boundary
    (M : MinisuperspaceNoetherData) :
    (reparametrizationVariationCoefficients M).xiDotCoeff =
      (reparametrizationBoundaryCoefficients M).xiDotCoeff := by
  rfl

/--
The variation-minus-boundary mismatch is carried entirely by the `xi`
coefficient, namely the paper Noether identity.
-/
theorem reparametrizationMismatchCoefficients_eq_noetherIdentity_and_zero
    (M : MinisuperspaceNoetherData) :
    reparametrizationMismatchCoefficients M =
      { xiCoeff := minisuperspaceNoetherIdentityLHS M, xiDotCoeff := 0 } := by
  rfl

/--
Exact coefficient separation of the minisuperspace reparametrization mismatch.

This is the key run-2 tightening: the `xiDot` coefficient cancels canonically,
so the whole mismatch is exactly `xi * eq:Noether_identity`.
-/
theorem reparametrizationVariationDensity_sub_boundaryDensity_eq_xi_mul_noetherIdentity
    (M : MinisuperspaceNoetherData) (xi xiDot : Real) :
    reparametrizationVariationDensity M xi xiDot -
        reparametrizationBoundaryDensity M xi xiDot =
      xi * minisuperspaceNoetherIdentityLHS M := by
  unfold reparametrizationVariationDensity reparametrizationBoundaryDensity
    applyReparametrizationCoefficientPair reparametrizationVariationCoefficients
    reparametrizationBoundaryCoefficients minisuperspaceNoetherIdentityLHS
    minisuperspaceEulerCore minisuperspaceBoundaryCharge
    minisuperspaceBoundaryChargeDeriv
  ring

/--
Coefficient-level reformulation of reparametrization closure.

Once the canonical `xiDot` cancellation is exposed, equality between the
variation and boundary densities is equivalent to the vanishing of
`xi * eq:Noether_identity`.
-/
theorem reparametrizationVariationDensity_eq_boundaryDensity_iff_xi_mul_noetherIdentity_eq_zero
    (M : MinisuperspaceNoetherData) (xi xiDot : Real) :
    reparametrizationVariationDensity M xi xiDot =
        reparametrizationBoundaryDensity M xi xiDot ↔
      xi * minisuperspaceNoetherIdentityLHS M = 0 := by
  constructor
  · intro hEq
    rw [← reparametrizationVariationDensity_sub_boundaryDensity_eq_xi_mul_noetherIdentity
      (M := M) (xi := xi) (xiDot := xiDot)]
    linarith
  · intro hZero
    rw [← sub_eq_zero]
    rw [reparametrizationVariationDensity_sub_boundaryDensity_eq_xi_mul_noetherIdentity
      (M := M) (xi := xi) (xiDot := xiDot)]
    exact hZero

/--
The paper Noether identity follows from a single non-degenerate probe.

This is strictly weaker than the old "for all probes" hypothesis: once the
variation is decomposed into `xi` and `xiDot`, any probe with `xi != 0`
suffices.
-/
theorem minisuperspaceNoetherIdentity_eq_zero_of_reparametrizationClosure
    (M : MinisuperspaceNoetherData) (xi xiDot : Real)
    (hClosure :
      reparametrizationVariationDensity M xi xiDot =
        reparametrizationBoundaryDensity M xi xiDot)
    (hXi : xi ≠ 0) :
    minisuperspaceNoetherIdentityLHS M = 0 := by
  have hMul :
      xi * minisuperspaceNoetherIdentityLHS M = 0 := by
    exact (reparametrizationVariationDensity_eq_boundaryDensity_iff_xi_mul_noetherIdentity_eq_zero
      (M := M) (xi := xi) (xiDot := xiDot)).mp hClosure
  exact (mul_eq_zero.mp hMul).resolve_left hXi

/--
Unit-probe extraction of the paper Noether identity.

Evaluating the reparametrization variation at `xi = 1`, `xiDot = 0` isolates
the coefficient of `xi`, which is exactly the combination appearing in
`eq:Noether_identity`.
-/
theorem minisuperspaceNoetherIdentity_eq_zero_of_unitReparametrization
    (M : MinisuperspaceNoetherData)
    (hUnit :
      reparametrizationVariationDensity M 1 0 =
        reparametrizationBoundaryDensity M 1 0) :
    minisuperspaceNoetherIdentityLHS M = 0 := by
  exact minisuperspaceNoetherIdentity_eq_zero_of_reparametrizationClosure
    (M := M) (xi := 1) (xiDot := 0) (hClosure := hUnit) (hXi := one_ne_zero)

/--
Off-shell minisuperspace Noether/Bianchi identity from time-reparametrization
invariance.

If the infinitesimal variation agrees with a pure boundary term for every
choice of probe `xi` and its first derivative `xiDot`, then the exact paper
identity

`E_a a_dot + E_N N_dot + E_lambda lambda_dot
 - d/dt (N E_N) - d/dt (lambda E_lambda) = 0`

holds pointwise.
-/
theorem minisuperspaceNoetherIdentity_eq_zero_of_reparametrizationInvariance
    (M : MinisuperspaceNoetherData)
    (hInv :
      ∀ xi xiDot : Real,
        reparametrizationVariationDensity M xi xiDot =
          reparametrizationBoundaryDensity M xi xiDot) :
    minisuperspaceNoetherIdentityLHS M = 0 := by
  exact minisuperspaceNoetherIdentity_eq_zero_of_unitReparametrization
    (M := M) (hUnit := hInv 1 0)

end

end StaticSanityCheck.Variational
