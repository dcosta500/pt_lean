import Law.Common
import Law.IRC.Base

/-!
# Lei 27-A/2020 (Orçamento Suplementar 2020), batch 007

## Articles formalized
* Approving law (`[decreto]`): art. 12 (2020 limitation of IRS / IRC payments on account: IRS regularisation by the
  third payment; IRC 50 % / 100 % limitation keyed to a 20 % / 40 % turnover drop, alojamento-restauração, coops and
  SMEs; group rule; regularisation by the third payment; juros compensatórios from the last deadline), 13 (2020
  refund of unused PEC for coops and SMEs), 14 (2020 SME mergers: art. 75 n.º 4 limit and art. 87-A disapplied for
  three periods; clawback +25 % / +15 %), 20 (shortened guarantee periods: 180-360 days / 24 months, 180 days / 24
  months, 360 days / 48 months; transition in January 2021; application periods counted from entry into force),
  21 (2020 / 2021 bank solidarity surcharge: semester base, self-assessment and payment by 15 December, fallback,
  juros de mora).
* Annex IV (loss transfer on acquiring firms in difficulty): art. 1 (acquisitions up to 31-12-2020), 3 (deduction in
  proportion to the average direct holding, ≤ 50 % of the acquirer's taxable profit), 4 (conditions a-g,
  anti-abuse, additional assessment +15 %).
* Annex V (CFEI II): art. 2 (eligible taxpayers), 3 (20 % of expenses made 1-7-2020 to 30-6-2021, 5 M€ cap, 70 % of
  the coleta, five-period carry-forward, group limits, non-calendar periods), 4 (eligible and excluded expenses,
  holding period).

## Modelling choices and readings
* Money in cents, rates in milli-percent (`Law.Common`). Percent-of-amount results are floored to the cent where a
  cent amount is needed (the statute states no rounding); `scaled` is used for exact surcharges.
* Entry into force: day after publication (decreto art. 26); publication 2020-07-24 (DB header), so 2020-07-25.
  Annexes IV and V produce effects on 2020-07-01 (decreto art. 25 n.º 2).
* Art. 12 n.ºs 2-3: the turnover drop is `ref − cur ≥ k % · ref` on monthly averages; the reference is the prior
  activity period when activity started on or after 2019-01-01, else the homologous period. The certification of
  n.º 6 is a `Bool` gate. n.º 3 dominates n.º 2 (`limitPct_n3_dominates`); for coops / SMEs / alojamento the drop is
  irrelevant (`limitPct_sme_full`).
* Art. 12 n.º 7 uses the 20 % threshold of CIRC art. 107 n.º 2 (read from the DB, re-stated locally). n.º 8
  shortens the juros compensatórios window relative to CIRC 107 n.º 2 (`n8_window_shorter`).
* Art. 14: condition e) (no distribution for three years) is forward-looking; we read n.º 5 as its sanction, so the
  waiver is granted on a)-d), f), g) and a breach of e) triggers the n.º 5 additions. n.º 5 a) adds a *loss* amount
  "ao cálculo do IRC": read as an addition to the taxable profit (b) is a tax amount). Noted.
* Art. 20 n.º 5: two readings of "contam-se a partir da entrada em vigor": literal (start = entry into force for
  everyone) and protective (start = the later of entry into force and the cessation). See Findings.
* Annex IV art. 4 n.º 1 says "o benefício fiscal previsto no número anterior" but the benefit is in the previous
  *article* (art. 3): drafting slip, no effect. Art. 3 n.º 1 refers to "o período referido no n.º 1 do artigo 52.º"
  of the CIRC; the current CIRC art. 52 n.º 1 (vigor 2023-01-01, read from the DB) states no period, so the
  carry-forward period is a parameter (`Option Nat`, `none` = no limit). Noted, not a finding.
* Annex IV art. 3 a): the 50 % cap always implies the CIRC art. 52 n.º 2 cap (65 % in the current DB text,
  `Law.IRC.Base.lossCap`), so the "sem prejuízo" clause never binds by itself (`annex4_cap_within_circ52`).
* Annex IV: art. 4 c) admits direct *or indirect* majority, but art. 3 b) prorates by the *direct* holding, so a purely
  indirect majority holder qualifies but transfers nothing (`annex4_indirect_only_zero`). A design choice, noted.
* Annex V art. 3 n.º 4: "até ao final do décimo segundo mês seguinte" is read as the end of the 12th month after the
  start month (a 13-calendar-month window); a 12-month reading would end one month earlier. Noted.
