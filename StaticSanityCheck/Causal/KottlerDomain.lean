import Mathlib.Data.Real.Basic
import Mathlib.Analysis.SpecialFunctions.Pow.Real
import Mathlib.Topology.Order.IntermediateValue
import Mathlib.Tactic

namespace StaticSanityCheck.Causal

set_option autoImplicit false
noncomputable section

/-- Generic one-dimensional radial proxy domain defined by a superlevel condition. -/
def radialSuperlevelDomain (A : Real → Real) (alpha : Real) : Set Real :=
  {r | 0 < r ∧ alpha ≤ A r}

/-- Kottler lapse/redshift potential `f(r; M, H) = 1 - 2M/r - H^2 r^2`. -/
def kottlerPotential (M H r : Real) : Real :=
  1 - (2 * M) / r - H ^ 2 * r ^ 2

/-- Redshift-threshold proxy used in the black-hole study. -/
def kottlerRedshiftProxyDomain (M H z2 : Real) : Set Real :=
  radialSuperlevelDomain (kottlerPotential M H) z2

/-- Apparent-horizon-style proxy used in the black-hole study. -/
def kottlerApparentHorizonProxyDomain (M H : Real) : Set Real :=
  kottlerRedshiftProxyDomain M H 0

@[simp] theorem mem_radialSuperlevelDomain {A : Real → Real} {alpha r : Real} :
    r ∈ radialSuperlevelDomain A alpha ↔ 0 < r ∧ alpha ≤ A r := by
  rfl

@[simp] theorem mem_kottlerRedshiftProxyDomain {M H z2 r : Real} :
    r ∈ kottlerRedshiftProxyDomain M H z2 ↔
      0 < r ∧ z2 ≤ kottlerPotential M H r := by
  rfl

@[simp] theorem mem_kottlerApparentHorizonProxyDomain {M H r : Real} :
    r ∈ kottlerApparentHorizonProxyDomain M H ↔
      0 < r ∧ 0 ≤ kottlerPotential M H r := by
  rfl

theorem radialSuperlevelDomain_antitone_threshold {A : Real → Real} {alpha1 alpha2 : Real}
    (halpha : alpha1 ≤ alpha2) :
    radialSuperlevelDomain A alpha2 ⊆ radialSuperlevelDomain A alpha1 := by
  intro r hr
  exact ⟨hr.1, le_trans halpha hr.2⟩

theorem kottlerRedshiftProxyDomain_antitone_threshold {M H z1 z2 : Real}
    (hz : z1 ≤ z2) :
    kottlerRedshiftProxyDomain M H z2 ⊆ kottlerRedshiftProxyDomain M H z1 := by
  exact radialSuperlevelDomain_antitone_threshold (A := kottlerPotential M H) hz

theorem kottlerRedshiftProxyDomain_subset_apparentHorizon {M H z2 : Real}
    (hz : 0 ≤ z2) :
    kottlerRedshiftProxyDomain M H z2 ⊆ kottlerApparentHorizonProxyDomain M H := by
  exact kottlerRedshiftProxyDomain_antitone_threshold (M := M) (H := H) hz

theorem kottlerApparentHorizonProxyDomain_eq_zero_threshold (M H : Real) :
    kottlerApparentHorizonProxyDomain M H = kottlerRedshiftProxyDomain M H 0 := by
  rfl

theorem kottlerRedshiftProxyDomain_subset_positiveRadialHalfLine (M H z2 : Real) :
    kottlerRedshiftProxyDomain M H z2 ⊆ {r : Real | 0 < r} := by
  intro r hr
  exact hr.1

theorem radialSuperlevelDomain_subset_Icc_of_bounds {A : Real → Real} {alpha rin rout : Real}
    (hinner : ∀ ⦃r : Real⦄, r ∈ radialSuperlevelDomain A alpha → rin ≤ r)
    (houter : ∀ ⦃r : Real⦄, r ∈ radialSuperlevelDomain A alpha → r ≤ rout) :
    radialSuperlevelDomain A alpha ⊆ Set.Icc rin rout := by
  intro r hr
  exact ⟨hinner hr, houter hr⟩

