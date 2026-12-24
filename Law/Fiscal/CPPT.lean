import Law.Common
import Law.Prazos.Auxiliares

/-!
# CPPT — Código de Procedimento e de Processo Tributário (DL 433/99, anexo): deadlines and their
# counting, suspension of enforcement and guarantees, instalments, sale, imputation, appeals

## (1) What is formalized
All statutory text is read from `data/dre.sqlite3`, act key `DL 433/1999`, ctx `anexo` (the CPPT
annex; each article has exactly one consolidated fragment there, with the vigor date quoted in its
docstring). General-part rules from other acts are re-stated locally with their own Source line:
LGT (`DL 398/1998 [anexo]`) arts. 43, 44, 52, 57; Código Civil (`DL 47344/1966 [anexo]`) art. 279;
CPC (`Lei 41/2013 [anexo]`) art. 138; LOSJ (`Lei 62/2013 [decreto]`) arts. 28 and 44; ETAF
(`Lei 13/2002 [anexo]`) art. 6.

* **Calendar** (§0): CC 279 b)/c) month arithmetic `addMonths`, proved exact bounds
  `months1`/`months3`/`months4`/`months12` on how many days 1, 3, 4 and 12 months last from any
  valid date (28–31, 89–92, 120–123, 365–366 days).
* **Counting rules** (§1): art. 20 n.º 1 (continuous, CC 279, shift past the weekends and public
  holidays, on which services and courts are closed, `shiftService`); CC 279 e) (judicial holidays
  equated to Sundays for acts "em juízo", `shiftCourt`, which also passes the public holidays); art.
  20 n.º 2 + CPC 138 n.º 1 (suspension during judicial holidays, `cpcEnd`), with the LOSJ art. 28
  holiday calendar including Easter
  (`easter`, Gregorian computus).
* **Deadlines** (§2): arts. 21, 22 n.º 2, 23, 24 n.ºs 1, 2, 8, 61 n.ºs 3, 6, 7, 66 n.ºs 2, 3, 5,
  70 n.º 1, 76 n.º 1, 85 n.º 2, 95-B n.º 2, 102 n.ºs 1, 3, 106, 131 n.º 1, 132 n.º 3,
  133 n.ºs 2–4, 146-B n.ºs 2, 4, 170 n.ºs 1, 2, 4, 171 n.º 2, 183-A n.ºs 1, 3, 4, 7, 9,
  183-B n.º 2, 189 n.º 8, 200 n.ºs 1–2, 201 n.ºs 2, 3, 6, 7, 15, 203 n.ºs 1, 5, 257 n.ºs 1, 4, 6,
  264 n.º 4, 277 n.ºs 1–3, 278 n.ºs 2, 4, 282 n.ºs 1, 4, 283; LGT 57 n.ºs 1, 2, 5.
* **Suspension and guarantee** (§3): art. 169 n.ºs 3, 8, 14, art. 198 n.º 5, art. 198-A n.º 1
  thresholds; art. 199 n.º 6 (debt + interest capped at five years + costs, plus 25 %; instalment
  variant without the 25 % but with interest to the end of the plan), n.º 14 (annual
  reduction by twice the amount paid); art. 137 n.º 3 (arresto cap).
* **Instalments** (§4): art. 196 n.ºs 3 b), 4, 5, 6, 7, 8; art. 198 n.º 5; art. 198-A n.ºs 4, 7;
  art. 200 n.ºs 1, 4 (acceleration rules on payment histories).
* **Sale** (§5): art. 248 n.ºs 2, 3, 5; art. 250 n.º 5; art. 252 n.º 2; art. 253 b); art. 255 a);
  art. 256 n.º 1 f); art. 262 n.º 3; art. 264 n.ºs 2, 4.
* **Juros indemnizatórios** (§6): art. 61 n.º 5 with LGT 43 n.º 3 b), n.º 4.
* **Dação em pagamento** (§7): art. 201 n.º 1 b), n.º 9.
* **Appeals** (§8): art. 280 n.ºs 2, 3, 6 with LOSJ 44 n.º 1 and ETAF 6 n.ºs 3–4; arts. 282, 283.

Units: money in integer cents (`Nat`); rates in milli-percent per year (1 % = 1000); time as day
numbers `Date.toDays`; the unidade de conta `uc` (cents) and interest rates are parameters.
Interest is kept exact by scaling: `S = 36 500 000` (365 days × 100 000) — guarantee values below
are `4 · S ·` the euro-cent amount, so that the 25 % add-on is exact.

## (2) FINDINGS (proved; universally quantified unless marked "concrete")
Deadlines and their composition:
* `months3`, `months4`, `months12`, `months1`: tight day-bounds of CC 279 c) month counts from any valid date.
* `rg_window_exceeds_impugnacao`, `rg_window_exceeds_impugnacao_sem_ferias`: although both run "a
  partir dos factos previstos no n.º 1 do artigo 102.º", the 120-day reclamação graciosa (art. 70
  n.º 1) outlasts the 3-month impugnação (art. 102 n.º 1) by 28 to 31 days before any shift, and
  still ends after it when only weekends and public holidays move both ends.
* The impugnação (`impugnacaoEnd`) is an act in court, so its end also passes the judicial holidays
  (CC 279 e), to which art. 20 n.º 1 refers). The other reading: the petition may be filed during
  them, so only a day on which the services are closed moves the end (`shiftService`).
* `court_reading_inverts` (concrete) + `shiftService_le_shiftCourt`: under the main reading
  (judicial holidays count as Sundays for an act "em juízo") the impugnação deadline can be pushed
  past the reclamação deadline: facts on 16 Apr 2026 ⇒ impugnação until 1 Sep 2026 (47 days later
  than under art. 20 n.º 1 alone) while the reclamação ends 14 Aug 2026.
  `shiftService_le_shiftCourt`: the court reading is never earlier than the art. 20 n.º 1 one
  (universal).
* The oposição (`oposicaoEndCC`, `oposicaoEndCPC`) is presented at the tax enforcement body (art.
  207 n.º 1), so the judicial holidays do not move its end. The other reading: it is an act in
  court, and they do (`shiftCourt`).
* `appealEnd`: an end on a weekend or public holiday passes to the next working day (CPC 138 n.º 2),
  which can fall in the judicial holidays, as in `Law.Prazos.cpcEnd`.
* `via_rg_bounds`: composing art. 70 n.º 1, LGT 57 n.ºs 1 and 5 (4-month decision, then presumed
  denial) and art. 102 n.º 1 d) (3 months from the presumption), a taxpayer who files the
  reclamação on any day r of its window can still impugn until a day in [r + 209, r + 215], so the
  graciosa route extends the last day to impugn to between 209 and 335 days after the facts
  (direct route: 89–92 days). Modelling: the presumption is dated on the last day of the 4-month
  term (`addMonths r 4`), the art. 20 shift is not applied to either term, LGT 57 n.º 4 suspensions
  are ignored, and filing days are restricted to `[E, E + 120]` (unshifted).
* `ppc_tacit_grant_precedes_lgt57`: for a reclamação against a pagamento por conta, the art. 133
  n.º 4 tacit *grant* (90 days) always occurs at least 30 days before the LGT 57 n.º 5 presumed
  *denial* (4 months) — the LGT presumption can never operate there, so the two opposite fictions
  never collide.
* `rh_internal_before_lgt57`: art. 66 n.ºs 3 + 5 (15 days to forward + 60 days to decide) end at
  least 45 days before the LGT 57 n.º 5 presumption, for every filing date.
* `guarantee_lapse_after_lgt57`: the art. 183-A n.º 1 a) one-year guarantee lapse in reclamação
  graciosa comes at least 242 days after the LGT 57 n.º 1 four-month deadline.
* `cpcEnd_ge`, `cpcEnd_no_ferias`, `oposicao_cpc_vs_cc` (concrete): counting the 30-day oposição
  under art. 20 n.º 2 + CPC 138 is never earlier than under art. 20 n.º 1, coincides when no judicial
  holiday intervenes, and for a citação on 10 Jul 2026 ends on 25 Sep 2026 instead of 10 Aug 2026.
* `oposicaoUnica_le`: the single oposição of art. 203 n.º 5 never ends after any of the individual
  deadlines it replaces. `fixed_default_vs_lgt57`: the LGT 57 n.º 2 default of 8 days lies outside
  the art. 23 n.º 1 frame (10–30 days) for deadlines fixed by the AT or the judge.
* `shiftService_ge`, `shiftService_mono`: the art. 20 n.º 1 transfer never goes back and keeps the
  order of the ends.
Suspension and guarantees:
* `threshold_mismatch_169_198A`: art. 169 n.º 3 (automatic 120-day suspension: "inferior a
  5000 €/10 000 €") and arts. 198 n.º 5 / 198-A n.º 1 ("inferior ou igual") disagree exactly at a
  debt of 5 000 € (natural persons) / 10 000 € (legal persons).
* `gGen_cap_const`, `gGen_mono_t`, `gGen_ge`: the art. 199 n.º 6 guarantee is monotone in the
  interest period and frozen after the five-year cap; it is always ≥ 125 % of debt + costs.
* `gInst_le_gGen_short`: for plans up to 36 months (≤ 1 096 days) and interest rates up to 8 %, the
  instalment-plan guarantee (no 25 %, interest to the end of the plan) is never above the general
  one. `gInst_gt_gGen_long`: for the 150-instalment plans of art. 196 n.ºs 6–7 (≥ 4 560 days of
  interest) and any rate ≥ 2,1 %, it is strictly *above* the general one **in the case proved: no
  costs and request at the end of the voluntary period (general interest period 0)** — the "relief"
  can become a burden because the instalment formula has no five-year interest cap. (With 5 years
  of prior interest in the general formula the comparison can go the other way, e.g. at 2,1 %.)
  Modelling: in both formulas interest is computed on the whole dívida exequenda for the whole
  period (not on the declining balance).
* `freeze_cliff`: art. 169 n.º 14 freezes the guarantee value for 30 days after citação; presenting
  it on day 31 instead of day 30 raises it by 31 days of interest plus the 25 % add-on on them, at
  once (when the cap is not reached). Modelling: the citação value counts interest to the later of
  the voluntary-period end and the citação; a later presentation counts it to the presentation date
  (read as the "data do pedido" of art. 199 n.º 6).
* `g14_undercollateral`, `g14_zero_at_half`: under art. 199 n.º 14 (reduction by twice the amount
  paid), any payment short of the full debt leaves the remaining guarantee strictly below the remaining debt, and the
  guarantee is exhausted once half the (capped) amount has been paid. (N.º 14 only covers the
  recovery plans of n.º 13 / art. 196 n.º 7; `P` is the total paid so far, reductions cumulated.)
Instalments:
* `cliff_500uc`: art. 196 n.º 5 makes the maximum number of instalments jump from 36 to at least 50
  between a debt of exactly 500 UC and 500 UC + 1 cent, for every UC.
* `readings_196_6_differ_iff`: the "condições previstas na parte final do número anterior" of
  art. 196 n.ºs 6–7 has two readings (only the 10 UC floor / also the "> 500 UC" condition); a plan
  admissible under reading A but neither under reading B nor under the ordinary n.º 4 regime exists
  exactly for debts in [370 UC, 500 UC]. (Counting plans that n.º 4 already allows, the two readings
  taken alone differ on the wider band [10 UC, 500 UC].)
* `withheld_subset_ordinary`, `ext_subset_recB`, `ext_cap60_binds`: the art. 196 n.º 3 b) regime
  for withheld taxes is a subset of the ordinary one; n.º 5 plans are n.ºs 6–7 plans under either
  reading; the 60-instalment cap of n.º 5 can only be reached from 600 UC on.
