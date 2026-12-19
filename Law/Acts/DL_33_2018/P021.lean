import Law.Common

/-!
# Decreto-Lei n.º 33/2018 (execução do Orçamento do Estado para 2018) — batch 021

Articles formalized (context `decreto`): 104 (unidade de tesouraria), 105 (cartão «Tesouro Português»),
109, 110, 111, 112, 114, 115 (reporting deadlines; art. 111 retention of 25 % and 90 % repayment),
117, 118 (60-day / 28-02-2019 deadlines), 121 (short-term use of State buildings: € 500 floor, 50 % area),
123 (30-06-2018 deadline), 124 (onerosidade arrears 2014-2017, MNE exemption), 126 (leases 1990-2005, 90 days),
128 (market consultation, 10 working days), 130 (AMA opinion, 20 days, nullity), 137 (€ 28 minimum impulse),
140 (recruitment control 2018), 144 (recruitment by public entities / SEE), 145 (operating costs vs 2017),
146 n.º 1 to 3 and 5 (new material investments: € 10 000 000 or 10 %), 175 n.º 1, 3, 5, 6 (fiscal único pay caps),
177 (15-11-2018 deadline). Triaged: art. 182 (reference-only), see `results/triage/DL_33_2018_021.jsonl`.

## Modelling choices and readings
* Reporting periods are `(year, month)` pairs; "até ao dia N do mês seguinte" is `⟨y', m', N⟩` of the following
  month; "até ao final do mês seguinte" is the last day of that month. A submission is on time when its date is `≤`
  the deadline (the deadline day counts).
* Working days (art. 121 n.º 3, art. 128 n.º 2): weekdays that are not holidays; the holiday calendar is an input
  (`hol`), since the statute does not list holidays.
* Facts left to judgment ("situações excecionais devidamente fundamentadas", "relevante interesse público",
  "condições mais favoráveis", "imprescindível") are `Bool` inputs.
* Dates tied to the entry into force of the decree (art. 117, 118, 140 n.º 7) take that date as an input. Art. 104
  n.º 6 counts from publication; the publication date 2018-05-15 is the DR date shown in the DB header.
* Art. 111: amounts in cents; retention and repayment are kept exact (scaled by 100 and 10 000), no rounding.
* Art. 121 n.º 5 "mais de 50 % da área útil" is strict: exactly half the area is outside the regime.
* Art. 146 n.º 2: "despesa prevista para qualquer ano" is read as the maximum yearly planned expense; the 10 %
  test is `expense * 10 ≥ budget` (exact).
* Art. 175 n.º 6: read as 20 % plus 7 % per organic unit beyond the Serviços Centrais and the Serviços de Ação Social,
  capped at the Reitor/Presidente base salary. Whether the Serviços Centrais and Serviços de Ação Social count
  towards the "três ou mais unidades orgânicas" is not said; the number of units and the number beyond those two
  services are separate inputs (`units`, `extra`).

## Notes (not findings)
* Art. 104 n.º 4, 124 n.º 1, 128 n.º 3, 140 n.º 1 and 175 n.º 3 are limited by their text to 2018; only those
  paragraphs carry a year guard. The other paragraphs are not year-limited in their wording.
* Art. 104 n.º 10 ("a autorização a que se refere o n.º 5") is encoded as written: sanctions do not apply to
  amounts covered by an n.º 5 IGCP dispensation that cannot be individualised in budget execution.
* Art. 140 n.º 4 refers to "a autorização prevista no número anterior", but n.º 3 is about the parecer; the
  authorization is the one in n.º 1. Read as n.º 1 (the only authorization in the article); no rule changes.
* Art. 175 n.º 6: the cap binds (100 %) from 12 extra units on (`fiscalCap_saturates`); with 11 it is 97 %.
* Art. 146 n.º 4: the formula is "(ver documento original)" (missing in the DB); n.º 2 and 5 carry real rules and
  are formalized, the formula is not.

## Findings
None.

## Left out
Art. 104 n.º 11, 105 n.º 3, 5, 6, 110 n.º 1, 4, 6, 111 n.º 2, 112 n.º 2, 114 n.º 2, 6 to 8, 121 n.º 1 a)-d) content,
123 n.º 2, 3, 124 n.º 2 to 4, 128 n.º 1, 130 n.º 3 list (non-exhaustive, "designadamente"), 140 n.º 3, 144 n.º 4 to 6,
145 n.º 5 to 7, 146 n.º 3 and 4, 175 n.º 2 and 4: competences, content of documents, references, or the missing formula.
-/

namespace Law.Acts.DL_33_2018.P021

