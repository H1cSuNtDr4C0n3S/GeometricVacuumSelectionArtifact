import Mathlib.Tactic

import StaticSanityCheck.Variational.RatioVariation

namespace StaticSanityCheck.Perturbative

open StaticSanityCheck.Variational

set_option autoImplicit false
noncomputable section

/--
Abstract second-order variation data for the normalized channel `Q = I1 / I0`.

This extends the existing first-order variational split by adding the total
second variations `d2I0`, `d2I1` that appear in the appendix expansion
`Ia(eps) = Ia + eps dIa + eps^2 d2Ia / 2`.
-/
structure SecondVariationSplit (theta : Type*) extends FirstVariationSplit theta where
  d2I0 : theta -> Real
  d2I1 : theta -> Real

/-- Forget the second-order data and recover the first-order split. -/
def toFirstVariationSplit {theta : Type*} (d2F : SecondVariationSplit theta) :
    FirstVariationSplit theta :=
  { dI0Bulk := d2F.dI0Bulk
    dI0Boundary := d2F.dI0Boundary
    dI1Bulk := d2F.dI1Bulk
    dI1Boundary := d2F.dI1Boundary }

/--
First normalized variation coefficient in the appendix expansion
`Q(eps) = Q + eps q1 + eps^2 q2 / 2 + O(eps^3)`.

By construction this is the same algebraic object already used in `WF3` as the
first variation of the ratio.
-/
def q1 {theta : Type*} (F : LeafFunctionals theta) (d2F : SecondVariationSplit theta)
    (theta0 : theta) : Real :=
  deltaQ F (toFirstVariationSplit d2F) theta0

/--
Second normalized variation coefficient in the appendix expansion of `Q = I1 / I0`.

This is the exact ratio-expansion formula quoted in `Paper/main.tex` as
equation `eq:q2_exact`.
-/
def q2 {theta : Type*} (F : LeafFunctionals theta) (d2F : SecondVariationSplit theta)
    (theta0 : theta) : Real :=
  (-2 * dI0 (toFirstVariationSplit d2F) theta0 * dI1 (toFirstVariationSplit d2F) theta0 *
      F.I0 theta0
    + 2 * (dI0 (toFirstVariationSplit d2F) theta0) ^ 2 * F.I1 theta0
    + F.I0 theta0 * (d2F.d2I1 theta0 * F.I0 theta0 - d2F.d2I0 theta0 * F.I1 theta0)) /
    (F.I0 theta0) ^ 3

/--
Mismatch controlling the first normalized perturbative channel on the branch
where `Q = I1 / I0`.
-/
def q1Mismatch {theta : Type*} (F : LeafFunctionals theta) (d2F : SecondVariationSplit theta)
    (theta0 : theta) : Real :=
  dI1 (toFirstVariationSplit d2F) theta0 -
    Q F theta0 * dI0 (toFirstVariationSplit d2F) theta0

/--
Mismatch controlling the second normalized perturbative channel on the branch
where `Q = I1 / I0`.

Written this way, `q2` has the same `mismatch / I0` structure as `q1`.
-/
def q2Mismatch {theta : Type*} (F : LeafFunctionals theta) (d2F : SecondVariationSplit theta)
    (theta0 : theta) : Real :=
  d2F.d2I1 theta0 - Q F theta0 * d2F.d2I0 theta0 -
    2 * dI0 (toFirstVariationSplit d2F) theta0 * q1 F d2F theta0

/-- Exact appendix identity `eq:q1_exact`. -/
theorem q1_eq_q1_exact {theta : Type*}
    (F : LeafFunctionals theta) (d2F : SecondVariationSplit theta) (theta0 : theta) :
    q1 F d2F theta0 =
      (F.I0 theta0 * dI1 (toFirstVariationSplit d2F) theta0 -
          F.I1 theta0 * dI0 (toFirstVariationSplit d2F) theta0) /
        (F.I0 theta0) ^ 2 := by
  rfl

/-- Exact appendix identity `eq:q2_exact`. -/
theorem q2_eq_q2_exact {theta : Type*}
    (F : LeafFunctionals theta) (d2F : SecondVariationSplit theta) (theta0 : theta) :
    q2 F d2F theta0 =
      (-2 * dI0 (toFirstVariationSplit d2F) theta0 * dI1 (toFirstVariationSplit d2F) theta0 *
          F.I0 theta0
        + 2 * (dI0 (toFirstVariationSplit d2F) theta0) ^ 2 * F.I1 theta0
        + F.I0 theta0 *
            (d2F.d2I1 theta0 * F.I0 theta0 - d2F.d2I0 theta0 * F.I1 theta0)) /
        (F.I0 theta0) ^ 3 := by
  rfl

/--
The first perturbative coefficient is exactly the existing `WF3` first
variation of the normalized ratio.
-/
theorem q1_eq_deltaQ {theta : Type*}
    (F : LeafFunctionals theta) (d2F : SecondVariationSplit theta) (theta0 : theta) :
    q1 F d2F theta0 = deltaQ F (toFirstVariationSplit d2F) theta0 := by
  rfl

