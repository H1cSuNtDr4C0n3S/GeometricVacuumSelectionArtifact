import Mathlib.Analysis.Normed.Module.Basic
import Mathlib.Tactic

import StaticSanityCheck.Causal.Reachability
import StaticSanityCheck.Causal.LorentzianReachability
import StaticSanityCheck.Causal.DeSitterDomain
import StaticSanityCheck.Causal.KottlerDomain
import StaticSanityCheck.DeSitterPG

namespace StaticSanityCheck.Causal

set_option autoImplicit false
noncomputable section

/-- Radial de Sitter accessibility score whose zero level is the horizon sphere of radius `Rc`. -/
def dSAccessibilityRadius (Rc : Real) (x : E3) : Real :=
  Rc - ‖x‖

/-- Operational de Sitter domain obtained from the effective radius `min(R, H^-1)`. -/
def dSOperationalDomain (H R : Real) : Set E3 :=
  originSegmentOperationalDomain
    (dSAccessibilityRadius (min R (dSHorizonRadius H))) 0

/-- Operational Kottler domain obtained by interval reachability from the peak radius. -/
def kottlerOperationalDomain (M H z2 : Real) : Set Real :=
  intervalOperationalDomain (kottlerPotential M H) z2 (kottlerPeakRadius M H)

/-- Symmetric-sector ambient-causal de Sitter domain:
the path component of the origin inside the ambient accessibility region. -/
def dSAmbientCausalDomain (H R : Real) : Set E3 :=
  ambientPathDomain
    (openAccessibilitySet (dSAccessibilityRadius (min R (dSHorizonRadius H))) 0)
    (0 : E3)

/-- Symmetric-sector ambient-causal Kottler domain:
the path component of the peak radius inside the positive accessible region. -/
def kottlerAmbientCausalDomain (M H z2 : Real) : Set Real :=
  ambientPathDomain
    (positiveClosedAccessibilitySet (kottlerPotential M H) z2)
    (kottlerPeakRadius M H)

/-- Minimal symmetric-sector Lorentzian de Sitter causal domain using the static-patch
metric function directly. -/
def dSTrueLorentzianDomain (H : Real) : Set E3 :=
  originRadialLorentzDomain (StaticSanityCheck.dS_A H)

/-- Minimal symmetric-sector Lorentzian Kottler causal domain using the strict
interior `f(r) > 0` of the static patch. -/
def kottlerTrueLorentzianDomain (M H : Real) : Set Real :=
  intervalRadialLorentzDomain (kottlerPotential M H) (kottlerPeakRadius M H)

@[simp] theorem mem_dSOperationalDomain {H R : Real} {x : E3} :
    x ∈ dSOperationalDomain H R ↔
      originSegmentReachable
        (dSAccessibilityRadius (min R (dSHorizonRadius H))) 0 x := by
  rfl

@[simp] theorem mem_kottlerOperationalDomain {M H z2 r : Real} :
    r ∈ kottlerOperationalDomain M H z2 ↔
      intervalReachable (kottlerPotential M H) z2 (kottlerPeakRadius M H) r := by
  rfl

@[simp] theorem mem_dSAmbientCausalDomain {H R : Real} {x : E3} :
    x ∈ dSAmbientCausalDomain H R ↔
      ambientPathReachableWithin
        (openAccessibilitySet (dSAccessibilityRadius (min R (dSHorizonRadius H))) 0)
        (0 : E3) x := by
  rfl

@[simp] theorem mem_kottlerAmbientCausalDomain {M H z2 r : Real} :
    r ∈ kottlerAmbientCausalDomain M H z2 ↔
      ambientPathReachableWithin
        (positiveClosedAccessibilitySet (kottlerPotential M H) z2)
        (kottlerPeakRadius M H) r := by
  rfl

@[simp] theorem mem_dSTrueLorentzianDomain {H : Real} {x : E3} :
    x ∈ dSTrueLorentzianDomain H ↔ originRadialLorentzReachable (StaticSanityCheck.dS_A H) x := by
  rfl

@[simp] theorem mem_kottlerTrueLorentzianDomain {M H r : Real} :
    r ∈ kottlerTrueLorentzianDomain M H ↔
      intervalRadialLorentzReachable (kottlerPotential M H) (kottlerPeakRadius M H) r := by
  rfl

