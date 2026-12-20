import Law.Common

/-!
# DL 124/2017 — MNE support to Portuguese-community associations abroad, batch 007

## Articles formalized ([corpo])
2 (non-reimbursable support, ceiling 80 % of the eligible budget), 3 (publicity duty, 3-year bar on new
applications), 4 (accreditation: eligible entities, > 1 year since constitution, 5-year validity, ≤ 3 applications
per calendar year, exclusions), 6 (consular forwarding within 10 working days, opinion not for entities seated in
Portugal), 9 (jury proposal by 15 Dec / 15 Jun, 10-working-day hearing, list by 1 Feb / 31 Jul),
10 (contract, signatory, copy to DGACCP within 30 days, delivery route for entities seated in Portugal),
11-A (exceptional extension and reimbursement up to 40 %, admissibility of the request),
12 (final report within 60 days, consular opinion unless seated in Portugal or global activities),
13 (3-year bar ending on repayment, grounds for repayment, 2-year limit for claiming repayment).

Read from the DB outside the batch (each defined locally with its own `Source:` line):
art. 5 n.º 2 (application windows), art. 11 n.º 1 (extension to the end of the following semester).

## Modelling choices and readings
* Money in cents, rates in milli-percent (`Law.Common`); percentages kept exact by cross-multiplication.
* "anos" are calendar anniversaries (`addYears`); a 29 February start is not normalised.
  "nos três anos seguintes à verificação" = from the verification day (inclusive) to the third anniversary
  (exclusive).
* Working-day periods (arts. 6, 9 n.º 2) and the 30 / 60-day periods (arts. 10 n.º 4, 12 n.º 2) are taken as a
  count of elapsed days supplied by the caller: the articles do not state the counting rule, and holidays vary by
  country of the consular post.
* Judgment calls ("absolutamente excecionais e imprevisíveis", "essenciais", "igual gravidade", benefit to the
  communities, fit with art. 1) are Bool inputs.

## Findings
* Art. 4 n.º 8 «Não podem candidatar-se as entidades que estejam nas condições previstas no artigo
  11.º»: art. 11 (in force 2025-03-23) now has only n.º 1, which describes a project not executed in
  time «por motivos não imputáveis à entidade» and lets it be executed until the end of the
  following semester; n.º 2 is «(Revogado.)». Depends on the reading of the reference. (A) It points
  to what is left of art. 11, and the bar hits entities that are blameless and whose late execution
  was authorised, while it says nothing of entities in breach (those are barred only by art. 13 n.º
  1): `bar_hits_blameless_entity` exhibits an entity with no breach that art. 4 n.º 8 bars. (B) It
  is a deliberate rule: an entity that still has a supported project to execute does not apply for a
  new support, with or without fault; then the bar on the blameless entity is the effect wanted, not
  a defect.

## Notes (not findings)
* Art. 3 n.º 2 vs art. 13 n.º 1: the publicity breach is also a breach of "obrigações" under art. 13 n.º 1, whose
  bar ends earlier on any repayment; art. 3 n.º 2's flat 3 years is the special rule. `publicity_bars_differ`
  shows the cases where the two differ.
* Art. 13 n.º 1 "até à reposição total ou parcial": read literally any partial repayment lifts the bar
  (`token_repayment_lifts_bar`); the natural reading is the repayment of the part demanded under n.º 2.
* Art. 13 n.º 2 a) mentions only the extension "nos termos do artigo 11.º", not art. 11-A; since art. 11-A
  extends "os prazos de execução" themselves, an execution within an 11-A extension is within the "prazo
  previsto" on the natural reading. Both readings are encoded (`late11A_readings_differ`).
* Art. 9: the approval list may be published after the semester of execution has begun (1 Feb > 1 Jan,
  31 Jul > 1 Jul): `list_after_semester_start`. Deadlines are "até", so this is a design choice.
* Art. 11-A n.º 1 "reembolso até 40 % de despesas": the cap is on the expenses incurred, not on the grant;
  `reimb_cap_may_exceed_grant` shows it is not bounded by the grant amount by itself.

## Left out
* Art. 3 n.º 3, 4 n.º 5, 9 n.º 3 and n.º 5, 10 n.º 2, 12 n.º 1, 3–5, 13 n.º 4: publication, contents, competence
  and cross-references with nothing to compute; covered in prose only.
-/

namespace Law.Acts.DL_124_2017.P007

open Law

/-- Calendar anniversary (no 29 February normalisation). -/
def addYears (t : Date) (k : Nat) : Date := ⟨t.y + k, t.m, t.d⟩

/-! ## Art. 2 — ceiling of the support -/