* Annex V art. 4 n.º 1: "o período de tributação que se inicie em ou após 1 de janeiro de 2021" is read as the first
  such period (its end date is an input).

## Findings
* `art20_literal_expires_before_cessation`, `art20_readings_differ`: depends on the reading. By
  decreto art. 20 n.º 5 «Os prazos para requerer os subsídios referidos nos números anteriores
  contam-se a partir da entrada em vigor da presente lei» (2020-07-25), but n.ºs 1, 3 and 4 cover
  any cessation during the state of emergency or calamity, and n.º 2 keeps n.º 1 running «até
  dezembro de 2020».
  - n.º 5 applies to every beneficiary: a worker whose job ends more than `p` days after the entry
    into force (`p` = the application period) is out of time on the day on which the right arises;
  - n.º 5 only protects those who had lost the job before the law: for the others the general period
    applies, 90 days «a contar da data do desemprego» (DL 220/2006 art. 72 n.º 1, for unemployment
    benefit). No defect.

## Left out
* Art. 21: the rate and incidence of the surcharge are in Annex VI (not in this batch); the rate is a parameter.
* Art. 23 (government to regulate Lei 2/2020 art. 42-A within 30 days): triaged as organisational.
-/

namespace Law.Acts.Lei_27_A_2020.P007

open Law

/-! ## Dates of the act -/

/-- Publication of Lei 27-A/2020 (Diário da República n.º 143/2020, 1º Suplemento, Série I de 2020-07-24), DB header. -/
def publication : Date := ⟨2020, 7, 24⟩

/-- Source: Lei 27-A/2020 [decreto] art. 26 (vigor 1900-01-01). Entry into force on the day after publication. -/
def entryIntoForce : Date := publication.addDays 1

example : entryIntoForce = ⟨2020, 7, 25⟩ := by decide +kernel

/-- Source: Lei 27-A/2020 [decreto] art. 25 n.º 2 (vigor 1900-01-01). Annexes IV and V produce effects on 1 July 2020. -/
def annexesEffects : Date := ⟨2020, 7, 1⟩

/-! ## Art. 12 — payments on account in 2020 -/

/-- Source: Lei 27-A/2020 [decreto] art. 12 n.º 1 (vigor 1900-01-01). An IRS taxpayer who skipped the first and second
2020 payments on account regularises them free of charges iff paid by the deadline of the third payment. -/
def irsRegularisationFree (skippedFirstSecond : Bool) (paid thirdDeadline : Date) : Bool :=
  skippedFirstSecond && decide (paid ≤ thirdDeadline)

/-- Source: Lei 27-A/2020 [decreto] art. 12 n.º 2 (vigor 1900-01-01). Reference monthly average: the prior activity
period for activity started on or after 2019-01-01, else the homologous period of 2019. -/
def referenceAverage (activityStart : Date) (homologous priorActivity : Cents) : Cents :=
  if (⟨2019, 1, 1⟩ : Date) ≤ activityStart then priorActivity else homologous

/-- Turnover drop of at least `k` % of the reference (monthly averages, first half of 2020). -/
def dropAtLeast (k : Int) (ref cur : Cents) : Bool := decide (k * ref ≤ 100 * (ref - cur))

/-- Source: Lei 27-A/2020 [decreto] art. 12 n.º 4 (vigor 1900-01-01). Main activity is alojamento, restauração e
similares when its turnover is more than 50 % of the total of the previous period. -/
def mainActivityAlojamento (alojTurnover totalTurnover : Cents) : Bool :=
  decide (2 * alojTurnover > totalTurnover)

/-- Facts on which art. 12 n.ºs 2-3 turn. -/
structure PpcFacts where
  ref : Cents             -- reference monthly average (see `referenceAverage`)
  cur : Cents             -- monthly average Jan-Jun 2020 (E-fatura)
  alojamento : Bool       -- n.º 4
  coopOrSME : Bool        -- cooperative or micro / small / medium firm (DL 372/2007 annex art. 2)
  certified : Bool        -- n.º 6: certified by a contabilista certificado on the Portal das Finanças
  deriving Repr

/-- Source: Lei 27-A/2020 [decreto] art. 12 n.ºs 2, 3, 6 (vigor 1900-01-01). Share (in %) of the first and second
2020 IRC payments on account that may be limited under CIRC art. 107: 100 for a ≥ 40 % drop, alojamento,
cooperative or SME; 50 for a ≥ 20 % drop; nothing without the certification. -/
def limitPct (f : PpcFacts) : Int :=
  if !f.certified then 0
  else if dropAtLeast 40 f.ref f.cur || f.alojamento || f.coopOrSME then 100
  else if dropAtLeast 20 f.ref f.cur then 50
  else 0

