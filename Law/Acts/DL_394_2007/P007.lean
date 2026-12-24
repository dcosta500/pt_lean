import Law.Common

/-!
# DL 394/2007 — Railway accident and incident safety investigation (GPIAAF), batch 007

## Articles formalized ([decreto])
4 (mandatory investigation of serious accidents, the light-rail/tram exception of n.º 2, discretionary
investigation of other occurrences, 7-day notice to the EU Railway Agency for heavy rail),
8 (notification duty and its tram/funicular exception, notifying parties, 1-hour / 48-hour ceilings,
20 business days for police reports, 24-hour on-board report, 2-month decision on opening),
8-B (protection of the site and rolling stock of 1-hour accidents; repair only after release; release
conditions), 11-A (final report within 12 months, interim statement at each anniversary, annual report by
30 September), 13 (mandatory reopening within 10 years of homologation), 14 (10-year retention of the
documentation, restarted by a reopening), 15 (who bears expertise costs; 90-day reimbursement),
16 (coima frames, halvings for art. 4 n.º 3 incidents and for attempt/negligence, proportional frame for late
reimbursement), 17 (competence; 40 % / 60 % split of coima revenue).

## Triaged
11 (`superseded`): revoked by the republication annexed to DL 101-C/2020 (its anexo art. 11 reads
"(Revogado.)"), replaced by art. 11-A; the DB consolidated row still shows the old text with vigor 1900-01-01.

## Data taken from outside the batch (read from the DB in this session)
* Art. 2 n.º 1 b) and e), n.º 2: definition of "acidente grave" (collision or derailment with ≥ 1 death,
  ≥ 5 serious injuries, or serious damage, i.e. ≥ 2 000 000 €; or a similar accident with the same
  consequences and manifest impact on safety regulation) and the accident categories.
* Art. 3: scope (national territory, GPIAAF competence; list of guided systems) — taken as an input flag.
* DL 101-C/2020 [anexo] arts. 11, 13, 14, 15, 17 (republication): used only for the triage of art. 11 and for
  the agency-name note below.

## Modelling choices and readings
* Money in cents. Times of art. 8 in minutes elapsed since the occurrence; "imediatamente" is the judgment part,
  only the ceiling is decided. Business-day periods (art. 8 n.º 5) are Nat inputs already counted in business days.
* Month/year periods are computed by calendar month addition (same day; if that day does not exist, the last day
  of the month), and the end day is included.
* Judgments ("poderiam ter conduzido a acidentes graves", "sítio próprio", "natureza da peritagem",
  GPIAAF's discretionary decision, "ainda necessários à investigação") are named Bool inputs.
* Art. 4 n.º 2: read as `¬ ownSite ∨ (shared ∧ ¬ levelCrossing)`; the other grouping is
  `art4n2_readings_differ`.
* Art. 16 n.º 3 applied on top of n.º 2 ("limites ... referidos nos números anteriores"), so both halvings
  cumulate; all halved limits are exact in cents (`art16_halvings_exact`).

## Findings
none.

## Notes (not findings)
* Art. 16 n.º 4: "entre a décima parte e metade da quantia ... nunca inferior a 500 € nem superior a 5000 €"
  has an admissible amount only when the unpaid reimbursement is between 1 000 € and 50 000 €
  (`art16n4_satisfiable_iff`); outside that band the absolute floor/ceiling must prevail over the fraction.
* Art. 16 n.º 1 only sanctions art. 8 n.os 1 to 4; the 20-business-day police report, 24-hour on-board report and
  2-month decision (n.os 5, 6, 8) carry no coima.
* Art. 8-B n.º 2 protects the site only of an "acidente" with the 1-hour ceiling; a dangerous-goods *incident* has
  the 1-hour notification ceiling but no site protection (`dangerous_goods_incident_unprotected`).
* Art. 11-A n.º 4 sends the report to "entidades referidas no n.º 5 do artigo anterior"; the preceding article
  (11) is revoked; the wording was carried over from art. 11 n.º 4, where it pointed to art. 10 n.º 5 (interested
  parties). The catch-all "todos os interessados" still covers them.
* The DB consolidated rows of arts. 13, 14, 15 n.º 3 and 17 still name "GISAF"; the republication in
  DL 101-C/2020 reads "GPIAAF". DB artefact; GPIAAF is used.
* The 10-year reopening window (art. 13) ends exactly when the 10-year retention (art. 14) ends
  (`reopening_window_matches_retention`): zero margin, but no gap.
* Art. 4 n.º 7 (no blame, independence) and n.º 5 (scope of the decision) are not computable and are left out.
-/

namespace Law.Acts.DL_394_2007.P007
open Law

/-! ## Calendar helper -/

/-- Calendar month addition: same day, clamped to the last day of the target month. -/
def addMonths (t : Date) (k : Nat) : Date :=
  let total := t.m - 1 + k
  let y := t.y + total / 12
  let m := total % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-! ## Art. 2 (outside the batch): serious accident -/

/-- Source: DL 394/2007 [decreto] art. 2 n.º 2 (vigor 2021-01-06). Accident categories. -/
inductive Category
  | collision | derailment | levelCrossing | personsByRollingStock | fire | other
  deriving DecidableEq, Repr

/-- Source: DL 394/2007 [decreto] art. 2 n.º 1 e) (vigor 2021-01-06). "Danos graves": at least 2 000 000 €. -/
def seriousDamageCents : Cents := 200000000