* `trig200_1_imp_excl198A`, `excl198A_imp_trig200_4`, `*_strict`, `*_append`: the three
  acceleration/exclusion rules are strictly nested (art. 200 n.º 1 ⊂ 198-A n.º 7 ⊂ 200 n.º 4) and
  stable under further history (`trig200_1_append`, `excl198A_append`, `trig200_4_append`).
  Modelling: the art. 200 n.º 1 30-day cure period after notification is not modelled (the rule
  is read as the trigger for that notification); "três prestações" in 198-A n.º 7 is read as three
  in total, not consecutive. `cliff_dispensa_5000`: one missed instalment accelerates a 5 000 €
  debt of a natural person (guarantee dispensed, art. 198 n.º 5 + 200 n.º 4) but never a 5 000,01 €
  one under art. 200 n.º 1.
Sale and imputation:
* `r1_coherent_250_5`, `r2_incoherent_250_5`: of the two readings of art. 248 n.º 2 ("70 % do
  determinado nos termos do artigo 250.º"), only the one applying 70 % to the art. 250 n.º 1 value
  makes the auction base equal to the base announced under art. 250 n.º 5; the other (70 % of the
  already-reduced 70 %, i.e. 49 %) differs for every positive value.
* `cf_gap_253`: art. 253 b) still uses the 70 % limit of art. 250 n.º 5, while art. 248 n.º 3 admits
  sealed bids from 50 %: for every value ≥ 10 cents there are admissible bids for which the
  art. 253 b) tie procedure does not apply.
* `fazenda_cliff`, `fazenda_mono`, `fazenda_floor_conflict`: art. 255 a) lets the Fazenda acquire a
  good worth just under the debt for at most ⅔ of its value but a good worth the debt for the whole
  debt (jump of ⅓ of the debt); and when the debt is below 20 % of the art. 250 value, no price
  satisfies both art. 255 a) and the art. 248 n.º 5 floor.
* `deposit_nonmono`: art. 256 n.º 1 f) — a buyer at exactly 500 UC must deposit the full price,
  while one at any price in (500 UC, 2 500 UC − 5 cents] may (if the discretionary authorization
  of f) is granted) deposit one fifth, i.e. strictly less.
* Readings: art. 255 a) "dois terços desse valor" is read as ⅔ of the goods' real value; the
  art. 248 n.º 5 20 % floor is applied to the art. 255 acquisition by the Fazenda.
* `r2_capital_share`, `r1_can_starve`: art. 262 n.º 3 read as "half of the capital being
  amortized" guarantees ≥ ⅔ of every partial payment goes to capital; read as "half of the debt's
  capital", small payments may go entirely to interest.
* `suspend264_floor_binds_iff`: a payment of 10 % of the debt (art. 264 n.º 4) can fail the
  art. 264 n.º 2 minimum of ¼ UC — so the 10 % rule is not the binding one — exactly when
  4·⌈D/10⌉ < UC (debts below about 2,5 UC).
Juros indemnizatórios:
* `jiR1_cliff`, `jiR2_lipschitz`: reading LGT 43 n.º 3 b) ("a partir do 30.º dia posterior à
  decisão") as a mere trigger makes the interest jump from 0 to the whole period since payment when
  the credit note slips from day 30 to day 31; reading it as the start of the count is continuous.
Appeals:
* `perSaltum_imp_admissible`: every art. 280 n.º 3 per-saltum appeal also meets the art. 280 n.º 2
  value thresholds; `tca_only_band`: law-only appeals of value in (5 000 €, 30 000 €] go to the TCA.
* `urgent_before_ordinary`: the 15-day urgent appeal (art. 283) always ends before the 30-day
  ordinary one (art. 282 n.º 1, counted under CPC 138), also after both ends pass.

## (3) Deliberately left out
Municipal holidays and tolerância de ponto; the
content of the grounds of impugnação/oposição (arts. 99, 204); competence rules; the procedural
steps without numerical content (arts. 1–19, 25–60, 62–65, 67–69, 71–84, 86–101, 103–105, 107–130,
134–136, 138–168, 172–176, 178–188, 190–195, 197, 199-A, 202, 204–247, 249, 251, 254, 258–261, 263,
265–276, 279, 281, 284–293); art. 77 n.º 1 (agravamento ≤ 5 %), art. 103 n.º 3, art. 199 n.º 7 and
art. 244 n.º 4 (plain constants not tied to any other rule); LGT 52 n.º 5. The
interest-rate values (LGT 44 n.º 3 refers to the general law) and the UC value are parameters.
Art. 254 (arrematação) is flagged revoked in the DB and is not used. 183-A n.º 5 (delay imputable
to the taxpayer) is not modelled.
-/

namespace Law.Fiscal.CPPT
open Law Law.Date

/-! ## §0 Calendar (CC art. 279 b)/c)) -/

theorem isLeap_iff (y : Nat) : isLeap y = true ↔ ((y % 4 = 0 ∧ y % 100 ≠ 0) ∨ y % 400 = 0) := by
  simp [isLeap]

/-- Leap days contributed up to year `Y` in the `toDays` formula. -/
def leapCount (Y : Nat) : Nat := Y / 4 - Y / 100 + Y / 400

theorem yearPart (Y : Nat) : 365 * Y + Y / 4 - Y / 100 + Y / 400 = 365 * Y + leapCount Y := by
  unfold leapCount; have : Y / 100 ≤ Y / 4 := by omega
  omega

theorem leap_step (Y : Nat) :
    leapCount (Y + 1) = leapCount Y + (if isLeap (Y + 1) then 1 else 0) := by
  unfold leapCount
  have a4 : (Y + 1) / 4 = Y / 4 + (if (Y + 1) % 4 = 0 then 1 else 0) := by split <;> omega
  have a100 : (Y + 1) / 100 = Y / 100 + (if (Y + 1) % 100 = 0 then 1 else 0) := by split <;> omega
  have a400 : (Y + 1) / 400 = Y / 400 + (if (Y + 1) % 400 = 0 then 1 else 0) := by split <;> omega
  have : Y / 100 ≤ Y / 4 := by omega
  have hl := isLeap_iff (Y + 1)
  rw [a4, a100, a400]
  cases h : isLeap (Y + 1)
  · have hP : ¬ (((Y + 1) % 4 = 0 ∧ (Y + 1) % 100 ≠ 0) ∨ (Y + 1) % 400 = 0) := by
      intro p; have := hl.mpr p; rw [h] at this; exact Bool.false_ne_true this
    simp only [Bool.false_eq_true, if_false]
    split <;> split <;> split <;> omega
  · have hP := hl.mp h
    simp only [if_true]
    split <;> split <;> split <;> omega

theorem toDays_eq (y m d : Nat) :
    toDays ⟨y, m, d⟩ =
      (if m ≤ 2 then 365 * (y - 1) + leapCount (y - 1) + (153 * (m + 9) + 2) / 5
       else 365 * y + leapCount y + (153 * (m - 3) + 2) / 5) + (d - 1) := by
  by_cases h : m ≤ 2
  · simp only [toDays, if_pos h]; rw [yearPart]
  · simp only [toDays, if_neg h]; rw [yearPart]

theorem dim_bounds (y m : Nat) : 28 ≤ daysInMonth y m ∧ daysInMonth y m ≤ 31 := by
  unfold daysInMonth; split <;> (try split) <;> omega

/-- A calendar-valid date (year ≥ 1). -/
def ValidDate (t : Date) : Prop :=
  1 ≤ t.y ∧ 1 ≤ t.m ∧ t.m ≤ 12 ∧ 1 ≤ t.d ∧ t.d ≤ daysInMonth t.y t.m

/-- Months per CC art. 279 c): "termina às 24 horas do dia que corresponda … mas, se no último mês
não existir dia correspondente, o prazo finda no último dia desse mês".
Source: DL 47344/1966 [anexo] art. 279 c) (vigor 1900-01-01). -/
def addMonths (t : Date) (n : Nat) : Date :=
  let k := (t.m - 1) + n
  let y := t.y + k / 12
  let m := k % 12 + 1
  ⟨y, m, min t.d (daysInMonth y m)⟩

theorem addMonths_valid (t : Date) (n : Nat) (h : ValidDate t) : ValidDate (addMonths t n) := by
  obtain ⟨hy, hm1, hm, hd1, hd⟩ := h
  have := dim_bounds (t.y + (t.m - 1 + n) / 12) ((t.m - 1 + n) % 12 + 1)
  refine ⟨?_, ?_, ?_, ?_, ?_⟩ <;> simp only [addMonths] <;> omega

theorem months_core (y m d : Nat) (hy : 1 ≤ y) (hm1 : 1 ≤ m) (hm : m ≤ 12) (hd1 : 1 ≤ d)
    (hd : d ≤ daysInMonth y m) :
    (toDays ⟨y, m, d⟩ + 28 ≤ toDays (addMonths ⟨y, m, d⟩ 1) ∧
      toDays (addMonths ⟨y, m, d⟩ 1) ≤ toDays ⟨y, m, d⟩ + 31) ∧
    (toDays ⟨y, m, d⟩ + 89 ≤ toDays (addMonths ⟨y, m, d⟩ 3) ∧
      toDays (addMonths ⟨y, m, d⟩ 3) ≤ toDays ⟨y, m, d⟩ + 92) ∧
    (toDays ⟨y, m, d⟩ + 120 ≤ toDays (addMonths ⟨y, m, d⟩ 4) ∧
      toDays (addMonths ⟨y, m, d⟩ 4) ≤ toDays ⟨y, m, d⟩ + 123) ∧
    (toDays ⟨y, m, d⟩ + 365 ≤ toDays (addMonths ⟨y, m, d⟩ 12) ∧
      toDays (addMonths ⟨y, m, d⟩ 12) ≤ toDays ⟨y, m, d⟩ + 366) := by
  obtain ⟨Y, rfl⟩ : ∃ Y, y = Y + 1 := ⟨y - 1, by omega⟩
  have s1 := leap_step Y
  have s2 := leap_step (Y + 1)
  have h12 : m = 1 ∨ m = 2 ∨ m = 3 ∨ m = 4 ∨ m = 5 ∨ m = 6 ∨ m = 7 ∨ m = 8 ∨ m = 9 ∨ m = 10 ∨
      m = 11 ∨ m = 12 := by omega
  cases hb1 : isLeap (Y + 1) <;> cases hb2 : isLeap (Y + 1 + 1) <;>
  rw [hb1] at s1 <;> rw [hb2] at s2 <;>
  rcases h12 with rfl|rfl|rfl|rfl|rfl|rfl|rfl|rfl|rfl|rfl|rfl|rfl <;>
  simp [addMonths, toDays_eq, daysInMonth, hb1, hb2] at hd s1 s2 ⊢ <;> omega

/-- **Finding.** One CC-279 month lasts 28 to 31 days from any valid date. -/
theorem months1 (t : Date) (h : ValidDate t) :
    toDays t + 28 ≤ toDays (addMonths t 1) ∧ toDays (addMonths t 1) ≤ toDays t + 31 := by
  obtain ⟨hy, hm1, hm, hd1, hd⟩ := h
  exact (months_core t.y t.m t.d hy hm1 hm hd1 hd).1

/-- **Finding.** Three months (art. 102 n.º 1) last 89 to 92 days from any valid date. -/
theorem months3 (t : Date) (h : ValidDate t) :
    toDays t + 89 ≤ toDays (addMonths t 3) ∧ toDays (addMonths t 3) ≤ toDays t + 92 := by
  obtain ⟨hy, hm1, hm, hd1, hd⟩ := h
  exact (months_core t.y t.m t.d hy hm1 hm hd1 hd).2.1

/-- **Finding.** Four months (LGT 57 n.º 1) last 120 to 123 days from any valid date. -/
theorem months4 (t : Date) (h : ValidDate t) :
    toDays t + 120 ≤ toDays (addMonths t 4) ∧ toDays (addMonths t 4) ≤ toDays t + 123 := by
  obtain ⟨hy, hm1, hm, hd1, hd⟩ := h
  exact (months_core t.y t.m t.d hy hm1 hm hd1 hd).2.2.1

