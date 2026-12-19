import Law.Common

/-!
# DL 165/1985 — technical-financial support of the IEFP to vocational training in cooperation (batch 007)

Articles formalized:
* art. 6: cumulative eligibility conditions a)–c) and the ministerial waiver of b)–c) under a regularisation plan;
* art. 7: required elements of the application (n.º 1) and the 15 June deadline of the year before execution (n.º 2);
* art. 8: appraisal by 20 July, decision within 30 days of the proposal (n.º 1); n.º 2 criteria kept as judgment;
* art. 9: decision within 30 days of the proposal (n.º 1); typified agreements within 15 days of the decision (n.º 2);
* art. 17 n.º 2: IEFP share in a protocol centre's budget capped at 95 % of current and 100 % of capital expenditure;
* art. 22: subsidy rates 45/60/75 %, the exceptional regime above 75 %, the two tranches and the 120-day report;
* art. 23 n.º 1: investment loans repayable in no more than 6 years;
* art. 26: denunciation with 3 months' notice and acceleration of loans when the grounds do not justify it;
* art. 27: the two coima frames (escudos);
* art. 31: 15 May deadline for the IEFP's annual guidelines, priorities and amounts for the following year.

Triaged: art. 33 (transitional calendar for 1985 and 1986 only).

Modelling choices and readings:
* Dates use `Law.Date`; day-counts use `Date.toDays`. The calendar of arts. 7, 8, 9 and 31 is stated for a generic
  execution year `Y`: art. 7 n.º 2 places the application in year `Y - 1`; art. 8 n.º 1 "Até 20 de Julho" and art. 31
  "Até ao dia 15 de Maio de cada ano" (for "o ano seguinte") are read in the same year `Y - 1`.
* Art. 8 n.º 1 and art. 9 n.º 1 both give the decision 30 days counted from the IEFP proposal; they are encoded once
  (`decisionDeadline`) and coincide (note, not a finding).
* Judgment conditions (art. 6 n.º 1 a) "capacidade e idoneidade", art. 22 n.º 1 priorities and the IEFP's funds,
  art. 22 n.º 3 exceptional cases, art. 26 n.º 2 "fundamentos ... justificativos") are `Bool` inputs.
* Art. 22 n.º 3 lists three situations "designadamente": they are sufficient, not necessary, for the exceptional regime.
  The text sets no ceiling above 75 %; none is imposed here.
* Art. 22 n.º 4: the first tranche is read as 50 % of the approved subsidy, kept exact (half-cents not rounded): we
  give the first tranche as `total / 2` in cents and the remainder as `total - total / 2`, so the two always add up.
* Art. 26 n.º 1: "3 meses" are calendar months, with the day clamped to the end of the target month (`addMonths`).
* Art. 27: amounts kept in escudos as written; the DB text gives no euro conversion.

Notes (not findings):
* Art. 22 n.º 3 lets exceptional subsidies cover investment in installations and equipment, while art. 23 n.º 1 says such
  investment "serão objecto de apoio financeiro através de empréstimos". Read as general rule (art. 23) and exception
  (art. 22 n.º 3); theorem `exceptional_may_include_investment` shows the exception is the only route to a subsidy.
* Art. 22 n.º 1 measures the subsidy on "despesas de funcionamento efectivas", but n.º 4 a) pays 50 % at approval,
  before actual expenses are known; the formalization pays 50 % of the approved amount.

Left out: art. 7 n.º 1 c)–d) content of the forms (only presence is checked), art. 8 n.º 2 criteria (pure judgment),
art. 17 n.º 1 and n.º 3 (left to each protocol), art. 23 n.º 2 (free cession, no decidable condition).
-/

namespace Law.Acts.DL_165_1985.P007

open Law

/-! ## Art. 6 — eligibility -/

/-- Inputs for art. 6. -/
structure Applicant where
  /-- a) "capacidade e idoneidade" (judgment). -/
  capableAndSuitable : Bool
  /-- b) obligations under prior MTSS support in the last 3 years fulfilled (reports and accounts). -/
  priorObligationsMet3y : Bool
  /-- c) no debts to the State, IEFP, Fundo de Desemprego or Segurança Social. -/
  noDebts : Bool
  /-- n.º 2: ministerial despacho waiving b) and c). -/
  ministerialWaiver : Bool
  /-- n.º 2: the applicant agreed a plan to regularise those obligations. -/
  regularisationPlan : Bool
  deriving DecidableEq, Repr