/-- Guided systems of art. 3 n.º 2. -/
inductive SistemaGuiado
  | heavyRail | metro | lightMetro | lightRail | tram | funicular
  deriving DecidableEq, Repr

/-- An occurrence (accident or incident) as seen by arts. 4 and 8. -/
structure Occurrence where
  /-- `false` = incident (art. 2 n.º 1 f)). -/
  isAccident : Bool
  category : Category
  deaths : Nat
  seriousInjuries : Nat
  /-- Immediately assessable damage to rolling stock, infrastructure or environment. -/
  damageCents : Cents
  /-- Judgment: another accident of the kind, «que tenha um impacto manifesto na regulamentação de
  segurança ferroviária ou na gestão da segurança». -/
  similarWithManifestImpact : Bool
  system : SistemaGuiado
  /-- Art. 3: within national territory and GPIAAF competence. -/
  inScope : Bool
  /-- Art. 8 n.º 1: in Portuguese territory. -/
  inPortugal : Bool
  /-- Art. 8 n.º 1: tram / funicular operated in urban road context. -/
  urbanRoadContext : Bool
  /-- Art. 8 n.º 3 a): involves trains carrying dangerous goods. -/
  dangerousGoodsTrain : Bool
  /-- Art. 4 n.º 2 facts. -/
  strikesPersons : Bool
  collisionWithNonRailVehicle : Bool
  onOwnSite : Bool
  sharedWithOtherModes : Bool
  isLevelCrossing : Bool

/-- Source: DL 394/2007 [decreto] art. 2 n.º 1 b) (vigor 2021-01-06). Serious accident: collision or
derailment (or a similar accident with manifest impact) with ≥ 1 death, ≥ 5 serious injuries or serious damage. -/
def isGrave (o : Occurrence) : Bool :=
  o.isAccident &&
  (o.category == .collision || o.category == .derailment || o.similarWithManifestImpact) &&
  (decide (1 ≤ o.deaths) || decide (5 ≤ o.seriousInjuries) || decide (seriousDamageCents ≤ o.damageCents))

/-! ## Art. 4 — obligation to investigate -/

/-- Source: DL 394/2007 [decreto] art. 4 n.º 2 (vigor 2021-01-06). The light-metro / light-rail / tram
exception: striking persons or collision with non-rail vehicles, on parts that are not own site, or shared and
not a level crossing (reading `¬ ownSite ∨ (shared ∧ ¬ LX)`). -/
def art4n2Exception (o : Occurrence) : Bool :=
  (o.system == .lightMetro || o.system == .lightRail || o.system == .tram) &&
  (o.strikesPersons || o.collisionWithNonRailVehicle) &&
  (!o.onOwnSite || (o.sharedWithOtherModes && !o.isLevelCrossing))

/-- The alternative grouping `(¬ ownSite ∨ shared) ∧ ¬ LX`. -/
def art4n2ExceptionAlt (o : Occurrence) : Bool :=
  (o.system == .lightMetro || o.system == .lightRail || o.system == .tram) &&
  (o.strikesPersons || o.collisionWithNonRailVehicle) &&
  ((!o.onOwnSite || o.sharedWithOtherModes) && !o.isLevelCrossing)

