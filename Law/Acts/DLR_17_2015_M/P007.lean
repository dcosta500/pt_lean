import Law.Common

/-!
# DLR 17/2015/M (Madeira regional budget for 2016), batch 007

Articles formalized (all `[corpo]`): 7, 8, 10, 11, 23, 24, 26, 27, 28, 29, 32, 38, 40, 44, 46, 50, 54, 69, 72.
Triaged: none (every article carries a decidable rule: a ceiling, a tier, a deadline, an authorisation
condition or a nullity sanction).

Modelling choices and readings
* Money in cents (`Cents`), rates in milli-percent (`Rate`, 1 % = 1000); `scaled x r = x * r` is in
  10⁻⁵ cent and is never rounded (the statute does not say how to round).
* Amounts the text leaves to another act are parameters: the net-debt increase "resultante da lei que
  aprova o Orçamento do Estado para 2016" (art. 7 n.º 1), the unused PAEF balances (art. 7 n.º 2), the
  ceiling of DL 11/2012 (art. 46 n.º 4), the ajudas de custo of Portaria 1553-D/2008 (art. 46 n.º 5),
  the annual salary plus representation allowance of the President of the Regional Government (art. 50).
* Judgment calls ("situações excecionais", "relevante interesse público", "devidamente justificados",
  "ponha em causa a viabilidade") are `Bool` inputs. Business days (art. 26) are an input predicate.
* Art. 28 n.º 2: the 10 % margin is read literally as 10 % "do limite da competência inicial" (of the
  tier ceiling, not of the original contract value).
* Art. 38 n.º 1 ceiling: the comparison base of n.º 3 (the amount of the last year with support) is an
  input; n.º 5's "majorado até 10 %" is applied to the base of n.º 4 for private schools / IPSS.
* Art. 72: the substitution ends at the earlier of the new appointment and 31-12-2016; effects from
  31-12-2015 (n.º 4).

Theorems worth reading
* `art28_total_can_reach_110pct`: under art. 28 n.º 2 the original competent body can authorise
  original + additions up to 110 % of its own ceiling (e.g. € 165 000 for a director).
* `art28_director_above_art27_needs_srf`: a director authorising a € 150 000 activity-plan expense
  (art. 28 n.º 1 a)) still needs the finance secretary's prior authorisation of art. 32 (> € 100 000).
* `art28_no_entity_above_300k`: n.º 3 sends an excess to the entity competent "nos termos do n.º 1" for
  the total, but n.º 1 names nobody above € 300 000 (note only; art. 27 e) "Sem limite, o Conselho do
  Governo Regional" covers it).
* `art27_conselho_always_competent`, `art27_monotone`: tiers are nested.
* `art23_freeze_at_most_full`, `art23_excluded_never_frozen`.
* `art44_doctors_skip_one_for_two`, `art44_teachers_skip_one_for_two`.
* `art72_substitution_ends_by_2016`, `art24_art69_same_deadline`.

Notes (not findings)
* Art. 50 n.º 3 says "O disposto no número anterior" (n.º 2, the exclusions) is applicable to situations
  already constituted; the drafting presumably means n.º 1. It changes nothing: n.º 1 already applies
  "durante o ano de 2016" to everyone in its scope.
* Art. 44 n.º 7 makes nullity follow from a violation of "n.os 1 a 3"; the teachers' rule of n.º 4 is
  outside the list, but teachers' procedures are still authorised under n.º 2, so a violation of n.º 2
  remains a nullity. n.º 2 names "o membro do Governo" (singular), n.º 6 "aos membros do Governo"
  (plural).
* Art. 26 n.º 2 and art. 54 n.º 1-3, n.º 5-7 are reporting obligations without deadlines (except the
  quarterly SITEPR upload); only the decidable parts are encoded.
* Articles 38, 46 and 50 are expressly limited to 2016 ("em 2016", "Durante o ano de 2016"), and the
  whole act is the 2016 budget, but they carry real rules, so they are formalized rather than triaged.
* Art. 23 n.º 3-5 (extra freezes, substitution, unfreezing) are discretionary powers; only n.º 4's
  equal-total condition is encoded.

Left out: art. 11 n.º 2 (renegotiation power), art. 29 n.º 3 (competence for ISSM), art. 38 n.º 6,
art. 40 n.º 1, 3, 5, art. 46 n.º 2, art. 72 n.º 2 (organisational).
-/

