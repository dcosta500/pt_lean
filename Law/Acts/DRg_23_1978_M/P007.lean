import Law.Common

/-!
# DRg 23/1978/M (Madeira parliamentary inquiries): initiative, admissibility, committee, deadlines, debate

## Articles formalized
2 (initiative; plenary deliberation within 15 days; minority request by one fifth, one per deputy per session),
2-A (5-day admissibility decision, liminar rejection, invitation to correct, 15-day resolution, appeal),
3 (15-day composition, posse by the 8th day, at most two substitutes per group, substitutes' rights, conflict-of-interest
condition), 4 (180 days from the first meeting plus at most 90), 5 (mandatory diligences, two per member, substitutes
counted with the member they replace; 15-day reply, extension or cancellation), 5-A (first meeting by the 8th day after
posse; recording unless the committee decides otherwise), 6-A (grounds for replacement, loss of membership after more than
four unjustified absences or breach of secrecy, two-thirds majority), 8 (written depositions within 15 days, one mandatory
deposition per member, content and signature of summons, experts with authorisation), 14 (agenda within 30 days, draft
resolutions within 15 days, the report is not voted).

## Modelling choices and readings
* Days are `Nat` indices (for instance `Law.Date.toDays`); "até ao k.º dia posterior a t" and "até k dias após t" are both
  read as "on a day in `[t, t + k]`" (`withinDays`). The act does not say business days, so all counts are calendar days.
* Art. 2 n.º 2 a): the trigger is "publicação no Diário ou à sua distribuição"; the caller supplies the trigger day.
* Art. 2 n.º 2 b): "pelo menos um quinto dos deputados em efetividade de funções" is `5 × signers ≥ deputiesInOffice`;
  "até ao limite de um por deputado e por sessão legislativa" is read as: no signer has already signed another such request
  in the same session.
* Art. 2-A n.os 2 and 3: n.º 2 says a request without grounds or scope is rejected liminarly; n.º 3 says the President
  verifies those same conditions and invites the first signer to supply what is missing. Two readings are defined:
  `admissibilityStrict` (n.º 2 first) and `admissibilityCorrectFirst` (correction invitation first, rejection only when the
  correction is not made). `admissibility_readings_differ` shows the case where they differ. This is a note, not a finding:
  the usual harmonising reading (correct first, reject if not corrected) resolves it.
* Art. 3 n.º 2 gives no trigger for the 15 days; it is the day of the act creating the inquiry (input). Art. 2-A n.º 4 b)
  gives the same 15 days from admission for the minority route; we compose them in `art_timeline_bound` as one period.
* Art. 5 n.º 4 and art. 8 n.º 3: "até ao limite máximo de duas diligências [um depoimento] por cada deputado que integre a
  comissão" is read per deputy (not pooled); with n.º 5 of art. 5, the count includes those requested by the deputy's
  substitutes.
* Art. 6-A n.º 5: "maioria qualificada de dois terços" does not say of whom; the base (members, or present) is an input.
* Judgment ("justificação ponderosa", "motivo fundado", "indispensáveis", "escusa justificada") is a `Bool` input.

## Notes (not findings)
* Art. 14 n.º 1 lets the President put the report on the agenda at any time within 30 days, while n.º 2 lets draft
  resolutions be filed up to day 15 and n.º 5 says they are appreciated together with the report. If the agenda day is set
  before day 15, a timely draft filed after it cannot be appreciated with the report (`art14_agenda_may_precede_drafts`).
  The President's discretion ("até 30 dias") resolves it; a note only.
