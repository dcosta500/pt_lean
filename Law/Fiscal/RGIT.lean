import Law.Common

/-!
# RGIT — Regime Geral das Infrações Tributárias (Lei 15/2001, anexo): crime thresholds, the
# crime / contra-ordenação boundary, penalty ladders, coima frames, reductions and prescription

## (1) What is formalized (all text read from `data/dre.sqlite3`, act key `Lei 15/2001`, ctx `anexo`,
restricted to the RGIT block of that annex, fragments ord 19–180; the same ctx also carries the
original CPPT and LGT annexes)
* **Crimes, thresholds and ladders**: art. 87 (burla tributária, vigor 2012-01-01, with "valor
  elevado / consideravelmente elevado" = CP art. 202 a)/b), `DL 48/1995 [corpo]`, 50 / 200 UC);
  art. 103 n.ºs 1–2 (fraude, 15 000 €), art. 104 n.ºs 1–3 (fraude qualificada: ≥ 2 circumstances,
  invoices, > 50 000 €, > 200 000 €), art. 105 n.ºs 1, 4, 5 (abuso de confiança: > 7 500 €, 90 days,
  notification, > 50 000 €), art. 106 n.ºs 1–3 (fraude contra a SS: > 7 500 €), art. 107 (abuso de
  confiança contra a SS), art. 92 n.º 1 and 95/96 (contrabando etc.: > 15 000 €); the maximum prison
  term of every RGIT crime (arts. 87–107) for art. 22.
* **General part, crimes**: art. 12 n.ºs 1–3 (prisão ≤ 8 anos / multa 10–600 dias; pessoas colectivas
  20–1 920 dias; doubling), art. 14 (suspension ≤ 5 years, prorrogação by half), art. 15 n.º 1
  (1–500 € / 5–5 000 € per day), art. 21 n.ºs 1–3 (prescription) against CP art. 118 n.º 1
  (`DL 48/1995 [corpo]`, vigor 2024-02-14) and LGT art. 45 n.º 1 (caducidade, 4 years), art. 22 n.ºs 1–2
  (dispensa / atenuação especial) with CP art. 73 n.º 1 a) (vigor 2017-11-21), art. 44 (arquivamento).
* **General part, contra-ordenações**: art. 23 (simples / graves, 15 000 €), art. 24 n.º 2 (negligence
  = half), art. 26 n.ºs 1–4 (165 000 € / 45 000 €, half for natural persons, 50 € / 25 € minimum,
  doubling for legal persons), art. 30 n.ºs 1–2 (12,5 % / 50 % of the negligence minimum), art. 31 n.º 1
  (10 % / 20 % of the tax), art. 32 n.º 2 (halving, floors), art. 33 n.º 1, art. 34.
* **Coima types**: art. 114 n.ºs 1, 2, 6 (variable frames x…2x and 15 %…50 % of the tax), art. 117 n.º 6
  (+5 % per day), art. 118 n.ºs 1–3 (750 € … 3 × tax, up to 37 500 €; halved without tax), and the
  full fixed-amount table of arts. 113–129 (46 frames, `coimaTable`).
* **RGCO model** (defined locally for comparison; `DL 433/1982 [corpo]`): art. 17 n.ºs 1–4
  (vigor 2002-01-01), art. 18 n.º 3, art. 50-A n.º 1 (vigor 1995-10-01).

Units: money in **cents** (`Nat`, all amounts non-negative); percentages of money are kept exact by
scaling: a coima expressed as a percentage of the tax is in units of 10⁻⁵ cent ("u5": cents ×
milli-percent, `S = 100000`), and a reduction of such a coima (art. 30) is in units of 10⁻¹⁰ cent
("u10"). Prison terms in **days with 1 year = 360 days** (only comparisons between whole years matter).
The unidade de conta (UC) and the caducidade period are parameters.

## (2) FINDINGS (proved; universally quantified unless marked "concrete")
Crime / contra-ordenação boundary for unpaid withheld tax (arts. 105, 114):
* `cls105_mono_amount`, `cls105_mono_late`, `cls105_step_iff`: the classification
  none < coima < crime < qualified crime is monotone in the amount and in the delay, and (after 90
  days, unpaid after notification) changes at exactly three amounts: 0,01 €, 7 500,01 € and 50 000,01 €.
* `minSanction_drop`, `minSanction_nonmono`: crossing the 7 500 € line *lowers* the minimum pecuniary
  sanction: every amount in the simple-crime band (7 500 € < x ≤ 50 000 €) has a lower minimum (the
  crime's 10 days × 1 € = 10 €, arts. 12 n.º 1 / 15 n.º 1) than every amount in the coima band, whose
  art. 114 n.º 1 minimum is max(x, 50 €) (7 500 € at the line; dolo, natural person). For legal
  persons the crime minimum is 100 € against a coima minimum of max(2y, 50 €), so the drop holds
  exactly for coima amounts y > 50 € (`minSanction_drop_leg`). The minimum is not monotone.
* `presc_no_cliff_at_crime_threshold`, `presc105_step`: the prescription of the procedure is 5 years
  on both sides of 7 500 € (art. 33 n.º 1 vs art. 21 n.º 1); its only jump (5 → 10 years) is at
  50 000 € (art. 105 n.º 5 maximum of 5 years ⇒ CP art. 118 n.º 1 b)).
* `cls23_concrete_simple_iff`: if art. 23 classified art. 114 n.º 1 (natural person) by the concrete maximum (2x)
  instead of the abstract one (art. 23 n.º 4), the contra-ordenação would be "simples" exactly up to
  x = 7 500 € — the same line as the art. 105 crime.
Art. 114 frames under the art. 26 ceilings:
* `hi114_leg_double`, `lo114_leg_double`: with doubling (26 n.º 4) and the ceilings (26 n.ºs 1–2), the
  legal-person frame is exactly twice the natural-person one for every tax amount.
* `cap114_binds_iff_dolo`, `cap114_binds_iff_neg`: the ceiling cuts the maximum iff x > 41 250 € (dolo) / 45 000 € (negligence) —
  the same amounts for natural and legal persons. `raw114_degenerate_iff_dolo`, `raw114_degenerate_iff_neg`: read literally, the
  *minimum* (x, resp. 15 % x) exceeds the ceiling — an inverted frame — iff x > 82 500 € (dolo) /
  150 000 € (negligence), again for both kinds of person; only the reading that caps the minimum too
  is coherent (`lo114_le_hi114`). `cap114_inert_below_crime`: in the region that can still be a
  contra-ordenação after 90 days (x ≤ 7 500 €) the ceiling never binds.
Reductions (arts. 30–32):
* `min31_lt_neg_min`: the art. 31 n.º 1 base (10 % / 20 % of the tax) is strictly below the art. 30
  n.º 2 negligence minimum of art. 114 n.º 2 (15 % / 30 % after doubling, capped) exactly for
  0 < tax < 225 000 € — art. 31 n.º 1 is a lowering lex specialis, not a restatement, up to there.
* **Modelling choice behind the next findings**: `lo114` caps the art. 114 *minimum* at the art. 26
  ceiling (the only coherent reading per `raw114_degenerate_iff_*`). Under the literal reading (minimum
  uncapped) the inversion and the art. 32 proviso effect disappear (`red30a_lt_red30bRaw`,
  `att32Raw_proviso30a_never_binds`).
* `red30b_eq_six_red30a`, `red30b'_eq_four_red30a`: because art. 31 n.º 1 is limited to "alínea a)",
  for tax-dependent coimas the art. 30 b) payment is **6 ×** the art. 30 a) payment (7,5 % vs 1,25 % of
  the tax for natural persons; 15 % vs 2,5 % for legal persons; tax in [2 000 €, 150 000 €]), not the
  4 × that 50 %/12,5 % suggests;
  the 4 × ratio holds only under the reading that extends art. 31 n.º 1 to b).
* `red30a_le_red30b_iff`: **inversion** (under the capped-minimum reading `lo114`) — since the art. 31
  n.º 1 base (10 % / 20 % of the tax) is not subject to the art. 26 ceilings while the art. 114 n.º 2
  negligence minimum used for b) is taken to be, paying at
  the earliest, most favourable stage (a) costs *more* than paying at stage (b) exactly when the tax
  exceeds 900 000 € (both kinds of person). `red30aCapped_le_red30b`: capping the art. 31 base at the
  negligence ceiling restores a) ≤ b) everywhere.
* `red30a_mono`, `red30b_mono`, `red30b_le_min114dolo`: both reduced amounts are monotone in the
  tax; b) ≤ the ordinary dolo minimum (with the 50 € floor).
