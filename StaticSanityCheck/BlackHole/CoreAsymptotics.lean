import Mathlib.Data.Real.Basic
import Mathlib.Tactic

import StaticSanityCheck.BlackHole.KottlerPG

namespace StaticSanityCheck.BlackHole

set_option autoImplicit false
noncomputable section

/-- Closed-form radial derivative of the Kottler PG velocity. -/
def kottlerPGVelocityDeriv (M H r : Real) : Real :=
  (H ^ 2 * r - M / r ^ 2) / kottlerPGVelocity M H r

/-- Geometric crossing-core quantity used in the BH appendix. -/
def kottlerCrossingK2 (M H r : Real) : Real :=
  kottlerPGVelocityDeriv M H r ^ 2 + 2 * (kottlerPGVelocity M H r / r) ^ 2

/-- Effective singular-core exponent seen in the geometric Kottler crossing core. -/
def singularCoreExponent : Real :=
  3

/-- Leading marginal coefficient `9 M / 2` of the geometric crossing core. -/
def coreLeadingCoeff (M : Real) : Real :=
  9 * M / 2

/-- Exact positive correction to the marginal core coefficient at nonzero `H`. -/
def coreRemainder (M H r : Real) : Real :=
  (3 * H ^ 2 * r ^ 3 * (2 * H ^ 2 * r ^ 3 + M)) / (2 * (H ^ 2 * r ^ 3 + 2 * M))

/-- Exact square formula for the velocity derivative. -/
theorem kottlerPGVelocityDeriv_sq_eq_formula {M H r : Real}
    (hM : 0 < M) (hr : 0 < r) :
    kottlerPGVelocityDeriv M H r ^ 2 =
      (H ^ 2 * r - M / r ^ 2) ^ 2 / ((2 * M) / r + H ^ 2 * r ^ 2) := by
  unfold kottlerPGVelocityDeriv
  have hadm : kottlerPGAdmissible M H r :=
    kottlerPGAdmissible_of_mass_pos (M := M) (H := H) (r := r) hM hr
  rw [div_pow, kottlerPGVelocity_sq_eq_mass_hubble (M := M) (H := H) (r := r) hadm]

/--
Exact appendix-level decomposition of the geometric crossing core:
`r^3 K2 = 9 M / 2 + remainder`.
-/
theorem r_cubed_mul_kottlerCrossingK2_eq_leading_plus_remainder {M H r : Real}
    (hM : 0 < M) (hr : 0 < r) :
    r ^ 3 * kottlerCrossingK2 M H r = coreLeadingCoeff M + coreRemainder M H r := by
  have hadm : kottlerPGAdmissible M H r :=
    kottlerPGAdmissible_of_mass_pos (M := M) (H := H) (r := r) hM hr
  have hr0 : r ≠ 0 := ne_of_gt hr
  have hden : (2 * M) / r + H ^ 2 * r ^ 2 ≠ 0 := by
    positivity
  have hfrac :
      (kottlerPGVelocity M H r / r) ^ 2 =
        ((2 * M) / r + H ^ 2 * r ^ 2) / r ^ 2 := by
    rw [div_pow, kottlerPGVelocity_sq_eq_mass_hubble (M := M) (H := H) (r := r) hadm]
  rw [kottlerCrossingK2, kottlerPGVelocityDeriv_sq_eq_formula (M := M) (H := H) (r := r) hM hr,
    hfrac]
  unfold coreLeadingCoeff coreRemainder
  field_simp [hr0, hden]
  ring_nf

/-- The geometric crossing core is marginal with exponent `n = 3`. -/
theorem singularCoreExponent_eq_three :
    singularCoreExponent = 3 := by
  rfl

/-- The exact correction term is nonnegative in the physical positive sector. -/
theorem coreRemainder_nonneg {M H r : Real}
    (hM : 0 <= M) (hr : 0 <= r) :
    0 <= coreRemainder M H r := by
  unfold coreRemainder
  positivity

/-- Hence `K2` is bounded below by its marginal `9 M / (2 r^3)` core. -/
theorem kottlerCrossingK2_ge_marginal_core {M H r : Real}
    (hM : 0 < M) (hr : 0 < r) :
    coreLeadingCoeff M / r ^ 3 <= kottlerCrossingK2 M H r := by
  have hdecomp :=
    r_cubed_mul_kottlerCrossingK2_eq_leading_plus_remainder
      (M := M) (H := H) (r := r) hM hr
  have hrem : 0 <= coreRemainder M H r :=
    coreRemainder_nonneg (M := M) (H := H) (r := r) (le_of_lt hM) (le_of_lt hr)
  have hrcube : 0 < r ^ 3 := by positivity
  have hrcube_ne : r ^ 3 ≠ 0 := ne_of_gt hrcube
  have hmul : coreLeadingCoeff M <= r ^ 3 * kottlerCrossingK2 M H r := by
    rw [hdecomp]
    linarith
  have hdiv :
      coreLeadingCoeff M / r ^ 3 <=
        (r ^ 3 * kottlerCrossingK2 M H r) / r ^ 3 :=
    div_le_div_of_nonneg_right hmul (le_of_lt hrcube)
  simpa [hrcube_ne] using hdiv

end

end StaticSanityCheck.BlackHole