theorem dSTrueLorentzianDomain_eq_staticPatch {H : Real} (hH : 0 < H) :
    dSTrueLorentzianDomain H = ballDomain (0 : E3) (dSHorizonRadius H) := by
  ext x
  constructor
  · intro hx
    have hxA : 0 < StaticSanityCheck.dS_A H ‖x‖ := by
      simpa [dSTrueLorentzianDomain] using hx 1 ⟨by norm_num, by norm_num⟩
    have hmul : ‖x‖ * H < 1 := by
      unfold StaticSanityCheck.dS_A at hxA
      have hnorm_nonneg : 0 ≤ ‖x‖ := norm_nonneg x
      nlinarith
    have hrad : ‖x‖ < dSHorizonRadius H := by
      unfold dSHorizonRadius
      simpa [one_div, mul_comm] using (lt_div_iff₀ hH).2 hmul
    simpa [ballDomain, Metric.mem_ball] using hrad
  · intro hx t ht
    have hx_ball : ‖x‖ < dSHorizonRadius H := by
      simpa [ballDomain, Metric.mem_ball] using hx
    have ht_abs_le : |t| ≤ 1 := by
      have ht_nonneg : 0 ≤ t := ht.1
      rw [abs_of_nonneg ht_nonneg]
      exact ht.2
    have hnorm_le : ‖t • x‖ ≤ ‖x‖ := by
      rw [norm_smul]
      have hnorm_nonneg : 0 ≤ ‖x‖ := norm_nonneg x
      simpa [Real.norm_eq_abs] using
        (mul_le_mul_of_nonneg_right ht_abs_le hnorm_nonneg)
    have hrad : ‖t • x‖ < dSHorizonRadius H := by
      exact lt_of_le_of_lt hnorm_le hx_ball
    have hmul : ‖t • x‖ * H < 1 := by
      unfold dSHorizonRadius at hrad
      simpa [one_div, mul_comm] using (lt_div_iff₀ hH).1 (by simpa [one_div] using hrad)
    have hcausal : 0 < StaticSanityCheck.dS_A H ‖t • x‖ := by
      unfold StaticSanityCheck.dS_A
      have hmul_nonneg : 0 ≤ ‖t • x‖ * H := by positivity
      have hsq : H ^ 2 * ‖t • x‖ ^ 2 < 1 := by
        nlinarith [hmul, hmul_nonneg]
      linarith
    simpa [dSTrueLorentzianDomain] using hcausal

theorem dSProxyDomain_eq_trueLorentzian_of_ge {H R : Real}
    (hH : 0 < H) (hR : dSHorizonRadius H ≤ R) :
    dSProxyDomain H R = dSTrueLorentzianDomain H := by
  rw [dSProxyDomain_eq_horizon_of_ge hR, ← dSTrueLorentzianDomain_eq_staticPatch (H := H) hH]

theorem dSAmbientCausalDomain_eq_proxyDomain (H R : Real) :
    dSAmbientCausalDomain H R = dSProxyDomain H R := by
  ext x
  constructor
  · intro hx
    have hmem :
        x ∈ openAccessibilitySet (dSAccessibilityRadius (min R (dSHorizonRadius H))) 0 :=
      ambientPathReachableWithin_target_mem hx
    simpa [dSAmbientCausalDomain, dSAccessibilityRadius, dSProxyDomain,
      cappedBallDomain, ballDomain, openAccessibilitySet, Metric.mem_ball] using hmem
  · intro hx
    refine ⟨fun t => t • x, ?_, ?_, ?_, ?_⟩
    · continuity
    · simp
    · simp
    · intro t ht
      have hx_ball :
          ‖x‖ < min R (dSHorizonRadius H) := by
        simpa [dSProxyDomain, cappedBallDomain, ballDomain, Metric.mem_ball] using hx
      have ht_abs_le : |t| ≤ 1 := by
        have ht_nonneg : 0 ≤ t := ht.1
        rw [abs_of_nonneg ht_nonneg]
        exact ht.2
      have hnorm_le : ‖t • x‖ ≤ ‖x‖ := by
        rw [norm_smul]
        have hnorm_nonneg : 0 ≤ ‖x‖ := norm_nonneg x
        simpa [Real.norm_eq_abs] using
          (mul_le_mul_of_nonneg_right ht_abs_le hnorm_nonneg)
      have hseg :
          ‖t • x‖ < min R (dSHorizonRadius H) := by
        exact lt_of_le_of_lt hnorm_le hx_ball
      simpa [dSAmbientCausalDomain, dSAccessibilityRadius, openAccessibilitySet] using hseg