namespace Law.Acts.DLR_17_2015_M.P007

open Law

/-- Whole euros to cents. -/
def euro (e : Int) : Cents := e * 100

/-! ## Art. 7-8: net borrowing and loans -/

/-- Source: DLR 17/2015/M [corpo] art. 7 n.º 1 e n.º 2 (vigor 1900-01-01). Ceiling on the increase of regional net debt: the amount fixed by the 2016 State Budget law plus the unused PAEF balances planned to the end of 2015. -/
def netDebtIncreaseCeiling (stateBudgetAmount unusedPaefBalances : Cents) : Cents :=
  stateBudgetAmount + unusedPaefBalances

/-- Source: DLR 17/2015/M [corpo] art. 8 (vigor 1900-01-01). Maximum term, in years, of amortisable loans. -/
def maxLoanTermYears : Nat := 30

structure LoanCeilingInputs where
  /-- a) net-debt increase resulting from art. 7 -/
  art7Increase : Cents
  /-- b) regularisation of overdue debt and liabilities, including debt substitution -/
  regularisation : Cents
  /-- c) amortisations of regional public debt during the year -/
  amortisations : Cents
  /-- d) other debt-reducing operations, at market acquisition cost -/
  otherReductions : Cents

/-- Source: DLR 17/2015/M [corpo] art. 8 a) b) c) d) (vigor 1900-01-01). Ceiling on loans: the sum of the four amounts. -/
def loanCeiling (i : LoanCeilingInputs) : Cents :=
  i.art7Increase + i.regularisation + i.amortisations + i.otherReductions

/-- Source: DLR 17/2015/M [corpo] art. 8 (vigor 1900-01-01). A loan is authorised if its term is at most 30 years and the total contracted stays within the ceiling. -/
def loanAuthorised (i : LoanCeilingInputs) (termYears : Nat) (totalContracted : Cents) : Bool :=
  decide (termYears ≤ maxLoanTermYears) && decide (totalContracted ≤ loanCeiling i)

/-! ## Art. 10: borrowing by regional entities -/

structure Entity where
  /-- integrated in the general government perimeter (national accounts) -/
  inGeneralGov : Bool
  /-- company of the regional business sector -/
  regionalCompany : Bool
  /-- public entity -/
  publicEntity : Bool
  /-- negative equity on an annual basis -/
  negativeEquity : Bool

inductive FinOp where
  | creditInstitutionLoan (termMonths : Nat)
  | otherFinancing (termMonths : Nat)
  | derivative
  deriving Repr, DecidableEq

/-- Source: DLR 17/2015/M [corpo] art. 10 n.º 1 e n.º 2 (vigor 1900-01-01). Prior authorisation of the finance secretary is required: every financing or derivative of a general-government entity; credit-institution financing of a non-GG regional company with negative equity. -/
def art10NeedsAuthorisation (e : Entity) (op : FinOp) : Bool :=
  e.inGeneralGov ||
  (!e.inGeneralGov && e.regionalCompany && e.negativeEquity &&
    match op with | .creditInstitutionLoan _ => true | _ => false)

/-- Source: DLR 17/2015/M [corpo] art. 10 n.º 3 (vigor 1900-01-01). Favourable prior opinion required for financing over one year, or derivatives, by public entities outside the GG perimeter. -/
def art10NeedsFavourableOpinion (e : Entity) (op : FinOp) : Bool :=
  e.publicEntity && !e.inGeneralGov &&
  match op with
  | .creditInstitutionLoan t => decide (t > 12)
  | .otherFinancing t => decide (t > 12)
  | .derivative => true

/-- Source: DLR 17/2015/M [corpo] art. 10 n.º 4 (vigor 1900-01-01). The act is effective only if every required authorisation/opinion was obtained; otherwise ineffective. -/
def art10Effective (e : Entity) (op : FinOp) (authorised favourableOpinion : Bool) : Bool :=
  (!art10NeedsAuthorisation e op || authorised) && (!art10NeedsFavourableOpinion e op || favourableOpinion)

/-! ## Art. 11: active Treasury operations -/

/-- Source: DLR 17/2015/M [corpo] art. 11 n.º 1 (vigor 1900-01-01). Ceiling on active operations: € 100 million. -/
def activeOpsCeiling : Cents := euro 100000000