open Law

/-! ## Calendar helpers -/

/-- Month following `(y, m)`. -/
def nextMonth (y m : Nat) : Nat × Nat := if m ≥ 12 then (y + 1, 1) else (y, m + 1)

/-- Day `d` of the month after `(y, m)`. -/
def dayOfNextMonth (y m d : Nat) : Date := let p := nextMonth y m; ⟨p.1, p.2, d⟩

/-- Last day of the month after `(y, m)`. -/
def endOfNextMonth (y m : Nat) : Date :=
  let p := nextMonth y m; ⟨p.1, p.2, Date.daysInMonth p.1 p.2⟩

/-- Last month of quarter `q` (1..4). -/
def quarterEndMonth (q : Nat) : Nat := 3 * q

/-- Last day of quarter `q` of year `y`. -/
def quarterEnd (y q : Nat) : Date := ⟨y, 3 * q, Date.daysInMonth y (3 * q)⟩

/-- Act done at `act` is within `deadline` (deadline day included). -/
def onTime (deadline act : Date) : Bool := decide (act ≤ deadline)

/-- `t` minus `k` days. -/
def subDays (t : Date) (k : Nat) : Date := Date.ofDays (t.toDays - k)

/-- Working day: Monday to Friday and not a holiday (`hol` is the holiday calendar, an input). -/
def isWorkingDay (hol : Date → Bool) (t : Date) : Bool := t.weekday < 5 && !hol t

/-- Number of working days `t` with `a ≤ t < b`. -/
def countWorking (hol : Date → Bool) (a b : Date) : Nat :=
  ((List.range (b.toDays - a.toDays)).filter
    (fun i => isWorkingDay hol (Date.ofDays (a.toDays + i)))).length

/-- Publication date of DL 33/2018 (DR n.º 93/2018, Série I, 2018-05-15, as shown in the DB header). -/
def publication : Date := ⟨2018, 5, 15⟩

/-! ## Art. 104 — Unidade de tesouraria -/

/-- Source: DL 33/2018 [decreto] art. 104 n.º 4 (vigor 1900-01-01). Entities dispensed from the treasury-unity
principle during 2018 (alíneas a) to i)). -/
inductive Dispensed2018
  | schools | mneExternal | mdnExternal | dl133art29n3 | scml | cgaProtocol | portugalCapitalVentures
  | cplHeiBequests | significantCreditInstitutions
  deriving DecidableEq, Repr

/-- Source: DL 33/2018 [decreto] art. 104 n.º 4 (vigor 1900-01-01). Statutory dispensation applies only in 2018 and
only to a listed entity. -/
def statutoryDispensation (year : Nat) (e : Option Dispensed2018) : Bool := year == 2018 && e.isSome

/-- Source: DL 33/2018 [decreto] art. 104 n.º 1 (vigor 1900-01-01). Who must register, quarterly with the DGO, the
month-end balances of the three previous months: the art. 135 Budget-Law entities except non-reclassified public
entities. -/
def mustRegisterQuarterly (art135Entity nonReclassified : Bool) : Bool := art135Entity && !nonReclassified

/-- Source: DL 33/2018 [decreto] art. 104 n.º 5 (vigor 1900-01-01). An IGCP dispensation is valid only in duly
substantiated exceptional situations, at the request of the body, for at most two years (in months: ≤ 24). -/
def igcpDispensationValid (exceptionalFounded requested : Bool) (durationMonths : Nat) : Bool :=
  exceptionalFounded && requested && decide (durationMonths ≤ 24)

/-- Source: DL 33/2018 [decreto] art. 104 n.º 6 (vigor 1900-01-01). Request to the IGCP within 30 days after
publication of the decree. -/
def dispensationRequestDeadline : Date := Date.addDays publication 30

/-- Source: DL 33/2018 [decreto] art. 104 n.º 7 (vigor 1900-01-01). The n.º 1 / n.º 2 reporting duty survives any
dispensation: it depends only on the reporting status, never on `dispensed`. -/
def reportingDue (mustReport _dispensed : Bool) : Bool := mustReport

/-- Source: DL 33/2018 [decreto] art. 104 n.º 8 (vigor 1900-01-01). Income from cash held in breach of, or dispensed
from, the principle is delivered to the central treasury by the end of the month after it was obtained. -/
def incomeDeliveryDeadline (y m : Nat) : Date := endOfNextMonth y m