/-- Source: DL 124/2017 [corpo] art. 2 (vigor 2025-03-23). Ceiling of the support: 80 % of the eligible budget. -/
def supportCeilingRate : Rate := 80000

/-- Source: DL 124/2017 [corpo] art. 2 (vigor 2025-03-23). A non-reimbursable support of `amount` respects the
ceiling of 80 % of the eligible value of the budget presented. -/
def supportWithinCeiling (amount eligible : Cents) : Prop :=
  0 ≤ amount ∧ amount * 100000 ≤ eligible * supportCeilingRate

instance (a e : Cents) : Decidable (supportWithinCeiling a e) := by
  unfold supportWithinCeiling; infer_instance

/-- Full funding of an action is never possible when the eligible budget is positive. -/
theorem no_full_funding (e : Cents) (h : 0 < e) : ¬ supportWithinCeiling e e := by
  unfold supportWithinCeiling supportCeilingRate; unfold Cents at *; omega

/-! ## Art. 3 n.º 2 — publicity breach -/

/-- Source: DL 124/2017 [corpo] art. 3 n.º 2 (vigor 1900-01-01). Failure to publicise the support (n.º 1) bars
new applications during the three years following its verification. -/
def publicityBar (verified t : Date) : Prop :=
  verified ≤ t ∧ t < addYears verified 3

instance (v t : Date) : Decidable (publicityBar v t) := by unfold publicityBar; infer_instance

/-! ## Art. 4 — accreditation and applications -/

inductive EntityKind
  | communityAssociation   -- n.º 2 a): associations and federations of the communities abroad
  | otherLegalPerson       -- n.º 2 b)
  deriving DecidableEq, Repr

structure Applicant where
  kind : EntityKind
  constituted : Date
  nonProfitNonPartisan : Bool
  /-- a): object aims at the socio-cultural benefit of the communities. -/
  socioculturalObject : Bool
  /-- b): governing bodies made up of nationals or lusodescendants. -/
  bodiesNationals : Bool
  /-- b): activities benefit the communities and fit at least one objective / priority of art. 1. -/
  fitsArt1 : Bool
  /-- n.º 9: Portuguese or foreign official bodies among its associates. -/
  officialBodyAssociate : Bool
  /-- n.º 8: entity "nas condições previstas no artigo 11.º" (see finding). -/
  inArt11Conditions : Bool
  deriving Repr

/-- Source: DL 124/2017 [corpo] art. 4 n.º 2 (vigor 2025-03-23). Entities that may be accredited, on a request
made on date `req`: constituted more than one year before, non-profit and non-partisan, and the specific
conditions of a) or b). -/
def mayBeAccredited (a : Applicant) (req : Date) : Bool :=
  decide (addYears a.constituted 1 < req) && a.nonProfitNonPartisan &&
    match a.kind with
    | .communityAssociation => a.socioculturalObject
    | .otherLegalPerson => a.bodiesNationals && a.fitsArt1

/-- Source: DL 124/2017 [corpo] art. 4 n.º 3 (vigor 2025-03-23). Accreditation lasts five years. -/
def accreditationValid (granted t : Date) : Bool :=
  decide (granted ≤ t) && decide (t < addYears granted 5)

/-- Source: DL 124/2017 [corpo] art. 4 n.º 7 (vigor 2025-03-23). At most three applications per calendar year. -/
def maxApplicationsPerYear : Nat := 3

/-- Source: DL 124/2017 [corpo] art. 4 n.º 1, n.º 6, n.º 7, n.º 8, n.º 9 (vigor 2025-03-23). May the entity file
one more application on date `t`: accreditation (prior condition) valid, fewer than three already filed this
calendar year, not in the conditions of art. 11 (n.º 8), no official body among the associates (n.º 9).
`barred` covers the bars of arts. 3 n.º 2 and 13 n.º 1. -/
def mayApply (a : Applicant) (accreditedOn : Option Date) (t : Date) (filedThisYear : Nat)
    (barred : Bool) : Bool :=
  (match accreditedOn with
   | some g => accreditationValid g t
   | none => false) &&
  decide (filedThisYear < maxApplicationsPerYear) && !a.inArt11Conditions && !a.officialBodyAssociate && !barred

/-! ## Art. 5 n.º 2 (outside the batch) and art. 9 — calendar -/

inductive Semester | first | second
  deriving DecidableEq, Repr

/-- Source: DL 124/2017 [corpo] art. 5 n.º 2 (vigor 2025-03-23). Last day for applications for actions in
semester `s` of year `y`: 15 October of the previous year (a), 15 April of the same year (b). -/
def applicationsClose (s : Semester) (y : Nat) : Date :=
  match s with
  | .first => ⟨y - 1, 10, 15⟩
  | .second => ⟨y, 4, 15⟩

