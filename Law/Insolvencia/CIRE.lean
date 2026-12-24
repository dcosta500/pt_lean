import Law.Common
import Law.Processo.Administrativo
import Law.Prazos.Auxiliares

/-!
# CIRE — Código da Insolvência e da Recuperação de Empresas (DL 53/2004, anexo)

Sections 1 and 9 are in `Law.Insolvencia.Apresentacao` and section 6 in `Law.Insolvencia.Votos`,
with the same namespace. This header covers the three files.

## What is formalized (all text from `data/dre.sqlite3`, act `DL 53/2004`, ctx `anexo`, the single
consolidated version of each article; vigor dates in each docstring)

* Insolvency test and filing duty: art. 3 n.ºs 1–4 (cash-flow test, balance test for entities without
  unlimited personal liability, fair-value rebuttal, imminent insolvency on self-filing); art. 18
  n.ºs 1–3 (30 days; exemptions; irrebuttable knowledge presumption 3 months after a generalized
  default); art. 20 n.º 1 g) (creditor standing, "nos últimos seis meses").
* Resolution in benefit of the estate: art. 120 n.ºs 1, 3, 4 (2-year window, bad-faith presumption
  for specially related persons), art. 121 n.º 1 a)–i) (unconditional resolution, 60 days / 6 months /
  1 year / 2 years, post-start branch of f)), art. 123 n.º 1 (6 months, capped 2 years after the
  declaration), art. 125 (3 months), art. 49 n.º 1 a), d) (2-year relation windows), art. 186 n.º 1
  (3-year culpability window). Month windows follow CC art. 279.º c) (re-stated locally).
* PER: art. 17-A n.º 2, 17-C n.ºs 1 and 9 (10 % initiation threshold and its "reduction"), 17-D
  n.ºs 2–4, 7, 17-E n.ºs 1–2 (4 + 1 months stay), 17-F n.º 2–3 and n.º 5 a)–c) (category voting and
  the two majorities), 17-G n.º 8, 17-H n.ºs 2–3 (new money: estate claim up to 25 %, privilege
  above), 17-I n.ºs 1 and 4 (extrajudicial agreement). PEAP: 222-C n.º 1, 222-E n.º 1, 222-F n.º 3,
  222-G n.º 8, 222-H n.º 2, 222-I n.º 1.
* Insolvency plan: art. 212 n.ºs 1–3 (quorum ⅓, majorities, loss of voting rights and its n.º 3
  safety valve), art. 73 n.ºs 1, 3, 7 (votes per euro or fraction; collateral cap), art. 218 n.ºs 1–3.
* Ranking and payment: art. 47 n.º 4, 48 a)–g), 51/172 n.º 1 (estate debts first), 172 n.º 2 (10 %
  imputation cap on encumbered proceeds), 174 n.º 1 (secured shortfall → common), 175 n.º 1, 176,
  177 n.º 1 (absolute priority; pro rata within a class), 178 n.º 1 c) (10 000 €), 232 n.º 7 (5 000 €).
* Qualification: art. 186 n.ºs 1–3, 5, art. 188 n.ºs 1, 3, art. 189 n.º 2 a)–e) (inhibition 2–10
  years), art. 191 n.º 1 a), c) (limited incident), art. 36 n.º 1 n) and n.º 4 (assembly day 45–60).
* Discharge (exoneração): art. 235, 236 n.º 1, 237, 238 n.º 1, 239 n.ºs 2–3, 241 n.º 1, 242-A n.º 1,
  243 n.º 1, 244 n.º 1, 245 n.º 2, 246 n.ºs 1–2.

Units: money in cents / votes in euros; dates as `Law.Date` (windows compared by `Date.key`); day
periods as day numbers (`Date.toDays`). IAS/RMMG are parameters.

## FINDINGS (all proved below)
* `cat_standalone_not_monotone` vs `cat_refined_monotone`: PER category voting (17-F n.º 5 a)) read
  with i)–iv) as autonomous alternatives is **not monotone**: with categories {secured ✗, common ✓,
  common ✓, subordinated ✗} the plan passes by the tie-break iv); if the subordinated category *also*
  votes in favour (3–1) it fails (ii) needs a favourable secured category; iii) is excluded because a
  secured category exists; iv) needs a tie). Reading iv) as the tie-break of iii) only, approval is
  monotone for every list of categories — the coherent reading. `cat_i_redundant`: sub-alínea i)
  (unanimity of categories) only matters when every category is subordinated.
* `perB_no_vote_helps`, `perB_no_vote_helps_general`: in PER b) / PEAP a) the ⅓ quorum counts votes
  *cast*, so a creditor voting **against** can turn a rejected plan into an approved one (29 yes out of
  90 fails; 29 yes + 1 no passes). `perC_no_vote_never_helps`: alínea c) has no such paradox.
  `ap212_presence_paradox`: under 212 the quorum counts presence, so attending and abstaining can do it.
* `r212_ofCast_idle`, `r212_amongNS_independent`, `ofCast_imp_amongNS`, `ofNSTotal_imp_amongNS`,
  `ofCast_ofNSTotal_incomparable`: of three readings of the non-subordinated clause of 212 n.º 1 / 17-F
  n.º 5 b) ii), the "favourable non-subordinated votes > ½ of all votes cast" reading makes the first
  majority of 212 idle (redundancy), so it is incoherent; "½ of non-subordinated votes cast" is the
  weakest; "½ of all non-subordinated votes" is incomparable with the redundant reading.
  NB: the current 212 n.º 1 (vigor 2022-04-11) requires > 50 % of votes cast, not ⅔.
* `perB_imp_212`: every PER-b) approval would also approve an insolvency plan (⅔ ≥ ½, quorum on votes
  cast ≥ presence). `perC_imp_quorum`, `perB_perC_independent`: c) implies b)'s quorum but neither
  alínea implies the other. `switch_preserves`: switching a no to a yes never hurts (all rules).
* `ext17I_n1_imp_n4`, `ext17I_strict`: 17-I n.º 1 demands the majorities of 17-F b) **and** c) to file
  an extrajudicial agreement, n.º 4 homologates on b) **or** c): on an unchanged list the homologation
  test is idle; the PER extrajudicial route is strictly harder to enter than PEAP's (222-I n.º 1, "n.º 3"
  = a) or b)).
* `n9_literal_idle`, `n9_relaxes`, `n9_can_tighten`, `n9_tighten_iff`: 17-C n.º 9 ("credores que,
  satisfazendo o disposto no n.º 1, detenham … 5 % dos créditos relacionados") read literally only
  lets creditors who already reach the 10 % join the company in asking for its reduction (that route is
  idle; the company-alone route is unaffected and not modelled); read purposively, the 5 % is
  measured on all related credits (subordinated included) instead of non-subordinated ones, and is a
  *tightening* exactly when related credits exceed twice the non-subordinated ones (for a minimal 10 %
  holding consisting only of non-subordinated credits).
* `interest_before_principal_iff`: post-declaration interest (48 b)/f)) never ranks before its own
  principal **except** for shareholder loans: interest on suprimentos (48 f)) is paid before the
  suprimentos themselves (48 g)). `insider_principal_before_interest`: insiders' principal (48 a))
  precedes outsiders' post-declaration interest (48 b)).
* `lowest_grade_loses`, `n3_guarantee`, `n3_gap`: under 212 n.º 2 b) the lowest subordinated grade
  loses its vote whenever the debtor gets nothing, whatever the plan does to it; the n.º 3 safety valve
  (switching off a)) guarantees some voter only if a non-subordinated credit exists — with only
  subordinated credits and nothing for the debtor no one votes and no plan can be approved.
* `votes_split`, `votes_split_list`, `votes_split_list_ge`: "um voto por cada euro ou fracção" (73 n.º 1)
  rewards splitting a claim: n parts gain up to n − 1 votes, never lose any.
* `w121_within_120`, `w121f_beyond_120`, `related_extends_121`: every month-counted 121 window lies
  inside the 2-year window of 120 n.º 1, but 121 f) also reaches payments made *after* the start of the
  process (outside any 120 window); with a specially related counterparty a 121-type act outside its own
  121 window is still resolvable via 120 n.ºs 3–4. `w120_within_186`, `gap_186_120`: acts 2–3 years old
  can make the insolvency culpable but cannot be resolved.
* `deadline_never_later`, `deadline_capped`, `g_duration_gap_examples`: the 18 n.º 3 presumption only
  advances the filing deadline, capping it at 3 months + 30 days after the default; under the
  "duration" reading of 20 n.º 1 g) creditors acquire standing (6 months) only after the debtor's duty
  has already expired (shown on three concrete dates only, not ∀ dates).
* `per_stay_short`: if PER negotiations are extended (2 + 1 months), the 4-month stay of 17-E n.º 1
  always lapses before the 10-day vote ends (≥ 137 vs ≤ 123 days, for every calendar), so the 17-E
  n.º 2 extension is indispensable (`per_stay_short_any_list`: also with a 0-day provisional list);
  assumes the plan is deposited on the last day of the extended negotiations and immediate Citius
  publications. `per_stay_may_suffice`: not so without extension.
* `pay_sum`, `pay_priority`, `pay_mono`, `prorata_sum_le`, `share_le_claim`, `share_mono_claim`,
  `share_mono_avail`: the 172–177 waterfall conserves the estate, observes absolute priority (a class
  is paid only if all earlier classes are full) and is monotone; pro-rata shares never exceed the
  available amount or the claim, and preserve order. `trustee_creditors_last`: same for 241 n.º 1.
* `secured_protected`, `cap_idle_when_surplus`: under 172 n.º 2, absent indispensability, the secured
  creditor keeps ≥ min(claim, 90 % of proceeds); the cap never binds when proceeds cover claim + share.
* `rateio_vs_insufficiency`: the 5 000 € insufficiency presumption (232 n.º 7) and the 10 000 €
  mandatory partial distribution (178 n.º 1 c)) can never both apply.
* `revocation_wider_than_cessation`: 238 c) and d) (previous discharge, late filing) found during the
  cession cannot stop it (243 n.º 1 b) lists only b), e), f)) but can revoke the discharge once granted
  (246 n.º 1: "b) e seguintes"). `rev_calendar_ge`, `rev_readings_gap`: "até ao termo do ano
  subsequente" (246 n.º 2) read as calendar year is never shorter than the anniversary reading and can
  be almost a year longer.
* `adm236_mono`, `dispensed_cutoff_latest`, `ten_days_overridden`: filing the discharge request later
  never improves its status; the dispensed-assembly cut-off (day 60) is the latest possible and 15 days
  later than the generic 36 n.º 4 rule; a debtor cited < 10 days before the cut-off loses part of the
  "10 dias posteriores à citação".
* `cession_bounds`: the cession period ends between 3 and 6 years after closure (∀ dates, extension ≤
  3 years); `inhib_bounds`, `limited_deadline_shorter`, `limited_keeps_credits`: inhibition between the
  2- and 10-year anniversaries; the limited incident's 45-day deadline is 15–30 days shorter; in the
  limited incident the affected keep their own credits (no 189 n.º 2 d)) but must still indemnify. The
  deadline comparison is for a held report assembly: if it is dispensed, 188 n.º 1 counts the 15 days from
  the filing of the 155 report, a date the Code does not fix.
* `guarantee_beats_48`, `voluntary_guarantee_yields_to_48`: only a surviving privilege or *legal*
  mortgage lifts an art. 48 credit out of subordination (47 n.º 4 b)); an insider's voluntary mortgage
  does not (and is extinguished, 97 n.º 1 e)).
* `ceded_props`, `ceded_zero_below_cap`: the disposable-income cession is monotone, 1-Lipschitz and
  nil below 3 × RMMG when the exemption is fixed at that ceiling (239 n.º 3 b) i) is a maximum, not a
  default amount).

## Left out
* Business-day counting and judicial holidays (CPC art. 138) — business-day periods are parameters.
  Only the action of art. 125 passes the judicial holidays (`impugnEnd`).
* Qualitative conditions (prejudice, bad faith, dolo/culpa grave, causation, "interesses comuns",
  viability) — Boolean inputs.
* The complete procedure of claims verification (128–140), liquidation (149–171), administration by
  the debtor (223–229), payment plans (249–263), international rules (271–296), criminal provisions.
* Exact order among privileges (Civil Code 733–753, labour privileges) — the "privilegiado" class is
  treated as one pro-rata class except for the 17-H/222-H ranking remark.
