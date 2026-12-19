import Law.Common
import Law.Prazos.Counting

/-!
# Decreto-Lei n.º 259/2009 (arbitragem obrigatória, necessária e sobre serviços mínimos) — batch 007

Articles formalized (context `corpo`): 2, 3, 4, 5, 7, 8, 9, 10, 11, 12, 13, 18, 21, 22, 24, 27, 32.
Triaged: none.

## Modelling choices and readings
* Time inside a procedure is a natural number of **hours** (`Hour`); "N dias" is `24 * N` hours, counted
  continuously (the decree does not say whether the CPC suspension in judicial holidays applies; art. 27 n.º 1
  says minimum-services arbitration runs "em qualquer dia do calendário"). Periods in months / years use
  `Law.Prazos.addMonths` (CC 279 c) style: same day, clamped to the end of month).
* Art. 2 n.º 3: after three years a list stays valid until the members of the replacing list sign their
  acceptance terms. N.º 4: an arbitrator of a tribunal "em funcionamento" when the list expires stays to the end.
* Art. 3: days are absolute day numbers. N.º 4's 30 days for the commission are counted from the n.º 3 deadline
  (90 days before the end of validity); n.º 5's 30 days from the end of the n.º 4 period. The commission of
  n.º 2 has 5 members (CES president + 2 + 2); "por maioria" = at least 3 of 5.
* Art. 4 n.º 1 / art. 9 n.º 1: "nos 12 meses anteriores" / "no ano anterior" are read as: the last day of the
  situation / relation is more than 12 months before the signature / designation (`addMonths last 12 < date`).
* Art. 5 n.º 2: resignation takes effect 30 days after the communication, or, if an arbitration in which the
  arbitrator takes part is still running on that 30th day ("nesta data em curso"), at its end.
* Art. 7: the defaulting party may replace the drawn arbitrator within 48 h of the notification of the drawn
  identity; a late designation under n.º 1 counts as a failure to designate. N.º 7: breach of n.º 1 (designation
  and communication within 72 h) is a "contra-ordenação muito grave" (amount frame not in this decree).
* Art. 8 n.º 2: "caso fiquem pelo menos seis árbitros disponíveis" has two readings: six remain *after* the
  most recent arbitrator is excluded (`poolAfter`, the literal "fiquem", used as main reading) or six are
  available *before* that exclusion (`poolBefore`). They differ exactly when six are available
  (`art8_readings_differ`).
* Art. 12 n.º 1 borrows the form of n.º 2 a) (communication of the agreement "em três dias") for obligatory
  arbitration; read as: an agreed object communicated within 3 days of the tribunal's notification replaces the
  minister's.
* Art. 21 n.º 2: the extension of 15 days is granted once ("por 15 dias"), only with agreement of the tribunal
  and the parties. Whether an art. 13 n.º 3 suspension stops the 60-day clock is not stated; the suspension
  is an explicit input (`suspendedHours`) added to the deadline only under the reading that it does.
* Art. 24 n.º 4: the three elements (period, geographic scope, sectoral scope) must all coincide at least
  partially; the period overlap is computed, the other two are Bool inputs.
* Art. 27 n.º 5: the list of provisions applied to minimum-services arbitration is encoded as data
  (`appliedToMinServices`).
* Art. 32 n.º 1 (Portaria 1100/2006 keeps producing effects until a fees law enters into force) is encoded as
  a Bool condition; the content of the Portaria is not read.

## Notes (not findings)
* Art. 3 n.ºs 4–5 give a fallback only for the party lists of n.º 1; a presidents' list not revised in time has
  no fallback, but art. 2 n.º 3 keeps the old list valid until a new one is signed, so nothing is left without a
  list. The whole escalation of art. 3 ends 30 days before the end of validity (`art3_escalation_ends_30_days_early`).
* Art. 27 n.º 5 applies art. 9 n.º 4 (the CES president decides the "requerimento de impedimento") but not
  art. 9 n.º 3, which creates that request and its 24 h deadline, nor n.º 5 (declaration of acceptance and
  independence), although art. 11 n.º 1 (applied) presupposes that declaration (`art27_applies_9_4_not_9_3`).
  The request remains possible under the subsidiary CPC regime of art. 9 n.º 2 (applied), so this is a gap in
  the deadline, not a contradiction.