theorem dSOperationalDomain_eq_proxyDomain (H R : Real) :
    dSOperationalDomain H R = dSProxyDomain H R := by
  ext x
  constructor
  · intro hx
    have hmem :=
      hx 1 ⟨by norm_num, by norm_num⟩
    simpa [dSOperationalDomain, dSAccessibilityRadius, dSProxyDomain,
      cappedBallDomain, ballDomain, openAccessibilitySet, Metric.mem_ball] using hmem
  · intro hx t ht
    have hx_ball :
        ‖x‖ < min R (dSHorizonRadius H) := by
      simpa [dSProxyDomain, cappedBallDomain, ballDomain, Metric.mem_ball] using hx
    have ht_abs_le : |t| ≤ 1 := by
      have ht_nonneg : 0 ≤ t := ht.1
      rw [abs_of_nonneg ht_nonneg]
      exact ht.2
    have hnorm_le : ‖t • x‖ ≤ ‖x‖ := by
      rw [norm_smul]
      have hnorm_nonneg : 0 ≤ ‖x‖ := norm_nonneg x
      simpa [Real.norm_eq_abs] using
        (mul_le_mul_of_nonneg_right ht_abs_le hnorm_nonneg)
    have hseg :
        ‖t • x‖ < min R (dSHorizonRadius H) := by
      exact lt_of_le_of_lt hnorm_le hx_ball
    simpa [dSOperationalDomain, dSAccessibilityRadius, openAccessibilitySet] using hseg

theorem dSOperationalDomain_eq_horizon_of_ge {H R : Real}
    (hR : dSHorizonRadius H ≤ R) :
    dSOperationalDomain H R =
      originSegmentOperationalDomain
        (dSAccessibilityRadius (dSHorizonRadius H)) 0 := by
  ext x
  simp [dSOperationalDomain, min_eq_right hR]

theorem dSOperationalDomain_eq_proxy_horizon_of_ge {H R : Real}
    (hR : dSHorizonRadius H ≤ R) :
    dSOperationalDomain H R = ballDomain (0 : E3) (dSHorizonRadius H) := by
  rw [dSOperationalDomain_eq_proxyDomain, dSProxyDomain_eq_horizon_of_ge hR]

theorem dSAmbientCausalDomain_eq_operationalDomain (H R : Real) :
    dSAmbientCausalDomain H R = dSOperationalDomain H R := by
  rw [dSAmbientCausalDomain_eq_proxyDomain, dSOperationalDomain_eq_proxyDomain]

theorem dSAmbientCausalDomain_eq_proxy_horizon_of_ge {H R : Real}
    (hR : dSHorizonRadius H ≤ R) :
    dSAmbientCausalDomain H R = ballDomain (0 : E3) (dSHorizonRadius H) := by
  rw [dSAmbientCausalDomain_eq_proxyDomain, dSProxyDomain_eq_horizon_of_ge hR]

theorem dSAmbientCausalDomain_eq_trueLorentzian_of_ge {H R : Real}
    (hH : 0 < H) (hR : dSHorizonRadius H ≤ R) :
    dSAmbientCausalDomain H R = dSTrueLorentzianDomain H := by
  rw [dSAmbientCausalDomain_eq_proxyDomain, dSProxyDomain_eq_trueLorentzian_of_ge (H := H) (R := R) hH hR]

theorem kottlerOperationalDomain_eq_proxy_of_parameters {M H z2 : Real}
    (hM : 0 < M) (hH : 0 < H)
    (hz2_peak : z2 < kottlerPotential M H (kottlerPeakRadius M H)) :
    kottlerOperationalDomain M H z2 = kottlerRedshiftProxyDomain M H z2 := by
  rcases kottlerRedshiftProxyDomain_eq_Icc_of_parameters
      (M := M) (H := H) (z2 := z2) hM hH hz2_peak with
    ⟨rin, rout, hrin_pos, hrin_lt_peak, hpeak_lt_rout, hroot_in, hroot_out, hproxy⟩
  have hacc :
      positiveClosedAccessibilitySet (kottlerPotential M H) z2 = Set.Icc rin rout := by
    simpa [positiveClosedAccessibilitySet, kottlerRedshiftProxyDomain] using hproxy
  have hanchor : kottlerPeakRadius M H ∈ Set.Icc rin rout := by
    exact ⟨hrin_lt_peak.le, hpeak_lt_rout.le⟩
  have hop :
      kottlerOperationalDomain M H z2 = Set.Icc rin rout := by
    exact intervalOperationalDomain_eq_Icc_of_accessibility_eq_Icc
      (A := kottlerPotential M H) (alpha := z2)
      (anchor := kottlerPeakRadius M H) hacc hanchor
  rw [hop, hproxy]