* The 60-day window of 121 e) is not shown nested in the 6-month windows universally (mixing day
  counts and months needs a `toDays`-monotonicity lemma that is too expensive for `omega`).
-/

namespace Law.Insolvencia.CIRE
open Law Date

/-! ## 0. Calendar (local restatement of CC art. 279.º c)) -/

theorem dim_le (y m : Nat) : daysInMonth y m ≤ 31 := by
  unfold daysInMonth; split <;> (try split) <;> omega

theorem dim_ge (y m : Nat) : 28 ≤ daysInMonth y m := by
  unfold daysInMonth; split <;> (try split) <;> omega

/-- Months since year 0. -/
def monthIndex (t : Date) : Nat := t.y * 12 + (t.m - 1)

/-- The date in month number `n` with day `d`, clamped to the last day of that month.
Source: DL 47344/1966 [anexo] art. 279 c) (vigor 1900-01-01) "se no último mês não existir dia
correspondente, o prazo finda no último dia desse mês". -/
def ofMonthIndex (n d : Nat) : Date :=
  ⟨n / 12, n % 12 + 1, min d (daysInMonth (n / 12) (n % 12 + 1))⟩

/-- End of a period of `k` months counted forward from `t`.
Source: DL 47344/1966 [anexo] art. 279 c) (vigor 1900-01-01) "O prazo fixado em semanas, meses ou
anos, a contar de certa data, termina às 24 horas do dia que corresponda, dentro da última semana, mês
ou ano, a essa data". -/
def addMonths (t : Date) (k : Nat) : Date := ofMonthIndex (monthIndex t + k) t.d

/-- Start of a look-back window of `k` months ending at `t` (same correspondence rule, backwards).
Source: DL 47344/1966 [anexo] art. 279 c) (vigor 1900-01-01). -/
def subMonths (t : Date) (k : Nat) : Date := ofMonthIndex (monthIndex t - k) t.d

/-- Well-formed for ordering: month 1–12, day ≤ 31. -/
def WF (t : Date) : Prop := 1 ≤ t.m ∧ t.m ≤ 12 ∧ t.d ≤ 31

theorem ofMonthIndex_lt {n1 n2 : Nat} (d1 d2 : Nat) (h : n1 < n2) :
    (ofMonthIndex n1 d1).key < (ofMonthIndex n2 d2).key := by
  simp only [ofMonthIndex, key]
  have a1 := dim_le (n1 / 12) (n1 % 12 + 1)
  have a3 : min d1 (daysInMonth (n1 / 12) (n1 % 12 + 1)) ≤ 31 := by omega
  generalize min d1 _ = x at a3
  generalize min d2 _ = z
  omega

theorem ofMonthIndex_le {n1 n2 : Nat} {d1 d2 : Nat} (h : n1 ≤ n2) (hd : d1 ≤ d2) :
    (ofMonthIndex n1 d1).key ≤ (ofMonthIndex n2 d2).key := by
  rcases Nat.lt_or_ge n1 n2 with h' | h'
  · exact Nat.le_of_lt (ofMonthIndex_lt d1 d2 h')
  · have e : n1 = n2 := by omega
    subst e
    simp only [ofMonthIndex, key]
    have : min d1 (daysInMonth (n1 / 12) (n1 % 12 + 1)) ≤
        min d2 (daysInMonth (n1 / 12) (n1 % 12 + 1)) := by omega
    omega

theorem key_ofMonthIndex_monthIndex (t : Date) (h : WF t) :
    (ofMonthIndex (monthIndex t) t.d).key ≤ t.key := by
  unfold WF at h
  simp only [ofMonthIndex, monthIndex, key]
  have e1 : (t.y * 12 + (t.m - 1)) / 12 = t.y := by omega
  have e2 : (t.y * 12 + (t.m - 1)) % 12 + 1 = t.m := by omega
  rw [e1, e2]; omega

/-- The forward period end is monotone in the length. -/
theorem addMonths_le_len (t : Date) {a b : Nat} (h : a ≤ b) :
    (addMonths t a).key ≤ (addMonths t b).key :=
  ofMonthIndex_le (by omega) (Nat.le_refl _)

/-- Look-back windows: a longer look-back starts no later. -/
theorem subMonths_anti (t : Date) {j k : Nat} (h : j ≤ k) :
    (subMonths t k).key ≤ (subMonths t j).key :=
  ofMonthIndex_le (by omega) (Nat.le_refl _)

/-- Counting a period in two steps never ends later than counting it at once. -/
theorem addMonths_chain_le (t : Date) (a b : Nat) :
    (addMonths (addMonths t a) b).key ≤ (addMonths t (a + b)).key := by
  have hm : monthIndex (addMonths t a) = monthIndex t + a := by
    simp only [addMonths, ofMonthIndex, monthIndex]; omega
  have hd : (addMonths t a).d ≤ t.d := by simp only [addMonths, ofMonthIndex]; omega
  show (ofMonthIndex (monthIndex (addMonths t a) + b) (addMonths t a).d).key ≤
    (ofMonthIndex (monthIndex t + (a + b)) t.d).key
  rw [hm]
  exact ofMonthIndex_le (by omega) hd

/-- A clamped date is its own month-index representation. -/
theorem ofMonthIndex_self (x : Date) (hm : 1 ≤ x.m ∧ x.m ≤ 12) (hd : x.d ≤ daysInMonth x.y x.m) :
    ofMonthIndex (monthIndex x) x.d = x := by
  obtain ⟨y, m, d⟩ := x
  simp only [ofMonthIndex, monthIndex] at *
  have e1 : (y * 12 + (m - 1)) / 12 = y := by omega
  have e2 : (y * 12 + (m - 1)) % 12 + 1 = m := by omega
  rw [e1, e2]
  have : min d (daysInMonth y m) = d := by omega
  rw [this]

/-- For a real date, any forward period ends no earlier than its start. -/
theorem key_le_addMonths (x : Date) (hm : 1 ≤ x.m ∧ x.m ≤ 12) (hd : x.d ≤ daysInMonth x.y x.m)
    (e : Nat) : x.key ≤ (addMonths x e).key := by
  have := ofMonthIndex_le (n1 := monthIndex x) (n2 := monthIndex x + e) (d1 := x.d) (d2 := x.d)
    (by omega) (Nat.le_refl _)
  rw [ofMonthIndex_self x hm hd] at this
  exact this

/-- `addMonths` always yields a month in range and a day not beyond the month's end. -/
theorem addMonths_valid (t : Date) (k : Nat) :
    (1 ≤ (addMonths t k).m ∧ (addMonths t k).m ≤ 12) ∧
      (addMonths t k).d ≤ daysInMonth (addMonths t k).y (addMonths t k).m := by
  simp only [addMonths, ofMonthIndex]
  omega

/-- Membership of act date `a` in the look-back window "dentro dos `k` meses anteriores" to `s`
(the act strictly precedes `s`). -/
def inWin (s : Date) (k : Nat) (a : Date) : Prop :=
  (subMonths s k).key ≤ a.key ∧ a.key < s.key

instance (s : Date) (k : Nat) (a : Date) : Decidable (inWin s k a) := by
  unfold inWin; infer_instance

/-- A day-counted look-back window ("dentro dos `n` dias anteriores"). -/
def inWinDays (s : Date) (n : Nat) (a : Date) : Prop :=
  s.toDays - n ≤ a.toDays ∧ a.toDays < s.toDays

instance (s : Date) (n : Nat) (a : Date) : Decidable (inWinDays s n a) := by
  unfold inWinDays; infer_instance

/-- Windows nest: every act inside a `j`-month window is inside every longer window. -/
theorem inWin_mono {s a : Date} {j k : Nat} (h : j ≤ k) (hw : inWin s j a) : inWin s k a :=
  ⟨Nat.le_trans (subMonths_anti s h) hw.1, hw.2⟩

/-! ## 2. Resolution in benefit of the estate and look-back windows (arts. 120, 121, 186, 48, 49) -/

/-- The general window: two years (24 months) before the start of the insolvency process.
Source: DL 53/2004 [anexo] art. 120 n.º 1 (vigor 2017-07-01) "Podem ser resolvidos em benefício da
massa insolvente os atos prejudiciais à massa praticados dentro dos dois anos anteriores à data do
início do processo de insolvência." -/
def win120 : Nat := 24

/-- The alíneas of art. 121 n.º 1. -/
inductive Al121 | a | b | c | d | e | f | g | h | i
  deriving DecidableEq, Repr

def Al121.all : List Al121 := [.a, .b, .c, .d, .e, .f, .g, .h, .i]

theorem Al121.mem_all (x : Al121) : x ∈ Al121.all := by cases x <;> decide

/-- Month-counted look-back window of each alínea of art. 121 n.º 1 (`none` = day-counted, alínea e)).
Source: DL 53/2004 [anexo] art. 121 n.º 1 (vigor 2004-09-15): a) "Partilha celebrada menos de um ano
antes"; b) "Actos celebrados pelo devedor a título gratuito dentro dos dois anos anteriores"; c)
"Constituição pelo devedor de garantias reais relativas a obrigações preexistentes … nos seis meses
anteriores"; d) "Fiança, subfiança, aval e mandatos de crédito … no período referido na alínea
anterior"; e) "… garantias reais em simultâneo com a criação das obrigações garantidas, dentro dos 60
dias anteriores"; f) "Pagamento … cujo vencimento fosse posterior …, ocorridos nos seis meses
anteriores …, ou depois desta mas anteriormente ao vencimento"; g) "Pagamento … dentro dos seis meses
anteriores … em termos não usuais"; h) "Actos a título oneroso … dentro do ano anterior"; i)
"Reembolso de suprimentos, quando tenha lugar dentro do mesmo período referido na alínea anterior." -/
def win121 : Al121 → Option Nat
  | .a => some 12 | .b => some 24 | .c => some 6 | .d => some 6 | .e => none
  | .f => some 6 | .g => some 6 | .h => some 12 | .i => some 12

/-- Day-counted window of 121 n.º 1 e).
Source: DL 53/2004 [anexo] art. 121 n.º 1 e) (vigor 2004-09-15) "dentro dos 60 dias anteriores à data
do início do processo de insolvência". -/
def win121eDays : Nat := 60

/-- Unconditional resolvability (timing part) of an act of type `x` dated `a`, process start `s`,
`maturity` = maturity of the extinguished obligation (relevant for f)). -/
def timing121 (x : Al121) (s a maturity : Date) : Prop :=
  match x with
  | .e => inWinDays s win121eDays a
  | .f => (inWin s 6 a ∧ s.key < maturity.key) ∨ (s.key ≤ a.key ∧ a.key < maturity.key)
  | x => ∃ k, win121 x = some k ∧ inWin s k a

/-- Every month-counted 121 window fits inside the 2-year window of 120 n.º 1. -/
theorem win121_le_120 : ∀ x ∈ Al121.all, ∀ k, win121 x = some k → k ≤ win120 := by decide

/-- Hence every month-counted 121 act (all alíneas except e) and the post-start branch of f)) is also
within the 120 n.º 1 window. -/
theorem w121_within_120 (x : Al121) (s a : Date) (k : Nat) (hk : win121 x = some k)
    (hw : inWin s k a) : inWin s win120 a :=
  inWin_mono (win121_le_120 x (Al121.mem_all x) k hk) hw

/-- 121 n.º 1 f) reaches acts *after* the start of the process, which 120 n.º 1 never reaches: the
unconditional regime is not a sub-case of the general one. -/
theorem w121f_beyond_120 (s a maturity : Date) (h1 : s.key ≤ a.key) (h2 : a.key < maturity.key) :
    timing121 .f s a maturity ∧ ¬ inWin s win120 a := by
  refine ⟨Or.inr ⟨h1, h2⟩, ?_⟩
  intro hw; have := hw.2; omega

/-- Look-back for culpable insolvency: three years.
Source: DL 53/2004 [anexo] art. 186 n.º 1 (vigor 2022-04-11) "A insolvência é culposa quando a situação
tiver sido criada ou agravada em consequência da actuação, dolosa ou com culpa grave, do devedor, ou
dos seus administradores, de direito ou de facto, nos três anos anteriores ao início do processo de
insolvência." -/
def win186 : Nat := 36

/-- Acts that can be resolved under 120 n.º 1 are always within the culpability window. -/
theorem w120_within_186 (s a : Date) (h : inWin s win120 a) : inWin s win186 a :=
  inWin_mono (by decide) h