* Art. 27 n.º 5 applies art. 22, whose n.º 3 refers to art. 7 n.º 6, which is not itself applied.
* Art. 8 does not say what happens if no arbitrator is available after the exclusions.

## Findings
None.

## Left out
Art. 2 n.º 1, art. 3 n.º 1 (who drafts the lists), art. 4 n.º 2 (publication in the BTE), art. 8 n.ºs 5–6,
art. 9 n.º 2 (CPC impediments), art. 12 n.º 3 hearing content, art. 21 n.º 6, art. 22 n.º 1 (apelação regime),
art. 27 n.ºs 2, 7 (procedural acts with no decidable condition).
-/

namespace Law.Acts.DL_259_2009.P007

open Law

abbrev Hour := Nat

/-- `n` days in hours. -/
def days (n : Nat) : Hour := 24 * n

/-- `event` happens at most `n` hours after `start`. -/
def withinH (start event : Hour) (n : Nat) : Bool := event ≤ start + n

/-! ## Art. 2 — lists of arbitrators -/

inductive ListKind | presidents | workers | employers
  deriving DecidableEq, Repr

/-- Source: DL 259/2009 [corpo] art. 2 n.º 2 (vigor 1900-01-01). Size of each list: 16 presidents, 12 workers' and 12 employers' arbitrators. -/
def listSize : ListKind → Nat
  | .presidents => 16
  | .workers => 12
  | .employers => 12

/-- Source: DL 259/2009 [corpo] art. 2 n.º 3 (vigor 1900-01-01). A list is valid for three years and, after that, until the members of the replacing list sign their acceptance terms. -/
def listValid (start today : Date) (successorSigned : Bool) : Bool :=
  decide (today < Law.Prazos.addMonths start 36) || !successorSigned

/-- Source: DL 259/2009 [corpo] art. 2 n.º 4 (vigor 1900-01-01). An arbitrator keeps office if the list is valid, or if a tribunal in which he sits was running when the list expired, until that process ends. -/
def arbitratorInOffice (listStillValid tribunalRunningAtExpiry processEnded : Bool) : Bool :=
  listStillValid || (tribunalRunningAtExpiry && !processEnded)

/-- Expiry alone never ends a list: without signed successor it stays valid. -/
theorem list_valid_without_successor (start today : Date) : listValid start today false = true := by
  simp [listValid]

/-! ## Art. 3 — drawing up and revising the lists (days as absolute day numbers) -/

/-- Source: DL 259/2009 [corpo] art. 3 n.º 2 (vigor 1900-01-01). The presidents' list is drawn up within 30 days after the (later of the) two party lists. -/
def presidentsListOnTime (workersDone employersDone presidentsDone : Nat) : Bool :=
  presidentsDone ≤ max workersDone employersDone + 30

inductive Reviser | confederations | commission | cesPresident | none
  deriving DecidableEq, Repr

/-- Source: DL 259/2009 [corpo] art. 3 n.ºs 3, 4, 5 (vigor 1900-01-01). Who is competent, on day `t`, to revise a party list whose validity ends on day `validityEnd`: the confederations until 90 days before the end; if they did not, the commission for 30 days (deciding by majority); if it did not, the CES president for 30 more days. -/
def partyListReviser (validityEnd t : Nat) (confedRevised commissionDecided : Bool) : Reviser :=
  if t ≤ validityEnd - 90 then .confederations
  else if confedRevised then .none
  else if t ≤ validityEnd - 90 + 30 then .commission
  else if commissionDecided then .none
  else if t ≤ validityEnd - 90 + 60 then .cesPresident
  else .none

/-- Source: DL 259/2009 [corpo] art. 3 n.ºs 2, 4 (vigor 1900-01-01). The commission (CES president, 2 union and 2 employer representatives) decides by majority: at least 3 of its 5 votes. -/
def commissionMajority (presidentVotes unionVotes employerVotes : Nat) : Bool :=
  presidentVotes ≤ 1 && unionVotes ≤ 2 && employerVotes ≤ 2 && presidentVotes + unionVotes + employerVotes ≥ 3