inductive Duty | mandatory | discretionary | none
  deriving DecidableEq, Repr

/-- Source: DL 394/2007 [decreto] art. 4 n.os 1 a 4 (vigor 2021-01-06). Serious accidents in scope must be
investigated, except in the n.º 2 case (GPIAAF decides); other accidents and incidents that could have led to a
serious accident may be investigated at GPIAAF's discretion. -/
def art4Duty (o : Occurrence) (couldHaveLedToGrave : Bool) : Duty :=
  if !o.inScope then .none
  else if isGrave o then (if art4n2Exception o then .discretionary else .mandatory)
  else if couldHaveLedToGrave then .discretionary else .none

/-- Source: DL 394/2007 [decreto] art. 4 n.os 1 a 4 (vigor 2021-01-06). Whether an investigation is opened,
given GPIAAF's discretionary decision (weighing the n.º 4 criteria). -/
def investigated (o : Occurrence) (couldHaveLedToGrave gpiaafDecides : Bool) : Bool :=
  match art4Duty o couldHaveLedToGrave with
  | .mandatory => true
  | .discretionary => gpiaafDecides
  | .none => false

/-- Source: DL 394/2007 [decreto] art. 4 n.º 6 (vigor 2021-01-06). For heavy rail, the EU Railway Agency is
informed of the decision to investigate within 7 days of the decision. -/
def eraNoticeDeadline (o : Occurrence) (decision : Date) : Option Date :=
  if o.system == .heavyRail then some (decision.addDays 7) else none

/-- The two groupings of art. 4 n.º 2 differ exactly on a not-own-site level crossing. -/
theorem art4n2_readings_differ (o : Occurrence) :
    art4n2Exception o ≠ art4n2ExceptionAlt o ↔
      ((o.system == .lightMetro || o.system == .lightRail || o.system == .tram) &&
       (o.strikesPersons || o.collisionWithNonRailVehicle) &&
       !o.onOwnSite && o.isLevelCrossing) = true := by
  have key : ∀ s x own sh lx : Bool,
      (s && x && (!own || (sh && !lx))) ≠ (s && x && ((!own || sh) && !lx)) ↔
        (s && x && !own && lx) = true := by decide
  exact key _ _ _ _ _

/-- A serious accident outside the n.º 2 exception is always investigated, whatever GPIAAF decides. -/
theorem grave_always_investigated (o : Occurrence) (c d : Bool)
    (hs : o.inScope = true) (hg : isGrave o = true) (hx : art4n2Exception o = false) :
    investigated o c d = true := by
  simp [investigated, art4Duty, hs, hg, hx]

/-! ## Art. 8 — notification -/

/-- Source: DL 394/2007 [decreto] art. 8 n.º 1 (vigor 2021-01-06). All accidents and incidents in Portugal are
notifiable, except that for trams and funiculars in urban road context only serious accidents are. -/
def notifiable (o : Occurrence) : Bool :=
  o.inPortugal &&
  (if (o.system == .tram || o.system == .funicular) && o.urbanRoadContext then isGrave o else true)

/-- Parties bound to notify. -/
inductive Party | railwayOperator | infrastructureManager | imt | police | onBoardStaff | gpiaaf
  deriving DecidableEq, Repr

/-- Source: DL 394/2007 [decreto] art. 8 n.º 2 (vigor 2021-01-06). The notification duty lies on the railway
operators, the infrastructure manager and IMT, I. P. -/
def mustNotify : Party → Bool
  | .railwayOperator | .infrastructureManager | .imt => true
  | _ => false

/-- Source: DL 394/2007 [decreto] art. 8 n.º 3 a) (vigor 2021-01-06). The 1-hour cases: serious accidents,
collisions, derailments, level-crossing accidents, occurrences involving dangerous-goods trains. -/
def oneHourCase (o : Occurrence) : Bool :=
  isGrave o ||
  (o.isAccident && (o.category == .collision || o.category == .derailment || o.category == .levelCrossing)) ||
  o.dangerousGoodsTrain

