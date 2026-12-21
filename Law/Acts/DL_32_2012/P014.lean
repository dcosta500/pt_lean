import Law.Common

/-!
# DL 32/2012 (execução do Orçamento do Estado para 2012), batch 014

## Articles formalized
* [decreto] 70: IGFSS reporting deadlines: monthly execution by day 18 of the following month (b)), quarterly execution
  and annual forecast by the end of the month after the quarter (c), d)), public-debt data under Reg. 3605/93 by
  31 January and 31 July (e)), debt and assets under Reg. 1222/2004 by the end of the month after the quarter (f)).
* [decreto] 71: 15 % retention on the appropriation / State-budget transfer in the month after the breach (n.º 1 a)),
  blocking of processes addressed to DGO (n.º 1 b)), exclusion of fixed and permanent remuneration (n.º 2),
  restitution in the month after the information is provided (n.º 3).
* [decreto] 74: IFAP's Operações Específicas do Tesouro for public storage, capped at 15 000 000 €, regularised on sale
  of the goods or on European reimbursement.
* [decreto] 82: «pagamentos em atraso» (contas a pagar unpaid more than 90 days after the due date), «compromissos
  plurianuais» (payments in more than one economic year), «fundos disponíveis» as the sum of items a)–f) not yet
  committed or spent.
* [decreto] 87: cap of 75 % of the two-year homologous average (net of one-off revenue) on the own-revenue forecast for
  entities with arrears on 31-12-2011 (n.º 1), ending when arrears end (n.º 2); exclusion of the forecast for entities
  in breach of art. 86 (n.º 3), until arrears return to the pre-breach value (n.º 4).

## Modelling choices
* Rates in milli-percent (`Rate`), money in cents. Retention and cap amounts are exact (units of 10⁻⁵ cent); the
  statute does not round.
* Art. 70 a) only points to art. 64 (not read, not encoded). The "suporte a definir pela DGO" is left out.
* Art. 71 n.º 1: the base of the 15 % is the appropriation or transfer net of the n.º 2 remuneration share. Whether
  the information was provided is an input; the retention happens in the month after the breach.
* Art. 82 n.º 5: "mais de 90 dias posteriormente à data de vencimento" read as strictly more than 90 days, i.e. day
  91 after the due date is the first day of arrears (`arrears_cliff`). Whether a liability is "certo, líquido e
  exigível" is an input.
* Art. 87 n.º 1: "deduzida" (feminine) is read as attaching to "média da receita", so the cap is 75 % × (average −
  one-off revenue). The other grammatical reading (75 % × average − one-off) gives a strictly lower cap whenever there
  is one-off revenue (`readings_differ`). Art. 86 is not read: breaching it is a `Bool` input. n.º 4 "retomem o valor
  ... anterior" read as arrears back at or below the pre-breach value.

## Findings
* Art. 71 n.º 3: «Os montantes a que se refere o número anterior são repostos no mês seguinte, após
  a prestação da informação cujo incumprimento determinou a retenção prevista no número anterior».
  Only the wrong reference is claimed: n.º 2 has no retention, only the amounts for «remunerações
  certas e permanentes» that are left out of it. That the 15 % is never restored is not claimed: the
  only retention of the article is that of n.º 1 a), and that is the one that n.º 3 restores
  (`restitutionIntended`). `literal_restitution_is_zero` and `readings_restitution_differ` only show
  what the reference to the letter would change.

## Left out
* [decreto] 72 (report to the Assembleia by end of June 2012) is triaged `superseded`.
* Art. 82 n.º 1, 3, 4 (compromissos, passivos, contas a pagar) are accounting definitions with no decidable threshold;
  they appear only as inputs.
-/

namespace Law.Acts.DL_32_2012.P014

open Law

/-! ## Art. 70: reporting deadlines -/

/-- Last day of month `m` of year `y`. -/
def lastDay (y m : Nat) : Date := ⟨y, m, Date.daysInMonth y m⟩

/-- Month following `(y, m)`. -/
def nextMonth (y m : Nat) : Nat × Nat := if m = 12 then (y + 1, 1) else (y, m + 1)