/-- No single group can form the commission's majority alone. -/
theorem commission_needs_two_groups (p u e : Nat) (h : commissionMajority p u e = true) :
    (p > 0 ∧ u > 0) ∨ (p > 0 ∧ e > 0) ∨ (u > 0 ∧ e > 0) := by
  simp [commissionMajority] at h
  omega

/-- The whole escalation (confederations, commission, CES president) ends 30 days before the end of validity. -/
theorem art3_escalation_ends_30_days_early (validityEnd t : Nat) (b c : Bool)
    (hE : 90 ≤ validityEnd) (ht : validityEnd - 30 < t) :
    partyListReviser validityEnd t b c = .none := by
  unfold partyListReviser
  have h1 : ¬ t ≤ validityEnd - 90 := by omega
  have h2 : ¬ t ≤ validityEnd - 90 + 30 := by omega
  have h3 : ¬ t ≤ validityEnd - 90 + 60 := by omega
  simp [h1, h2, h3]

/-! ## Art. 4 — acceptance term and impediments -/

/-- Source: DL 259/2009 [corpo] art. 4 n.º 1 a), b) (vigor 1900-01-01). A presidential arbitrator may sign the declaration only if he is not, and was not in the previous 12 months, a member of corporate bodies of a union / employers' association / affiliated employer, nor working for one (`lastInSituation` = last day in such a situation). Party arbitrators need no such declaration. -/
def acceptanceDeclarationTrue (isPresident : Bool) (lastInSituation : Option Date) (signing : Date) : Bool :=
  if !isPresident then true
  else match lastInSituation with
    | none => true
    | some last => decide (Law.Prazos.addMonths last 12 < signing)

/-- Source: DL 259/2009 [corpo] art. 4 n.º 4 (vigor 1900-01-01). Sanction: barred from any list for five years from the breach. -/
def barredFromLists (breach today : Date) : Bool :=
  decide (today < Law.Prazos.addMonths breach 60)

/-- Source: DL 259/2009 [corpo] art. 4 n.ºs 3, 4 (vigor 1900-01-01). The sanction applies to an arbitrator who signed while in a situation of n.º 1, or who, during the list's validity, fell into one without resigning first. -/
def art4SanctionApplies (signedWhileImpeded impededDuringValidity resignedBefore : Bool) : Bool :=
  signedWhileImpeded || (impededDuringValidity && !resignedBefore)

/-- Source: DL 259/2009 [corpo] art. 4 n.º 4 (vigor 1900-01-01). Fees to return: those for arbitration activity on or after the day the impediment arose. -/
def feesToReturn (activities : List (Date × Cents)) (impediment : Date) : Cents :=
  (activities.filter (fun a => decide (impediment ≤ a.1))).foldl (fun s a => s + a.2) 0

/-! ## Art. 5 — substitution of a list member -/

/-- Source: DL 259/2009 [corpo] art. 5 n.º 1 (vigor 1900-01-01). Grounds for substitution in the list: death, resignation, permanent incapacity, or (presidents only) an impediment of art. 4 n.º 1 or 3. -/
def mustBeReplacedInList (death resignation permIncapacity impediment isPresident : Bool) : Bool :=
  death || resignation || permIncapacity || (isPresident && impediment)

/-- Source: DL 259/2009 [corpo] art. 5 n.º 2 (vigor 1900-01-01). Resignation takes effect 30 days after its communication, or at the end of an arbitration in which the arbitrator takes part and that is still running on that date. -/
def resignationEffective (communicated : Nat) (runningArbitrationEnd : Option Nat) : Nat :=
  match runningArbitrationEnd with
  | some e => if e > communicated + 30 then e else communicated + 30
  | none => communicated + 30

theorem resignation_never_before_30 (c : Nat) (r : Option Nat) : c + 30 ≤ resignationEffective c r := by
  unfold resignationEffective; split
  · split <;> omega
  · omega

