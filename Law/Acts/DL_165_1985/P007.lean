import Law.Prazos.Auxiliares

/-!
# DL 165/1985 — technical-financial support of the IEFP to vocational training in cooperation (batch 007)

## Articles formalized
* art. 6: cumulative eligibility conditions a)–c) and the ministerial waiver of b)–c) under a regularisation plan;
* art. 7: required elements of the application (n.º 1) and the 15 June deadline of the year before execution (n.º 2);
* art. 8: appraisal by 20 July, decision within 30 days of the proposal (n.º 1); n.º 2 criteria kept as judgment;
* art. 9: decision within 30 days of the proposal (n.º 1); typified agreements within 15 days of the decision (n.º 2);
* art. 17 n.º 2: IEFP share in a protocol centre's budget, up to 95 % of the current expenditure
  and up to 100 % of the capital one;
* art. 22: subsidy rates 45/60/75 %, the exceptional regime from 75 % to 100 %, the two tranches and
  the 120-day report;
* art. 23 n.º 1: investment loans repayable in no more than 6 years;
* art. 26: denunciation with 3 months' notice and acceleration of loans when the grounds do not justify it;
* art. 27: the two coima frames (escudos);
* art. 31: 15 May deadline for the IEFP's annual guidelines, priorities and amounts for the following year.

Triaged: art. 33 (transitional: the periods for 1985 in n.º 1, and in n.º 2 those for the
programmes of 1986, which all end in 1985). Its n.º 1 gives «até 30 de Abril» to the guidelines of
«o ano em curso», and the act was published on 16 May 1985: that term had ended before there was
an act.

## Modelling choices and readings
* The act has no rule on how to count. The decision (30 days) and the agreements (15 days) of art.
  9 are steps of an administrative procedure, counted in working days (CPA, art. 87 c)). The act
  is older than the CPA; in the other reading they are consecutive days. From 2 March 2026 the
  decision is due by 14 April in the first and by 1 April in the second.
* The fixed days of arts. 7, 8 and 31 and the 120 days of the report (art. 22 n.º 5, consecutive)
  are terms for an act: an end on a Sunday or holiday passes to the next working day (Código
  Civil, arts. 279 e) and 296). Regional and municipal holidays are not in the calendar.
* Art. 7 n.º 2: 15 June does not pass from a Saturday. The other reading takes CPA art. 87 f), under
  which the end passes whenever the service is closed; but the act fixes a day, and not a number
  of days.
* The calendar of arts. 7, 8, 9 and 31 is stated for a generic
  execution year `Y` (a real year, never 0): art. 7 n.º 2 places the application in year `Y - 1`;
  art. 8 n.º 1 "Até 20 de Julho" and art. 31 "Até ao dia 15 de Maio de cada ano" (for "o ano
  seguinte") are read in the same year `Y - 1`.
* Art. 8 n.º 1 and art. 9 n.º 1 both give the decision 30 days counted from the IEFP proposal; they are encoded once
  (`decisionDeadline`) and coincide (note, not a finding).
* Judgment conditions (art. 6 n.º 1 a) "capacidade e idoneidade", art. 22 n.º 1 priorities and the IEFP's funds,
  art. 22 n.º 3 exceptional cases, art. 26 n.º 2 "fundamentos ... justificativos") are `Bool` inputs.
* Art. 22 n.º 3 lists three situations "designadamente": they are sufficient, not necessary, for the exceptional regime.
  The text sets no ceiling above 75 %. The subsidy is a percentage of the expenses and only pays for
  them, so the ceiling here is 100 % (`rateAllowed`). In the literal reading any rate above 75 %
  would do.
* Art. 17 n.º 2 has two limits, one for each kind of expenditure. The other reading adds them up and
  compares the total, and would let the IEFP pay all the current expenditure.