* Art. 14 n.º 6 (the report is not voted in Plenary) does not conflict with art. 7 n.º 2 ("após a aprovação do relatório
  final", read this session): art. 13 n.º 2 e) (read this session) records the committee members' votes on the report.
* Worst case, from the entry of a minority request to the extinction of the committee: 5 + 15 + 8 + 8 + 180 + 90 = 306 days
  (`art_timeline_bound`).

## Findings
None.

## Left out
Art. 2 n.º 3 (publication in the JORAM), n.º 4 (revoked); art. 3 n.os 1, 7 (where the declaration is deposited);
art. 5 n.os 1 to 3 (powers); art. 5-A n.os 2, 3 (meetings on any day; notice to the President); art. 6-A n.os 2, 3
(communication of absences); art. 14 n.os 3, 4 (organisation of the debate; publication of minutes under art. 7).
-/

namespace Law.Acts.DRg_23_1978_M.P007

open Law

/-- "até ao k.º dia posterior a t": the act happens on a day in `[t, t + k]`. -/
def withinDays (t act : Nat) (k : Nat) : Bool := t ≤ act && act ≤ t + k

/-! ### Art. 2: initiative and the two routes -/

/-- Who may take the initiative. -/
inductive Initiator where
  | parliamentaryGroup
  | deputy
  | specializedCommittee
  deriving DecidableEq, Repr

/-- Source: DRg 23/1978/M [corpo] art. 2 n.º 1 (vigor 2017-08-03). Groups, deputies and specialised committees may initiate. -/
def mayInitiate : Initiator → Bool
  | .parliamentaryGroup => true
  | .deputy => true
  | .specializedCommittee => true

/-- Source: DRg 23/1978/M [corpo] art. 2 n.º 2 a) (vigor 2017-08-03). Plenary deliberation by the 15th day after publication/distribution. -/
def plenaryDeliberationTimely (trigger deliberation : Nat) : Bool :=
  withinDays trigger deliberation 15

/-- A minority request under art. 2 n.º 2 b). -/
structure MinorityRequest where
  signers : Nat
  deputiesInOffice : Nat
  /-- some signer has already signed another such request in this legislative session -/
  signerAlreadyUsedSession : Bool
  deriving Repr

/-- Source: DRg 23/1978/M [corpo] art. 2 n.º 2 b) (vigor 2017-08-03). At least one fifth of deputies in office, one request per deputy per session. -/
def minorityRequestValid (r : MinorityRequest) : Bool :=
  r.deputiesInOffice ≤ 5 * r.signers && r.signers ≤ r.deputiesInOffice && !r.signerAlreadyUsedSession

/-- One fifth is a floor: adding signers never invalidates a request. -/
theorem minorityRequest_monotone (r : MinorityRequest) (k : Nat)
    (h : minorityRequestValid r = true) (hk : r.signers + k ≤ r.deputiesInOffice) :
    minorityRequestValid { r with signers := r.signers + k } = true := by
  cases r with
  | mk s n u =>
    simp only [minorityRequestValid, Bool.and_eq_true, decide_eq_true_eq] at h ⊢
    exact ⟨⟨by omega, hk⟩, h.2⟩

/-- With 47 deputies in office, 9 signers do not suffice and 10 do. -/
theorem minorityRequest_47 :
    minorityRequestValid ⟨9, 47, false⟩ = false ∧ minorityRequestValid ⟨10, 47, false⟩ = true := by
  decide

/-! ### Art. 2-A: admissibility -/

inductive AdmissOutcome where
  | admitted
  | invitedToCorrect
  | rejected
  deriving DecidableEq, Repr

/-- Inputs to the President's admissibility check. -/
structure Initiative where
  statesGrounds : Bool
  delimitsScope : Bool
  /-- number and identity of signers, other formalities -/
  formalitiesOk : Bool
  /-- object and grounds compatible with the Constitution -/
  objectConstitutional : Bool
  deriving Repr

/-- Source: DRg 23/1978/M [corpo] art. 2-A n.º 1 (vigor 2017-08-03). Written decision on admissibility by the 5th day after entry. -/
def admissibilityDecisionTimely (entry decision : Nat) : Bool :=
  withinDays entry decision 5

/-- Source: DRg 23/1978/M [corpo] art. 2-A n.os 2, 3 (vigor 2017-08-03). Strict reading: missing grounds or scope is rejected liminarly (n.º 2); other defects are corrected (n.º 3). -/
def admissibilityStrict (i : Initiative) : AdmissOutcome :=
  if !(i.statesGrounds && i.delimitsScope) then .rejected
  else if !(i.formalitiesOk && i.objectConstitutional) then .invitedToCorrect
  else .admitted

/-- Source: DRg 23/1978/M [corpo] art. 2-A n.os 2, 3 (vigor 2017-08-03). Harmonising reading: every defect first gives an invitation to correct; rejection only if `correctionRefused`. -/
def admissibilityCorrectFirst (i : Initiative) (correctionRefused : Bool) : AdmissOutcome :=
  if i.statesGrounds && i.delimitsScope && i.formalitiesOk && i.objectConstitutional then .admitted
  else if correctionRefused then .rejected
  else .invitedToCorrect