/-- Source: DL 394/2007 [decreto] art. 8 n.º 3 (vigor 2021-01-06). Ceiling for the notification, in minutes
after the occurrence: 60 in the a) cases, 48 hours otherwise. -/
def notificationCeilingMin (o : Occurrence) : Nat :=
  if oneHourCase o then 60 else 48 * 60

/-- Source: DL 394/2007 [decreto] art. 8 n.os 1 a 3 (vigor 2021-01-06). A notification made `elapsed` minutes
after the occurrence complies with the ceiling (vacuous when the occurrence is not notifiable). -/
def notificationTimely (o : Occurrence) (notified : Bool) (elapsedMin : Nat) : Bool :=
  !notifiable o || (notified && decide (elapsedMin ≤ notificationCeilingMin o))

/-- Source: DL 394/2007 [decreto] art. 8 n.º 5 (vigor 2021-01-06). Police and military authorities send the
reports within at most 20 business days (count is an input in business days). -/
def policeReportTimely (businessDaysElapsed : Nat) : Bool := decide (businessDaysElapsed ≤ 20)

/-- Source: DL 394/2007 [decreto] art. 8 n.º 6 (vigor 2021-01-06). On-board staff (or, if unavailable, the
operator) draws up the occurrence report within 24 hours (input in hours). -/
def onBoardReportTimely (hoursElapsed : Nat) : Bool := decide (hoursElapsed ≤ 24)

/-- Source: DL 394/2007 [decreto] art. 8 n.º 8 (vigor 2021-01-06). GPIAAF decides whether to open the
investigation within at most two months of receiving the notification. -/
def openingDecisionDeadline (receipt : Date) : Date := addMonths receipt 2

/-- The urban-road tram/funicular exception never exempts a serious accident from notification. -/
theorem grave_in_portugal_notifiable (o : Occurrence) (hp : o.inPortugal = true) (hg : isGrave o = true) :
    notifiable o = true := by
  simp [notifiable, hp, hg]

/-- Every serious accident falls under the 1-hour ceiling. -/
theorem grave_one_hour (o : Occurrence) (hg : isGrave o = true) : notificationCeilingMin o = 60 := by
  simp [notificationCeilingMin, oneHourCase, hg]

/-! ## Art. 8-B — protection of the site -/

/-- Source: DL 394/2007 [decreto] art. 8-B n.º 2 (vigor 2021-01-06). The protected case: an *accident* whose
notification may not exceed one hour (art. 8 n.º 3 a)). -/
def siteProtected (o : Occurrence) : Bool := o.isAccident && oneHourCase o

/-- Source: DL 394/2007 [decreto] art. 8-B n.º 2 (vigor 2021-01-06). Third parties may remove elements, alter
the site or move rolling stock only with the responsible investigator's authorisation given with the judicial
authority's prior agreement, or when rescue or public safety requires it. -/
def thirdPartyMayAlter (o : Occurrence) (investigatorAuth judicialAgreement rescueOrSafety : Bool) : Bool :=
  !siteProtected o || rescueOrSafety || (investigatorAuth && judicialAgreement)

/-- Source: DL 394/2007 [decreto] art. 8-B n.º 7 (vigor 2021-01-06). Release of rolling stock / infrastructure
components: no longer needed for the investigation, and prior judicial authorisation. -/
def releaseValid (stillNeeded judicialAuth : Bool) : Bool := !stillNeeded && judicialAuth

/-- Source: DL 394/2007 [decreto] art. 8-B n.º 6 (vigor 2021-01-06). In the protected case, no repair or
maintenance before a valid release under n.º 7. -/
def mayRepair (o : Occurrence) (stillNeeded judicialAuth : Bool) : Bool :=
  !siteProtected o || releaseValid stillNeeded judicialAuth

/-- Without judicial authorisation, protected rolling stock can never be repaired. -/
theorem no_repair_without_judicial_auth (o : Occurrence) (h : siteProtected o = true) (n : Bool) :
    mayRepair o n false = false := by
  simp [mayRepair, releaseValid, h]