/-- **Finding.** One year (= 12 months under CC 279 c)) lasts 365 or 366 days. -/
theorem months12 (t : Date) (h : ValidDate t) :
    toDays t + 365 ≤ toDays (addMonths t 12) ∧ toDays (addMonths t 12) ≤ toDays t + 366 := by
  obtain ⟨hy, hm1, hm, hd1, hd⟩ := h
  exact (months_core t.y t.m t.d hy hm1 hm hd1 hd).2.2.2

-- every bound is attained:
example : toDays (addMonths ⟨2027, 2, 1⟩ 1) = toDays ⟨2027, 2, 1⟩ + 28 := by decide
example : toDays (addMonths ⟨2027, 1, 1⟩ 1) = toDays ⟨2027, 1, 1⟩ + 31 := by decide
example : toDays (addMonths ⟨2027, 1, 31⟩ 3) = toDays ⟨2027, 1, 31⟩ + 89 := by decide
example : toDays (addMonths ⟨2026, 7, 1⟩ 3) = toDays ⟨2026, 7, 1⟩ + 92 := by decide
example : toDays (addMonths ⟨2026, 10, 31⟩ 4) = toDays ⟨2026, 10, 31⟩ + 120 := by decide
example : toDays (addMonths ⟨2026, 7, 1⟩ 4) = toDays ⟨2026, 7, 1⟩ + 123 := by decide
example : toDays (addMonths ⟨2026, 7, 1⟩ 12) = toDays ⟨2026, 7, 1⟩ + 365 := by decide
example : toDays (addMonths ⟨2027, 7, 1⟩ 12) = toDays ⟨2027, 7, 1⟩ + 366 := by decide

/-! ## §1 Counting rules: CPPT art. 20, CC art. 279 e), CPC art. 138, LOSJ art. 28 -/

/-- Generic "skip while `p`" with fuel. -/
def skip (p : Nat → Bool) : Nat → Nat → Nat
  | 0, n => n
  | f + 1, n => if p n then skip p f (n + 1) else n

theorem skip_ge (p : Nat → Bool) (f n : Nat) : n ≤ skip p f n := by
  induction f generalizing n with
  | zero => simp [skip]
  | succ f ih => simp only [skip]; split
                 · have := ih (n + 1); omega
                 · omega

theorem skip_of_not (p : Nat → Bool) (f n : Nat) (h : p n = false) : skip p (f + 1) n = n := by
  simp [skip, h]

/-- Easter Sunday (month, day), anonymous Gregorian computus. -/
def easter (Y : Nat) : Nat × Nat :=
  let a := Y % 19
  let b := Y / 100
  let c := Y % 100
  let d := b / 4
  let e := b % 4
  let f := (b + 8) / 25
  let g := (b - f + 1) / 3
  let h := (19 * a + b - d - g + 15) % 30
  let i := c / 4
  let k := c % 4
  let l := (32 + 2 * e + 2 * i - h - k) % 7
  let m := (a + 11 * h + 22 * l) / 451
  ((h + l - 7 * m + 114) / 31, (h + l - 7 * m + 114) % 31 + 1)

example : easter 2026 = (4, 5) := by decide
example : easter 2027 = (3, 28) := by decide

/-- Judicial holidays (as day numbers): "As férias judiciais decorrem de 22 de dezembro a 3 de
janeiro, do Domingo de Ramos à Segunda-Feira de Páscoa e de 16 de julho a 31 de agosto."
Source: Lei 62/2013 [decreto] art. 28 (vigor 1900-01-01). -/
def ferias (n : Nat) : Bool :=
  let t := ofDays n
  let e := toDays ⟨t.y, (easter t.y).1, (easter t.y).2⟩
  (t.m == 12 && t.d ≥ 22) || (t.m == 1 && t.d ≤ 3) || (t.m == 7 && t.d ≥ 16) || t.m == 8 ||
    (e - 7 ≤ n && n ≤ e + 1)

/-- The end of a period, past the weekends and public holidays: «quando os prazos terminarem em dia
em que os serviços ou os tribunais estiverem encerrados, para o primeiro dia útil seguinte».
Source: DL 433/1999 [anexo] art. 20 n.º 1 (vigor 2021-02-27). -/
def shiftService (n : Nat) : Nat := Law.Prazos.roll Law.Prazos.calendario.opn n

theorem shiftService_ge (n : Nat) : n ≤ shiftService n := Law.Prazos.roll_ge _ _

theorem shiftService_mono {a b : Nat} (h : a ≤ b) : shiftService a ≤ shiftService b :=
  Law.Prazos.roll_mono _ h

/-! ### The longest run of closed days

Two fixed holidays are at least six days apart, so ten days in a row always have one on which the
services are open, and `shiftService` keeps a strict order between ends ten days apart. -/

/-- First day, 1 March, of the year `Y` that ends in February. -/
def marchFirst (Y : Nat) : Nat := 365 * Y + leapCount Y

theorem marchFirst_step (Y Z : Nat) (h : Y < Z) : marchFirst Y + 365 ≤ marchFirst Z := by
  induction Z with
  | zero => omega
  | succ Z ih =>
    have hs : marchFirst Z + 365 ≤ marchFirst (Z + 1) := by
      unfold marchFirst leapCount
      omega
    rcases Nat.lt_or_eq_of_le (Nat.le_of_lt_succ h) with hlt | rfl
    · have := ih hlt
      omega
    · exact hs

theorem marchFirst_era (era yoe : Nat) (h : yoe < 400) :
    marchFirst (yoe + era * 400) = era * 146097 + (365 * yoe + yoe / 4 - yoe / 100) := by
  unfold marchFirst leapCount
  omega

theorem easter_offset (y : Nat) : ∃ c, Law.Prazos.easter y = marchFirst y + c ∧ 7 ≤ c ∧ c ≤ 56 := by
  unfold Law.Prazos.easter
  extract_lets a b c d e f g h i k l m
  have hh : h < 30 := Nat.mod_lt _ (by decide)
  have hl : l < 7 := Nat.mod_lt _ (by decide)
  have ha : a < 19 := Nat.mod_lt _ (by decide)
  have hm : m ≤ 1 := by omega
  generalize hs : h + l + 114 - 7 * m = s
  have h1 : 107 ≤ s := by omega
  have h2 : s ≤ 149 := by omega
  refine ⟨(153 * (s / 31 - 3) + 2) / 5 + s % 31, ?_, ?_, ?_⟩
  · simp only [toDays, marchFirst, leapCount]
    rw [if_neg (by omega), if_neg (by omega)]
    omega
  · omega
  · omega

/-- Day `z` as 1 March of its year plus a number of days, read off `ofDays`. -/
theorem ofDays_offset (z : Nat) : ∃ Y doy, z = marchFirst Y + doy ∧ doy < 397 ∧
    (ofDays z).m = (if (5 * doy + 2) / 153 < 10 then (5 * doy + 2) / 153 + 3
      else (5 * doy + 2) / 153 - 9) ∧
    (ofDays z).d = doy - (153 * ((5 * doy + 2) / 153) + 2) / 5 + 1 := by
  let era := z / 146097
  let doe := z - era * 146097
  let yoe := (doe - doe / 1460 + doe / 36524 - doe / 146096) / 365
  have hdoe : doe < 146097 := by omega
  have hy : yoe < 400 := by omega
  have hq : yoe / 4 ≤ doe / 1460 := by omega
  have hc : doe / 36524 ≤ yoe / 100 + 1 := by omega
  have hle : 365 * yoe + yoe / 4 - yoe / 100 ≤ doe := by
    rcases Nat.lt_or_ge (yoe / 100) (doe / 36524) with h | h
    · have : yoe / 4 + 1 ≤ doe / 1460 := by omega
      omega
    · omega
  refine ⟨yoe + era * 400, doe - (365 * yoe + yoe / 4 - yoe / 100), ?_, by omega, rfl, rfl⟩
  rw [marchFirst_era era yoe hy]
  omega

/-- Days after 1 March of the holidays with a fixed date: 25 April to 1 January. -/
def fixedOffset (c : Nat) : Prop :=
  c = 55 ∨ c = 61 ∨ c = 101 ∨ c = 167 ∨ c = 218 ∨ c = 245 ∨ c = 275 ∨ c = 282 ∨ c = 299 ∨ c = 306

theorem holiday_offset (z : Nat) (h : Law.Prazos.holiday z = true) :
    ∃ Y c, z = marchFirst Y + c ∧ c ≤ 306 ∧ (fixedOffset c ∨ z + 2 = Law.Prazos.easter Y ∨
      z = Law.Prazos.easter Y ∨ z = Law.Prazos.easter Y + 60) := by
  simp only [Law.Prazos.holiday, Bool.or_eq_true, beq_iff_eq] at h
  obtain ⟨c, hc, h7, h56⟩ := easter_offset (ofDays z).y
  rcases h with ((h | h) | h) | h
  · obtain ⟨Y, doy, hz, hlt, hm, hd⟩ := ofDays_offset z
    simp only [Law.Prazos.fixedHoliday, Bool.or_eq_true, Bool.and_eq_true, beq_iff_eq, hm, hd] at h
    have hf : fixedOffset doy := by
      unfold fixedOffset
      rcases Nat.lt_or_ge ((5 * doy + 2) / 153) 10 with hmp | hmp
      · simp only [if_pos hmp] at h
        omega
      · simp only [if_neg (Nat.not_lt.mpr hmp)] at h
        omega
    refine ⟨Y, doy, hz, ?_, Or.inl hf⟩
    unfold fixedOffset at hf
    omega
  · exact ⟨_, c - 2, by omega, by omega, Or.inr (Or.inl h)⟩
  · exact ⟨_, c, by omega, by omega, Or.inr (Or.inr (Or.inl h))⟩
  · exact ⟨_, c + 60, by omega, by omega, Or.inr (Or.inr (Or.inr h))⟩

/-- Of two days in a row that are holidays, one has a fixed date. -/
theorem fixed_of_two (z : Nat) (h0 : Law.Prazos.holiday z = true)
    (h1 : Law.Prazos.holiday (z + 1) = true) :
    ∃ Y c, z ≤ marchFirst Y + c ∧ marchFirst Y + c ≤ z + 1 ∧ fixedOffset c := by
  obtain ⟨Y, c, hz, hc, hf⟩ := holiday_offset z h0
  obtain ⟨Z, k, hz', hk, hf'⟩ := holiday_offset (z + 1) h1
  have hYZ : Y = Z := by
    rcases Nat.lt_trichotomy Y Z with h | h | h
    · have := marchFirst_step Y Z h
      omega
    · exact h
    · have := marchFirst_step Z Y h
      omega
  subst hYZ
  rcases hf with hf | hf
  · exact ⟨Y, c, by omega, by omega, hf⟩
  · rcases hf' with hf' | hf'
    · exact ⟨Y, k, by omega, by omega, hf'⟩
    · omega

/-- Four days in a row are never all holidays: the fixed ones are at least six days apart. -/
theorem not_four_holidays (z : Nat) : ∃ k, k < 4 ∧ Law.Prazos.holiday (z + k) = false := by
  apply Classical.byContradiction
  intro hno
  have hall : ∀ k, k < 4 → Law.Prazos.holiday (z + k) = true := fun k hk => by
    cases h : Law.Prazos.holiday (z + k)
    · exact absurd ⟨k, hk, h⟩ hno
    · rfl
  obtain ⟨Y, c, h1, h2, hf⟩ := fixed_of_two z (hall 0 (by omega)) (hall 1 (by omega))
  obtain ⟨Z, k, h3, h4, hf'⟩ := fixed_of_two (z + 2) (hall 2 (by omega)) (hall 3 (by omega))
  unfold fixedOffset at hf hf'
  rcases Nat.lt_trichotomy Y Z with h | h | h
  · have := marchFirst_step Y Z h
    omega
  · subst h
    omega
  · have := marchFirst_step Z Y h
    omega