/-- Source: Lei 27-A/2020 [decreto] art. 12 n.ºs 2-3 (vigor 1900-01-01). Amount of a payment on account that may be
left unpaid (floored to the cent). -/
def allowedReduction (f : PpcFacts) (ppc : Cents) : Cents := ppc * limitPct f / 100

theorem limitPct_range (f : PpcFacts) : limitPct f = 0 ∨ limitPct f = 50 ∨ limitPct f = 100 := by
  unfold limitPct; split <;> (try split) <;> (try split) <;> simp

/-- n.º 3 dominates n.º 2: a certified SME / coop / alojamento firm gets 100 % whatever its turnover drop. -/
theorem limitPct_sme_full (f : PpcFacts) (hc : f.certified = true)
    (h : f.alojamento = true ∨ f.coopOrSME = true) : limitPct f = 100 := by
  unfold limitPct; rcases h with h | h <;> simp [hc, h]

/-- Cliffs: with a positive reference, a 39 % drop gives 50 %, a 40 % drop gives 100 % (large non-alojamento firm). -/
theorem limitPct_n3_dominates :
    limitPct ⟨100, 61, false, false, true⟩ = 50 ∧ limitPct ⟨100, 60, false, false, true⟩ = 100 ∧
    limitPct ⟨100, 81, false, false, true⟩ = 0 ∧ limitPct ⟨100, 80, false, false, true⟩ = 50 := by decide

/-- Source: Lei 27-A/2020 [decreto] art. 12 n.º 5 a) (vigor 1900-01-01). For a group taxed under RETGS the drop is
measured on the algebraic sum of the 2020 values of the group members (composition on the last day of the first
payment's deadline). -/
def groupTurnover (members : List Cents) : Cents := members.foldl (· + ·) 0

/-- Source: Lei 27-A/2020 [decreto] art. 12 n.º 5 b) (vigor 1900-01-01). Group payment of the dominant company:
first the standalone payments of the alojamento members are removed in full (n.º 3), then n.ºs 2-3 apply to the rest
with share `pctRest`. Returns the amount that may be left unpaid. -/
def groupAllowedReduction (dominantPpc alojStandalone pctRest : Int) : Int :=
  let first := min (max alojStandalone 0) (max dominantPpc 0)
  first + (max dominantPpc 0 - first) * pctRest / 100

/-- Helper: a share of at most 100 % of a non-negative amount does not exceed it. -/
theorem pct_le (x r : Int) (hx : 0 ≤ x) (hr : r ≤ 100) : x * r / 100 ≤ x := by
  have hm : x * r ≤ x * 100 := Int.mul_le_mul_of_nonneg_left hr hx
  generalize x * r = y at hm ⊢
  omega

theorem pct_nonneg (x r : Int) (hx : 0 ≤ x) (hr : 0 ≤ r) : 0 ≤ x * r / 100 := by
  have hm : 0 ≤ x * r := Int.mul_nonneg hx hr
  generalize x * r = y at hm ⊢
  omega

theorem groupAllowedReduction_le (p a r : Int) (hr0 : 0 ≤ r) (hr : r ≤ 100) :
    groupAllowedReduction p a r ≤ max p 0 := by
  have h := pct_le (max p 0 - min (max a 0) (max p 0)) r (by omega) hr
  have h0 : 0 ≤ (max p 0 - min (max a 0) (max p 0)) * r / 100 := pct_nonneg _ r (by omega) hr0
  unfold groupAllowedReduction
  dsimp only
  omega

/-- Source: Lei 2/2014 [anexo] art. 107 n.º 2 (vigor 1900-01-01). Juros compensatórios are due when the unpaid
amount exceeds 20 % of what would normally have been paid. -/
def circ107Threshold : Rate := 20000

/-- Source: Lei 27-A/2020 [decreto] art. 12 n.º 7 (vigor 1900-01-01). Juros compensatórios on a 2020 reduction are
due iff the shortfall exceeds the CIRC 107 n.º 2 threshold and was not regularised, with certification, by the last
day of the third payment. -/
def compensatoryInterestDue (shortfall normal : Cents) (regularisedBy : Option Date) (thirdDeadline : Date)
    (certified : Bool) : Bool :=
  let over := decide (shortfall * 100000 > normal * circ107Threshold)
  let cured := match regularisedBy with
    | some d => certified && decide (d ≤ thirdDeadline)
    | none => false
  over && !cured