* `att32_proviso30b_redundant_114`, `att32_proviso30a_binds_iff`: for art. 114 the art. 32 n.º 2
  proviso "não podendo resultar um valor inferior ao que resultaria da aplicação do artigo 30.º"
  never binds through art. 30 b), and binds through art. 30 a) exactly when the tax exceeds
  3 300 000 € (again because the art. 31 base is uncapped; under the literal uncapped-minimum reading
  it never binds, `att32Raw_proviso30a_never_binds`).
* `rgit32_ge_rgco18`: RGIT art. 32 n.º 2 is never milder than the RGCO art. 18 n.º 3 model it adapts.
  `rgit30_le_rgco50A`: an art. 30 a) payment is never above the RGCO art. 50-A "pelo mínimo" payment.
Coima types:
* `f118_empty_iff`: art. 118 n.ºs 1–2 ("entre 750 € e o triplo do imposto … até 37 500 €") is an empty
  frame for every positive evaded tax below 250 €; `f118_nonmono`: for every positive tax below
  6 250 € its maximum is *below* the maximum of n.º 3 (no tax at all, 18 750 €) — forging documents
  that evade a little tax is punished with a lower maximum than forging documents that evade none.
  `f118_concrete_simple_iff`: by the concrete maximum it would be "simples" iff tax ≤ 5 000 €.
* `f117n6_cap_iff`: the "acrescida de 5 % por cada dia de atraso" of art. 117 n.º 6 reaches the art. 26
  ceiling after exactly 145 days (reading the 5 % as simple, of the 10 000 € base), for natural and
  legal persons alike; further delay is unpunished at the top of the frame.
* `rgit26_neg_halving_binds_iff` vs `rgco17_neg_halving_never_binds`: in the RGCO the negligence maxima
  of art. 17 n.º 3 are (to the cent) half the dolo maxima, so the n.º 4 halving rule always fits under
  them; in the RGIT the negligence ceilings (45 000 € / 22 500 €) are only 27 % of the dolo ceilings,
  so for a type maximum D the art. 26 ceiling, not the art. 24 n.º 2 halving, decides exactly when
  D > 90 000 € (legal) / 45 000 € (natural). Concrete: in arts. 113–129 the types affected are 113
  n.º 1 (75 000 €) and 116 n.º 4 (165 000 €) (`table_neg_cap_ids`).
* `table_below_floor_ids` (concrete): three type minima — arts. 117 n.º 3, 119 n.º 4, 125 n.º 1
  (35 €) — are below the art. 26 n.º 3 minimum of 50 € ("o montante mínimo da coima a pagar"), which
  has no "se o contrário não resultar da lei" saving clause: for natural persons those minima are dead
  letter. `table_above_cap_ids`: only art. 116 n.º 4 (165 000 €) exceeds the natural-person
  ceiling of art. 26 n.º 2 (82 500 €) and, doubled, the legal-person one. `table_wellformed`,
  `table_graves`: every frame is non-empty after art. 26; 22 of the 46 are "graves".
Crime ladders and readings:
* `fraudeA_mono_amount`, `fraudeA_mono_circ`, `fraudeA_step_iff`: the 103/104 ladder (0 / 3 / 5 / 8
  years) is monotone in the advantage and the number of circumstances; with no circumstances it jumps
  exactly at 15 000 €, 50 000,01 € and 200 000,01 €.
* `fraude_readings_differ_iff`: whether the 15 000 € floor of art. 103 n.º 2 also limits art. 104 ("os
  factos previstos no artigo anterior") matters exactly for advantages < 15 000 € with ≥ 2
  circumstances or false invoices (art. 97 uses "independentemente dos requisitos de valor" — 104 doesn't).
* `burla_ge_fraude`, `burla_fraude_thresholds_iff`: for any UC ≤ 1 000 €, burla tributária is at least
  as heavily punished as fraude for the same amount; the two ladders coincide iff UC = 1 000 €.
* `ss_tax_gap_iff`: an advantage in (7 500 €, 15 000 €) is a crime against social security but not tax
  fraud. `boundary_103_92_iff`: at exactly 15 000 € tax fraud is punishable but contrabando (art. 92,
  "superior a") is not — the only amount where they part.
* `abuso107_readings_differ_iff`: art. 107 sends to the *penalties* of art. 105 n.ºs 1 and 5 but not to
  its 7 500 € threshold; the threshold/no-threshold readings differ exactly for 0 < x ≤ 7 500 €.
* `n105n5_cumulative_violates_art12`: reading art. 105 n.º 5 "prisão de um a cinco anos **e** de
  multa de 240 a 1200 dias" as a cumulative fine for natural persons breaks the 600-day ceiling of art.
  12 n.º 1; only the distributive reading (prison: natural / fine: legal persons, as in 104) is coherent.
  `art12n3_doubling_flattens_104`: applying art. 12 n.º 3 doubling to the explicit legal-person frames
  of art. 104 would make n.º 1 and n.º 3 share the 1 920-day maximum (the n.º 3 aggravation loses its
  top) and push every raw maximum above art. 12 n.º 2.
Art. 22 / art. 21:
* `dispensa_eligible_ids` (concrete), `no_dispensa_fraude`, `no_dispensa_abuso`: art. 22 n.º 1
  dispensa (and thus art. 44 arquivamento) is available only for arts. 88, 90, 91 n.º 1 and 101 —
  never for any fraud, abuso de confiança, burla or SS crime, whatever the amount.
  `dispensa_readings_differ_iff`: if "punível com pena de prisão igual ou inferior a 2 anos" were read
  after the mandatory art. 22 n.º 2 / CP 73 a) attenuation, it would cover exactly the crimes with
  maximum in (2, 3] years — all the simple fiscal crimes (`dispensa_attenuated_ids`).
* `rgit21_eq_cp118_iff`: art. 21 n.ºs 1–2 coincide with CP art. 118 n.º 1 for every maximum ≥ 1 year;
  n.º 1 only matters below 1 year — and no RGIT crime has a maximum below 1 year
  (`all_crimes_ge_1y`), so for RGIT crimes art. 21 n.ºs 1–2 are redundant with the CP.
  `rgit21_mono`, `fraude_presc_step`: prescription along the fraud ladder is 5 / 10 / 10 years.
  `presc21n3_readings_differ_iff`, `presc21n3_fraude`: n.º 3 (liquidation-dependent offences: the
  caducidade period, LGT 45 n.º 1: 4 years) is ambiguous as to whether it also shortens the CP periods
  preserved by n.º 2; the readings differ exactly for maxima ≥ 5 years; under the wide one a
  liquidation-dependent fraud prescribes in 4 years whatever the amount, under the narrow one the
  50 000 € line is a jump from 4 to 10 years.
* `susp14_total_le`, `susp14_prorrog_idle_iff`: the art. 14 n.º 2 b) extension adds nothing iff the
  initial period (≥ 2 days) is already 5 years; it is cut by the CP 50 n.º 5 maximum iff initial > 3 y 4 m.

## (3) Left out
* Customs contra-ordenações (arts. 108–112-A, frames tied to customs value), sanções acessórias (16–20,
  28), procedural articles 35–86 other than 44; art. 29 (dispensa) and 25 (cúmulo) — see
  `Law/Coimas/Frames.lean`, which also treats arts. 23, 26, 29, 30, 32 from the RGCO-frame angle.
* Qualitative elements (dolo, "valor elevado" being assessed "no momento da prática do facto",
  circumstances of 104 n.º 1 as facts). Rounding: the statute never says how to round, we keep exact.
* Art. 26 ceilings are applied to every type "se o contrário não resultar da lei"; whether a type
  frame above them (116 n.º 4) is such a "contrário" is stated as a finding, not decided.
-/

namespace Law.Fiscal.RGIT

/-! ## Units and basic enumerations -/

/-- One year, in days (modelling convention: only whole-year comparisons are made). -/
def yr : Nat := 360

/-- Scale of "u5" amounts: cents × milli-percent. -/
def S : Nat := 100000

inductive Person | nat | leg
  deriving DecidableEq, Repr

inductive Culpa | dolo | neg
  deriving DecidableEq, Repr

/-! ## Crime thresholds -/

/-- Source: Lei 15/2001 [anexo] art. 103 n.º 2 (vigor 2006-01-01)
"Os factos previstos nos números anteriores não são puníveis se a vantagem patrimonial ilegítima
for inferior a (euro) 15000." -/
def t103 : Nat := 1500000