/-- A dangerous-goods *incident* has the 1-hour notification ceiling but no site protection. -/
theorem dangerous_goods_incident_unprotected (o : Occurrence)
    (hi : o.isAccident = false) (hd : o.dangerousGoodsTrain = true) :
    notificationCeilingMin o = 60 ∧ siteProtected o = false := by
  simp [notificationCeilingMin, oneHourCase, siteProtected, hi, hd]

/-! ## Art. 11-A — reports -/

/-- Source: DL 394/2007 [decreto] art. 11-A n.º 5 (vigor 2021-01-06). The final report is published no later
than 12 months after the occurrence. -/
def finalReportDeadline (occurrence : Date) : Date := addMonths occurrence 12

/-- The `k`-th anniversary of the occurrence. -/
def anniversary (occurrence : Date) (k : Nat) : Date := addMonths occurrence (12 * k)

/-- Source: DL 394/2007 [decreto] art. 11-A n.º 6 (vigor 2021-01-06). An interim statement is due on the
`k`-th anniversary (k ≥ 1) when the final report has not been published by then. -/
def interimDue (occurrence : Date) (published : Option Date) (k : Nat) : Bool :=
  decide (1 ≤ k) &&
  match published with
  | none => true
  | some p => decide (anniversary occurrence k < p)

/-- Source: DL 394/2007 [decreto] art. 11-A n.º 7 (vigor 2021-01-06). The annual report on the investigations
of year `y` is published by 30 September of year `y + 1`. -/
def annualReportDeadline (y : Nat) : Date := ⟨y + 1, 9, 30⟩

/-- A final report published after the 12-month deadline always triggers the first interim statement. -/
theorem late_report_triggers_interim (occ p : Date) (h : finalReportDeadline occ < p) :
    interimDue occ (some p) 1 = true := by
  simp only [interimDue, anniversary, finalReportDeadline] at *
  simp [h]

/-! ## Arts. 13 and 14 — reopening and retention -/

/-- Source: DL 394/2007 [decreto] art. 13 (vigor 1900-01-01). GPIAAF must reopen when new facts or relevant
evidence appear within 10 years after the homologation of the final report. -/
def mustReopen (homologation factsDate : Date) (newFacts : Bool) : Bool :=
  newFacts && decide (homologation ≤ factsDate) && decide (factsDate ≤ addMonths homologation 120)

/-- Source: DL 394/2007 [decreto] art. 14 (vigor 1900-01-01). Documentation is kept 10 years from the
homologation of the final report or, after a reopening, of the report resulting from the reopening. -/
def retentionEnd (finalHomologation : Date) (reopeningHomologation : Option Date) : Date :=
  addMonths (reopeningHomologation.getD finalHomologation) 120

/-- Without reopening, the reopening window of art. 13 ends exactly when the retention of art. 14 ends: new
facts arising on the last day still find the documentation, with zero margin. -/
theorem reopening_window_matches_retention (h f : Date) (hf : mustReopen h f true = true) :
    f ≤ retentionEnd h none := by
  simp only [mustReopen, retentionEnd, Option.getD, Bool.true_and, Bool.and_eq_true,
    decide_eq_true_eq] at *
  exact hf.2

/-! ## Art. 15 — costs of expert examinations -/

/-- Nature of the expert examination or reconstruction (judgment input). -/
inductive Nature | infrastructure | operation
  deriving DecidableEq, Repr

/-- Source: DL 394/2007 [decreto] art. 15 n.os 1 e 2 (vigor 2021-01-06). The costs fall on the infrastructure
manager or the operator according to the nature of the examination; GPIAAF, if it advanced them, is reimbursed
by that party. -/
def costBearer : Nature → Party
  | .infrastructure => .infrastructureManager
  | .operation => .railwayOperator

/-- Source: DL 394/2007 [decreto] art. 15 n.º 3 (vigor 2021-01-06). Reimbursement within 90 days of the
notification by GPIAAF. -/
def reimbursementDeadline (notification : Date) : Date := notification.addDays 90

/-! ## Art. 16 — coimas -/

/-- A coima frame in cents. -/
structure Frame where
  lo : Cents
  hi : Cents
  deriving DecidableEq, Repr

def halve (f : Frame) : Frame := ⟨f.lo / 2, f.hi / 2⟩