/-- Source: Lei 27-A/2020 [decreto] art. 12 n.º 8 (vigor 1900-01-01). Days of juros compensatórios in 2020: from the
end of the last payment's deadline to the date on which, by law, the assessment must be made. -/
def n8InterestDays (lastPpcDeadline liquidationDate : Date) : Nat :=
  liquidationDate.toDays - lastPpcDeadline.toDays

/-- n.º 8 counts from the last deadline, so for an earlier missed payment it never exceeds a window started at that
payment's own deadline (the CIRC 107 n.º 2 starting point). -/
theorem n8_window_shorter (missed last liq : Date) (h : missed.toDays ≤ last.toDays) :
    n8InterestDays last liq ≤ liq.toDays - missed.toDays := by
  unfold n8InterestDays; omega

/-! ## Art. 13 — early refund of unused PEC -/

/-- Source: Lei 27-A/2020 [decreto] art. 13 (vigor 1900-01-01). Cooperatives and SMEs may ask, in 2020, for the full
refund of the PEC not deducted up to 2019, regardless of the CIRC art. 93 n.º 3 time limit (`generalAllowed`). -/
def pecRefund (coopOrSME : Bool) (requestYear : Nat) (pecUndeducted : Cents) (generalAllowed : Bool) : Cents :=
  if coopOrSME && requestYear == 2020 then max pecUndeducted 0
  else if generalAllowed then max pecUndeducted 0 else 0

theorem pecRefund_ignores_time_limit (u : Cents) (g : Bool) :
    pecRefund true 2020 u g = max u 0 := by simp [pecRefund]

/-! ## Art. 14 — 2020 SME mergers -/

/-- Conditions of art. 14 n.º 1 (e) is handled by n.º 5). -/
structure MergerConds where
  allSME : Bool                  -- a)
  noRecentDemerger : Bool        -- b) none resulted from a demerger in the previous three years
  sameSubclassShares : List Rate -- c) / n.º 4: each party's share of turnover in one common CAE subclass
  monthsActive : List Nat        -- d) months since each party started activity
  noSpecialRelations : Bool      -- f) CIRC art. 63 n.º 4
  taxRegular : Bool              -- g)
  year : Nat                     -- year the merger is carried out
  deriving Repr

/-- Source: Lei 27-A/2020 [decreto] art. 14 n.º 4 (vigor 1900-01-01). Substantially identical main activity: every
party had more than 50 % of its turnover in the same CAE subclass in the previous period. -/
def sameMainActivity (shares : List Rate) : Bool := shares.all (fun s => decide (s > 50000))

/-- Source: Lei 27-A/2020 [decreto] art. 14 n.º 1 (vigor 1900-01-01). The CIRC art. 75 n.º 4 limit is waived for the
first three periods of a 2020 merger under the neutrality regime meeting a)-d), f), g). -/
def art75LimitWaived (c : MergerConds) (periodIdx : Nat) : Bool :=
  c.year == 2020 && c.allSME && c.noRecentDemerger && sameMainActivity c.sameSubclassShares &&
  c.monthsActive.all (fun m => decide (m > 12)) && c.noSpecialRelations && c.taxRegular &&
  decide (1 ≤ periodIdx ∧ periodIdx ≤ 3)

/-- Source: Lei 27-A/2020 [decreto] art. 14 n.º 2 (vigor 1900-01-01). The CIRC art. 52 n.º 2 cap still applies to the
deduction of losses, whatever the waiver: the deduction is `Law.IRC.Base.lossCap`-bounded. -/
def mergerLossDeduction (pool lt : Int) : Int := Law.IRC.Base.lossDeduction false pool lt

/-- Source: Lei 27-A/2020 [decreto] art. 14 n.º 3 (vigor 1900-01-01). CIRC art. 87-A does not apply in the first
three periods counted from (and including) the period of the merger's effects. -/
def art87AExcluded (c : MergerConds) (periodIdx : Nat) : Bool := art75LimitWaived c periodIdx