/-- Ten days in a row always have one on which the services are open. -/
theorem open_within_ten (a : Nat) :
    ∃ z, a ≤ z ∧ z < a + 10 ∧ Law.Prazos.calendario.opn z = true := by
  obtain ⟨k, hk, hh⟩ := not_four_holidays (a + (6 - Law.Prazos.wd (a + 6)))
  refine ⟨a + (6 - Law.Prazos.wd (a + 6)) + k, by omega, by omega, ?_⟩
  have hw : Law.Prazos.wd (a + (6 - Law.Prazos.wd (a + 6)) + k) < 5 := by
    unfold Law.Prazos.wd
    omega
  simp [Law.Prazos.Cal.opn, Law.Prazos.Cal.biz, Law.Prazos.calendario, Law.Prazos.pt, hw, hh]

/-- An end at least ten days earlier is still earlier after it passes. -/
theorem shiftService_lt {a b : Nat} (h : a + 10 ≤ b) : shiftService a < b := by
  obtain ⟨z, h1, h2, h3⟩ := open_within_ten a
  exact Nat.lt_of_le_of_lt (Law.Prazos.firstFrom_le_of _ _ _ z h1 h3) (by omega)

/-- A day on which an act in court can fall due: a working day outside the judicial holidays. -/
def courtDay (n : Nat) : Bool := Law.Prazos.calendario.opn n && !Law.Prazos.calendario.fer n

/-- The end of a period for an act "em juízo": past weekends, public holidays and judicial holidays
("aos domingos e dias feriados são equiparadas as férias judiciais").
Source: DL 433/1999 [anexo] art. 20 n.º 1 (vigor 2021-02-27).
Source: DL 47344/1966 [anexo] art. 279 e) (vigor 1900-01-01). -/
def shiftCourt (n : Nat) : Nat := Law.Prazos.roll courtDay n

/-- CPC 138 n.º 1: "O prazo processual … é contínuo, suspendendo-se, no entanto, durante as férias
judiciais, salvo se a sua duração for igual ou superior a seis meses ou se tratar de atos a praticar
em processos que a lei considere urgentes." `cpcEnd s k` is the k-th non-holiday day after `s`.
Source: Lei 41/2013 [anexo] art. 138 n.º 1 (vigor 1900-01-01); applied by DL 433/1999 [anexo]
art. 20 n.º 2 (vigor 2021-02-27). -/
def cpcEnd (s : Nat) : Nat → Nat
  | 0 => s
  | k + 1 => skip ferias 60 (cpcEnd s k + 1)

/-- **Finding.** Counting under CPC 138 is never earlier than the continuous count. -/
theorem cpcEnd_ge (s k : Nat) : s + k ≤ cpcEnd s k := by
  induction k with
  | zero => simp [cpcEnd]
  | succ k ih => simp only [cpcEnd]; have := skip_ge ferias 60 (cpcEnd s k + 1); omega

/-- **Finding.** If no judicial holiday falls in `(s, s+k]`, the CPC count equals the CC count. -/
theorem cpcEnd_no_ferias (s k : Nat) (h : ∀ j, s < j → j ≤ s + k → ferias j = false) :
    cpcEnd s k = s + k := by
  induction k with
  | zero => simp [cpcEnd]
  | succ k ih =>
    have ih' := ih (fun j h1 h2 => h j h1 (by omega))
    simp only [cpcEnd, ih']
    rw [show s + (k + 1) = s + k + 1 by omega]
    exact skip_of_not _ 59 _ (h _ (by omega) (by omega))

/-- The end never goes back. -/
theorem shiftCourt_ge (n : Nat) : n ≤ shiftCourt n := Law.Prazos.roll_ge _ _

/-- The shift is never longer than the 64 days searched. -/
theorem shiftCourt_le (n : Nat) : shiftCourt n ≤ n + 64 := Law.Prazos.roll_le _ _

theorem shiftCourt_mono {a b : Nat} (h : a ≤ b) : shiftCourt a ≤ shiftCourt b :=
  Law.Prazos.roll_mono _ h

/-- Under the court reading the end is never earlier than under the plain art. 20 n.º 1 shift. -/
theorem shiftService_le_shiftCourt (n : Nat) : shiftService n ≤ shiftCourt n :=
  Law.Prazos.roll_sub _ _ (fun _ h => (Bool.and_eq_true_iff.mp h).1) n

/-- Three months from 25 January 2025 end on a holiday, Friday, 25 April: a service and the court
move the end to Monday the 28th. -/
example : shiftService (toDays ⟨2025, 4, 25⟩) = toDays ⟨2025, 4, 28⟩ ∧
    shiftCourt (toDays ⟨2025, 4, 25⟩) = toDays ⟨2025, 4, 28⟩ := by
  decide +kernel

/-- **Finding (concrete).** Oposição (art. 203 n.º 1 a), 30 days) after a citação on Friday
10 July 2026: under art. 20 n.º 1 it ends on Monday 10 August 2026 (9 August is a Sunday); counted
under art. 20 n.º 2 + CPC 138 it ends on Friday 25 September 2026 — 46 days later. -/
theorem oposicao_cpc_vs_cc :
    ofDays (shiftService (toDays ⟨2026, 7, 10⟩ + 30)) = ⟨2026, 8, 10⟩ ∧
    ofDays (shiftService (cpcEnd (toDays ⟨2026, 7, 10⟩) 30)) = ⟨2026, 9, 25⟩ := by decide +kernel

/-! ## §2 Deadlines -/

/-- Art. 102 n.º 1: "A impugnação será apresentada no prazo de três meses contados a partir dos
factos seguintes: a) Termo do prazo para pagamento voluntário …; d) Formação da presunção de
indeferimento tácito; …". n.º 3: "Se o fundamento for a nulidade, a impugnação pode ser deduzida a
todo o tempo." Result: last day as a day number (`none` = no deadline), passed as for an act in
court.
Source: DL 433/1999 [anexo] art. 102 n.ºs 1, 3 (vigor 2015-01-01). -/
def impugnacaoEnd (facts : Date) (nulidade : Bool) : Option Nat :=
  if nulidade then none else some (shiftCourt (toDays (addMonths facts 3)))

example : impugnacaoEnd ⟨2025, 1, 25⟩ false = some (toDays ⟨2025, 4, 28⟩) := by decide +kernel

/-- Art. 70 n.º 1: "será apresentada no prazo de 120 dias contados a partir dos factos previstos no
n.º 1 do artigo 102.º".
Source: DL 433/1999 [anexo] art. 70 n.º 1 (vigor 2007-01-01). -/
def rgEnd (facts : Date) : Nat := shiftService (toDays facts + 120)

/-- 120 days from 26 December 2024 end on Friday, 25 April 2025, a holiday: the last day is the
28th. -/
example : rgEnd ⟨2024, 12, 26⟩ = toDays ⟨2025, 4, 28⟩ := by decide +kernel

/-- **Finding.** For every valid date of the facts, the reclamação window (120 days) strictly
exceeds the impugnação window (3 months), by 28 to 31 days (before the art. 20 shift). -/
theorem rg_window_exceeds_impugnacao (E : Date) (h : ValidDate E) :
    toDays (addMonths E 3) + 28 ≤ toDays E + 120 ∧ toDays E + 120 ≤ toDays (addMonths E 3) + 31 := by
  have := months3 E h; omega

/-- **Finding.** …and it still ends after it once weekends and public holidays move both ends.
With the judicial holidays, which move only the impugnação, it can be the other way round
(`court_reading_inverts`). -/
theorem rg_window_exceeds_impugnacao_sem_ferias (E : Date) (h : ValidDate E) :
    shiftService (toDays (addMonths E 3)) < rgEnd E := by
  have := months3 E h
  exact Nat.lt_of_lt_of_le (shiftService_lt (by omega)) (shiftService_ge _)

/-- **Finding (concrete).** Under the main reading (impugnação is an act "em juízo"), facts on
16 April 2026 give an impugnação deadline of 1 September 2026 — after the reclamação deadline of
14 August 2026, and 47 days after the art. 20 n.º 1 reading (Thursday 16 July 2026). -/
theorem court_reading_inverts :
    ofDays (shiftService (toDays (addMonths ⟨2026, 4, 16⟩ 3))) = ⟨2026, 7, 16⟩ ∧
    impugnacaoEnd ⟨2026, 4, 16⟩ false = some (toDays ⟨2026, 9, 1⟩) ∧
    ofDays (rgEnd ⟨2026, 4, 16⟩) = ⟨2026, 8, 14⟩ ∧
    rgEnd ⟨2026, 4, 16⟩ < shiftCourt (toDays (addMonths ⟨2026, 4, 16⟩ 3)) ∧
    shiftCourt (toDays (addMonths ⟨2026, 4, 16⟩ 3)) =
      shiftService (toDays (addMonths ⟨2026, 4, 16⟩ 3)) + 47 := by decide +kernel

/-- LGT 57 n.º 1: "O procedimento tributário deve ser concluído no prazo de quatro meses"; n.º 5:
"o incumprimento do prazo referido no n.º 1, contado a partir da entrada da petição do contribuinte
no serviço competente …, faz presumir o seu indeferimento para efeitos de recurso hierárquico,
recurso contencioso ou impugnação judicial." CPPT art. 106: "A reclamação graciosa presume-se
indeferida para efeito de impugnação judicial após o termo do prazo legal de decisão".
Source: DL 398/1998 [anexo] art. 57 n.ºs 1, 5 (vigor 2021-02-27); DL 433/1999 [anexo] art. 106
(vigor 1900-01-01). -/
def presumedDenial (filed : Date) : Date := addMonths filed 4

/-- Impugnação after presumed denial (art. 102 n.º 1 d)), before the art. 20 shift. -/
def impugViaRG (filed : Date) : Nat := toDays (addMonths (presumedDenial filed) 3)

/-- **Finding.** Whatever day `r` of the 120-day window the reclamação is filed on, impugnação after
the LGT 57 n.º 5 presumption remains possible until a day in `[r + 209, r + 215]`; measured from the
facts, the graciosa route ends between 209 and 335 days after them (direct route: 89–92). -/
theorem via_rg_bounds (E r : Date) (hE : ValidDate E) (hr : ValidDate r)
    (h1 : toDays E ≤ toDays r) (h2 : toDays r ≤ toDays E + 120) :
    toDays r + 209 ≤ impugViaRG r ∧ impugViaRG r ≤ toDays r + 215 ∧
    toDays E + 209 ≤ impugViaRG r ∧ impugViaRG r ≤ toDays E + 335 ∧
    toDays (addMonths E 3) < impugViaRG r := by
  have a := months4 r hr
  have b := months3 (presumedDenial r) (addMonths_valid r 4 hr)
  have c := months3 E hE
  unfold impugViaRG presumedDenial at *
  omega

/-- Art. 133 n.º 2: reclamação "no prazo de 30 dias após o pagamento indevido"; n.º 3: "Caso a
reclamação seja expressamente indeferida, o contribuinte poderá impugnar, no prazo de 30 dias";
n.º 4: "Decorridos 90 dias após a sua apresentação sem que tenha sido indeferida, considera-se a
reclamação tacitamente deferida."
Source: DL 433/1999 [anexo] art. 133 n.ºs 2–4 (vigor 1900-01-01). -/
def ppcTacitGrant (filed : Date) : Nat := toDays filed + 90

/-- **Finding.** The art. 133 n.º 4 tacit grant always occurs ≥ 30 days before the LGT 57 n.º 5
presumed denial of the same reclamação. -/
theorem ppc_tacit_grant_precedes_lgt57 (r : Date) (h : ValidDate r) :
    ppcTacitGrant r + 30 ≤ toDays (presumedDenial r) := by
  have := months4 r h; unfold ppcTacitGrant presumedDenial; omega