/-- Source: DL 33/2018 [decreto] art. 104 n.º 9 (vigor 1900-01-01). Delivery of income is due unless the finance
minister authorized a dispensation (exceptional cases: depositor/investor protection, excluded or dispensed entities). -/
def incomeDeliveryDue (inBreachOrDispensed : Bool) (ministerDispensation exceptionalCase : Bool) : Bool :=
  inBreachOrDispensed && !(ministerDispensation && exceptionalCase)

/-- Source: DL 33/2018 [decreto] art. 104 n.º 3 (vigor 1900-01-01). Failing n.º 1/n.º 2 or giving incorrect
information counts as breach of the principle (sanctions of art. 135 n.º 8 of the Budget Law). Also
DL 33/2018 [decreto] art. 104 n.º 10: sanctions do not apply to amounts under an n.º 5 authorization that cannot be
individualised in budget execution. -/
def sanctionsApply (breach reportFailure incorrectInfo coveredByN5 notIndividualisable : Bool) : Bool :=
  (breach || reportFailure || incorrectInfo) && !(coveredByN5 && notIndividualisable)

theorem dispensation_does_not_exempt_reporting (r d : Bool) : reportingDue r d = reportingDue r false := rfl

theorem statutory_dispensation_only_2018 (y : Nat) (e : Option Dispensed2018) (h : y ≠ 2018) :
    statutoryDispensation y e = false := by
  simp [statutoryDispensation, h]

theorem request_deadline_value : dispensationRequestDeadline = ⟨2018, 6, 14⟩ := by decide +kernel

/-! ## Art. 105 — Cartão «Tesouro Português» -/

/-- Source: DL 33/2018 [decreto] art. 105 n.º 1 (vigor 1900-01-01). A credit-card payment by an entity subject to
treasury unity is lawful only with the «Tesouro Português» card. -/
def cardPaymentAllowed (subjectToUnity usesTPCard : Bool) : Bool := !subjectToUnity || usesTPCard

/-- Source: DL 33/2018 [decreto] art. 105 n.º 2 (vigor 1900-01-01). The card must be used whenever it yields more
favourable acquisition conditions (judgment input). -/
def tpCardRequired (moreFavourable : Bool) : Bool := moreFavourable

/-- Source: DL 33/2018 [decreto] art. 105 n.º 4 (vigor 1900-01-01). IGCP must provide the card within one month of
the request (same day next month, clipped to month end). -/
def cardIssueDeadline (request : Date) : Date :=
  let p := nextMonth request.y request.m
  ⟨p.1, p.2, min request.d (Date.daysInMonth p.1 p.2)⟩

/-! ## Art. 109 — Fundos disponíveis, compromissos, pagamentos em atraso -/

/-- Source: DL 33/2018 [decreto] art. 109 n.º 1 (vigor 1900-01-01). Monthly registration by day 10 of the following
month, whether or not there are arrears. -/
def art109Deadline (y m : Nat) : Date := dayOfNextMonth y m 10

/-- Source: DL 33/2018 [decreto] art. 109 n.º 4 (vigor 1900-01-01). ACSS, DGAL, IGFSS and the regional subsector send
the compiled information to the DGO by day 15 of the same month. -/
def art109CompiledDeadline (y m : Nat) : Date := dayOfNextMonth y m 15

/-- Source: DL 33/2018 [decreto] art. 109 n.º 2 (vigor 1900-01-01). Municipalities/parishes that met art. 82 n.º 5
of the Budget Law and are outside Lei 8/2012 and DL 127/2012 need not send the available-funds map; arrears are
always reported. Returns (fundsMapDue, arrearsDue). -/
def localReportingDue (metArt82n5 outsideLei8DL127 : Bool) : Bool × Bool :=
  (!(metArt82n5 && outsideLei8DL127), true)

theorem arrears_always_reported (a b : Bool) : (localReportingDue a b).2 = true := rfl

/-! ## Art. 110 — Serviços e fundos autónomos (SIGO) -/

/-- Source: DL 33/2018 [decreto] art. 110 n.º 2 (vigor 1900-01-01). Monthly budget execution and changes in SIGO by
day 8 of the following month. -/
def sfaMonthlyDeadline (y m : Nat) : Date := dayOfNextMonth y m 8

/-- Source: DL 33/2018 [decreto] art. 110 n.º 3 (vigor 1900-01-01). Quarterly execution report by day 30 of the month
after the quarter, unless the entity is one of those in art. 33 (then `none`). -/
def sfaQuarterlyReportDeadline (y q : Nat) (art33Entity : Bool) : Option Date :=
  if art33Entity then none else some (dayOfNextMonth y (quarterEndMonth q) 30)