/-- Source: DL 259/2009 [corpo] art. 5 n.º 4 (vigor 1900-01-01). The substitute is bound to the validity of the list (art. 2 n.ºs 3–4), counted from the list's start, not from the substitution. -/
def substituteValid (listStart today : Date) (successorSigned : Bool) : Bool :=
  listValid listStart today successorSigned

/-! ## Art. 7 — designation of the arbitrators -/

inductive PartyArbSource | party | drawn | partyAfterDraw
  deriving DecidableEq, Repr

/-- Source: DL 259/2009 [corpo] art. 7 n.ºs 1, 2, 3 (vigor 1900-01-01). Each party designates its arbitrator within 72 h of the notification of the despacho; failing that, an arbitrator is drawn from its side's list; the defaulting party may still replace him within 48 h of the notification of the drawn identity. -/
def partyArbitratorSource (notified : Hour) (designated : Option Hour) (drawNotified : Hour)
    (substitute : Option Hour) : PartyArbSource :=
  let afterDraw := match substitute with
    | some s => if drawNotified ≤ s && withinH drawNotified s 48 then PartyArbSource.partyAfterDraw
                else .drawn
    | none => .drawn
  match designated with
  | some t => if withinH notified t 72 then .party else afterDraw
  | none => afterDraw

inductive ThirdArbSource | chosenByArbitrators | drawnFromPresidents
  deriving DecidableEq, Repr

/-- Source: DL 259/2009 [corpo] art. 7 n.ºs 4, 5 (vigor 1900-01-01). The party arbitrators choose the third within 72 h of the last designation communication; failing that, he is drawn from the presidents' list. -/
def thirdArbitratorSource (lastCommunication : Hour) (chosen : Option Hour) : ThirdArbSource :=
  match chosen with
  | some t => if withinH lastCommunication t 72 then .chosenByArbitrators else .drawnFromPresidents
  | none => .drawnFromPresidents

/-- Source: DL 259/2009 [corpo] art. 7 n.º 6 (vigor 1900-01-01). Grounds for replacing an arbitrator in the tribunal: those of art. 5 n.º 1, temporary incapacity, or (president) an impediment arising during validity without resignation. -/
def mustBeReplacedInTribunal (art5Ground tempIncapacity isPresident impedimentArose resigned : Bool) : Bool :=
  art5Ground || tempIncapacity || (isPresident && impedimentArose && !resigned)

/-- Source: DL 259/2009 [corpo] art. 7 n.º 7 (vigor 1900-01-01). Very serious administrative offence: the party failed to designate and communicate its arbitrator within 72 h (n.º 1). -/
def art7VerySeriousOffence (notified : Hour) (designated : Option Hour) (communicatedToAll : Bool) : Bool :=
  match designated with
  | some t => !(withinH notified t 72 && communicatedToAll)
  | none => true

/-- A designation within 72 h always keeps the party's choice, whatever the draw. -/
theorem timely_designation_kept (n t d : Hour) (s : Option Hour) (h : t ≤ n + 72) :
    partyArbitratorSource n (some t) d s = .party := by
  simp [partyArbitratorSource, withinH, h]

/-! ## Art. 8 — drawing of arbitrators -/

/-- Arbitrators not impeded and not acting as effective arbitrator in a running arbitration. -/
def basePool (ids : List Nat) (impeded active : Nat → Bool) : List Nat :=
  ids.filter (fun i => !impeded i && !active i)

/-- Source: DL 259/2009 [corpo] art. 8 n.º 2 (vigor 1900-01-01). Pool for the draw, main reading: the arbitrator of the most recently concluded arbitration is also excluded if at least six arbitrators remain after excluding him. -/
def poolAfter (ids : List Nat) (impeded active : Nat → Bool) (lastConcluded : Option Nat) : List Nat :=
  let b := basePool ids impeded active
  match lastConcluded with
  | some j => if (b.filter (· != j)).length ≥ 6 then b.filter (· != j) else b
  | none => b