/-- Source: DL 124/2017 [corpo] art. 9 n.º 1 (vigor 2025-03-23). Jury proposal due by 15 December (actions in
the 1st semester, so of the previous year) or 15 June (2nd semester). -/
def proposalDue (s : Semester) (y : Nat) : Date :=
  match s with
  | .first => ⟨y - 1, 12, 15⟩
  | .second => ⟨y, 6, 15⟩

/-- Source: DL 124/2017 [corpo] art. 9 n.º 2 (vigor 2025-03-23). Any interested party may comment on the
published proposal within 10 working days of publication (`elapsedWorkingDays` supplied by the caller). -/
def hearingOpen (elapsedWorkingDays : Nat) : Bool := elapsedWorkingDays ≤ 10

/-- Source: DL 124/2017 [corpo] art. 9 n.º 4 (vigor 2025-03-23). Approved list published by 1 February
(1st semester) or 31 July (2nd semester). -/
def listDue (s : Semester) (y : Nat) : Date :=
  match s with
  | .first => ⟨y, 2, 1⟩
  | .second => ⟨y, 7, 31⟩

def semesterStart (s : Semester) (y : Nat) : Date :=
  match s with
  | .first => ⟨y, 1, 1⟩
  | .second => ⟨y, 7, 1⟩

/-- The calendar is ordered: applications close before the proposal, the proposal before the list. -/
theorem calendar_ordered (s : Semester) (y : Nat) (hy : 1 ≤ y) :
    applicationsClose s y < proposalDue s y ∧ proposalDue s y < listDue s y := by
  cases s <;> refine ⟨?_, ?_⟩ <;> show Date.key _ < Date.key _ <;>
    simp only [applicationsClose, proposalDue, listDue, Date.key] <;> omega

/-- The list may legally come after the semester of execution has begun. -/
theorem list_after_semester_start (s : Semester) (y : Nat) : semesterStart s y < listDue s y := by
  cases s <;> show Date.key _ < Date.key _ <;> simp only [semesterStart, listDue, Date.key] <;> omega

/-- Between the proposal and the list there are 48 (1st semester) / 46 (2nd semester) calendar days, which
leaves room for the 10-working-day hearing. -/
theorem proposal_to_list_days (y : Nat) :
    (listDue .first y).toDays - (proposalDue .first y).toDays = 48 ∧
    (listDue .second y).toDays - (proposalDue .second y).toDays = 46 := by
  simp only [listDue, proposalDue, Date.toDays]
  constructor <;> simp <;> omega

/-! ## Art. 6 — consular opinion -/

/-- Source: DL 124/2017 [corpo] art. 6 n.º 2 (vigor 2025-03-23). The consular opinion does not apply to entities
seated in national territory. -/
def consularOpinionOnApplication (seatInPortugal : Bool) : Bool := !seatInPortugal

/-- Source: DL 124/2017 [corpo] art. 6 n.º 1 (vigor 2025-03-23). Admitted applications are forwarded to the
DGACCP within 10 working days after the end of the application period. -/
def forwardedInTime (workingDaysAfterClose : Nat) : Bool := workingDaysAfterClose ≤ 10

/-! ## Art. 10 — contract -/

inductive Signatory | consularHead | dgaccp
  deriving DecidableEq, Repr

/-- Source: DL 124/2017 [corpo] art. 10 n.º 3 (vigor 2025-03-23). Who signs for the Republic: the head of the
consular post / section, or the DGACCP for entities seated in Portugal. -/
def contractSignatory (seatInPortugal : Bool) : Signatory :=
  if seatInPortugal then .dgaccp else .consularHead

/-- Source: DL 124/2017 [corpo] art. 10 n.º 1, n.º 5 (vigor 2025-03-23). Delivery of the support: through the
consular post against a contract; for entities seated in Portugal, by the DGACCP against a commitment
declaration, acceptance of the conditions and receipt. -/
def deliveryAllowed (seatInPortugal contractSigned commitmentDeclaration receiptSigned : Bool) : Bool :=
  if seatInPortugal then commitmentDeclaration && receiptSigned else contractSigned

/-- Source: DL 124/2017 [corpo] art. 10 n.º 4 (vigor 2025-03-23). Contract in triplicate; one copy sent to the
DGACCP within 30 days of signature. -/
def copySentInTime (copies daysSinceSignature : Nat) : Bool := copies = 3 && daysSinceSignature ≤ 30