/-- Source: DL 33/2018 [decreto] art. 110 n.º 5 (vigor 1900-01-01). Quarterly analytic trial balance by the end of
the month after the quarter. -/
def sfaTrialBalanceDeadline (y q : Nat) : Date := endOfNextMonth y (quarterEndMonth q)

/-! ## Art. 111 — Ministério da Saúde -/

/-- Source: DL 33/2018 [decreto] art. 111 n.º 1 (vigor 1900-01-01). Monthly accounts to ACSS by day 10 of the
following month. -/
def msAccountsDeadline (y m : Nat) : Date := dayOfNextMonth y m 10

/-- Source: DL 33/2018 [decreto] art. 111 n.º 3 (vigor 1900-01-01). ACSS sends SNS national-accounts execution to
the DGO by day 15. -/
def acssToDgoDeadline (y m : Nat) : Date := dayOfNextMonth y m 15

/-- Who retains, under art. 111 n.º 4 a)/b). -/
inductive MsSector | see | spa deriving DecidableEq, Repr

/-- Source: DL 33/2018 [decreto] art. 111 n.º 4 (vigor 1900-01-01). Retaining body: ACSS for SEE entities, DGO for
SPA institutions. -/
def retainingBody : MsSector → String
  | .see => "ACSS"
  | .spa => "DGO"

/-- Source: DL 33/2018 [decreto] art. 111 n.º 4 (vigor 1900-01-01). Total or partial failure to report means retention
of 25 % of the monthly transfer, in the following month. Result ×100 (exact, cents). -/
def retentionX100 (monthlyTransfer : Cents) (failed : Bool) : Int :=
  if failed then monthlyTransfer * 25 else 0

/-- Source: DL 33/2018 [decreto] art. 111 n.º 5 (vigor 1900-01-01). Retained amounts are repaid the month after the
information is supplied; only 90 % on reiterated failure. Result ×10 000 (exact, cents). -/
def repaymentX10000 (monthlyTransfer : Cents) (failed reiterated : Bool) : Int :=
  retentionX100 monthlyTransfer failed * (if reiterated then 90 else 100)

/-- Permanent loss (×10 000): 2,5 % of the monthly transfer on reiterated failure, nothing otherwise. -/
theorem permanent_loss (t : Cents) (reit : Bool) :
    retentionX100 t true * 100 - repaymentX10000 t true reit = if reit then t * 250 else 0 := by
  cases reit <;> simp [retentionX100, repaymentX10000] <;> omega

/-! ## Art. 112 — Regiões autónomas -/

/-- Source: DL 33/2018 [decreto] art. 112 n.º 1 b) (vigor 1900-01-01). Monthly execution by day 15 of the following
month. -/
def raMonthlyDeadline (y m : Nat) : Date := dayOfNextMonth y m 15

/-- Source: DL 33/2018 [decreto] art. 112 n.º 1 d) (vigor 1900-01-01). Reclassified entities: by the end of the month
after the quarter. -/
def raReclassifiedDeadline (y q : Nat) : Date := endOfNextMonth y (quarterEndMonth q)

/-! ## Art. 114 — Autarquias locais e setor local -/

/-- Source: DL 33/2018 [decreto] art. 114 n.º 3 (vigor 1900-01-01). Commitments and arrears, monthly, by day 10 of the
following month. -/
def localArrearsDeadline (y m : Nat) : Date := dayOfNextMonth y m 10

/-- Source: DL 33/2018 [decreto] art. 114 n.º 4 (vigor 1900-01-01). Parishes' cash-flow maps (and, under
DL 33/2018 [decreto] art. 114 n.º 5, intermunicipal entities' loans and debt): within the 10 days after the quarter. -/
def quarterlyLocalDeadline (y q : Nat) : Date := Date.addDays (quarterEnd y q) 10

/-! ## Art. 115 — Segurança social -/

/-- Source: DL 33/2018 [decreto] art. 115 n.º 1 (vigor 1900-01-01). Institutions report to IGFSS by the seventh day
of the following month. -/
def ssInstitutionsDeadline (y m : Nat) : Date := dayOfNextMonth y m 7

/-- Source: DL 33/2018 [decreto] art. 115 n.º 2 b) (vigor 1900-01-01). IGFSS monthly execution by day 18. -/
def igfssMonthlyDeadline (y m : Nat) : Date := dayOfNextMonth y m 18

/-- Source: DL 33/2018 [decreto] art. 115 n.º 2 c) (vigor 1900-01-01). Quarterly execution by day 18 of the month
after the quarter. -/
def igfssQuarterlyDeadline (y q : Nat) : Date := dayOfNextMonth y (quarterEndMonth q) 18