/-- Source: Lei 15/2001 [anexo] art. 104 n.º 2 b) (vigor 2012-01-01)
"A vantagem patrimonial for de valor superior a (euro) 50 000." -/
def t104b : Nat := 5000000

/-- Source: Lei 15/2001 [anexo] art. 104 n.º 3 (vigor 2012-01-01)
"Se a vantagem patrimonial for de valor superior a (euro) 200 000, a pena é a de prisão de 2 a 8 anos". -/
def t104n3 : Nat := 20000000

/-- Source: Lei 15/2001 [anexo] art. 105 n.º 1 (vigor 2009-01-01)
"Quem não entregar … prestação tributária de valor superior a (euro) 7500 …". -/
def t105 : Nat := 750000

/-- Source: Lei 15/2001 [anexo] art. 105 n.º 5 (vigor 2009-01-01)
"quando a entrega não efectuada for superior a (euro) 50000, a pena é a de prisão de um a cinco anos". -/
def t105n5 : Nat := 5000000

/-- Source: Lei 15/2001 [anexo] art. 106 n.º 1 (vigor 2019-01-01)
"… vantagem ilegítima de valor superior a (euro) 7500." -/
def t106 : Nat := 750000

/-- Source: Lei 15/2001 [anexo] art. 92 n.º 1 (vigor 2021-02-27)
"se o valor da prestação tributária em falta for superior a (euro) 15 000"
(identically art. 95 n.º 1, vigor 2015-01-01, and art. 96 n.º 1, vigor 2021-02-27). -/
def t92 : Nat := 1500000

/-- Art. 103 punishable (n.º 2: not punishable *below* 15 000 €). -/
def fraude103 (v : Nat) : Prop := t103 ≤ v
/-- Art. 106 n.º 1: "superior a 7500". -/
def fraudeSS106 (v : Nat) : Prop := t106 < v
/-- Art. 92 n.º 1: "superior a 15 000". -/
def contrabando92 (v : Nat) : Prop := t92 < v

theorem ss_tax_gap_iff (v : Nat) : fraudeSS106 v ∧ ¬ fraude103 v ↔ 750000 < v ∧ v < 1500000 := by
  simp only [fraudeSS106, fraude103, t106, t103]; omega

theorem boundary_103_92_iff (v : Nat) : fraude103 v ∧ ¬ contrabando92 v ↔ v = 1500000 := by
  simp only [fraude103, contrabando92, t103, t92]; omega

/-- Art. 107 n.º 1 (vigor 1900-01-01): "são punidas com as penas previstas nos n.os 1 e 5 do artigo
105.º"; n.º 2: "É aplicável o disposto nos n.os 4 e 7 do artigo 105.º" (not n.º 1's threshold).
Reading A: no value threshold. Reading B: the 7 500 € of art. 105 n.º 1 travels with the penalty. -/
def abuso107A (x : Nat) : Prop := 0 < x
def abuso107B (x : Nat) : Prop := t105 < x

theorem abuso107_readings_differ_iff (x : Nat) :
    (abuso107A x ∧ ¬ abuso107B x) ↔ 0 < x ∧ x ≤ 750000 := by
  simp only [abuso107A, abuso107B, t105]; omega

theorem abuso107_B_implies_A (x : Nat) : abuso107B x → abuso107A x := by
  simp only [abuso107A, abuso107B, t105]; omega

/-! ## Fraud ladder (arts. 103–104), natural persons: maximum prison in days (0 = not punishable) -/

/-- Reading A: art. 104 qualifies only facts punishable under art. 103 (15 000 € floor applies).
`c` = number of art. 104 n.º 1 circumstances; `inv` = art. 104 n.º 2 a) (false invoices).
Source: Lei 15/2001 [anexo] art. 103 n.ºs 1–2 (vigor 2006-01-01) "prisão até três anos";
art. 104 n.ºs 1–3 (vigor 2012-01-01) "prisão de um a cinco anos … acumulação de mais de uma das
seguintes circunstâncias", "prisão de 2 a 8 anos". -/
def fraudeMaxA (v c : Nat) (inv : Bool) : Nat :=
  if v < t103 then 0
  else if t104n3 < v then 8 * yr
  else if 2 ≤ c ∨ inv = true ∨ t104b < v then 5 * yr
  else 3 * yr

/-- Reading B: art. 104 n.º 1 / n.º 2 a) qualify "os factos previstos no artigo anterior" whatever
their value. -/
def fraudeMaxB (v c : Nat) (inv : Bool) : Nat :=
  if t104n3 < v then 8 * yr
  else if 2 ≤ c ∨ inv = true ∨ t104b < v then 5 * yr
  else if v < t103 then 0
  else 3 * yr

theorem fraudeA_mono_amount (v v' c : Nat) (inv : Bool) (h : v ≤ v') :
    fraudeMaxA v c inv ≤ fraudeMaxA v' c inv := by
  unfold fraudeMaxA; simp only [t103, t104n3, t104b, yr]; grind

theorem fraudeA_mono_circ (v c c' : Nat) (inv : Bool) (h : c ≤ c') :
    fraudeMaxA v c inv ≤ fraudeMaxA v c' inv := by
  unfold fraudeMaxA; simp only [t103, t104n3, t104b, yr]; grind

theorem fraudeB_mono_amount (v v' c : Nat) (inv : Bool) (h : v ≤ v') :
    fraudeMaxB v c inv ≤ fraudeMaxB v' c inv := by
  unfold fraudeMaxB; simp only [t103, t104n3, t104b, yr]; grind

/-- With no aggravating circumstance the ladder jumps exactly at 15 000 €, 50 000,01 €, 200 000,01 €. -/
theorem fraudeA_step_iff (v : Nat) :
    fraudeMaxA v 0 false < fraudeMaxA (v + 1) 0 false ↔
      v + 1 = 1500000 ∨ v = 5000000 ∨ v = 20000000 := by
  unfold fraudeMaxA; simp only [t103, t104n3, t104b, yr]; grind

theorem fraude_readings_differ_iff (v c : Nat) (inv : Bool) :
    fraudeMaxA v c inv ≠ fraudeMaxB v c inv ↔ v < 1500000 ∧ (2 ≤ c ∨ inv = true) := by
  unfold fraudeMaxA fraudeMaxB; simp only [t103, t104n3, t104b, yr]; cases inv <;> grind

theorem fraudeA_le_B (v c : Nat) (inv : Bool) : fraudeMaxA v c inv ≤ fraudeMaxB v c inv := by
  unfold fraudeMaxA fraudeMaxB; simp only [t103, t104n3, t104b, yr]; grind

/-! ## Burla tributária (art. 87) with the CP art. 202 value notions; `u` = UC in cents -/

/-- Source: Lei 15/2001 [anexo] art. 87 n.ºs 1–3 (vigor 2012-01-01) "prisão até três anos" /
"valor elevado … prisão de 1 a 5 anos" / "valor consideravelmente elevado … prisão de dois a oito
anos"; DL 48/1995 [corpo] art. 202 a)–b) (vigor 1900-01-01) "aquele que exceder 50 unidades de
conta" / "aquele que exceder 200 unidades de conta". -/
def burlaMax (u v : Nat) : Nat :=
  if 200 * u < v then 8 * yr else if 50 * u < v then 5 * yr else 3 * yr

theorem burla_mono (u v v' : Nat) (h : v ≤ v') : burlaMax u v ≤ burlaMax u v' := by
  unfold burlaMax; simp only [yr]; grind

/-- For any UC up to 1 000 €, burla is punished at least as heavily as fraude for every amount
(and for every amount ≥ 0,01 €, whereas fraude needs 15 000 €). -/
theorem burla_ge_fraude (u v : Nat) (hu : u ≤ 100000) : fraudeMaxA v 0 false ≤ burlaMax u v := by
  unfold burlaMax fraudeMaxA; simp only [t103, t104n3, t104b, yr]; grind

theorem burla_fraude_thresholds_iff (u : Nat) :
    (∀ v, 1500000 ≤ v → burlaMax u v = fraudeMaxA v 0 false) ↔ u = 100000 := by
  constructor
  · intro h
    have h1 := h 5000000 (by decide)
    have h2 := h 5000001 (by decide)
    unfold burlaMax fraudeMaxA at h1 h2; simp only [t103, t104n3, t104b, yr] at h1 h2
    by_cases hu : u < 100000
    · have : 50 * u < 5000000 := by omega
      grind
    · by_cases hu' : u = 100000
      · exact hu'
      · have : ¬ 50 * u < 5000001 := by omega
        have : ¬ 200 * u < 5000001 := by omega
        grind
  · rintro rfl v hv
    unfold burlaMax fraudeMaxA; simp only [t103, t104n3, t104b, yr]; grind