/-- Source: DLR 17/2015/M [corpo] art. 11 n.º 1 (vigor 1900-01-01). Active operations within ceiling, counting capitalised interest but not treasury placements nor restructurings/consolidations of credits. -/
def activeOpsWithinCeiling (principal capitalisedInterest treasuryPlacements restructurings : Cents) : Bool :=
  let _excluded := treasuryPlacements + restructurings
  decide (principal + capitalisedInterest ≤ activeOpsCeiling)

/-! ## Art. 23: budget freezes (cativações) -/

inductive Rubric where
  | overtime            -- 01.02.02
  | otherAllowances     -- 01.02.14
  | goodsAndServices    -- 02.01.00 / 02.02.00
  | currentTransfers (forISFAStaff : Bool)  -- 04
  | subsidies           -- 05
  | capitalGoods (code070107or070108 : Bool) -- 07
  | capitalTransfers (cofinanced : Bool)     -- 08
  | cohesionFundRUP     -- art. 49 LO 2/2013
  | other
  deriving Repr, DecidableEq

/-- Source: DLR 17/2015/M [corpo] art. 23 n.º 1 a) b) c) d) e) f) g) h) (vigor 1900-01-01). Freeze rate (milli-percent) per rubric. -/
def freezeRate : Rubric → Rate
  | .overtime => 40000
  | .otherAllowances => 20000
  | .goodsAndServices => 20000
  | .currentTransfers forStaff => if forStaff then 0 else 20000
  | .subsidies => 30000
  | .capitalGoods special => if special then 100000 else 20000
  | .capitalTransfers cof => if cof then 0 else 20000
  | .cohesionFundRUP => 100000
  | .other => 0

/-- Source: DLR 17/2015/M [corpo] art. 23 n.º 2 (vigor 1900-01-01). Appropriations excluded from the freeze: prior-year debts, water/electricity/communications, multi-year charges in execution at the start of 2016. -/
def freezeExcluded (priorYearDebt utilities multiYearInExecution : Bool) : Bool :=
  priorYearDebt || utilities || multiYearInExecution

/-- Source: DLR 17/2015/M [corpo] art. 23 n.º 1 e n.º 2 (vigor 1900-01-01). Frozen amount of an appropriation (10⁻⁵ cent). -/
def frozenAmount (r : Rubric) (appropriation : Cents) (excluded : Bool) : Int :=
  if excluded then 0 else scaled appropriation (freezeRate r)

/-- Source: DLR 17/2015/M [corpo] art. 23 n.º 4 (vigor 1900-01-01). Substitution of frozen rubrics is allowed only if the global frozen amount is identical. -/
def substitutionAllowed (originalTotal substituteTotal : Cents) : Bool :=
  originalTotal == substituteTotal

theorem art23_freeze_at_most_full (r : Rubric) : 0 ≤ freezeRate r ∧ freezeRate r ≤ 100000 := by
  cases r <;> simp [freezeRate] <;> split <;> decide

theorem art23_excluded_never_frozen (r : Rubric) (a : Cents) : frozenAmount r a true = 0 := rfl

/-! ## Art. 24 and 69: dates -/

/-- Source: DLR 17/2015/M [corpo] art. 24 n.º 1 (vigor 1900-01-01). Deadline to deliver SFA own-revenue balances to the regional treasury. -/
def balancesDeadline : Date := ⟨2017, 3, 31⟩

/-- Source: DLR 17/2015/M [corpo] art. 24 n.º 1 e n.º 2 (vigor 1900-01-01). Delivery duty is met if delivered by 31-03-2017, or dispensed by the finance secretary in exceptional justified cases. -/
def balancesCompliant (deliveredOn : Option Date) (exceptionalJustified dispensed : Bool) : Bool :=
  (exceptionalJustified && dispensed) ||
  match deliveredOn with
  | some d => decide (d ≤ balancesDeadline)
  | none => false

/-- Source: DLR 17/2015/M [corpo] art. 24 n.º 3 (vigor 1900-01-01). Earmarked balances may be reassigned only once the conditions of n.º 2 hold and by reasoned despacho. -/
def earmarkedReassignmentAllowed (exceptionalJustified dispensed reasonedDespacho : Bool) : Bool :=
  exceptionalJustified && dispensed && reasonedDespacho