/-- Source: DL 165/1985 [corpo] art. 6 n.º 1 (vigor 1900-01-01). Conditions a)–c) are cumulative; n.º 2 lets a
ministerial despacho waive b) and c) only when a regularisation plan is agreed. -/
def eligible (a : Applicant) : Bool :=
  let waived := a.ministerialWaiver && a.regularisationPlan
  a.capableAndSuitable && (a.priorObligationsMet3y || waived) && (a.noDebts || waived)

/-- Condition a) can never be waived. -/
theorem capability_not_waivable (a : Applicant) (h : a.capableAndSuitable = false) : eligible a = false := by
  simp [eligible, h]

/-- A despacho without a regularisation plan does not cure a failure of b) or c). -/
theorem waiver_needs_plan (a : Applicant) (hp : a.regularisationPlan = false)
    (h : a.priorObligationsMet3y = false ∨ a.noDebts = false) : eligible a = false := by
  rcases h with h | h <;> simp [eligible, hp, h]

/-! ## Arts. 7, 8, 9, 31 — the annual calendar -/

/-- Source: DL 165/1985 [corpo] art. 7 n.º 1 (vigor 1985-05-16). The application must expressly mention a) identity
and legal nature, b) the programme(s), c) the characterisation of the action and d) the IEFP forms filled in. -/
structure Application where
  identification : Bool
  programmes : Bool
  actionDescription : Bool
  formsFilled : Bool
  deriving DecidableEq, Repr

/-- Source: DL 165/1985 [corpo] art. 7 n.º 1 (vigor 1985-05-16). All four elements a)–d) are required. -/
def applicationComplete (a : Application) : Bool :=
  a.identification && a.programmes && a.actionDescription && a.formsFilled

/-- Source: DL 165/1985 [corpo] art. 7 n.º 2 (vigor 1985-05-16). Applications for programmes starting in year `Y`
are due by 15 June of year `Y - 1`. -/
def applicationDeadline (Y : Nat) : Date := ⟨Y - 1, 6, 15⟩

/-- Source: DL 165/1985 [corpo] art. 7 n.º 2 (vigor 1985-05-16). Timely and complete application. -/
def applicationAdmissible (Y : Nat) (filed : Date) (a : Application) : Bool :=
  applicationComplete a && decide (filed ≤ applicationDeadline Y)

/-- Source: DL 165/1985 [corpo] art. 31 (vigor 1900-01-01). By 15 May of each year the IEFP fixes and publishes the
guidelines, priority levels and global and per-programme amounts for the following year `Y`. -/
def guidelinesDeadline (Y : Nat) : Date := ⟨Y - 1, 5, 15⟩

/-- Source: DL 165/1985 [corpo] art. 8 n.º 1 (vigor 1900-01-01). By 20 July the IEFP appraises the applications and
draws up a reasoned proposal. -/
def appraisalDeadline (Y : Nat) : Date := ⟨Y - 1, 7, 20⟩

/-- Source: DL 165/1985 [corpo] art. 9 n.º 1 (vigor 1900-01-01). The decision is due within 30 days of the proposal
(also art. 8 n.º 1 "no prazo de 30 dias"); as a day number. -/
def decisionDeadline (proposal : Date) : Nat := proposal.toDays + 30

/-- Source: DL 165/1985 [corpo] art. 9 n.º 2 (vigor 1900-01-01). Typified agreements are signed within 15 days of the
decision; as a day number. -/
def agreementDeadline (decision : Date) : Nat := decision.toDays + 15

/-- For every execution year, the guidelines (art. 31) come strictly before the application deadline (art. 7),
which comes strictly before the appraisal deadline (art. 8): the calendar is coherent. -/
theorem calendar_ordered (Y : Nat) :
    guidelinesDeadline Y < applicationDeadline Y ∧ applicationDeadline Y < appraisalDeadline Y := by
  refine ⟨?_, ?_⟩ <;> show Date.key _ < Date.key _ <;>
    simp only [guidelinesDeadline, applicationDeadline, appraisalDeadline, Date.key] <;> omega

