import Law.IRC.Prazos

/-!
# CIRC — permanent establishment, transparency, exemptions, impairments, depreciation, social
# expenses, CFC, group regime, reorganisations, double-tax credits, payments on account and
# deadlines (`Lei 2/2014 [anexo]`, articles not covered by `Law.IRC.Rates` / `Law.IRC.Base`)

The deadlines are in `Law.IRC.Prazos`, with the same namespace. This header covers both files.

## (1) What is formalized (verbatim text from `data/dre.sqlite3`, act `Lei 2/2014`, ctx `anexo`)
* **Deadlines** — art. 120 n.os 1, 2, 3, 5 b)–c), 8, 9, 11 (vigor 2019-01-01); art. 121 n.os 2–3
  (1900-01-01); art. 104 n.º 1 a), n.º 3, n.º 5 (1900-01-01); art. 104-A n.º 1 a) (1900-01-01);
  art. 122 n.º 2 (1900-01-01); art. 118 n.os 1, 5, 6 (2015-01-05); art. 123 n.º 3 (2019-02-16);
  art. 69 n.º 7 a) (2023-01-01); art. 75 n.º 6 (2023-01-01); art. 117 n.os 6, 8, 9 (2018-01-01).
* **Art. 5** (2021-01-01) n.os 1, 3 a)–c), 4–10: site / exploration / services duration tests, the PE
  decision with the n.º 3 priority, n.º 7 independent agents, n.º 8 exclusions and n.º 9
  anti-fragmentation; n.º 10 "estreitamente relacionada".
* **Art. 6** (2015-01-05) n.º 1 c), n.º 4 a) 2), n.º 4 b): transparency tests.
* **Art. 14** (2017-11-19) n.os 3, 8, 13 b); **art. 91-A** n.º 3 (2016-03-31).
* **Arts. 28** (1900-01-01), **28-A** n.º 3 (2019-09-05), **28-B** n.os 1–4 (2019-01-01),
  **28-C** n.º 5 (2019-09-05): impairment caps, the ageing table, exclusions, reversals.
  Arts. 35–38 are revoked in the DB text ("(Revogado.)").
* **Arts. 29** n.º 4, **30** n.º 2, **31** n.os 4, 5, 7, 8, **31-A** n.os 3–4, **32** n.os 1, 3,
  **33**, **34** n.º 1 e), n.º 2 (all vigor 1900-01-01 except 29: 2014-01-21): depreciation.
* **Art. 39** n.os 4–5 (2023-12-30): warranty provisions.
* **Art. 43** (2026-01-01) n.os 2, 3, 6, 7 b), 9, 10, 15, 16, 17: social expenses.
* **Art. 66** (2019-05-04) n.os 1, 3, 5, 6, 7, 8, 11: CFC imputation.
* **Arts. 69** (2023-01-01) n.os 2, 3 b) d), 4 c), 6, 13 and **69-A** n.º 1 (2015-01-05): RETGS.
* **Arts. 73** n.º 1 a), **75** n.os 3 a), 4 (2023-01-01), **76** n.os 1–3, 5, **77** n.os 1, 3:
  reorganisations.
* **Arts. 91** n.os 1–4 (1900-01-01) and **91-A** n.º 2 (2016-03-31): double-tax credits.
* **Arts. 104-A** n.º 2, **105** n.º 4 (2015-01-05), **105-A** n.os 1–3 (2018-01-01), **107** n.º 3:
  payments on account (the parts not already in `Law.IRC.Base`).
* Re-stated locally (Source lines given): art. 87 n.º 1 (17 %), art. 87-A n.os 1–2, art. 52 n.º 2.

## (2) FINDINGS (all proved below)
* Deadlines: `m22_calendar_consistent`, `ies_calendar_consistent`: the general "k-th month after the
  end of the period" rules of 120 n.º 2 / 121 n.º 3 reproduce 31 May / 15 July for every calendar
  year. `m22_before_ies`: Modelo 22 is always due before the IES. `cessation_extends_prior`: the
  120 n.º 3 rule can *extend* the previous period's deadline (30 Apr cessation → 31 Jul instead of
  31 May), but `cessation_extension_bounded` by at most 3 months; `cessation_shortens_prior`: it can
  also *shorten* it (15 Jan cessation → 30 Apr instead of 31 May). `refund_by_8th_month`: a timely
  return is refunded by the end of the 8th month after the period (104 n.º 3 ∘ 120).
  `substitution_calendar`: the 122 n.º 2 window closes on 31 May of year + 2.
  `retgs_ppc_m22_chain`: RETGS option deadline < every payment-on-account month < Modelo 22.
  `booking_delay_bounds`, `booking_delay_120`: 123 n.º 3's "90 dias" is 90–120 days counted from the
  operation date. `dissolution_order`: the two 120 n.º 11 returns are due in order.
  `ppcInterest_bounded`: 104 n.º 5 interest never runs past the Modelo 22 deadline.
* PE (art. 5): `six_months_vs_183_days`: the "seis meses" of n.º 3 a) and the "183 dias" of
  n.º 3 c) are not ordered (a 182-day site is a PE, a 184-day one may not be).
  `services_window_straddles`: 100 + 100 days across two calendar years make a services PE.
  `n3_overrides_prepAux`, `antiFragmentation_PE`, `isPE_mono`, `site_mono`, `servicesPE_mono`.
* Transparency: `short_period_no_183`: in a first period of ≤ 183 days the "mais de 183 dias"
  limbs of art. 6 can never be met (only the "≤ 5 sócios, none public-law" limb remains).
  `sab_average_vs_year`.
* Art. 14: `n3b_floor` (10,2 % floor), `n8_within_n3` (the Swiss clause n.º 8 is redundant for Swiss
  parents taxed ≥ 10,2 %), `n3_rate_floor_mono`, `outbound_inbound_incomparable` (14 n.º 3 vs
  91-A n.º 3: neither holding test contains the other), `n13_implies_n3_holding`.
* Impairments: `diffCap_bounds`, `diffCap_antitone_value` (bounded caps); `doubtful_table_closed_form`
  (28-B n.º 2 bands partition time: 25 % per 6-month step), `doubtful_mono_time`, `credit_cap`
  (deduction ≤ uncovered credit), `related_no_ageing`; `stockFlows_telescope` (reversals taxed once).
* Provisions: `warranty_readings_agree` vs `warranty_startup`: 39 n.º 5 read as a cross-multiplied
  inequality gives no limit at all to a company without warranted sales in the last 3 periods;
  `warranty_cap_le_sales`.
* Depreciation: `db_literal_gap` ("de cinco ou seis anos" read as integers leaves 18 % with no
  coefficient), `db_interval_extends` (the interval reading is the coherent one), `db_not_monotone`
  (20,001 % straight line → 30 % declining balance, below 40 % at 20 %), `db_1666` (16,66 % gives
  2,5, not 2), `db_over_100`, `quotas_plus_lost` (bookkeeping identity for the 31-A n.º 3 loss),
  `max_life_double`, `months_exact` and `same_year_readings` (31 n.os 7–8 count exactly the months
  of use only in the combined reading), `small_item_cliff` (art. 33), `car_dep_mono_bounded`.
* Art. 43: `health_readings` (health as the only n.º 2 item: cap-then-120 % gives up to 18 % of
  payroll, 120 %-then-cap 15 %),
  `pastService_cliff` (n.º 6: at 2× the limit + 1 cent the accepted amount halves),
  `pastService_seven`, `clawback_growth` (n.º 10 surcharge unbounded), `unusedRoom_bounds`,
  `majoration_order`.
* CFC: `cfc_vs_14_gap` (rates in [8,5 %, 10,2 %): neither `cfcApplies` nor `exempt14n3`; thresholds
  of provisions about different roles), `cfc_once` (imputation +
  dividend tax exactly `max(I, D)`), `cfc_deductions_once` (bookkeeping identity), `cfc_passive_cliff`, `cfcImputed_mono`.
* RETGS: `dominates_mono` (holding thresholds monotone in every chain percentage),
  `retgs_chain_thresholds` (not transitive; 75 % / 87 % / 91 % per hop for 1 / 2 / 3 hops),
  `retgs_sum_and_votes`, `loss_readings` (69 n.º 4 c) "nos três exercícios" ALL vs ANY differ),
  `retgsTime_mono`, `eu_dominant_no_startup` (read literally, 69-A n.º 1 b) lacks the n.º 13
  start-up exception; 69-A n.º 5's subsidiary reference to art. 69 may import it).
* Reorganisations: `mergerCap_literal_breaks` (75 n.º 4 with negative equity: ratio 200 % or
  undefined), `mergerCapPos_bounds`, `mergerCap_agree`, `merger_vs_52` (75 n.º 4 binds iff the merged
  company's equity share < 65 %), `allocate_le`, `basis_conserved`, `cash_share_bound`,
  `exchange_deferral`.
* Double-tax credits: `credit91_le` (credit ≤ min(foreign tax, treaty tax, domestic fraction)),
  `fraction_le_irc`, `perCountry_le_overall`, `fractions_le_irc`, `carry_bounded_and_lost`,
  `credits_le_fraction` (91 + 91-A ≤ IRC fraction).
* Payments on account: `pac_closed_form` (105-A = derrama − 0,5 % of the excess),
  `pac_le_derrama_and_trigger`, `pac_mono`, `no_refund_if_growing`, `annualised_ge`,
  `third_limited_total`. Return obligation: `autonomous_asymmetry` (117 n.º 8 lacks the
  autonomous-taxation exception of n.º 6), `autonomous_files`.

## (3) Deliberately left out
* Qualitative definitions (art. 5 n.º 2 list, art. 14 n.os 1–2, 4–7, 12, 14–16, art. 29 n.os 1–3, 5,
  art. 31 n.os 1–3, 6, art. 73 n.os 2–10, art. 74, art. 78, art. 119, art. 123 n.os 1–2, 8) beyond
  Boolean inputs; the Decreto Regulamentar depreciation tables and the art. 34 n.º 1 e) portaria
  threshold (parameter `T`).
* Art. 106 (revoked, state 4) and arts. 104 n.os 1 b), 2, 4, 7, 105 n.os 2–3, 107 n.os 1–2 (in
  `Law.IRC.Base`). Arts. 35–38 are revoked.
* "Seis meses" / "mais de um ano" are compared on calendar dates (`shiftMonths`) or whole months;
  the 12-month window of art. 5 n.º 3 c) is modelled as 365 days.
* The tables of arts. 87-A n.º 1 and 105-A n.º 2 ("ver documento original") are reconstructed from
  the following numbers; amounts are exact (10⁻⁵ cent) unless the text rounds.
-/

namespace Law.IRC.Regimes
open Law Law.Date

/-! ## Art. 5 — estabelecimento estável -/

/-- Construction site / installation PE test on its start and end dates.
Source: Lei 2/2014 [anexo] art. 5 n.º 3 a) (vigor 2021-01-01): "quando a duração desse local ou
estaleiro … exceda seis meses"; n.º 4 "o prazo aplica-se a cada estaleiro, individualmente, a partir
da data de início de atividade, incluindo os trabalhos preparatórios, não sendo relevantes as
interrupções temporárias"; n.º 5 (subcontractor) "por um período superior a seis meses". -/
def siteExceeds6m (start finish : Date) : Bool := decide ((shiftMonths start 6).key < finish.key)

/-- Source: Lei 2/2014 [anexo] art. 5 n.º 3 b) (vigor 2021-01-01): exploration installations
"quando a duração da sua atividade exceda 90 dias". -/
def explorationPE (days : Nat) : Bool := decide (90 < days)

/-- Days of presence `[s, e)` (day numbers) inside the window `[w, w + len)`. -/
def overlap (w len : Nat) (sp : Nat × Nat) : Nat :=
  min (w + len) sp.2 - max w sp.1

def daysInWindow (w len : Nat) (spells : List (Nat × Nat)) : Nat :=
  (spells.map (overlap w len)).sum