/-- The readings differ exactly on an initiative without grounds or scope that has not yet been invited to correct. -/
theorem admissibility_readings_differ :
    admissibilityStrict ⟨false, true, true, true⟩ = .rejected ∧
    admissibilityCorrectFirst ⟨false, true, true, true⟩ false = .invitedToCorrect := by
  decide

/-- Both readings agree on admission. -/
theorem admissibility_agree_on_admission (i : Initiative) (c : Bool) :
    (admissibilityStrict i = .admitted) ↔ (admissibilityCorrectFirst i c = .admitted) := by
  cases i with
  | mk a b f o => cases a <;> cases b <;> cases f <;> cases o <;> cases c <;> decide

/-- Source: DRg 23/1978/M [corpo] art. 2-A n.º 5 (vigor 2017-08-03). A non-admission can always be appealed to the Plenary. -/
def appealToPlenary (o : AdmissOutcome) : Bool := o == .rejected

/-- The two routes of art. 2 n.º 2. -/
inductive Route where
  | plenaryDeliberation
  | minorityRequest
  deriving DecidableEq, Repr

/-- What follows admission. -/
inductive AfterAdmission where
  | sendToPlenary
  /-- the President signs the resolution, within the last admissible day -/
  | presidentResolution (lastDay : Nat)
  deriving DecidableEq, Repr

/-- Source: DRg 23/1978/M [corpo] art. 2-A n.º 4 (vigor 2017-08-03). Route a) goes to the Plenary; route b) gets the President's resolution within 15 days. -/
def afterAdmission (r : Route) (admission : Nat) : AfterAdmission :=
  match r with
  | .plenaryDeliberation => .sendToPlenary
  | .minorityRequest => .presidentResolution (admission + 15)

/-! ### Art. 3: constitution of the committee -/

/-- Source: DRg 23/1978/M [corpo] art. 3 n.º 2 (vigor 2017-08-03). Number of members fixed within at most 15 days. -/
def compositionTimely (creation fixing : Nat) : Bool := withinDays creation fixing 15

/-- Source: DRg 23/1978/M [corpo] art. 3 n.º 3 (vigor 2017-08-03). Posse by the 8th day after the President's deliberation. -/
def posseTimely (presidentDecision posse : Nat) : Bool := withinDays presidentDecision posse 8

/-- Source: DRg 23/1978/M [corpo] art. 3 n.º 4 (vigor 2017-08-03). At most two substitutes per parliamentary group. -/
def substitutesWithinLimit (substitutesOfGroup : Nat) : Bool := substitutesOfGroup ≤ 2

/-- Speaking and voting rights of a substitute at a meeting. -/
structure MeetingRights where
  attend : Bool
  speak : Bool
  vote : Bool
  deriving DecidableEq, Repr

/-- Source: DRg 23/1978/M [corpo] art. 3 n.º 5 (vigor 2017-08-03). Full rights at the meeting where substituting; elsewhere attendance only. -/
def substituteRights (substitutingAtThisMeeting : Bool) : MeetingRights :=
  if substitutingAtThisMeeting then ⟨true, true, true⟩ else ⟨true, false, false⟩

/-- Source: DRg 23/1978/M [corpo] art. 3 n.º 6 (vigor 2017-08-03). Posse and mandate (substitutes included) require no conflict of interest, proven by formal declaration. -/
def mayTakePosse (noConflictOfInterest declarationMade : Bool) : Bool :=
  noConflictOfInterest && declarationMade

/-! ### Art. 4: duration -/

/-- Source: DRg 23/1978/M [corpo] art. 4 n.os 1, 2 (vigor 2017-08-03). Extinction day: 180 days from the first meeting, plus an extension of at most 90 days granted on a reasoned request. -/
def extinctionDay (firstMeeting : Nat) (extensionRequested : Bool) (extensionGranted : Nat) : Nat :=
  firstMeeting + 180 + (if extensionRequested then min extensionGranted 90 else 0)

/-- The committee never lasts more than 270 days from its first meeting. -/
theorem extinction_le_270 (f : Nat) (r : Bool) (e : Nat) : extinctionDay f r e ≤ f + 270 := by
  unfold extinctionDay
  cases r <;> simp <;> omega