/-- … but not conversely: an act 2½ years before the start can ground culpable insolvency while
being outside the resolution window (the estate cannot recover it). -/
theorem gap_186_120 : inWin ⟨2026, 6, 15⟩ win186 ⟨2024, 1, 10⟩ ∧
    ¬ inWin ⟨2026, 6, 15⟩ win120 ⟨2024, 1, 10⟩ := by decide

/-- Bad-faith presumption of 120 n.º 4: within two years before the start and with participation of
a specially related person (even if the relation did not exist at the time).
Source: DL 53/2004 [anexo] art. 120 n.º 4 (vigor 2017-07-01) "a resolução pressupõe a má fé do
terceiro, a qual se presume quanto a actos cuja prática ou omissão tenha ocorrido dentro dos dois anos
anteriores ao início do processo de insolvência e em que tenha participado ou de que tenha aproveitado
pessoa especialmente relacionada com o insolvente, ainda que a relação especial não existisse a essa
data." -/
def badFaithPresumed (s a : Date) (relatedParticipated : Bool) : Prop :=
  inWin s 24 a ∧ relatedParticipated = true

/-- Conditional resolution (120 n.ºs 1, 2, 4): prejudicial act, in the 2-year window, third party in
bad faith (proved or presumed). Acts of the 121 types are prejudicial *iuris et de iure* even outside
121's own windows (120 n.º 3).
Source: DL 53/2004 [anexo] art. 120 n.ºs 1–5 (vigor 2017-07-01). -/
def resolvable120 (s a : Date) (prejudicial is121Type badFaithProved related : Bool) : Prop :=
  inWin s win120 a ∧ (prejudicial = true ∨ is121Type = true) ∧
    (badFaithProved = true ∨ badFaithPresumed s a related)

/-- Full resolvability: 121 (no further requirement, 121 n.º 1) or 120.
Source: DL 53/2004 [anexo] art. 121 n.º 1 (vigor 2004-09-15) "São resolúveis em benefício da massa
insolvente os actos seguidamente indicados, sem dependência de quaisquer outros requisitos". -/
def resolvable (x : Option Al121) (s a maturity : Date)
    (prejudicial badFaithProved related : Bool) : Prop :=
  (∃ y, x = some y ∧ timing121 y s a maturity) ∨
    resolvable120 s a prejudicial x.isSome badFaithProved related

/-- A 121-type act inside the 2-year window with a specially related counterpart is resolvable under
120 even when it falls outside its own (shorter) 121 window — e.g. a guarantee for a pre-existing
debt (121 c), 6 months) granted 18 months before the start to a related person. -/
theorem related_extends_121 :
    resolvable (some .c) ⟨2026, 6, 15⟩ ⟨2024, 12, 15⟩ ⟨2027, 1, 1⟩ false false true ∧
    ¬ timing121 .c ⟨2026, 6, 15⟩ ⟨2024, 12, 15⟩ ⟨2027, 1, 1⟩ := by
  refine ⟨Or.inr ?_, ?_⟩
  · refine ⟨by decide, Or.inr rfl, Or.inr ⟨by decide, rfl⟩⟩
  · intro ⟨k, hk, hw⟩
    simp only [win121] at hk
    cases hk
    revert hw; decide

/-- Deadline for the administrator to resolve: six months after knowledge, but never after two years
from the declaration.
Source: DL 53/2004 [anexo] art. 123 n.º 1 (vigor 1900-01-01) "A resolução pode ser efectuada pelo
administrador da insolvência por carta registada com aviso de recepção nos seis meses seguintes ao
conhecimento do acto, mas nunca depois de decorridos dois anos sobre a data da declaração de
insolvência." -/
def resolutionDeadlineKey (knowledge declaration : Date) : Nat :=
  min (addMonths knowledge 6).key (addMonths declaration 24).key

/-- The two-year cap of 123 n.º 1 binds exactly when the act becomes known late. -/
theorem resolution_cap_binds (knowledge declaration : Date)
    (h : (addMonths declaration 24).key ≤ (addMonths knowledge 6).key) :
    resolutionDeadlineKey knowledge declaration = (addMonths declaration 24).key := by
  unfold resolutionDeadlineKey; omega

/-- The 123 deadline is monotone in the knowledge date (∀ dates). -/
theorem resolution_deadline_mono (k1 k2 declaration : Date) (hk : monthIndex k1 ≤ monthIndex k2)
    (hd : k1.d ≤ k2.d) :
    resolutionDeadlineKey k1 declaration ≤ resolutionDeadlineKey k2 declaration := by
  unfold resolutionDeadlineKey
  have : (addMonths k1 6).key ≤ (addMonths k2 6).key :=
    ofMonthIndex_le (by omega) hd
  omega

/-! ## 3. PER: initiation threshold (art. 17.º-C n.ºs 1 and 9) -/

/-- Initiation: the declaring creditors (not specially related) hold at least 10 % of the
non-subordinated credits.
Source: DL 53/2004 [anexo] art. 17-C n.º 1 (vigor 2022-04-11) "… credores que, não estando
especialmente relacionados com a empresa, sejam titulares, pelo menos, de 10 % de créditos não
subordinados, relacionados ao abrigo da alínea b) do n.º 3 …" -/
def perInit (declNS nsTotal : Nat) : Prop := 10 * nsTotal ≤ 100 * declNS

/-- Purposive reading of 17-C n.º 9: the "reduced" threshold is 5 % of *all* related credits.
Source: DL 53/2004 [anexo] art. 17-C n.º 9 (vigor 2022-04-11) "A requerimento da empresa e de credores
que, satisfazendo o disposto no n.º 1, detenham, pelo menos, créditos no valor de 5 % dos créditos
relacionados, ou mediante requerimento fundamentado da empresa, o juiz pode reduzir o limite de 10 %
a que se refere o n.º 1 …" -/
def n9Purposive (declAll related : Nat) : Prop := 5 * related ≤ 100 * declAll

/-- Literal reading of 17-C n.º 9: the requesting creditors must *satisfy n.º 1* (hence already hold
10 % of non-subordinated credits) and hold 5 % of related credits. -/
def n9Literal (declNS declAll nsTotal related : Nat) : Prop :=
  perInit declNS nsTotal ∧ n9Purposive declAll related

instance (a b : Nat) : Decidable (perInit a b) := by unfold perInit; infer_instance
instance (a b : Nat) : Decidable (n9Purposive a b) := by unfold n9Purposive; infer_instance

/-- Under the literal reading the *joint* request (company + creditors) can only be made by creditors
that already reach the 10 % threshold, so the reduction it asks for is never needed. (The other route
of n.º 9, "requerimento fundamentado da empresa" alone, is not affected and is not modelled.) -/
theorem n9_literal_idle (declNS declAll nsTotal related : Nat)
    (h : n9Literal declNS declAll nsTotal related) : perInit declNS nsTotal := h.1

/-- Under the purposive reading the 5 % is measured on a different base (all related credits,
subordinated included). It is a genuine relaxation whenever subordinated credits do not exceed the
non-subordinated ones (related ≤ 2 × non-subordinated) … -/
theorem n9_relaxes (declNS declAll nsTotal related : Nat) (hd : declNS ≤ declAll)
    (hr : related ≤ 2 * nsTotal) (h : perInit declNS nsTotal) : n9Purposive declAll related := by
  unfold perInit at h; unfold n9Purposive; omega

/-- … but otherwise the "reduced" threshold can be *stricter*: with 1 000 of non-subordinated and
9 000 of subordinated credits, declarants holding 100 (10 %) meet n.º 1 but not the 5 % (450). -/
theorem n9_can_tighten : perInit 100 1000 ∧ ¬ n9Purposive 100 10000 := by decide

/-- Exactly: there are declarants meeting 10 % of n.º 1 and failing 5 % of n.º 9 iff the related credits
exceed twice the non-subordinated ones (taking the minimal 10 % holding, `nsTotal` = 10 × holding,
and declarants holding no subordinated credits, i.e. the same amount `n` on both bases). -/
theorem n9_tighten_iff (n related : Nat) :
    (perInit n (10 * n) ∧ ¬ n9Purposive n related) ↔ 2 * (10 * n) < related := by
  unfold perInit n9Purposive; omega

/-! ## 4. Approval majorities: insolvency plan (212), PER (17-F n.º 5 b)–c)), PEAP (222-F n.º 3),
extrajudicial agreements (17-I, 222-I) -/

/-- A vote tally (in votes, i.e. euros per art. 73). Abstentions are simply not counted. -/
structure Tally where
  total : Nat     -- créditos com direito de voto (relacionados / reconhecidos)
  nsTotal : Nat   -- dos quais não subordinados
  present : Nat   -- presentes ou representados (212 n.º 1)
  yesNS : Nat
  noNS : Nat
  yesS : Nat
  noS : Nat
  deriving DecidableEq, Repr

namespace Tally
def yes (t : Tally) : Nat := t.yesNS + t.yesS
def no (t : Tally) : Nat := t.noNS + t.noS
def cast (t : Tally) : Nat := t.yes + t.no
/-- Consistency of a tally. -/
def WF (t : Tally) : Prop :=
  t.cast ≤ t.present ∧ t.present ≤ t.total ∧ t.yesNS + t.noNS ≤ t.nsTotal ∧ t.nsTotal ≤ t.total ∧
    t.yesS + t.noS ≤ t.total - t.nsTotal
/-- One more "no" vote of `x` (non-subordinated), e.g. an abstainer voting against. -/
def addNoNS (t : Tally) (x : Nat) : Tally := { t with noNS := t.noNS + x }
/-- A non-subordinated "no" voter of weight `x` switches to "yes". -/
def switchNS (t : Tally) (x : Nat) : Tally := { t with noNS := t.noNS - x, yesNS := t.yesNS + x }
end Tally

/-- The three readings of the non-subordinated clause.
* `amongNS`: more than half of the non-subordinated votes *cast*;
* `ofCast`: the favourable non-subordinated votes exceed half of *all* votes cast;
* `ofNSTotal`: more than half of *all* non-subordinated votes with voting rights. -/
inductive NSReading | amongNS | ofCast | ofNSTotal
  deriving DecidableEq, Repr

def nsClause : NSReading → Tally → Prop
  | .amongNS, t => 2 * t.yesNS > t.yesNS + t.noNS
  | .ofCast, t => 2 * t.yesNS > t.cast
  | .ofNSTotal, t => 2 * t.yesNS > t.nsTotal

instance (r : NSReading) (t : Tally) : Decidable (nsClause r t) := by
  cases r <;> unfold nsClause <;> infer_instance

/-- Insolvency plan approval.
Source: DL 53/2004 [anexo] art. 212 n.º 1 (vigor 2022-04-11) "A proposta de plano de insolvência
considera-se aprovada se, estando presentes ou representados na reunião credores cujos créditos
constituam, pelo menos, um terço do total dos créditos com direito de voto, recolher mais de 50 % da
totalidade dos votos emitidos e, nestes, estejam compreendidos mais de metade dos votos
correspondentes a créditos não subordinados com direito de voto, não se considerando como tal as
abstenções." -/
def ap212 (r : NSReading) (t : Tally) : Prop :=
  t.total ≤ 3 * t.present ∧ 2 * t.yes > t.cast ∧ nsClause r t

/-- PER, alínea b).
Source: DL 53/2004 [anexo] art. 17-F n.º 5 b) (vigor 2022-04-11) "sendo votado por credores cujos
créditos representem, pelo menos, um terço do total dos créditos relacionados com direito de voto …,
não se considerando as abstenções, recolha cumulativamente: i) O voto favorável de mais de dois terços
da totalidade dos votos emitidos; ii) O voto favorável de mais de 50 % dos votos emitidos
correspondentes a créditos não subordinados relacionados com direito de voto …" -/
def perB (r : NSReading) (t : Tally) : Prop :=
  t.total ≤ 3 * t.cast ∧ 3 * t.yes > 2 * t.cast ∧ nsClause r t

/-- PER, alínea c).
Source: DL 53/2004 [anexo] art. 17-F n.º 5 c) (vigor 2022-04-11) "Recolha cumulativamente, não se
considerando as abstenções: i) O voto favorável de credores cujos créditos representem mais de 50 %
da totalidade dos créditos relacionados com direito de voto …; ii) O voto favorável de mais de 50 %
dos votos emitidos correspondentes a créditos não subordinados relacionados com direito de voto …" -/
def perC (r : NSReading) (t : Tally) : Prop :=
  2 * t.yes > t.total ∧ nsClause r t