/-- Services PE for a window of 12 months `[w, w + len)`.
Source: Lei 2/2014 [anexo] art. 5 n.º 3 c) (vigor 2021-01-01): "desde que tais atividades sejam
exercidas durante um período ou períodos que, no total, excedam 183 dias num período de 12 meses
com início ou termo no período de tributação em causa". -/
def servicesPEin (w len : Nat) (spells : List (Nat × Nat)) : Bool :=
  decide (183 < daysInWindow w len spells)

/-- FINDING: the "seis meses" of n.º 3 a) and the "183 dias" of n.º 3 c) are not ordered. A site
running 1 Sep 2026 → 2 Mar 2027 (182 days) is already a PE, while 182 days of services are not;
a site running 1 Mar → 2 Sep 2026 (185 days) is a PE but one ending 1 Sep (184 days) is not,
although 184 days of services are. The services side is checked with `servicesPEin` on the same
dates, both with half-open day counts `[start, end)` and with both end days counted (`end + 1`):
the conclusion does not depend on the day-counting convention. -/
theorem six_months_vs_183_days :
    siteExceeds6m ⟨2026, 9, 1⟩ ⟨2027, 3, 2⟩ = true ∧
    (Date.toDays ⟨2027, 3, 2⟩ - Date.toDays ⟨2026, 9, 1⟩ = 182) ∧
    servicesPEin (Date.toDays ⟨2026, 9, 1⟩) 365
      [(Date.toDays ⟨2026, 9, 1⟩, Date.toDays ⟨2027, 3, 2⟩)] = false ∧
    servicesPEin (Date.toDays ⟨2026, 9, 1⟩) 365
      [(Date.toDays ⟨2026, 9, 1⟩, Date.toDays ⟨2027, 3, 2⟩ + 1)] = false ∧
    siteExceeds6m ⟨2026, 3, 1⟩ ⟨2026, 9, 1⟩ = false ∧
    (Date.toDays ⟨2026, 9, 1⟩ - Date.toDays ⟨2026, 3, 1⟩ = 184) ∧
    servicesPEin (Date.toDays ⟨2026, 3, 1⟩) 365
      [(Date.toDays ⟨2026, 3, 1⟩, Date.toDays ⟨2026, 9, 1⟩)] = true ∧
    servicesPEin (Date.toDays ⟨2026, 3, 1⟩) 365
      [(Date.toDays ⟨2026, 3, 1⟩, Date.toDays ⟨2026, 9, 1⟩ + 1)] = true := by decide

/-- FINDING: the site test is monotone: a site that has exceeded six months keeps doing so (n.º 4:
interruptions are irrelevant, only start and end count). -/
theorem site_mono (s e e' : Date) (h : e.key ≤ e'.key) (hpe : siteExceeds6m s e = true) :
    siteExceeds6m s e' = true := by
  simp only [siteExceeds6m, decide_eq_true_eq] at *; omega

theorem overlap_mono_len (w l l' : Nat) (sp : Nat × Nat) (h : l ≤ l') :
    overlap w l sp ≤ overlap w l' sp := by unfold overlap; omega

theorem daysInWindow_append (w l : Nat) (a b : List (Nat × Nat)) :
    daysInWindow w l (a ++ b) = daysInWindow w l a + daysInWindow w l b := by
  simp [daysInWindow]

/-- FINDING: adding further presence never removes a services PE (monotone in the facts). -/
theorem servicesPE_mono (w l : Nat) (a b : List (Nat × Nat)) (h : servicesPEin w l a = true) :
    servicesPEin w l (a ++ b) = true := by
  simp only [servicesPEin, decide_eq_true_eq, daysInWindow_append] at *; omega

/-- FINDING: because the 12-month window may straddle two tax periods (n.º 3 c) "com início ou
termo no período"), 100 days in late 2026 plus 100 days in early 2027 create a PE although each
calendar year has only 100 days. -/
theorem services_window_straddles :
    let sp : List (Nat × Nat) := [(740165, 740265), (740295, 740395)]
    daysInWindow 739922 365 sp = 100 ∧          -- calendar 2026 (from 2026-01-01)
    daysInWindow 740287 365 sp = 100 ∧          -- calendar 2027 (from 2027-01-01)
    daysInWindow 740165 365 sp = 200 ∧          -- 12 months from 2026-09-01
    servicesPEin 740165 365 sp = true := by
  decide

theorem day_numbers_check : Date.toDays ⟨2026, 1, 1⟩ = 739922 ∧ Date.toDays ⟨2026, 9, 1⟩ = 740165 ∧
    Date.toDays ⟨2027, 1, 1⟩ = 740287 :=
  by decide

/-- Facts relevant to the PE decision. -/
structure PEFacts where
  fixedPlace : Bool        -- n.º 1 / n.º 2: instalação fixa with commercial, industrial, agricultural activity
  n3 : Bool                -- n.º 3 a)–c) satisfied (site > 6 months, exploration > 90 days, services > 183 days)
  dependentAgent : Bool    -- n.º 6 a)–c)
  independentAgent : Bool  -- n.º 7: acts only through independent agents in the ordinary course
  onlyPrepAux : Bool       -- n.º 8 a)–f): the fixed place has only preparatory/auxiliary character
  antiFragmentation : Bool -- n.º 9 a)/b) with closely related enterprises (n.º 10)

/-- Source: Lei 2/2014 [anexo] art. 5 n.os 1, 3, 6, 7, 8, 9 (vigor 2021-01-01): n.º 8 "Com a
ressalva do disposto no n.º 3, a expressão «estabelecimento estável» não compreende as atividades
de caráter preparatório ou auxiliar"; n.º 9 "O disposto no número anterior não é aplicável …";
n.º 7 independent agents do not create a PE; n.º 6 dependent agents do. -/
def isPE (f : PEFacts) : Bool :=
  f.n3 ||
  (f.fixedPlace && (!f.onlyPrepAux || f.antiFragmentation)) ||
  (f.dependentAgent && !f.independentAgent)

/-- FINDING: n.º 3 prevails over the n.º 8 exclusions ("Com a ressalva do disposto no n.º 3"): a
long-lasting site is a PE even if purely auxiliary. -/
theorem n3_overrides_prepAux (f : PEFacts) (h : f.n3 = true) : isPE f = true := by
  simp [isPE, h]

/-- FINDING: n.º 9 neutralises n.º 8: splitting functions among closely related companies cannot
avoid the PE of a fixed place whose combined activity is not auxiliary. -/
theorem antiFragmentation_PE (f : PEFacts) (hf : f.fixedPlace = true) (ha : f.antiFragmentation = true) :
    isPE f = true := by
  simp [isPE, hf, ha]

/-- FINDING: the PE decision is monotone in the "positive" facts (more presence never removes a
PE) and antitone in the auxiliary-character / independence facts. -/
theorem isPE_mono (f g : PEFacts)
    (h1 : f.fixedPlace = true → g.fixedPlace = true) (h2 : f.n3 = true → g.n3 = true)
    (h3 : f.dependentAgent = true → g.dependentAgent = true)
    (h4 : g.independentAgent = true → f.independentAgent = true)
    (h5 : g.onlyPrepAux = true → f.onlyPrepAux = true)
    (h6 : f.antiFragmentation = true → g.antiFragmentation = true)
    (hf : isPE f = true) : isPE g = true := by
  unfold isPE at *
  simp only [Bool.or_eq_true, Bool.and_eq_true, Bool.not_eq_true'] at hf ⊢
  rcases hf with (h | ⟨hfp, h | h⟩) | ⟨hd, hi⟩
  · exact Or.inl (Or.inl (h2 h))
  · refine Or.inl (Or.inr ⟨h1 hfp, Or.inl ?_⟩)
    cases hg : g.onlyPrepAux
    · rfl
    · have := h5 hg; simp_all
  · exact Or.inl (Or.inr ⟨h1 hfp, Or.inr (h6 h)⟩)
  · refine Or.inr ⟨h3 hd, ?_⟩
    cases hg : g.independentAgent
    · rfl
    · have := h4 hg; simp_all

/-- Source: Lei 2/2014 [anexo] art. 5 n.º 10 (vigor 2021-01-01): "estreitamente relacionada … em
qualquer caso, quando uma delas detenha, direta ou indiretamente, mais de 50 % do total dos direitos
de voto e do valor das partes de capital". Percentages in basis points (100 % = 10000). -/
def closelyRelated (votesBp capitalBp : Nat) : Bool := decide (5000 < votesBp ∧ 5000 < capitalBp)

theorem closelyRelated_needs_both : closelyRelated 10000 5000 = false ∧ closelyRelated 5001 5001 = true := by
  decide

/-! ## Art. 6 — transparência fiscal -/

/-- Source: Lei 2/2014 [anexo] art. 6 n.º 4 a) 2) (vigor 2015-01-05): "A sociedade cujos rendimentos
provenham, em mais de 75 %, do exercício … de atividades profissionais …, desde que,
cumulativamente, durante mais de 183 dias do período de tributação, o número de sócios não seja
superior a cinco, nenhum deles seja pessoa coletiva de direito público e, pelo menos, 75 % do capital
social seja detido por profissionais". `daysOk` = days of the period on which all three
partner conditions held. -/
def profSoc2 (profInc totInc : Int) (daysOk : Nat) (capProfBp : Nat) : Bool :=
  decide (100 * profInc > 75 * totInc ∧ 183 < daysOk ∧ 7500 ≤ capProfBp)

/-- Source: Lei 2/2014 [anexo] art. 6 n.º 1 c) (vigor 2015-01-05): sociedade de simples administração
de bens "cuja maioria do capital social pertença … durante mais de 183 dias do exercício social, a
um grupo familiar, ou cujo capital social pertença, em qualquer dia do exercício social, a um número
de sócios não superior a cinco e nenhum deles seja pessoa coletiva de direito público".
`minPartnersAnyDay` = the smallest number of partners on any day of the period ("em qualquer dia"
read as "on some day"); `noPublicPartner` = no partner is a public-law legal person. -/
def sabTransparent (familyMajorityDays : Nat) (minPartnersAnyDay : Nat) (noPublicPartner : Bool) :
    Bool :=
  decide (183 < familyMajorityDays) || (decide (minPartnersAnyDay ≤ 5) && noPublicPartner)

/-- FINDING: in a short first period (art. 8 n.º 4 a), ≤ 183 days), the "mais de 183 dias" limbs can
never be met: a company in such a period is never a sociedade de profissionais under n.º 4 a) 2),
and a sociedade de simples administração de bens is transparent only through the "≤ 5 sócios em
qualquer dia" limb. -/
theorem short_period_no_183 (periodDays daysOk famDays partners : Nat) (p t : Int) (cap : Nat)
    (np : Bool) (hp : periodDays ≤ 183) (h1 : daysOk ≤ periodDays) (h2 : famDays ≤ periodDays) :
    profSoc2 p t daysOk cap = false ∧
    (sabTransparent famDays partners np = true ↔ partners ≤ 5 ∧ np = true) := by
  have hf : ¬ (183 < famDays) := by omega
  refine ⟨?_, ?_⟩
  · simp only [profSoc2, decide_eq_false_iff_not]; omega
  · simp [sabTransparent, hf]

/-- Source: Lei 2/2014 [anexo] art. 6 n.º 4 b) (vigor 2015-01-05): a company that also has other
activities is a sociedade de simples administração de bens if the income from those assets "atinjam,
na média dos últimos três anos, mais de 50 % da média, durante o mesmo período, da totalidade dos
seus rendimentos". Averages taken exactly (as rationals: both sides over 3). -/
def sabIncomeTest (r1 r2 r3 t1 t2 t3 : Int) : Bool := decide (2 * (r1 + r2 + r3) > (t1 + t2 + t3))

/-- FINDING: the 3-year test and a single-year test disagree both ways: a company can fail the
current-year proportion and still be caught (and vice versa). -/
theorem sab_average_vs_year :
    (sabIncomeTest 90 90 10 100 100 100 = true ∧ 2 * 10 ≤ 100) ∧
    (sabIncomeTest 0 0 90 100 100 100 = false ∧ 2 * 90 > 100) := by decide

/-! ## Art. 14 — outras isenções (outbound dividends, interest and royalties) -/