/-! ## Art. 105 / art. 114: classification of an unpaid withheld amount -/

inductive Cls | none | coima | crime | crimeQual
  deriving DecidableEq, Repr

def Cls.rank : Cls → Nat
  | .none => 0 | .coima => 1 | .crime => 2 | .crimeQual => 3

/-- `x` unpaid (cents), `late` days after the legal deadline, `unpaid` = not paid within 30 days of
the notification of art. 105 n.º 4 b).
Source: Lei 15/2001 [anexo] art. 105 n.ºs 1, 4 a)–b), 5 (vigor 2009-01-01) "Tiverem decorrido mais de
90 dias sobre o termo do prazo legal de entrega"; art. 114 n.º 1 (vigor 2012-01-01) "pelo período até
90 dias, ou por período superior, desde que os factos não constituam crime". -/
def cls105 (x late : Nat) (unpaid : Bool) : Cls :=
  if x = 0 then .none
  else if t105 < x ∧ 90 < late ∧ unpaid = true then
    (if t105n5 < x then .crimeQual else .crime)
  else .coima

theorem cls105_mono_amount (x x' late : Nat) (u : Bool) (h : x ≤ x') :
    (cls105 x late u).rank ≤ (cls105 x' late u).rank := by
  unfold cls105; simp only [t105, t105n5]; cases u <;> grind [Cls.rank]

theorem cls105_mono_late (x l l' : Nat) (u : Bool) (h : l ≤ l') :
    (cls105 x l u).rank ≤ (cls105 x l' u).rank := by
  unfold cls105; simp only [t105, t105n5]; cases u <;> grind [Cls.rank]

theorem cls105_step_iff (x late : Nat) (hl : 90 < late) :
    (cls105 x late true).rank < (cls105 (x + 1) late true).rank ↔
      x = 0 ∨ x = 750000 ∨ x = 5000000 := by
  unfold cls105; simp only [t105, t105n5]; grind [Cls.rank]

/-! ### Art. 26 ceilings and art. 114 frames -/

/-- Source: Lei 15/2001 [anexo] art. 26 n.ºs 1–2 (vigor 2012-01-01) "(euro) 165 000, em caso de dolo;
(euro) 45 000, em caso de negligência" (pessoas colectivas); "não podem exceder metade" (singulares). -/
def cap26 : Person → Culpa → Nat
  | .leg, .dolo => 16500000 | .leg, .neg => 4500000
  | .nat, .dolo => 8250000 | .nat, .neg => 2250000

/-- Source: Lei 15/2001 [anexo] art. 26 n.º 4 (vigor 2012-01-01) "os limites mínimo e máximo … são
elevados para o dobro sempre que sejam aplicadas a uma pessoa colectiva". -/
def dbl : Person → Nat | .nat => 1 | .leg => 2

/-- Source: Lei 15/2001 [anexo] art. 26 n.º 3 (vigor 2012-01-01) "O montante mínimo da coima a pagar
é de (euro) 50, excepto em caso de redução da coima, em que é de (euro) 25." -/
def floor26 : Nat := 5000
def floor26red : Nat := 2500

/-- Art. 114 rates (milli-percent of the tax).
Source: Lei 15/2001 [anexo] art. 114 n.º 1 (vigor 2012-01-01) "coima variável entre o valor da
prestação em falta e o seu dobro"; n.º 2 "coima variável entre 15 % e metade do imposto em falta". -/
def r114lo : Culpa → Nat | .dolo => 100000 | .neg => 15000
def r114hi : Culpa → Nat | .dolo => 200000 | .neg => 50000

/-- Raw (uncapped) limits, u5. -/
def raw114lo (p : Person) (c : Culpa) (x : Nat) : Nat := dbl p * r114lo c * x
def raw114hi (p : Person) (c : Culpa) (x : Nat) : Nat := dbl p * r114hi c * x

/-- "sem que possa ultrapassar o limite máximo abstractamente estabelecido" (n.ºs 1 and 2),
applied to both limits (the coherent reading), u5. -/
def hi114 (p : Person) (c : Culpa) (x : Nat) : Nat := min (raw114hi p c x) (cap26 p c * S)
def lo114 (p : Person) (c : Culpa) (x : Nat) : Nat := min (raw114lo p c x) (cap26 p c * S)

theorem hi114_leg_double (c : Culpa) (x : Nat) : hi114 .leg c x = 2 * hi114 .nat c x := by
  cases c <;> simp only [hi114, raw114hi, dbl, r114hi, cap26, S] <;> omega

theorem lo114_leg_double (c : Culpa) (x : Nat) : lo114 .leg c x = 2 * lo114 .nat c x := by
  cases c <;> simp only [lo114, raw114lo, dbl, r114lo, cap26, S] <;> omega

theorem cap114_binds_iff_dolo (p : Person) (x : Nat) :
    cap26 p .dolo * S < raw114hi p .dolo x ↔ 4125000 < x := by
  cases p <;> simp only [raw114hi, dbl, r114hi, cap26, S] <;> omega

theorem cap114_binds_iff_neg (p : Person) (x : Nat) :
    cap26 p .neg * S < raw114hi p .neg x ↔ 4500000 < x := by
  cases p <;> simp only [raw114hi, dbl, r114hi, cap26, S] <;> omega

theorem raw114_degenerate_iff_dolo (p : Person) (x : Nat) :
    cap26 p .dolo * S < raw114lo p .dolo x ↔ 8250000 < x := by
  cases p <;> simp only [raw114lo, dbl, r114lo, cap26, S] <;> omega

theorem raw114_degenerate_iff_neg (p : Person) (x : Nat) :
    cap26 p .neg * S < raw114lo p .neg x ↔ 15000000 < x := by
  cases p <;> simp only [raw114lo, dbl, r114lo, cap26, S] <;> omega

theorem lo114_le_hi114 (p : Person) (c : Culpa) (x : Nat) : lo114 p c x ≤ hi114 p c x := by
  cases p <;> cases c <;> simp only [lo114, hi114, raw114lo, raw114hi, dbl, r114lo, r114hi, cap26, S]
    <;> omega

theorem cap114_inert_below_crime (p : Person) (c : Culpa) (x : Nat) (h : x ≤ t105) :
    hi114 p c x = raw114hi p c x := by
  cases p <;> cases c <;> simp only [t105, hi114, raw114hi, dbl, r114hi, cap26, S] at * <;> omega

/-- Art. 23 n.ºs 2–3 by the *concrete* maximum of art. 114 n.º 1 (natural person): "simples" iff
2x ≤ 15 000 € iff x ≤ 7 500 €, i.e. the art. 105 line. -/
theorem cls23_concrete_simple_iff (x : Nat) :
    hi114 .nat .dolo x ≤ 1500000 * S ↔ x ≤ t105 := by
  simp only [hi114, raw114hi, dbl, r114hi, cap26, S, t105]; omega

/-! ### Minimum sanction around the 7 500 € line -/

/-- Minimum coima (cents) under art. 114 n.º 1 / art. 26 n.ºs 3–4, natural person, dolo. -/
def coimaMin114Nat (x : Nat) : Nat := max (min x 8250000) floor26

/-- Minimum fine of the art. 105 n.º 1 crime for a natural person: 10 days (art. 12 n.º 1) × 1 €
(art. 15 n.º 1). Source: Lei 15/2001 [anexo] art. 12 n.º 1 (vigor 1900-01-01) "multa de 10 até 600
dias"; art. 15 n.º 1 (vigor 1900-01-01) "entre (euro) 1 e (euro) 500, tratando-se de pessoas
singulares, e entre (euro) 5 e (euro) 5000, tratando-se de pessoas colectivas". -/
def crimeFineMinNat : Nat := 10 * 100
/-- Legal person: 20 days (art. 12 n.ºs 2–3) × 5 €. -/
def crimeFineMinLeg : Nat := 20 * 500

/-- Minimum pecuniary sanction as a function of the amount (natural person, after 90 days, unpaid);
only the coima and simple-crime regions carry a pecuniary minimum. -/
def minSanctionNat (x : Nat) : Nat :=
  match cls105 x 91 true with
  | .coima => coimaMin114Nat x
  | .crime => crimeFineMinNat
  | _ => 0

/-- Every amount in the simple-crime band (7 500 € < x ≤ 50 000 €) carries a lower minimum pecuniary
sanction than every amount in the coima band (0 < y ≤ 7 500 €). -/
theorem minSanction_drop (x y : Nat) (hy0 : 0 < y) (hy : y ≤ t105) (hx : t105 < x) (hx' : x ≤ t105n5) :
    minSanctionNat x < minSanctionNat y := by
  unfold minSanctionNat cls105
  have h1 : y ≠ 0 := by omega
  have h2 : x ≠ 0 := by omega
  simp only [t105, t105n5] at *
  simp [h1, h2, hx, Nat.not_lt.mpr hy, Nat.not_lt.mpr hx', crimeFineMinNat, coimaMin114Nat,
    floor26]
  omega

/-- Minimum coima (cents) under art. 114 n.º 1 / art. 26 n.ºs 3–4, legal person, dolo: the type
limit x is doubled (n.º 4), the 50 € floor of n.º 3 is not. -/
def coimaMin114Leg (x : Nat) : Nat := max (min (2 * x) 16500000) floor26

/-- Legal persons: the crime minimum (100 €) is below the coima minimum at an amount y of the coima
band (0 < y ≤ 7 500 €) exactly when y > 50 € — for y ≤ 50 € the coima minimum is the 50 € floor,
so for legal persons the drop at the 7 500 € line holds only relative to coima amounts above 50 €. -/
theorem minSanction_drop_leg (y : Nat) (hy : y ≤ t105) :
    crimeFineMinLeg < coimaMin114Leg y ↔ 5000 < y := by
  simp only [coimaMin114Leg, crimeFineMinLeg, floor26, t105] at *; omega

theorem minSanction_nonmono :
    minSanctionNat 750000 = 750000 ∧ minSanctionNat 750001 = 1000 := by decide

/-- Maximum fine of the simple crime (360 days × 500 €) vs the coima maximum just below the line. -/
theorem crime_max_gt_coima_max (x : Nat) (h : x ≤ t105) :
    hi114 .nat .dolo x < 360 * 50000 * S := by
  simp only [t105, hi114, raw114hi, dbl, r114hi, cap26, S] at *; omega

/-! ## Arts. 30–32: reduction and special attenuation of tax-dependent coimas -/

/-- Source: Lei 15/2001 [anexo] art. 31 n.º 1 (vigor 2021-02-27) "é considerado montante mínimo,
para efeitos da alínea a) do n.º 1 do artigo 30.º, 10 % ou 20 % da prestação tributária devida,
conforme … pessoa singular ou coletiva" (u5). -/
def min31 : Person → Nat → Nat | .nat, x => 10000 * x | .leg, x => 20000 * x

/-- 25 € floor in u10. -/
def floorRedU10 : Nat := floor26red * S * S

/-- Source: Lei 15/2001 [anexo] art. 30 n.º 1 a) (vigor 2021-02-27) "para 12,5 % do montante mínimo
legal"; art. 26 n.º 3 (25 € floor). u10. -/
def red30a (p : Person) (x : Nat) : Nat := max (min31 p x * 12500) floorRedU10

/-- Source: Lei 15/2001 [anexo] art. 30 n.º 1 b) (vigor 2021-02-27) "para 50 % do montante mínimo
legal"; n.º 2 "é considerado sempre montante mínimo da coima o estabelecido para os casos de
negligência" (art. 114 n.º 2: 15 %). u10. -/
def red30b (p : Person) (x : Nat) : Nat := max (lo114 p .neg x * 50000) floorRedU10