/--
On the normalized branch, `q1` takes the appendix form
`(dI1 - Q dI0) / I0`.
-/
theorem q1_eq_branch_formula {theta : Type*}
    (F : LeafFunctionals theta) (d2F : SecondVariationSplit theta) (theta0 : theta)
    (h0 : F.I0 theta0 ≠ 0) :
    q1 F d2F theta0 =
      q1Mismatch F d2F theta0 / F.I0 theta0 := by
  rw [q1_eq_deltaQ]
  exact deltaQ_eq_mismatch_div_I0 F (toFirstVariationSplit d2F) theta0 h0

/--
On the normalized branch, `q2` takes the appendix form `eq:q1q2_branch`.
-/
theorem q2_eq_branch_formula {theta : Type*}
    (F : LeafFunctionals theta) (d2F : SecondVariationSplit theta) (theta0 : theta)
    (h0 : F.I0 theta0 ≠ 0) :
    q2 F d2F theta0 =
      (d2F.d2I1 theta0 - Q F theta0 * d2F.d2I0 theta0) / F.I0 theta0 -
        (2 * dI0 (toFirstVariationSplit d2F) theta0 *
            (dI1 (toFirstVariationSplit d2F) theta0 -
              Q F theta0 * dI0 (toFirstVariationSplit d2F) theta0)) /
          (F.I0 theta0) ^ 2 := by
  have hI1 :
      F.I1 theta0 = Q F theta0 * F.I0 theta0 := by
    unfold Q
    field_simp [h0]
  rw [q2_eq_q2_exact]
  rw [hI1]
  unfold dI0 dI1 toFirstVariationSplit Q
  field_simp [h0]
  ring_nf

/--
The second perturbative coefficient can also be written in pure `mismatch / I0`
form, mirroring the `q1` channel.
-/
theorem q2_eq_mismatch_div_I0 {theta : Type*}
    (F : LeafFunctionals theta) (d2F : SecondVariationSplit theta) (theta0 : theta)
    (h0 : F.I0 theta0 ≠ 0) :
    q2 F d2F theta0 = q2Mismatch F d2F theta0 / F.I0 theta0 := by
  rw [q2_eq_branch_formula (F := F) (d2F := d2F) (theta0 := theta0) h0]
  unfold q2Mismatch
  rw [q1_eq_branch_formula (F := F) (d2F := d2F) (theta0 := theta0) h0]
  unfold q1Mismatch
  field_simp [h0]

/--
Conservative theorem-level IR suppression for the first normalized channel.

If the branch mismatch stays bounded while `I0` is positive, then `q1` is
suppressed like `1 / I0`.
-/
theorem norm_q1_le_const_div_I0_of_norm_mismatch_le {theta : Type*}
    (F : LeafFunctionals theta) (d2F : SecondVariationSplit theta) (theta0 : theta) {C : Real}
    (hI0 : 0 < F.I0 theta0)
    (hMismatch : |q1Mismatch F d2F theta0| <= C) :
    |q1 F d2F theta0| <= C / F.I0 theta0 := by
  have h0 : F.I0 theta0 ≠ 0 := ne_of_gt hI0
  rw [q1_eq_branch_formula (F := F) (d2F := d2F) (theta0 := theta0) h0]
  have hNorm :
      |q1Mismatch F d2F theta0 / F.I0 theta0| =
        |q1Mismatch F d2F theta0| / F.I0 theta0 := by
    rw [abs_div]
    simp [abs_of_pos hI0]
  rw [hNorm]
  exact div_le_div_of_nonneg_right hMismatch (le_of_lt hI0)

/--
Conservative theorem-level IR suppression for the second normalized channel.

If the second-order branch mismatch stays bounded while `I0` is positive, then
`q2` is suppressed like `1 / I0`.
-/
theorem norm_q2_le_const_div_I0_of_norm_mismatch_le {theta : Type*}
    (F : LeafFunctionals theta) (d2F : SecondVariationSplit theta) (theta0 : theta) {C : Real}
    (hI0 : 0 < F.I0 theta0)
    (hMismatch : |q2Mismatch F d2F theta0| <= C) :
    |q2 F d2F theta0| <= C / F.I0 theta0 := by
  have h0 : F.I0 theta0 ≠ 0 := ne_of_gt hI0
  rw [q2_eq_mismatch_div_I0 (F := F) (d2F := d2F) (theta0 := theta0) h0]
  have hNorm :
      |q2Mismatch F d2F theta0 / F.I0 theta0| =
        |q2Mismatch F d2F theta0| / F.I0 theta0 := by
    rw [abs_div]
    simp [abs_of_pos hI0]
  rw [hNorm]
  exact div_le_div_of_nonneg_right hMismatch (le_of_lt hI0)

end

end StaticSanityCheck.Perturbative