/-- Art. 66 n.º 2: recurso hierárquico "no prazo de 30 dias a contar da notificação"; n.º 3: "devem
… subir no prazo de 15 dias"; n.º 5: "serão decididos no prazo máximo de 60 dias". Art. 76 n.º 1
applies the same 30 days to the denial of a reclamação.
Source: DL 433/1999 [anexo] art. 66 n.ºs 2, 3, 5 (vigor 2013-01-01); art. 76 n.º 1 (vigor 2021-02-27). -/
def rhFilingDays : Nat := 30
def rhForwardDays : Nat := 15
def rhDecisionDays : Nat := 60

/-- **Finding.** The internal art. 66 timetable of a recurso hierárquico (forward + decide) ends at
least 45 days before the LGT 57 n.º 5 presumption of denial, for every filing date. -/
theorem rh_internal_before_lgt57 (r : Date) (h : ValidDate r) :
    toDays r + rhForwardDays + rhDecisionDays + 45 ≤ toDays (presumedDenial r) := by
  have := months4 r h; unfold presumedDenial rhForwardDays rhDecisionDays; omega

/-- Art. 183-A n.º 1 a): the guarantee lapses "automaticamente se a reclamação graciosa não estiver
decidida no prazo de um ano a contar da data da sua interposição"; b) 4 years in impugnação /
oposição; n.º 4: "+ seis meses quando houver recurso a prova pericial"; n.º 3: maintenance "por um
período máximo adicional não renovável até dois anos".
Source: DL 433/1999 [anexo] art. 183-A n.ºs 1, 3, 4 (vigor 2021-02-27). -/
def guaranteeLapseRG (filed : Date) (pericia : Bool) : Date :=
  addMonths filed (12 + if pericia then 6 else 0)

def guaranteeLapseJudicialMax (filed : Date) (pericia : Bool) : Date :=
  addMonths filed (48 + (if pericia then 6 else 0) + 24)

/-- **Finding.** The one-year guarantee lapse of art. 183-A n.º 1 a) comes ≥ 242 days after the
LGT 57 n.º 1 four-month decision deadline of the same reclamação. -/
theorem guarantee_lapse_after_lgt57 (r : Date) (h : ValidDate r) :
    toDays (presumedDenial r) + 242 ≤ toDays (guaranteeLapseRG r false) := by
  have := months4 r h; have := months12 r h
  unfold presumedDenial guaranteeLapseRG; simp only [Bool.false_eq_true, if_false, Nat.add_zero]; omega

/-- Art. 203 n.º 1: "A oposição deve ser deduzida no prazo de 30 dias a contar: a) Da citação
pessoal …"; n.º 5: a single oposição for several citações "até ao termo do prazo que começou a
correr em primeiro lugar".
Source: DL 433/1999 [anexo] art. 203 n.ºs 1, 5 (vigor 2019-11-16). -/
def oposicaoEndCC (citacao : Nat) : Nat := shiftService (citacao + 30)
def oposicaoEndCPC (citacao : Nat) : Nat := shiftService (cpcEnd citacao 30)

/-- 30 days from 26 March 2025 end on Friday, 25 April, a holiday. -/
example : oposicaoEndCC (toDays ⟨2025, 3, 26⟩) = toDays ⟨2025, 4, 28⟩ := by decide +kernel

/-- Single oposição for several citações: the earliest-running term. -/
def oposicaoUnica (cits : List Nat) (c0 : Nat) : Nat := oposicaoEndCC (cits.foldl min c0)

/-- **Finding.** The CPC reading of the oposição deadline is never earlier than the CC reading. -/
theorem oposicao_cpc_ge_cc (c : Nat) : oposicaoEndCC c ≤ oposicaoEndCPC c :=
  shiftService_mono (cpcEnd_ge c 30)

theorem foldl_min_le (l : List Nat) (c0 : Nat) : l.foldl min c0 ≤ c0 ∧ ∀ x ∈ l, l.foldl min c0 ≤ x := by
  induction l generalizing c0 with
  | nil => simp
  | cons a l ih =>
    simp only [List.foldl_cons, List.mem_cons]
    have := ih (min c0 a)
    refine ⟨by omega, ?_⟩
    rintro x (rfl | hx)
    · omega
    · exact this.2 x hx

/-- **Finding.** The single oposição of art. 203 n.º 5 never ends after any individual deadline. -/
theorem oposicaoUnica_le (cits : List Nat) (c0 : Nat) :
    ∀ c ∈ c0 :: cits, oposicaoUnica cits c0 ≤ oposicaoEndCC c := by
  intro c hc
  have := foldl_min_le cits c0
  unfold oposicaoUnica oposicaoEndCC
  apply shiftService_mono
  simp only [List.mem_cons] at hc
  rcases hc with rfl | hc
  · omega
  · have := this.2 c hc; omega

/-- Art. 282 n.º 1: "O prazo para a interposição de recurso é de 30 dias"; n.º 4: "+10 dias" if the
appeal concerns recorded evidence; art. 283: "Nos processos urgentes, os recursos são interpostos no
prazo de 15 dias". Urgent processes are not suspended in judicial holidays (CPC 138 n.º 1).
Source: DL 433/1999 [anexo] art. 282 n.ºs 1, 4 (vigor 2019-11-16); art. 283 (vigor 2019-11-16). -/
def appealEnd (notif : Nat) (urgent provaGravada : Bool) : Nat :=
  if urgent then shiftService (notif + 15)
  else shiftService (cpcEnd notif (30 + if provaGravada then 10 else 0))

/-- 15 days from 10 April 2025 end on Friday, 25 April, a holiday. -/
example : appealEnd (toDays ⟨2025, 4, 10⟩) true false = toDays ⟨2025, 4, 28⟩ := by decide +kernel

/-- **Finding.** The urgent appeal period always ends before the ordinary one, also after both ends
pass. -/
theorem urgent_before_ordinary (n : Nat) (pg : Bool) :
    appealEnd n true pg < appealEnd n false pg := by
  have := cpcEnd_ge n (30 + if pg then 10 else 0)
  simp only [appealEnd, if_true, Bool.false_eq_true, if_false]
  exact Nat.lt_of_lt_of_le (shiftService_lt (by omega)) (shiftService_ge _)

/-- Remaining numerical deadlines, transcribed as data (days unless stated).
Sources (all DL 433/1999 [anexo]): art. 21 a)–b) (vigor 1900-01-01): 10 / 5 / 20; art. 22 n.º 2
(vigor 2019-11-16): 20 / 30; art. 23 n.ºs 1–2 (vigor 2021-02-27): 10–30, default 10; art. 24
n.ºs 1, 2, 4, 5, 8 (vigor 2025-07-01): 3 / 5 days, validity 1 year (4 months for "situação
tributária regularizada"), prorrogation by 1 year up to 3, cartas precatórias 60 days; art. 61
n.ºs 3, 6, 7 (vigor 1900-01-01): 90 / 120 / 30; art. 85 n.º 2 (vigor 1900-01-01): 30; art. 95-B
n.º 2 (vigor 1900-01-01): 10; art. 131 n.º 1 and 132 n.º 3 (vigor 2015-01-01): 2 years; art. 146-B
n.ºs 2, 4 (vigor 2001-01-01): 10 / 10; art. 170 n.ºs 1, 2, 4 (vigor 2013-01-01): 15 / 30 / 10;
art. 171 n.º 2: 30; art. 177: 1 year; art. 183-A n.ºs 7, 9: 30 / 5; art. 183-B n.º 2 (vigor
2019-11-16): 30; art. 189 n.º 8 (vigor 2012-01-01): 15; art. 200 n.ºs 1–2: 30 / 30; art. 201 n.ºs 2,
3, 6, 7, 15 (vigor 2002-01-01): 10 / 30 / 5 / 10 / 5; art. 257 n.º 1 a)–c), 4, 6 (vigor 2012-01-01):
90 / 30 / 15 / 45 / 10; art. 264 n.º 4 (vigor 2021-02-27): 30; art. 277 n.ºs 1–3 (vigor
2002-01-01): 10 / 10 / 30; art. 278 n.ºs 2, 4 (vigor 2021-02-27): 8 / 8. -/
inductive Deadline
  | despacho | despachoExpediente | sentenca | mpPrimeira | mpSuperior | fixadoDefault
  | certidaoInformatizada | certidaoOutra | precatoria
  | jiPagamento | jiReclamacao | jiReclamacaoJudicial | pagamentoVoluntarioDefault | correcaoErros
  | sigiloRecurso | sigiloOposicao | dispensaGarantia | dispensaSuperveniente | dispensaDecisao
  | indemnizacaoGarantia | caducidadeDecisao | cancelamentoGarantia | cancelamento183B
  | prestacoesAposDecisao | regularizarPrestacoes | garantePagamento
  | dacaoEnvio | dacaoAvaliacao | dacaoPreparo | dacaoJuncao | dacaoDesistencia
  | anulacaoVendaOnus | anulacaoVendaOposicao | anulacaoVendaOutros | anulacaoDecisao | anulacaoNotificacao
  | suspensaoVenda264 | reclamacao277 | revogacao277 | revogacao277Outra | resposta278 | subida278
  deriving DecidableEq, Repr

def Deadline.days : Deadline → Nat
  | .despacho => 10 | .despachoExpediente => 5 | .sentenca => 20 | .mpPrimeira => 20
  | .mpSuperior => 30 | .fixadoDefault => 10 | .certidaoInformatizada => 3 | .certidaoOutra => 5
  | .precatoria => 60 | .jiPagamento => 90 | .jiReclamacao => 120 | .jiReclamacaoJudicial => 30
  | .pagamentoVoluntarioDefault => 30 | .correcaoErros => 10 | .sigiloRecurso => 10
  | .sigiloOposicao => 10 | .dispensaGarantia => 15 | .dispensaSuperveniente => 30
  | .dispensaDecisao => 10 | .indemnizacaoGarantia => 30 | .caducidadeDecisao => 30
  | .cancelamentoGarantia => 5 | .cancelamento183B => 30 | .prestacoesAposDecisao => 15
  | .regularizarPrestacoes => 30 | .garantePagamento => 30 | .dacaoEnvio => 10
  | .dacaoAvaliacao => 30 | .dacaoPreparo => 5 | .dacaoJuncao => 10 | .dacaoDesistencia => 5
  | .anulacaoVendaOnus => 90 | .anulacaoVendaOposicao => 30 | .anulacaoVendaOutros => 15
  | .anulacaoDecisao => 45 | .anulacaoNotificacao => 10 | .suspensaoVenda264 => 30
  | .reclamacao277 => 10 | .revogacao277 => 10 | .revogacao277Outra => 30 | .resposta278 => 8
  | .subida278 => 8

/-- Art. 23 n.º 1: a deadline fixed by the AT or the judge "não pode ser inferior a 10 nem superior a
30 dias"; n.º 2: default 10.
Source: DL 433/1999 [anexo] art. 23 (vigor 2021-02-27). -/
def fixedOK (k : Nat) : Prop := 10 ≤ k ∧ k ≤ 30

/-- LGT 57 n.º 2: "Os actos do procedimento tributário devem ser praticados no prazo de oito dias,
salvo disposição legal em sentido contrário."
Source: DL 398/1998 [anexo] art. 57 n.º 2 (vigor 2021-02-27). -/
def lgt57_2 : Nat := 8

/-- **Finding.** The art. 23 n.º 2 default (10 days) satisfies the art. 23 n.º 1 frame, but the LGT
57 n.º 2 default of 8 days for procedural acts lies *outside* that frame: an AT-fixed deadline can
never be as short as the general LGT one. -/
theorem fixed_default_vs_lgt57 : fixedOK Deadline.fixadoDefault.days ∧ ¬ fixedOK lgt57_2 := by
  refine ⟨?_, ?_⟩ <;> simp [fixedOK, lgt57_2, Deadline.days]