/-- Alternative reading: art. 31 n.º 1's base also used for alínea b). -/
def red30b' (p : Person) (x : Nat) : Nat := max (min31 p x * 50000) floorRedU10

theorem min31_lt_neg_min (p : Person) (x : Nat) :
    min31 p x < lo114 p .neg x ↔ 0 < x ∧ x < 22500000 := by
  cases p <;> simp only [min31, lo114, raw114lo, dbl, r114lo, cap26, S] <;> omega

theorem red30b_eq_six_red30a (p : Person) (x : Nat) (h1 : 200000 ≤ x) (h2 : x ≤ 15000000) :
    red30b p x = 6 * red30a p x := by
  cases p <;> simp only [red30a, red30b, min31, lo114, raw114lo, dbl, r114lo, cap26, S,
    floorRedU10, floor26red] <;> omega

theorem red30b'_eq_four_red30a (p : Person) (x : Nat) (h1 : 200000 ≤ x) :
    red30b' p x = 4 * red30a p x := by
  cases p <;> simp only [red30a, red30b', min31, floorRedU10, floor26red, S] <;> omega

theorem red30a_mono (p : Person) (x x' : Nat) (h : x ≤ x') : red30a p x ≤ red30a p x' := by
  cases p <;> simp only [red30a, min31, floorRedU10, floor26red, S] <;> omega

theorem red30b_mono (p : Person) (x x' : Nat) (h : x ≤ x') : red30b p x ≤ red30b p x' := by
  cases p <;> simp only [red30b, lo114, raw114lo, dbl, r114lo, cap26, floorRedU10, floor26red, S]
    <;> omega

/-- The earlier, more favourable stage (a) costs *more* than (b) once the tax exceeds 900 000 €:
art. 31 n.º 1's 10 % / 20 % base is not capped, while the n.º 2 negligence minimum of art. 114 is. -/
theorem red30a_le_red30b_iff (p : Person) (x : Nat) : red30a p x ≤ red30b p x ↔ x ≤ 90000000 := by
  cases p <;> simp only [red30a, red30b, min31, lo114, raw114lo, dbl, r114lo, cap26, S,
    floorRedU10, floor26red] <;> omega

/-- Literal reading: the art. 114 n.º 2 negligence minimum (15 % / 30 %) is not capped by art. 26. -/
def red30bRaw (p : Person) (x : Nat) : Nat := max (raw114lo p .neg x * 50000) floorRedU10

/-- Under the literal (uncapped-minimum) reading there is no inversion: a) < b) for every tax > 2 000 €
(below that both sit on the 25 € floor). The inversion of `red30a_le_red30b_iff` is therefore an
artifact of the capped-minimum reading `lo114`. -/
theorem red30a_lt_red30bRaw (p : Person) (x : Nat) (h : 200000 ≤ x) : red30a p x < red30bRaw p x := by
  cases p <;> simp only [red30a, red30bRaw, min31, raw114lo, dbl, r114lo, floorRedU10, floor26red, S]
    <;> omega

/-- Reading that caps the art. 31 n.º 1 base at the art. 26 negligence ceiling restores the order. -/
def red30aCapped (p : Person) (x : Nat) : Nat := max (min (min31 p x) (cap26 p .neg * S) * 12500) floorRedU10

theorem red30aCapped_le_red30b (p : Person) (x : Nat) : red30aCapped p x ≤ red30b p x := by
  cases p <;> simp only [red30aCapped, red30b, min31, lo114, raw114lo, dbl, r114lo, cap26, S,
    floorRedU10, floor26red] <;> omega

/-- Ordinary dolo minimum of art. 114 n.º 1 with the 50 € floor, u10. -/
def min114doloU10 (p : Person) (x : Nat) : Nat := max (lo114 p .dolo x) (floor26 * S) * S

theorem red30b_le_min114dolo (p : Person) (x : Nat) : red30b p x ≤ min114doloU10 p x := by
  cases p <;> simp only [red30b, min114doloU10, lo114, raw114lo, dbl, r114lo, cap26, S,
    floorRedU10, floor26red, floor26] <;> omega

/-- Source: Lei 15/2001 [anexo] art. 32 n.º 2 (vigor 2021-02-27) "os limites máximo e mínimo da coima
são reduzidos para metade, não podendo resultar um valor inferior ao que resultaria da aplicação do
artigo 30.º, nem ser inferior a 25 (euro)". Half the (floored) dolo minimum of art. 114, u10. -/
def att32lo114 (p : Person) (x : Nat) : Nat := min114doloU10 p x / 2

theorem att32_proviso30b_redundant_114 (p : Person) (x : Nat) : red30b p x ≤ att32lo114 p x := by
  cases p <;> simp only [att32lo114, red30b, min114doloU10, lo114, raw114lo, dbl,
    r114lo, cap26, S, floorRedU10, floor26red, floor26] <;> omega

/-- The art. 30 a) proviso of art. 32 n.º 2 binds exactly above 3 300 000 € of tax. -/
theorem att32_proviso30a_binds_iff (p : Person) (x : Nat) :
    att32lo114 p x < red30a p x ↔ 330000000 < x := by
  cases p <;> simp only [att32lo114, red30a, min114doloU10, min31, lo114, raw114lo, dbl,
    r114lo, cap26, S, floorRedU10, floor26red, floor26] <;> omega