/-- PEAP: identical majorities.
Source: DL 53/2004 [anexo] art. 222-F n.º 3 a)–b) (vigor 2022-04-11) (same wording as 17-F n.º 5 b)–c),
with the list of 222-D n.ºs 3–4). -/
def peapApproved (r : NSReading) (t : Tally) : Prop := perB r t ∨ perC r t

instance (r : NSReading) (t : Tally) : Decidable (ap212 r t) := by unfold ap212; infer_instance
instance (r : NSReading) (t : Tally) : Decidable (perB r t) := by unfold perB; infer_instance
instance (r : NSReading) (t : Tally) : Decidable (perC r t) := by unfold perC; infer_instance

/-- Reading `ofCast` makes the first majority of art. 212 (more than 50 % of votes cast) idle: it is
implied by the non-subordinated clause. -/
theorem r212_ofCast_idle (t : Tally) (h : nsClause .ofCast t) : 2 * t.yes > t.cast := by
  simp only [nsClause, Tally.cast, Tally.yes, Tally.no] at h ⊢; omega

/-- Under `amongNS` both 212 majorities bite: each can hold without the other. -/
theorem r212_amongNS_independent :
    (nsClause .amongNS ⟨200, 100, 200, 10, 0, 0, 100⟩ ∧ ¬ 2 * Tally.yes ⟨200, 100, 200, 10, 0, 0, 100⟩ >
        Tally.cast ⟨200, 100, 200, 10, 0, 0, 100⟩) ∧
    (2 * Tally.yes ⟨200, 100, 200, 10, 20, 100, 0⟩ > Tally.cast ⟨200, 100, 200, 10, 20, 100, 0⟩ ∧
        ¬ nsClause .amongNS ⟨200, 100, 200, 10, 20, 100, 0⟩) := by decide

/-- The readings are ordered: `ofCast` ⇒ `amongNS` and `ofNSTotal` ⇒ `amongNS` (for consistent tallies);
`amongNS` is the weakest. -/
theorem ofCast_imp_amongNS (t : Tally) (h : nsClause .ofCast t) : nsClause .amongNS t := by
  simp only [nsClause, Tally.cast, Tally.yes, Tally.no] at h ⊢; omega

theorem ofNSTotal_imp_amongNS (t : Tally) (hw : t.WF) (h : nsClause .ofNSTotal t) :
    nsClause .amongNS t := by
  simp only [nsClause, Tally.WF] at h hw ⊢; omega

/-- `ofCast` and `ofNSTotal` are incomparable. -/
theorem ofCast_ofNSTotal_incomparable :
    (nsClause .ofCast ⟨100, 100, 30, 20, 0, 0, 0⟩ ∧ ¬ nsClause .ofNSTotal ⟨100, 100, 30, 20, 0, 0, 0⟩) ∧
    (nsClause .ofNSTotal ⟨200, 100, 200, 60, 0, 0, 100⟩ ∧
      ¬ nsClause .ofCast ⟨200, 100, 200, 60, 0, 0, 100⟩) := by decide

/-- PER b) ⇒ plan approval under 212 (the PER majority is stricter: ⅔ vs ½, quorum on votes cast
instead of presence), for every reading and every consistent tally. -/
theorem perB_imp_212 (r : NSReading) (t : Tally) (hw : t.WF) (h : perB r t) : ap212 r t := by
  obtain ⟨h1, h2, h3⟩ := h
  simp only [Tally.WF] at hw
  exact ⟨by omega, by omega, h3⟩

/-- PER c) i) already implies the one-third quorum of b) (indeed, more than half of the credits voted). -/
theorem perC_imp_quorum (r : NSReading) (t : Tally) (h : perC r t) : t.total < 2 * t.cast := by
  simp only [perC, Tally.cast] at h ⊢; omega

/-- Neither PER alínea implies the other. -/
theorem perB_perC_independent :
    (perB .amongNS ⟨300, 300, 100, 80, 20, 0, 0⟩ ∧ ¬ perC .amongNS ⟨300, 300, 100, 80, 20, 0, 0⟩) ∧
    (perC .amongNS ⟨300, 200, 300, 160, 0, 0, 140⟩ ∧ ¬ perB .amongNS ⟨300, 200, 300, 160, 0, 0, 140⟩) := by
  decide

/-- **Negative-vote paradox of PER b)** (also PEAP a)): because the quorum counts votes cast, an
abstaining creditor who votes *against* can turn a rejected plan into an approved one. -/
theorem perB_no_vote_helps :
    ¬ perB .amongNS ⟨90, 90, 90, 29, 0, 0, 0⟩ ∧ perB .amongNS (Tally.addNoNS ⟨90, 90, 90, 29, 0, 0, 0⟩ 1) := by
  decide

/-- General form: whenever the quorum fails only by `x`, the ⅔ majority survives adding `x` "no"
votes, and the non-subordinated clause survives too, the extra opposition approves the plan. -/
theorem perB_no_vote_helps_general (t : Tally) (x : Nat) (hq : t.total ≤ 3 * (t.cast + x))
    (hm : 3 * t.yes > 2 * (t.cast + x)) (hn : 2 * t.yesNS > t.yesNS + t.noNS + x) :
    perB .amongNS (t.addNoNS x) := by
  simp only [perB, nsClause, Tally.addNoNS, Tally.cast, Tally.yes, Tally.no] at *
  omega

/-- PER c) has no such paradox: extra "no" votes never turn rejection into approval (∀ readings). -/
theorem perC_no_vote_never_helps (r : NSReading) (t : Tally) (x : Nat)
    (h : perC r (t.addNoNS x)) : perC r t := by
  cases r <;> simp only [perC, nsClause, Tally.addNoNS, Tally.cast, Tally.yes, Tally.no] at * <;> omega

/-- The 212 quorum counts *presence*: an absent creditor who attends and abstains can turn rejection
into approval. -/
theorem ap212_presence_paradox :
    ¬ ap212 .amongNS ⟨90, 90, 29, 29, 0, 0, 0⟩ ∧ ap212 .amongNS ⟨90, 90, 30, 29, 0, 0, 0⟩ := by decide

/-- Switching a non-subordinated "no" vote to "yes" never destroys approval (all rules, all readings). -/
theorem switch_preserves (r : NSReading) (t : Tally) (x : Nat) (hx : x ≤ t.noNS) :
    (ap212 r t → ap212 r (t.switchNS x)) ∧ (perB r t → perB r (t.switchNS x)) ∧
      (perC r t → perC r (t.switchNS x)) := by
  cases r <;>
    simp only [ap212, perB, perC, nsClause, Tally.switchNS, Tally.cast, Tally.yes, Tally.no] <;>
    refine ⟨?_, ?_, ?_⟩ <;> intro h <;> omega

/-- Extrajudicial agreement, PER: signatories reaching "as maiorias … previstas nas alíneas b) e c)".
Source: DL 53/2004 [anexo] art. 17-I n.º 1 (vigor 2022-04-11) "… acordo extrajudicial de recuperação,
assinado pela empresa e por credores que representem pelo menos as maiorias de votos previstas nas
alíneas b) e c) do n.º 5 do artigo 17.º-F …" -/
def ext17I_n1 (r : NSReading) (t : Tally) : Prop := perB r t ∧ perC r t

/-- … homologated "se respeitar as maiorias previstas nas alíneas b) ou c)".
Source: DL 53/2004 [anexo] art. 17-I n.º 4 (vigor 2022-04-11) "… devendo homologá-lo se respeitar as
maiorias previstas nas alíneas b) ou c) do n.º 5 do artigo 17.º-F …" -/
def ext17I_n4 (r : NSReading) (t : Tally) : Prop := perB r t ∨ perC r t

/-- PEAP extrajudicial agreement: "as maiorias de votos previstas no n.º 3 do artigo 222.º-F"
(alternative a) ou b)).
Source: DL 53/2004 [anexo] art. 222-I n.º 1 (vigor 2022-04-11). -/
def ext222I (r : NSReading) (t : Tally) : Prop := peapApproved r t

/-- With an unchanged list, the n.º 4 homologation test of 17-I is implied by the n.º 1 admission
test (it can only bite if the definitive list differs from the one the agreement was signed on). -/
theorem ext17I_n1_imp_n4 (r : NSReading) (t : Tally) (h : ext17I_n1 r t) : ext17I_n4 r t :=
  Or.inl h.1

/-- … and the two tests differ: the conjunctive n.º 1 is strictly stricter. The PER extrajudicial
route is therefore strictly harder to enter than the PEAP one (222-I n.º 1, disjunctive) on the same
tally. -/
theorem ext17I_strict :
    ext17I_n4 .amongNS ⟨300, 300, 100, 80, 20, 0, 0⟩ ∧ ¬ ext17I_n1 .amongNS ⟨300, 300, 100, 80, 20, 0, 0⟩ ∧
    ext222I .amongNS ⟨300, 300, 100, 80, 20, 0, 0⟩ := by
  unfold ext17I_n4 ext17I_n1 ext222I peapApproved; decide

/-! ## 5. PER voting by categories (art. 17-F n.º 5 a)) -/

/-- Nature of a category (17-C n.º 3 d)). -/
inductive Kind | garantido | privilegiado | comum | subordinado
  deriving DecidableEq, Repr

/-- A category votes favourably with more than two thirds of the votes cast in it.
Source: DL 53/2004 [anexo] art. 17-F n.º 5 a) (vigor 2022-04-11) "seja votado favoravelmente em cada
uma das categorias por mais de dois terços da totalidade dos votos emitidos, não se considerando como
tal as abstenções". -/
def catFavourable (yes no : Nat) : Bool := decide (3 * yes > 2 * (yes + no))

/-- A formed category: its nature and whether it voted favourably. -/
abbrev Cat := Kind × Bool

def nFav (cs : List Cat) : Nat := (cs.filter (·.2)).length
def favOf (k : Kind) (cs : List Cat) : Bool := cs.any (fun c => c.2 && c.1 == k)
def favNonSub (cs : List Cat) : Bool := cs.any (fun c => c.2 && c.1 != .subordinado)
def hasKind (k : Kind) (cs : List Cat) : Bool := cs.any (fun c => c.1 == k)

/-- 17-F n.º 5 a) i)–iv), each sub-alínea read as an autonomous alternative.
Source: DL 53/2004 [anexo] art. 17-F n.º 5 a) i)–iv) (vigor 2022-04-11) "i) O voto favorável de todas
as categorias formadas; ii) O voto favorável da maioria das categorias formadas, desde que pelo menos
uma dessas categorias seja uma categoria de credores garantidos; iii) Caso não existam categorias de
credores garantidos, o voto favorável de uma maioria das categorias formadas, desde que pelo menos
uma das categorias seja de credores não subordinados; iv) Em caso de empate, o voto favorável de pelo
menos uma categoria de credores não subordinados". -/
def catApprovedStandalone (cs : List Cat) : Bool :=
  (cs ≠ [] && nFav cs == cs.length) ||
  (2 * nFav cs > cs.length && favOf .garantido cs) ||
  (!hasKind .garantido cs && 2 * nFav cs > cs.length && favNonSub cs) ||
  (2 * nFav cs == cs.length && favNonSub cs)

/-- Alternative reading: the tie-break iv) completes iii) (only when there is no secured category). -/
def catApprovedRefined (cs : List Cat) : Bool :=
  (cs ≠ [] && nFav cs == cs.length) ||
  (2 * nFav cs > cs.length && favOf .garantido cs) ||
  (!hasKind .garantido cs && 2 * nFav cs ≥ cs.length && favNonSub cs)

/-- Example categories: secured S, commons C1, C2, subordinated D. -/
def catsTie : List Cat := [(.garantido, false), (.comum, true), (.comum, true), (.subordinado, false)]
def catsMore : List Cat := [(.garantido, false), (.comum, true), (.comum, true), (.subordinado, true)]

/-- **Non-monotonicity under the standalone reading**: the subordinated category switching to a
favourable vote turns an approved plan (tie 2–2 with non-subordinated support, iv)) into a rejected one
(3–1 majority without a secured category, so ii) fails and iii) is excluded by the existence of a secured
category). -/
theorem cat_standalone_not_monotone :
    catApprovedStandalone catsTie = true ∧ catApprovedStandalone catsMore = false := by decide

/-- Pointwise "at least as favourable" on the same categories. -/
inductive Upgrade : List Cat → List Cat → Prop
  | nil : Upgrade [] []
  | cons {x y : Cat} {a b : List Cat} : x.1 = y.1 ∧ (x.2 = true → y.2 = true) → Upgrade a b →
      Upgrade (x :: a) (y :: b)