/-- Source: Lei 27-A/2020 [decreto] art. 14 n.º 5 (vigor 1900-01-01). On a distribution of profits within three
years, added to the IRC of that period: a) the extra losses deducted, +25 %, and b) the tax saved under n.º 3,
+15 % (both exact, in 10⁻⁵ cent). Returns (addition to taxable profit, addition to tax). -/
def mergerClawback (distributed : Bool) (lossesDeducted lossesCounterfactual taxSavedN3 : Cents) : Int × Int :=
  if distributed then (scaled (max (lossesDeducted - lossesCounterfactual) 0) 125000, scaled (max taxSavedN3 0) 115000)
  else (0, 0)

theorem art75_period_four_not_waived (c : MergerConds) : art75LimitWaived c 4 = false := by
  simp [art75LimitWaived]

theorem mergerLossDeduction_capped (pool lt : Int) :
    mergerLossDeduction pool lt ≤ max (Law.IRC.Base.lossCap lt) 0 := by
  unfold mergerLossDeduction Law.IRC.Base.lossDeduction Law.IRC.Base.lossCap
  simp only [Bool.false_eq_true, if_false]
  split <;> omega

/-! ## Art. 20 — shortened guarantee periods -/

/-- Source: Lei 27-A/2020 [decreto] art. 20 n.º 1 (vigor 1900-01-01). Subsídio de desemprego with 180 to 360 days of
dependent work in the 24 months before unemployment, job lost during the emergency / calamity (without prejudice to
the general rule, `generalEligible`). -/
def unemploymentEligible (daysIn24m : Nat) (lostDuringEmergency generalEligible : Bool) : Bool :=
  generalEligible || (lostDuringEmergency && decide (180 ≤ daysIn24m ∧ daysIn24m ≤ 360))

/-- Benefit paid under art. 20 n.ºs 1-2. -/
inductive Benefit | desemprego | socialSemCondicaoRecursos | nenhum
  deriving DecidableEq, Repr

/-- Source: Lei 27-A/2020 [decreto] art. 20 n.º 2 (vigor 1900-01-01). n.º 1 runs until December 2020; from January
2021 its beneficiaries move to subsídio social de desemprego without means test. -/
def n1Benefit (n1Beneficiary : Bool) (year _month : Nat) : Benefit :=
  if !n1Beneficiary then .nenhum
  else if year < 2021 then .desemprego else .socialSemCondicaoRecursos

/-- Source: Lei 27-A/2020 [decreto] art. 20 n.º 3 (vigor 1900-01-01). Subsídio por cessação de atividade
(economically dependent self-employed): 180 days with contributions paid in the 24 months before the involuntary
end of the contract, ended during the emergency / calamity. -/
def dependentSelfEmployedEligible (daysIn24m : Nat) (endedDuringEmergency generalEligible : Bool) : Bool :=
  generalEligible || (endedDuringEmergency && decide (180 ≤ daysIn24m))

/-- Source: Lei 27-A/2020 [decreto] art. 20 n.º 4 (vigor 1900-01-01). Subsídio por cessação de atividade profissional:
360 days with registered pay in the 48 months before the cessation, ceased during the emergency / calamity. -/
def professionalCessationEligible (daysIn48m : Nat) (ceasedDuringEmergency generalEligible : Bool) : Bool :=
  generalEligible || (ceasedDuringEmergency && decide (360 ≤ daysIn48m))

/-- Source: Lei 27-A/2020 [decreto] art. 20 n.º 5 (vigor 1900-01-01). Literal reading: the application period of `p`
days counts from the law's entry into force for everyone. -/
def timelyLiteral (p : Nat) (request : Date) : Bool :=
  decide (request.toDays ≤ entryIntoForce.toDays + p)

/-- Source: Lei 27-A/2020 [decreto] art. 20 n.º 5 (vigor 1900-01-01). Protective reading: the period counts from the
later of entry into force and the cessation. -/
def timelyProtective (p : Nat) (cessation request : Date) : Bool :=
  decide (request.toDays ≤ max entryIntoForce.toDays cessation.toDays + p)

/-- Finding that depends on the reading: if art. 20 n.º 5 applies to every beneficiary, a cessation
more than `p` days after entry into force leaves no timely date on or after the cessation, whatever
the period `p`. No defect if n.º 5 only covers the cessations before the law. -/
theorem art20_literal_expires_before_cessation (p : Nat) (cessation request : Date)
    (hc : entryIntoForce.toDays + p < cessation.toDays) (hr : cessation.toDays ≤ request.toDays) :
    timelyLiteral p request = false := by
  simp [timelyLiteral]; omega