/-- Literal reading for art. 32 n.º 2: half of the uncapped dolo minimum (with the 50 € floor), u10. -/
def att32lo114Raw (p : Person) (x : Nat) : Nat := max (raw114lo p .dolo x) (floor26 * S) * S / 2

theorem att32Raw_proviso30a_never_binds (p : Person) (x : Nat) : red30a p x ≤ att32lo114Raw p x := by
  cases p <;> simp only [att32lo114Raw, red30a, min31, raw114lo, dbl, r114lo, S, floorRedU10,
    floor26red, floor26] <;> omega

/-! ### RGCO model (DL 433/82), defined locally -/

/-- Source: DL 433/1982 [corpo] art. 18 n.º 3 (vigor 1995-10-01) "os limites máximo e mínimo da coima
são reduzidos para metade" (exact, doubled to avoid halves). -/
def rgco18lo2 (lo : Nat) : Nat := lo
/-- RGIT art. 32 n.º 2 lower limit (doubled): half the minimum, not below the art. 30 a) amount
(12,5 % of `loNeg`) nor 25 €. Units: cents × 2000. -/
def rgit32lo2000 (lo loNeg : Nat) : Nat := max (lo * 1000) (max (loNeg * 250) (floor26red * 2000))

theorem rgit32_ge_rgco18 (lo loNeg : Nat) : rgco18lo2 lo * 1000 ≤ rgit32lo2000 lo loNeg := by
  simp only [rgco18lo2, rgit32lo2000]; omega

/-- Source: DL 433/1982 [corpo] art. 50-A n.º 1 (vigor 1995-10-01) "o pagamento voluntário da coima, a
qual … será liquidada pelo mínimo". An RGIT minimum is at least 50 € (art. 26 n.º 3). Units ×1000. -/
theorem rgit30_le_rgco50A (lo : Nat) :
    max (lo * 125) (floor26red * 1000) ≤ max lo floor26 * 1000 := by
  simp only [floor26red, floor26]; omega

/-- Source: DL 433/1982 [corpo] art. 17 n.ºs 1–3 (vigor 2002-01-01) "(euro) 3740,98", "(euro)
44891,81", "respectivamente, de (euro) 1870,49 e de (euro) 22445,91". -/
def rgcoMax : Person → Nat | .nat => 374098 | .leg => 4489181
def rgcoNegMax : Person → Nat | .nat => 187049 | .leg => 2244591

/-- RGCO: the n.º 4 halving of any maximum D within n.ºs 1–2 always fits under n.º 3. -/
theorem rgco17_neg_halving_never_binds (p : Person) (D : Nat) (h : D ≤ rgcoMax p) :
    D ≤ 2 * rgcoNegMax p := by
  cases p <;> simp only [rgcoMax, rgcoNegMax] at * <;> omega

/-- RGIT: the art. 26 n.º 1 b) ceiling, not the art. 24 n.º 2 halving, decides the negligent maximum
of a type with maximum D exactly when D > 2·ceiling (90 000 € legal / 45 000 € natural). -/
theorem rgit26_neg_halving_binds_iff (p : Person) (D : Nat) :
    2 * cap26 p .neg < D ↔ (p = .nat ∧ 4500000 < D) ∨ (p = .leg ∧ 9000000 < D) := by
  -- exact comparison of D/2 with the ceiling (no integer division): D/2 > cap ↔ D > 2·cap
  cases p <;> simp only [cap26, reduceCtorEq, false_and, true_and, or_false, false_or]

theorem rgit26_neg_lt_half_dolo (p : Person) : 2 * cap26 p .neg < cap26 p .dolo := by
  cases p <;> decide

/-! ## Variable coima types -/

/-- Source: Lei 15/2001 [anexo] art. 118 n.ºs 1–2 (vigor 2012-01-01) "coima variável entre (euro) 750 e
o triplo do imposto que deixou de ser liquidado, até (euro) 37 500"; n.º 3 "No caso de não haver
imposto a liquidar, os limites … são reduzidos a metade" (cents; `t` = evaded tax). -/
def lo118 (t : Nat) : Nat := if t = 0 then 37500 else 75000
def hi118 (t : Nat) : Nat := if t = 0 then 1875000 else min (3 * t) 3750000

theorem f118_empty_iff (t : Nat) (h : 0 < t) : hi118 t < lo118 t ↔ t < 25000 := by
  simp only [hi118, lo118]; split <;> omega

theorem f118_nonmono (t : Nat) (h0 : 0 < t) (h : t < 625000) : hi118 t < hi118 0 := by
  have : t ≠ 0 := by omega
  simp [hi118, this]; omega

theorem f118_concrete_simple_iff (t : Nat) (h : 0 < t) : hi118 t ≤ 1500000 ↔ t ≤ 500000 := by
  simp only [hi118]; split <;> omega

/-- Source: Lei 15/2001 [anexo] art. 117 n.º 6 (vigor 2026-06-08) "coima de (euro) 500 a (euro) 10 000,
acrescida de 5 % por cada dia de atraso": maximum after `d` days, ×100, doubled for legal persons.
Modelling choice: the 5 % is simple (linear, of the 10 000 € base maximum), not compounded. -/
def hi117n6x100 (p : Person) (d : Nat) : Nat := dbl p * 1000000 * (100 + 5 * d)

theorem f117n6_cap_iff (p : Person) (d : Nat) :
    cap26 p .dolo * 100 < hi117n6x100 p d ↔ 145 < d := by
  cases p <;> simp only [hi117n6x100, dbl, cap26] <;> omega

/-! ## Fixed coima table, arts. 113–129 (type frames, natural persons, cents) -/

structure Frame where
  art : String
  n : String
  lo : Nat
  hi : Nat
  /-- expressly "contraordenação grave" (art. 23 n.º 3, second branch) -/
  grave : Bool
  deriving Repr, DecidableEq

/-- Source: Lei 15/2001 [anexo] arts. 113, 114 n.º 6, 115 (vigor 2012-01-01), 116 (2019-10-01), 117
(2026-06-08), 118 n.º 3 (2012-01-01). First rows of `coimaTable`. -/
def coimaTable113to118 : List Frame := [
  ⟨"113", "1", 37500, 7500000, false⟩,
  ⟨"114", "6", 7500, 200000, false⟩,
  ⟨"115", "", 7500, 150000, false⟩,
  ⟨"116", "1", 15000, 375000, false⟩,
  ⟨"116", "4", 300000, 16500000, false⟩,
  ⟨"117", "1", 15000, 375000, false⟩,
  ⟨"117", "2", 30000, 750000, false⟩,
  ⟨"117", "3", 3500, 75000, false⟩,
  ⟨"117", "4", 7500, 37500, false⟩,
  ⟨"117", "6", 50000, 1000000, false⟩,
  ⟨"117", "7", 50000, 1000000, false⟩,
  ⟨"117", "8", 50000, 2250000, false⟩,
  ⟨"117", "9", 20000, 1000000, true⟩,
  ⟨"117", "10a", 200000, 2250000, false⟩,
  ⟨"117", "10b", 100000, 2250000, false⟩,
  ⟨"117", "12", 50000, 2250000, false⟩,
  ⟨"118", "3", 37500, 1875000, false⟩,
]

/-- Source: Lei 15/2001 [anexo] arts. 119 (vigor 2019-10-01), 119-A (2012-01-01), 119-B
(2026-06-08), 120 (2017-01-01), 121 to 123 (1900-01-01), 124 (2017-07-01), 125 to 127
(1900-01-01), 128 (2021-02-27), 129 (2020-09-01). Last rows of `coimaTable`. -/
def coimaTable119to129 : List Frame := [
  ⟨"119", "1", 37500, 2250000, false⟩,
  ⟨"119", "2", 9375, 562500, false⟩,
  ⟨"119", "4", 3500, 75000, false⟩,
  ⟨"119-A", "1", 37500, 2250000, false⟩,
  ⟨"119-A", "2", 9375, 562500, false⟩,
  ⟨"119-B", "1", 50000, 1125000, false⟩,
  ⟨"119-B", "2", 100000, 2250000, false⟩,
  ⟨"119-B", "3", 25000, 1125000, false⟩,
  ⟨"119-B", "4", 25000, 1125000, false⟩,
  ⟨"120", "1", 22500, 2250000, false⟩,
  ⟨"121", "1", 20000, 1000000, true⟩,
  ⟨"122", "1", 7500, 75000, false⟩,
  ⟨"123", "1", 15000, 375000, false⟩,
  ⟨"123", "2", 7500, 200000, false⟩,
  ⟨"124", "1", 7500, 750000, false⟩,
  ⟨"124", "2", 7500, 375000, false⟩,
  ⟨"125", "1", 3500, 75000, false⟩,
  ⟨"125", "2", 37500, 375000, false⟩,
  ⟨"125-A", "", 37500, 3750000, false⟩,
  ⟨"125-B", "", 37500, 3750000, false⟩,
  ⟨"126", "", 37500, 3750000, false⟩,
  ⟨"127", "1", 75000, 3750000, false⟩,
  ⟨"127", "2", 75000, 3750000, false⟩,
  ⟨"128", "1", 375000, 3750000, false⟩,
  ⟨"128", "2", 150000, 1875000, false⟩,
  ⟨"128", "3", 150000, 1875000, false⟩,
  ⟨"129", "1", 27000, 2700000, false⟩,
  ⟨"129", "2", 18000, 450000, false⟩,
  ⟨"129", "3", 18000, 450000, false⟩ ]