/-- Applicants always get exactly 31 days between publication of the priorities and the application deadline. -/
theorem guidelines_to_application_days (Y : Nat) :
    (applicationDeadline Y).toDays = (guidelinesDeadline Y).toDays + 31 := by
  simp only [applicationDeadline, guidelinesDeadline, Date.toDays]
  simp

/-- With the proposal on the last day allowed, the latest
decision is due 35 + 30 = 65 days after the application deadline (and the agreement 15 days later), every year. -/
theorem latest_cycle_days (Y : Nat) :
    decisionDeadline (appraisalDeadline Y) = (applicationDeadline Y).toDays + 65 := by
  simp only [decisionDeadline, appraisalDeadline, applicationDeadline, Date.toDays]
  simp

/-! ## Art. 17 — IEFP share in protocol centres -/

/-- Source: DL 165/1985 [corpo] art. 17 n.º 2 (vigor 1900-01-01). The IEFP contribution may not exceed 95 % of
current expenditure plus 100 % of capital expenditure (compared in units of 10⁻⁵ cent). -/
def centreContributionOk (current capital contribution : Cents) : Bool :=
  decide (contribution * 100000 ≤ scaled current 95000 + scaled capital 100000)

/-- A centre with no capital expenditure can never be fully funded by the IEFP. -/
theorem no_full_funding_of_current (current : Cents) (h : 0 < current) :
    centreContributionOk current 0 current = false := by
  unfold Cents at *
  simp only [centreContributionOk, scaled, decide_eq_false_iff_not]
  show ¬ ((current : Int) * 100000 ≤ current * 95000 + 0 * 100000)
  omega

/-! ## Art. 22 — subsidies -/

/-- Inputs for art. 22 n.º 3 a)–c), the situations listed ("designadamente") for exceptional subsidies. -/
structure ExceptionalCase where
  /-- a) non-profit public-utility research or training institution in fundamental areas. -/
  publicUtilityInstitution : Bool
  /-- b) experimental and innovative project. -/
  experimental : Bool
  /-- c) IEFP initiative to evaluate or innovate the training system. -/
  iefpInitiative : Bool
  /-- other exceptional cases the IEFP accepts (the list is not exhaustive). -/
  otherAccepted : Bool
  deriving DecidableEq, Repr

/-- Source: DL 165/1985 [corpo] art. 22 n.º 3 (vigor 1985-05-16). The exceptional regime applies in the listed
situations or in another case accepted as exceptional. -/
def exceptional (e : ExceptionalCase) : Bool :=
  e.publicUtilityInstitution || e.experimental || e.iefpInitiative || e.otherAccepted

/-- Source: DL 165/1985 [corpo] art. 22 n.º 1 (vigor 1985-05-16). Ordinary subsidy rates (milli-percent) of
effective operating expenses: 45 %, 60 % or 75 %, by priority (art. 31) and available funds. -/
def ordinaryRates : List Rate := [45000, 60000, 75000]

/-- Source: DL 165/1985 [corpo] art. 22 n.º 1 e n.º 3 (vigor 1985-05-16). A rate is lawful if it is one of the three
ordinary rates, or, in an exceptional case, any rate above 75 %. -/
def rateAllowed (e : ExceptionalCase) (r : Rate) : Bool :=
  ordinaryRates.contains r || (exceptional e && decide (75000 < r))

/-- Source: DL 165/1985 [corpo] art. 22 n.º 2 e n.º 3 (vigor 1985-05-16). Investment in installations and equipment
may be covered only in the exceptional regime (n.º 2 covers "exclusivamente" operating items). -/
def mayCoverInvestment (e : ExceptionalCase) : Bool := exceptional e

/-- Outside the exceptional regime, no rate other than 45/60/75 % is lawful (e.g. 50 % or 80 % are excluded). -/
theorem ordinary_rates_only (e : ExceptionalCase) (he : exceptional e = false) (r : Rate) :
    rateAllowed e r = true ↔ r = 45000 ∨ r = 60000 ∨ r = 75000 := by
  simp [rateAllowed, he, ordinaryRates]