theorem upgrade_length {a b : List Cat} (h : Upgrade a b) : a.length = b.length := by
  induction h with
  | nil => rfl
  | cons _ _ ih => simp [ih]

theorem upgrade_nFav {a b : List Cat} (h : Upgrade a b) : nFav a ≤ nFav b := by
  induction h with
  | nil => exact Nat.le_refl _
  | @cons x y _ _ hxy _ ih =>
    obtain ⟨_, h2⟩ := hxy
    unfold nFav at ih ⊢
    cases hx : x.2 <;> cases hy : y.2 <;> simp_all <;> omega

theorem upgrade_any {a b : List Cat} (h : Upgrade a b) (p : Kind → Bool)
    (ha : a.any (fun c => c.2 && p c.1) = true) : b.any (fun c => c.2 && p c.1) = true := by
  induction h with
  | nil => simp at ha
  | @cons x y _ _ hxy _ ih =>
    obtain ⟨h1, h2⟩ := hxy
    simp only [List.any_cons, Bool.or_eq_true, Bool.and_eq_true] at ha ⊢
    rcases ha with ⟨hx2, hp⟩ | ht
    · exact Or.inl ⟨h2 hx2, h1 ▸ hp⟩
    · exact Or.inr (ih ht)

theorem upgrade_hasKind {a b : List Cat} (h : Upgrade a b) (k : Kind) :
    hasKind k a = hasKind k b := by
  induction h with
  | nil => rfl
  | cons hxy _ ih =>
    obtain ⟨h1, _⟩ := hxy
    simp only [hasKind, List.any_cons] at ih ⊢
    rw [h1, ih]

/-- Under the refined reading, approval *is* monotone: more favourable category votes never turn
approval into rejection (∀ category lists). -/
theorem cat_refined_monotone (a b : List Cat) (h : Upgrade a b)
    (ha : catApprovedRefined a = true) : catApprovedRefined b = true := by
  have hl := upgrade_length h
  have hn := upgrade_nFav h
  have hk := upgrade_hasKind h .garantido
  have hg := upgrade_any h (fun k => k == .garantido)
  have hs := upgrade_any h (fun k => k != .subordinado)
  have hnb : nFav b ≤ b.length := by unfold nFav; exact List.length_filter_le _ _
  unfold catApprovedRefined favOf favNonSub at *
  simp only [Bool.or_eq_true, Bool.and_eq_true, beq_iff_eq, decide_eq_true_eq, ne_eq,
    Bool.not_eq_true', decide_not] at ha ⊢
  rcases ha with (⟨h1, h2⟩ | ⟨h1, h2⟩) | ⟨⟨h1, h2⟩, h3⟩
  · left; left
    refine ⟨?_, by omega⟩
    have ha0 : a ≠ [] := by simpa using h1
    have hb0 : b ≠ [] := by
      intro e; subst e; simp at hl; exact ha0 hl
    simpa using hb0
  · left; right; exact ⟨by omega, hg h2⟩
  · right; exact ⟨⟨by rw [← hk]; exact h1, by omega⟩, hs h3⟩

/-- Sub-alínea i) is redundant except when every formed category is subordinated: unanimity of the
categories already satisfies ii) (if a secured category exists) or iii) (otherwise), as soon as one
category is not subordinated. -/
theorem cat_i_redundant (cs : List Cat) (hne : cs ≠ []) (hall : nFav cs = cs.length)
    (hns : cs.any (fun c => c.1 != .subordinado) = true) :
    (2 * nFav cs > cs.length ∧ favOf .garantido cs = true) ∨
      (hasKind .garantido cs = false ∧ 2 * nFav cs > cs.length ∧ favNonSub cs = true) := by
  have hlen : 0 < cs.length := List.length_pos_iff.mpr hne
  have hall' : ∀ c ∈ cs, c.2 = true :=
    List.length_filter_eq_length_iff.mp (by unfold nFav at hall; exact hall)
  have h2 : 2 * nFav cs > cs.length := by omega
  cases hk : hasKind .garantido cs
  · right
    refine ⟨rfl, h2, ?_⟩
    unfold favNonSub
    obtain ⟨c, hc, hcs⟩ := List.any_eq_true.mp hns
    exact List.any_eq_true.mpr ⟨c, hc, by simp [hall' c hc, hcs]⟩
  · left
    refine ⟨h2, ?_⟩
    unfold hasKind at hk; unfold favOf
    obtain ⟨c, hc, hcs⟩ := List.any_eq_true.mp hk
    exact List.any_eq_true.mpr ⟨c, hc, by simp [hall' c hc, hcs]⟩

/-! ## 7. Ranking of credits and payment (arts. 47, 48, 51, 172–177) -/

/-- Alíneas of art. 48 (order of payment among subordinated credits, art. 177 n.º 1). -/
inductive Sub48 | a | b | c | d | e | f | g
  deriving DecidableEq, Repr

def Sub48.ord : Sub48 → Nat
  | .a => 0 | .b => 1 | .c => 2 | .d => 3 | .e => 4 | .f => 5 | .g => 6

/-- Ranks: debts of the estate (51, paid first: 172 n.º 1), secured (174), privileged (175), common
(176), subordinated by alínea of 48 (177).
Source: DL 53/2004 [anexo] art. 47 n.º 4 (vigor 1900-01-01); art. 48 (vigor 2022-04-11) "Consideram-se
subordinados, sendo graduados depois dos restantes créditos sobre a insolvência …"; art. 172 n.º 1
(vigor 2012-05-20) "Antes de proceder ao pagamento dos créditos sobre a insolvência, o administrador
da insolvência deduz da massa insolvente os bens ou direitos necessários à satisfação das dívidas
desta …"; art. 177 n.º 1 (vigor 1900-01-01) "O pagamento dos créditos subordinados só tem lugar depois
de integralmente pagos os créditos comuns, e é efectuado pela ordem segundo a qual esses créditos são
indicados no artigo 48.º …" -/
inductive Rank | massa | garantido | privilegiado | comum | sub (x : Sub48)
  deriving DecidableEq, Repr

def Rank.ord : Rank → Nat
  | .massa => 0 | .garantido => 1 | .privilegiado => 2 | .comum => 3 | .sub x => 4 + x.ord

/-- `x` is paid before `y`. -/
def Rank.before (x y : Rank) : Prop := x.ord < y.ord

instance (x y : Rank) : Decidable (x.before y) := by unfold Rank.before; infer_instance

theorem Rank.ord_inj (x y : Rank) (h : x.ord = y.ord) : x = y := by
  rcases x with _ | _ | _ | _ | x <;> rcases y with _ | _ | _ | _ | y <;>
    (try cases x) <;> (try cases y) <;> simp_all [Rank.ord, Sub48.ord]

/-- The ranking is a strict total order. -/
theorem before_irrefl (x : Rank) : ¬ x.before x := Nat.lt_irrefl _
theorem before_trans {x y z : Rank} (h1 : x.before y) (h2 : y.before z) : x.before z :=
  Nat.lt_trans h1 h2
theorem before_total (x y : Rank) : x.before y ∨ x = y ∨ y.before x := by
  unfold Rank.before
  rcases Nat.lt_trichotomy x.ord y.ord with h | h | h
  · exact Or.inl h
  · exact Or.inr (Or.inl (Rank.ord_inj x y h))
  · exact Or.inr (Or.inr h)

/-- Classification of a credit on the insolvency. `survivingPriv` = the credit benefits from a
privilege (general or special) or a *legal* mortgage that is not extinguished by the declaration
(art. 97 n.º 1 a)–c)); only this saves a credit listed in art. 48 from subordination (47 n.º 4 b)).
Any other real guarantee (voluntary mortgage, pledge, …) of a subordinated credit is extinguished by the
declaration (97 n.º 1 e)), so such a credit is ranked as subordinated.
Source: DL 53/2004 [anexo] art. 47 n.º 4 a)–c) (vigor 1900-01-01) "«Garantidos» e «privilegiados» os
créditos que beneficiem, respectivamente, de garantias reais, incluindo os privilégios creditórios
especiais, e de privilégios creditórios gerais …; b) «Subordinados» os créditos enumerados no artigo
seguinte, excepto quando beneficiem de privilégios creditórios, gerais ou especiais, ou de hipotecas
legais, que não se extingam por efeito da declaração de insolvência; c) «Comuns» os demais créditos.";
art. 97 n.º 1 e) (vigor 1900-01-01) "As garantias reais sobre bens integrantes da massa insolvente
acessórias dos créditos havidos como subordinados." -/
def classify (realGuar genPriv survivingPriv : Bool) (listed48 : Option Sub48) : Rank :=
  match listed48 with
  | some x =>
    if survivingPriv then (if realGuar then .garantido else if genPriv then .privilegiado else .sub x)
    else .sub x
  | none => if realGuar then .garantido else if genPriv then .privilegiado else .comum

/-- Rank of post-declaration interest on a credit of rank `r` (48 b) for non-subordinated, 48 f) for
subordinated; secured/privileged interest stays with the guarantee "até ao valor dos bens").
Source: DL 53/2004 [anexo] art. 48 b) and f) (vigor 2022-04-11) "b) Os juros de créditos não
subordinados constituídos após a declaração da insolvência, com excepção dos abrangidos por garantia
real e por privilégios creditórios gerais, até ao valor dos bens respectivos; … f) Os juros de
créditos subordinados constituídos após a declaração da insolvência". -/
def interestRank : Rank → Rank
  | .massa => .massa
  | .garantido => .garantido
  | .privilegiado => .privilegiado
  | .comum => .sub .b
  | .sub _ => .sub .f

def Rank.all : List Rank :=
  [.massa, .garantido, .privilegiado, .comum, .sub .a, .sub .b, .sub .c, .sub .d, .sub .e, .sub .f, .sub .g]

theorem Rank.mem_all (x : Rank) : x ∈ Rank.all := by
  rcases x with _ | _ | _ | _ | x <;> (try cases x) <;> decide

/-- **Interest outranks principal exactly once**: post-declaration interest is never paid before its
own principal, *except* for shareholder loans (suprimentos, 48 g)), whose interest (48 f)) is paid
before the loan itself. -/
theorem interest_before_principal_iff (r : Rank) :
    (interestRank r).before r ↔ r = .sub .g := by
  have : ∀ x ∈ Rank.all, ((interestRank x).before x ↔ x = .sub .g) := by decide
  exact this r (Rank.mem_all r)

/-- Insiders' principal (48 a)) is paid before outsiders' post-declaration interest (48 b)), and
conventionally subordinated and gratuitous credits (48 c), d)) are paid after that interest. -/
theorem insider_principal_before_interest :
    (Rank.sub .a).before (interestRank .comum) ∧ (interestRank .comum).before (.sub .c) ∧
      (interestRank .comum).before (.sub .d) := by decide