/-- Source: DLR 17/2015/M [corpo] art. 69 (vigor 1900-01-01). Revenue collected in 2016 and deposited by 31-03-2017 may be referred to 31-12-2016. -/
def revenueMayBeBackdated (collectedOn depositedOn : Date) : Bool :=
  collectedOn.y == 2016 && decide (depositedOn ≤ ⟨2017, 3, 31⟩)

theorem art24_art69_same_deadline :
    revenueMayBeBackdated ⟨2016, 6, 1⟩ balancesDeadline = true ∧
    revenueMayBeBackdated ⟨2016, 6, 1⟩ (Date.addDays balancesDeadline 1) = false := by decide

/-! ## Art. 26: monthly reporting deadline -/

/-- The month following `(y, m)`. -/
def nextMonth (y m : Nat) : Nat × Nat := if m = 12 then (y + 1, 1) else (y, m + 1)

/-- The `n`-th business day (1-based) of a month, given a business-day predicate. -/
def nthBusinessDay (isBD : Date → Bool) (y m n : Nat) : Option Date :=
  (((List.range (Date.daysInMonth y m)).map (fun i => (⟨y, m, i + 1⟩ : Date))).filter isBD)[n - 1]?

/-- Source: DLR 17/2015/M [corpo] art. 26 n.º 1 (vigor 1900-01-01). Budget-execution data for month (y, m) are due by the 5th business day of the following month. -/
def reportDeadline (isBD : Date → Bool) (y m : Nat) : Option Date :=
  let p := nextMonth y m
  nthBusinessDay isBD p.1 p.2 5

/-- Weekdays only (no holidays): an illustrative calendar. -/
def weekdaysOnly (d : Date) : Bool := decide (d.weekday < 5)

example : reportDeadline weekdaysOnly 2016 3 = some ⟨2016, 4, 7⟩ := by decide

/-! ## Art. 27-29, 32: spending competence -/

inductive Authority where
  | directorRegional    -- also órgãos máximos de serviços com autonomia administrativa
  | sfaBoard            -- órgãos de administração dos SFA
  | regionalSecretary
  | president
  | council             -- Conselho do Governo Regional
  deriving Repr, DecidableEq

/-- Source: DLR 17/2015/M [corpo] art. 27 a) b) c) d) e) (vigor 1900-01-01). Ceiling on public-procurement expenses each authority may authorise (`none` = no limit). -/
def art27Ceiling : Authority → Option Cents
  | .directorRegional => some (euro 100000)
  | .sfaBoard => some (euro 200000)
  | .regionalSecretary => some (euro 3750000)
  | .president => some (euro 7500000)
  | .council => none

/-- Source: DLR 17/2015/M [corpo] art. 27 (vigor 1900-01-01). Whether an authority may authorise a procurement expense of the given amount. -/
def art27Competent (a : Authority) (amount : Cents) : Bool :=
  match art27Ceiling a with
  | some c => decide (amount ≤ c)
  | none => true

theorem art27_conselho_always_competent (x : Cents) : art27Competent .council x = true := rfl

theorem art27_monotone (x : Cents) :
    (art27Competent .directorRegional x → art27Competent .sfaBoard x) ∧
    (art27Competent .sfaBoard x → art27Competent .regionalSecretary x) ∧
    (art27Competent .regionalSecretary x → art27Competent .president x) := by
  simp only [art27Competent, art27Ceiling, euro, decide_eq_true_eq]
  unfold Cents at *; omega

/-- Source: DLR 17/2015/M [corpo] art. 28 n.º 1 a) b) (vigor 1900-01-01). Ceiling for itemised expenses in tutelary-approved activity plans. -/
def art28Ceiling : Authority → Option Cents
  | .directorRegional => some (euro 150000)
  | .sfaBoard => some (euro 300000)
  | _ => none

/-- Source: DLR 17/2015/M [corpo] art. 28 n.º 2 (vigor 1900-01-01). Additions (alterations, variants, price revisions, additional contracts) stay with the initial authority if their total cost does not exceed 10 % of the initial competence limit. -/
def art28AdditionsStayWithInitial (limit additionsTotal : Cents) : Bool :=
  decide (additionsTotal * 100 ≤ limit * 10)

/-- Source: DLR 17/2015/M [corpo] art. 28 n.º 1 e n.º 3 (vigor 1900-01-01). Authority under n.º 1 competent for a given total (the smallest one whose ceiling covers it); `none` when n.º 1 names nobody. -/
def art28CompetentForTotal (total : Cents) : Option Authority :=
  if total ≤ euro 150000 then some .directorRegional
  else if total ≤ euro 300000 then some .sfaBoard
  else none