/-- Source: DL 32/2012 [decreto] art. 70 b) (vigor 1900-01-01). Monthly budget execution for month `(y, m)` is due by
day 18 of the following month. -/
def monthlyDeadline (y m : Nat) : Date :=
  let n := nextMonth y m
  ⟨n.1, n.2, 18⟩

/-- Source: DL 32/2012 [decreto] art. 70 c), d), f) (vigor 1900-01-01). Quarterly execution, annual forecast and
Reg. 1222/2004 debt data for quarter `q` (1–4) of year `y` are due by the end of the month after the quarter. -/
def quarterlyDeadline (y q : Nat) : Date :=
  let n := nextMonth y (3 * q)
  lastDay n.1 n.2

/-- Source: DL 32/2012 [decreto] art. 70 e) (vigor 1900-01-01). Reg. 3605/93 debt and asset data are due by
31 January and 31 July of each year. -/
def debtDataDeadlines (y : Nat) : List Date := [⟨y, 1, 31⟩, ⟨y, 7, 31⟩]

/-- The monthly report for the last month of a quarter is always due before the quarterly report. -/
theorem monthly_before_quarterly (y q : Nat) (hq : 1 ≤ q ∧ q ≤ 4) :
    monthlyDeadline y (3 * q) < quarterlyDeadline y q := by
  obtain ⟨h1, h4⟩ := hq
  have : q = 1 ∨ q = 2 ∨ q = 3 ∨ q = 4 := by omega
  rcases this with rfl | rfl | rfl | rfl <;> show Date.key _ < Date.key _ <;>
    simp [monthlyDeadline, quarterlyDeadline, nextMonth, lastDay, Date.daysInMonth, Date.key]

/-- The e) deadlines coincide with the quarterly deadlines of Q4 of the previous year and Q2. -/
theorem debtData_coincide_quarterly (y : Nat) :
    debtDataDeadlines (y + 1) = [quarterlyDeadline y 4, quarterlyDeadline (y + 1) 2] := by
  simp [debtDataDeadlines, quarterlyDeadline, nextMonth, lastDay, Date.daysInMonth]

/-! ## Art. 71: consequences of breaching the information duties -/

/-- Source: DL 32/2012 [decreto] art. 71 n.º 1 a) (vigor 1900-01-01). Retention rate: 15 %. -/
def retentionRate : Rate := 15000

/-- Situation of an entity under art. 71. -/
structure Breach where
  /-- Appropriation, or State-budget transfer, subsidy or advance, for the month after the breach. -/
  appropriation : Cents
  /-- Part of it meant for fixed and permanent remuneration (n.º 2). -/
  remuneration : Cents
  /-- The entity breached a chapter VI information duty. -/
  breached : Bool

/-- Source: DL 32/2012 [decreto] art. 71 n.º 1 a), n.º 2 (vigor 1900-01-01). Amount retained in the month after the
breach: 15 % of the appropriation net of fixed and permanent remuneration (units of 10⁻⁵ cent). -/
def retained (b : Breach) : Int :=
  if b.breached then scaled (max 0 (b.appropriation - b.remuneration)) retentionRate else 0

/-- Source: DL 32/2012 [decreto] art. 71 n.º 1 b) (vigor 1900-01-01). Processes addressed to DGO by a breaching
entity are not processed. -/
def dgoProcessesBlocked (b : Breach) : Bool := b.breached

/-- Source: DL 32/2012 [decreto] art. 71 n.º 3 (vigor 1900-01-01). The amounts retained under n.º 1,
the only retention of the article, are restored in the month after the information is provided. -/
def restitutionIntended (b : Breach) (informationProvided : Bool) : Int :=
  if informationProvided then retained b else 0

/-- Source: DL 32/2012 [decreto] art. 71 n.º 2 (vigor 1900-01-01). Part of the retention that falls on the n.º 2
remuneration amounts: none, since n.º 2 excludes them. -/
def retainedOnRemuneration (_b : Breach) : Int := 0

/-- Source: DL 32/2012 [decreto] art. 71 n.º 3 (vigor 1900-01-01). The reference to the letter: only
what was retained on the n.º 2 remuneration amounts is restored. Not claimed as the law: see
`restitutionIntended`. -/
def restitutionLiteral (b : Breach) (informationProvided : Bool) : Int :=
  if informationProvided then retainedOnRemuneration b else 0