theorem kottlerRedshiftProxyDomain_subset_Icc_of_bounds {M H z2 rin rout : Real}
    (hinner : ∀ ⦃r : Real⦄, r ∈ kottlerRedshiftProxyDomain M H z2 → rin ≤ r)
    (houter : ∀ ⦃r : Real⦄, r ∈ kottlerRedshiftProxyDomain M H z2 → r ≤ rout) :
    kottlerRedshiftProxyDomain M H z2 ⊆ Set.Icc rin rout := by
  exact radialSuperlevelDomain_subset_Icc_of_bounds (A := kottlerPotential M H)
    (alpha := z2) hinner houter

theorem radialSuperlevelDomain_eq_Icc_of_iff {A : Real → Real} {alpha rin rout : Real}
    (hiff : ∀ r : Real, r ∈ radialSuperlevelDomain A alpha ↔ r ∈ Set.Icc rin rout) :
    radialSuperlevelDomain A alpha = Set.Icc rin rout := by
  ext r
  exact hiff r

theorem kottlerRedshiftProxyDomain_eq_Icc_of_iff {M H z2 rin rout : Real}
    (hiff :
      ∀ r : Real, r ∈ kottlerRedshiftProxyDomain M H z2 ↔ r ∈ Set.Icc rin rout) :
    kottlerRedshiftProxyDomain M H z2 = Set.Icc rin rout := by
  exact radialSuperlevelDomain_eq_Icc_of_iff (A := kottlerPotential M H) (alpha := z2) hiff

theorem kottlerApparentHorizonProxyDomain_eq_Icc_of_iff {M H rin rout : Real}
    (hiff :
      ∀ r : Real, r ∈ kottlerApparentHorizonProxyDomain M H ↔ r ∈ Set.Icc rin rout) :
    kottlerApparentHorizonProxyDomain M H = Set.Icc rin rout := by
  exact kottlerRedshiftProxyDomain_eq_Icc_of_iff (M := M) (H := H) (z2 := 0) hiff

theorem kottlerPotential_sub_eq_factorized {M H x y : Real} (hx : x ≠ 0) (hy : y ≠ 0) :
    kottlerPotential M H y - kottlerPotential M H x =
      (y - x) * (2 * M / (x * y) - H ^ 2 * (x + y)) := by
  unfold kottlerPotential
  field_simp [hx, hy]
  ring