/-- Source: Lei 2/2014 [anexo] art. 87 n.º 1 (vigor 2025-11-12): "A taxa do IRC é de 17 %"
(re-stated locally, milli-percent). -/
def irc87 : Int := 17000

/-- Residence of the recipient for art. 14 n.º 3 a). -/
inductive Residence | eu | eeaCoop | dtcCoop | other
  deriving DecidableEq, Repr

/-- Source: Lei 2/2014 [anexo] art. 14 n.º 3 a)–d) (vigor 2017-11-19): a) EU / EEA with
cooperation / DTC State with cooperation; b) subject to tax "desde que, nas situações previstas na
subalínea 3) da alínea anterior, a taxa legal aplicável à entidade não seja inferior a 60 % da taxa
do IRC prevista no n.º 1 do artigo 87.º"; c) "uma participação não inferior a 5 %"; d) "de modo
ininterrupto, durante os 24 meses anteriores à distribuição". `rate` milli-percent, `pctBp` basis
points. -/
def exempt14n3 (res : Residence) (subject : Bool) (rate : Int) (pctBp months : Nat) (r87 : Int) :
    Bool :=
  decide (res ≠ Residence.other) && subject &&
  (decide (res ≠ Residence.dtcCoop) || decide (100 * rate ≥ 60 * r87)) &&
  decide (500 ≤ pctBp) && decide (24 ≤ months)

/-- Source: Lei 2/2014 [anexo] art. 14 n.º 8 a) (vigor 2017-11-19): Swiss parent "participação
mínima direta de 25 % … desde há pelo menos dois anos"; b)–c) as Booleans. -/
def exempt14n8 (pctBp months : Nat) (noThirdResidence bothTaxedLtd : Bool) : Bool :=
  decide (2500 ≤ pctBp) && decide (24 ≤ months) && noThirdResidence && bothTaxedLtd

/-- FINDING: with the 87 n.º 1 rate at 17 %, the n.º 3 b) floor for treaty States is 10,2 %. -/
theorem n3b_floor : ∀ rate : Int, (100 * rate ≥ 60 * irc87 ↔ 10200 ≤ rate) := by
  intro rate; simp only [irc87]; omega

/-- FINDING (redundancy): Switzerland has a DTC with Portugal; for any Swiss parent taxed at a
statutory rate ≥ 10,2 % that meets n.º 8, n.º 3 already exempts the dividend (25 % ≥ 5 %, 2 years =
24 months). n.º 8 only adds something for lower-taxed Swiss parents or if the DTC is not considered
to provide equivalent cooperation. Assumptions not derived from n.º 8: Switzerland is treated as a
n.º 3 a) 3) State (`dtcCoop`) and the parent as "sujeita e não isenta" (n.º 8 c) suggests it); the
n.º 3 proviso that the *distributor* is not under the art. 6 transparency regime (absent from n.º 8)
is not modelled. -/
theorem n8_within_n3 (pct months : Nat) (a b : Bool) (rate : Int) (hr : 10200 ≤ rate)
    (h : exempt14n8 pct months a b = true) :
    exempt14n3 Residence.dtcCoop true rate pct months irc87 = true := by
  simp only [exempt14n8, Bool.and_eq_true, decide_eq_true_eq] at h
  simp only [exempt14n3, irc87, Bool.and_eq_true, Bool.or_eq_true, decide_eq_true_eq]
  refine ⟨⟨⟨⟨by decide, trivial⟩, Or.inr (by omega)⟩, by omega⟩, by omega⟩

/-- FINDING: the n.º 3 b) floor moves with art. 87: lowering the IRC rate (e.g. from 21 % to 17 %)
lowers the floor and can only widen the exemption (monotone). -/
theorem n3_rate_floor_mono (res : Residence) (sub : Bool) (rate : Int) (p m : Nat) (r r' : Int)
    (hr : r' ≤ r) (h : exempt14n3 res sub rate p m r = true) : exempt14n3 res sub rate p m r' = true := by
  simp only [exempt14n3, Bool.and_eq_true, Bool.or_eq_true, decide_eq_true_eq] at *
  obtain ⟨⟨⟨⟨h1, h2⟩, h3⟩, h4⟩, h5⟩ := h
  exact ⟨⟨⟨⟨h1, h2⟩, h3.elim Or.inl (fun x => Or.inr (by omega))⟩, h4⟩, h5⟩

/-- Source: Lei 2/2014 [anexo] art. 14 n.º 13 b) (vigor 2017-11-19): associated companies for the
interest/royalties exemption: "participação direta de, pelo menos, 25 % … detida de modo
ininterrupto durante um período mínimo de dois anos". -/
def associated14n13 (pctBp months : Nat) : Bool := decide (2500 ≤ pctBp ∧ 24 ≤ months)

/-- Source: Lei 2/2014 [anexo] art. 91-A n.º 3 a)–b) (vigor 2016-03-31): underlying tax credit only
for holdings "não inferior a 10 % do capital social ou dos direitos de voto" held "de modo
ininterrupto, durante o ano anterior à distribuição ou seja mantida durante o tempo necessário para
completar aquele período". `months` = total uninterrupted holding period, counting months held
after the distribution (the text allows completing the year later). -/
def eligible91A (pctBp months : Nat) : Bool := decide (1000 ≤ pctBp ∧ 12 ≤ months)

/-- FINDING (asymmetry between outbound relief, art. 14 n.º 3, and inbound relief, art. 91-A
n.º 3): neither set of holdings contains the other. A 6 % holding of 30 months gets the outbound
exemption but no inbound credit; a 20 % holding of 18 months gets the inbound credit but no
outbound exemption. -/
theorem outbound_inbound_incomparable :
    (exempt14n3 Residence.eu true 0 600 30 irc87 = true ∧ eligible91A 600 30 = false) ∧
    (exempt14n3 Residence.eu true 0 2000 18 irc87 = false ∧ eligible91A 2000 18 = true) := by
  decide

/-- FINDING: the interest/royalty association test (n.º 13 b)) is strictly stronger than the
dividend test (n.º 3 c)–d)) on holding size and equal on duration. -/
theorem n13_implies_n3_holding (p m : Nat) (h : associated14n13 p m = true) : 500 ≤ p ∧ 24 ≤ m := by
  simp [associated14n13] at h; omega

/-! ## Arts. 28, 28-A, 28-B, 28-C — perdas por imparidade (arts. 35–38 are revoked) -/

/-- Generic "difference cap": deductible impairment = recognised impairment capped by the excess of
the carrying amount over the lower recoverable value.
Source: Lei 2/2014 [anexo] art. 28 n.º 1 (vigor 1900-01-01): inventories "até ao limite da diferença
entre o custo de aquisição ou de produção dos inventários e o respetivo valor realizável líquido …,
quando este for inferior àquele"; art. 28-C n.º 5 (vigor 2019-09-05): "outras aplicações … não podem
ultrapassar o montante que corresponder ao total da diferença entre a quantia escriturada … e a
respetiva quantia recuperável, quando esta for inferior àquela". -/
def diffCapImpairment (recognised carrying recoverable : Int) : Int :=
  max 0 (min recognised (max 0 (carrying - recoverable)))

/-- FINDING: the deductible impairment is bounded by both the book impairment and the loss of value,
and is never negative. -/
theorem diffCap_bounds (r c v : Int) :
    0 ≤ diffCapImpairment r c v ∧ diffCapImpairment r c v ≤ max 0 r ∧
    diffCapImpairment r c v ≤ max 0 (c - v) := by
  unfold diffCapImpairment; omega

/-- FINDING: … monotone: a lower net realisable / recoverable value never reduces the deduction. -/
theorem diffCap_antitone_value (r c v v' : Int) (h : v' ≤ v) :
    diffCapImpairment r c v ≤ diffCapImpairment r c v' := by
  unfold diffCapImpairment; omega

/-- Number of the 6-month thresholds (6, 12, 18, 24 months after maturity) that the reference date
`ref` lies strictly beyond. -/
def overdueSteps (venc ref : Date) : Nat :=
  ([6, 12, 18, 24].filter (fun k => decide ((shiftMonths venc k).key < ref.key))).length

/-- Literal table. Source: Lei 2/2014 [anexo] art. 28-B n.º 2 (vigor 2019-01-01): "a) 25 % para
créditos em mora há mais de 6 meses e até 12 meses; b) 50 % … mais de 12 meses e até 18 meses;
c) 75 % … mais de 18 meses e até 24 meses; d) 100 % para créditos em mora há mais de 24 meses." -/
def doubtfulPctTable (venc ref : Date) : Int :=
  if (shiftMonths venc 24).key < ref.key then 100
  else if (shiftMonths venc 18).key < ref.key then 75
  else if (shiftMonths venc 12).key < ref.key then 50
  else if (shiftMonths venc 6).key < ref.key then 25
  else 0

theorem shift_key_mono (t : Date) (j k : Nat) (h : j ≤ k) :
    (shiftMonths t j).key ≤ (shiftMonths t k).key := by
  simp only [shiftMonths, key]; omega

/-- FINDING: the four bands of n.º 2 partition the overdue time with no gap or overlap: the table is
exactly 25 % per elapsed 6-month step. -/
theorem doubtful_table_closed_form (venc ref : Date) :
    doubtfulPctTable venc ref = 25 * (overdueSteps venc ref : Int) := by
  have h1 := shift_key_mono venc 6 12 (by omega)
  have h2 := shift_key_mono venc 12 18 (by omega)
  have h3 := shift_key_mono venc 18 24 (by omega)
  unfold doubtfulPctTable overdueSteps
  simp only [List.filter_cons, List.filter_nil]
  by_cases a : (shiftMonths venc 6).key < ref.key <;>
  by_cases b : (shiftMonths venc 12).key < ref.key <;>
  by_cases c : (shiftMonths venc 18).key < ref.key <;>
  by_cases d : (shiftMonths venc 24).key < ref.key <;>
  simp [a, b, c, d] <;> omega

/-- FINDING: the accumulated cap of n.º 2 only grows with time, so time alone never forces a
reversal under 28-A n.º 3. -/
theorem doubtful_mono_time (venc r r' : Date) (h : r.key ≤ r'.key) :
    doubtfulPctTable venc r ≤ doubtfulPctTable venc r' := by
  unfold doubtfulPctTable
  repeat' split
  all_goals omega

/-- Kind of doubtful credit. Source: Lei 2/2014 [anexo] art. 28-B n.º 1 (vigor 2019-01-01): a)
pending execution / insolvency / PER / SIREVE; b) claimed in court or arbitration; c) "em mora há
mais de seis meses … e existam provas objetivas de imparidade e de terem sido efetuadas diligências". -/
inductive Doubt | proceedings | claimed | aged | none
  deriving DecidableEq, Repr

/-- Source: Lei 2/2014 [anexo] art. 28-B n.º 3 (vigor 2019-01-01): not doubtful: a) on the State,
regions, local authorities; b) insured or secured credits "com exceção da importância correspondente
à percentagem de descoberto obrigatório"; c)–e) related parties (> 10 %) "salvo nos casos previstos
nas alíneas a) e b) do n.º 1". n.º 2 caps only alínea c); n.º 4 same percentages for late interest.
`uncovered` = part not covered by insurance or real guarantee. -/
def deductibleCredit (kind : Doubt) (publicDebtor related : Bool) (uncovered recognised : Int)
    (venc ref : Date) : Int :=
  if publicDebtor then 0 else
  match kind with
  | .proceedings | .claimed => max 0 (min recognised uncovered)
  | .aged => if related then 0 else max 0 (min recognised (doubtfulPctTable venc ref * uncovered / 100))
  | .none => 0

/-- FINDING: the deductible impairment of a credit never exceeds its uncovered amount, whatever the
path (n.os 1–3 combined). -/
theorem credit_cap (k : Doubt) (p rel : Bool) (u r : Int) (v f : Date) (hu : 0 ≤ u) :
    deductibleCredit k p rel u r v f ≤ u := by
  have h0 : 0 ≤ doubtfulPctTable v f ∧ doubtfulPctTable v f ≤ 100 := by
    unfold doubtfulPctTable; repeat' split
    all_goals omega
  have hm : doubtfulPctTable v f * u ≤ 100 * u := Int.mul_le_mul_of_nonneg_right h0.2 hu
  have hdiv : doubtfulPctTable v f * u / 100 ≤ u := by omega
  unfold deductibleCredit
  split
  · omega
  · split
    · omega
    · omega
    · split <;> omega
    · omega