/-- **Finding.** Art. 257: the three windows to request annulment of a sale are strictly nested
(15 < 30 < 90), and the art. 257 n.º 1 b) window equals the 30-day oposição of art. 203 n.º 1 a)
it substitutes for. -/
theorem anulacao_nested :
    Deadline.anulacaoVendaOutros.days < Deadline.anulacaoVendaOposicao.days ∧
    Deadline.anulacaoVendaOposicao.days < Deadline.anulacaoVendaOnus.days ∧
    Deadline.anulacaoVendaOposicao.days = 30 := by decide

/-- Art. 61 n.º 6 reclamação of unpaid juros indemnizatórios (120 days) has the same length as the
art. 70 n.º 1 reclamação graciosa; the art. 61 n.º 3 payment deadline (90 days) is shorter. -/
theorem ji_deadlines : Deadline.jiReclamacao.days = 120 ∧ Deadline.jiPagamento.days < 120 := by decide

/-! ## §3 Suspension of enforcement and guarantees -/

/-- Art. 169 n.º 3: suspension "por um período máximo de 120 dias … para dívidas … de valor
inferior a 5000 (euro) para pessoas singulares, ou 10 000 (euro) para pessoas coletivas".
Source: DL 433/1999 [anexo] art. 169 n.º 3 (vigor 1900-01-01). -/
def autoSusp169 (natural : Bool) (debt : Nat) : Prop :=
  debt < (if natural then 500000 else 1000000)

/-- Art. 198 n.º 5: "É dispensada a prestação de garantia para dívidas de valor inferior ou igual a
(euro) 5000 para pessoas singulares, ou a (euro) 10 000 para pessoas coletivas."; art. 198-A n.º 1:
plano oficioso for debts "de valor inferior ou igual a (euro) 5000 … ou a (euro) 10 000".
Source: DL 433/1999 [anexo] art. 198 n.º 5 (vigor 2022-07-01); art. 198-A n.º 1 (vigor 2022-07-01). -/
def dispensa198 (natural : Bool) (debt : Nat) : Prop :=
  debt ≤ (if natural then 500000 else 1000000)

/-- **Finding.** The art. 169 n.º 3 and art. 198 n.º 5 / 198-A n.º 1 thresholds disagree exactly at
5 000 € (natural persons) / 10 000 € (legal persons): such a debt gets the official plan and the
dispensation of guarantee, but not the automatic suspension to which art. 198-A n.º 3 refers. -/
theorem threshold_mismatch_169_198A (natural : Bool) (debt : Nat) :
    (dispensa198 natural debt ∧ ¬ autoSusp169 natural debt) ↔
      debt = (if natural then 500000 else 1000000) := by
  unfold dispensa198 autoSusp169; cases natural <;> simp <;> omega

/-- Interest scale: 365 days × 100 000 (rate in milli-percent per year). -/
def S : Nat := 36500000

/-- Art. 199 n.º 6: "A garantia é prestada pelo valor da dívida exequenda, juros de mora contados até
ao termo do prazo de pagamento voluntário ou à data do pedido, quando posterior, com o limite de
cinco anos, e custas na totalidade, acrescida de 25 % da soma daqueles valores".
`gGen D C r t L` = 4·S·guarantee, with `t` interest days, `L` the five-year cap in days, `r` the
juros de mora rate (LGT 44 n.º 3, a parameter).
Source: DL 433/1999 [anexo] art. 199 n.º 6 (vigor 1900-01-01). -/
def gGen (D C r t L : Nat) : Nat := 5 * (S * (D + C) + D * r * min t L)

/-- Same article, instalment-plan variant: "exceto no caso dos planos prestacionais onde a garantia é
prestada pelo valor da dívida exequenda, juros de mora contados até ao termo do prazo do plano de
pagamento concedido e custas na totalidade" (no 25 %, no five-year cap). Same 4·S scale.
Source: DL 433/1999 [anexo] art. 199 n.º 6 (vigor 1900-01-01). -/
def gInst (D C r T : Nat) : Nat := 4 * (S * (D + C) + D * r * T)

/-- **Finding.** The general guarantee is frozen once the interest period reaches the cap. -/
theorem gGen_cap_const (D C r t L : Nat) (h : L ≤ t) : gGen D C r t L = gGen D C r L L := by
  unfold gGen; rw [Nat.min_eq_right h, Nat.min_self]

theorem gGen_mono_t (D C r t t' L : Nat) (h : t ≤ t') : gGen D C r t L ≤ gGen D C r t' L := by
  unfold gGen
  have : D * r * min t L ≤ D * r * min t' L := Nat.mul_le_mul_left _ (by omega)
  omega

/-- **Finding.** The general guarantee is always at least 125 % of debt + costs. -/
theorem gGen_ge (D C r t L : Nat) : 5 * (S * (D + C)) ≤ gGen D C r t L := by
  unfold gGen; omega

/-- **Finding.** Plans up to 36 months (≤ 1 096 days) at rates ≤ 8 %: the instalment guarantee never
exceeds the general guarantee (for every debt, cost and interest period). -/
theorem gInst_le_gGen_short (D C r t L T : Nat) (hr : r ≤ 8000) (hT : T ≤ 1096) :
    gInst D C r T ≤ gGen D C r t L := by
  unfold gInst gGen S
  have h1 : D * r * T ≤ D * 8000 * 1096 :=
    Nat.mul_le_mul (Nat.mul_le_mul_left _ hr) hT
  omega

/-- **Finding.** 150-instalment plans (art. 196 n.ºs 6–7, ≥ 4 560 days), request at the end of the
voluntary period (no prior interest), no costs, rate ≥ 2,1 %: the instalment guarantee is
strictly *above* the general one for every positive debt. -/
theorem gInst_gt_gGen_long (D r T L : Nat) (hD : 0 < D) (hr : 2100 ≤ r) (hT : 4560 ≤ T) :
    gGen D 0 r 0 L < gInst D 0 r T := by
  unfold gInst gGen S
  have h1 : D * 2100 * 4560 ≤ D * r * T :=
    Nat.mul_le_mul (Nat.mul_le_mul_left _ hr) hT
  simp only [Nat.zero_min, Nat.mul_zero, Nat.add_zero]
  omega

/-- Art. 169 n.º 14: "O valor da garantia é o que consta da citação, nos casos em que seja
apresentada nos 30 dias posteriores à citação." Interest runs from `due` to the later of the end of
the voluntary period `vp` and the relevant date (art. 199 n.º 6).
Source: DL 433/1999 [anexo] art. 169 n.º 14 (vigor 1900-01-01). -/
def g169 (D C r L due vp cit pres : Nat) : Nat :=
  if pres ≤ cit + 30 then gGen D C r (max vp cit - due) L else gGen D C r (max vp pres - due) L

/-- **Finding.** Presenting the guarantee on day 31 after citação instead of day 30 raises it by
exactly 31 days of interest plus 25 % (scaled: 5·D·r·31 in units of 1/(4·S) cent) whenever the
five-year cap is not yet reached. -/
theorem freeze_cliff (D C r L due vp cit : Nat) (h1 : vp ≤ cit) (h2 : due ≤ vp)
    (hL : cit + 31 - due ≤ L) :
    g169 D C r L due vp cit (cit + 31) = g169 D C r L due vp cit (cit + 30) + 5 * (D * r * 31) := by
  unfold g169 gGen
  simp only [show ¬ (cit + 31 ≤ cit + 30) by omega, if_false, Nat.le_refl, if_true]
  rw [Nat.max_eq_right h1, Nat.max_eq_right (by omega : vp ≤ cit + 31),
    Nat.min_eq_left hL, Nat.min_eq_left (by omega : cit - due ≤ L)]
  have : cit + 31 - due = (cit - due) + 31 := by omega
  rw [this, Nat.mul_add (D * r)]
  omega

/-- Art. 199 n.º 14: guarantees "mantêm-se até ao limite máximo da quantia exequenda, sendo reduzidas
anualmente no dobro do montante efetivamente pago em prestações".
Source: DL 433/1999 [anexo] art. 199 n.º 14 (vigor 1900-01-01). -/
def g14 (G D P : Nat) : Nat := min G D - 2 * P

/-- **Finding.** After any positive payment `P < D`, the remaining guarantee is strictly below the
remaining debt `D − P`. -/
theorem g14_undercollateral (G D P : Nat) (hP : 0 < P) (hPD : P < D) : g14 G D P < D - P := by
  unfold g14; omega

/-- **Finding.** The guarantee is exhausted once half of the (capped) guarantee has been paid. -/
theorem g14_zero_at_half (G D P : Nat) (h : min G D ≤ 2 * P) : g14 G D P = 0 := by
  unfold g14; omega

/-- Art. 137 n.º 3: "O arresto caducará ainda na medida do que exceder o montante suficiente para
garantir o tributo, juros compensatórios liquidados e o acrescido relativo aos 6 meses posteriores."
Source: DL 433/1999 [anexo] art. 137 n.º 3 (vigor 2005-01-01). -/
def arrestoCap (tax jc acrescido6m : Nat) : Nat := tax + jc + acrescido6m

def arrestoEffective (seized tax jc a : Nat) : Nat := min seized (arrestoCap tax jc a)

theorem arresto_le_cap (seized tax jc a : Nat) : arrestoEffective seized tax jc a ≤ arrestoCap tax jc a :=
  Nat.min_le_right _ _

/-! ## §4 Instalments (arts. 196, 198, 198-A, 200) -/

/-- Art. 196 n.º 4: "não devendo o número das prestações em caso algum exceder 36 e o valor de
qualquer delas ser inferior a um quarto da unidade de conta". Equal instalments of `D/k`
(art. 196 n.º 1 "mensais e iguais"; n.º 8: interest not included).
Source: DL 433/1999 [anexo] art. 196 n.º 4 (vigor 2022-07-01). -/
def feasOrd (D uc k : Nat) : Prop := 1 ≤ k ∧ k ≤ 36 ∧ k * uc ≤ 4 * D

/-- Art. 196 n.º 5: "poderá ser alargado o número de prestações mensais até 5 anos, se a dívida
exequenda exceder 500 unidades de conta …, não podendo então nenhuma delas ser inferior a 10 unidades
de conta."
Source: DL 433/1999 [anexo] art. 196 n.º 5 (vigor 2022-07-01). -/
def feasExt (D uc k : Nat) : Prop := 500 * uc < D ∧ 1 ≤ k ∧ k ≤ 60 ∧ 10 * (k * uc) ≤ D

/-- Art. 196 n.º 3 b) (withheld / repercussed taxes): "não podendo o número das prestações mensais
exceder 24 e o valor de qualquer delas ser inferior a 1 unidade de conta".
Source: DL 433/1999 [anexo] art. 196 n.º 3 b) (vigor 2022-07-01). -/
def feasWith (D uc k : Nat) : Prop := 1 ≤ k ∧ k ≤ 24 ∧ k * uc ≤ D

/-- Art. 196 n.ºs 6–7: "até ao limite máximo de 150 prestações, com a observância das condições
previstas na parte final do número anterior." Reading A: only the 10 UC floor ("não podendo então
nenhuma delas ser inferior a 10 unidades de conta"). Reading B: also "se a dívida exequenda exceder
500 unidades de conta".
Source: DL 433/1999 [anexo] art. 196 n.ºs 6, 7 (vigor 2022-07-01). -/
def feasRecA (D uc k : Nat) : Prop := 1 ≤ k ∧ k ≤ 150 ∧ 10 * (k * uc) ≤ D
def feasRecB (D uc k : Nat) : Prop := 500 * uc < D ∧ feasRecA D uc k