/-- Source: DL 33/2018 [decreto] art. 115 n.º 2 d) (vigor 1900-01-01). Annual forecast (and, under n.º 2 f), debt and
assets) by the end of the month after the quarter. -/
def igfssForecastDeadline (y q : Nat) : Date := endOfNextMonth y (quarterEndMonth q)

/-- Source: DL 33/2018 [decreto] art. 115 n.º 2 e) (vigor 1900-01-01). Debt data under Reg. 3605/93: by 31 January
and 31 July of year `y`. -/
def igfssDebtDeadlines (y : Nat) : List Date := [⟨y, 1, 31⟩, ⟨y, 7, 31⟩]

theorem institutions_before_igfss (y m : Nat) :
    ssInstitutionsDeadline y m < igfssMonthlyDeadline y m := by
  show Date.key _ < Date.key _
  simp [ssInstitutionsDeadline, igfssMonthlyDeadline, dayOfNextMonth, Date.key]

/-! ## Art. 117 and 118 — Disability and domestic-violence budget information -/

/-- Source: DL 33/2018 [decreto] art. 117 (vigor 1900-01-01). Allocations within 60 days of entry into force;
execution by 2019-02-28. Also DL 33/2018 [decreto] art. 118 a) and b) (vigor 1900-01-01) (same deadlines). -/
def allocationDeadline (entryIntoForce : Date) : Date := Date.addDays entryIntoForce 60

/-- Source: DL 33/2018 [decreto] art. 117 (vigor 1900-01-01). Execution information deadline (also art. 118 b)). -/
def executionInfoDeadline : Date := ⟨2019, 2, 28⟩

/-! ## Art. 121 — Utilização de curta duração -/

/-- Source: DL 33/2018 [decreto] art. 121 n.º 5 (vigor 1900-01-01). The regime applies only when the use covers more
than 50 % of the useful area. -/
def shortUseRegimeApplies (usedArea usefulArea : Nat) : Bool := decide (usedArea * 2 > usefulArea)

/-- Source: DL 33/2018 [decreto] art. 121 n.º 2 (vigor 1900-01-01). Payment must precede the start of use. -/
def paymentTimely (payment start : Date) : Bool := decide (payment ≤ start)

/-- Source: DL 33/2018 [decreto] art. 121 n.º 4 (vigor 1900-01-01). Delivery to the DGTF (n.º 3) is due only if the
regime applies (n.º 5), the body is not a higher-education institution (n.º 6) and the semester's amount for
art. 6 n.º 7 b)-e) exceeds € 500. -/
def dgtfDeliveryDue (usedArea usefulArea : Nat) (higherEducation : Bool) (semesterAmount : Cents) : Bool :=
  shortUseRegimeApplies usedArea usefulArea && !higherEducation && decide (semesterAmount > 50000)

/-- Source: DL 33/2018 [decreto] art. 121 n.º 3 (vigor 1900-01-01). Delivery on time: by the 10th working day of the
following semester, i.e. fewer than 10 working days elapsed from the semester start before the delivery day. -/
def dgtfDeliveryOnTime (hol : Date → Bool) (semesterStart delivery : Date) : Bool :=
  decide (semesterStart ≤ delivery) && decide (countWorking hol semesterStart delivery < 10)

theorem half_area_outside (a : Nat) : shortUseRegimeApplies a (2 * a) = false := by
  simp [shortUseRegimeApplies]; omega

theorem five_hundred_euro_exempt (u f : Nat) (h : Bool) : dgtfDeliveryDue u f h 50000 = false := by
  simp [dgtfDeliveryDue]

/-! ## Art. 123 — Receitas de operações imobiliárias -/

/-- Source: DL 33/2018 [decreto] art. 123 n.º 1 (vigor 1900-01-01). Detailed lease-revenue information to the DGTF by
2018-06-30. -/
def realEstateInfoDeadline : Date := ⟨2018, 6, 30⟩

/-! ## Art. 124 — Princípio da onerosidade -/

/-- Source: DL 33/2018 [decreto] art. 124 n.º 1 (vigor 1900-01-01). In 2018 the DGTF notifies payment of contrapartidas
liquidated, communicated and due in 2014-2017 and unpaid by 2017-12-31. -/
def onerosityNotification (year dueYear : Nat) (liquidatedCommunicated : Bool) (paidBy : Option Date) : Bool :=
  year == 2018 && decide (2014 ≤ dueYear ∧ dueYear ≤ 2017) && liquidatedCommunicated &&
    (match paidBy with
     | some p => !decide (p ≤ ⟨2017, 12, 31⟩)
     | none => true)