/-- FINDING: related-party credits (n.º 3 c)–e)) can only be impaired through proceedings or a
court claim, never through ageing — however long overdue. -/
theorem related_no_ageing (u r : Int) (v f : Date) :
    deductibleCredit .aged false true u r v f = 0 := by
  simp [deductibleCredit]

/-- Reversal flow: each period's tax effect is the change of the deductible stock.
Source: Lei 2/2014 [anexo] art. 28 n.º 3 (vigor 1900-01-01) "A reversão … concorre para a formação
do lucro tributável"; art. 28-A n.º 3 (vigor 2019-09-05) impairments "que não devam subsistir …
consideram-se componentes positivas do lucro tributável"; art. 39 n.º 4 (vigor 2023-12-30). -/
def stockFlows : Int → List Int → List Int
  | _, [] => []
  | prev, s :: ss => (s - prev) :: stockFlows s ss

/-- FINDING: over any horizon, deductions net of reversals telescope to the closing deductible
stock: nothing is deducted twice and every reversal is taxed exactly once. -/
theorem stockFlows_telescope (prev : Int) (ss : List Int) :
    (stockFlows prev ss).sum = (ss.getLastD prev) - prev := by
  induction ss generalizing prev with
  | nil => simp [stockFlows]
  | cons s ss ih =>
    simp only [stockFlows, List.sum_cons, ih]
    cases ss with
    | nil => simp
    | cons t ts => simp [List.getLastD]; omega

/-! ## Art. 39 — provisões (garantias a clientes) -/

/-- Exact (rational) reading. Source: Lei 2/2014 [anexo] art. 39 n.º 5 (vigor 2023-12-30): the
annual warranty provision is the warranted sales of the period times "uma percentagem que não pode
ser superior à que resulta da proporção entre a soma dos encargos derivados de garantias a clientes
efetivamente suportados nos últimos três períodos de tributação e a soma das vendas e prestações de
serviços sujeitas a garantia efetuadas nos mesmos períodos". Reading X (cross-multiplied):
`prov · Σsales ≤ salesNow · Σcosts`. -/
def warrantyOkX (prov salesNow sumCosts sumSales : Int) : Bool :=
  decide (prov * sumSales ≤ salesNow * sumCosts)

/-- Reading D (division; 0/0 taken as 0 %): `prov ≤ salesNow · Σcosts / Σsales` (floor). -/
def warrantyCapD (salesNow sumCosts sumSales : Int) : Int :=
  if sumSales ≤ 0 then 0 else salesNow * sumCosts / sumSales

/-- FINDING: the two readings agree whenever the company has warranted sales in the last three
periods … -/
theorem warranty_readings_agree (p sN c S : Int) (hS : 0 < S) :
    warrantyOkX p sN c S = true ↔ p ≤ warrantyCapD sN c S := by
  simp only [warrantyOkX, warrantyCapD, decide_eq_true_eq, show ¬ S ≤ 0 by omega, if_false]
  rw [Int.le_ediv_iff_mul_le hS]

/-- FINDING: … but for a company without warranted sales in the 3 previous periods (e.g. a start-up)
the cross-multiplied reading allows an unbounded provision, while the division reading allows none:
n.º 5 must be read with the ratio defined (0/0 → 0), else it imposes no limit at all. -/
theorem warranty_startup (p sN c : Int) (hs : 0 ≤ sN) (hc : 0 ≤ c) :
    warrantyOkX p sN c 0 = true ∧ warrantyCapD sN c 0 = 0 := by
  simp [warrantyOkX, warrantyCapD, Int.mul_nonneg hs hc]

/-- FINDING: the cap never exceeds current warranted sales when past warranty costs never exceeded
past warranted sales. -/
theorem warranty_cap_le_sales (sN c S : Int) (hs : 0 ≤ sN) (hcS : c ≤ S) :
    warrantyCapD sN c S ≤ sN := by
  unfold warrantyCapD
  split
  · omega
  · have hS : 0 < S := by omega
    rw [Int.ediv_le_iff_le_mul hS]
    have := Int.mul_le_mul_of_nonneg_left hcS hs
    omega

/-! ## Arts. 29–34 (and 31-A) — depreciações e amortizações

Rates are milli-percent (100 % = 100000); coefficients in tenths (1,5 = 15). -/

/-- Source: Lei 2/2014 [anexo] art. 30 n.º 2 (vigor 1900-01-01): declining balance only for tangible
fixed assets that "a) Não tenham sido adquiridos em estado de uso; b) Não sejam edifícios, viaturas
ligeiras de passageiros ou mistas, exceto quando afetas à exploração de serviço público de
transportes ou destinadas a ser alugadas …, mobiliário e equipamentos sociais." -/
def dbAllowed (used building car carException furniture social : Bool) : Bool :=
  !used && !building && (!car || carException) && !furniture && !social

/-- Literal reading of the coefficient (life = 100 % / r, art. 31 n.º 5): "a) 1,5, se o período de
vida útil do elemento é inferior a cinco anos; b) 2, se o período de vida útil do elemento é de cinco
ou seis anos; c) 2,5, se … é superior a seis anos" with "de cinco ou seis anos" meaning exactly 5 or
exactly 6. Source: Lei 2/2014 [anexo] art. 31 n.os 4–5 (vigor 1900-01-01). -/
def dbCoefLit (r : Int) : Option Int :=
  if 5 * r > 100000 then some 15
  else if 6 * r < 100000 then some 25
  else if 5 * r = 100000 ∨ 6 * r = 100000 then some 20
  else none

/-- Interval reading: b) covers every life in [5, 6]. Source: as `dbCoefLit`. -/
def dbCoefI (r : Int) : Int :=
  if 5 * r > 100000 then 15 else if 6 * r ≥ 100000 then 20 else 25

/-- Declining-balance rate, in tenths of a milli-percent (100 % = 1000000). -/
def dbRate (r : Int) : Int := dbCoefI r * r

/-- FINDING: the literal reading has a gap: a straight-line rate of 18 % (life 5,56 years) is
neither "inferior a cinco", nor "de cinco ou seis", nor "superior a seis" — no coefficient at all. -/
theorem db_literal_gap : dbCoefLit 18000 = none := by decide

/-- FINDING: the interval reading is total and extends the literal one wherever the latter is
defined, so it is the coherent reading. -/
theorem db_interval_extends (r c : Int) (h : dbCoefLit r = some c) : dbCoefI r = c := by
  unfold dbCoefLit at h; unfold dbCoefI
  split at h
  · simp_all
  · split at h
    · simp at h; subst h; split <;> omega
    · split at h
      · simp at h; subst h; split <;> omega
      · simp at h

/-- FINDING (non-monotone cliff): a higher straight-line rate can give a *lower* declining-balance
rate: 20 % → 40 % but 20,001 % → 30,0015 %. For every r ∈ (20 %, 26,666 %) the declining-balance
rate is below the one at exactly 20 %. -/
theorem db_not_monotone (r : Int) (h1 : 20000 < r) (h2 : 3 * r < 80000) : dbRate r < dbRate 20000 := by
  simp only [dbRate, dbCoefI]
  split <;> (try split) <;> omega

/-- FINDING: a two-decimal rate of 16,66 % (the usual rendering of 1/6) gives a life of 6,0024
years, so the literal text yields the 2,5 coefficient (41,65 %), not 2 (33,32 %). -/
theorem db_1666 : dbCoefI 16660 = 25 ∧ dbCoefI 16667 = 20 := by decide

/-- FINDING: for straight-line rates above 66,67 % the declining-balance quota exceeds 100 % of the
undepreciated value; art. 34 n.º 1 c) must then cap it. -/
theorem db_over_100 (r : Int) (h : 200000 < 3 * r) : 1000000 < dbRate r := by
  simp only [dbRate, dbCoefI]; split <;> (try split) <;> omega

/-- Source: Lei 2/2014 [anexo] art. 31-A n.º 4 (vigor 1900-01-01): "as quotas mínimas de depreciação
ou amortização são calculadas com base em taxas iguais a metade das fixadas segundo o método da
linha reta"; n.º 3 "não podendo … as quotas mínimas imputáveis ao período de tributação ser
deduzidas para efeitos de determinação do lucro de outros períodos". Minimum quota ×2 (exact). -/
def minQuota2 (base r : Int) : Int := base * r

/-- Share of the minimum quota not claimed in a period (lost for good). -/
def lostMinimum (q minq : Int) : Int := max 0 (minq - q)

/-- FINDING (bookkeeping identity): over any sequence of periods, quotas claimed plus minimum quotas
lost equal Σ max(q, min). That unclaimed minimum quotas are lost for good is the modelling of n.º 3
(`lostMinimum`), not something this identity proves. -/
theorem quotas_plus_lost (qs : List (Int × Int)) :
    (qs.map Prod.fst).sum + (qs.map (fun p => lostMinimum p.1 p.2)).sum =
    (qs.map (fun p => max p.1 p.2)).sum := by
  induction qs with
  | nil => simp
  | cons p ps ih =>
    simp only [List.map_cons, List.sum_cons]
    have : lostMinimum p.1 p.2 + p.1 = max p.1 p.2 := by unfold lostMinimum; omega
    omega

/-- FINDING (34 n.º 2 ↔ 31-A n.º 4): k years of minimum quotas (half the rate) exhaust the
depreciable value iff k·r ≥ 200 %, i.e. the maximum useful life is twice the minimum one. -/
theorem max_life_double (base r k : Int) (hb : 0 < base) :
    k * minQuota2 base r ≥ 2 * 100000 * base ↔ k * r ≥ 200000 := by
  unfold minQuota2
  constructor
  · intro h
    have : base * (k * r) ≥ base * 200000 := by
      rw [show base * (k * r) = k * (base * r) by
        rw [← Int.mul_assoc, Int.mul_comm base k, Int.mul_assoc]]
      omega
    exact Int.le_of_mul_le_mul_left this hb
  · intro h
    have := Int.mul_le_mul_of_nonneg_left h (Int.le_of_lt hb)
    rw [show k * (base * r) = base * (k * r) by
      rw [← Int.mul_assoc, Int.mul_comm k base, Int.mul_assoc]]
    omega

/-- Months of depreciation in the year of entry into use (month `m1`). Source: Lei 2/2014 [anexo]
art. 31 n.º 7 (vigor 1900-01-01): "correspondente ao número de meses contados desde o mês de entrada
em funcionamento ou utilização dos elementos". -/
def monthsFirstYear (m1 : Nat) : Nat := 13 - m1

/-- Months in the year of disposal (month `m2`). Source: Lei 2/2014 [anexo] art. 31 n.º 8 (vigor
1900-01-01): "só são aceites depreciações … correspondentes ao número de meses decorridos até ao mês
anterior ao da verificação desses eventos". -/
def monthsLastYear (m2 : Nat) : Nat := m2 - 1

/-- Months counted over the whole life, entry `(y1, m1)` and disposal `(y2, m2)` in a later year. -/
def monthsCounted (y1 m1 y2 m2 : Nat) : Nat :=
  monthsFirstYear m1 + 12 * (y2 - y1 - 1) + monthsLastYear m2

/-- FINDING: n.os 7 and 8 together count exactly the months of use (entry month included, disposal
month excluded): no month is lost or double-counted. -/
theorem months_exact (y1 m1 y2 m2 : Nat) (h : y1 < y2) (h1 : 1 ≤ m1 ∧ m1 ≤ 12) (h2 : 1 ≤ m2 ∧ m2 ≤ 12) :
    monthsCounted y1 m1 y2 m2 = (12 * y2 + m2) - (12 * y1 + m1) := by
  unfold monthsCounted monthsFirstYear monthsLastYear; omega