/-- **Finding.** At exactly 500 UC no plan longer than 36 instalments is admissible under n.ºs 4–5,
while 1 cent more admits 50 instalments — for every value of the UC. -/
theorem cliff_500uc (uc : Nat) :
    (∀ k, feasOrd (500 * uc) uc k ∨ feasExt (500 * uc) uc k → k ≤ 36) ∧
    feasExt (500 * uc + 1) uc 50 := by
  refine ⟨?_, ?_⟩
  · intro k hk; unfold feasOrd feasExt at hk; omega
  · unfold feasExt; omega

/-- Above 500 UC the floor of 10 UC caps the extended plan at `D / (10 UC)` instalments: the 60 cap
binds only from 600 UC on. -/
theorem ext_cap60_binds (D uc : Nat) (h : feasExt D uc 60) : 600 * uc ≤ D := by
  unfold feasExt at h; omega

theorem mul_mono_37 (k uc : Nat) (h : 37 ≤ k) : 37 * uc ≤ k * uc := Nat.mul_le_mul_right _ h

/-- **Finding.** The two readings of art. 196 n.ºs 6–7 differ — i.e. some plan is admissible under
reading A and under neither n.º 4 nor reading B — exactly for debts in [370 UC, 500 UC]. -/
theorem readings_196_6_differ_iff (D uc : Nat) :
    (∃ k, feasRecA D uc k ∧ ¬ feasOrd D uc k ∧ ¬ feasRecB D uc k) ↔
      370 * uc ≤ D ∧ D ≤ 500 * uc := by
  constructor
  · rintro ⟨k, hA, hO, hB⟩
    unfold feasRecA at hA; unfold feasOrd at hO; unfold feasRecB feasRecA at hB
    have hk : 37 ≤ k := by omega
    have := mul_mono_37 k uc hk
    omega
  · rintro ⟨h1, h2⟩
    refine ⟨37, ?_, ?_, ?_⟩
    · unfold feasRecA; omega
    · unfold feasOrd; omega
    · unfold feasRecB; omega

/-- **Finding.** The withheld-tax regime (art. 196 n.º 3 b)) is a subset of the ordinary one. -/
theorem withheld_subset_ordinary (D uc k : Nat) (h : feasWith D uc k) : feasOrd D uc k := by
  unfold feasWith at h; unfold feasOrd; omega

/-- Every n.º 5 plan is a n.ºs 6–7 plan under reading B (hence also under reading A). -/
theorem ext_subset_recB (D uc k : Nat) (h : feasExt D uc k) : feasRecB D uc k := by
  unfold feasExt at h; unfold feasRecB feasRecA; omega

/-- Number of missed instalments in a history (`true` = missed). -/
def missedCount (l : List Bool) : Nat := l.countP id

/-- Has three consecutive missed instalments (`c` = length of the current run). -/
def run3 : Nat → List Bool → Bool
  | _, [] => false
  | c, true :: t => if 3 ≤ c + 1 then true else run3 (c + 1) t
  | _, false :: t => run3 0 t

def has3 (l : List Bool) : Bool := run3 0 l

theorem missed_cons_true (t : List Bool) : missedCount (true :: t) = missedCount t + 1 := by
  simp [missedCount]

theorem missed_cons_false (t : List Bool) : missedCount (false :: t) = missedCount t := by
  simp [missedCount]

theorem run3_count (c : Nat) (l : List Bool) (h : run3 c l = true) : 3 ≤ c + missedCount l := by
  induction l generalizing c with
  | nil => simp [run3] at h
  | cons a t ih =>
    cases a
    · simp only [run3] at h; have := ih 0 h; rw [missed_cons_false]; omega
    · simp only [run3] at h; rw [missed_cons_true]
      split at h
      · omega
      · have := ih (c + 1) h; omega

theorem run3_append (c : Nat) (l l' : List Bool) (h : run3 c l = true) : run3 c (l ++ l') = true := by
  induction l generalizing c with
  | nil => simp [run3] at h
  | cons a t ih =>
    cases a
    · simp only [run3] at h; simp only [List.cons_append, run3]; exact ih 0 h
    · simp only [run3] at h; simp only [List.cons_append, run3]
      split at h
      · simp [*]
      · rw [if_neg (by assumption)]; exact ih (c + 1) h

theorem has3_count (l : List Bool) (h : has3 l = true) : 3 ≤ missedCount l := by
  have := run3_count 0 l h; omega

theorem has3_append (l l' : List Bool) (h : has3 l = true) : has3 (l ++ l') = true :=
  run3_append 0 l l' h

/-- Art. 200 n.º 1: "A falta de pagamento sucessivo de três prestações, ou de seis interpoladas,
importa o vencimento das seguintes".
Source: DL 433/1999 [anexo] art. 200 n.º 1 (vigor 1900-01-01). -/
def trig200_1 (l : List Bool) : Bool := has3 l || decide (6 ≤ missedCount l)

/-- Art. 200 n.º 4: "Nos casos de dispensa de garantia, nos termos do n.º 5 do artigo 198.º, a falta
de pagamento de uma prestação importa o vencimento imediato das seguintes".
Source: DL 433/1999 [anexo] art. 200 n.º 4 (vigor 1900-01-01). -/
def trig200_4 (l : List Bool) : Bool := decide (1 ≤ missedCount l)

/-- Art. 198-A n.º 7: "A exclusão do plano ocorre automaticamente … com a falta de pagamento da
primeira prestação … ou com a falta de pagamento de três prestações."
Source: DL 433/1999 [anexo] art. 198-A n.º 7 (vigor 2022-07-01). -/
def excl198A (l : List Bool) : Bool := l.head? == some true || decide (3 ≤ missedCount l)

/-- **Finding.** Art. 200 n.º 1 ⇒ art. 198-A n.º 7 exclusion. -/
theorem trig200_1_imp_excl198A (l : List Bool) (h : trig200_1 l = true) : excl198A l = true := by
  unfold trig200_1 at h; unfold excl198A
  simp only [Bool.or_eq_true, decide_eq_true_eq] at h ⊢
  rcases h with h | h
  · exact Or.inr (has3_count l h)
  · exact Or.inr (by omega)

/-- **Finding.** Art. 198-A n.º 7 exclusion ⇒ art. 200 n.º 4 acceleration. -/
theorem excl198A_imp_trig200_4 (l : List Bool) (h : excl198A l = true) : trig200_4 l = true := by
  unfold excl198A at h; unfold trig200_4
  simp only [Bool.or_eq_true, decide_eq_true_eq, beq_iff_eq] at h ⊢
  rcases h with h | h
  · cases l with
    | nil => simp at h
    | cons a t => simp at h; subst h; unfold missedCount; simp
  · omega

/-- Both inclusions are strict. -/
theorem nesting_strict :
    excl198A [false, true, false, true, false, true] = true ∧
      trig200_1 [false, true, false, true, false, true] = false ∧
    trig200_4 [false, true] = true ∧ excl198A [false, true] = false := by decide

theorem countP_append_ge (l l' : List Bool) : missedCount l ≤ missedCount (l ++ l') := by
  unfold missedCount; rw [List.countP_append]; omega

/-- **Finding.** Acceleration under art. 200 n.º 1 is stable: once triggered, any further history
keeps it triggered. -/
theorem trig200_1_append (l l' : List Bool) (h : trig200_1 l = true) : trig200_1 (l ++ l') = true := by
  unfold trig200_1 at *
  simp only [Bool.or_eq_true, decide_eq_true_eq] at h ⊢
  rcases h with h | h
  · exact Or.inl (has3_append l l' h)
  · exact Or.inr (by have := countP_append_ge l l'; omega)

/-- …and so are the art. 198-A n.º 7 exclusion and the art. 200 n.º 4 acceleration. -/
theorem excl198A_append (l l' : List Bool) (h : excl198A l = true) : excl198A (l ++ l') = true := by
  unfold excl198A at *
  simp only [Bool.or_eq_true, decide_eq_true_eq, beq_iff_eq] at h ⊢
  rcases h with h | h
  · cases l with
    | nil => simp at h
    | cons a t => simp at h; subst h; exact Or.inl rfl
  · exact Or.inr (by have := countP_append_ge l l'; omega)

theorem trig200_4_append (l l' : List Bool) (h : trig200_4 l = true) : trig200_4 (l ++ l') = true := by
  unfold trig200_4 at *
  simp only [decide_eq_true_eq] at h ⊢
  have := countP_append_ge l l'; omega

/-- Which acceleration rule applies to a debt (natural person): art. 200 n.º 4 if the guarantee was
dispensed under art. 198 n.º 5 (≤ 5 000 €), else art. 200 n.º 1. -/
def accelerates (debt : Nat) (l : List Bool) : Bool :=
  if debt ≤ 500000 then trig200_4 l else trig200_1 l

/-- **Finding.** Any history with exactly one missed instalment accelerates a 5 000 € debt but not a
5 000,01 € one. -/
theorem cliff_dispensa_5000 (l : List Bool) (h : missedCount l = 1) :
    accelerates 500000 l = true ∧ accelerates 500001 l = false := by
  unfold accelerates trig200_4 trig200_1
  have : has3 l = false := by
    cases h3 : has3 l
    · rfl
    · have := has3_count l h3; omega
  simp [h, this]

/-! ## §5 Sale (arts. 248–264) -/

/-- Art. 250 n.º 5: "O valor base a anunciar para venda é igual a 70 % do determinado nos termos do
n.º 1." (Values in cents × 100, so percentages are exact.)
Source: DL 433/1999 [anexo] art. 250 n.º 5 (vigor 2021-02-27). -/
def announced (V : Nat) : Nat := 70 * V

/-- Art. 248 n.º 2: "sendo o valor base o correspondente a 70 % do determinado nos termos do artigo
250.º". Reading R1: 70 % of the art. 250 n.º 1 value. Reading R2: 70 % of the art. 250 n.º 5 value.
(Scale: × 100, resp. × 10 000 for R2.)
Source: DL 433/1999 [anexo] art. 248 n.º 2 (vigor 2021-07-01). -/
def leilaoR1 (V : Nat) : Nat := 70 * V
def leilaoR2_x100 (V : Nat) : Nat := 70 * announced V

/-- **Finding.** Under R1 the auction base is the base announced under art. 250 n.º 5 … -/
theorem r1_coherent_250_5 (V : Nat) : leilaoR1 V = announced V := rfl

/-- … under R2 it is strictly below it for every positive value (49 % vs 70 %). -/
theorem r2_incoherent_250_5 (V : Nat) (h : 0 < V) : leilaoR2_x100 V < 100 * announced V := by
  unfold leilaoR2_x100 announced; omega

/-- Art. 248 n.º 3: sealed bids, "baixando o valor base … para 50 %"; n.º 5: "a venda não pode ser
adjudicada por um montante inferior a 20 % do valor determinado nos termos do artigo 250.º".
Source: DL 433/1999 [anexo] art. 248 n.ºs 3, 5 (vigor 2021-07-01). -/
def cartaFechadaBase (V : Nat) : Nat := 50 * V
def floor248 (V : Nat) : Nat := 20 * V

/-- The ladder 70 % > 50 % > 20 % is strictly decreasing for every positive value (R1). -/
theorem sale_ladder (V : Nat) (h : 0 < V) :
    floor248 V < cartaFechadaBase V ∧ cartaFechadaBase V < leilaoR1 V := by
  unfold floor248 cartaFechadaBase leilaoR1; omega

/-- Art. 253 b): licitação between equal highest sealed bids "com o limite mínimo previsto no n.º 5
do artigo 250.º" (70 %).
Source: DL 433/1999 [anexo] art. 253 b) (vigor 2021-02-27). -/
def tie253Applies (V b : Nat) : Prop := announced V ≤ 100 * b

def cfAdmissible (V b : Nat) : Prop := cartaFechadaBase V ≤ 100 * b

/-- **Finding.** For every value ≥ 10 cents there is a sealed bid admissible under art. 248 n.º 3 to
which the art. 253 b) tie procedure does not apply (any bid in [50 %, 70 %)). -/
theorem cf_gap_253 (V : Nat) (h : 10 ≤ V) : ∃ b, cfAdmissible V b ∧ ¬ tie253Applies V b := by
  refine ⟨(V + 1) / 2, ?_, ?_⟩ <;>
    simp only [cfAdmissible, tie253Applies, cartaFechadaBase, announced] <;> omega