theorem art28_total_can_reach_110pct :
    art28AdditionsStayWithInitial (euro 150000) (euro 15000) = true ∧
    art28AdditionsStayWithInitial (euro 150000) (euro 15000 + 1) = false := by decide

theorem art28_no_entity_above_300k (t : Cents) (h : t > euro 300000) :
    art28CompetentForTotal t = none := by
  unfold art28CompetentForTotal euro at *
  unfold Cents at *
  rw [if_neg (by omega), if_neg (by omega)]

/-- Source: DLR 17/2015/M [corpo] art. 29 n.º 2 a) b) c) (vigor 1900-01-01). Ceiling for multi-year plan expenses (`none` = no limit for the President and regional secretaries). -/
def art29Ceiling : Authority → Option Cents
  | .directorRegional => some (euro 500000)
  | .sfaBoard => some (euro 1000000)
  | _ => none

/-- Source: DLR 17/2015/M [corpo] art. 29 n.º 1 e n.º 2 (vigor 1900-01-01). A multi-year expense may be authorised by `a` only with the finance secretary's prior authorisation of the commitment and within the tier. -/
def art29Authorised (a : Authority) (amount : Cents) (srfPriorAuthorisation : Bool) : Bool :=
  srfPriorAuthorisation &&
  match a with
  | .council => false
  | _ => match art29Ceiling a with
    | some c => decide (amount ≤ c)
    | none => true

/-- Source: DLR 17/2015/M [corpo] art. 32 (vigor 1900-01-01). Commitments over € 100 000 by GG entities need prior authorisation of the finance secretary. -/
def art32NeedsSrf (inGeneralGov : Bool) (amount : Cents) : Bool :=
  inGeneralGov && decide (amount > euro 100000)

theorem art28_director_above_art27_needs_srf :
    (match art28Ceiling .directorRegional with | some c => decide (euro 150000 ≤ c) | none => true) = true ∧
    art27Competent .directorRegional (euro 150000) = false ∧
    art32NeedsSrf true (euro 150000) = true := by decide

/-! ## Art. 38: transfers to private entities -/

inductive SupportArea where
  | health | socialAction | civilProtection | tourismPromotion | publicIrrigation
  | regulationBased | publicLoanCharges | other
  deriving Repr, DecidableEq

/-- Source: DLR 17/2015/M [corpo] art. 38 n.º 2 (vigor 1900-01-01). The cap applies only to operating-cost cofinancing outside the excluded areas. -/
def art38Capped (operatingCost : Bool) (area : SupportArea) : Bool :=
  operatingCost && area == .other

/-- Source: DLR 17/2015/M [corpo] art. 38 n.º 1 n.º 3 n.º 4 e n.º 5 (vigor 1900-01-01). Maximum 2016 support: the amount of the last year with support (or the portaria-based value for private schools / IPSS whose pupil count changed), increased by up to 10 % in exceptional justified viability cases. -/
def art38Max (base : Cents) (schoolOrIpssViabilityAtRisk : Bool) : Int :=
  if schoolOrIpssViabilityAtRisk then scaled base 110000 else scaled base 100000

/-- Source: DLR 17/2015/M [corpo] art. 38 n.º 1 e n.º 2 (vigor 1900-01-01). Whether a 2016 support amount is allowed. -/
def art38Allowed (operatingCost : Bool) (area : SupportArea) (base amount : Cents) (viabilityAtRisk : Bool) : Bool :=
  !art38Capped operatingCost area || decide (scaled amount 100000 ≤ art38Max base viabilityAtRisk)

/-! ## Art. 40: quarterly communication -/

/-- Source: DLR 17/2015/M [corpo] art. 40 n.º 2 (vigor 1900-01-01). Deadline to communicate supports granted in a quarter: 30 days after the quarter ends. -/
def art40Deadline (quarterEnd : Date) : Date := Date.addDays quarterEnd 30

example : art40Deadline ⟨2016, 3, 31⟩ = ⟨2016, 4, 30⟩ := by decide

/-- Source: DLR 17/2015/M [corpo] art. 40 n.º 4 (vigor 1900-01-01). Minimum content of the communication (processing entity, beneficiary, amount, decision date, purpose, SRF number). -/
structure Art40Communication where
  processingEntity : Bool
  beneficiaryName : Bool
  amount : Bool
  decisionDate : Bool
  purpose : Bool
  srfNumber : Bool