/-- Source: DL 33/2018 [decreto] art. 124 n.º 5 (vigor 1900-01-01). The MNE is exempt from onerosity only for the rent
in the cession of the CPLP / North-South Centre premises. -/
def onerosityApplies (isMNE isCplpCessionRent : Bool) : Bool := !(isMNE && isCplpCessionRent)

/-! ## Art. 126 — Leases 1990-2005 -/

/-- Source: DL 33/2018 [decreto] art. 126 n.º 1 (vigor 1900-01-01). Renewal of leases for public services concluded
1990-2005 needs a DGTF opinion unless one was requested in earlier years. -/
def renewalNeedsOpinion (concludedYear : Nat) (requestedBefore : Bool) : Bool :=
  decide (1990 ≤ concludedYear ∧ concludedYear ≤ 2005) && !requestedBefore

/-- Source: DL 33/2018 [decreto] art. 126 n.º 2 (vigor 1900-01-01). The contract goes to the DGTF 90 days before the
start of the period for opposing renewal. -/
def leaseRemitDeadline (oppositionPeriodStart : Date) : Date := subDays oppositionPeriodStart 90

/-! ## Art. 128 — Consulta ao mercado -/

/-- Source: DL 33/2018 [decreto] art. 128 n.º 2 (vigor 1900-01-01). The proposal period (announcement day excluded,
last day included) must have at least 10 working days. -/
def proposalPeriodOk (hol : Date → Bool) (announcement lastDay : Date) : Bool :=
  decide (10 ≤ countWorking hol (Date.addDays announcement 1) (Date.addDays lastDay 1))

/-- Source: DL 33/2018 [decreto] art. 128 n.º 3 (vigor 1900-01-01). Market consultation is required (art. 34 of
DL 280/2007) unless: the counterparty is the State, an IP or an SEE company (n.º 4); or a dispensation was granted
before entry into force (n.º 5); the art. 36 dispensation mechanism is unavailable in 2018 (n.º 3). -/
def consultationRequired (year : Nat) (counterpartyPublic art36Dispensation dispensedBeforeEntry : Bool) : Bool :=
  !counterpartyPublic && !dispensedBeforeEntry && !(art36Dispensation && year != 2018)

theorem no_art36_dispensation_in_2018 (d : Bool) :
    consultationRequired 2018 false d false = true := by
  cases d <;> rfl

/-! ## Art. 130 — Postos de atendimento -/

/-- Source: DL 33/2018 [decreto] art. 130 n.º 1 (vigor 1900-01-01). AMA issues its opinion within 20 days. -/
def amaOpinionDeadline (request : Date) : Date := Date.addDays request 20

/-- Source: DL 33/2018 [decreto] art. 130 n.º 4 (vigor 1900-01-01). Concluding, renewing or ending a lease for a
public service point is valid only after prior communication to the DGTF (n.º 2) and a prior favourable AMA opinion
(n.º 1); otherwise null. -/
def servicePointLeaseValid (isServicePoint communicatedDGTF favourableAMA : Bool) : Bool :=
  !isServicePoint || (communicatedDGTF && favourableAMA)

/-! ## Art. 137 — Assistentes operacionais -/

/-- Source: DL 33/2018 [decreto] art. 137 (vigor 1900-01-01). An operational assistant paid the RMMG who reaches the
points for mandatory repositioning goes to the first position (ascending pay table) giving at least € 28 more than
the RMMG. -/
def repositioning (rmmg : Cents) (table : List Cents) : Option Cents :=
  table.find? (fun p => decide (p ≥ rmmg + 2800))

theorem repositioning_impulse (rmmg : Cents) (table : List Cents) (p : Cents)
    (h : repositioning rmmg table = some p) : p ≥ rmmg + 2800 := by
  unfold repositioning at h
  have := List.find?_some h
  simpa using this

/-! ## Art. 140 — Controlo de recrutamento -/

/-- Cumulative requirements of art. 140 n.º 1 a) to e). -/
structure RecruitReqs where
  publicInterest : Bool
  noExistingStaff : Bool
  budgetCover : Bool
  lei57Info : Bool
  sectorMinisterOpinion : Bool

/-- All of a) to e). -/
def RecruitReqs.all (r : RecruitReqs) : Bool :=
  r.publicInterest && r.noExistingStaff && r.budgetCover && r.lei57Info && r.sectorMinisterOpinion