theorem kottlerLorentzInteriorSet_eq_Ioo_of_two_roots_around_peak
    {M H rin rpeak rout : Real}
    (hH : 0 < H) (hrin : 0 < rin) (hrin_peak : rin < rpeak) (hpeak_rout : rpeak < rout)
    (hpeak : M = H ^ 2 * rpeak ^ 3)
    (hroot_in : kottlerPotential M H rin = 0)
    (hroot_out : kottlerPotential M H rout = 0) :
    radialLorentzInteriorSet (kottlerPotential M H) = Set.Ioo rin rout := by
  ext r
  constructor
  · intro hr
    rcases hr with ⟨hr_pos, hf_pos⟩
    have hr_lt_rout : r < rout := by
      by_contra hnot
      have hrout_le_r : rout ≤ r := not_lt.mp hnot
      have hrout_pos : 0 < rout := lt_trans hrin (lt_trans hrin_peak hpeak_rout)
      have hpeak_pos : 0 < rpeak := lt_trans hrin hrin_peak
      by_cases hEq : r = rout
      · subst hEq
        simp [hroot_out] at hf_pos
      · have hrout_lt_r : rout < r := lt_of_le_of_ne hrout_le_r (by
            exact fun h => hEq h.symm)
        have hfr_lt :
            kottlerPotential M H r < kottlerPotential M H rout :=
          kottlerPotential_lt_of_peak_le_of_lt
            (M := M) (H := H) (rpeak := rpeak) (x := rout) (y := r)
            hH hpeak hpeak_pos hrout_pos hpeak_rout.le hrout_lt_r
        linarith
    have hrin_lt_r : rin < r := by
      by_contra hnot
      have hr_le_rin : r ≤ rin := not_lt.mp hnot
      by_cases hEq : r = rin
      · subst hEq
        simp [hroot_in] at hf_pos
      · have hr_lt_rin : r < rin := lt_of_le_of_ne hr_le_rin hEq
        have hfr_lt :
            kottlerPotential M H r < kottlerPotential M H rin :=
          kottlerPotential_lt_of_lt_of_le_peak
            (M := M) (H := H) (rpeak := rpeak) (x := r) (y := rin)
            hH hpeak hr_pos hr_lt_rin hrin_peak.le
        linarith
    exact ⟨hrin_lt_r, hr_lt_rout⟩
  · intro hr
    rcases hr with ⟨hrin_lt_r, hr_lt_rout⟩
    have hr_pos : 0 < r := lt_trans hrin hrin_lt_r
    refine ⟨hr_pos, ?_⟩
    by_cases hr_peak : r ≤ rpeak
    · have hfr_lt :
          kottlerPotential M H rin < kottlerPotential M H r :=
        kottlerPotential_lt_of_lt_of_le_peak
          (M := M) (H := H) (rpeak := rpeak) (x := rin) (y := r)
          hH hpeak hrin hrin_lt_r hr_peak
      linarith
    · have hpeak_pos : 0 < rpeak := lt_trans hrin hrin_peak
      have hpeak_lt_r : rpeak < r := lt_of_not_ge hr_peak
      have hfr_lt :
          kottlerPotential M H rout < kottlerPotential M H r :=
        kottlerPotential_lt_of_peak_le_of_lt
          (M := M) (H := H) (rpeak := rpeak) (x := r) (y := rout)
          hH hpeak hpeak_pos hr_pos hpeak_lt_r.le hr_lt_rout
      linarith