/-- Sources: Lei 15/2001 [anexo] arts. 113 (vigor 2012-01-01), 114 n.º 6 (2012-01-01), 115
(2012-01-01), 116 (2019-10-01), 117 (2026-06-08), 118 n.º 3 (2012-01-01), 119 (2019-10-01), 119-A
(2012-01-01), 119-B (2026-06-08), 120 (2017-01-01), 121 (1900-01-01), 122, 123 (1900-01-01), 124
(2017-07-01), 125, 125-A, 125-B, 126, 127 (1900-01-01), 128 (2021-02-27), 129 (2020-09-01): every
"coima de (euro) X a (euro) Y" with fixed amounts; 119 n.º 2 / 119-A n.º 2 quartered, 118 n.º 3 halved. -/
def coimaTable : List Frame :=
  coimaTable113to118 ++ coimaTable119to129

/-- Art. 23 n.ºs 2–4: grave iff abstract maximum > 15 000 € or expressly qualified. -/
def Frame.isGrave (f : Frame) : Bool := decide (1500000 < f.hi) || f.grave

/-- Effective frame under art. 26 (dolo): doubled for legal persons, floored at 50 €, capped. -/
def Frame.effLo (f : Frame) (p : Person) : Nat := max (dbl p * f.lo) floor26
def Frame.effHi (f : Frame) (p : Person) : Nat := min (dbl p * f.hi) (cap26 p .dolo)

theorem table_length : coimaTable.length = 46 := by decide

theorem table_wellformed :
    coimaTable.all (fun f => decide (f.lo ≤ f.hi) && decide (f.effLo .nat ≤ f.effHi .nat)
      && decide (f.effLo .leg ≤ f.effHi .leg)) = true := by decide

theorem table_graves : (coimaTable.filter Frame.isGrave).length = 22 := by decide

theorem table_below_floor_ids :
    (coimaTable.filter (fun f => decide (f.lo < floor26))).map (fun f => (f.art, f.n)) =
      [("117", "3"), ("119", "4"), ("125", "1")] := by decide

theorem table_above_cap_ids :
    (coimaTable.filter (fun f => decide (cap26 .nat .dolo < f.hi))).map (fun f => (f.art, f.n)) =
      [("116", "4")] ∧
    (coimaTable.filter (fun f => decide (cap26 .leg .dolo < 2 * f.hi))).map (fun f => (f.art, f.n)) =
      [("116", "4")] := by decide

/-- Types whose negligent maximum (art. 24 n.º 2: half) is cut by art. 26 n.º 1 b) / n.º 2. -/
theorem table_neg_cap_ids :
    (coimaTable.filter (fun f => decide (2 * cap26 .nat .neg < f.hi))).map (fun f => (f.art, f.n)) =
      [("113", "1"), ("116", "4")] ∧
    (coimaTable.filter (fun f => decide (2 * cap26 .leg .neg < 2 * f.hi))).map (fun f => (f.art, f.n)) =
      [("113", "1"), ("116", "4")] := by decide

/-! ## Criminal penalties: art. 12, art. 104/105 frames -/

/-- Source: Lei 15/2001 [anexo] art. 12 n.ºs 1–2 (vigor 1900-01-01) "multa de 10 até 600 dias" /
"multa de 20 até 1920 dias". -/
def fineMaxNat : Nat := 600
def fineMaxLeg : Nat := 1920

/-- Source: Lei 15/2001 [anexo] art. 105 n.º 5 (vigor 2009-01-01) "a pena é a de prisão de um a cinco
anos e de multa de 240 a 1200 dias para as pessoas colectivas". Cumulative reading: the natural
person also gets the 240–1200 day fine. -/
def n105n5FineMax : Nat := 1200

theorem n105n5_cumulative_violates_art12 : fineMaxNat < n105n5FineMax ∧ n105n5FineMax ≤ fineMaxLeg := by
  decide

/-- Explicit legal-person frames (days): 104 n.ºs 1–2, 104 n.º 3, 105 n.º 5, 87 n.ºs 2–3, 97, 97-A n.º 1
(art. 97-A n.º 1, vigor 2012-01-01, "multa de 240 a 1200 dias para as pessoas colectivas"). The 120–480
day fines of arts. 92 n.º 1 / 96 n.º 1 (second frames) are not person-specific and are excluded.
Source: Lei 15/2001 [anexo] art. 104 n.ºs 1, 3 (vigor 2012-01-01) "multa de 240 a 1200 dias",
"multa de 480 a 1920 dias"; art. 87 n.ºs 2–3 (vigor 2012-01-01); art. 97 (vigor 2021-02-27). -/
def legalFrames : List (Nat × Nat) :=
  [(240, 1200), (480, 1920), (240, 1200), (240, 1200), (480, 1920), (240, 1200), (240, 1200)]

/-- Art. 12 n.º 3 doubling "sem prejuízo dos limites estabelecidos no número anterior". -/
def doubleCapped (f : Nat × Nat) : Nat × Nat := (min (2 * f.1) fineMaxLeg, min (2 * f.2) fineMaxLeg)

theorem art12n3_doubling_flattens_104 :
    (doubleCapped (240, 1200)).2 = (doubleCapped (480, 1920)).2 ∧
    legalFrames.all (fun f => decide (fineMaxLeg < 2 * f.2)) = true := by decide

/-- Generally: doubling any legal frame with max ≥ 960 days reaches the art. 12 n.º 2 ceiling. -/
theorem doubling_hits_ceiling (lo hi : Nat) (h : 960 ≤ hi) : (doubleCapped (lo, hi)).2 = 1920 := by
  simp only [doubleCapped, fineMaxLeg]; omega

/-! ## Art. 22: dispensa da pena; maximum prison of every RGIT crime (natural persons, days) -/

/-- Sources: Lei 15/2001 [anexo] arts. 87 n.ºs 1–3, 88 n.ºs 1–2, 89 n.ºs 1, 3, 90, 91 n.ºs 1–3, 92 n.º 1
(two frames), 93–96, 97, 97-A n.ºs 1–2, 98, 99, 100 n.ºs 1–2, 101, 103, 104 n.ºs 1, 3, 105 n.ºs 1, 5,
106, 106-A, 107 (vigor dates as in the DB, 1900-01-01 … 2021-02-27). -/
def crimeMax : List (String × Nat) := [
  ("87.1", 3*yr), ("87.2", 5*yr), ("87.3", 8*yr), ("88.1", 2*yr), ("88.2", 1*yr),
  ("89.1", 5*yr), ("89.3", 8*yr), ("90", 2*yr), ("91.1", 1*yr), ("91.2", 3*yr), ("91.3", 3*yr),
  ("92.1", 3*yr), ("92.1e", 4*yr), ("93", 3*yr), ("94", 3*yr), ("95", 3*yr), ("96", 3*yr),
  ("96.q", 4*yr), ("97", 5*yr), ("97-A.1", 5*yr), ("97-A.2", 3*yr), ("98", 3*yr), ("99", 3*yr),
  ("100.1", 3*yr), ("100.2", 5*yr), ("101", 2*yr), ("103", 3*yr), ("104", 5*yr), ("104.3", 8*yr),
  ("105.1", 3*yr), ("105.5", 5*yr), ("106", 3*yr), ("106-A", 3*yr), ("107.1", 3*yr), ("107.5", 5*yr)]

/-- Source: Lei 15/2001 [anexo] art. 22 n.º 1 (vigor 2014-01-01) "o crime for punível com pena de
prisão igual ou inferior a 2 anos". -/
def dispensaEligible (m : Nat) : Bool := decide (m ≤ 2 * yr)