/-- A surviving privilege or legal mortgage prevails over a listing in art. 48 (47 n.º 4 b)): such a
credit is ranked before the common credits. -/
theorem guarantee_beats_48 (rg gp : Bool) (l : Option Sub48) (h : rg = true ∨ gp = true) :
    (classify rg gp true l).before .comum := by
  unfold classify
  cases l with
  | none =>
    rcases h with h | h
    · simp only [h, if_true]; decide
    · by_cases h' : rg = true
      · simp only [h', if_true]; decide
      · simp only [h', h, if_true, Bool.false_eq_true, if_false]; decide
  | some x =>
    rcases h with h | h
    · simp only [h, if_true]; decide
    · by_cases h' : rg = true
      · simp only [h', if_true]; decide
      · simp only [h', h, if_true, Bool.false_eq_true, if_false]; decide

/-- … but a *voluntary* real guarantee does not: an insider's credit (48 a)) secured by a voluntary
mortgage stays subordinated (the guarantee is extinguished by 97 n.º 1 e)). -/
theorem voluntary_guarantee_yields_to_48 : classify true false false (some .a) = .sub .a := rfl

/-- Payment by successive classes, each fully paid before the next (absolute priority). -/
def pay : Nat → List Nat → List Nat
  | _, [] => []
  | a, c :: cs => min a c :: pay (a - min a c) cs

theorem pay_length (a : Nat) (cs : List Nat) : (pay a cs).length = cs.length := by
  induction cs generalizing a with
  | nil => rfl
  | cons c cs ih => simp [pay, ih]

/-- Conservation: the classes receive exactly `min(estate, total claims)`. -/
theorem pay_sum (a : Nat) (cs : List Nat) : (pay a cs).sum = min a cs.sum := by
  induction cs generalizing a with
  | nil => simp [pay]
  | cons c cs ih => simp only [pay, List.sum_cons, ih]; omega

theorem pay_getD_le (a : Nat) (cs : List Nat) (j : Nat) : (pay a cs).getD j 0 ≤ a := by
  induction cs generalizing a j with
  | nil => simp [pay]
  | cons c cs ih =>
    cases j with
    | zero => simp [pay]; omega
    | succ j => simp only [pay, List.getD_cons_succ]; have := ih (a - min a c) j; omega

theorem pay_getD_le_claim (a : Nat) (cs : List Nat) (j : Nat) : (pay a cs).getD j 0 ≤ cs.getD j 0 := by
  induction cs generalizing a j with
  | nil => simp [pay]
  | cons c cs ih =>
    cases j with
    | zero => simp [pay]; omega
    | succ j => simp only [pay, List.getD_cons_succ]; exact ih _ j

/-- Absolute priority (177 n.º 1 and the order of 172–177): if a class receives anything, every
earlier class has been paid in full. -/
theorem pay_priority (cs : List Nat) (a i j : Nat) (hij : i < j) (hj : 0 < (pay a cs).getD j 0) :
    (pay a cs).getD i 0 = cs.getD i 0 := by
  induction cs generalizing a i j with
  | nil => simp [pay] at hj
  | cons c cs ih =>
    cases j with
    | zero => omega
    | succ j =>
      cases i with
      | zero =>
        simp only [pay, List.getD_cons_succ, List.getD_cons_zero] at hj ⊢
        have := pay_getD_le (a - min a c) cs j
        omega
      | succ i =>
        simp only [pay, List.getD_cons_succ] at hj ⊢
        exact ih _ i j (by omega) hj

/-- A larger estate never pays any class less. -/
theorem pay_mono (cs : List Nat) (a b j : Nat) (h : a ≤ b) : (pay a cs).getD j 0 ≤ (pay b cs).getD j 0 := by
  induction cs generalizing a b j with
  | nil => simp [pay]
  | cons c cs ih =>
    cases j with
    | zero => simp [pay]; omega
    | succ j => simp only [pay, List.getD_cons_succ]; exact ih _ _ j (by omega)

/-- Pro-rata payment within a class when the available amount is insufficient.
Source: DL 53/2004 [anexo] art. 176 (vigor 1900-01-01) "O pagamento aos credores comuns tem lugar na
proporção dos seus créditos, se a massa for insuficiente para a respectiva satisfação integral."; art.
175 n.º 1 (vigor 1900-01-01) "… na proporção dos seus montantes, quanto aos que sejam igualmente
privilegiados"; art. 177 n.º 1 (vigor 1900-01-01) "… na proporção dos respectivos montantes, quanto aos
que constem da mesma alínea". -/
def prorata (a : Nat) (cs : List Nat) : List Nat :=
  if cs.sum ≤ a then cs else cs.map (fun c => c * a / cs.sum)

theorem sum_map_div_mul_le (cs : List Nat) (a T : Nat) :
    (cs.map (fun c => c * a / T)).sum * T ≤ cs.sum * a := by
  induction cs with
  | nil => simp
  | cons c cs ih =>
    simp only [List.map_cons, List.sum_cons, Nat.add_mul]
    have := Nat.div_mul_le_self (c * a) T
    omega

/-- Pro-rata shares never exceed the available amount. -/
theorem prorata_sum_le (a : Nat) (cs : List Nat) : (prorata a cs).sum ≤ a := by
  unfold prorata
  split
  · assumption
  · rename_i h
    have hT : 0 < cs.sum := by omega
    have h1 := sum_map_div_mul_le cs a cs.sum
    have h2 : (cs.map (fun c => c * a / cs.sum)).sum * cs.sum ≤ a * cs.sum := by
      rw [Nat.mul_comm a]; exact h1
    exact Nat.le_of_mul_le_mul_right h2 hT

/-- No creditor receives more than its credit. -/
theorem share_le_claim (c a T : Nat) (h : a ≤ T) : c * a / T ≤ c := by
  rcases Nat.eq_zero_or_pos T with hT | hT
  · subst hT; simp
  · exact Nat.div_le_of_le_mul (by rw [Nat.mul_comm T c]; exact Nat.mul_le_mul_left c h)

/-- Larger credits never receive less (order preservation within a class). -/
theorem share_mono_claim (c1 c2 a T : Nat) (h : c1 ≤ c2) : c1 * a / T ≤ c2 * a / T :=
  Nat.div_le_div_right (Nat.mul_le_mul_right a h)

/-- More money to distribute never lowers anyone's share. -/
theorem share_mono_avail (c a1 a2 T : Nat) (h : a1 ≤ a2) : c * a1 / T ≤ c * a2 / T :=
  Nat.div_le_div_right (Nat.mul_le_mul_left c h)

/-- Secured creditor: paid from its collateral (net proceeds `p`), the shortfall joins the common
credits if the debtor is personally liable.
Source: DL 53/2004 [anexo] art. 174 n.º 1 (vigor 2004-09-15) "liquidados os bens onerados com garantia
real, e abatidas as correspondentes despesas, é imediatamente feito o pagamento aos credores
garantidos, com respeito pela prioridade que lhes caiba; quanto àqueles que não fiquem integralmente
pagos e perante os quais o devedor responda com a generalidade do seu património, são os saldos
respectivos incluídos entre os créditos comuns …" -/
def securedPaid (claim p : Nat) : Nat := min claim p
def securedShortfallCommon (claim p : Nat) (personal : Bool) : Nat := if personal then claim - p else 0

/-- Conservation of the secured claim (with personal liability): paid + common shortfall = claim. -/
theorem secured_split (claim p : Nat) :
    securedPaid claim p + securedShortfallCommon claim p true = claim := by
  unfold securedPaid securedShortfallCommon; simp only [if_true]; omega

/-- Charge of the estate's debts on the proceeds `p` of an encumbered asset: proportional share `s`,
capped at 10 % of `p` unless indispensable (`need`) or harmless to the secured creditor (surplus
`p − securedClaim`).
Source: DL 53/2004 [anexo] art. 172 n.º 2 (vigor 2012-05-20) "… porém, a imputação não excederá 10% do
produto de bens objecto de garantias reais, salvo na medida do indispensável à satisfação integral das
dívidas da massa insolvente ou do que não prejudique a satisfação integral dos créditos garantidos." -/
def charge172 (p s need securedClaim : Nat) : Nat :=
  min s (max (p / 10) (max need (p - securedClaim)))

/-- Without an indispensability claim, the secured creditor keeps at least the smaller of its claim
and 90 % of the proceeds (∀ amounts). -/
theorem secured_protected (p s securedClaim : Nat) :
    min securedClaim (p - p / 10) ≤ p - charge172 p s 0 securedClaim := by
  unfold charge172; omega

/-- If the proceeds cover the secured claim plus the proportional share, the 10 % cap never binds. -/
theorem cap_idle_when_surplus (p s need securedClaim : Nat) (h : securedClaim + s ≤ p) :
    charge172 p s need securedClaim = s := by
  unfold charge172; omega

/-- New-money financing in a PER: claim on the estate up to 25 % of the non-subordinated liabilities,
the excess with a general movable privilege.
Source: DL 53/2004 [anexo] art. 17-H n.º 2 (vigor 2022-04-11) "… gozam de um crédito sobre a massa
insolvente, até um valor correspondente a 25 % do passivo não subordinado da empresa à data da
declaração de insolvência …"; n.º 3 "Os créditos disponibilizados … acima do valor nele referido, gozam
de um privilégio creditório mobiliário geral, graduado antes do privilégio creditório mobiliário geral
concedido aos trabalhadores." -/
def perFinancingMassa (f nsLiab : Nat) : Nat := min f (nsLiab * 25 / 100)
def perFinancingPriv (f nsLiab : Nat) : Nat := f - perFinancingMassa f nsLiab

theorem per_financing_split (f nsLiab : Nat) :
    perFinancingMassa f nsLiab + perFinancingPriv f nsLiab = f := by
  unfold perFinancingPriv perFinancingMassa; omega

/-- PEAP financing gets only the privilege (no estate claim), so it never ranks better than PER
financing of the same amount: the PER privileged remainder never exceeds the whole PEAP amount (which is
all privileged), and the estate claim ranks before any privilege.
Source: DL 53/2004 [anexo] art. 222-H n.º 2 (vigor 2017-07-01) "Os credores que, no decurso do
processo, financiem a atividade do devedor … gozam de privilégio creditório mobiliário geral, graduado
antes do privilégio creditório mobiliário geral concedido aos trabalhadores." -/
theorem peap_financing_weaker (f nsLiab : Nat) :
    perFinancingPriv f nsLiab ≤ f ∧ perFinancingMassa f nsLiab + perFinancingPriv f nsLiab = f ∧
      Rank.massa.before .privilegiado :=
  ⟨by unfold perFinancingPriv; omega, per_financing_split f nsLiab, by decide⟩

/-- Mandatory partial distribution threshold: 10 000 € deposited.
Source: DL 53/2004 [anexo] art. 178 n.º 1 c) (vigor 2022-04-11) "As quantias depositadas à ordem da
massa insolvente sejam iguais ou superiores a 10 000 (euro) e a respetiva titularidade não seja
controvertida". -/
def partialRateioC (depositedCents : Nat) : Prop := 1000000 ≤ depositedCents

/-- Presumed insufficiency of the estate: assets below 5 000 €.
Source: DL 53/2004 [anexo] art. 232 n.º 7 (vigor 2012-05-20) "Presume-se a insuficiência da massa quando
o património seja inferior a (euro) 5000." -/
def presumedInsufficient (assetsCents : Nat) : Prop := assetsCents < 500000

/-- The two thresholds never collide: deposits are part of the assets, so an estate presumed
insufficient never triggers a mandatory partial distribution. -/
theorem rateio_vs_insufficiency (dep assets : Nat) (h : dep ≤ assets)
    (hi : presumedInsufficient assets) : ¬ partialRateioC dep := by
  unfold presumedInsufficient at hi; unfold partialRateioC; omega

/-! ## 8. PER / PEAP timeline and stay (arts. 17-D, 17-E, 17-F, 17-G, 222-D, 222-E) -/

/-- Phases of the PER after the appointment order, in calendar days, with `bd` = calendar length of a
period of 5 business days (≥ 5), `m2` = length of the 2-month negotiation period, `m1` = length of
the 1-month extension (0 if not extended).
Source: DL 53/2004 [anexo] art. 17-D n.º 2 (vigor 2022-04-11) "Os credores dispõem de 20 dias …
para reclamar créditos"; n.º 3 "… no prazo de cinco dias, uma lista provisória de créditos"; n.º 4
"… podendo ser impugnada, no prazo de cinco dias úteis"; n.º 7 "Findo o prazo para impugnações, os
declarantes dispõem do prazo de dois meses para concluir as negociações encetadas, o qual pode ser
prorrogado, por uma só vez e por um mês"; art. 17-F n.º 2 (vigor 2022-04-11) "No prazo de cinco dias
subsequente à publicação, qualquer credor pode alegar … dispondo a empresa de cinco dias após o termo
do primeiro prazo para, querendo, alterar o plano"; n.º 3 "… correndo desde a publicação referida o
prazo de votação de 10 dias". -/
def perVoteEnd (bd m2 m1 : Nat) : Nat := 20 + 5 + bd + m2 + m1 + 5 + 5 + 10

/-- Stay of enforcement: at most four months, extendable once by one month.
Source: DL 53/2004 [anexo] art. 17-E n.º 1 (vigor 2022-04-11) "… durante um período máximo de quatro
meses …"; n.º 2 "… o juiz pode, de imediato, prorrogar o prazo de vigência da suspensão prevista no
número anterior, por um mês …" -/
def perStayEnd (m4 ext : Nat) : Nat := m4 + ext

/-- **When negotiations are extended, the base 4-month stay always lapses before the vote ends**:
for every calendar (any 2 consecutive months ≥ 59 days, any month ≥ 28, any 4 months ≤ 123) and
any business-day count, so the 17-E n.º 2 extension — which must be requested "no prazo de
negociações" — is indispensable. -/
theorem per_stay_short (bd m2 m1 m4 : Nat) (hbd : 5 ≤ bd) (h2 : 59 ≤ m2) (h1 : 28 ≤ m1)
    (h4 : m4 ≤ 123) : perStayEnd m4 0 < perVoteEnd bd m2 m1 := by
  unfold perStayEnd perVoteEnd; omega

/-- Robustness: the conclusion of `per_stay_short` does not depend on the provisional list taking its
full 5 days (17-D n.º 3 "no prazo de cinco dias" is a maximum): with any list time `l` (even 0) it
still holds. Modelling assumption (both theorems): the plan is deposited on the last day of the
(extended) negotiation period (17-F n.º 1 "Até ao último dia") and the Citius publications are
immediate; the stay runs from the 17-C n.º 5 decision, the 20 days from its (not earlier) publication. -/
theorem per_stay_short_any_list (l bd m2 m1 m4 : Nat) (hbd : 5 ≤ bd) (h2 : 59 ≤ m2) (h1 : 28 ≤ m1)
    (h4 : m4 ≤ 123) : perStayEnd m4 0 < 20 + l + bd + m2 + m1 + 5 + 5 + 10 := by
  unfold perStayEnd; omega

/-- Without extension of the negotiations the vote can end inside the base stay (e.g. 5 business days
= 7 calendar days, Feb–Mar 2027 = 59 days, 4 months from 1 Jan 2027 = 120 days). -/
theorem per_stay_may_suffice : perVoteEnd 7 59 0 < perStayEnd 120 0 := by decide

/-- PEAP has no fixed cap: the stay lasts "durante todo o tempo em que perdurarem as negociações", so
for PEAP the stay always covers the negotiation period.
Source: DL 53/2004 [anexo] art. 222-E n.º 1 (vigor 2022-04-11) "… durante todo o tempo em que perdurarem
as negociações, suspende, quanto ao devedor, as ações executivas em curso …" -/
def peapStayCovers (negEnd : Nat) (t : Nat) : Prop := t ≤ negEnd

/-- Bar after an unsuccessful PER / PEAP: two years.
Source: DL 53/2004 [anexo] art. 17-G n.º 8 (vigor 2022-04-11) "O termo do processo especial de
revitalização efetuado de harmonia com os números anteriores impede a empresa de recorrer ao mesmo
pelo prazo de dois anos."; art. 222-G n.º 8 (vigor 2022-04-11) (same for PEAP). -/
def perBarredUntil (endDate : Date) : Date := addMonths endDate 24

/-! ## 10. Discharge of the remaining debts (exoneração do passivo restante, arts. 235–248) -/

/-- Admission status of the discharge request. -/
inductive Adm | admitted | discretionary | rejected
  deriving DecidableEq, Repr

def Adm.ord : Adm → Nat | .admitted => 0 | .discretionary => 1 | .rejected => 2

/-- Cut-off: the report assembly or, if dispensed, 60 days after the declaration.
Source: DL 53/2004 [anexo] art. 236 n.º 1 (vigor 2017-07-01) "O pedido de exoneração do passivo
restante é feito pelo devedor no requerimento de apresentação à insolvência ou no prazo de 10 dias
posteriores à citação, e será sempre rejeitado, se for deduzido após a assembleia de apreciação do
relatório, ou, no caso de dispensa da realização desta, após os 60 dias subsequentes à sentença que
tenha declarado a insolvência; o juiz decide livremente sobre a admissão ou rejeição de pedido
apresentado no período intermédio." -/
def cutoff236 (assembly : Option Nat) : Nat := assembly.getD 60

def adm236 (withPetition : Bool) (t citation cutoff : Nat) : Adm :=
  if cutoff < t then .rejected
  else if withPetition || decide (t ≤ citation + 10) then .admitted else .discretionary

/-- Filing later never improves the admission status (∀ dates). -/
theorem adm236_mono (wp : Bool) (t t' c cut : Nat) (h : t ≤ t') :
    (adm236 wp t c cut).ord ≤ (adm236 wp t' c cut).ord := by
  unfold adm236
  by_cases h1 : cut < t <;> by_cases h2 : cut < t' <;> simp only [h1, h2, if_true, if_false] <;>
    (try split) <;> (try split) <;> simp_all [Adm.ord] <;> omega

/-- The dispensed-assembly cut-off (day 60) is the latest possible cut-off: never earlier than an
assembly held within the 36 n.º 1 n) window, and 15 days later than the generic 36 n.º 4 rule (day 45)
would give. -/
theorem dispensed_cutoff_latest (a : Nat) (h : 45 ≤ a ∧ a ≤ 60) :
    cutoff236 (some a) ≤ cutoff236 none ∧ cutoff236 none = 45 + 15 := by
  unfold cutoff236; simp; omega

/-- Conflict inside 236 n.º 1: when the debtor is cited less than 10 days before the cut-off, part of
the "10 dias posteriores à citação" falls after the cut-off and is "sempre rejeitado". -/
theorem ten_days_overridden (c cut : Nat) (h : cut < c + 10) :
    cut + 1 ≤ c + 10 ∧ adm236 false (cut + 1) c cut = .rejected := by
  unfold adm236; simp; omega

/-- Cession period: three years after closure, extendable once up to three more years.
Source: DL 53/2004 [anexo] art. 239 n.º 2 (vigor 2022-04-11) "… durante os três anos subsequentes ao
encerramento do processo de insolvência, neste capítulo designado por período da cessão …"; art. 242-A
n.º 1 (vigor 2022-04-11) "… o juiz pode prorrogar o período de cessão, até ao máximo de três anos,
antes de terminado aquele período e por uma única vez …" -/
def cessionEnd (closure : Date) (ext : Nat) : Date := addMonths (addMonths closure 36) ext

/-- The cession never exceeds six years from closure (∀ dates, ∀ admissible extensions), and never
ends before the three-year mark. -/
theorem cession_bounds (closure : Date) (ext : Nat) (h : ext ≤ 36) :
    (addMonths closure 36).key ≤ (cessionEnd closure ext).key ∧
      (cessionEnd closure ext).key ≤ (addMonths closure 72).key := by
  constructor
  · have hv := addMonths_valid closure 36
    unfold cessionEnd
    exact key_le_addMonths _ hv.1 hv.2 ext
  · exact Nat.le_trans (addMonths_chain_le closure 36 ext) (addMonths_le_len closure (by omega))

/-- Disposable income ceded to the trustee: income minus the exempt amount (default cap 3 × RMMG).
Source: DL 53/2004 [anexo] art. 239 n.º 3 b) i) (vigor 2022-04-11) "O sustento minimamente digno do
devedor e do seu agregado familiar, não devendo exceder, salvo decisão fundamentada do juiz em
contrário, três vezes o salário mínimo nacional". -/
def ceded (income exempt : Int) : Int := max 0 (income - exempt)
def exemptCapDefault (rmmg : Int) : Int := 3 * rmmg