theorem kottlerTrueLorentzianDomain_eq_Ioo_of_parameters {M H : Real}
    (hM : 0 < M) (hH : 0 < H)
    (h0_peak : 0 < kottlerPotential M H (kottlerPeakRadius M H)) :
    ∃ rin rout : Real,
      0 < rin ∧
      rin < kottlerPeakRadius M H ∧
      kottlerPeakRadius M H < rout ∧
      kottlerPotential M H rin = 0 ∧
      kottlerPotential M H rout = 0 ∧
      kottlerTrueLorentzianDomain M H = Set.Ioo rin rout := by
  rcases exists_kottlerRedshift_roots_around_peak_of_parameters
      (M := M) (H := H) (z2 := 0) hM hH h0_peak with
    ⟨rin, rout, hrin_pos, hrin_lt_peak, hpeak_lt_rout, hroot_in, hroot_out⟩
  have hacc :
      radialLorentzInteriorSet (kottlerPotential M H) = Set.Ioo rin rout := by
    exact kottlerLorentzInteriorSet_eq_Ioo_of_two_roots_around_peak
      (M := M) (H := H) (rin := rin) (rpeak := kottlerPeakRadius M H) (rout := rout)
      hH hrin_pos hrin_lt_peak hpeak_lt_rout
      (kottlerPeakRadius_peak_relation (M := M) (H := H) hM hH) hroot_in hroot_out
  have hanchor : kottlerPeakRadius M H ∈ Set.Ioo rin rout := by
    exact ⟨hrin_lt_peak, hpeak_lt_rout⟩
  refine ⟨rin, rout, hrin_pos, hrin_lt_peak, hpeak_lt_rout, hroot_in, hroot_out, ?_⟩
  exact intervalRadialLorentzDomain_eq_Ioo_of_interior_eq_Ioo
    (f := kottlerPotential M H) (anchor := kottlerPeakRadius M H) hacc hanchor

theorem kottlerApparentHorizonProxyDomain_eq_boundaryClosedLorentzianSector {M H : Real}
    (hM : 0 < M) (hH : 0 < H)
    (h0_peak : 0 < kottlerPotential M H (kottlerPeakRadius M H)) :
    ∃ rin rout : Real,
      0 < rin ∧
      rin < kottlerPeakRadius M H ∧
      kottlerPeakRadius M H < rout ∧
      kottlerPotential M H rin = 0 ∧
      kottlerPotential M H rout = 0 ∧
      kottlerApparentHorizonProxyDomain M H = Set.Icc rin rout ∧
      kottlerTrueLorentzianDomain M H = Set.Ioo rin rout := by
  rcases kottlerTrueLorentzianDomain_eq_Ioo_of_parameters
      (M := M) (H := H) hM hH h0_peak with
    ⟨rin, rout, hrin_pos, hrin_lt_peak, hpeak_lt_rout, hroot_in, hroot_out, hlor⟩
  have hproxy :
      kottlerApparentHorizonProxyDomain M H = Set.Icc rin rout := by
    simpa [kottlerApparentHorizonProxyDomain] using
      kottlerRedshiftProxyDomain_eq_Icc_of_two_roots_around_peak
        (M := M) (H := H) (z2 := 0) (rin := rin) (rpeak := kottlerPeakRadius M H) (rout := rout)
        hH hrin_pos hrin_lt_peak hpeak_lt_rout
        (kottlerPeakRadius_peak_relation (M := M) (H := H) hM hH) hroot_in hroot_out
  exact ⟨rin, rout, hrin_pos, hrin_lt_peak, hpeak_lt_rout, hroot_in, hroot_out, hproxy, hlor⟩

theorem kottlerAmbientCausalDomain_eq_Icc_of_parameters {M H z2 : Real}
    (hM : 0 < M) (hH : 0 < H)
    (hz2_peak : z2 < kottlerPotential M H (kottlerPeakRadius M H)) :
    ∃ rin rout : Real,
      0 < rin ∧
      rin < kottlerPeakRadius M H ∧
      kottlerPeakRadius M H < rout ∧
      kottlerPotential M H rin = z2 ∧
      kottlerPotential M H rout = z2 ∧
      kottlerAmbientCausalDomain M H z2 = Set.Icc rin rout := by
  rcases kottlerRedshiftProxyDomain_eq_Icc_of_parameters
      (M := M) (H := H) (z2 := z2) hM hH hz2_peak with
    ⟨rin, rout, hrin_pos, hrin_lt_peak, hpeak_lt_rout, hroot_in, hroot_out, hproxy⟩
  have hacc :
      positiveClosedAccessibilitySet (kottlerPotential M H) z2 = Set.Icc rin rout := by
    simpa [positiveClosedAccessibilitySet, kottlerRedshiftProxyDomain] using hproxy
  have hanchor : kottlerPeakRadius M H ∈ Set.Icc rin rout := by
    exact ⟨hrin_lt_peak.le, hpeak_lt_rout.le⟩
  refine ⟨rin, rout, hrin_pos, hrin_lt_peak, hpeak_lt_rout, hroot_in, hroot_out, ?_⟩
  exact ambientPathDomain_eq_Icc_of_eq_Icc
    (s := positiveClosedAccessibilitySet (kottlerPotential M H) z2)
    (anchor := kottlerPeakRadius M H) hacc hanchor