/-- The two readings of art. 20 n.º 5 differ for every cessation more than `p` days after the entry
into force: a request on the same day is timely only under the second one. -/
theorem art20_readings_differ (p : Nat) (cessation : Date)
    (hc : entryIntoForce.toDays + p < cessation.toDays) :
    timelyProtective p cessation cessation = true ∧ timelyLiteral p cessation = false := by
  constructor
  · simp [timelyProtective]; omega
  · exact art20_literal_expires_before_cessation p cessation cessation hc (Nat.le_refl _)

theorem n1_boundaries :
    unemploymentEligible 179 true false = false ∧ unemploymentEligible 180 true false = true ∧
    unemploymentEligible 360 true false = true ∧ unemploymentEligible 361 true false = false := by decide

/-! ## Art. 21 — bank solidarity surcharge in 2020 and 2021 -/

/-- Semester of the accounts that sets the base (year, half). -/
def referenceSemester (dueYear : Nat) : Option (Nat × Nat) :=
  if dueYear == 2020 then some (2020, 1) else if dueYear == 2021 then some (2020, 2) else none

/-- Source: Lei 27-A/2020 [decreto] art. 21 n.º 1 a), n.º 2 (vigor 1900-01-01). Base: semester average of the six
month-end balances, from the published H1 2020 (surcharge due in 2020) or H2 2020 accounts (due in 2021), or, if
unpublished, as communicated by the taxpayer by 15 December. Average floored to the cent. -/
def surchargeBase (published : Bool) (publishedBalances communicatedBalances : List Cents) : Cents :=
  let bs := if published then publishedBalances else communicatedBalances
  bs.foldl (· + ·) 0 / 6

/-- Source: Lei 27-A/2020 [decreto] art. 21 n.º 1 b)-c) (vigor 1900-01-01). Self-assessment declaration and payment
by 15 December of 2020 and 2021 respectively. -/
def surchargeDeadline (dueYear : Nat) : Option Date :=
  if dueYear == 2020 || dueYear == 2021 then some ⟨dueYear, 12, 15⟩ else none

/-- Source: Lei 27-A/2020 [decreto] art. 21 n.º 3 (vigor 1900-01-01). Without self-assessment, AT assesses on the
information it holds. -/
def assessedBase (selfAssessed : Bool) (declaredBase atBase : Cents) : Cents :=
  if selfAssessed then declaredBase else atBase

/-- Source: Lei 27-A/2020 [decreto] art. 21 n.º 4 (vigor 1900-01-01). Days of juros de mora: they run immediately from
the end of the deadline (0 if paid on time); coercive collection follows under the CPPT. -/
def surchargeMoraDays (dueYear : Nat) (paid : Date) : Nat :=
  match surchargeDeadline dueYear with
  | some d => paid.toDays - d.toDays
  | none => 0

example : surchargeMoraDays 2020 ⟨2020, 12, 15⟩ = 0 ∧ surchargeMoraDays 2021 ⟨2022, 1, 14⟩ = 30 := by decide

/-! ## Annex IV — transfer of losses on acquiring firms in difficulty -/

/-- Source: Lei 27-A/2020 [anexo4] art. 1 (vigor 1900-01-01). The regime covers acquisitions up to 31 December 2020
of holdings in firms in difficulty. -/
def annex4Covered (acquisition : Date) (targetInDifficulty : Bool) : Bool :=
  targetInDifficulty && decide (acquisition ≤ ⟨2020, 12, 31⟩)

/-- Conditions of annex IV art. 4 n.º 1 and n.º 3. -/
structure Annex4Conds where
  targetSME : Bool                 -- a)
  difficulty2019 : Bool            -- b) firm in difficulty in 2019 (Communication 2014/C 249/01, n.º 2)
  difficulty2020 : Bool            -- b) firm in difficulty in 2020
  directPct : Rate                 -- c) voting capital held directly (milli-percent)
  indirectPct : Rate               -- c) voting capital held indirectly
  allGeneralRegime : Bool          -- d)
  noDistribution3y : Bool          -- e)
  heldUninterrupted3y : Bool       -- f)
  noCollectiveDismissal3y : Bool   -- g)
  abusive : Bool                   -- n.º 3 anti-abuse clause
  deriving Repr

/-- Source: Lei 27-A/2020 [anexo4] art. 4 n.ºs 1, 3 (vigor 1900-01-01). All conditions a)-g) and no abusive
arrangement; c) asks for a majority of voting capital, direct or indirect. -/
def annex4Eligible (c : Annex4Conds) : Bool :=
  c.targetSME && !c.difficulty2019 && c.difficulty2020 && decide (c.directPct + c.indirectPct > 50000) &&
  c.allGeneralRegime && c.noDistribution3y && c.heldUninterrupted3y && c.noCollectiveDismissal3y && !c.abusive

