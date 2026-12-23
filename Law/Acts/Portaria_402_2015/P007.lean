import Law.Common
import Law.Prazos.Counting

/-!
# Portaria 402/2015 (PDR 2020, operational groups — PEI AGRI), batch 007

## Articles formalized
* 5: beneficiary categories a)–d) (a): turnover < 50 M€ and < 250 workers), group composition (n.º 2: three or more
  partners, at least one of each of a), b), c)), exclusion of firms in difficulty or under a State-aid recovery order
  in forestry groups (n.º 3).
* 7: operation eligibility: composition (a), registration in the Bolsa de Iniciativas at least 10 business days before
  the end of the application period (b), action plan ending no later than 30 June 2023 with elements i)–xii) (c).
* 8 n.º 2: preparatory expenses eligible only within one year after the registration in the Bolsa.
* 10: n.º 1 i) document retention (3 years from closure, or a longer national/State-aid period), n.º 1 k) proof of
  start of physical execution by a non-advance payment request within the deadline, n.º 3 extension; n.º 2 d)
  final report within 90 days of the conclusion of the plan.
* 12: 75 % of eligible cost capped at 550 000 € per action (n.º 1); preparatory expenses ≤ 5 % and ≤ 15 000 €
  (n.º 3); coordination ≤ 15 % (n.º 4); indirect costs = flat 3 % of personnel costs (n.º 5).
* 15 n.ºs 3 and 6: opinion within 45 business days, decision within 60 business days of the application deadline,
  communication within 5 business days of the decision.
* 17 n.º 2: 30 business days to submit the acceptance term, on pain of lapse, unless justified.
* 18: start of physical execution within 6 months of the authenticated acceptance term; conclusion by the plan date;
  extension by the gestor.
* 19 n.ºs 4, 5, 6, 7, 9: four payment requests per calendar year (advance excluded); last request within 90 days of
  conclusion (extendable by IFAP), and in the PDR 2020 closing year at least three months before the closing date;
  advance ≤ 50 % of the approved public expenditure against a 100 % guarantee.
* 23 n.ºs 3, 4, 5, 7: total repayment ground (eligibility), exclusion/annulment (false information), 25 % reduction
  (selection criteria unmet at the last payment request), revocation ground (start not proven).

## Modelling choices and readings
* Money in integer cents, rates in milli-percent (`Law.Rate`, 1 % = 1000); integer division rounds down.
* Business days ("dias úteis", art. 7 b), 15, 17) use `Law.Prazos.addC` over a calendar `Cal` (`C.biz`); days are
  `Date.toDays` numbers. Plain "dias" (art. 10 n.º 2 d), 19 n.º 5) are read as calendar days, by contrast with the
  "dias úteis" used elsewhere in the same act (the CPA art. 87 c) reading would suspend them on weekends).
  Months and years are added with `Law.Prazos.addMonths` (CC 279 c)).
* Art. 7 b) "até 10 dias úteis antes do termo": 10 business days from the registration day `r`,
  which counts, to the eve of the end of the period, that is `addC C.biz (r - 1) 10 < end`
  (`registration_floor`: at least 12 calendar days before the end, for every calendar).
* Art. 17 n.º 2 does not say from when the 30 business days run; the start day (notification of the decision) is an
  input. "Motivo justificado não imputável ao beneficiário e aceite" is a `Bool`.
* Extensions (10 n.º 3, 18 n.º 2, 19 n.º 6) have no statutory length: the extended deadline is an `Option Date` input.
* Art. 23 n.ºs 3, 7 say "fundamento suscetível de determinar": they yield a ground, not an automatic sanction.
* Judgment facts (fit with art. 2 objectives, reasoned plan elements, art. 5 n.º 1 d) relevance, firm in difficulty
  under the EU Guidelines) are `Bool` inputs.
* A notice due some months or years before an act is counted back from the act
  (`Law.Prazos.mesesAntes`): the last day is the corresponding one, or the end of that month.

## Theorems
`support_cap_binds` (the 550 000 € cap binds from 733 333,34 € of eligible cost), `prep_cap_binds` (15 000 € binds
from 300 000 €), `advance_max` (advance ≤ 275 000 €), `opinion_before_decision`, `communication_within_65`,
`registration_floor`, `reduced_le`, `minimal_group`.