theorem kottlerAmbientCausalDomain_eq_proxy_of_parameters {M H z2 : Real}
    (hM : 0 < M) (hH : 0 < H)
    (hz2_peak : z2 < kottlerPotential M H (kottlerPeakRadius M H)) :
    kottlerAmbientCausalDomain M H z2 = kottlerRedshiftProxyDomain M H z2 := by
  rcases kottlerRedshiftProxyDomain_eq_Icc_of_parameters
      (M := M) (H := H) (z2 := z2) hM hH hz2_peak with
    ⟨rin, rout, hrin_pos, hrin_lt_peak, hpeak_lt_rout, hroot_in, hroot_out, hproxy⟩
  have hacc :
      positiveClosedAccessibilitySet (kottlerPotential M H) z2 = Set.Icc rin rout := by
    simpa [positiveClosedAccessibilitySet, kottlerRedshiftProxyDomain] using hproxy
  have hanchor : kottlerPeakRadius M H ∈ Set.Icc rin rout := by
    exact ⟨hrin_lt_peak.le, hpeak_lt_rout.le⟩
  rw [hproxy]
  exact ambientPathDomain_eq_Icc_of_eq_Icc
    (s := positiveClosedAccessibilitySet (kottlerPotential M H) z2)
    (anchor := kottlerPeakRadius M H) hacc hanchor

theorem kottlerAmbientCausalDomain_eq_operational_of_parameters {M H z2 : Real}
    (hM : 0 < M) (hH : 0 < H)
    (hz2_peak : z2 < kottlerPotential M H (kottlerPeakRadius M H)) :
    kottlerAmbientCausalDomain M H z2 = kottlerOperationalDomain M H z2 := by
  rw [kottlerAmbientCausalDomain_eq_proxy_of_parameters (M := M) (H := H) (z2 := z2)
      hM hH hz2_peak,
    kottlerOperationalDomain_eq_proxy_of_parameters (M := M) (H := H) (z2 := z2)
      hM hH hz2_peak]

theorem kottlerOperationalDomain_eq_Icc_of_parameters {M H z2 : Real}
    (hM : 0 < M) (hH : 0 < H)
    (hz2_peak : z2 < kottlerPotential M H (kottlerPeakRadius M H)) :
    ∃ rin rout : Real,
      0 < rin ∧
      rin < kottlerPeakRadius M H ∧
      kottlerPeakRadius M H < rout ∧
      kottlerPotential M H rin = z2 ∧
      kottlerPotential M H rout = z2 ∧
      kottlerOperationalDomain M H z2 = Set.Icc rin rout := by
  rcases kottlerRedshiftProxyDomain_eq_Icc_of_parameters
      (M := M) (H := H) (z2 := z2) hM hH hz2_peak with
    ⟨rin, rout, hrin_pos, hrin_lt_peak, hpeak_lt_rout, hroot_in, hroot_out, hproxy⟩
  refine ⟨rin, rout, hrin_pos, hrin_lt_peak, hpeak_lt_rout, hroot_in, hroot_out, ?_⟩
  rw [kottlerOperationalDomain_eq_proxy_of_parameters (M := M) (H := H) (z2 := z2)
    hM hH hz2_peak]
  exact hproxy

theorem kottlerApparentHorizonAmbientCausalDomain_eq_proxy_of_parameters {M H : Real}
    (hM : 0 < M) (hH : 0 < H)
    (h0_peak : 0 < kottlerPotential M H (kottlerPeakRadius M H)) :
    kottlerAmbientCausalDomain M H 0 = kottlerApparentHorizonProxyDomain M H := by
  simpa [kottlerApparentHorizonProxyDomain] using
    kottlerAmbientCausalDomain_eq_proxy_of_parameters
      (M := M) (H := H) (z2 := 0) hM hH h0_peak

theorem kottlerApparentHorizonOperationalDomain_eq_proxy_of_parameters {M H : Real}
    (hM : 0 < M) (hH : 0 < H)
    (h0_peak : 0 < kottlerPotential M H (kottlerPeakRadius M H)) :
    kottlerOperationalDomain M H 0 = kottlerApparentHorizonProxyDomain M H := by
  simpa [kottlerApparentHorizonProxyDomain] using
    kottlerOperationalDomain_eq_proxy_of_parameters
      (M := M) (H := H) (z2 := 0) hM hH h0_peak

end

end StaticSanityCheck.Causal