theorem kottlerPotential_lt_of_lt_of_le_peak {M H rpeak x y : Real}
    (hH : 0 < H) (hpeak : M = H ^ 2 * rpeak ^ 3)
    (hx : 0 < x) (hxy : x < y) (hy_peak : y ≤ rpeak) :
    kottlerPotential M H x < kottlerPotential M H y := by
  have hy : 0 < y := lt_trans hx hxy
  have hxy_pos : 0 < x * y := by positivity
  have hpeak_pos : 0 < rpeak := lt_of_lt_of_le hy hy_peak
  have hsum : x + y < 2 * y := by linarith
  have hstep1 : x * y * (x + y) < x * y * (2 * y) := by
    have := mul_lt_mul_of_pos_left hsum hxy_pos
    simpa [mul_assoc, mul_left_comm, mul_comm] using this
  have hy_sq_twice_pos : 0 < 2 * y ^ 2 := by positivity
  have hstep2 : x * y * (2 * y) < y * y * (2 * y) := by
    have := mul_lt_mul_of_pos_right hxy hy_sq_twice_pos
    simpa [pow_two, mul_assoc, mul_left_comm, mul_comm] using this
  have hy_cube_le' : y ^ 3 ≤ rpeak ^ 3 := by
    exact pow_le_pow_left₀ hy.le hy_peak 3
  have hy_cube_le : y * y * (2 * y) ≤ 2 * rpeak ^ 3 := by
    nlinarith [hy_cube_le']
  have htriple : x * y * (x + y) < 2 * rpeak ^ 3 := by
    exact lt_trans hstep1 (lt_of_lt_of_le hstep2 hy_cube_le)
  have hgap : 0 < 2 * rpeak ^ 3 - x * y * (x + y) := by
    linarith
  have hnum : 0 < 2 * M - H ^ 2 * (x * y * (x + y)) := by
    rw [hpeak]
    have hHsq : 0 < H ^ 2 := sq_pos_of_pos hH
    nlinarith [hgap, hHsq]
  have hquot_eq :
      2 * M / (x * y) - H ^ 2 * (x + y) =
        (2 * M - H ^ 2 * (x * y * (x + y))) / (x * y) := by
    field_simp [hx.ne', hy.ne']
  have hquot : 0 < 2 * M / (x * y) - H ^ 2 * (x + y) := by
    rw [hquot_eq]
    exact div_pos hnum hxy_pos
  have hdiff : 0 < kottlerPotential M H y - kottlerPotential M H x := by
    rw [kottlerPotential_sub_eq_factorized (M := M) (H := H) hx.ne' hy.ne']
    exact mul_pos (sub_pos.mpr hxy) hquot
  linarith

theorem kottlerPotential_lt_of_peak_le_of_lt {M H rpeak x y : Real}
    (hH : 0 < H) (hpeak : M = H ^ 2 * rpeak ^ 3)
    (hpeak_pos : 0 < rpeak) (hx : 0 < x) (hpeak_x : rpeak ≤ x) (hxy : x < y) :
    kottlerPotential M H y < kottlerPotential M H x := by
  have hy : 0 < y := lt_trans hx hxy
  have hxy_pos : 0 < x * y := by positivity
  have hxy_ge : rpeak * rpeak ≤ x * y := by
    nlinarith
  have hsum_nonneg : 0 ≤ x + y := by positivity
  have hsum : 2 * rpeak < x + y := by
    nlinarith
  have hpeak_sq_pos : 0 < rpeak * rpeak := by positivity
  have hstep1 : rpeak * rpeak * (2 * rpeak) < rpeak * rpeak * (x + y) := by
    have := mul_lt_mul_of_pos_left hsum hpeak_sq_pos
    simpa [mul_assoc, mul_left_comm, mul_comm] using this
  have hstep2 : rpeak * rpeak * (x + y) ≤ x * y * (x + y) := by
    have := mul_le_mul_of_nonneg_right hxy_ge hsum_nonneg
    simpa [mul_assoc, mul_left_comm, mul_comm] using this
  have htriple : 2 * rpeak ^ 3 < x * y * (x + y) := by
    have hchain : rpeak * rpeak * (2 * rpeak) < x * y * (x + y) :=
      lt_of_lt_of_le hstep1 hstep2
    nlinarith
  have hgap : 0 < x * y * (x + y) - 2 * rpeak ^ 3 := by
    linarith
  have hnum : 2 * M - H ^ 2 * (x * y * (x + y)) < 0 := by
    rw [hpeak]
    have hHsq : 0 < H ^ 2 := sq_pos_of_pos hH
    nlinarith [hgap, hHsq]
  have hquot_eq :
      2 * M / (x * y) - H ^ 2 * (x + y) =
        (2 * M - H ^ 2 * (x * y * (x + y))) / (x * y) := by
    field_simp [hx.ne', hy.ne']
  have hquot : 2 * M / (x * y) - H ^ 2 * (x + y) < 0 := by
    rw [hquot_eq]
    exact div_neg_of_neg_of_pos hnum hxy_pos
  have hdiff : kottlerPotential M H y - kottlerPotential M H x < 0 := by
    rw [kottlerPotential_sub_eq_factorized (M := M) (H := H) hx.ne' hy.ne']
    exact mul_neg_of_pos_of_neg (sub_pos.mpr hxy) hquot
  linarith

theorem kottlerRedshiftProxyDomain_eq_Icc_of_two_roots_around_peak
    {M H z2 rin rpeak rout : Real}
    (hH : 0 < H) (hrin : 0 < rin) (hrin_peak : rin < rpeak) (hpeak_rout : rpeak < rout)
    (hpeak : M = H ^ 2 * rpeak ^ 3)
    (hroot_in : kottlerPotential M H rin = z2)
    (hroot_out : kottlerPotential M H rout = z2) :
    kottlerRedshiftProxyDomain M H z2 = Set.Icc rin rout := by
  ext r
  constructor
  · intro hr
    rcases hr with ⟨hr_pos, hz2_le⟩
    have hpeak_pos : 0 < rpeak := lt_trans hrin hrin_peak
    have hrin_le_r : rin ≤ r := by
      by_contra hrin_gt
      have hr_lt_rin : r < rin := lt_of_not_ge hrin_gt
      have hfr_lt :
          kottlerPotential M H r < kottlerPotential M H rin :=
        kottlerPotential_lt_of_lt_of_le_peak
          (M := M) (H := H) (rpeak := rpeak) (x := r) (y := rin)
          hH hpeak hr_pos hr_lt_rin hrin_peak.le
      linarith
    have hr_le_rout : r ≤ rout := by
      by_contra hrout_lt
      have hrout_lt_r : rout < r := lt_of_not_ge hrout_lt
      have hrout_pos : 0 < rout := lt_trans hrin (lt_trans hrin_peak hpeak_rout)
      have hfr_lt :
          kottlerPotential M H r < kottlerPotential M H rout :=
        kottlerPotential_lt_of_peak_le_of_lt
          (M := M) (H := H) (rpeak := rpeak) (x := rout) (y := r)
          hH hpeak hpeak_pos hrout_pos hpeak_rout.le hrout_lt_r
      linarith
    exact ⟨hrin_le_r, hr_le_rout⟩
  · intro hr
    rcases hr with ⟨hrin_le_r, hr_le_rout⟩
    have hr_pos : 0 < r := lt_of_lt_of_le hrin hrin_le_r
    have hpeak_pos : 0 < rpeak := lt_trans hrin hrin_peak
    refine ⟨hr_pos, ?_⟩
    by_cases hr_peak : r ≤ rpeak
    · by_cases hEq : r = rin
      · rw [hEq]
        exact le_of_eq hroot_in.symm
      · have hrin_ne_r : rin ≠ r := by
          intro h
          exact hEq h.symm
        have hrin_lt_r : rin < r := lt_of_le_of_ne hrin_le_r hrin_ne_r
        have hfr_lt :
            kottlerPotential M H rin < kottlerPotential M H r :=
          kottlerPotential_lt_of_lt_of_le_peak
            (M := M) (H := H) (rpeak := rpeak) (x := rin) (y := r)
            hH hpeak hrin hrin_lt_r hr_peak
        linarith
    · have hpeak_lt_r : rpeak < r := lt_of_not_ge hr_peak
      by_cases hEq : r = rout
      · rw [hEq]
        exact le_of_eq hroot_out.symm
      · have hr_lt_rout : r < rout := lt_of_le_of_ne hr_le_rout hEq
        have hfr_lt :
            kottlerPotential M H rout < kottlerPotential M H r :=
          kottlerPotential_lt_of_peak_le_of_lt
            (M := M) (H := H) (rpeak := rpeak) (x := r) (y := rout)
            hH hpeak hpeak_pos hr_pos hpeak_lt_r.le hr_lt_rout
        linarith

theorem kottlerApparentHorizonProxyDomain_eq_Icc_of_two_roots_around_peak
    {M H rin rpeak rout : Real}
    (hH : 0 < H) (hrin : 0 < rin) (hrin_peak : rin < rpeak) (hpeak_rout : rpeak < rout)
    (hpeak : M = H ^ 2 * rpeak ^ 3)
    (hroot_in : kottlerPotential M H rin = 0)
    (hroot_out : kottlerPotential M H rout = 0) :
    kottlerApparentHorizonProxyDomain M H = Set.Icc rin rout := by
  simpa [kottlerApparentHorizonProxyDomain] using
    kottlerRedshiftProxyDomain_eq_Icc_of_two_roots_around_peak
      (M := M) (H := H) (z2 := 0) (rin := rin) (rpeak := rpeak) (rout := rout)
      hH hrin hrin_peak hpeak_rout hpeak hroot_in hroot_out

/-- Explicit peak radius determined by the relation `M = H^2 * r_peak^3`. -/
def kottlerPeakRadius (M H : Real) : Real :=
  (M / H ^ 2) ^ ((3 : Real)⁻¹)

theorem kottlerPeakRadius_pos {M H : Real} (hM : 0 < M) (hH : 0 < H) :
    0 < kottlerPeakRadius M H := by
  unfold kottlerPeakRadius
  have hquot : 0 < M / H ^ 2 := by
    positivity
  exact Real.rpow_pos_of_pos hquot _

theorem kottlerPeakRadius_pow_three {M H : Real} (hM : 0 < M) (hH : 0 < H) :
    kottlerPeakRadius M H ^ 3 = M / H ^ 2 := by
  unfold kottlerPeakRadius
  have hquot_nonneg : 0 ≤ M / H ^ 2 := by
    positivity
  simpa using
    (Real.rpow_inv_natCast_pow hquot_nonneg (by norm_num : (3 : ℕ) ≠ 0) :
      ((M / H ^ 2) ^ ((3 : Real)⁻¹)) ^ (3 : ℕ) = M / H ^ 2)

theorem kottlerPeakRadius_peak_relation {M H : Real} (hM : 0 < M) (hH : 0 < H) :
    M = H ^ 2 * kottlerPeakRadius M H ^ 3 := by
  rw [kottlerPeakRadius_pow_three hM hH]
  have hHsq_ne : H ^ 2 ≠ 0 := by positivity
  have hmul : H ^ 2 * (M / H ^ 2) = M := by
    field_simp [hHsq_ne]
  exact hmul.symm

/-- Polynomial auxiliary form of the Kottler proxy equation `kottlerPotential M H r = z2`. -/
def kottlerRootPolynomialValue (M H z2 r : Real) : Real :=
  H ^ 2 * r ^ 3 - (1 - z2) * r + 2 * M

theorem kottlerRootPolynomial_eq_mul_gap {M H z2 r : Real} (hr : r ≠ 0) :
    kottlerRootPolynomialValue M H z2 r = r * (z2 - kottlerPotential M H r) := by
  unfold kottlerRootPolynomialValue kottlerPotential
  field_simp [hr]
  ring

theorem kottlerRootPolynomial_eq_zero_iff {M H z2 r : Real} (hr : 0 < r) :
    kottlerRootPolynomialValue M H z2 r = 0 ↔ kottlerPotential M H r = z2 := by
  rw [kottlerRootPolynomial_eq_mul_gap (M := M) (H := H) (z2 := z2) hr.ne']
  constructor
  · intro hpoly
    rcases mul_eq_zero.mp hpoly with hr0 | hgap
    · exact False.elim (hr.ne' hr0)
    · linarith
  · intro hpot
    rw [hpot]
    ring

theorem kottlerRootPolynomial_pos_of_lt {M H z2 r : Real} (hr : 0 < r)
    (h : kottlerPotential M H r < z2) :
    0 < kottlerRootPolynomialValue M H z2 r := by
  rw [kottlerRootPolynomial_eq_mul_gap (M := M) (H := H) (z2 := z2) hr.ne']
  exact mul_pos hr (sub_pos.mpr h)

theorem kottlerRootPolynomial_neg_of_lt {M H z2 r : Real} (hr : 0 < r)
    (h : z2 < kottlerPotential M H r) :
    kottlerRootPolynomialValue M H z2 r < 0 := by
  rw [kottlerRootPolynomial_eq_mul_gap (M := M) (H := H) (z2 := z2) hr.ne']
  exact mul_neg_of_pos_of_neg hr (sub_neg.mpr h)

/-- Small positive test point used to force `kottlerPotential < z2` on the left of the peak. -/
def kottlerLeftTestPoint (M H z2 : Real) : Real :=
  min (kottlerPeakRadius M H / 2) (M / (|z2| + 2))

theorem kottlerLeftTestPoint_pos {M H z2 : Real} (hM : 0 < M) (hH : 0 < H) :
    0 < kottlerLeftTestPoint M H z2 := by
  unfold kottlerLeftTestPoint
  refine lt_min ?_ ?_
  · exact half_pos (kottlerPeakRadius_pos hM hH)
  · have habs : 0 < |z2| + 2 := by positivity
    exact div_pos hM habs

theorem kottlerLeftTestPoint_lt_peak {M H z2 : Real} (hM : 0 < M) (hH : 0 < H) :
    kottlerLeftTestPoint M H z2 < kottlerPeakRadius M H := by
  unfold kottlerLeftTestPoint
  have hpeak_pos : 0 < kottlerPeakRadius M H := kottlerPeakRadius_pos hM hH
  calc
    min (kottlerPeakRadius M H / 2) (M / (|z2| + 2))
      ≤ kottlerPeakRadius M H / 2 := min_le_left _ _
    _ < kottlerPeakRadius M H := by nlinarith

theorem kottlerPotential_lt_threshold_at_leftTestPoint {M H z2 : Real}
    (hM : 0 < M) (hH : 0 < H) :
    kottlerPotential M H (kottlerLeftTestPoint M H z2) < z2 := by
  let a := kottlerLeftTestPoint M H z2
  have ha_pos : 0 < a := kottlerLeftTestPoint_pos (M := M) (H := H) (z2 := z2) hM hH
  have habs_pos : 0 < |z2| + 2 := by positivity
  have ha_le : a ≤ M / (|z2| + 2) := by
    exact min_le_right _ _
  have hmul : a * (|z2| + 2) ≤ M := by
    exact (le_div_iff₀ habs_pos).mp ha_le
  have hdiv : |z2| + 2 ≤ M / a := by
    have hmul' : (|z2| + 2) * a ≤ M := by
      simpa [mul_comm] using hmul
    exact (le_div_iff₀ ha_pos).2 hmul'
  have htwo : 2 * (|z2| + 2) ≤ 2 * (M / a) := by
    nlinarith
  have hbound : kottlerPotential M H a ≤ 1 - 2 * M / a := by
    unfold kottlerPotential
    have hquad : 0 ≤ H ^ 2 * a ^ 2 := by positivity
    nlinarith
  have hsmall : 1 - 2 * M / a < z2 := by
    have hzabs : -|z2| ≤ z2 := neg_abs_le z2
    have hdiv2 : 2 * (|z2| + 2) ≤ 2 * (M / a) := by
      gcongr
    have hMlower : 2 * |z2| + 4 ≤ 2 * (M / a) := by
      nlinarith
    have hstep1' : 1 - 2 * (M / a) ≤ -2 * |z2| - 3 := by
      linarith
    have hrewrite : 2 * M / a = 2 * (M / a) := by ring
    have hstep1 : 1 - 2 * M / a ≤ -2 * |z2| - 3 := by
      simpa [hrewrite] using hstep1'
    have hstep2 : -2 * |z2| - 3 < z2 := by
      linarith
    exact lt_of_le_of_lt hstep1 hstep2
  exact lt_of_le_of_lt hbound hsmall

/-- Large positive test point used to force `kottlerPotential < z2` on the right of the peak. -/
def kottlerRightTestPoint (M H z2 : Real) : Real :=
  max (2 * kottlerPeakRadius M H) ((|z2| + 2) / H)

theorem kottlerRightTestPoint_gt_peak {M H z2 : Real} (hM : 0 < M) (hH : 0 < H) :
    kottlerPeakRadius M H < kottlerRightTestPoint M H z2 := by
  unfold kottlerRightTestPoint
  have hpeak_pos : 0 < kottlerPeakRadius M H := kottlerPeakRadius_pos hM hH
  calc
    kottlerPeakRadius M H < 2 * kottlerPeakRadius M H := by nlinarith
    _ ≤ max (2 * kottlerPeakRadius M H) ((|z2| + 2) / H) := le_max_left _ _

theorem kottlerPotential_lt_threshold_at_rightTestPoint {M H z2 : Real}
    (hM : 0 < M) (hH : 0 < H) :
    kottlerPotential M H (kottlerRightTestPoint M H z2) < z2 := by
  let b := kottlerRightTestPoint M H z2
  have hb_ge : (|z2| + 2) / H ≤ b := by
    exact le_max_right _ _
  have hb_pos : 0 < b := by
    have hbase : 0 < (|z2| + 2) / H := by
      positivity
    exact lt_of_lt_of_le hbase hb_ge
  have hhb : |z2| + 2 ≤ H * b := by
    have hhb' : |z2| + 2 ≤ b * H := by
      exact (div_le_iff₀ hH).mp hb_ge
    simpa [mul_comm] using hhb'
  have hsquare : (|z2| + 2) ^ 2 ≤ H ^ 2 * b ^ 2 := by
    have hsq_mul : (|z2| + 2) ^ 2 ≤ (H * b) ^ 2 := by
      gcongr
    simpa [pow_two, mul_assoc, mul_left_comm, mul_comm] using hsq_mul
  have hbound : kottlerPotential M H b ≤ 1 - H ^ 2 * b ^ 2 := by
    unfold kottlerPotential
    have hmass : 0 ≤ 2 * M / b := by positivity
    nlinarith
  have hsmall : 1 - H ^ 2 * b ^ 2 < z2 := by
    have hzabs : -|z2| ≤ z2 := neg_abs_le z2
    have hstep1 : 1 - H ^ 2 * b ^ 2 ≤ 1 - (|z2| + 2) ^ 2 := by
      nlinarith
    have hstep2 : 1 - (|z2| + 2) ^ 2 < z2 := by
      nlinarith
    exact lt_of_le_of_lt hstep1 hstep2
  exact lt_of_le_of_lt hbound hsmall

theorem exists_kottlerRedshift_roots_around_peak_of_parameters {M H z2 : Real}
    (hM : 0 < M) (hH : 0 < H)
    (hz2_peak : z2 < kottlerPotential M H (kottlerPeakRadius M H)) :
    ∃ rin rout : Real,
      0 < rin ∧
      rin < kottlerPeakRadius M H ∧
      kottlerPeakRadius M H < rout ∧
      kottlerPotential M H rin = z2 ∧
      kottlerPotential M H rout = z2 := by
  let rpeak := kottlerPeakRadius M H
  let a := kottlerLeftTestPoint M H z2
  let b := kottlerRightTestPoint M H z2
  let P := kottlerRootPolynomialValue M H z2
  have hrpeak_pos : 0 < rpeak := by
    simpa [rpeak] using kottlerPeakRadius_pos (M := M) (H := H) hM hH
  have ha_pos : 0 < a := by
    simpa [a] using kottlerLeftTestPoint_pos (M := M) (H := H) (z2 := z2) hM hH
  have ha_lt_peak : a < rpeak := by
    simpa [a, rpeak] using kottlerLeftTestPoint_lt_peak (M := M) (H := H) (z2 := z2) hM hH
  have hpeak_lt_b : rpeak < b := by
    simpa [b, rpeak] using kottlerRightTestPoint_gt_peak (M := M) (H := H) (z2 := z2) hM hH
  have hPa_pos : 0 < P a := by
    simpa [P, a] using
      kottlerRootPolynomial_pos_of_lt (M := M) (H := H) (z2 := z2)
        (r := a) ha_pos
        (kottlerPotential_lt_threshold_at_leftTestPoint (M := M) (H := H) (z2 := z2) hM hH)
  have hPpeak_neg : P rpeak < 0 := by
    simpa [P, rpeak] using
      kottlerRootPolynomial_neg_of_lt (M := M) (H := H) (z2 := z2)
        (r := rpeak) hrpeak_pos hz2_peak
  have hPb_pos : 0 < P b := by
    simpa [P, b] using
      kottlerRootPolynomial_pos_of_lt (M := M) (H := H) (z2 := z2)
        (r := b) (lt_trans hrpeak_pos hpeak_lt_b)
        (kottlerPotential_lt_threshold_at_rightTestPoint (M := M) (H := H) (z2 := z2) hM hH)
  have hPcont : Continuous P := by
    dsimp [P, kottlerRootPolynomialValue]
    exact ((continuous_const.mul (continuous_id.pow 3)).sub
      (continuous_const.mul continuous_id)).add continuous_const
  have hPcont_left : ContinuousOn P (Set.Icc a rpeak) := hPcont.continuousOn
  have hPcont_right : ContinuousOn P (Set.Icc rpeak b) := hPcont.continuousOn
  have hzero_left : (0 : Real) ∈ Set.Icc (P rpeak) (P a) := ⟨hPpeak_neg.le, hPa_pos.le⟩
  have hzero_right : (0 : Real) ∈ Set.Icc (P rpeak) (P b) := ⟨hPpeak_neg.le, hPb_pos.le⟩
  rcases (intermediate_value_Icc' (show a ≤ rpeak by linarith) hPcont_left hzero_left) with
      ⟨rin, hrin_mem, hrin_root_poly⟩
  rcases (intermediate_value_Icc (show rpeak ≤ b by linarith) hPcont_right hzero_right) with
      ⟨rout, hrout_mem, hrout_root_poly⟩
  have hrin_pos : 0 < rin := lt_of_lt_of_le ha_pos hrin_mem.1
  have hrin_ne_peak : rin ≠ rpeak := by
    intro hEq
    have : P rpeak = 0 := by simpa [hEq] using hrin_root_poly
    linarith
  have hrin_lt_peak : rin < rpeak := lt_of_le_of_ne hrin_mem.2 hrin_ne_peak
  have hpeak_ne_rout : rpeak ≠ rout := by
    intro hEq
    have : P rpeak = 0 := by simpa [hEq] using hrout_root_poly
    linarith
  have hpeak_lt_rout : rpeak < rout := lt_of_le_of_ne hrout_mem.1 hpeak_ne_rout
  refine ⟨rin, rout, hrin_pos, ?_, ?_, ?_, ?_⟩
  · simpa [rpeak] using hrin_lt_peak
  · simpa [rpeak] using hpeak_lt_rout
  · exact (kottlerRootPolynomial_eq_zero_iff (M := M) (H := H) (z2 := z2) hrin_pos).mp hrin_root_poly
  · exact
      (kottlerRootPolynomial_eq_zero_iff (M := M) (H := H) (z2 := z2)
        (lt_trans hrpeak_pos hpeak_lt_rout)).mp hrout_root_poly

theorem kottlerRedshiftProxyDomain_eq_Icc_of_parameters {M H z2 : Real}
    (hM : 0 < M) (hH : 0 < H)
    (hz2_peak : z2 < kottlerPotential M H (kottlerPeakRadius M H)) :
    ∃ rin rout : Real,
      0 < rin ∧
      rin < kottlerPeakRadius M H ∧
      kottlerPeakRadius M H < rout ∧
      kottlerPotential M H rin = z2 ∧
      kottlerPotential M H rout = z2 ∧
      kottlerRedshiftProxyDomain M H z2 = Set.Icc rin rout := by
  rcases exists_kottlerRedshift_roots_around_peak_of_parameters
      (M := M) (H := H) (z2 := z2) hM hH hz2_peak with
    ⟨rin, rout, hrin_pos, hrin_lt_peak, hpeak_lt_rout, hroot_in, hroot_out⟩
  refine ⟨rin, rout, hrin_pos, hrin_lt_peak, hpeak_lt_rout, hroot_in, hroot_out, ?_⟩
  exact
    kottlerRedshiftProxyDomain_eq_Icc_of_two_roots_around_peak
      (M := M) (H := H) (z2 := z2) (rin := rin) (rpeak := kottlerPeakRadius M H) (rout := rout)
      hH hrin_pos hrin_lt_peak hpeak_lt_rout
      (kottlerPeakRadius_peak_relation (M := M) (H := H) hM hH) hroot_in hroot_out

end

end StaticSanityCheck.Causal