/-- Source: DL 259/2009 [corpo] art. 8 n.º 2 (vigor 1900-01-01). Alternative reading: the exclusion applies if at least six are available before it. -/
def poolBefore (ids : List Nat) (impeded active : Nat → Bool) (lastConcluded : Option Nat) : List Nat :=
  let b := basePool ids impeded active
  match lastConcluded with
  | some j => if b.length ≥ 6 then b.filter (· != j) else b
  | none => b

/-- With exactly six available arbitrators, including the last one used, the two readings differ. -/
theorem art8_readings_differ :
    poolAfter [1, 2, 3, 4, 5, 6] (fun _ => false) (fun _ => false) (some 1) = [1, 2, 3, 4, 5, 6] ∧
    poolBefore [1, 2, 3, 4, 5, 6] (fun _ => false) (fun _ => false) (some 1) = [2, 3, 4, 5, 6] := by
  decide

/-- Source: DL 259/2009 [corpo] art. 8 n.ºs 3, 4 (vigor 1900-01-01). The parties are notified at least 24 h before the draw; if a representative is absent, CES officials replace them and the draw happens one hour after the set time. -/
def drawNoticeOk (notice drawTime : Hour) : Bool := notice + 24 ≤ drawTime

/-- Source: DL 259/2009 [corpo] art. 8 n.º 4 (vigor 1900-01-01). Actual time of the draw. -/
def actualDrawTime (setTime : Hour) (allRepsPresent : Bool) : Hour :=
  if allRepsPresent then setTime else setTime + 1

/-! ## Art. 9 — independence -/

/-- Source: DL 259/2009 [corpo] art. 9 n.º 1 (vigor 1900-01-01). Independent: no institutional or professional relation with an entity in the process now or in the previous year, and no direct or indirect interest in the outcome. -/
def independent (lastRelation : Option Date) (designation : Date) (otherInterest : Bool) : Bool :=
  !otherInterest && match lastRelation with
    | none => true
    | some r => decide (Law.Prazos.addMonths r 12 < designation)

/-- Source: DL 259/2009 [corpo] art. 9 n.º 3 (vigor 1900-01-01). Impediment request / excuse within 24 h of the communication of the designation or draw result or, if later, of knowledge of the fact. -/
def impedimentRequestOnTime (communication knowledge request : Hour) : Bool :=
  withinH (max communication knowledge) request 24

/-- Source: DL 259/2009 [corpo] art. 9 n.º 5 (vigor 1900-01-01). An arbitrator who does not ask to be excused signs the declaration of acceptance and independence within 48 h of designation. -/
def independenceDeclarationOnTime (designation signed : Hour) : Bool := withinH designation signed 48

/-- Source: DL 259/2009 [corpo] art. 9 n.º 6 (vigor 1900-01-01). Breach of n.ºs 1–2 carries the art. 4 n.º 4 sanction (five-year bar, fees returned). -/
def art9Sanction (breachedIndependence : Bool) (breach today : Date) : Bool :=
  breachedIndependence && barredFromLists breach today

/-! ## Art. 10 — limitation of activity -/

/-- Source: DL 259/2009 [corpo] art. 10 (vigor 1900-01-01). For two years after the end of the arbitration, the arbitrator may not do paid work for a party nor sit on the corporate bodies of an employer party. -/
def art10Forbidden (procEnd today : Date) (paidWorkForParty corpBodyOfEmployerParty : Bool) : Bool :=
  decide (today ≤ Law.Prazos.addMonths procEnd 24) && (paidWorkForParty || corpBodyOfEmployerParty)

/-! ## Art. 11 — constitution -/

/-- Source: DL 259/2009 [corpo] art. 11 n.º 1 (vigor 1900-01-01). The tribunal can be declared constituted only after all three arbitrators signed the declaration of acceptance and independence. -/
def canDeclareConstituted (signatures : List Bool) : Bool :=
  signatures.length = 3 && signatures.all id

/-- Source: DL 259/2009 [corpo] art. 11 n.º 2 (vigor 1900-01-01). Operation starts within 48 h of constitution. -/
def startOnTime (constituted started : Hour) : Bool := withinH constituted started 48

/-! ## Art. 12 — object of the arbitration -/