/-- Source: DLR 17/2015/M [corpo] art. 40 n.º 2 e n.º 4 (vigor 1900-01-01). A communication is compliant if it has every required element and is sent within 30 days of the quarter end. -/
def art40Compliant (c : Art40Communication) (quarterEnd sentOn : Date) : Bool :=
  c.processingEntity && c.beneficiaryName && c.amount && c.decisionDate && c.purpose && c.srfNumber &&
  decide (sentOn ≤ art40Deadline quarterEnd)

/-! ## Art. 44: recruitment control -/

inductive Career where
  | medical | nursing | teaching | other
  deriving Repr, DecidableEq

structure RecruitmentRequest where
  career : Career
  /-- at least two exits per new entry -/
  oneForTwo : Bool
  relevantPublicInterest : Bool
  noInternalAlternative : Bool
  budgetCoverDeclaration : Bool
  art51InfoDutiesMet : Bool
  favourableSectoralOpinion : Bool
  exceptionalReasoned : Bool
  /-- n.º 3: need duly demonstrated (doctors / nurses) -/
  needDemonstrated : Bool

/-- Source: DLR 17/2015/M [corpo] art. 44 n.º 2 n.º 3 e n.º 4 (vigor 2016-12-30). Cumulative requirements to authorise a recruitment procedure open to candidates without a prior indefinite public-employment bond; a) dispensable for doctors/nurses with demonstrated need, not required for teachers. -/
def art44Authorisable (r : RecruitmentRequest) : Bool :=
  let aOk :=
    match r.career with
    | .medical | .nursing => r.oneForTwo || r.needDemonstrated
    | .teaching => true
    | .other => r.oneForTwo
  r.exceptionalReasoned && aOk && r.relevantPublicInterest && r.noInternalAlternative &&
  r.budgetCoverDeclaration && r.art51InfoDutiesMet && r.favourableSectoralOpinion

/-- The same day six calendar months later (day not clamped; only used for ordering). -/
def sixMonthsLater (t : Date) : Date :=
  if t.m + 6 > 12 then ⟨t.y + 1, t.m - 6, t.d⟩ else ⟨t.y, t.m + 6, t.d⟩

/-- Source: DLR 17/2015/M [corpo] art. 44 n.º 6 (vigor 2016-12-30). Renewed authorisation is needed when six months have passed since the authorisation without a homologated final list. -/
def art44NeedsRenewal (authorisedOn today : Date) (finalListHomologated : Bool) : Bool :=
  !finalListHomologated &&
  decide (sixMonthsLater authorisedOn ≤ today)

/-- Source: DLR 17/2015/M [corpo] art. 44 n.º 7 (vigor 2016-12-30). Hirings following a procedure opened in violation of n.os 1-3 are null (effects produced meanwhile stand). -/
def art44HiringNull (procedureOpenedLawfully : Bool) : Bool := !procedureOpenedLawfully

theorem art44_doctors_skip_one_for_two (r : RecruitmentRequest) (h : r.career = .medical) :
    r.oneForTwo = false → r.needDemonstrated = true →
    art44Authorisable r = (r.exceptionalReasoned && r.relevantPublicInterest && r.noInternalAlternative &&
      r.budgetCoverDeclaration && r.art51InfoDutiesMet && r.favourableSectoralOpinion) := by
  intro h1 h2; simp [art44Authorisable, h, h1, h2]

theorem art44_teachers_skip_one_for_two (r : RecruitmentRequest) (h : r.career = .teaching) :
    art44Authorisable r = (r.exceptionalReasoned && r.relevantPublicInterest && r.noInternalAlternative &&
      r.budgetCoverDeclaration && r.art51InfoDutiesMet && r.favourableSectoralOpinion) := by
  simp [art44Authorisable, h]

/-! ## Art. 46: prior opinion in 2016 -/

inductive HRAct where
  | internalOnlyCompetition | directorAppointmentUnrestructured | organicDiploma
  | multidisciplinaryTeam | missionStructure (increasesSpending : Bool)
  | publicInterestSecondment (forManagerOrDirector : Bool)
  | mobility | returnFromUnpaidLeaveNoPost | other
  deriving Repr, DecidableEq