/-- FINDING: when entry and disposal fall in the same year, applying n.º 7 alone always over-counts
(by `13 − m2 ≥ 1` months) and n.º 8 alone over-counts by `m1 − 1` (zero only for a January entry);
only the combined reading `m2 − m1`
(consistent with `months_exact`) counts the months of use. -/
theorem same_year_readings (m1 m2 : Nat) (h1 : 1 ≤ m1) (h2 : m1 ≤ m2) (h3 : m2 ≤ 12) :
    monthsFirstYear m1 = (m2 - m1) + (13 - m2) ∧ monthsLastYear m2 = (m2 - m1) + (m1 - 1) ∧
    0 < 13 - m2 := by
  unfold monthsFirstYear monthsLastYear; omega

/-- First-year deduction (full year, straight line) of an element costing `cost` cents.
Source: Lei 2/2014 [anexo] art. 33 (vigor 1900-01-01): "Nos casos em que o custo unitário de
aquisição ou produção … não ultrapasse (euro) 1000 é aceite a sua dedução integral no período de
tributação em que seja reconhecido". -/
def firstYearDeduction (cost r : Int) : Int :=
  if cost ≤ 100000 then cost else cost * r / 100000

/-- FINDING (cliff of art. 33): for any depreciation rate below 99,999 %, an item of 1 000,01 € gives a
smaller first-year deduction than one of 1 000 €. -/
theorem small_item_cliff (r : Int) (h0 : 0 ≤ r) (h1 : r < 99999) :
    firstYearDeduction 100001 r < firstYearDeduction 100000 r := by
  simp only [firstYearDeduction]; omega

/-- Deductible depreciation of a passenger car (exact, 10⁻⁵ cent). Source: Lei 2/2014 [anexo] art. 34
n.º 1 e) (vigor 1900-01-01): not accepted "na parte correspondente ao custo de aquisição … excedente
ao montante a definir por portaria" (`T`, a parameter). -/
def carDepreciation (cost r T : Int) : Int := r * min cost T

/-- FINDING: the car limit makes the deduction monotone in cost and bounded by `r · T`. -/
theorem car_dep_mono_bounded (c c' r T : Int) (hr : 0 ≤ r) (h : c ≤ c') :
    carDepreciation c r T ≤ carDepreciation c' r T ∧ carDepreciation c' r T ≤ r * T := by
  unfold carDepreciation
  constructor
  · exact Int.mul_le_mul_of_nonneg_left (by omega) hr
  · exact Int.mul_le_mul_of_nonneg_left (by omega) hr

/-- Source: Lei 2/2014 [anexo] art. 32 n.os 1, 3 (vigor 1900-01-01): development expenses
"podem ser consideradas como gasto fiscal no período de tributação em que sejam suportadas"; "O
preceituado no n.º 1 não é aplicável aos projetos de desenvolvimento efetuados para outrem mediante
contrato." Art. 29 n.º 4 (vigor 2014-01-21): depreciation only "depois de entrarem em funcionamento
ou utilização". -/
def devImmediate (forOthers : Bool) : Bool := !forOthers
def depreciable (inUse atApproved : Bool) : Bool := inUse || atApproved

/-! ## Art. 43 — realizações de utilidade social -/

/-- Source: Lei 2/2014 [anexo] art. 43 n.º 2 (vigor 2026-01-01): "até ao limite de 15 % das despesas
com o pessoal contabilizadas a título de remunerações, ordenados ou salários"; n.º 3 "elevado para
25 %, se os trabalhadores não tiverem direito a pensões da segurança social". -/
def limitPct43 (noSSPension : Bool) : Int := if noSSPension then 25 else 15

/-- Cap of n.º 2/3 (exact: 100 × cents). -/
def cap43x100 (noSS : Bool) (payroll : Int) : Int := limitPct43 noSS * payroll

/-- Health-insurance expenses `E` (n.º 2 b)) with the n.º 16 majoration "em valor correspondente
a 120 %". Reading A: cap first, then majorate. Values ×100 (exact). Source: Lei 2/2014 [anexo]
art. 43 n.os 2, 16 (vigor 2026-01-01). -/
def healthA (noSS : Bool) (payroll E : Int) : Int := 120 * min (100 * E) (cap43x100 noSS payroll) / 100
/-- Reading B: majorate first, then cap. -/
def healthB (noSS : Bool) (payroll E : Int) : Int := min (120 * E) (cap43x100 noSS payroll)

/-- FINDING: the order of the 15 % cap and the 120 % majoration matters. Reading A (cap, then
majorate) is never below reading B, and strictly above as soon as the expenses exceed 12,5 % of
payroll (15 %/1,2); the maximum deduction is 18 % of payroll under A, 15 % under B. Modelling
assumption: health insurance is the only n.º 2 expense; in reality the 15 % cap is shared with the
n.º 2 a) and c) items (and art. 18 EBF exempt income via n.º 4 c)), which lowers both readings. -/
theorem health_readings (payroll E : Int) (hp : 0 < payroll) (hE : 0 ≤ E) :
    healthB false payroll E ≤ healthA false payroll E ∧
    (1000 * E > 125 * payroll → healthB false payroll E < healthA false payroll E) ∧
    healthA false payroll E ≤ 18 * payroll ∧ healthB false payroll E ≤ 15 * payroll := by
  simp only [healthA, healthB, cap43x100, limitPct43, Bool.false_eq_true, if_false]
  refine ⟨?_, ?_, ?_, ?_⟩ <;> omega

/-- Source: Lei 2/2014 [anexo] art. 43 n.º 6 (vigor 2026-01-01): past-service liabilities `L` above
the limit `lim` "mas não o dobro dos mesmos" — the excess is accepted "anualmente, por uma importância
correspondente, no máximo, a um sétimo daquele excesso". Total eventually accepted. -/
def pastServiceAccepted (L lim : Int) : Int :=
  if L ≤ lim then L else if L ≤ 2 * lim then lim + (L - lim) else lim

/-- Yearly maximum of the excess spread. -/
def pastServiceYearly (L lim : Int) : Int :=
  if lim < L ∧ L ≤ 2 * lim then (L - lim) / 7 else 0

/-- FINDING (cliff at twice the limit): liabilities of exactly 2·lim are accepted in full (spread
over 7 years); one cent more and the whole excess spread is lost — the accepted amount falls from
2·lim to lim. -/
theorem pastService_cliff (lim : Int) (h : 0 < lim) :
    pastServiceAccepted (2 * lim) lim = 2 * lim ∧ pastServiceAccepted (2 * lim + 1) lim = lim := by
  simp only [pastServiceAccepted]
  constructor
  · rw [if_neg (by omega), if_pos (by omega)]; omega
  · rw [if_neg (by omega), if_neg (by omega)]

/-- FINDING: seven annual sevenths absorb the excess to within 6 cents (floor), never more. -/
theorem pastService_seven (L lim : Int) (h1 : lim < L) (h2 : L ≤ 2 * lim) :
    7 * pastServiceYearly L lim ≤ L - lim ∧ L - lim < 7 * pastServiceYearly L lim + 7 := by
  simp only [pastServiceYearly, if_pos (And.intro h1 h2)]; omega

/-- Source: Lei 2/2014 [anexo] art. 43 n.º 10 (vigor 2026-01-01): on breach, the IRC corresponding to
each period's premiums is added back "agravado de uma importância que resulta da aplicação ao IRC
correspondente a cada um daqueles períodos de tributação do produto de 10 % pelo número de anos
decorridos" (×10, exact). -/
def clawback10 (irc : Int) (years : Nat) : Int := irc * (10 + years)

/-- FINDING: the n.º 10 surcharge is linear and unbounded in time: after 10 years the IRC saved is
repaid twice over, after 20 years three times; there is no cap. -/
theorem clawback_growth (irc : Int) (y : Nat) (h : 0 ≤ irc) :
    clawback10 irc 10 = 2 * (10 * irc) ∧ clawback10 irc 20 = 3 * (10 * irc) ∧
    clawback10 irc y ≤ clawback10 irc (y + 1) := by
  simp only [clawback10]
  refine ⟨by omega, by omega, ?_⟩
  have : (10 + (y : Int)) ≤ 10 + ((y + 1 : Nat) : Int) := by omega
  exact Int.mul_le_mul_of_nonneg_left this h

/-- Source: Lei 2/2014 [anexo] art. 43 n.º 7 b) (vigor 2026-01-01): supplementary contributions
accepted "na parte em que não excedam o montante acumulado das diferenças entre os valores dos
limites … relativos ao período constituído pelos 10 períodos de tributação imediatamente anteriores
… e os valores das contribuições efetuadas e aceites como gastos". Pairs (limit, accepted). -/
def unusedRoom (hist : List (Int × Int)) : Int :=
  ((hist.take 10).map (fun p => p.1 - p.2)).sum

/-- FINDING: since accepted contributions never exceed the yearly limit, the n.º 7 b) room is
non-negative and at most the sum of the last ten limits. -/
theorem unusedRoom_bounds (hist : List (Int × Int))
    (h : ∀ p ∈ hist, 0 ≤ p.2 ∧ p.2 ≤ p.1) :
    0 ≤ unusedRoom hist ∧ unusedRoom hist ≤ ((hist.take 10).map Prod.fst).sum := by
  unfold unusedRoom
  have h' : ∀ p ∈ hist.take 10, 0 ≤ p.2 ∧ p.2 ≤ p.1 := fun p hp => h p (List.mem_of_mem_take hp)
  generalize hist.take 10 = l at h'
  induction l with
  | nil => simp
  | cons p ps ih =>
    simp only [List.map_cons, List.sum_cons]
    have hp := h' p (by simp)
    have := ih (fun q hq => h' q (by simp [hq]))
    omega

/-- Majorations of art. 43. Source: Lei 2/2014 [anexo] art. 43 n.º 9 (vigor 2026-01-01) creches,
lactários e jardins-de-infância "140 %"; n.º 15 passes sociais "150 %"; n.º 16 seguros de saúde
"120 %"; n.º 17 teletrabalho "110 %". -/
inductive Social43 | creche | passe | health | telework | other
  deriving DecidableEq, Repr

def majoration43 : Social43 → Int
  | .creche => 140 | .passe => 150 | .health => 120 | .telework => 110 | .other => 100

/-- FINDING: the uncapped n.º 1 items (creches, passes) carry higher majorations than the capped
n.º 2 items (health, telework): the ordering 150 > 140 > 120 > 110 > 100. -/
theorem majoration_order :
    majoration43 .passe > majoration43 .creche ∧ majoration43 .creche > majoration43 .health ∧
    majoration43 .health > majoration43 .telework ∧ majoration43 .telework > majoration43 .other := by
  decide

/-! ## Art. 66 — imputação de rendimentos de entidades sujeitas a regime fiscal privilegiado (CFC) -/

/-- Source: Lei 2/2014 [anexo] art. 66 n.º 1 (vigor 2019-05-04): "pelo menos 25 % das partes de
capital, dos direitos de voto ou dos direitos sobre os rendimentos"; n.º 6 "a) … lista aprovada por
portaria …; ou b) O imposto sobre os lucros efetivamente pago seja inferior a 50 % do imposto que
seria devido nos termos deste Código"; n.º 7 excluded "desde que a soma dos rendimentos [passivos]
… não exceda 25 % do total dos seus rendimentos"; n.º 14 EU/EEA substance carve-out. -/
def cfcApplies (holdingBp : Nat) (listed : Bool) (taxPaid taxPT passive total : Int)
    (euSubstance : Bool) : Bool :=
  decide (2500 ≤ holdingBp) && (listed || decide (2 * taxPaid < taxPT)) &&
  !decide (4 * passive ≤ total) && !euSubstance

/-- With both taxes computed on the same base `B > 0`, the n.º 6 b) test depends only on the rate:
it bites below 8,5 % (half of 17 %). -/
theorem cfc_rate_scale (B rate : Int) (hB : 0 < B) :
    (2 * (rate * B) < irc87 * B ↔ 2 * rate < irc87) := by
  constructor
  · intro h
    have : (2 * rate) * B < irc87 * B := by rw [Int.mul_assoc]; exact h
    exact Int.lt_of_mul_lt_mul_right this (Int.le_of_lt hB)
  · intro h
    have := Int.mul_lt_mul_of_pos_right h hB
    rw [Int.mul_assoc] at this; exact this