/-- Source: DL 259/2009 [corpo] art. 12 n.º 1 (vigor 1900-01-01). Obligatory arbitration: the minister's object, unless an agreed object is communicated within 3 days of the tribunal's notification. -/
def obligatoryObject {α : Type} (minister : α) (tribunalNotified : Hour) (agreed : Option (α × Hour)) : α :=
  match agreed with
  | some (o, t) => if withinH tribunalNotified t (days 3) then o else minister
  | none => minister

inductive ObjectSource | agreedByParties | definedByTribunal
  deriving DecidableEq, Repr

/-- Source: DL 259/2009 [corpo] art. 12 n.ºs 2, 3 (vigor 1900-01-01). Necessary arbitration: the tribunal notifies within 24 h of constitution; an agreement communicated within 3 days defines the object; otherwise the tribunal defines it within 3 days of the receipt of the written allegations (or of the end of their period). -/
def necessaryObjectSource (notified : Hour) (agreementCommunicated : Option Hour) : ObjectSource :=
  match agreementCommunicated with
  | some t => if withinH notified t (days 3) then .agreedByParties else .definedByTribunal
  | none => .definedByTribunal

/-- Source: DL 259/2009 [corpo] art. 12 n.ºs 2, 3 (vigor 1900-01-01). Deadlines of the necessary-arbitration object phase: notification ≤ constitution + 24 h; tribunal definition ≤ allegations closed + 3 days; a hearing needs 24 h notice. -/
def necessaryObjectTimely (constituted notified allegationsClosed defined : Hour)
    (hearing : Option (Hour × Hour)) : Bool :=
  withinH constituted notified 24 && withinH allegationsClosed defined (days 3) &&
  match hearing with
  | some (convened, held) => convened + 24 ≤ held
  | none => true

/-! ## Art. 13 — rules applicable -/

inductive ProcRule | deadline | art15 | art17 | other
  deriving DecidableEq, Repr

/-- Source: DL 259/2009 [corpo] art. 13 n.ºs 1, 2 (vigor 1900-01-01). The parties may agree other procedural rules, except deadlines and arts. 15 and 17, if communicated to the president by the start of the arbitration. -/
def agreedRuleEffective (r : ProcRule) (communicated arbitrationStart : Hour) : Bool :=
  r == .other && communicated ≤ arbitrationStart

/-- Source: DL 259/2009 [corpo] art. 13 n.ºs 3, 4 (vigor 1900-01-01). Suspension: once only, on joint request, for a period fixed by the tribunal of at most three months. -/
def suspensionAllowed (jointRequest alreadySuspended : Bool) (start resume : Date) : Bool :=
  jointRequest && !alreadySuspended && decide (resume ≤ Law.Prazos.addMonths start 3)

/-! ## Art. 18 — hearing of the parties -/

/-- Source: DL 259/2009 [corpo] art. 18 n.º 1 (vigor 1900-01-01). Notification within 48 h of constitution, 5 days for positions, and a reply period fixed between 5 and 15 days. -/
def art18Timely (constituted notified positionsDue replyPeriodDays : Nat) : Bool :=
  withinH constituted notified 48 && positionsDue == notified + days 5 &&
  5 ≤ replyPeriodDays && replyPeriodDays ≤ 15

/-! ## Art. 21 — decision -/

/-- Source: DL 259/2009 [corpo] art. 21 n.ºs 1, 2 (vigor 1900-01-01). Decision and notification within 60 days of constitution, plus 15 days if the tribunal and the parties agree. `suspendedHours` is added only under the reading that an art. 13 suspension stops the clock. -/
def decisionDeadline (constituted : Hour) (tribunalAgrees partiesAgree : Bool) (suspendedHours : Nat) : Hour :=
  constituted + days 60 + (if tribunalAgrees && partiesAgree then days 15 else 0) + suspendedHours

inductive Decider | majority | president
  deriving DecidableEq, Repr

/-- Source: DL 259/2009 [corpo] art. 21 n.º 3 (vigor 1900-01-01). Without a majority, the president decides. -/
def decider (votesForSomeSolution : Nat) : Decider :=
  if votesForSomeSolution ≥ 2 then .majority else .president