/-- The cession never takes more than an extra euro earned (no marginal rate above 100 %), is monotone
in income and antitone in the exemption (∀ amounts, ∀ RMMG). -/
theorem ceded_props (i1 i2 e1 e2 : Int) :
    (i1 ≤ i2 → ceded i1 e1 ≤ ceded i2 e1) ∧ (ceded (i1 + i2) e1 ≤ ceded i1 e1 + max 0 i2) ∧
      (e1 ≤ e2 → ceded i1 e2 ≤ ceded i1 e1) ∧ (i1 ≤ e1 → ceded i1 e1 = 0) := by
  unfold ceded; refine ⟨?_, ?_, ?_, ?_⟩ <;> (try intro) <;> omega

/-- If the exempt amount is fixed at its ordinary maximum (3 × RMMG; 239 n.º 3 b) i) is a ceiling,
"não devendo exceder", not a fixed amount), a debtor earning at most 3 × RMMG cedes nothing. -/
theorem ceded_zero_below_cap (income rmmg : Int) (h : income ≤ exemptCapDefault rmmg) :
    ceded income (exemptCapDefault rmmg) = 0 := by
  unfold ceded; omega

/-- Trustee's annual allocation order: a) costs, b) reimbursement of the State, c) own fees, d)
creditors (as in the insolvency).
Source: DL 53/2004 [anexo] art. 241 n.º 1 a)–d) (vigor 2022-04-11). -/
def trusteeAlloc (received custas reimb fee creditors : Nat) : List Nat :=
  pay received [custas, reimb, fee, creditors]

/-- Creditors receive anything only after costs, State reimbursement and the trustee's fee are paid
in full. -/
theorem trustee_creditors_last (received custas reimb fee creditors : Nat)
    (h : 0 < (trusteeAlloc received custas reimb fee creditors).getD 3 0) :
    (trusteeAlloc received custas reimb fee creditors).getD 0 0 = custas ∧
    (trusteeAlloc received custas reimb fee creditors).getD 1 0 = reimb ∧
    (trusteeAlloc received custas reimb fee creditors).getD 2 0 = fee :=
  ⟨pay_priority _ _ 0 3 (by decide) h, pay_priority _ _ 1 3 (by decide) h,
    pay_priority _ _ 2 3 (by decide) h⟩

/-- Grounds of liminar refusal of art. 238 n.º 1 a)–g).
Source: DL 53/2004 [anexo] art. 238 n.º 1 (vigor 2017-07-01). -/
inductive G238 | a | b | c | d | e | f | g
  deriving DecidableEq, Repr

/-- Grounds for early termination (243 n.º 1 b)) and for revocation (246 n.º 1).
Source: DL 53/2004 [anexo] art. 243 n.º 1 b) (vigor 2022-04-11) "Se apure a existência de alguma das
circunstâncias referidas nas alíneas b), e) e f) do n.º 1 do artigo 238.º …"; art. 246 n.º 1 (vigor
1900-01-01) "A exoneração do passivo restante é revogada provando-se que o devedor incorreu em alguma
das situações previstas nas alíneas b) e seguintes do n.º 1 do artigo 238.º …" -/
def grounds243 : List G238 := [.b, .e, .f]
def grounds246 : List G238 := [.b, .c, .d, .e, .f, .g]

/-- Timing incoherence: a late-filing ground (238 d)) or a previous discharge (c)) discovered during the
cession cannot stop it (243), but can revoke the discharge once granted (246). -/
theorem revocation_wider_than_cessation :
    (∀ x ∈ grounds243, x ∈ grounds246) ∧ G238.d ∈ grounds246 ∧ G238.d ∉ grounds243 ∧
      G238.c ∈ grounds246 ∧ G238.c ∉ grounds243 ∧ G238.a ∉ grounds246 := by decide

/-- Revocation deadline, two readings of "até ao termo do ano subsequente ao trânsito em julgado".
Source: DL 53/2004 [anexo] art. 246 n.º 2 (vigor 1900-01-01) "A revogação apenas pode ser decretada até
ao termo do ano subsequente ao trânsito em julgado do despacho de exoneração …" -/
def revAnniversary (t : Date) : Date := addMonths t 12
def revCalendarYear (t : Date) : Date := ⟨t.y + 1, 12, 31⟩

/-- The calendar-year reading is never shorter than the anniversary reading (∀ well-formed dates) … -/
theorem rev_calendar_ge (t : Date) (h : WF t) : (revAnniversary t).key ≤ (revCalendarYear t).key := by
  unfold WF at h
  simp only [revAnniversary, revCalendarYear, addMonths, ofMonthIndex, monthIndex, key]
  have := dim_le ((t.y * 12 + (t.m - 1) + 12) / 12) ((t.y * 12 + (t.m - 1) + 12) % 12 + 1)
  have e1 : (t.y * 12 + (t.m - 1) + 12) / 12 = t.y + 1 := by omega
  have e2 : (t.y * 12 + (t.m - 1) + 12) % 12 + 1 = t.m := by omega
  rw [e1, e2]; omega

/-- … and the readings differ by up to a full year: a discharge final on 2 January 2027 can be revoked
until 2 Jan 2028 or until 31 Dec 2028; they coincide for 31 December. -/
theorem rev_readings_gap :
    revAnniversary ⟨2027, 1, 2⟩ = ⟨2028, 1, 2⟩ ∧ revCalendarYear ⟨2027, 1, 2⟩ = ⟨2028, 12, 31⟩ ∧
      revAnniversary ⟨2027, 12, 31⟩ = revCalendarYear ⟨2027, 12, 31⟩ := by decide