## Findings
None.

## Notes (not findings)
* 7 a) repeats 5 n.º 2 verbatim in substance; 10 n.º 3 and 18 n.º 2 both let the gestor extend the start deadline.
* 10 n.º 1 k) says "no prazo definido para o efeito"; the deadline is the one of 18 n.º 1 (6 months), joined here.
* The act cites DL 159/2014 as "de 27 de junho" (10 n.º 1) and "de 27 de outubro" (12, 15, 17, 23): a drafting
  inconsistency in the date of the cited act, without effect on the rules.
* 10 n.º 2 d) (final report) and 19 n.º 5 (last payment request) share the same 90-day deadline; 19 n.º 7 adds an
  earlier cut-off in the closing year, which IFAP's n.º 6 extension does not cover.
* 5 n.º 3 excludes firms in difficulty only for forestry groups.

## Left out
5 n.º 1 a) activity description beyond a flag; 7 c) i)–xii) contents (one flag); 8 n.º 1 and annex II, 23 n.ºs 1–2
and annex III, 23 n.º 6 (remissions); 10 n.º 1 a)–h), j), 10 n.º 2 a)–c), e) (non-decidable obligations);
12 n.º 2 (modalities); 15 n.ºs 1, 2, 4, 5; 17 n.º 1; 19 n.ºs 1–3, 8 (form and proof of payment).
-/

namespace Law.Acts.Portaria_402_2015.P007

open Law Law.Prazos

/-! ## Article 5 — beneficiaries and group composition -/

/-- A partner entity of an operational group. -/
structure Partner where
  /-- pessoa singular ou empresa -/
  singularOrCompany : Bool
  /-- volume de negócios, cents -/
  turnover : Cents
  workers : Nat
  /-- agricultural or forestry activity, first processing or marketing of TFEU annex I or forest products -/
  agriActivity : Bool
  /-- association, cooperative or other legally recognised associative form -/
  associative : Bool
  /-- activity in the agricultural, agri-food, forestry sector or its endogenous resources -/
  sectorActivity : Bool
  /-- public or private legal person with R&D attributions or activities -/
  rdLegalPerson : Bool
  /-- other entity with activity relevant to the action plan (judgment) -/
  relevantOther : Bool
  /-- firm in difficulty under the EU 2014-2020 Guidelines, point (35) 15 -/
  inDifficulty : Bool
  /-- subject to a Commission State-aid recovery procedure -/
  recoveryOrder : Bool

/-- Source: Portaria 402/2015 [decreto] art. 5 n.º 1 a) (vigor 1900-01-01). Individuals or firms with turnover
below 50 M€ and fewer than 250 workers carrying on the listed agricultural/forestry activities. -/
def catA (p : Partner) : Bool :=
  p.singularOrCompany && decide (p.turnover < 5000000000) && decide (p.workers < 250) && p.agriActivity

/-- Source: Portaria 402/2015 [decreto] art. 5 n.º 1 b) (vigor 1900-01-01). Associative entities in the sector. -/
def catB (p : Partner) : Bool := p.associative && p.sectorActivity

/-- Source: Portaria 402/2015 [decreto] art. 5 n.º 1 c), d) (vigor 1900-01-01). R&D legal persons (c); other
relevant entities (d). -/
def catC (p : Partner) : Bool := p.rdLegalPerson
def catD (p : Partner) : Bool := p.relevantOther

/-- Source: Portaria 402/2015 [decreto] art. 5 n.º 2 (vigor 1900-01-01). Three or more partners, including entities
of each of n.º 1 a), b) and c). -/
def compositionOk (g : List Partner) : Bool :=
  decide (3 ≤ g.length) && g.any catA && g.any catB && g.any catC

/-- Source: Portaria 402/2015 [decreto] art. 5 n.ºs 1, 3 (vigor 1900-01-01). A partner of an operational group may
benefit if it falls in a)–d), unless, in a forestry group, it is a firm in difficulty or under a recovery order. -/
def partnerEligible (forestry : Bool) (p : Partner) : Bool :=
  (catA p || catB p || catC p || catD p) && !(forestry && (p.inDifficulty || p.recoveryOrder))

/-- A group needs at least three partners even if one entity falls in several categories. -/
theorem minimal_group (g : List Partner) (h : compositionOk g = true) : 3 ≤ g.length := by
  simp [compositionOk] at h; exact h.1.1.1