/-- FINDING (66 vs 14 n.º 3 b)): with both taxes computed on the same base `B > 0` and the 17 % rate,
for any rate in [8,5 %, 10,2 %): (i) a non-listed entity taxed at that rate is never a CFC target
under `cfcApplies` (the n.º 6 b) test fails, whatever the holding and the passive share), and (ii) a
treaty-State parent (n.º 3 a) 3)) with that statutory rate never gets the 14 n.º 3 exemption under
`exempt14n3`, whatever its holding and holding period.
Modelling caveats: the two articles concern different roles (art. 66: a foreign entity held by a
Portuguese resident; art. 14 n.º 3: a foreign parent of a Portuguese distributor), so the "gap" is
a gap between thresholds, which bind one entity only in a cross-holding; art. 66 n.º 6 b) compares
tax *effectively paid* with the CIRC tax, which may involve the 15 % SME rate of art. 87 n.º 2 and the
actual base, while 14 n.º 3 b) uses the *statutory* rate. Here both use one rate on one base at 17 %. -/
theorem cfc_vs_14_gap (B rate : Int) (hB : 0 < B) (h1 : 8500 ≤ rate) (h2 : rate < 10200)
    (hold p m : Nat) (passive total : Int) :
    cfcApplies hold false (rate * B) (irc87 * B) passive total false = false ∧
    exempt14n3 Residence.dtcCoop true rate p m irc87 = false := by
  have hn : ¬ (2 * (rate * B) < irc87 * B) := by
    rw [cfc_rate_scale B rate hB]; simp only [irc87]; omega
  have hr : ¬ (100 * rate ≥ 60 * irc87) := by simp only [irc87]; omega
  constructor
  · simp [cfcApplies, hn]
  · simp [exempt14n3, hr]

/-- Amount imputed (exact, ×10000 for basis points). Source: Lei 2/2014 [anexo] art. 66 n.º 3
(vigor 2019-05-04): imputation "de acordo com a proporção do capital"; n.º 5 "aos lucros … é
deduzido o imposto sobre o rendimento incidente sobre esses lucros". -/
def cfcImputed (holdingBp : Nat) (profit foreignTax : Int) : Int := holdingBp * (profit - foreignTax)

theorem cfcImputed_mono (h h' : Nat) (p t : Int) (hh : h ≤ h') (hp : t ≤ p) :
    cfcImputed h p t ≤ cfcImputed h' p t := by
  unfold cfcImputed
  exact Int.mul_le_mul_of_nonneg_right (by omega) (by omega)

/-- Base in the year a dividend `D` is received after `I` was imputed earlier.
Source: Lei 2/2014 [anexo] art. 66 n.º 8 (vigor 2019-05-04): "são deduzidos na base tributável …,
até à sua concorrência, os valores que o sujeito passivo prove que já foram imputados". -/
def dividendBase (I D : Int) : Int := D - min D I

/-- FINDING (no double taxation, no leakage): imputation followed by distribution taxes, in total,
exactly `max(I, D)` — the profit is taxed once, and any distribution above the imputed amount is
taxed normally. -/
theorem cfc_once (I D : Int) : I + dividendBase I D = max I D := by
  unfold dividendBase; omega

/-- Source: Lei 2/2014 [anexo] art. 66 n.º 11 (vigor 2019-05-04): on sale of the shares, deduct the
imputed values "na parte em que os mesmos não tenham sido ainda considerados nos termos do n.º 8". -/
def saleDeduction (I D : Int) : Int := I - min D I

/-- FINDING (bookkeeping identity): across n.os 8 and 11 each imputed euro is deducted exactly once
if the shares are sold. This is immediate from the definition of `saleDeduction`, which transcribes
n.º 11's "na parte em que os mesmos não tenham sido ainda considerados nos termos do n.º 8"; it
records that the transcription is consistent, not a non-obvious property. -/
theorem cfc_deductions_once (I D : Int) :
    min D I + saleDeduction I D = I := by
  unfold saleDeduction; omega

/-- FINDING: the n.º 7 exclusion has a cliff: passive income of exactly 25 % keeps the entity out;
any amount above makes art. 66 apply, and the n.º 3 imputation (`cfcImputed`) is then of the whole
profit, which does not depend on the passive share. -/
theorem cfc_passive_cliff (h : Nat) (tp tPT : Int) (hh : 2500 ≤ h) (ht : 2 * tp < tPT) :
    cfcApplies h false tp tPT 25 100 false = false ∧ cfcApplies h false tp tPT 26 100 false = true := by
  simp [cfcApplies, hh, ht]

/-! ## Arts. 69, 69-A — regime especial de tributação dos grupos de sociedades (RETGS) -/

/-- Product of the percentages (integers, 0–100) along one chain of holdings. -/
def pathProd : List Nat → Nat
  | [] => 1
  | p :: ps => p * pathProd ps

/-- Effective holding through several chains, as a numerator over `100 ^ K` (`K` ≥ every chain
length). Source: Lei 2/2014 [anexo] art. 69 n.º 6 (vigor 2023-01-01): "a percentagem efetiva da
participação … é obtida pelo processo da multiplicação sucessiva das percentagens … e, havendo
participações … detidas de forma direta e indireta, … resulta da soma das percentagens". -/
def effNum (K : Nat) : List (List Nat) → Nat
  | [] => 0
  | p :: ps => pathProd p * 100 ^ (K - p.length) + effNum K ps

/-- Source: Lei 2/2014 [anexo] art. 69 n.º 2 (vigor 2023-01-01): "detém, direta ou indiretamente,
pelo menos, 75 % do capital de outra …, desde que tal participação lhe confira mais de 50 % dos
direitos de voto". -/
def dominates (K : Nat) (capital votes : List (List Nat)) : Bool :=
  decide (3 * 100 ^ K ≤ 4 * effNum K capital) && decide (100 ^ K < 2 * effNum K votes)

/-- Pointwise `≤` between two chains of the same shape. -/
def LeL : List Nat → List Nat → Prop
  | [], [] => True
  | a :: as, b :: bs => a ≤ b ∧ LeL as bs
  | _, _ => False

def LeLL : List (List Nat) → List (List Nat) → Prop
  | [], [] => True
  | a :: as, b :: bs => LeL a b ∧ LeLL as bs
  | _, _ => False

theorem pathProd_mono : ∀ a b : List Nat, LeL a b → pathProd a ≤ pathProd b ∧ a.length = b.length
  | [], [], _ => ⟨Nat.le_refl _, rfl⟩
  | x :: xs, y :: ys, h => by
    have ih := pathProd_mono xs ys h.2
    exact ⟨Nat.mul_le_mul h.1 ih.1, by simp [ih.2]⟩
  | [], _ :: _, h => h.elim
  | _ :: _, [], h => h.elim

theorem effNum_mono (K : Nat) : ∀ A B : List (List Nat), LeLL A B → effNum K A ≤ effNum K B
  | [], [], _ => Nat.le_refl _
  | a :: as, b :: bs, h => by
    have h1 := pathProd_mono a b h.1
    have h2 := effNum_mono K as bs h.2
    simp only [effNum, h1.2]
    exact Nat.add_le_add (Nat.mul_le_mul_right _ h1.1) h2
  | [], _ :: _, h => h.elim
  | _ :: _, [], h => h.elim

/-- FINDING (holding thresholds are monotone): raising any percentage on any chain, of capital or of
votes, never destroys group membership. -/
theorem dominates_mono (K : Nat) (C C' V V' : List (List Nat)) (hC : LeLL C C') (hV : LeLL V V')
    (h : dominates K C V = true) : dominates K C' V' = true := by
  have h1 := effNum_mono K C C' hC
  have h2 := effNum_mono K V V' hV
  simp only [dominates, Bool.and_eq_true, decide_eq_true_eq] at *
  omega

/-- FINDING (dominance is not transitive): two hops of 80 % each (both "dominated" on their own)
give 64 %, outside the group; the minimum uniform holding per hop is 75 % for one hop, 87 % for two
and 91 % for three. -/
theorem retgs_chain_thresholds :
    dominates 2 [[80, 80]] [[80, 80]] = false ∧
    dominates 1 [[75]] [[75]] = true ∧
    dominates 2 [[87, 87]] [[87, 87]] = true ∧ dominates 2 [[86, 86]] [[86, 86]] = false ∧
    dominates 3 [[91, 91, 91]] [[91, 91, 91]] = true ∧
    dominates 3 [[90, 90, 90]] [[90, 90, 90]] = false := by decide

/-- FINDING: direct and indirect holdings add up (60 % direct + 50 %·50 % = 85 %), and the voting
condition is independent: 75 % of capital with exactly 50 % of the votes does not qualify. -/
theorem retgs_sum_and_votes :
    dominates 2 [[60], [50, 50]] [[60], [50, 50]] = true ∧
    dominates 1 [[75]] [[50]] = false := by decide

/-- "Registem prejuízos fiscais nos três exercícios anteriores" — reading ALL (a loss in each of the
three years) and reading ANY. Source: Lei 2/2014 [anexo] art. 69 n.º 4 c) (vigor 2023-01-01):
"salvo, no caso das sociedades dominadas, se a participação já for detida pela sociedade dominante
há mais de dois anos". -/
def lossExclAll (l1 l2 l3 dominated heldOver2y : Bool) : Bool :=
  l1 && l2 && l3 && !(dominated && heldOver2y)
def lossExclAny (l1 l2 l3 dominated heldOver2y : Bool) : Bool :=
  (l1 || l2 || l3) && !(dominated && heldOver2y)

/-- FINDING: the two readings of n.º 4 c) genuinely differ (a single loss year excludes under ANY,
not under ALL); ALL ⇒ ANY. The dominant company never benefits from the 2-year saving clause. -/
theorem loss_readings (l1 l2 l3 d h : Bool) :
    (lossExclAll l1 l2 l3 d h = true → lossExclAny l1 l2 l3 d h = true) ∧
    lossExclAll true false false false false = false ∧ lossExclAny true false false false false = true ∧
    lossExclAll true true true false true = true := by
  cases l1 <;> cases l2 <;> cases l3 <;> cases d <;> cases h <;> decide

/-- Source: Lei 2/2014 [anexo] art. 69 n.º 3 b) (vigor 2023-01-01): "detém a participação na
sociedade dominada há mais de um ano"; n.º 13: not applicable to companies "constituídas há menos de
um ano pela sociedade dominante ou por outra sociedade que integre o grupo, desde que o nível de
participação exigido … seja detido desde a data da constituição"; n.º 3 d) no renunciation "nos três
anos anteriores". Months as `Nat`. -/
def retgsTimeOK (heldMonths : Nat) (constitutedInGroup heldSinceConstitution : Bool)
    (monthsSinceRenunciation : Option Nat) : Bool :=
  (decide (12 < heldMonths) || (constitutedInGroup && heldSinceConstitution)) &&
  (match monthsSinceRenunciation with | none => true | some k => decide (36 ≤ k))

/-- Source: Lei 2/2014 [anexo] art. 69-A n.º 1 a)–g) (vigor 2015-01-05): EU/EEA dominant company:
a) resident in a cooperating EU/EEA State; b) held "há mais de um ano"; c) "Não seja detida … pelo
menos, em 75 % … por uma sociedade residente em território português que reúna os requisitos …
para ser qualificada como dominante"; d) no renunciation in 3 years; e) subject to tax; f) limited
liability; g) its PT PE not in 69 n.º 4 a), c), d), e). -/
def eligible69A (euCoop : Bool) (heldMonths : Nat) (heldByPTDominant : Bool)
    (monthsSinceRen : Option Nat) (taxed limited peOk : Bool) : Bool :=
  euCoop && retgsTimeOK heldMonths false false monthsSinceRen && !heldByPTDominant && taxed &&
  limited && peOk