/-! ## Art. 11 n.º 1 (outside the batch) and art. 11-A — extensions -/

/-- Source: DL 124/2017 [corpo] art. 11 n.º 1 (vigor 2025-03-23). A late action may still be executed until the
end of the following semester, for reasons not attributable to the entity, with prior authorisation of the
director-general and budget available. -/
def art11ExtensionGranted (notAttributable authorised budget : Bool) : Bool :=
  notAttributable && authorised && budget

/-- Source: DL 124/2017 [corpo] art. 11-A n.º 1 (vigor 2023-12-27). Reimbursement of expenses incurred capped at
40 %. -/
def reimbursementCapRate : Rate := 40000

/-- Source: DL 124/2017 [corpo] art. 11-A n.º 1, n.º 2, n.º 3 (vigor 2023-12-27). Exceptional regime: absolutely
exceptional and unforeseeable circumstances, reasoned request at the consular post, proof of payments or
commitments issued before the circumstances and in the beneficiary's name; reimbursement of at most 40 % of
the expenses incurred, at the decision of the member of Government. -/
def art11AReimbursementOk (exceptional reasonedRequest proofInName : Bool) (proofDate circumstances : Date)
    (reimb expenses : Cents) : Bool :=
  exceptional && reasonedRequest && proofInName && decide (proofDate < circumstances) &&
    decide (0 ≤ reimb) && decide (reimb * 100000 ≤ expenses * reimbursementCapRate)

/-- The 40 % cap is on the expenses, not on the grant: with a grant of 10 % of the budget and all budgeted
expenses incurred, the cap allows four times the grant. -/
theorem reimb_cap_may_exceed_grant :
    supportWithinCeiling 1000 10000 ∧
    art11AReimbursementOk true true true ⟨2024, 1, 1⟩ ⟨2024, 2, 1⟩ 4000 10000 = true ∧ (4000 : Int) > 1000 := by
  decide

/-! ## Art. 12 — final report -/

/-- Source: DL 124/2017 [corpo] art. 12 n.º 2 (vigor 2025-03-23). Final report due within 60 days of the end of
the action or project. -/
def reportInTime (daysAfterEnd : Nat) : Bool := daysAfterEnd ≤ 60

/-- Source: DL 124/2017 [corpo] art. 12 n.º 2 (vigor 2025-03-23). The final report needs a consular opinion,
except for entities seated in Portugal or with activities of global character. -/
def consularOpinionOnReport (seatInPortugal globalActivities : Bool) : Bool :=
  !seatInPortugal && !globalActivities

/-- An entity seated abroad with global activities needs a consular opinion on its application (art. 6) but not
on its report (art. 12). -/
theorem opinion_scopes_differ :
    consularOpinionOnApplication false = true ∧ consularOpinionOnReport false true = false := by decide

/-! ## Art. 13 — non-compliance -/

/-- Source: DL 124/2017 [corpo] art. 13 n.º 1 (vigor 2023-12-27). Breach bars new applications during the three
years following its verification "ou até à reposição total ou parcial" of the grant (literal: any repayment,
`repaidOn` with amount `repaid > 0`). -/
def breachBar (verified t : Date) (repaidOn : Option Date) (repaid : Cents) : Prop :=
  verified ≤ t ∧ t < addYears verified 3 ∧
    (match repaidOn with
     | some r => ¬ (r ≤ t ∧ 0 < repaid)
     | none => True)

instance (v t : Date) (r : Option Date) (x : Cents) : Decidable (breachBar v t r x) := by
  unfold breachBar; cases r <;> infer_instance

structure RepaymentFacts where
  /-- a) not or partly executed by the deadline … -/
  executedFully : Bool
  /-- days of delay past the deadline in the application (0 = on time). -/
  daysLate : Nat
  /-- an art. 11 extension was authorised and execution ended within it. -/
  withinArt11Extension : Bool
  /-- an art. 11-A extension was authorised and execution ended within it. -/
  withinArt11AExtension : Bool
  /-- b) final report of art. 12 n.º 2 not presented. -/
  reportMissing : Bool
  /-- c) requested elements not presented and considered essential. -/
  essentialElementsMissing : Bool
  /-- d) diversion of the support or irregularity of equal gravity. -/
  diversion : Bool

/-- Source: DL 124/2017 [corpo] art. 13 n.º 2 (vigor 2023-12-27). Grounds for repayment of all or part of the
grant. `extended11A` selects the reading of a): `false` = literal (only the art. 11 extension saves late
execution), `true` = an art. 11-A extension also counts as part of the "prazo previsto". -/
def repaymentDue (f : RepaymentFacts) (extended11A : Bool) : Bool :=
  let lateOk := f.daysLate = 0 || f.withinArt11Extension || (extended11A && f.withinArt11AExtension)
  (!f.executedFully || !lateOk) || f.reportMissing || f.essentialElementsMissing || f.diversion