/-- Source: DL 33/2018 [decreto] art. 140 n.º 1 (vigor 1900-01-01). In 2018 the finance/AP minister may authorize
competitions for candidates without an indefinite public-employment bond only in exceptional, substantiated cases with
all of a) to e). Also DL 33/2018 [decreto] art. 140 n.º 9 (vigor 1900-01-01): not applicable to the local subsector. -/
def recruitmentAuthorizable (year : Nat) (localSubsector exceptional : Bool) (r : RecruitReqs) : Bool :=
  !localSubsector && year == 2018 && exceptional && r.all

/-- Source: DL 33/2018 [decreto] art. 140 n.º 4 (vigor 1900-01-01). If one year after the authorization the final list
is not homologated, a new authorization is needed to continue (also for competitions running at entry into force,
DL 33/2018 [decreto] art. 140 n.º 7). -/
def needsReauthorization (authorization today : Date) (listHomologated : Bool) : Bool :=
  !listHomologated && decide (⟨authorization.y + 1, authorization.m, authorization.d⟩ ≤ today)

/-- Source: DL 33/2018 [decreto] art. 140 n.º 5 (vigor 1900-01-01). Research institutions may hire fixed-term
researchers without the minister's opinion if needed for programmes and paid exclusively from FCT transfers,
own programme revenue, or EU/international funds. -/
def researcherHireWithoutOpinion (needed : Bool) (fct ownProgramme euFunds other : Bool) : Bool :=
  needed && (fct || ownProgramme || euFunds) && !other

/-- Source: DL 33/2018 [decreto] art. 140 n.º 8 (vigor 1900-01-01). Camões may open fixed-term competitions in its
cooperation projects without the minister's opinion, if needed, within the projects' term, and with a) to e). -/
def camoesRecruitment (needed withinTerm : Bool) (r : RecruitReqs) : Bool := needed && withinTerm && r.all

/-- Source: DL 33/2018 [decreto] art. 140 n.º 6 (vigor 1900-01-01). Hirings from competitions in breach are null. -/
def hiringValid140 (lawfulCompetition : Bool) : Bool := lawfulCompetition

/-! ## Art. 144 — Pessoas coletivas públicas e setor público empresarial -/

/-- Requirements of art. 144 n.º 3 a) to d). -/
structure Reqs144 where
  inBudget : Bool
  indispensable : Bool
  noMobilityStaff : Bool
  lei57Info : Bool

/-- Source: DL 33/2018 [decreto] art. 144 n.º 1 (vigor 1900-01-01). A recruitment is lawful when (n.º 1-2) expressly
authorized in the approved activity plan, backed by cost-benefit analysis, with c) and d); or (n.º 3) authorized by the
finance minister after the sector minister, exceptional, with public interest and a) to d); or (n.º 7) a bond of up to
six months including renewals under Lei 4/2008, authorized by the management body with a), b) and d).
Also DL 33/2018 [decreto] art. 144 n.º 9 (vigor 1900-01-01): otherwise null. -/
def recruitment144Valid (planAuthorized costBenefit : Bool) (financeAuth sectorDispatch exceptional : Bool)
    (lei4Bond : Bool) (durationMonths : Nat) (boardAuth : Bool) (r : Reqs144) : Bool :=
  (planAuthorized && costBenefit && r.noMobilityStaff && r.lei57Info) ||
  (financeAuth && sectorDispatch && exceptional && costBenefit &&
    r.inBudget && r.indispensable && r.noMobilityStaff && r.lei57Info) ||
  (lei4Bond && decide (durationMonths ≤ 6) && boardAuth && r.inBudget && r.indispensable && r.lei57Info)

/-- The short-bond route (n.º 7) does not need requirement c). -/
theorem short_bond_skips_c (r : Reqs144) (h : r.inBudget ∧ r.indispensable ∧ r.lei57Info) :
    recruitment144Valid false false false false false true 6 true { r with noMobilityStaff := false } = true := by
  obtain ⟨a, b, d⟩ := h
  simp [recruitment144Valid, a, b, d]

/-! ## Art. 145 — Gastos operacionais do SEE -/

/-- Source: DL 33/2018 [decreto] art. 145 n.º 1 (vigor 1900-01-01). The corrected operating-cost / turnover ratio must
not exceed 2017's (cross-multiplied; turnovers positive), unless an alternative indicator was authorized (n.º 2). -/
def ratioOk (costs turnover costs17 turnover17 : Cents) (altIndicator : Bool) : Bool :=
  altIndicator || decide (costs * turnover17 ≤ costs17 * turnover)

/-- Source: DL 33/2018 [decreto] art. 145 n.º 3 (vigor 1900-01-01). Each of the corrected personnel, travel/fleet and
studies/consultancy costs must not exceed 2017, unless the finance minister authorized an increase on cost-benefit
grounds (DL 33/2018 [decreto] art. 145 n.º 4). -/
def costItemOk (amount amount17 : Cents) (authorizedIncrease : Bool) : Bool :=
  authorizedIncrease || decide (amount ≤ amount17)