/-- Source: DL 259/2009 [corpo] art. 21 n.ºs 4, 5 (vigor 1900-01-01). Clarification request within 10 days of notification; an amended decision is sent for deposit within 10 days of the request. -/
def clarificationTimely (notified request sent : Hour) : Bool :=
  withinH notified request (days 10) && withinH request sent (days 10)

/-- The art. 18 written phase (48 h + 5 days + at most 15 days of replies) ends well inside the 60-day limit. -/
theorem art18_phase_fits_art21 (c n r : Nat) (hn : n ≤ c + 48) (hr : r ≤ 15) (a b : Bool) :
    n + days 5 + days r < decisionDeadline c a b 0 := by
  cases a <;> cases b <;> simp [decisionDeadline, days] <;> omega

/-- The longest possible deadline without suspension is 75 days. -/
theorem decision_deadline_max (c : Hour) (a b : Bool) : decisionDeadline c a b 0 ≤ c + days 75 := by
  cases a <;> cases b <;> simp [decisionDeadline, days] <;> omega

/-! ## Art. 22 — appeal -/

/-- Source: DL 259/2009 [corpo] art. 22 n.ºs 1, 2 (vigor 1900-01-01). Appeal to the Relação within 10 days of notification, with devolutive effect (the decision is not suspended). -/
def appealOnTime (notified filed : Hour) : Bool := withinH notified filed (days 10)

/-- Source: DL 259/2009 [corpo] art. 22 n.º 1 (vigor 1900-01-01). Devolutive effect: the decision keeps producing effects while the appeal is pending. -/
def decisionEffectiveDuringAppeal (_appealPending : Bool) : Bool := true

/-- Source: DL 259/2009 [corpo] art. 22 n.º 3 (vigor 1900-01-01). After revocation the new decision is given by the same arbitrators, each replaced only on an art. 7 n.º 6 ground. -/
def sameArbitratorAfterRevocation (art7_6Ground : Bool) : Bool := !art7_6Ground

/-! ## Art. 24 — tribunal for minimum services -/

/-- Source: DL 259/2009 [corpo] art. 24 n.ºs 1, 2, 3 (vigor 1900-01-01). Number drawn from each list: a standing summer tribunal (15-day periods in the summer judicial holidays) draws one effective and two substitutes; otherwise one effective and three substitutes. Returns (effective, substitutes). -/
def drawnPerList (summerStandingTribunal : Bool) : Nat × Nat :=
  if summerStandingTribunal then (1, 2) else (1, 3)

/-- Source: DL 259/2009 [corpo] art. 24 n.º 1 (vigor 1900-01-01). Length of each summer period covered by one standing tribunal, in days. -/
def summerPeriodDays : Nat := 15

/-- Source: DL 259/2009 [corpo] art. 24 n.º 4 (vigor 1900-01-01). The CES president may send the minimum-services decision to a tribunal with another pending strike if the periods and the geographic and sectoral scopes coincide at least partially and that tribunal gives a favourable opinion. -/
def mayDelegateToPendingTribunal (s1 e1 s2 e2 : Hour) (geoOverlap sectorOverlap pending favourable : Bool) : Bool :=
  decide (s1 ≤ e2 ∧ s2 ≤ e1) && geoOverlap && sectorOverlap && pending && favourable

/-- Every list (12 or 16) can supply the full art. 24 n.º 3 draw (4 names). -/
theorem lists_cover_draw (k : ListKind) :
    (drawnPerList false).1 + (drawnPerList false).2 ≤ listSize k := by
  cases k <;> decide

/-! ## Art. 27 — procedure for minimum services -/

/-- Source: DL 259/2009 [corpo] art. 27 n.º 4 (vigor 1900-01-01). The decision is notified at least 48 h before the strike starts. -/
def minServicesNotifiedOnTime (notified strikeStart : Hour) : Bool := notified + 48 ≤ strikeStart

/-- Source: DL 259/2009 [corpo] art. 27 n.º 6 (vigor 1900-01-01). Clarification requested within 12 h of notification; the tribunal answers within 12 h of the end of that period. -/
def minServicesClarificationTimely (notified request answer : Hour) : Bool :=
  withinH notified request 12 && withinH (notified + 12) answer 12