* Art. 22 n.º 4: the first tranche is read as 50 % of the approved subsidy, kept exact (half-cents not rounded): we
  give the first tranche as `total / 2` in cents and the remainder as `total - total / 2`, so the two always add up.
* Art. 26 n.º 1: "3 meses" are calendar months, with the day clamped to the end of the target month (`addMonths`).
* Art. 27: amounts kept in escudos as written; the DB text gives no euro conversion.

## Findings
None. Two notes:
* Art. 22 n.º 3 lets exceptional subsidies cover investment in installations and equipment, while art. 23 n.º 1 says such
  investment "serão objecto de apoio financeiro através de empréstimos". Read as general rule (art. 23) and exception
  (art. 22 n.º 3); theorem `exceptional_may_include_investment` shows the exception is the only route to a subsidy.
* Art. 22 n.º 1 measures the subsidy on "despesas de funcionamento efectivas", but n.º 4 a) pays 50 % at approval,
  before actual expenses are known; the formalization pays 50 % of the approved amount.

## Left out
Art. 7 n.º 1 c)–d) content of the forms (only presence is checked), art. 8 n.º 2 criteria (pure
judgment), art. 17 n.º 1 and n.º 3 (left to each protocol), art. 23 n.º 2 (free cession, no
decidable condition).
-/

namespace Law.Acts.DL_165_1985.P007

open Law
open Law.Prazos (addMonths fimDiasUteis fimDoPrazo passaFim)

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
def applicationDeadline (Y : Nat) : Date := passaFim ⟨Y - 1, 6, 15⟩

/-- Source: DL 165/1985 [corpo] art. 7 n.º 2 (vigor 1985-05-16). Timely and complete application. -/
def applicationAdmissible (Y : Nat) (filed : Date) (a : Application) : Bool :=
  applicationComplete a && decide (filed ≤ applicationDeadline Y)

/-- Source: DL 165/1985 [corpo] art. 31 (vigor 1900-01-01). By 15 May of each year the IEFP fixes and publishes the
guidelines, priority levels and global and per-programme amounts for the following year `Y`. -/
def guidelinesDeadline (Y : Nat) : Date := passaFim ⟨Y - 1, 5, 15⟩

/-- Source: DL 165/1985 [corpo] art. 8 n.º 1 (vigor 1900-01-01). By 20 July the IEFP appraises the applications and
draws up a reasoned proposal. -/
def appraisalDeadline (Y : Nat) : Date := passaFim ⟨Y - 1, 7, 20⟩

/-- In 2025, 15 June and 20 July were Sundays, and so was 15 May in 2022. -/
example : applicationDeadline 2026 = ⟨2025, 6, 16⟩ ∧ appraisalDeadline 2026 = ⟨2025, 7, 21⟩ ∧
    guidelinesDeadline 2023 = ⟨2022, 5, 16⟩ := by
  decide +kernel

/-- Source: DL 165/1985 [corpo] art. 9 n.º 1 (vigor 1900-01-01). Last day of the decision: 30
working days after the proposal (also art. 8 n.º 1 "no prazo de 30 dias"). -/
def decisionDeadline (proposal : Date) : Date := fimDiasUteis proposal 30

/-- Source: DL 165/1985 [corpo] art. 9 n.º 2 (vigor 1900-01-01). Last day to sign the typified
agreements: 15 working days after the decision. -/
def agreementDeadline (decision : Date) : Date := fimDiasUteis decision 15

example : decisionDeadline ⟨2026, 3, 2⟩ = ⟨2026, 4, 14⟩ ∧
    agreementDeadline ⟨2026, 3, 2⟩ = ⟨2026, 3, 23⟩ := by
  decide +kernel

/-- In every execution year from 1987 to 2100, the guidelines (art. 31) come before the application
deadline (art. 7), which comes before the appraisal deadline (art. 8), also when an end passes. -/
theorem calendar_ordered_1987_2100 : ∀ i ∈ List.range 114,
    guidelinesDeadline (1987 + i) < applicationDeadline (1987 + i) ∧
    applicationDeadline (1987 + i) < appraisalDeadline (1987 + i) := by
  decide +kernel