/-- Alternative reading: after the mandatory attenuation of art. 22 n.º 2, CP art. 73 n.º 1 a)
(vigor 2017-11-21) "O limite máximo da pena de prisão é reduzido de um terço". -/
def dispensaEligibleAtt (m : Nat) : Bool := decide (m - m / 3 ≤ 2 * yr)

theorem dispensa_eligible_ids :
    (crimeMax.filter (fun c => dispensaEligible c.2)).map Prod.fst = ["88.1", "88.2", "90", "91.1", "101"] := by
  decide

theorem dispensa_attenuated_ids :
    (crimeMax.filter (fun c => dispensaEligibleAtt c.2 && !dispensaEligible c.2)).map Prod.fst =
      ["87.1", "91.2", "91.3", "92.1", "93", "94", "95", "96", "97-A.2", "98", "99", "100.1",
       "103", "105.1", "106", "106-A", "107.1"] := by decide

theorem dispensa_readings_differ_iff (m : Nat) :
    (dispensaEligibleAtt m = true ∧ dispensaEligible m = false) ↔ 720 < m ∧ m ≤ 1080 := by
  simp only [dispensaEligibleAtt, dispensaEligible, yr, decide_eq_true_eq, decide_eq_false_iff_not]
  omega

theorem no_dispensa_fraude (v c : Nat) (inv : Bool) (h : fraudeMaxA v c inv ≠ 0) :
    dispensaEligible (fraudeMaxA v c inv) = false := by
  unfold fraudeMaxA at *; simp only [dispensaEligible, t103, t104n3, t104b, yr] at *
  split <;> (try split) <;> (try split) <;> simp_all

theorem no_dispensa_burla (u v : Nat) : dispensaEligible (burlaMax u v) = false := by
  unfold burlaMax; simp only [dispensaEligible, yr]; split <;> (try split) <;> decide

/-- Art. 105 max prison for a crime-classified amount: 3 years, 5 years above 50 000 €. -/
def abusoMax (x : Nat) : Nat := if t105n5 < x then 5 * yr else 3 * yr

theorem no_dispensa_abuso (x : Nat) : dispensaEligible (abusoMax x) = false := by
  unfold abusoMax; simp only [dispensaEligible, yr]; split <;> decide

/-! ## Art. 21: prescription of the criminal procedure, vs CP art. 118 -/

/-- Source: DL 48/1995 [corpo] art. 118 n.º 1 a)i), b), c), d) (vigor 2024-02-14) "15 anos … superior
a 10 anos", "10 anos … igual ou superior a 5 anos, mas que não exceda 10 anos", "5 anos … igual ou
superior a 1 ano, mas inferior a 5 anos", "2 anos, nos casos restantes" (years; `m` max in days). -/
def cp118 (m : Nat) : Nat :=
  if 10 * yr < m then 15 else if 5 * yr ≤ m then 10 else if 1 * yr ≤ m then 5 else 2

/-- Source: Lei 15/2001 [anexo] art. 21 n.º 1 (vigor 1900-01-01) "logo que sobre a sua prática sejam
decorridos cinco anos"; n.º 2 "não prejudica os prazos de prescrição estabelecidos no Código Penal
quando o limite máximo da pena de prisão for igual ou superior a cinco anos". -/
def rgit21 (m : Nat) : Nat := if 5 * yr ≤ m then cp118 m else 5

theorem rgit21_eq_cp118_iff (m : Nat) : rgit21 m = cp118 m ↔ 1 * yr ≤ m := by
  unfold rgit21 cp118; simp only [yr]; split <;> (try split) <;> (try split) <;> (try split) <;> omega

theorem rgit21_mono (m m' : Nat) (h : m ≤ m') : rgit21 m ≤ rgit21 m' := by
  unfold rgit21 cp118; simp only [yr]; grind

theorem all_crimes_ge_1y : crimeMax.all (fun c => decide (1 * yr ≤ c.2)) = true := by decide

theorem all_crimes_rgit21_eq_cp118 : crimeMax.all (fun c => rgit21 c.2 == cp118 c.2) = true := by decide

/-- Prescription along the fraud ladder (reading A, no circumstances): 5 years for 15 000 €–50 000 €,
10 years above (CP 118 b), since the 104 maxima are 5 and 8 years). -/
theorem fraude_presc_step (v : Nat) (h : 1500000 ≤ v) :
    rgit21 (fraudeMaxA v 0 false) = if 5000000 < v then 10 else 5 := by
  unfold fraudeMaxA rgit21 cp118; simp only [t103, t104n3, t104b, yr]; grind

/-- Source: Lei 15/2001 [anexo] art. 33 n.º 1 (vigor 1900-01-01) "logo que sobre a prática do facto
sejam decorridos cinco anos" (contra-ordenação). -/
def presc33 : Nat := 5

/-- Prescription (years) of the procedure for an unpaid amount, natural person, after 90 days. -/
def presc105 (x : Nat) : Nat :=
  match cls105 x 91 true with
  | .coima => presc33
  | .crime => rgit21 (3 * yr)
  | .crimeQual => rgit21 (5 * yr)
  | .none => 0

theorem presc_no_cliff_at_crime_threshold (x : Nat) (h0 : 0 < x) (h : x ≤ t105n5) :
    presc105 x = 5 := by
  unfold presc105 cls105; simp only [t105, t105n5] at *
  split <;> rename_i heq <;> (split at heq <;> (try split at heq) <;> (try split at heq) <;>
    simp_all [presc33, rgit21, cp118, yr]) <;> omega

theorem presc105_step (x : Nat) (h : t105n5 < x) : presc105 x = 10 := by
  unfold presc105 cls105; simp only [t105, t105n5] at *
  have : x ≠ 0 := by omega
  have : 750000 < x := by omega
  simp [*, rgit21, cp118, yr]

/-- Art. 21 n.º 3 (vigor 1900-01-01): "O prazo de prescrição do procedimento criminal é reduzido ao
prazo de caducidade do direito à liquidação … quando a infracção depender daquela liquidação";
LGT art. 45 n.º 1 (Lei 15/2001 [anexo], vigor 1900-01-01) "no prazo de quatro anos". Read as also
reducing the CP periods kept by n.º 2 (`k` = caducidade period, years). -/
def rgit21n3 (k m : Nat) : Nat := min k (rgit21 m)

/-- Narrow reading: n.º 3 only reduces the n.º 1 period (the CP periods of n.º 2 are "não
prejudicados"). -/
def rgit21n3' (k m : Nat) : Nat := if 5 * yr ≤ m then cp118 m else min k 5

theorem presc21n3_readings_differ_iff (k m : Nat) (hk : k < 5) :
    rgit21n3 k m ≠ rgit21n3' k m ↔ 5 * yr ≤ m := by
  unfold rgit21n3 rgit21n3' rgit21 cp118; simp only [yr] at *; grind

/-- Under the wide reading a liquidation-dependent fraud prescribes in `k` years whatever the
amount; under the narrow one the 50 000 € line is a jump from `k` to 10 years. -/
theorem presc21n3_fraude (k v : Nat) (hk : k < 5) (h : 1500000 ≤ v) :
    rgit21n3 k (fraudeMaxA v 0 false) = k ∧
    rgit21n3' k (fraudeMaxA v 0 false) = (if 5000000 < v then 10 else k) := by
  unfold rgit21n3 rgit21n3' rgit21 fraudeMaxA cp118; simp only [t103, t104n3, t104b, yr]; grind

/-! ## Art. 14: suspension of the prison sentence -/

/-- Source: Lei 15/2001 [anexo] art. 14 n.º 1 (vigor 1900-01-01) "em prazo a fixar até ao limite de
cinco anos subsequentes à condenação"; n.º 2 b) "Prorrogar o período de suspensão até metade do
prazo inicialmente fixado, mas sem exceder o prazo máximo de suspensão admissível" (CP art. 50 n.º 5,
vigor 2017-11-21: "entre um e cinco anos"). Days. -/
def susp14Total (t : Nat) : Nat := min (t + t / 2) (5 * yr)

theorem susp14_total_le (t : Nat) : susp14Total t ≤ 5 * yr := by
  simp only [susp14Total]; omega

theorem susp14_prorrog_idle_iff (t : Nat) (h2 : 2 ≤ t) (h : t ≤ 5 * yr) :
    susp14Total t = t ↔ t = 5 * yr := by
  simp only [susp14Total, yr] at *; omega

theorem susp14_cap_binds_iff (t : Nat) : susp14Total t < t + t / 2 ↔ 1200 < t := by
  simp only [susp14Total, yr]; omega

end Law.Fiscal.RGIT