/-- FINDING: the time requirement is monotone (holding longer, or renouncing longer ago, never
hurts) and the n.º 13 start-up exception only adds cases. -/
theorem retgsTime_mono (m m' : Nat) (c s : Bool) (r : Option Nat) (h : m ≤ m')
    (hok : retgsTimeOK m c s r = true) : retgsTimeOK m' c s r = true ∧ retgsTimeOK m' true true r = true := by
  simp only [retgsTimeOK, Bool.and_eq_true, Bool.or_eq_true, decide_eq_true_eq] at *
  refine ⟨⟨hok.1.elim (fun x => Or.inl (by omega)) Or.inr, hok.2⟩, ⟨Or.inr (by simp), hok.2⟩⟩

/-- FINDING (literal reading): 69-A n.º 1 b) restates the 69 n.º 3 b) time test without the n.º 13
start-up exception — read literally, an EU dominant cannot include a company it set up less than a
year ago, although a PT dominant can. Caveat: 69-A n.º 5 applies art. 69 subsidiarily "em tudo o que
não estiver previsto no presente artigo, com as necessárias adaptações", which arguably imports
n.º 13; the theorem shows only that `eligible69A` (the literal 69-A text) has no such exception. -/
theorem eu_dominant_no_startup :
    eligible69A true 6 false none true true true = false ∧ retgsTimeOK 6 true true none = true := by
  decide

/-! ## Arts. 73–77 — fusões, cisões, entradas de ativos e permutas de partes sociais -/

/-- Source: Lei 2/2014 [anexo] art. 73 n.º 1 a) (vigor 1900-01-01): cash "que não excedam 10 % do
valor nominal … das participações que lhes forem atribuídas" (same 10 % in n.º 2 a)–b) and, "não
superior a 10 %", n.º 5). -/
def cashOK (cash nominal : Int) : Bool := decide (10 * cash ≤ nominal)

/-- FINDING: the 10 % test is measured against the *nominal* value of the new shares, not the
consideration: with low-nominal shares, cash of 10 % of nominal can be an arbitrarily small share
of the deal, and conversely shares of high nominal allow cash beyond 9 % of the total consideration
(cash / (cash + nominal) reaches 1/11 ≈ 9,09 %). -/
theorem cash_share_bound (cash nominal : Int) (h : cashOK cash nominal = true) :
    11 * cash ≤ cash + nominal := by
  simp [cashOK] at h; omega

/-- Literal reading. Source: Lei 2/2014 [anexo] art. 75 n.º 4 (vigor 2023-01-01): annual limit = "o
valor correspondente à proporção entre o valor positivo do património líquido da sociedade fundida
… e o valor do património líquido de todas as sociedades … envolvidos na operação", applied to the
beneficiary's taxable profit `lt`. `none` when the denominator is not positive. -/
def mergerCapLit (lt navF navB : Int) : Option Int :=
  if navF + navB ≤ 0 then none else some (lt * max 0 navF / (navF + navB))

/-- Coherent reading: positive parts in the denominator as well. -/
def mergerCapPos (lt navF navB : Int) : Int :=
  if max 0 navF + max 0 navB ≤ 0 then 0 else lt * max 0 navF / (max 0 navF + max 0 navB)

/-- FINDING: read literally, n.º 4 breaks down when the beneficiary has negative equity: the
"proportion" may exceed 100 % (fundida 10, beneficiária −5: twice the profit) or be undefined
(fundida 10, beneficiária −10). -/
theorem mergerCap_literal_breaks :
    mergerCapLit 1000 10 (-5) = some 2000 ∧ mergerCapLit 1000 10 (-10) = none := by decide

/-- FINDING: with positive parts throughout, the limit is always within [0, lt]. -/
theorem mergerCapPos_bounds (lt navF navB : Int) (hlt : 0 ≤ lt) :
    0 ≤ mergerCapPos lt navF navB ∧ mergerCapPos lt navF navB ≤ lt := by
  unfold mergerCapPos
  split
  · omega
  · have hd : 0 < max 0 navF + max 0 navB := by omega
    have hnum : lt * max 0 navF ≤ lt * (max 0 navF + max 0 navB) :=
      Int.mul_le_mul_of_nonneg_left (by omega) hlt
    have hnn : 0 ≤ lt * max 0 navF := Int.mul_nonneg hlt (by omega)
    constructor
    · exact Int.ediv_nonneg hnn (by omega)
    · rw [Int.ediv_le_iff_le_mul hd]; omega

/-- FINDING: the two readings coincide whenever both equities are non-negative. -/
theorem mergerCap_agree (lt navF navB : Int) (hF : 0 ≤ navF) (hB : 0 ≤ navB) (hpos : 0 < navF + navB) :
    mergerCapLit lt navF navB = some (mergerCapPos lt navF navB) := by
  unfold mergerCapLit mergerCapPos
  rw [if_neg (by omega), if_neg (by omega)]
  rw [show max 0 navF = navF by omega, show max 0 navB = navB by omega]

/-- Art. 75 n.º 1 applies art. 52 too: the 65 % cap (re-stated). Source: Lei 2/2014 [anexo] art. 52
n.º 2 (vigor 2023-01-01) "não pode exceder o montante correspondente a 65 % do respetivo lucro
tributável". FINDING: the merger limit is the binding one exactly when the merged company's share of
equity is below 65 % (exact proportions, positive profit). Pure arithmetic on exact ratios with
non-negative equities in mind: it does not use `mergerCapLit`/`mergerCapPos` (whose floor division
can differ by a cent) and assumes `f + b > 0` for the ratio to be meaningful. -/
theorem merger_vs_52 (lt f b : Int) (hlt : 0 < lt) :
    (100 * (lt * f) < 65 * lt * (f + b) ↔ 100 * f < 65 * (f + b)) := by
  constructor
  · intro h
    have : lt * (100 * f) < lt * (65 * (f + b)) := by
      rw [show lt * (100 * f) = 100 * (lt * f) by
        rw [← Int.mul_assoc, Int.mul_comm lt 100, Int.mul_assoc]]
      rw [show lt * (65 * (f + b)) = 65 * lt * (f + b) by
        rw [← Int.mul_assoc, Int.mul_comm lt 65]]
      exact h
    exact Int.lt_of_mul_lt_mul_left this (Int.le_of_lt hlt)
  · intro h
    have := Int.mul_lt_mul_of_pos_left h hlt
    rw [show lt * (100 * f) = 100 * (lt * f) by
        rw [← Int.mul_assoc, Int.mul_comm lt 100, Int.mul_assoc]] at this
    rw [show lt * (65 * (f + b)) = 65 * lt * (f + b) by
        rw [← Int.mul_assoc, Int.mul_comm lt 65]] at this
    exact this

/-- Proportional floor allocation of `x` by weights `ms` over a total `T`. Used for: art. 75 n.º 3 a)
(vigor 2023-01-01) losses "transmitidos para as sociedades beneficiárias na proporção do valor de
mercado dos patrimónios destacados"; art. 76 n.º 3 (vigor 1900-01-01) the shareholder's tax value
"repartido … com base na proporção entre o valor de mercado dos patrimónios destacados … e o valor de
mercado do património da sociedade cindida"; art. 91 n.º 3 (vigor 1900-01-01) per-country fractions
of the IRC. -/
def allocate (x T : Int) (ms : List Int) : List Int := ms.map (fun m => x * m / T)

theorem allocate_sum_mul (x T : Int) (hT : 0 < T) (ms : List Int) :
    (allocate x T ms).sum * T ≤ x * ms.sum := by
  induction ms with
  | nil => simp [allocate]
  | cons m ms ih =>
    simp only [allocate, List.map_cons, List.sum_cons] at *
    have h1 : x * m / T * T ≤ x * m := Int.ediv_mul_le _ (by omega)
    rw [Int.add_mul, Int.mul_add]
    omega

/-- FINDING (conservation): splitting losses (75 n.º 3 a)), tax basis (76 n.º 3) or the IRC fraction
(91 n.º 3) proportionally never hands out more than the whole. -/
theorem allocate_le (x T : Int) (ms : List Int) (hx : 0 ≤ x) (hT : 0 < T) (hs : ms.sum ≤ T) :
    (allocate x T ms).sum ≤ x := by
  have h1 := allocate_sum_mul x T hT ms
  have h2 : x * ms.sum ≤ x * T := Int.mul_le_mul_of_nonneg_left hs hx
  have h3 : (allocate x T ms).sum * T ≤ x * T := Int.le_trans h1 h2
  exact Int.le_of_mul_le_mul_right h3 hT

/-- Source: Lei 2/2014 [anexo] art. 76 n.º 3 / n.º 5 (vigor 1900-01-01): in a split, the shareholder's
basis `b` is divided between the shares received and those kept; n.º 5 d): "acrescendo … o montante
daquela redução ao valor para efeitos fiscais da participação que detenha na sociedade
beneficiária". Basis kept in the cindida after giving each beneficiary its floor share. -/
def basisKept (b T : Int) (ms : List Int) : Int := b - (allocate b T ms).sum

/-- FINDING: the shareholder's aggregate tax basis is conserved by the split, and the cindida keeps
at least its proportional share (rounding favours the retained shares). -/
theorem basis_conserved (b T : Int) (ms : List Int) (hb : 0 ≤ b) (hT : 0 < T) (hs : ms.sum ≤ T) :
    basisKept b T ms + (allocate b T ms).sum = b ∧ 0 ≤ basisKept b T ms := by
  have := allocate_le b T ms hb hT hs
  unfold basisKept; omega

/-- Source: Lei 2/2014 [anexo] art. 77 n.os 1, 3 (vigor 1900-01-01) and art. 76 n.os 1–2 (vigor
1900-01-01): no taxation of the shareholders if the new shares keep the old tax value; cash is
taxed. Gain recognised now (exact). -/
def exchangeGainNow (oldBasis newMV cash : Int) (carryover : Bool) : Int :=
  if carryover then cash else newMV + cash - oldBasis

/-- FINDING (neutrality = deferral): with carry-over basis, the gain taxed now plus the gain on a
later sale of the new shares at value `p` equals the immediate gain plus `p − newMV`, i.e. the
regime defers, it does not exempt. -/
theorem exchange_deferral (oldBasis newMV cash p : Int) :
    exchangeGainNow oldBasis newMV cash true + (p - oldBasis) =
    exchangeGainNow oldBasis newMV cash false + (p - newMV) := by
  simp [exchangeGainNow]; omega

/-! ## Arts. 91, 91-A — crédito de imposto por dupla tributação internacional -/

/-- "Fração do IRC, calculado antes da dedução, correspondente aos rendimentos que no país em causa
possam ser tributados, … líquidos dos gastos" (floor, cents). Source: Lei 2/2014 [anexo] art. 91
n.º 1 b) (vigor 1900-01-01). -/
def ircFraction (ircBefore netForeign mc : Int) : Int :=
  if mc ≤ 0 then 0 else ircBefore * netForeign / mc

/-- Source: Lei 2/2014 [anexo] art. 91 n.º 1 (vigor 1900-01-01): "corresponde à menor das seguintes
importâncias: a) Imposto sobre o rendimento pago no estrangeiro; b) Fração do IRC …"; n.º 2: with a
DTC, it "não pode ultrapassar o imposto pago no estrangeiro nos termos previstos pela convenção". -/
def credit91 (paid treatyCap fraction : Int) : Int := max 0 (min (min paid treatyCap) fraction)

/-- FINDING (requested bound): the credit never exceeds the foreign tax, the treaty tax or the
domestic fraction. -/
theorem credit91_le (p t f : Int) :
    0 ≤ credit91 p t f ∧ (0 ≤ p → credit91 p t f ≤ p) ∧ (0 ≤ t → credit91 p t f ≤ t) ∧
    (0 ≤ f → credit91 p t f ≤ f) := by
  unfold credit91; omega

/-- FINDING: the domestic fraction is at most the IRC itself whenever the foreign net income does
not exceed the matéria coletável. -/
theorem fraction_le_irc (irc nf mc : Int) (hirc : 0 ≤ irc) (hnf : nf ≤ mc) :
    ircFraction irc nf mc ≤ irc := by
  unfold ircFraction
  split
  · omega
  · have hmc : 0 < mc := by omega
    rw [Int.ediv_le_iff_le_mul hmc]
    have := Int.mul_le_mul_of_nonneg_left hnf hirc
    omega