/-- The remuneration share is never touched by the retention. -/
theorem retained_le_net (b : Breach) (h : b.remuneration ≤ b.appropriation) :
    retained b ≤ (b.appropriation - b.remuneration) * 15000 := by
  simp only [Cents] at *
  unfold retained scaled retentionRate
  split <;> omega

/-- Finding (wrong reference only): with the reference of n.º 3 to n.º 2, nothing would be restored,
because n.º 2 has no retention. That the amounts are never restored is not claimed. -/
theorem literal_restitution_is_zero (b : Breach) (p : Bool) : restitutionLiteral b p = 0 := by
  unfold restitutionLiteral retainedOnRemuneration; split <;> rfl

/-- The reference to n.º 2 and one to n.º 1 differ for every breaching entity with a positive
non-remuneration appropriation that then provides the information. -/
theorem readings_restitution_differ (b : Breach) (hb : b.breached = true)
    (hpos : b.remuneration < b.appropriation) :
    restitutionIntended b true ≠ restitutionLiteral b true := by
  simp only [Cents] at *
  rw [literal_restitution_is_zero]
  simp [restitutionIntended, retained, hb, scaled, retentionRate]
  omega

/-! ## Art. 74: IFAP market intervention -/

/-- Source: DL 32/2012 [decreto] art. 74 n.º 1 (vigor 1900-01-01). Ceiling on the OET: 15 000 000 €. -/
def ifapOetCeiling : Cents := 1500000000

/-- Source: DL 32/2012 [decreto] art. 74 n.º 1 (vigor 1900-01-01). An OET is authorised if it finances purchases from
public-storage market intervention and the total stays within the ceiling. -/
def ifapOetAuthorised (forPublicStorage : Bool) (totalAmount : Cents) : Bool :=
  forPublicStorage && decide (totalAmount ≤ ifapOetCeiling)

/-- Source: DL 32/2012 [decreto] art. 74 n.º 2 (vigor 1900-01-01). Regularisation is due on sale of the goods, or on
European reimbursement where applicable. -/
def ifapOetMustRegularise (goodsSold euReimbursed euApplicable : Bool) : Bool :=
  goodsSold || (euApplicable && euReimbursed)

/-! ## Art. 82: definitions -/

/-- Source: DL 32/2012 [decreto] art. 82 n.º 5 (vigor 1900-01-01). A conta a pagar is in arrears when it remains
unpaid more than 90 days after the agreed due date. -/
def inArrears (isContaAPagar unpaid : Bool) (due today : Date) : Bool :=
  isContaAPagar && unpaid && decide (due.toDays + 90 < today.toDays)

/-- Arrears depend only on the day count: day 90 after the due date is not arrears, day 91 is. -/
theorem arrears_cliff (due today : Date) :
    (today.toDays = due.toDays + 90 → inArrears true true due today = false) ∧
    (today.toDays = due.toDays + 91 → inArrears true true due today = true) := by
  constructor <;> intro h <;> simp [inArrears, h]

/-- Source: DL 32/2012 [decreto] art. 82 n.º 2 (vigor 1900-01-01). A commitment is multi-year when it requires
payments in more than one economic year (given the list of years with payments). -/
def multiYear (paymentYears : List Nat) : Bool := paymentYears.eraseDups.length > 1

/-- Inputs to «fundos disponíveis», each already net of what was committed or spent. -/
structure FundsInputs where
  /-- a) corrected appropriation net of cativos, next three months. -/
  appropriationNet : Cents
  /-- b) State-budget transfers or subsidies, next three months. -/
  stateTransfers : Cents
  /-- c) own revenue collected or received as advance. -/
  ownRevenueCollected : Cents
  /-- d) forecast of own revenue to collect in the next three months. -/
  ownRevenueForecast : Cents
  /-- e) proceeds of loans contracted under the law. -/
  loanProceeds : Cents
  /-- f) other amounts authorised under art. 83. -/
  otherAuthorised : Cents