/-- Credits not covered by the discharge.
Source: DL 53/2004 [anexo] art. 245 n.º 2 a)–d) (vigor 1900-01-01) "a) Os créditos por alimentos; b) As
indemnizações devidas por factos ilícitos dolosos …; c) Os créditos por multas, coimas e outras
sanções pecuniárias …; d) Os créditos tributários e da segurança social." -/
inductive CreditType | alimentos | dolo | sancao | tributario | segSocial | other
  deriving DecidableEq, Repr

def dischargeable : CreditType → Bool
  | .alimentos | .dolo | .sancao | .tributario | .segSocial => false
  | .other => true

/-- Remaining debt after discharge: only non-dischargeable credits survive (245 n.º 1). -/
def afterDischarge (cs : List (CreditType × Nat)) : Nat :=
  ((cs.filter (fun c => !dischargeable c.1)).map (·.2)).sum

theorem afterDischarge_le (cs : List (CreditType × Nat)) : afterDischarge cs ≤ (cs.map (·.2)).sum := by
  induction cs with
  | nil => simp [afterDischarge]
  | cons c cs ih =>
    unfold afterDischarge at ih ⊢
    simp only [List.filter_cons, List.map_cons, List.sum_cons]
    split <;> (try simp only [List.map_cons, List.sum_cons]) <;> omega

/-- Liminar refusal look-back windows (238 n.º 1 b) 3 years, c) and f) 10 years): nested.
Source: DL 53/2004 [anexo] art. 238 n.º 1 b) (vigor 2017-07-01) "… nos três anos anteriores à data do
início do processo de insolvência …"; c) "… nos 10 anos anteriores à data do início do processo de
insolvência"; f) "… nos 10 anos anteriores à data da entrada em juízo do pedido de declaração da
insolvência ou posteriormente a esta data". -/
def win238b : Nat := 36
def win238c : Nat := 120

/-- The 3-year look-back of 238 n.º 1 b) lies inside the 10-year look-back of c)/f) (∀ start dates). -/
theorem second_discharge_barred (s prev : Date) (h : inWin s win238b prev) : inWin s win238c prev :=
  inWin_mono (by decide) h

/-- Moratorium / forgiveness of a plan lapse on default after written demand (15 days) or on a new
insolvency; other triggers only within 3 years of homologation.
Source: DL 53/2004 [anexo] art. 218 n.º 1 a) (vigor 1900-01-01) "… se a prestação, acrescida dos juros
moratórios, não for cumprida no prazo de 15 dias após interpelação escrita pelo credor"; n.º 3 "Os
efeitos previstos no n.º 1 podem ser associados pelo plano a acontecimentos de outro tipo desde que
ocorridos dentro do período máximo de três anos contados da data da sentença homologatória." -/
def lapse218a (recognized : Bool) (demandDay payDay : Option Nat) (today : Nat) : Bool :=
  match demandDay with
  | none => false
  | some d => recognized && decide (d + 15 < today) &&
      (match payDay with | none => true | some p => decide (d + 15 < p))

/-- A lapse under 218 n.º 1 a) requires a recognized credit (n.º 2) and a written demand. -/
theorem lapse_needs_demand (r : Bool) (p : Option Nat) (today : Nat) :
    lapse218a r none p today = false ∧ lapse218a false (some 0) p today = false := by
  simp [lapse218a]

/-! ## 11. Further rules: insolvency test (3), PER/PEAP access (17-A, 222-C), discharge procedure
(237, 244), related persons (49), impugnation of resolution (125) -/

/-- Insolvency situation.
Source: DL 53/2004 [anexo] art. 3 n.º 1 (vigor 1900-01-01) "É considerado em situação de insolvência o
devedor que se encontre impossibilitado de cumprir as suas obrigações vencidas."; n.º 2 "As pessoas
colectivas e os patrimónios autónomos por cujas dívidas nenhuma pessoa singular responda pessoal e
ilimitadamente … são também considerados insolventes quando o seu passivo seja manifestamente superior
ao activo, avaliados segundo as normas contabilísticas aplicáveis."; n.º 3 "Cessa o disposto no número
anterior, quando o activo seja superior ao passivo, avaliados em conformidade com as seguintes regras
[justo valor …]"; n.º 4 "Equipara-se à situação de insolvência actual a que seja meramente iminente, no
caso de apresentação pelo devedor à insolvência." `margin` ≥ 0 models "manifestamente". -/
def insolvent3 (cannotPay noUnlimitedLiability imminent selfFiling : Bool)
    (liabBook assetBook margin liabFV assetFV : Int) : Prop :=
  cannotPay = true ∨
    (noUnlimitedLiability = true ∧ liabBook > assetBook + margin ∧ ¬ assetFV > liabFV) ∨
    (imminent = true ∧ selfFiling = true)

instance (a b c d : Bool) (e f g h i : Int) : Decidable (insolvent3 a b c d e f g h i) := by
  unfold insolvent3; infer_instance

/-- The balance-sheet test is monotone in "manifestamente": a stricter margin never creates
insolvency (∀ figures). -/
theorem insolvent3_margin_anti (a b c d : Bool) (lb ab m1 m2 lf af : Int) (h : m1 ≤ m2)
    (hi : insolvent3 a b c d lb ab m2 lf af) : insolvent3 a b c d lb ab m1 lf af := by
  unfold insolvent3 at *
  rcases hi with h1 | ⟨h1, h2, h3⟩ | h1
  · exact Or.inl h1
  · exact Or.inr (Or.inl ⟨h1, by omega, h3⟩)
  · exact Or.inr (Or.inr h1)

/-- A fair-value surplus (n.º 3) neutralizes the balance test but never the cash-flow test (n.º 1):
the n.º 3 rebuttal is confined to n.º 2. -/
theorem fair_value_rebuts_only_n2 (lb ab m lf af : Int) (h : af > lf) :
    ¬ insolvent3 false true false false lb ab m lf af ∧ insolvent3 true true false false lb ab m lf af := by
  unfold insolvent3; simp; omega

/-- PER access: the accountant's statement must be at most 30 days old.
Source: DL 53/2004 [anexo] art. 17-A n.º 2 (vigor 2017-07-01) "… apresente declaração subscrita, há não
mais de 30 dias, por contabilista certificado ou por revisor oficial de contas …" -/
def perStatementFresh (stmtDay filingDay : Nat) : Prop := filingDay ≤ stmtDay + 30

/-- PEAP initiation: the debtor and at least one creditor.
Source: DL 53/2004 [anexo] art. 222-C n.º 1 (vigor 2022-04-11) "O processo especial para acordo de
pagamento inicia-se pela manifestação de vontade do devedor e de pelo menos um dos seus credores …" -/
def peapInit (nDeclaringCreditors : Nat) : Prop := 1 ≤ nDeclaringCreditors

/-- The PER threshold can only be met by at least one declaring creditor with a positive credit, so
whenever the non-subordinated credits are positive, PER initiation is at least as demanding as PEAP
initiation (the converse fails: one small creditor suffices for PEAP). -/
theorem per_init_implies_creditor (declNS nsTotal : Nat) (hpos : 0 < nsTotal)
    (h : perInit declNS nsTotal) : 0 < declNS := by
  unfold perInit at h; omega

theorem peap_init_weaker : peapInit 1 ∧ ¬ perInit 1 1000 := by
  unfold peapInit; decide

/-- Effective discharge requires all four conditions.
Source: DL 53/2004 [anexo] art. 237 a)–d) (vigor 2022-04-11) "A concessão efectiva da exoneração do
passivo restante pressupõe que: a) Não exista motivo para o indeferimento liminar …; b) O juiz declare
que a exoneração será concedida uma vez observadas pelo devedor as condições previstas no artigo 239.º
durante os três anos posteriores ao encerramento …; c) Não seja aprovado e homologado um plano de
insolvência; d) Após o período mencionado na alínea b), e cumpridas que sejam efectivamente as
referidas condições, o juiz emita despacho decretando a exoneração definitiva …" -/
def dischargeGranted (noRefusal initialOrder planHomologated conditionsMet : Bool) : Bool :=
  noRefusal && initialOrder && !planHomologated && conditionsMet

/-- An approved and homologated insolvency plan excludes the discharge, whatever else holds. -/
theorem plan_excludes_discharge (a b d : Bool) : dischargeGranted a b true d = false := by
  simp [dischargeGranted]

/-- Final decision 10 days after the end of the cession period.
Source: DL 53/2004 [anexo] art. 244 n.º 1 (vigor 2022-04-11) "… o juiz decide, nos 10 dias subsequentes
ao termo do período da cessão, sobre a respetiva prorrogação … ou sobre a concessão ou não da
exoneração …" -/
def finalDecisionDay (cessionEndDay : Nat) : Nat := cessionEndDay + 10

/-- Specially related persons of a natural-person debtor: spouse or ex-spouse divorced within two
years; persons living in common economy within two years.
Source: DL 53/2004 [anexo] art. 49 n.º 1 a) and d) (vigor 2022-04-11) "a) O seu cônjuge e as pessoas de
quem se tenha divorciado nos dois anos anteriores ao início do processo de insolvência; … d) As pessoas
que tenham vivido habitualmente com o devedor em economia comum em período situado dentro dos dois anos
anteriores ao início do processo de insolvência." -/
def related49a (s : Date) (isSpouse : Bool) (divorce : Option Date) : Prop :=
  isSpouse = true ∨ ∃ dv, divorce = some dv ∧ inWin s 24 dv

/-- The 49 look-back coincides with the 120 n.º 1 window, so a person related under 49 n.º 1 a) by a
divorce is so related throughout the whole window in which 120 n.º 4 presumes bad faith. -/
theorem related49_window_eq_120 (s dv : Date) (h : inWin s 24 dv) :
    related49a s false (some dv) ∧ inWin s win120 dv := ⟨Or.inr ⟨dv, rfl, h⟩, h⟩

/-- Impugnation of the resolution: three months.
Source: DL 53/2004 [anexo] art. 125 (vigor 2012-05-20) "O direito de impugnar a resolução caduca no
prazo de três meses …" Last day, as a day number. The action is an act in court, so the end passes
from a Sunday, a holiday or the judicial holidays (Código Civil, art. 279 e)). The other reading:
they do not move it, because the insolvency process and its apensos are urgent (art. 9 n.º 1). -/
def impugnEnd (notice : Date) : Nat :=
  Prazos.ccEndJuizo Prazos.calendario (addMonths notice 3).toDays 0

/-- The three months end on 12 August 2025, in the judicial holidays: the last day is 1 September.
-/
example : impugnEnd ⟨2025, 5, 12⟩ = Date.toDays ⟨2025, 9, 1⟩ := by decide +kernel

theorem addMonths_eq_administrativo (t : Date) (k : Nat) :
    addMonths t k = Processo.Administrativo.addMonths t k := by
  have q : (t.y * 12 + (t.m - 1) + k) / 12 = t.y + (t.m - 1 + k) / 12 := by omega
  have r : (t.y * 12 + (t.m - 1) + k) % 12 = (t.m - 1 + k) % 12 := by omega
  simp only [addMonths, ofMonthIndex, monthIndex, Processo.Administrativo.addMonths, q, r]

/-- Even passed, the end of the period to challenge comes before the administrator's own 6-month
resolution period counted from the same valid date would end. -/
theorem impugnEnd_antes_dos_seis_meses (t : Date) (h : Processo.Administrativo.VDate t) :
    impugnEnd t < (addMonths t 6).toDays := by
  have hr : impugnEnd t ≤ (addMonths t 3).toDays + 64 := Prazos.roll_le _ _
  rw [addMonths_eq_administrativo t 3] at hr
  rw [addMonths_eq_administrativo t 6,
    Processo.Administrativo.toDays_addMonths t 6 h.y h.m1 h.m12]
  rw [Processo.Administrativo.toDays_addMonths t 3 h.y h.m1 h.m12] at hr
  have hf : Processo.Administrativo.F (12 * t.y + t.m - 3 + 3) + 89 ≤
      Processo.Administrativo.F (12 * t.y + t.m - 3 + 6) :=
    (Processo.Administrativo.F_add3 (12 * t.y + t.m - 3 + 3)).1
  have h3 := Processo.Administrativo.dim_bounds (t.y + (t.m - 1 + 3) / 12) ((t.m - 1 + 3) % 12 + 1)
  have h6 := Processo.Administrativo.dim_bounds (t.y + (t.m - 1 + 6) / 12) ((t.m - 1 + 6) % 12 + 1)
  have := h.d1
  omega

end Law.Insolvencia.CIRE