/-- Without a request no extension is possible, whatever the President grants. -/
theorem no_extension_without_request (f : Nat) (e : Nat) : extinctionDay f false e = f + 180 := by
  simp [extinctionDay]

/-! ### Art. 5: diligences and information requests -/

/-- Source: DRg 23/1978/M [corpo] art. 5 n.os 4, 5 (vigor 2017-08-03). A diligence deemed indispensable is mandatory while the deputy (with his substitutes) has requested fewer than two. -/
def diligenceMandatory (indispensable : Bool) (byDeputy bySubstitutes : Nat) : Bool :=
  indispensable && byDeputy + bySubstitutes < 2

/-- Substitutes cannot extend the quota: at most two mandatory diligences per member seat. -/
theorem diligence_quota (b s : Nat) (h : diligenceMandatory true b s = true) : b + s ≤ 1 := by
  simp [diligenceMandatory] at h
  omega

/-- Status of an information request. -/
inductive InfoStatus where
  | due (lastDay : Nat)
  | cancelled
  deriving DecidableEq, Repr

/-- Source: DRg 23/1978/M [corpo] art. 5 n.º 6 (vigor 2017-08-03). Reply within 15 days; on a weighty justification the committee may extend the period or cancel the request. -/
def infoStatus (request : Nat) (weightyJustification cancel : Bool) (extension : Nat) : InfoStatus :=
  if weightyJustification then
    (if cancel then .cancelled else .due (request + 15 + extension))
  else .due (request + 15)

/-- Without a justification the committee can neither extend nor cancel. -/
theorem info_fixed_without_justification (r : Nat) (c : Bool) (e : Nat) :
    infoStatus r false c e = .due (r + 15) := by
  simp [infoStatus]

/-! ### Art. 5-A: functioning -/

/-- Source: DRg 23/1978/M [corpo] art. 5-A n.º 1 (vigor 2017-08-03). First meeting by the 8th day after posse. -/
def firstMeetingTimely (posse firstMeeting : Nat) : Bool := withinDays posse firstMeeting 8

/-- Source: DRg 23/1978/M [corpo] art. 5-A n.os 4, 5 (vigor 2017-08-03). Meetings are recorded unless the committee decides otherwise on a well-founded ground; a recorded act requires detailed minutes with the signed statements annexed. -/
def recorded (wellFoundedGround committeeDecidedOtherwise : Bool) : Bool :=
  !(wellFoundedGround && committeeDecidedOtherwise)

/-- Source: DRg 23/1978/M [corpo] art. 5-A n.º 5 (vigor 2017-08-03). Minutes requirement when recorded. -/
def minutesRequired (wellFoundedGround committeeDecidedOtherwise : Bool) : Bool :=
  recorded wellFoundedGround committeeDecidedOtherwise

/-! ### Art. 6-A: deputies -/

/-- Source: DRg 23/1978/M [corpo] art. 6-A n.º 1 (vigor 2017-08-03). Grounds for replacing a member (besides the per-meeting substitution of art. 3 n.º 4). -/
def mayBeReplaced (lostMandate suspendedMandate justifiedExcuse : Bool) : Bool :=
  lostMandate || suspendedMandate || justifiedExcuse

/-- Source: DRg 23/1978/M [corpo] art. 6-A n.º 4 (vigor 2017-08-03). Loss of membership: breach of secrecy, or more than four unjustified absences. -/
def losesMembership (breachedSecrecy : Bool) (unjustifiedAbsences : Nat) : Bool :=
  breachedSecrecy || unjustifiedAbsences > 4

/-- The cliff is at the fifth unjustified absence. -/
theorem absences_cliff : losesMembership false 4 = false ∧ losesMembership false 5 = true := by decide

/-- Source: DRg 23/1978/M [corpo] art. 6-A n.os 5, 6 (vigor 2017-08-03). The committee finds a breach of secrecy and its author by two thirds; the base of the majority is an input. -/
def secrecyBreachFound (votesFor base : Nat) : Bool := 2 * base ≤ 3 * votesFor

/-- Source: DRg 23/1978/M [corpo] art. 6-A n.º 6 (vigor 2017-08-03). The President declares the loss when the deliberation finds the breach and identifies the author. -/
def presidentDeclaresLoss (votesFor base : Nat) (authorIdentified : Bool) : Bool :=
  secrecyBreachFound votesFor base && authorIdentified