/-- Art. 255 a): Fazenda acquisition "Até ao valor da dívida exequenda e do acrescido, salvo se o
valor real dos bens for inferior ao total da dívida, caso em que o preço não deverá exceder dois
terços desse valor". Scaled × 3.
Source: DL 433/1999 [anexo] art. 255 a) (vigor 2012-01-01). -/
def fazCap3 (v D : Nat) : Nat := if v < D then 2 * v else 3 * D

theorem fazenda_mono (v v' D : Nat) (h : v ≤ v') : fazCap3 v D ≤ fazCap3 v' D := by
  unfold fazCap3; split <;> split <;> omega

/-- **Finding.** Cliff at `v = D`: for a good worth just under the debt the Fazenda may pay at most
⅔ of its value; for one worth the debt, the whole debt — a jump of more than ⅓ of the debt. -/
theorem fazenda_cliff (D : Nat) (h : 0 < D) : fazCap3 (D - 1) D + D < fazCap3 D D := by
  unfold fazCap3; rw [if_pos (by omega), if_neg (by omega)]; omega

/-- **Finding.** When the good is worth at least the debt, some price satisfies both art. 255 a) and
the art. 248 n.º 5 floor (20 % of the art. 250 value `V`) iff `5·D ≥ V`. -/
theorem fazenda_floor_conflict (v D V : Nat) (hv : D ≤ v) :
    (∃ p, 3 * p ≤ fazCap3 v D ∧ V ≤ 5 * p) ↔ V ≤ 5 * D := by
  unfold fazCap3; rw [if_neg (by omega)]
  constructor
  · rintro ⟨p, h1, h2⟩; omega
  · intro h; exact ⟨D, by omega, h⟩

/-- Art. 256 n.º 1 f): "Nas aquisições de valor superior a 500 vezes a unidade de conta … pode ser
autorizado o depósito … de apenas parte do preço, não inferior a um quinto"; e): otherwise "a
totalidade do preço".
Source: DL 433/1999 [anexo] art. 256 n.º 1 e)–f) (vigor 2021-02-27). -/
def depositOK (p uc d : Nat) : Prop := if 500 * uc < p then p ≤ 5 * d else p ≤ d

/-- **Finding.** Minimum upfront deposit is not monotone in the price: at exactly 500 UC the full
price is due, while for every price `p` in (500 UC, 2 500 UC − 5] the deposit `⌈p/5⌉` is admissible and
strictly smaller. -/
theorem deposit_nonmono (uc p : Nat) (h1 : 500 * uc < p) (h2 : p + 5 ≤ 2500 * uc) :
    depositOK p uc ((p + 4) / 5) ∧ (p + 4) / 5 < 500 * uc ∧
    ∀ d, depositOK (500 * uc) uc d → 500 * uc ≤ d := by
  refine ⟨?_, by omega, ?_⟩
  · unfold depositOK; rw [if_pos h1]; omega
  · intro d hd; unfold depositOK at hd; rw [if_neg (by omega)] at hd; exact hd

/-- Art. 252 n.º 2: negociação particular when goods "sejam de valor não superior a 40 unidades de
conta". Source: DL 433/1999 [anexo] art. 252 n.º 2 (vigor 2016-07-02). -/
def negociacaoParticular (v uc : Nat) (urgencia : Bool) : Prop := urgencia = true ∨ v ≤ 40 * uc

/-- Art. 262 n.º 3: "O montante aplicado no pagamento dos juros de mora não pode em caso algum ser
superior ao de metade do capital da dívida a amortizar." R1: half of the debt's capital `K`.
R2: half of the capital amortized by the same payment (`i ≤ (A − i)/2`, i.e. `3 i ≤ A`).
Source: DL 433/1999 [anexo] art. 262 n.º 3 (vigor 2021-07-01). -/
def intR1 (A I K : Nat) : Nat := min A (min I (K / 2))
def intR2 (A I : Nat) : Nat := min I (A / 3)

/-- **Finding.** Under R2 at least ⅔ of every partial payment goes to capital. -/
theorem r2_capital_share (A I : Nat) : 2 * A ≤ 3 * (A - intR2 A I) := by
  unfold intR2; omega

/-- **Finding.** Under R1 a payment not exceeding the interest due nor half the capital goes
entirely to interest. -/
theorem r1_can_starve (A I K : Nat) (h1 : A ≤ I) (h2 : 2 * A ≤ K) : A - intR1 A I K = 0 := by
  unfold intR1; omega

/-- Art. 264 n.º 2: payments on account "desde que a entrega não seja inferior a um quarto da unidade
de conta"; n.º 4: "o pagamento de um valor mínimo de 10 % do valor em dívida suspende o procedimento
de venda … por um período de 30 dias".
Source: DL 433/1999 [anexo] art. 264 n.ºs 2, 4 (vigor 2021-02-27). -/
def suspends264 (p D uc : Nat) : Prop := uc ≤ 4 * p ∧ D ≤ 10 * p

/-- **Finding.** The ¼ UC floor is the binding condition for every debt below 2,5 UC: there a
payment of exactly 10 % is not even admissible. -/
theorem suspend264_floor_binds_iff (D uc : Nat) :
    (∃ p, D ≤ 10 * p ∧ ¬ suspends264 p D uc) ↔ 4 * ((D + 9) / 10) < uc := by
  constructor
  · rintro ⟨p, h1, h2⟩; unfold suspends264 at h2; omega
  · intro h
    refine ⟨(D + 9) / 10, by omega, ?_⟩
    unfold suspends264; omega

/-! ## §6 Juros indemnizatórios (art. 61 + LGT 43) -/

/-- Art. 61 n.º 5: "Os juros são contados desde a data do pagamento indevido do imposto até à data do
processamento da respectiva nota de crédito". LGT 43 n.º 3 b): due "Em caso de anulação do acto
tributário por iniciativa da administração tributária, a partir do 30.º dia posterior à decisão, sem
que tenha sido processada a nota de crédito". R1: the 30th day is a *trigger*; once passed, interest
runs from payment (61 n.º 5). R2: the 30th day is the start of the count. Result: interest days.
Source: DL 433/1999 [anexo] art. 61 n.º 5 (vigor 1900-01-01); DL 398/1998 [anexo] art. 43 n.º 3 b)
(vigor 2019-02-02). -/
def jiR1 (pay dec cn : Nat) : Nat := if dec + 30 < cn then cn - pay else 0
def jiR2 (dec cn : Nat) : Nat := cn - (dec + 30)

/-- **Finding.** Under R1 the interest jumps from 0 to the whole period since payment when the
credit note slips from day 30 to day 31 after the decision. -/
theorem jiR1_cliff (pay dec : Nat) :
    jiR1 pay dec (dec + 30) = 0 ∧ jiR1 pay dec (dec + 31) = dec + 31 - pay := by
  unfold jiR1; simp

/-- **Finding.** Under R2 one more day of delay adds at most one day of interest (continuity). -/
theorem jiR2_lipschitz (dec cn : Nat) : jiR2 dec (cn + 1) ≤ jiR2 dec cn + 1 := by
  unfold jiR2; omega

theorem jiR2_le_jiR1 (pay dec cn : Nat) (h : pay ≤ dec) : jiR2 dec cn ≤ jiR1 pay dec cn := by
  unfold jiR1 jiR2; split <;> omega

/-! ## §7 Dação em pagamento (art. 201) -/

/-- Art. 201 n.º 1 b): "Os bens dados em pagamento não terem valor superior à dívida exequenda e
acrescido, salvo os casos de se demonstrar a possibilidade de imediata utilização dos referidos bens
para fins de interesse público ou social, ou de a dação se efectuar no âmbito do processo conducente
à celebração de acordo de recuperação de créditos do Estado"; n.º 9: excess becomes a credit.
Source: DL 433/1999 [anexo] art. 201 n.ºs 1 b), 9 (vigor 2002-01-01). -/
def dacaoAdmissible (v D : Nat) (exception : Bool) : Prop := v ≤ D ∨ exception = true
def dacaoCredit (v D : Nat) : Nat := v - D
def dacaoShortfall (v D : Nat) : Nat := D - v

/-- **Finding.** In an admissible dação a credit (n.º 9) can only arise in the exception cases. -/
theorem dacao_credit_only_exception (v D : Nat) (e : Bool) (h : dacaoAdmissible v D e)
    (hc : 0 < dacaoCredit v D) : e = true := by
  unfold dacaoAdmissible at h; unfold dacaoCredit at hc
  rcases h with h | h
  · omega
  · exact h

/-- Credit and shortfall (the latter goes to instalments, art. 189 n.º 5) are never both positive. -/
theorem dacao_credit_shortfall (v D : Nat) : dacaoCredit v D = 0 ∨ dacaoShortfall v D = 0 := by
  unfold dacaoCredit dacaoShortfall; omega

/-! ## §8 Appeals (art. 280) -/

/-- Alçadas: "a alçada dos tribunais da Relação é de (euro) 30 000 e a dos tribunais de primeira
instância é de (euro) 5000" (LOSJ 44 n.º 1), applied to tax courts / TCA by ETAF 6 n.ºs 3–4.
Source: Lei 62/2013 [decreto] art. 44 n.º 1 (vigor 1900-01-01); Lei 13/2002 [anexo] art. 6 n.ºs 3–4
(vigor 2019-11-11). -/
def alcada1 : Nat := 500000
def alcadaTCA : Nat := 3000000

/-- Art. 280 n.º 2: appeal admitted "nos processos de valor superior à alçada do tribunal de que se
recorre, quando a decisão impugnada seja desfavorável ao recorrente em valor superior a metade da
alçada desse tribunal"; n.º 6: always admissible against decisions contrary to > 3 sentences.
Source: DL 433/1999 [anexo] art. 280 n.ºs 2, 6 (vigor 2023-08-29). -/
def admissible280 (value sucumb : Nat) (divergence : Bool) : Prop :=
  divergence = true ∨ (alcada1 < value ∧ alcada1 < 2 * sucumb)

/-- Art. 280 n.º 3: STA directly when "a) As partes aleguem apenas questões de direito; b) O valor da
causa seja superior à alçada dos tribunais centrais administrativos; c) O valor da sucumbência seja
superior a metade da alçada do tribunal de que se recorre."
Source: DL 433/1999 [anexo] art. 280 n.º 3 (vigor 2023-08-29). -/
def perSaltum (value sucumb : Nat) (onlyLaw : Bool) : Prop :=
  onlyLaw = true ∧ alcadaTCA < value ∧ alcada1 < 2 * sucumb

/-- **Finding.** Every per-saltum appeal is admissible under n.º 2. -/
theorem perSaltum_imp_admissible (v s : Nat) (ol : Bool) (h : perSaltum v s ol) :
    admissible280 v s false := by
  unfold perSaltum at h; unfold admissible280 alcada1; unfold alcadaTCA at h; unfold alcada1 at h
  omega

/-- **Finding.** Law-only, admissible appeals with value in (5 000 €, 30 000 €] go to the TCA. -/
theorem tca_only_band (v s : Nat) (h : admissible280 v s false) (hv : v ≤ alcadaTCA) :
    ¬ perSaltum v s true ∧ alcada1 < v := by
  unfold admissible280 at h; unfold perSaltum
  simp only [Bool.false_eq_true, false_or] at h
  omega

end Law.Fiscal.CPPT