/-- Source: Lei 27-A/2020 [anexo4] art. 3 n.º 1, n.º 1 b) (vigor 1900-01-01). Losses transferable in a period: the
target's losses times the average *direct* holding of that period (floored to the cent). -/
def transferableLosses (targetLosses : Cents) (avgDirectPct : Rate) : Cents := max targetLosses 0 * avgDirectPct / 100000

/-- Source: Lei 27-A/2020 [anexo4] art. 3 n.º 1 a), n.ºs 2-3 (vigor 1900-01-01). Deduction in one period: within the
carry-forward period (CIRC art. 52 n.º 1, `none` = no limit), only with the declarations and consent of n.ºs 2-3,
at most 50 % of the acquirer's taxable profit. -/
def annex4Deduction (eligible declared consent : Bool) (periodsElapsed : Nat) (carryLimit : Option Nat)
    (pool lt : Cents) : Cents :=
  let inTime := match carryLimit with | some k => decide (periodsElapsed ≤ k) | none => true
  if eligible && declared && consent && inTime && decide (0 < lt) then min (max pool 0) (lt / 2) else 0

/-- The 50 % cap of art. 3 a) always satisfies the CIRC art. 52 n.º 2 cap of the current DB text. -/
theorem annex4_cap_within_circ52 (e d c : Bool) (n : Nat) (k : Option Nat) (pool lt : Cents) :
    annex4Deduction e d c n k pool lt ≤ max (Law.IRC.Base.lossCap lt) 0 := by
  unfold annex4Deduction Law.IRC.Base.lossCap
  simp only [Cents] at *
  split <;> omega

/-- A purely indirect majority holder meets art. 4 c) but transfers nothing under art. 3 b). -/
theorem annex4_indirect_only_zero (losses : Cents) : transferableLosses losses 0 = 0 := by
  simp [transferableLosses]

/-- Source: Lei 27-A/2020 [anexo4] art. 4 n.º 4 (vigor 1900-01-01). In abusive cases the additional assessments are
increased by 15 % (exact, 10⁻⁵ cent). -/
def annex4AbuseAssessment (abusive : Bool) (additionalTax : Cents) : Int :=
  if abusive then scaled additionalTax 115000 else 0

/-! ## Annex V — CFEI II -/

/-- Source: Lei 27-A/2020 [anexo5] art. 2 (vigor 1900-01-01). IRC taxpayers with a commercial, industrial or
agricultural main activity, organised accounts, no indirect methods, regular tax status and no collective /
extinction dismissals for three years. -/
def cfeiEligible (mainActivityQualifies organisedAccounts indirectMethods taxRegular noDismissals3y : Bool) : Bool :=
  mainActivityQualifies && organisedAccounts && !indirectMethods && taxRegular && noDismissals3y

/-- End of the 12th month after the start month (annex V art. 3 n.º 4 reading). -/
def endOfTwelfthMonthAfter (start : Date) : Date :=
  ⟨start.y + 1, start.m, Date.daysInMonth (start.y + 1) start.m⟩

/-- Source: Lei 27-A/2020 [anexo5] art. 3 n.ºs 1, 4 (vigor 1900-01-01). Expense window: 1-7-2020 to 30-6-2021; for a
non-calendar period starting after 1-7-2020, from its start to the end of the 12th following month. -/
def inExpenseWindow (nonCalendarStart : Option Date) (spent : Date) : Bool :=
  match nonCalendarStart with
  | some s =>
    if (⟨2020, 7, 1⟩ : Date) < s then decide (s ≤ spent ∧ spent ≤ endOfTwelfthMonthAfter s)
    else decide ((⟨2020, 7, 1⟩ : Date) ≤ spent ∧ spent ≤ ⟨2021, 6, 30⟩)
  | none => decide ((⟨2020, 7, 1⟩ : Date) ≤ spent ∧ spent ≤ ⟨2021, 6, 30⟩)

/-- Source: Lei 27-A/2020 [anexo5] art. 3 n.º 2 (vigor 1900-01-01). Cumulative cap of eligible expenses per taxpayer:
5 000 000 €. -/
def cfeiExpenseCap : Cents := 500000000