/-! ## Art. 17 — IEFP share in protocol centres -/

/-- Source: DL 165/1985 [corpo] art. 17 n.º 2 (vigor 1900-01-01). The IEFP pays at most 95 % of the
current expenditure and at most 100 % of the capital expenditure, each with its own limit. -/
def centreContributionOk (current capital paidCurrent paidCapital : Cents) : Bool :=
  decide (paidCurrent * 100000 ≤ scaled current 95000) && decide (paidCapital ≤ capital)

/-- 1 000 € of each kind: all the current expenditure is too much, even with 900 € of capital. -/
example : centreContributionOk 100000 100000 100000 90000 = false ∧
    centreContributionOk 100000 100000 95000 100000 = true := by
  decide

/-- The IEFP can never pay all the current expenditure, whatever the capital one. -/
theorem no_full_funding_of_current (current capital paidCapital : Cents) (h : 0 < current) :
    centreContributionOk current capital current paidCapital = false := by
  unfold Cents at *
  simp only [centreContributionOk, scaled, Bool.and_eq_false_iff, decide_eq_false_iff_not]
  left
  intro hle
  have : (current : Int) * 100000 ≤ current * 95000 := hle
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
ordinary rates, or, in an exceptional case, a rate above 75 % and up to 100 % of the expenses. -/
def rateAllowed (e : ExceptionalCase) (r : Rate) : Bool :=
  ordinaryRates.contains r || (exceptional e && decide (75000 < r) && decide (r ≤ 100000))

/-- A subsidy never exceeds the expenses. -/
theorem rate_at_most_all_expenses (e : ExceptionalCase) (r : Rate) (h : rateAllowed e r = true) :
    r ≤ 100000 := by
  unfold Rate at *
  simp only [rateAllowed, ordinaryRates, List.contains_cons, List.contains_nil, Bool.or_false,
    Bool.or_eq_true, Bool.and_eq_true, beq_iff_eq, decide_eq_true_eq] at h
  rcases h with (h | h | h) | h
  · subst h
    decide
  · subst h
    decide
  · subst h
    decide
  · exact h.2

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

/-- Source: DL 165/1985 [corpo] art. 22 n.º 5 (vigor 1985-05-16). Last day of the final report:
120 days after the end of the action. -/
def reportDeadline (actionEnd : Date) : Date := fimDoPrazo actionEnd 120

/-- The 120th day from 31 January 2026 is Sunday, 31 May. -/
example : reportDeadline ⟨2026, 1, 31⟩ = ⟨2026, 6, 1⟩ := by decide +kernel

/-- Source: DL 165/1985 [corpo] art. 22 n.º 4 b) e n.º 5 (vigor 1985-05-16). The second tranche is payable once a
final report justifying the expenses has been filed. The text gives no consequence to a report filed
after its last day (`reportDeadline`), so a late one still opens the payment. -/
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

/-- Source: DL 165/1985 [corpo] art. 26 n.º 1 (vigor 1900-01-01). A beneficiary may denounce the agreement with
3 months' notice: the denunciation may take effect no earlier than notice + 3 months. -/
def denunciationEffectiveOk (notice effective : Date) : Bool := decide (addMonths notice 3 ≤ effective)

/-- Source: DL 165/1985 [corpo] art. 26 n.º 2 (vigor 1900-01-01). Denunciation makes the loans immediately due
whenever its grounds do not justify that course (judgment input). -/
def loansAccelerated (denounced groundsJustify : Bool) : Bool := denounced && !groundsJustify

/-- A notice of 30 November ends its 3 months on the last day of February. -/
example : [27, 28].map (fun d => denunciationEffectiveOk ⟨1985, 11, 30⟩ ⟨1986, 2, d⟩) =
    [false, true] := by
  decide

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