/-! ## Art. 146 — Endividamento do SEE -/

/-- Source: DL 33/2018 [decreto] art. 146 n.º 2 (vigor 1900-01-01). New investment with material expression: not in
last year's investment plan and some yearly planned expense ≥ € 10 000 000 or ≥ 10 % of the annual budget. Such
investments are excluded from the debt-growth computation (DL 33/2018 [decreto] art. 146 n.º 1). -/
def materialInvestment (inPreviousPlan : Bool) (maxYearExpense annualBudget : Cents) : Bool :=
  !inPreviousPlan && decide (maxYearExpense ≥ 1000000000 ∨ maxYearExpense * 10 ≥ annualBudget)

/-- Source: DL 33/2018 [decreto] art. 146 n.º 5 (vigor 1900-01-01). Financing of the financial public companies of
annex III is not counted in debt growth. -/
def financingCounted (annexIIIFinancial : Bool) : Bool := !annexIIIFinancial

/-- For budgets up to € 100 000 000 the 10 % test decides alone. -/
theorem small_budget_relative (e b : Int) (hb : b ≤ 10000000000) :
    materialInvestment false e b = decide (e * 10 ≥ b) := by
  simp only [materialInvestment, Bool.not_false, Bool.true_and]
  apply decide_eq_decide.mpr
  constructor
  · rintro (h | h)
    · have h' : (1000000000 : Int) ≤ e := h
      omega
    · exact h
  · intro h; exact Or.inr h

/-! ## Art. 175 — Normas interpretativas -/

/-- Source: DL 33/2018 [decreto] art. 175 n.º 1 (vigor 1900-01-01). In centralised purchases the thresholds of arts. 17
and 22 of DL 197/99 are checked against each entity's own share of the expense. -/
def centralisedWithinLimit (entityShare limit : Cents) : Bool := decide (entityShare ≤ limit)

/-- Source: DL 33/2018 [decreto] art. 175 n.º 3 (vigor 1900-01-01). ANAC may fund aerodrome-safety costs on the
Bragança–Portimão PSO route only during 2018. -/
def anacSafetyFunding (year : Nat) (pso : Bool) : Bool := year == 2018 && pso

/-- Source: DL 33/2018 [decreto] art. 175 n.º 5 (vigor 1900-01-01). Fiscal-único monthly pay cap, in milli-percent of
the Reitor/Presidente base salary: 20 %; under DL 33/2018 [decreto] art. 175 n.º 6 (vigor 1900-01-01), institutions
with three or more autonomous organic units add 7 % per unit beyond the Serviços Centrais and Serviços de Ação Social,
never above 100 %. -/
def fiscalCap (units extra : Nat) : Int :=
  if units ≥ 3 then min (20000 + 7000 * (extra : Int)) 100000 else 20000

/-- Pay is within the cap: `pay * 100000 ≤ base * cap`. -/
def fiscalPayOk (units extra : Nat) (base pay : Cents) : Bool :=
  decide (pay * 100000 ≤ base * fiscalCap units extra)

theorem fiscalCap_le_full (u e : Nat) : fiscalCap u e ≤ 100000 := by
  unfold fiscalCap; split
  · simp only [Int.min_def]; split <;> omega
  · omega

theorem fiscalCap_saturates (u e : Nat) (hu : 3 ≤ u) (he : 12 ≤ e) : fiscalCap u e = 100000 := by
  unfold fiscalCap; rw [if_pos hu]; simp only [Int.min_def]; split <;> omega

theorem fiscalCap_eleven (u : Nat) (hu : 3 ≤ u) : fiscalCap u 11 = 97000 := by
  unfold fiscalCap; rw [if_pos hu]; decide

/-! ## Art. 177 — Encargos plurianuais -/

/-- Source: DL 33/2018 [decreto] art. 177 n.º 1 (vigor 1900-01-01). Multi-year commitments with 2018 expense that need
finance-minister authorization go to the MF by 2018-11-15; under DL 33/2018 [decreto] art. 177 n.º 2 they may be
stopped if the DGO central database is not up to date. Returns whether the process may proceed. -/
def multiyearMayProceed (submitted : Date) (dbUpToDate stoppedByMF : Bool) : Bool :=
  onTime ⟨2018, 11, 15⟩ submitted && (dbUpToDate || !stoppedByMF)

end Law.Acts.DL_33_2018.P021