/-- Per-country computation. Source: Lei 2/2014 [anexo] art. 91 n.º 3 (vigor 1900-01-01): "A dedução
prevista no n.º 1 determina-se por país considerando a totalidade dos rendimentos provenientes de cada
país". Pairs (foreign tax, domestic fraction). -/
def perCountry (cs : List (Int × Int)) : Int := (cs.map (fun c => max 0 (min c.1 c.2))).sum

/-- FINDING: the per-country limitation never gives more than an overall limitation
`min(Σ foreign tax, Σ fractions)`: excess foreign tax of a high-tax country cannot shelter income from
a low-tax one. -/
theorem perCountry_le_overall (cs : List (Int × Int)) (h : ∀ c ∈ cs, 0 ≤ c.1 ∧ 0 ≤ c.2) :
    perCountry cs ≤ (cs.map Prod.fst).sum ∧ perCountry cs ≤ (cs.map Prod.snd).sum := by
  induction cs with
  | nil => simp [perCountry]
  | cons c cs ih =>
    have hc := h c (by simp)
    have := ih (fun d hd => h d (by simp [hd]))
    simp only [perCountry, List.map_cons, List.sum_cons] at *
    omega

/-- FINDING: the per-country fractions together never exceed the IRC (allocation by income,
`allocate_le`), so the art. 91 credits can never turn the coleta negative on their own. -/
theorem fractions_le_irc (irc mc : Int) (nfs : List Int) (hirc : 0 ≤ irc) (hmc : 0 < mc)
    (hs : nfs.sum ≤ mc) : (nfs.map (fun nf => ircFraction irc nf mc)).sum ≤ irc := by
  have : nfs.map (fun nf => ircFraction irc nf mc) = allocate irc mc nfs := by
    simp only [allocate, ircFraction, show ¬ mc ≤ 0 by omega, if_false]
  rw [this]; exact allocate_le irc mc nfs hirc hmc hs

/-- Carry-forward. Source: Lei 2/2014 [anexo] art. 91 n.º 4 (vigor 1900-01-01): the unused part "pode
ser deduzido à coleta dos cinco períodos de tributação seguintes, com o limite previsto na alínea b)
do n.º 1 que corresponder aos rendimentos obtidos no país em causa". `rooms` = later fractions. -/
def carryForward : Int → List Int → List Int
  | _, [] => []
  | u, r :: rs => let d := max 0 (min u r); d :: carryForward (u - d) rs

def carried (u : Int) (rooms : List Int) : Int := (carryForward u (rooms.take 5)).sum

theorem carryForward_le (u : Int) (rooms : List Int) (hu : 0 ≤ u) : (carryForward u rooms).sum ≤ u ∧
    ∀ d ∈ carryForward u rooms, 0 ≤ d := by
  induction rooms generalizing u with
  | nil => simp [carryForward]; exact hu
  | cons r rs ih =>
    have := ih (u - max 0 (min u r)) (by omega)
    simp only [carryForward, List.sum_cons, List.mem_cons]
    refine ⟨by omega, ?_⟩
    rintro d (rfl | hd)
    · omega
    · exact this.2 d hd

/-- FINDING: over the six periods (origin + 5) the total credit never exceeds the original unused
amount, and credit not absorbed within five periods is lost (here 300 of 1 000). -/
theorem carry_bounded_and_lost (u : Int) (rooms : List Int) (hu : 0 ≤ u) :
    carried u rooms ≤ u ∧ carried 1000 [100, 100, 100, 100, 100, 1000] = 500 := by
  exact ⟨(carryForward_le u _ hu).1, by decide⟩

/-- Source: Lei 2/2014 [anexo] art. 91-A n.º 2 (vigor 2016-03-31): "a menor das seguintes
importâncias: a) Fração do imposto … pago no estrangeiro pela entidade … correspondente aos lucros e
reservas distribuídos …; b) Fração do IRC, calculado antes da dedução …, correspondente aos lucros e
reservas distribuídos …, e deduzida do crédito previsto no artigo 91.º". -/
def credit91A (underlying fraction c91 : Int) : Int := max 0 (min underlying (fraction - c91))

/-- FINDING: juridical (91) plus economic (91-A) credits never exceed the domestic IRC fraction on
the dividend: together they relieve at most the Portuguese tax on that income. -/
theorem credits_le_fraction (u f p t : Int) (hf : 0 ≤ f) :
    credit91 p t f + credit91A u f (credit91 p t f) ≤ f := by
  unfold credit91A credit91; omega

/-! ## Arts. 104-A, 105, 105-A, 107 — payments on account (complements to `Law.IRC.Base`) -/

/-- Amount of `x` inside the band `(lo, hi]`. -/
def band (x lo hi : Int) : Int := max 0 (min x hi - lo)

/-- Derrama estadual (re-stated locally; 10⁻⁵ cent). Source: Lei 2/2014 [anexo] art. 87-A n.os 1–2
(vigor 2018-01-01): on the part above 1 500 000 €: "uma, igual a (euro) 6 000 000, à qual se aplica a
taxa de 3 %; outra … 5 % …, e outra igual ao lucro tributável que exceda (euro) 35 000 000, à qual
se aplica a taxa de 9 %" (the n.º 1 table itself is "ver documento original"). -/
def derrama (lt : Int) : Int :=
  3000 * band lt 150000000 750000000 + 5000 * band lt 750000000 3500000000 +
  9000 * max 0 (lt - 3500000000)

/-- Additional payments on account (10⁻⁵ cent). Source: Lei 2/2014 [anexo] art. 105-A n.os 2–3
(vigor 2018-01-01): "uma, igual a (euro) 6 000 000, à qual se aplica a taxa de 2,5 %; outra … à qual
se aplica a taxa de 4,5 %, e outra igual ao lucro tributável que exceda (euro) 35 000 000, à qual se
aplica a taxa de 8,5 %". The n.º 2 table is "ver documento original"; the 2,5 % on 1,5–7,5 M€ is
read off n.º 3. -/
def pac (ltPrev : Int) : Int :=
  2500 * band ltPrev 150000000 750000000 + 4500 * band ltPrev 750000000 3500000000 +
  8500 * max 0 (ltPrev - 3500000000)

/-- FINDING: every 105-A rate is exactly 0,5 points below the corresponding 87-A rate: the
additional payments equal the previous year's derrama minus 0,5 % of the profit above 1,5 M€. -/
theorem pac_closed_form (x : Int) : derrama x - pac x = 500 * max 0 (x - 150000000) := by
  unfold derrama pac band; omega

/-- FINDING: with a stable profit the additional payments never exceed the derrama due, so the
104-A n.º 1 b) settlement is never negative; and 105-A n.º 1 ("nos casos em que no período de
tributação anterior fosse devida derrama estadual") is consistent with the n.º 2 formula: the
payments are positive exactly when the previous profit exceeded 1,5 M€. -/
theorem pac_le_derrama_and_trigger (x : Int) :
    pac x ≤ derrama x ∧ (0 < pac x ↔ 150000000 < x) := by
  unfold derrama pac band; constructor <;> omega

theorem pac_mono (x y : Int) (h : x ≤ y) : pac x ≤ pac y := by unfold pac band; omega

/-- Source: Lei 2/2014 [anexo] art. 104-A n.º 2 (vigor 1900-01-01): "Há lugar a reembolso …, pela
respetiva diferença, quando o valor da derrama estadual apurado na declaração for inferior ao valor
dos pagamentos adicionais por conta." -/
def derramaRefund (ltPrev lt : Int) : Int := max 0 (pac ltPrev - derrama lt)

/-- FINDING: a refund of additional payments arises only if the profit fell by more than a margin:
with `lt ≥ ltPrev` there is never a refund. -/
theorem no_refund_if_growing (a b : Int) (h : a ≤ b) : derramaRefund a b = 0 := by
  unfold derramaRefund derrama pac band; omega

/-- Source: Lei 2/2014 [anexo] art. 105 n.º 4 (vigor 2015-01-05): for the short period of 8 n.º 4 d)
"o imposto a ter em conta … é o que corresponderia a um período de 12 meses, calculado
proporcionalmente". -/
def annualised (T : Int) (months : Nat) : Int := if months = 0 then T else T * 12 / months

/-- FINDING: annualisation never lowers the reference tax (for periods up to 12 months), so
companies changing their period cannot reduce their payments on account by doing so. -/
theorem annualised_ge (T : Int) (m : Nat) (hT : 0 ≤ T) (hm : m ≤ 12) : T ≤ annualised T m := by
  unfold annualised
  split
  · omega
  · have hm0 : (0 : Int) < m := by omega
    rw [Int.le_ediv_iff_mul_le hm0]
    exact Int.mul_le_mul_of_nonneg_left (by omega) hT

/-- Source: Lei 2/2014 [anexo] art. 107 n.º 3 (vigor 1900-01-01): "Se a terceira entrega por conta a
efetuar for superior à diferença entre o imposto total que o sujeito passivo julgar devido e as
entregas já efetuadas, pode aquele limitar o terceiro pagamento a essa diferença". -/
def thirdLimited (p12 p3 Test : Int) : Int := min p3 (max 0 (Test - p12))

/-- FINDING: with the n.º 3 option, total payments on account become `min(normal total,
max(already paid, estimated tax))` — never more than the normal schedule, never less than what was
already paid. -/
theorem third_limited_total (p12 p3 T : Int) (h3 : 0 ≤ p3) :
    p12 + thirdLimited p12 p3 T = min (p12 + p3) (max p12 T) := by
  unfold thirdLimited; omega

/-- Days of compensatory interest on a late payment on account (day numbers). Source: Lei 2/2014
[anexo] art. 104 n.º 5 (vigor 1900-01-01): "começam a correr imediatamente juros compensatórios, que
são contados até ao termo do prazo para envio da declaração ou até à data do pagamento da
autoliquidação, se anterior, ou, em caso de mero atraso, até à data da entrega por conta". -/
def ppcInterestDays (due m22Deadline selfAssessPaid : Nat) (latePaid : Option Nat) : Nat :=
  match latePaid with
  | some d => if d ≤ min m22Deadline selfAssessPaid then d - due else min m22Deadline selfAssessPaid - due
  | none => min m22Deadline selfAssessPaid - due

/-- FINDING: interest on a missed payment on account never runs beyond the Modelo 22 deadline: after
that date the debt is the self-assessed tax, not the instalment. -/
theorem ppcInterest_bounded (due dl sp : Nat) (lp : Option Nat) :
    ppcInterestDays due dl sp lp ≤ dl - due := by
  unfold ppcInterestDays
  cases lp with
  | none => simp only; omega
  | some d => simp only; split <;> omega

/-- Source: Lei 2/2014 [anexo] art. 117 n.os 1 b), 6, 8, 9 (vigor 2018-01-01): the Modelo 22
obligation does not cover a) entities exempt under art. 9 "exceto quando estejam sujeitas a uma
qualquer tributação autónoma ou quando obtenham rendimentos de capitais que não tenham sido objeto de
retenção na fonte com caráter definitivo"; b) entities with only non-subject income "exceto quando
estejam sujeitas a uma qualquer tributação autónoma"; n.º 8 non-residents without PE with only
exempt or finally-withheld income; n.º 9 transparent entities are not released. -/
def mustFileM22 (exempt9 onlyNonSubject nonResOnlyFinal autonomous capitalNotFinal : Bool) : Bool :=
  if nonResOnlyFinal then false
  else if exempt9 then autonomous || capitalNotFinal
  else if onlyNonSubject then autonomous
  else true

/-- FINDING: the autonomous-taxation exception of n.º 6 is not repeated in n.º 8: a non-resident
without PE whose only Portuguese tax is autonomous taxation is released from the return, while an
exempt resident in the same position must file. -/
theorem autonomous_asymmetry :
    mustFileM22 false false true true false = false ∧ mustFileM22 true false false true false = true := by
  decide

/-- FINDING: autonomous taxation always triggers the return outside the n.º 8 case. -/
theorem autonomous_files (e o c : Bool) : mustFileM22 e o false true c = true := by
  cases e <;> cases o <;> cases c <;> rfl

end Law.IRC.Regimes