/-- Source: DLR 17/2015/M [corpo] art. 46 n.º 1 a) b) c) d) e) f) g) h) (vigor 1900-01-01). Acts subject to the finance secretary's prior opinion during 2016. -/
def art46NeedsOpinion : HRAct → Bool
  | .missionStructure inc => inc
  | .publicInterestSecondment mgr => !mgr
  | .other => false
  | _ => true

/-- Source: DLR 17/2015/M [corpo] art. 46 n.º 1 e n.º 6 (vigor 1900-01-01). The opinion is binding: an act of 2016 needing it is null unless it was favourable. -/
def art46ActValid (a : HRAct) (on : Date) (favourableOpinion : Bool) : Bool :=
  !(on.y == 2016 && art46NeedsOpinion a) || favourableOpinion

/-- Source: DLR 17/2015/M [corpo] art. 46 n.º 4 (vigor 1900-01-01). Specialist-technician pay in 2016 must respect the DL 11/2012 ceiling (parameter). -/
def art46SpecialistPayOk (pay dl11Ceiling : Cents) : Bool := decide (pay ≤ dl11Ceiling)

/-! ## Art. 50: pay ceiling -/

structure AnnualPay where
  /-- salary, supplements, representation, subsidies, any other title -/
  counted : Cents
  /-- meal subsidy, ajudas de custo, transport subsidy, reimbursements (n.º 2) -/
  excluded : Cents

/-- Source: DLR 17/2015/M [corpo] art. 50 n.º 1 (vigor 1900-01-01). Ceiling: 85 % of the President's annual salary plus representation allowance (10⁻⁵ cent). -/
def art50Ceiling (presidentAnnual : Cents) : Int := scaled presidentAnnual 85000

/-- Source: DLR 17/2015/M [corpo] art. 50 n.º 1 e n.º 2 (vigor 1900-01-01). Whether gross annual pay in 2016 respects the ceiling; excluded items do not count. -/
def art50Within (p : AnnualPay) (presidentAnnual : Cents) : Bool :=
  decide (scaled p.counted 100000 ≤ art50Ceiling presidentAnnual)

theorem art50_excluded_irrelevant (c e e' pa : Cents) :
    art50Within ⟨c, e⟩ pa = art50Within ⟨c, e'⟩ pa := rfl

/-! ## Art. 54: SITEPR reporting -/

/-- Source: DLR 17/2015/M [corpo] art. 54 n.º 4 a) (vigor 1900-01-01). Share of appropriations frozen (or of transfers withheld) for a defaulting entity: 10 %. -/
def art54PenaltyRate : Rate := 10000

/-- Source: DLR 17/2015/M [corpo] art. 54 n.º 3 n.º 4 a) e b) (vigor 1900-01-01). Consequence of failing the quarterly SITEPR upload: amount frozen/withheld (10⁻⁵ cent) and whether HR/procurement files are blocked. -/
def art54Consequence (uploaded : Bool) (monthlyAppropriationOrTransfer : Cents) : Int × Bool :=
  if uploaded then (0, false) else (scaled monthlyAppropriationOrTransfer art54PenaltyRate, true)

/-! ## Art. 72: senior directors in substitution -/

/-- Source: DLR 17/2015/M [corpo] art. 72 n.º 1 (vigor 1900-01-01). Hard limit of the extension. -/
def art72Limit : Date := ⟨2016, 12, 31⟩

/-- Source: DLR 17/2015/M [corpo] art. 72 n.º 1 n.º 3 e n.º 4 (vigor 1900-01-01). End of a substitution designation made after 9-11-2011: the earlier of the new appointment and 31-12-2016 (effects from 31-12-2015); `none` if the article does not apply. -/
def art72SubstitutionEnd (designatedOn : Date) (newAppointment : Option Date) : Option Date :=
  if ⟨2011, 11, 9⟩ < designatedOn then
    match newAppointment with
    | some n => some (if n ≤ art72Limit then n else art72Limit)
    | none => some art72Limit
  else none

theorem art72_substitution_ends_by_2016 (d : Date) (n : Option Date) (e : Date)
    (h : art72SubstitutionEnd d n = some e) : e ≤ art72Limit := by
  unfold art72SubstitutionEnd at h
  split at h
  · cases n with
    | none => simp at h; subst h; exact Nat.le_refl _
    | some x =>
      simp at h; subst h
      split
      · assumption
      · exact Nat.le_refl _
  · simp at h

end Law.Acts.DLR_17_2015_M.P007