/-! ### Art. 8: summoning persons -/

/-- Persons entitled to depose in writing. -/
inductive Deponent where
  | presidentGovernment
  | formerPresidentGovernment
  | presidentAssembly
  | formerPresidentAssembly
  | other
  deriving DecidableEq, Repr

/-- Source: DRg 23/1978/M [corpo] art. 8 n.º 2 (vigor 2017-08-03). Who may choose to depose in writing. -/
def mayDeposeInWriting : Deponent → Bool
  | .other => false
  | _ => true

/-- Source: DRg 23/1978/M [corpo] art. 8 n.º 2 (vigor 2017-08-03). Written declaration within 15 days of notification of the facts. -/
def writtenDepositionTimely (notification sent : Nat) : Bool := withinDays notification sent 15

/-- Source: DRg 23/1978/M [corpo] art. 8 n.º 3 (vigor 2017-08-03). An indispensable deposition is mandatory while the deputy (with substitutes, art. 5 n.º 5) has requested none. -/
def depositionMandatory (indispensable : Bool) (byDeputy bySubstitutes : Nat) : Bool :=
  indispensable && byDeputy + bySubstitutes < 1

/-- Who signed a summons. -/
inductive Signatory where
  | committeeChair
  | assemblyPresidentAtChairRequest
  | other
  deriving DecidableEq, Repr

/-- Source: DRg 23/1978/M [corpo] art. 8 n.º 4 (vigor 2017-08-03). A summons is valid if signed by the chair (or the President at his request) and states object, place, day and hour. -/
def summonsValid (s : Signatory) (object place day hour : Bool) : Bool :=
  s != .other && object && place && day && hour

/-- Source: DRg 23/1978/M [corpo] art. 8 n.º 5 (vigor 2017-08-03). Technical support or experts need the President's authorisation. -/
def mayHireExperts (presidentAuthorised : Bool) : Bool := presidentAuthorised

/-! ### Art. 14: debate -/

/-- Source: DRg 23/1978/M [corpo] art. 14 n.º 1 (vigor 2017-08-03). The report is put on the agenda within 30 days of distribution. -/
def agendaTimely (distribution agenda : Nat) : Bool := withinDays distribution agenda 30

/-- Source: DRg 23/1978/M [corpo] art. 14 n.os 2, 5 (vigor 2017-08-03). Draft resolutions filed within 15 days of distribution, appreciated with the report. -/
def draftResolutionTimely (distribution filed : Nat) : Bool := withinDays distribution filed 15

/-- Source: DRg 23/1978/M [corpo] art. 14 n.º 6 (vigor 2017-08-03). The report is not put to a vote. -/
def reportVoted : Bool := false

/-- Note: a timely agenda day may fall before a timely draft resolution (day 10 vs day 14). -/
theorem art14_agenda_may_precede_drafts :
    ∃ d a f : Nat, agendaTimely d a = true ∧ draftResolutionTimely d f = true ∧ a < f :=
  ⟨0, 10, 14, by decide, by decide, by decide⟩

/-- If the agenda day is on or after day 15, every timely draft precedes it. -/
theorem art14_late_agenda_covers_drafts (d a f : Nat) (ha : d + 15 ≤ a)
    (hf : draftResolutionTimely d f = true) : f ≤ a := by
  simp [draftResolutionTimely, withinDays] at hf
  omega

/-! ### Overall timeline (arts. 2-A, 3, 4, 5-A) -/

/-- Minority route: if every step meets its deadline, the committee is extinct at most 306 days after the request enters. -/
theorem art_timeline_bound (entry admission composition posse first : Nat) (r : Bool) (e : Nat)
    (h1 : admissibilityDecisionTimely entry admission = true)
    (h2 : compositionTimely admission composition = true)
    (h3 : posseTimely composition posse = true)
    (h4 : firstMeetingTimely posse first = true) :
    extinctionDay first r e ≤ entry + 306 := by
  have := extinction_le_270 first r e
  simp [admissibilityDecisionTimely, compositionTimely, posseTimely, firstMeetingTimely, withinDays] at *
  omega

end Law.Acts.DRg_23_1978_M.P007