/-! ## Article 7 — eligibility of operations -/

structure Operation where
  /-- fits the objectives of art. 2 (judgment) -/
  fitsObjectives : Bool
  /-- day (Date.toDays) of registration of the initiative in the Bolsa de Iniciativas -/
  registrationDay : Nat
  /-- last day of the application period (Date.toDays) -/
  periodEnd : Nat
  /-- end date of the action plan -/
  planEnd : Date
  /-- the plan develops elements i)–xii) in a reasoned manner (judgment) -/
  planElements : Bool

/-- Source: Portaria 402/2015 [decreto] art. 7 c) (vigor 2022-03-18). Latest end of the action plan. -/
def planEndLimit : Date := ⟨2023, 6, 30⟩

/-- Registration "até 10 dias úteis antes do termo do período de apresentação de candidaturas",
counted back from the last day of the period, which does not count.

Source: Portaria 402/2015 [decreto] art. 7 b) (vigor 2022-03-18); DL 4/2015 [anexo] art. 87 b), c)
(vigor 1900-01-01), counted back. -/
def registrationOk (C : Cal) (o : Operation) : Bool :=
  decide (addC C.biz (o.registrationDay - 1) 10 < o.periodEnd)

/-- For a period that ends on Friday 27 March 2026, a registration on Sunday the 15th is too late
and one on Friday the 13th is in time. -/
example :
    let registered := fun day : Date => registrationOk pt
      ⟨true, day.toDays, Date.toDays ⟨2026, 3, 27⟩, ⟨2027, 3, 27⟩, true⟩
    registered ⟨2026, 3, 15⟩ = false ∧ registered ⟨2026, 3, 13⟩ = true := by decide +kernel

/-- Source: Portaria 402/2015 [decreto] art. 7 a)–c) (vigor 2022-03-18). Eligibility of the operation. -/
def operationEligible (C : Cal) (g : List Partner) (o : Operation) : Bool :=
  o.fitsObjectives && compositionOk g && registrationOk C o && decide (o.planEnd ≤ planEndLimit) && o.planElements

/-- Art. 7 b): registration must be at least 12 calendar days before the end of the period, for every calendar. -/
theorem registration_floor (C : Cal) (o : Operation) (h : registrationOk C o = true) :
    o.registrationDay + 12 ≤ o.periodEnd := by
  simp [registrationOk] at h
  have h1 := (bizW_bounds (o.registrationDay - 1) 10 (by decide)).1
  have h2 := addC_sub C.biz bizW (biz_sub_bizW C) (o.registrationDay - 1) 10
  omega

/-! ## Article 8 — preparatory expenses -/

/-- Source: Portaria 402/2015 [decreto] art. 8 n.º 2 (vigor 1900-01-01). Preparatory expenses are eligible when
incurred within at most one year after the registration in the Bolsa de Iniciativas PEI AGRI. -/
def prepExpenseInWindow (registration expense : Date) : Bool :=
  decide (registration ≤ expense) && decide (expense ≤ addMonths registration 12)

/-! ## Article 12 — form, amounts and limits -/

/-- Source: Portaria 402/2015 [decreto] art. 12 n.º 1 (vigor 1900-01-01). Non-repayable grant up to 75 % of the
total eligible expense, at most 550 000 € per action. -/
def supportRate : Rate := 75000
def supportCap : Cents := 55000000
def maxSupport (eligible : Cents) : Cents := min (eligible * supportRate / 100000) supportCap

/-- Source: Portaria 402/2015 [decreto] art. 12 n.º 3 (vigor 1900-01-01). Preparatory expenses ≤ 5 % of the total
eligible expense and ≤ 15 000 € per group. -/
def prepCap (eligible : Cents) : Cents := min (eligible * 5000 / 100000) 1500000

/-- Source: Portaria 402/2015 [decreto] art. 12 n.º 4 (vigor 1900-01-01). Coordination and animation expenses
≤ 15 % of the total eligible expense. -/
def coordCap (eligible : Cents) : Cents := eligible * 15000 / 100000

/-- Source: Portaria 402/2015 [decreto] art. 12 n.º 5 (vigor 1900-01-01). Indirect costs = flat 3 % of personnel
costs. -/
def indirectCosts (personnel : Cents) : Cents := personnel * 3000 / 100000