/-- Source: DL 32/2012 [decreto] art. 82 n.º 6 (vigor 1900-01-01). Fundos disponíveis: sum of items a)–f), with the d)
forecast as allowed (art. 87 may cap or exclude it). -/
def fundosDisponiveis (f : FundsInputs) (forecastAllowed : Cents) : Cents :=
  f.appropriationNet + f.stateTransfers + f.ownRevenueCollected + forecastAllowed + f.loanProceeds +
    f.otherAuthorised

/-! ## Art. 87: entities with arrears -/

/-- Source: DL 32/2012 [decreto] art. 87 n.º 1 (vigor 1900-01-01). Cap rate on the own-revenue forecast: 75 %. -/
def forecastCapRate : Rate := 75000

/-- Situation of an entity under art. 87. -/
structure Art87 where
  /-- Had arrears on 31 December 2011. -/
  arrearsOn20111231 : Bool
  /-- Still has arrears (n.º 2). -/
  hasArrearsNow : Bool
  /-- Effective revenue collected in the homologous periods of the last two years. -/
  homologous1 : Cents
  homologous2 : Cents
  /-- One-off or extraordinary revenue to deduct. -/
  oneOff : Cents
  /-- Breached art. 86 (n.º 3). -/
  breachedArt86 : Bool
  /-- Arrears before the breach, and now (n.º 4). -/
  arrearsBeforeBreach : Cents
  arrearsCurrent : Cents

/-- Source: DL 32/2012 [decreto] art. 87 n.º 1 (vigor 1900-01-01). Cap, ×100000 to stay exact:
75 % × (average of the two homologous periods − one-off revenue); the average is (h1 + h2) / 2. -/
def capScaled (e : Art87) : Int := (e.homologous1 + e.homologous2 - 2 * e.oneOff) * forecastCapRate / 2

/-- Alternative reading of n.º 1: 75 % of the average, minus the one-off revenue (×100000). -/
def capScaledAlt (e : Art87) : Int :=
  (e.homologous1 + e.homologous2) * forecastCapRate / 2 - e.oneOff * 100000

/-- Source: DL 32/2012 [decreto] art. 87 n.º 1, n.º 2 (vigor 1900-01-01). The cap applies to entities with arrears on
31-12-2011 while they still have arrears. -/
def capApplies (e : Art87) : Bool := e.arrearsOn20111231 && e.hasArrearsNow

/-- Source: DL 32/2012 [decreto] art. 87 n.º 3, n.º 4 (vigor 1900-01-01). The forecast is excluded for entities that
breached art. 86, until arrears return to the pre-breach value. -/
def forecastExcluded (e : Art87) : Bool :=
  e.breachedArt86 && decide (e.arrearsBeforeBreach < e.arrearsCurrent)

/-- Source: DL 32/2012 [decreto] art. 87 (vigor 1900-01-01), art. 82 n.º 6 d). Forecast usable in fundos
disponíveis, ×100000 (exact). -/
def allowedForecastScaled (e : Art87) (forecast : Cents) : Int :=
  if forecastExcluded e then 0
  else if capApplies e then min (forecast * 100000) (max 0 (capScaled e))
  else forecast * 100000

/-- The usable forecast never exceeds the entity's own forecast (for a non-negative forecast). -/
theorem allowed_le_forecast (e : Art87) (fc : Cents) (h : 0 ≤ fc) :
    allowedForecastScaled e fc ≤ fc * 100000 := by
  simp only [Cents] at *
  unfold allowedForecastScaled
  split
  · omega
  · split <;> omega

/-- The two readings of "deduzida" differ: with any one-off revenue the alternative reading gives a strictly lower
cap (by 25 % of the one-off amount). -/
theorem readings_differ (e : Art87) (h : 0 < e.oneOff) : capScaledAlt e < capScaled e := by
  simp only [Cents] at *
  unfold capScaledAlt capScaled forecastCapRate
  omega

/-- An entity that cleared its arrears and is not in breach of art. 86 uses its full forecast. -/
theorem cleared_full_forecast (e : Art87) (fc : Cents) (h1 : e.hasArrearsNow = false)
    (h2 : e.breachedArt86 = false) : allowedForecastScaled e fc = fc * 100000 := by
  simp [allowedForecastScaled, forecastExcluded, capApplies, h1, h2]

end Law.Acts.DL_32_2012.P014