/-- Source: Lei 27-A/2020 [anexo5] art. 3 n.º 1 (vigor 1900-01-01). Credit: 20 % of eligible expenses (capped),
floored to the cent. -/
def cfeiCredit (eligibleExpenses : Cents) : Cents := min (max eligibleExpenses 0) cfeiExpenseCap * 20 / 100

/-- Source: Lei 27-A/2020 [anexo5] art. 3 n.ºs 3, 6 (vigor 1900-01-01). Deduction in a period: up to 70 % of the
coleta; the unused part carries to the five following periods (`periodIdx` 0 = first period, 1-5 = carry-forward).
Returns (deduction, remaining credit). -/
def cfeiDeduct (credit coleta : Cents) (periodIdx : Nat) : Cents × Cents :=
  if periodIdx ≤ 5 then
    let d := min (max credit 0) (max coleta 0 * 70 / 100)
    (d, max credit 0 - d)
  else (0, max credit 0)

/-- Source: Lei 27-A/2020 [anexo5] art. 3 n.º 5 (vigor 1900-01-01). RETGS: the deduction is limited to 70 % of the
group coleta and, per company, to 70 % of the coleta it would have had alone. -/
def cfeiGroupDeduct (credit groupColeta standaloneColeta : Cents) : Cents :=
  min (max credit 0) (min (max groupColeta 0 * 70 / 100) (max standaloneColeta 0 * 70 / 100))

theorem cfeiCredit_max (x : Cents) : cfeiCredit x ≤ 100000000 := by
  simp only [cfeiCredit, cfeiExpenseCap, Cents] at *; omega

theorem cfeiDeduct_bound (c col : Cents) (i : Nat) :
    (cfeiDeduct c col i).1 ≤ max col 0 * 70 / 100 ∧
    (cfeiDeduct c col i).1 + (cfeiDeduct c col i).2 = max c 0 := by
  by_cases h : i ≤ 5 <;> simp only [cfeiDeduct, h, if_true, if_false, Cents] at * <;> omega

/-- A non-calendar period starting 2020-10-01 may count expenses up to 2021-10-31, beyond the 30-6-2021 end. -/
example : inExpenseWindow (some ⟨2020, 10, 1⟩) ⟨2021, 10, 31⟩ = true ∧
    inExpenseWindow none ⟨2021, 10, 31⟩ = false := by decide

/-- Kinds of asset for annex V art. 4. -/
inductive AssetKind | tangible | biological | intangible | land
  deriving DecidableEq, Repr

/-- Facts on one investment expense (annex V art. 4). -/
structure Expense where
  kind : AssetKind
  newCondition : Bool              -- n.º 1 acquired new
  consumable : Bool                -- n.º 1 (biological)
  inUseByEnd : Bool                -- n.º 1 in use by the end of the first period starting on/after 2021-01-01
  amortisable : Bool               -- n.º 2 intangible subject to depreciation
  advanceOrTransfer : Bool         -- n.ºs 3-4 advances / transfers from investments in progress
  personalUseExcluded : Bool       -- n.º 5 a)-c) (with their own exceptions)
  concessionOrPPP : Bool           -- n.º 6
  relatedParty : Bool              -- n.º 7 (CIRC art. 63 n.º 4)
  deriving Repr

/-- Source: Lei 27-A/2020 [anexo5] art. 4 n.ºs 1-8 (vigor 1900-01-01). Eligibility of one expense: new, non-consumable
tangible / biological assets in use in time, or amortisable intangibles not from related parties; never land
(n.º 8: not new), advances, transfers, personal-use assets or concession / PPP assets. -/
def expenseEligible (e : Expense) : Bool :=
  let base := match e.kind with
    | .tangible => e.newCondition && e.inUseByEnd
    | .biological => e.newCondition && !e.consumable && e.inUseByEnd
    | .intangible => e.amortisable && !e.relatedParty
    | .land => false
  base && !e.advanceOrTransfer && !e.personalUseExcluded && !e.concessionOrPPP

/-- Source: Lei 27-A/2020 [anexo5] art. 4 n.º 9 (vigor 1900-01-01). Holding requirement: five years or, if shorter,
the minimum useful life (DR 25/2009), or until physical scrapping / dismantling / abandonment (CIRC art. 31-B). -/
def holdingMet (yearsHeld minUsefulLife : Nat) (scrapped : Bool) : Bool :=
  scrapped || decide (yearsHeld ≥ min 5 minUsefulLife)

theorem land_never_eligible (e : Expense) (h : e.kind = .land) : expenseEligible e = false := by
  simp [expenseEligible, h]

end Law.Acts.Lei_27_A_2020.P007