theorem support_cap_binds (e : Cents) : maxSupport e = supportCap ↔ 73333334 ≤ e := by
  unfold maxSupport supportRate supportCap Cents at *; omega

theorem prep_cap_binds (e : Cents) : prepCap e = 1500000 ↔ 30000000 ≤ e := by
  unfold prepCap Cents at *; omega

/-! ## Article 15 — analysis and decision -/

/-- Source: Portaria 402/2015 [decreto] art. 15 n.º 3 (vigor 1900-01-01). Opinion within 45 business days of the
application deadline `e`. -/
def opinionDeadline (C : Cal) (e : Nat) : Nat := addC C.biz e 45

/-- Source: Portaria 402/2015 [decreto] art. 15 n.º 6 (vigor 1900-01-01). Decision within 60 business days of the
application deadline; communication within 5 business days of its issue. -/
def decisionDeadline (C : Cal) (e : Nat) : Nat := addC C.biz e 60
def communicationDeadline (C : Cal) (issued : Nat) : Nat := addC C.biz issued 5

theorem opinion_before_decision (C : Cal) (e : Nat) : opinionDeadline C e < decisionDeadline C e :=
  addC_strict C.biz e (by decide)

/-- A decision issued on time is communicated at the latest 65 business days after the application deadline. -/
theorem communication_within_65 (C : Cal) (e issued : Nat) (h : issued ≤ decisionDeadline C e) :
    communicationDeadline C issued ≤ addC C.biz e 65 := by
  have h1 := addC_mono_s C.biz h 5
  have h2 : addC C.biz e 65 = addC C.biz (addC C.biz e 60) 5 := addC_add C.biz e 60 5
  simp only [communicationDeadline, decisionDeadline] at *
  omega

/-! ## Article 17 — acceptance term -/

/-- Source: Portaria 402/2015 [decreto] art. 17 n.º 2 (vigor 1900-01-01). 30 business days to submit the acceptance
term (counted from `s`); otherwise the approval lapses, unless a justified reason not attributable to the
beneficiary is accepted. -/
def acceptanceDeadline (C : Cal) (s : Nat) : Nat := addC C.biz s 30
def approvalLapses (C : Cal) (s : Nat) (submitted : Option Nat) (justified : Bool) : Bool :=
  !justified && match submitted with
    | none => true
    | some d => decide (acceptanceDeadline C s < d)

/-! ## Articles 18, 10 n.º 1 k), 23 n.º 7 — start of execution -/

/-- Source: Portaria 402/2015 [decreto] art. 18 n.ºs 1–2 (vigor 1900-01-01), art. 10 n.º 3 (vigor 2018-11-27).
Physical execution starts within 6 months of the authenticated acceptance term, unless the gestor extends it. -/
def startDeadline (acceptance : Date) (extended : Option Date) : Date :=
  extended.getD (addMonths acceptance 6)

/-- Source: Portaria 402/2015 [decreto] art. 18 n.ºs 1–2 (vigor 1900-01-01). Conclusion by the date of the approved
plan, or the extended date. -/
def concludedOnTime (planEnd concluded : Date) (extended : Option Date) : Bool :=
  decide (concluded ≤ extended.getD planEnd)

structure PaymentRequest where
  date : Date
  advance : Bool

/-- Source: Portaria 402/2015 [decreto] art. 10 n.º 1 k) (vigor 2018-11-27). Start proven by a payment request,
not an advance, submitted within the deadline. -/
def startProven (deadline : Date) (reqs : List PaymentRequest) : Bool :=
  reqs.any fun r => !r.advance && decide (r.date ≤ deadline)

/-- Source: Portaria 402/2015 [decreto] art. 23 n.º 7 (vigor 2018-11-27). Failure to prove the start within the
10 n.º 1 k) / 10 n.º 3 deadline is a ground for revocation. -/
def revocationGround (deadline : Date) (reqs : List PaymentRequest) : Bool := !startProven deadline reqs

/-! ## Article 10 — other decidable obligations -/

/-- Source: Portaria 402/2015 [decreto] art. 10 n.º 1 i) (vigor 2018-11-27). Documents kept for three years from
the closure, or for a longer national / State-aid period. -/
def retentionEnd (closure : Date) (longer : Option Date) : Date :=
  let base := addMonths closure 36
  match longer with
  | some d => if base < d then d else base
  | none => base