/-- A subsidy covering investment requires the exceptional regime (cf. art. 23 n.º 1: loans otherwise). -/
theorem exceptional_may_include_investment (e : ExceptionalCase) :
    mayCoverInvestment e = true ↔ exceptional e = true := Iff.rfl

/-- Source: DL 165/1985 [corpo] art. 22 n.º 4 a) (vigor 1985-05-16). First tranche: 50 % after approval. -/
def firstTranche (total : Cents) : Cents := total / 2

/-- Source: DL 165/1985 [corpo] art. 22 n.º 4 b) (vigor 1985-05-16). The remainder, paid after the final report. -/
def secondTranche (total : Cents) : Cents := total - firstTranche total

/-- Source: DL 165/1985 [corpo] art. 22 n.º 5 (vigor 1985-05-16). The final report is due within 120 days of the end
of the action (day number). -/
def reportDeadline (actionEnd : Date) : Nat := actionEnd.toDays + 120

/-- Source: DL 165/1985 [corpo] art. 22 n.º 4 b) e n.º 5 (vigor 1985-05-16). The second tranche is payable once a
final report justifying the expenses has been filed. -/
def secondTranchePayable (reportFiled : Bool) : Bool := reportFiled

/-- The two tranches always add up to the subsidy. -/
theorem tranches_sum (total : Cents) : firstTranche total + secondTranche total = total := by
  simp only [secondTranche, firstTranche]
  rw [Int.add_comm]
  exact Int.sub_add_cancel _ _

/-! ## Art. 23 — investment loans -/

/-- Source: DL 165/1985 [corpo] art. 23 n.º 1 (vigor 1900-01-01). Loans for investment in installations and
equipment must be repayable in at most 6 years (72 months). -/
def loanTermOk (months : Nat) : Bool := months ≤ 6 * 12

/-! ## Art. 26 — denunciation -/

/-- Add `k` calendar months, clamping the day to the end of the target month. -/
def addMonths (t : Date) (k : Nat) : Date :=
  let idx := t.y * 12 + (t.m - 1) + k
  let y := idx / 12
  let m := idx % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-- Source: DL 165/1985 [corpo] art. 26 n.º 1 (vigor 1900-01-01). A beneficiary may denounce the agreement with
3 months' notice: the denunciation may take effect no earlier than notice + 3 months. -/
def denunciationEffectiveOk (notice effective : Date) : Bool := decide (addMonths notice 3 ≤ effective)

/-- Source: DL 165/1985 [corpo] art. 26 n.º 2 (vigor 1900-01-01). Denunciation makes the loans immediately due
whenever its grounds do not justify that course (judgment input). -/
def loansAccelerated (groundsJustify : Bool) : Bool := !groundsJustify

example : addMonths ⟨1985, 11, 30⟩ 3 = ⟨1986, 2, 28⟩ := by decide

/-! ## Art. 27 — coimas -/

/-- The two offences of art. 27. -/
inductive Offence where
  /-- a) false declarations or other fraud to obtain or keep support. -/
  | fraud
  /-- b) use of the support for purposes other than those granted. -/
  | misuse
  deriving DecidableEq, Repr

/-- Source: DL 165/1985 [corpo] art. 27 (vigor 1900-01-01). Coima frame (min, max) in escudos: a) 50 000$00 to
1 000 000$00; b) 100 000$00 to 3 000 000$00, without prejudice to other sanctions. -/
def coimaFrame : Offence → Nat × Nat
  | .fraud => (50000, 1000000)
  | .misuse => (100000, 3000000)

/-- Misuse of funds is punished more heavily at both ends than fraud in obtaining them, yet the frames overlap
between 100 000$00 and 1 000 000$00. -/
theorem misuse_heavier :
    (coimaFrame .fraud).1 < (coimaFrame .misuse).1 ∧ (coimaFrame .fraud).2 < (coimaFrame .misuse).2 ∧
    (coimaFrame .misuse).1 ≤ (coimaFrame .fraud).2 := by decide

end Law.Acts.DL_165_1985.P007