/-- Source: DL 124/2017 [corpo] art. 13 n.º 3 (vigor 2023-12-27). Repayment may be demanded within two years of
receipt of the amount by the entity. -/
def repaymentClaimable (received demand : Date) : Bool :=
  decide (received ≤ demand) && decide (demand < addYears received 2)

/-- The two readings of art. 13 n.º 2 a) differ exactly for executions late beyond the original deadline,
outside an art. 11 extension, but within an art. 11-A extension. -/
theorem late11A_readings_differ (f : RepaymentFacts) :
    repaymentDue f false ≠ repaymentDue f true ↔
      (f.executedFully = true ∧ f.daysLate ≠ 0 ∧ f.withinArt11Extension = false ∧
        f.withinArt11AExtension = true ∧ f.reportMissing = false ∧ f.essentialElementsMissing = false ∧
        f.diversion = false) := by
  cases f with
  | mk e d w11 w11A r ess dv =>
    cases e <;> cases w11 <;> cases w11A <;> cases r <;> cases ess <;> cases dv <;>
      by_cases hd : d = 0 <;> simp [repaymentDue, hd]

/-- Literal reading of "reposição total ou parcial": one cent repaid the day after verification lifts the bar. -/
theorem token_repayment_lifts_bar :
    breachBar ⟨2025, 1, 1⟩ ⟨2025, 1, 3⟩ none 0 ∧
    ¬ breachBar ⟨2025, 1, 1⟩ ⟨2025, 1, 3⟩ (some ⟨2025, 1, 2⟩) 1 := by decide

/-- Publicity breach (art. 3 n.º 2) vs general breach (art. 13 n.º 1): after a repayment the general bar lifts,
the special one does not, for the rest of the three years. -/
theorem publicity_bars_differ (v t r : Date) (x : Cents) (hx : 0 < x) (hr : r ≤ t) :
    publicityBar v t → ¬ breachBar v t (some r) x := by
  intro _ hb
  exact hb.2.2 ⟨hr, hx⟩

/-- Under the general bar, the bar never outlasts the special one: art. 13 n.º 1 ⊆ art. 3 n.º 2 in time. -/
theorem breach_bar_within_publicity_bar (v t : Date) (r : Option Date) (x : Cents) :
    breachBar v t r x → publicityBar v t := fun h => ⟨h.1, h.2.1⟩

/-! ## Finding — art. 4 n.º 8 points at art. 11 (reading (A) of the header) -/

/-- The situation described by art. 11 n.º 1: action not executed in time for reasons not attributable to the
entity (and possibly authorised to finish late). -/
def inArt11Situation (lateForNonAttributableReasons : Bool) : Bool := lateForNonAttributableReasons

/-- An entity with no breach at all (no art. 13 ground, no bar), whose previous action was late for reasons not
attributable to it and got an art. 11 extension, is barred by art. 4 n.º 8 read literally. This is
reading (A) of the header; under reading (B) the bar is the effect wanted and there is no defect. -/
theorem bar_hits_blameless_entity :
    let a : Applicant :=
      { kind := .communityAssociation, constituted := ⟨2010, 1, 1⟩, nonProfitNonPartisan := true,
        socioculturalObject := true, bodiesNationals := true, fitsArt1 := true,
        officialBodyAssociate := false, inArt11Conditions := inArt11Situation true }
    let prev : RepaymentFacts :=
      { executedFully := true, daysLate := 30, withinArt11Extension := true, withinArt11AExtension := false,
        reportMissing := false, essentialElementsMissing := false, diversion := false }
    art11ExtensionGranted true true true = true ∧ repaymentDue prev false = false ∧
      mayBeAccredited a ⟨2025, 6, 1⟩ = true ∧
      mayApply a (some ⟨2025, 6, 1⟩) ⟨2025, 9, 20⟩ 0 false = false ∧
      mayApply { a with inArt11Conditions := false } (some ⟨2025, 6, 1⟩) ⟨2025, 9, 20⟩ 0 false = true := by
  decide

/-- The per-year cap: a fourth application in the same calendar year is refused whatever else holds. -/
theorem fourth_application_refused (a : Applicant) (g : Option Date) (t : Date) (b : Bool) :
    mayApply a g t 3 b = false := by
  simp [mayApply, maxApplicationsPerYear]

end Law.Acts.DL_124_2017.P007