/-- Source: Portaria 402/2015 [decreto] art. 10 n.º 2 d) (vigor 2018-11-27). Final report within 90 days of the
conclusion of the action plan (calendar days). -/
def finalReportDeadline (conclusion : Nat) : Nat := conclusion + 90

/-! ## Article 19 — payment requests -/

/-- Source: Portaria 402/2015 [decreto] art. 19 n.º 4 (vigor 2025-06-18). At most four requests per calendar year
and approved application, the advance excluded. -/
def requestsPerYearOk (reqs : List PaymentRequest) (year : Nat) : Bool :=
  decide ((reqs.filter fun r => !r.advance && r.date.y == year).length ≤ 4)

/-- Source: Portaria 402/2015 [decreto] art. 19 n.ºs 5–7 (vigor 2025-06-18); DL 47344/1966 [anexo]
art. 279 c) (vigor 1900-01-01), counted back. Last request within 90 days of conclusion (or the IFAP
extension, n.º 6); in the PDR 2020 closing year, at least three months before closure. -/
def lastRequestOk (conclusion submitted : Date) (ifapExtended : Option Date) (pdrClosure : Date) : Bool :=
  decide (submitted.toDays ≤ (ifapExtended.map Date.toDays).getD (conclusion.toDays + 90)) &&
  (submitted.y != pdrClosure.y || decide (submitted ≤ mesesAntes pdrClosure 3))

/-- Last request on 31 March for a closure on 30 June: the last day was 30 March. -/
example :
    lastRequestOk ⟨2025, 1, 15⟩ ⟨2025, 3, 31⟩ none ⟨2025, 6, 30⟩ = false := by decide

/-- Source: Portaria 402/2015 [decreto] art. 19 n.º 9 (vigor 2025-06-18). One advance up to 50 % of the approved
public expenditure, against a guarantee of 100 % of the advance. -/
def advanceOk (approvedPublic advance guarantee : Cents) : Bool :=
  decide (0 ≤ advance ∧ advance * 2 ≤ approvedPublic ∧ advance ≤ guarantee)

/-- With art. 12 n.º 1, the advance never exceeds 275 000 €. -/
theorem advance_max (e adv g : Cents) (h : advanceOk (maxSupport e) adv g = true) : adv ≤ 27500000 := by
  simp [advanceOk, maxSupport, supportRate, supportCap] at h
  unfold Cents at *; omega

/-! ## Article 23 — reductions and exclusions -/

/-- Source: Portaria 402/2015 [decreto] art. 23 n.º 5 (vigor 2018-11-27). Selection criteria fixed as compulsory
conditions unmet at the last payment request: payments reduced by 25 % (including loss of any bonus, which is
assumed already removed from `payments`). -/
def reducedPayments (unmetSelection : Bool) (payments : Cents) : Cents :=
  if unmetSelection then payments - payments * 25000 / 100000 else payments

theorem reduced_le (b : Bool) (p : Cents) (hp : 0 ≤ p) : reducedPayments b p ≤ p := by
  cases b <;> simp [reducedPayments] <;> unfold Cents at * <;> omega

inductive Sanction | totalRepaymentGround | exclusionOrAnnulment | revocationGround | reduction25
  deriving DecidableEq, Repr

/-- Source: Portaria 402/2015 [decreto] art. 23 n.ºs 3, 4, 5, 7 (vigor 2018-11-27). The consequences that apply,
cumulatively (the article sets no precedence): false/omitted selection information (n.º 4: exclusion or annulment
with full repayment), eligibility failure (n.º 3: ground for full repayment), start not proven (n.º 7: ground for
revocation), selection conditions unmet at the last request (n.º 5: 25 % reduction). -/
def sanctions (falseInfo eligibilityFail startNotProven unmetSelection : Bool) : List Sanction :=
  (if falseInfo then [.exclusionOrAnnulment] else []) ++
  (if eligibilityFail then [.totalRepaymentGround] else []) ++
  (if startNotProven then [.revocationGround] else []) ++
  (if unmetSelection then [.reduction25] else [])

end Law.Acts.Portaria_402_2015.P007