/-- Source: DL 394/2007 [decreto] art. 16 n.º 1 (vigor 2021-01-06). Breach of art. 8 n.os 1 a 4:
1 000 € – 3 740 € (natural person), 2 500 € – 15 000 € (legal person). -/
def art16BaseFrame (legalPerson : Bool) : Frame :=
  if legalPerson then ⟨250000, 1500000⟩ else ⟨100000, 374000⟩

/-- Source: DL 394/2007 [decreto] art. 16 n.os 1 a 3 (vigor 2021-01-06). Limits halved for an incident of
art. 4 n.º 3, and halved (again) for attempt or negligence. -/
def art16Frame (legalPerson incidentArt4n3 attemptOrNegligence : Bool) : Frame :=
  let f := art16BaseFrame legalPerson
  let f := if incidentArt4n3 then halve f else f
  if attemptOrNegligence then halve f else f

/-- Every halving is exact in cents: no rounding question arises. -/
theorem art16_halvings_exact (lp i a : Bool) :
    let f := art16Frame lp i a
    let k : Int := (if i then 2 else 1) * (if a then 2 else 1)
    f.lo * k = (art16BaseFrame lp).lo ∧ f.hi * k = (art16BaseFrame lp).hi := by
  cases lp <;> cases i <;> cases a <;> decide

/-- All frames are well-formed, and the lowest possible coima is 250 € (natural person, incident, negligence). -/
theorem art16_frames_ordered (lp i a : Bool) :
    (art16Frame lp i a).lo ≤ (art16Frame lp i a).hi ∧ 25000 ≤ (art16Frame lp i a).lo := by
  cases lp <;> cases i <;> cases a <;> decide

/-- Source: DL 394/2007 [decreto] art. 16 n.º 4 (vigor 2021-01-06). Late reimbursement (art. 15 n.º 3): a coima
`c` between one tenth and half of the unpaid amount, never below 500 € nor above 5 000 € (exact, no division). -/
def art16n4Admissible (unpaid c : Cents) : Prop :=
  unpaid ≤ 10 * c ∧ 2 * c ≤ unpaid ∧ 50000 ≤ c ∧ c ≤ 500000

/-- The constraints of art. 16 n.º 4 can be met together only for unpaid amounts between 1 000 € and 50 000 €;
outside that band the absolute floor or ceiling has to prevail over the fraction. -/
theorem art16n4_satisfiable_iff (unpaid : Cents) :
    (∃ c, art16n4Admissible unpaid c) ↔ 100000 ≤ unpaid ∧ unpaid ≤ 5000000 := by
  unfold art16n4Admissible Cents at *
  constructor
  · rintro ⟨c, h1, h2, h3, h4⟩; omega
  · rintro ⟨h1, h2⟩
    by_cases hs : unpaid ≤ 1000000
    · exact ⟨unpaid / 2, by omega, by omega, by omega, by omega⟩
    · exact ⟨500000, by omega, by omega, by omega, by omega⟩

/-! ## Art. 17 — competence and revenue -/

/-- Source: DL 394/2007 [decreto] art. 17 n.º 1 (vigor 1900-01-01). GPIAAF processes the contraordenações; its
director applies the coimas. -/
inductive Role | processes | appliesCoima
  deriving DecidableEq, Repr

/-- Source: DL 394/2007 [decreto] art. 17 n.º 1 (vigor 1900-01-01). Body competent for each step. -/
def competent : Role → String
  | .processes => "GPIAAF"
  | .appliesCoima => "Diretor do GPIAAF"

/-- Source: DL 394/2007 [decreto] art. 17 n.º 2 (vigor 1900-01-01). 40 % of the coima revenue to GPIAAF. -/
def gpiaafShareRate : Rate := 40000

/-- Source: DL 394/2007 [decreto] art. 17 n.º 2 (vigor 1900-01-01). The remainder (60 %) to the State. -/
def stateShareRate : Rate := 100000 - gpiaafShareRate

/-- The two shares exhaust the revenue exactly. -/
theorem revenue_split_exhaustive (x : Cents) :
    scaled x gpiaafShareRate + scaled x stateShareRate = scaled x 100000 := by
  unfold scaled stateShareRate gpiaafShareRate
  rw [← Int.mul_add]; rfl

end Law.Acts.DL_394_2007.P007