structure Precedent where
  sameParties : Bool
  identicalElements : Bool
  sameSense : Bool
  date : Date

/-- Source: DL 259/2009 [corpo] art. 27 n.º 3 (vigor 1900-01-01). Fast track: at least three decisions in the same sense, same parties, identical relevant elements, the last of them less than three years old; the tribunal may then decide at once (after hearing the parties) in equal circumstances. -/
def fastTrackAllowed (ps : List Precedent) (lastDecision today : Date) (equalCircumstances partiesHeard : Bool) : Bool :=
  let q := ps.filter (fun p => p.sameParties && p.identicalElements && p.sameSense)
  decide (q.length ≥ 3) && decide (today < Law.Prazos.addMonths lastDecision 36) &&
    equalCircumstances && partiesHeard

/-- Source: DL 259/2009 [corpo] art. 27 n.º 5 (vigor 1900-01-01). Provisions applied to minimum-services arbitration: art. 6 n.º 1 and n.º 2 (second part), art. 8, art. 9 n.ºs 1, 2, 4, 6, arts. 10, 11, 14 to 17, art. 19 n.ºs 2, 3, art. 20, art. 21 n.º 3, art. 22 (`num = none` asks about the whole article). -/
def appliedToMinServices (art : Nat) (num : Option Nat) : Bool :=
  match art, num with
  | 6, some 1 => true
  | 6, some 2 => true   -- second part only
  | 8, _ => true
  | 9, some n => n == 1 || n == 2 || n == 4 || n == 6
  | 10, _ | 11, _ | 14, _ | 15, _ | 16, _ | 17, _ | 20, _ | 22, _ => true
  | 19, some n => n == 2 || n == 3
  | 21, some 3 => true
  | _, _ => false

/-- Art. 9 n.º 4 (deciding the impediment request) applies, but n.º 3 (the request and its 24 h deadline) and n.º 5
(declaration of acceptance and independence) do not. -/
theorem art27_applies_9_4_not_9_3 :
    appliedToMinServices 9 (some 4) = true ∧ appliedToMinServices 9 (some 3) = false ∧
    appliedToMinServices 9 (some 5) = false := by decide

/-- The 60-day limit and the 10-day clarification of art. 21 do not apply; the appeal of art. 22 does. -/
theorem art27_appeal_but_no_60_days :
    appliedToMinServices 21 (some 1) = false ∧ appliedToMinServices 21 (some 4) = false ∧
    appliedToMinServices 22 (some 2) = true := by decide

/-- Fewer than three qualifying precedents never open the fast track. -/
theorem fast_track_needs_three (p1 p2 : Precedent) (l t : Date) (a b : Bool) :
    fastTrackAllowed [p1, p2] l t a b = false := by
  have h : ([p1, p2].filter (fun p => p.sameParties && p.identicalElements && p.sameSense)).length ≤ 2 :=
    Nat.le_trans (List.length_filter_le _ _) (by simp)
  have h3 : decide (([p1, p2].filter (fun p => p.sameParties && p.identicalElements && p.sameSense)).length ≥ 3)
      = false := by
    simp only [decide_eq_false_iff_not]; omega
  simp only [fastTrackAllowed, h3, Bool.false_and]

/-! ## Art. 32 — transitional -/

/-- Source: DL 259/2009 [corpo] art. 32 n.º 1 (vigor 1900-01-01). Portaria 1100/2006 keeps producing effects until legislation on arbitrators' and experts' fees enters into force. -/
def portaria1100Applies (feesLawInForce : Bool) : Bool := !feesLawInForce

/-- Source: DL 259/2009 [corpo] art. 32 n.º 2 (vigor 1900-01-01). The new list sizes of art. 2 n.º 2 apply only from the end of the three-year period then running; until then the previous size (an input, not in this text) applies. -/
def effectiveListSize (k : ListKind) (runningPeriodEnded : Bool) (previousSize : Nat) : Nat :=
  if runningPeriodEnded then listSize k else previousSize

end Law.Acts.DL_259_2009.P007
