import Law.Common
import Law.Idades.Ages
import Law.Eleicoes.PresidenteRegioes

/-!
# Lei Orgânica n.º 1/2006 (decreto), batch 025 — Madeira regional election: capacity, immunities,
# candidacies and their litigation, polling assemblies and desks

## Formalized
* art. 1.º: active electoral capacity (Portuguese, "maiores de 18 anos"; dual nationality irrelevant).
* art. 10.º, art. 54.º: immunity of candidates (pre-trial detention; criminal proceedings stayed until
  proclamation) and of list delegates (detention during the assembly).
* art. 23.º: coalition names/symbols — TC session the day after presentation, appeal 24 h, plenary 48 h.
* arts. 25.º, 29.º, 30.º, 31.º, 33.º, 35.º, 37.º, 38.º, 39.º: filing (40 days before), verification,
  cure, rejection of candidates and lists, complaints, TC appeal, decision and publication.
* arts. 40.º, 42.º: substitution (until 15 days before; grounds a)–c)) and withdrawal (list: 48 h before;
  candidate: notarised declaration, list stays valid).
* arts. 43.º, 44.º, 46.º: assemblies, splitting, editais; meeting at 8 h.
* arts. 47.º, 47.º-A, 50.º, 51.º, 55.º, 56.º: desks, excuses, mobile early-voting desks (11 + 18 + 9),
  designation chain, constitution, rolls, working materials.

## Modelling choices and readings
* Day deadlines: `Int` day offsets with election day = 0. "Até N dias antes" / "até ao N.º dia anterior"
  both read as `day ≤ −N`. Hour deadlines: `Nat` hours after the stated trigger.
* Judgment inputs (`Bool`): "sensivelmente superior a 1000/500", "motivo de força maior ou justa causa",
  "reconhecida idoneidade", whether the elector "o possa fazer" (art. 47.º n.º 6).
* art. 1.º "maiores de 18 anos": completed years (reading R1 of `Law.Idades.Ages`).
* art. 47.º n.º 5 a) "idade superior a 65 anos": literal, completed years > 65 or 65 and past the birthday.
* arts. 10.º n.º 1 / 54.º n.º 1 "pena superior a três anos": maximum prison strictly above 36 months; the
  two conditions are cumulative.
* Out-of-batch facts restated locally with their own `Source:` line: art. 22.º n.º 1 (coalitions
  communicated "até à apresentação efectiva das candidaturas"), art. 49.º n.ºs 1–2 (delegates by the 25th
  day before), art. 84.º-A n.º 7 (mobile early vote on the 7th day before). The candidacy-litigation chain
  `maChain` (arts. 25.º, 29.º–38.º, hours) is imported from `Law.Eleicoes.PresidenteRegioes`.

## Notes (not findings)
* art. 40.º n.º 1 a) (substitution after a definitive ineligibility ruling) is usable only if the whole
  litigation chain ends by day −15: `ineligibility_substitution_window` — iff the acts the law leaves
  unbounded ("imediatamente", afixação) take at most 192 h.
* art. 42.º n.º 3 sets no deadline for a candidate's withdrawal, and keeps the list valid; after day −15
  (art. 40.º n.º 1) the withdrawn candidate can no longer be replaced (`late_candidate_withdrawal`).
  The list then runs with fewer than the art. 15.º count; the law says so expressly, hence no finding.
* art. 50.º n.º 7, applied to mobile early-voting desks by n.º 8, lets members justify impossibility "até
  três dias antes das eleições", i.e. after the mobile desk has already sat on day −7 (art. 84.º-A n.º 7):
  `mobile_excuse_after_vote`. Harmless (the general adaptation clause), recorded as a note.
* art. 10.º n.º 1 requires flagrante delicto *and* a > 3-year crime for pre-trial detention of a
  candidate — same test as art. 54.º n.º 1 for delegates (`candidate_delegate_same_test`).
* art. 25.º n.º 2 still names the "juízos cíveis do Tribunal da Comarca do Funchal"; kept as text.

## Theorems
`capacity_iff_not_minor`, `capacity_dual_nationality`, `candidate_delegate_same_test`,
`coalition_litigation_end`, `ineligibility_substitution_window`, `late_candidate_withdrawal`,
`split_chain_before_editais`, `designation_chain_fits`, `delegates_before_meeting`,
`mobile_excuse_after_vote`, `mobileDesks_total`, `members_present_before_late_limit`.

## Findings
None.
-/

namespace Law.Acts.LO_1_2006.P025
open Law.Idades.Ages

/-! ### Art. 1.º — active electoral capacity -/

/-- Source: LO 1/2006 [decreto] art. 1 n.ºs 1-2 (vigor 1900-01-01). Active capacity for the Madeira regional assembly: Portuguese citizen with 18 completed years; holding another nationality does not remove it. -/
def activeCapacity (portuguese : Bool) (_otherNationality : Bool) (a : Age) : Prop :=
  portuguese = true ∧ completed 18 a

/-- For a Portuguese citizen, capacity coincides with not being a minor (CC art. 122.º). -/
theorem capacity_iff_not_minor (o : Bool) (a : Age) : activeCapacity true o a ↔ ¬ minor a := by
  unfold activeCapacity minor completed; simp

theorem capacity_dual_nationality (p : Bool) (a : Age) :
    activeCapacity p true a ↔ activeCapacity p false a := Iff.rfl

/-! ### Art. 10.º and art. 54.º — immunities -/

/-- Source: LO 1/2006 [decreto] art. 10 n.º 1 (vigor 1900-01-01). A candidate may be held in pre-trial detention only for a crime with maximum prison above 3 years (36 months) and in flagrante delicto. -/
def candidateDetainable (maxPrisonMonths : Nat) (flagrante : Bool) : Bool :=
  decide (36 < maxPrisonMonths) && flagrante

/-- Source: LO 1/2006 [decreto] art. 10 n.º 2 (vigor 1900-01-01). Criminal proceedings against a candidate indicted (pronúncia or equivalent) may continue only after the proclamation of the results. -/
def proceedingsMayContinue (indicted proclaimed : Bool) : Bool := !indicted || proclaimed

/-- Source: LO 1/2006 [decreto] art. 54 n.º 1 (vigor 1900-01-01). A list delegate may be detained during the assembly only for a crime with maximum prison above 3 years and in flagrante delicto. -/
def delegateDetainable (assemblyRunning : Bool) (maxPrisonMonths : Nat) (flagrante : Bool) : Bool :=
  !assemblyRunning || (decide (36 < maxPrisonMonths) && flagrante)

/-- Source: LO 1/2006 [decreto] art. 54 n.º 2 (vigor 1900-01-01); art. 51 n.º 5 (vigor 2025-01-28). Delegates and desk members are excused from work on election day (0) and the day after (1), keeping all rights including pay. -/
def workExempt (isDeskMemberOrDelegate provedQuality : Bool) (day : Int) : Bool :=
  isDeskMemberOrDelegate && provedQuality && (day == 0 || day == 1)

theorem candidate_delegate_same_test (m : Nat) (f : Bool) :
    delegateDetainable true m f = candidateDetainable m f := by
  simp [delegateDetainable, candidateDetainable]

/-! ### Art. 23.º — coalitions (with art. 22.º n.º 1) -/

/-- Source: LO 1/2006 [decreto] art. 22 n.º 1 (vigor 1900-01-01). Coalitions are communicated to the TC "até à apresentação efectiva das candidaturas" (day offset `p` ≤ the filing day). -/
def coalitionOnTime (p filingDay : Int) : Prop := p ≤ filingDay

/-- Source: LO 1/2006 [decreto] art. 23 n.º 1 (vigor 1900-01-01). The TC rules on names, acronyms and symbols in session on the day after the presentation. -/
def coalitionSessionDay (p : Int) : Int := p + 1

/-- Source: LO 1/2006 [decreto] art. 23 n.ºs 2-3 (vigor 1900-01-01). Appeal to the TC plenary by agents of any list within 24 h of the edital's posting. -/
def coalitionAppealOnTime (byListAgent : Bool) (hoursAfterEdital : Nat) : Prop :=
  byListAgent = true ∧ hoursAfterEdital ≤ 24

/-- Source: LO 1/2006 [decreto] art. 23 n.º 4 (vigor 1900-01-01). The plenary decides within 48 h. -/
def coalitionPlenaryOnTime (hours : Nat) : Prop := hours ≤ 48

/-- Source: LO 1/2006 [decreto] art. 25 n.ºs 1-2 (vigor 1900-01-01). Lists are filed by the competent party organs up to 40 days before the election (day offset ≤ −40). -/
def filingOnTime (byPartyOrgan : Bool) (day : Int) : Prop := byPartyOrgan = true ∧ day ≤ -40

/-- With every step at its maximum, coalition litigation ends by hour `−35·24 + g` (end of the session day
plus 24 h + 48 h; `g` = time to post the edital), i.e. well before the filing litigation ends. -/
theorem coalition_litigation_end (p fd : Int) (g a k : Nat) (hf : filingOnTime true fd)
    (hp : coalitionOnTime p fd) (ha : coalitionAppealOnTime true a) (hk : coalitionPlenaryOnTime k) :
    (coalitionSessionDay p + 1) * 24 + g + a + k ≤ -(35 * 24 : Int) + g := by
  unfold filingOnTime coalitionOnTime coalitionAppealOnTime coalitionPlenaryOnTime coalitionSessionDay at *
  omega

/-! ### Arts. 29.º–31.º — verification, cure, rejection -/

/-- Source: LO 1/2006 [decreto] art. 29 n.ºs 1-2 (vigor 1900-01-01). After the filing deadline the lists are posted; the judge verifies regularity, authenticity and eligibility in the 2 days following the deadline. -/
def verificationOnTime (daysAfterDeadline : Nat) : Prop := daysAfterDeadline ≤ 2

/-- Source: LO 1/2006 [decreto] art. 30 (vigor 1900-01-01). Procedural irregularities: immediate notice to the list agent, who cures within 3 days. -/
def cureOnTime (irregular : Bool) (daysAfterNotice : Nat) : Prop :=
  irregular = true → daysAfterNotice ≤ 3

/-- State of a list at the art. 31.º stage. `subDays`/`complDays` = days after notice in which the agent
substituted the ineligible candidates / completed the list (`none` = not done). -/
structure ListCheck where
  ineligible : Nat
  missing : Nat
  subDays : Option Nat
  complDays : Option Nat

/-- An optional act done within 3 days. -/
def doneIn3 : Option Nat → Bool
  | some d => decide (d ≤ 3)
  | none => false

/-- Source: LO 1/2006 [decreto] art. 31 n.ºs 1-3 (vigor 1900-01-01). Ineligible candidates are rejected; the whole list is rejected if the ineligible are not substituted, or a short list not completed, within 3 days of the notice. -/
def wholeListRejected (l : ListCheck) : Bool :=
  (decide (0 < l.ineligible) && !doneIn3 l.subDays) || (decide (0 < l.missing) && !doneIn3 l.complDays)

/-- Source: LO 1/2006 [decreto] art. 31 n.º 4 (vigor 1900-01-01). After the n.ºs 2-3 periods the judge makes the corrections and posts the lists within 24 h. -/
def rectificationOnTime (hoursAfterPeriods : Nat) : Prop := hoursAfterPeriods ≤ 24

/-! ### Arts. 33.º, 35.º, 37.º, 38.º, 39.º — complaints, appeal, publication -/

/-- Who may complain or appeal (art. 33.º n.º 1; art. 36.º for appeals). -/
inductive Party | candidate | agent | politicalParty | other
  deriving DecidableEq, Repr

/-- Source: LO 1/2006 [decreto] art. 33 n.º 1 (vigor 1900-01-01). Complaint to the judge by candidates, agents or competing parties within 2 days of the art. 32.º posting. -/
def complaintOnTime (p : Party) (daysAfterPosting : Nat) : Prop :=
  p ≠ .other ∧ daysAfterPosting ≤ 2

/-- Kind of complaint or appeal: against admission or against non-admission of a candidacy. -/
inductive Against | admission | nonAdmission
  deriving DecidableEq, Repr

/-- Source: LO 1/2006 [decreto] art. 33 n.ºs 2-3 (vigor 1900-01-01). Who is notified to answer within 24 h: the agent of the challenged list (admission) or the agents of all other lists, even non-admitted (non-admission). -/
def complaintRespondents : Against → String
  | .admission => "mandatário da respectiva lista"
  | .nonAdmission => "mandatários das restantes listas, ainda que não admitidas"

/-- Source: LO 1/2006 [decreto] art. 33 n.ºs 2-4 (vigor 1900-01-01). Answer within 24 h of notice; decision within 48 h of the end of the answer period. -/
def complaintAnswerOnTime (hoursAfterNotice : Nat) : Prop := hoursAfterNotice ≤ 24

def complaintDecisionOnTime (hoursAfterAnswerPeriod : Nat) : Prop := hoursAfterAnswerPeriod ≤ 48

/-- Source: LO 1/2006 [decreto] art. 33 n.ºs 5-6 (vigor 1900-01-01). The full relation of admitted lists is posted once no complaint is pending, with a copy to the Representante da República. -/
def admittedRelationDue (pendingComplaints : Nat) : Bool := pendingComplaints == 0

/-- Source: LO 1/2006 [decreto] art. 35 n.ºs 1-3 (vigor 1900-01-01). Appeal to the TC against final decisions within 48 h of the art. 33.º n.º 5 posting; may be lodged by e-mail or fax (art. 37.º elements to follow). -/
def tcAppealOnTime (finalDecision : Bool) (hoursAfterPosting : Nat) : Prop :=
  finalDecision = true ∧ hoursAfterPosting ≤ 48

/-- Source: LO 1/2006 [decreto] art. 37 n.º 1 (vigor 1900-01-01). The appeal request, with grounds and all evidence, is filed at the court that decided. -/
def appealRequestOk (withGrounds withEvidence atDecidingCourt : Bool) : Bool :=
  withGrounds && withEvidence && atDecidingCourt

/-- Source: LO 1/2006 [decreto] art. 37 n.ºs 2-3 (vigor 1900-01-01). Respondents notified (24 h to answer): against admission, the list agent (for him, candidates or proposing parties); against non-admission, the art. 33.º challenger, if any. -/
def appealRespondentNotified (k : Against) (thereWasChallenger : Bool) : Bool :=
  match k with
  | .admission => true
  | .nonAdmission => thereWasChallenger

def appealAnswerOnTime (hoursAfterNotice : Nat) : Prop := hoursAfterNotice ≤ 24

/-- Source: LO 1/2006 [decreto] art. 38 n.ºs 1-2 (vigor 1900-01-01). The TC plenary decides definitively within 48 h of receiving the records, in a single judgment on all appeals, communicating it the same day. -/
def tcDecisionOnTime (hoursAfterReceipt : Nat) (judgments : Nat) : Prop :=
  hoursAfterReceipt ≤ 48 ∧ judgments = 1

/-- Source: LO 1/2006 [decreto] art. 39 n.ºs 1-2 (vigor 1900-01-01). Definitively admitted lists posted at once and sent to the CNE and Representante, who publish them within 24 h; republished at the polling assemblies on election day (day 0). -/
def listPublicationOnTime (hoursAfterReceipt : Nat) : Prop := hoursAfterReceipt ≤ 24

def listRepublicationDay : Int := 0

/-! ### Arts. 40.º and 42.º — substitution and withdrawal -/

/-- Grounds of art. 40.º n.º 1. -/
inductive SubGround | ineligibilityRuling | deathOrIncapacity | withdrawal
  deriving DecidableEq, Repr

/-- Source: LO 1/2006 [decreto] art. 40 n.º 1 (vigor 1900-01-01). Substitution of candidates only on grounds a)–c) and until 15 days before the election (day ≤ −15). -/
def substitutionAllowed (g : Option SubGround) (day : Int) : Prop := g.isSome ∧ day ≤ -15

/-- Source: LO 1/2006 [decreto] art. 40 n.º 2 (vigor 1900-01-01). Substitution is optional (subject to art. 15.º); substitutes go after the last substitute on the list. -/
def afterSubstitution (list substitutes : List String) : List String := list ++ substitutes

/-- Source: LO 1/2006 [decreto] art. 42 n.ºs 1-2 (vigor 1900-01-01). A list may withdraw until 48 h before the election day (hours from 00:00 of election day ≤ −48), communicated by the proposing party to the judge. -/
def listWithdrawalOk (byProposingParty : Bool) (hour : Int) : Prop :=
  byProposingParty = true ∧ hour ≤ -48

/-- Source: LO 1/2006 [decreto] art. 42 n.º 3 (vigor 1900-01-01). A candidate may withdraw by a signed declaration with notarised signature (no deadline); the list remains valid. -/
def candidateWithdrawalOk (signed notarised : Bool) : Bool := signed && notarised

def listValidAfterCandidateWithdrawal : Bool := true

/-- **Note.** The candidacy chain (`maChain`, arts. 25.º, 29.º–38.º) ends before the art. 40.º n.º 1 deadline
iff the unbounded acts take at most 192 h; otherwise ground a) can no longer be used. -/
theorem ineligibility_substitution_window (g : Nat) :
    Law.Eleicoes.PresidenteRegioes.maChain g ≤ -(15 * 24 : Int) ↔ g ≤ 192 := by
  unfold Law.Eleicoes.PresidenteRegioes.maChain; omega

/-- **Note.** A candidate's withdrawal after day −15 is lawful and the list stays valid, but no substitute
can be added. -/
theorem late_candidate_withdrawal (day : Int) (h : -15 < day) :
    candidateWithdrawalOk true true = true ∧ listValidAfterCandidateWithdrawal = true ∧
    ¬ substitutionAllowed (some .withdrawal) day := by
  refine ⟨rfl, rfl, ?_⟩
  unfold substitutionAllowed; omega

/-! ### Arts. 43.º, 44.º, 46.º — assemblies -/

/-- Source: LO 1/2006 [decreto] art. 43 n.ºs 1-2 (vigor 1900-01-01). One assembly per parish, split into sections when its electors are "sensivelmente superior a 1000" (judgment input). -/
def mustSplit (sensivelmenteAcima1000 : Bool) : Bool := sensivelmenteAcima1000

/-- Source: LO 1/2006 [decreto] art. 43 n.º 3 (vigor 1900-01-01). The mayor decides the splits by the 35th day before. -/
def splitDecisionOnTime (day : Int) : Prop := day ≤ -35

/-- Who appeals the split decision. -/
inductive SplitAppellant | juntaFreguesia | electors (n : Nat)

/-- Source: LO 1/2006 [decreto] art. 43 n.º 4 (vigor 1900-01-01). Appeal within 2 days by the parish council or at least 10 electors, to the Representante da República, who decides definitively within 2 days. -/
def splitAppealOnTime (a : SplitAppellant) (decision appeal : Int) : Prop :=
  (match a with
    | .juntaFreguesia => True
    | .electors n => 10 ≤ n) ∧ decision ≤ appeal ∧ appeal ≤ decision + 2

def splitAppealDecidedOnTime (appeal ruling : Int) : Prop := appeal ≤ ruling ∧ ruling ≤ appeal + 2

/-- Source: LO 1/2006 [decreto] art. 44 (vigor 1900-01-01). Assemblies meet on election day at 8 h. -/
def meetingHour : Nat := 8

/-- Source: LO 1/2006 [decreto] art. 46 n.ºs 1-2 (vigor 2025-01-28). Editais on day, hour and places of assemblies (and sections) by the 15th day before; with splits they list the civil id numbers voting in each section. -/
def assemblyEditalOnTime (day : Int) : Prop := day ≤ -15

theorem split_chain_before_editais (d a r : Int) (a0 : SplitAppellant) (hd : splitDecisionOnTime d)
    (ha : splitAppealOnTime a0 d a) (hr : splitAppealDecidedOnTime a r) :
    r ≤ -31 ∧ assemblyEditalOnTime r := by
  unfold splitDecisionOnTime splitAppealOnTime splitAppealDecidedOnTime assemblyEditalOnTime at *
  omega

/-! ### Art. 47.º — desks -/

/-- Source: LO 1/2006 [decreto] art. 47 n.ºs 1-2 (vigor 1900-01-01). One desk per assembly or section: president, substitute, three vogais (secretary + two escrutinadores). -/
def deskSize : Nat := 1 + 1 + 3

/-- Source: LO 1/2006 [decreto] art. 47 n.º 3 (vigor 1900-01-01). A member must read and write Portuguese and belong to the assembly, save appointments under art. 50.º n.º 3. -/
def canBeMember (readsWritesPT inAssembly appointedUnder50n3 : Bool) : Bool :=
  readsWritesPT && (inAssembly || appointedUnder50n3)

/-- Source: LO 1/2006 [decreto] art. 47 n.º 5 a) (vigor 1900-01-01). "Idade superior a 65 anos". -/
def over65 (ageYears : Nat) (pastBirthday : Bool) : Bool :=
  decide (65 < ageYears) || (ageYears == 65 && pastBirthday)

/-- Grounds of art. 47.º n.º 5. -/
structure Excuse where
  ageYears : Nat
  pastBirthday : Bool
  illnessCertifiedByHealthDelegate : Bool
  movedToOtherMunicipalityCertifiedByNewParish : Bool
  abroadProven : Bool
  urgentWorkCertifiedBySuperior : Bool

/-- Source: LO 1/2006 [decreto] art. 47 n.º 5 (vigor 1900-01-01). Any of grounds a)–e) justifies the impediment. -/
def justified (e : Excuse) : Bool :=
  over65 e.ageYears e.pastBirthday || e.illnessCertifiedByHealthDelegate ||
    e.movedToOtherMunicipalityCertifiedByNewParish || e.abroadProven || e.urgentWorkCertifiedBySuperior

/-- Source: LO 1/2006 [decreto] art. 47 n.º 4 (vigor 1900-01-01). Service is compulsory save force majeure or just cause (judgment input; n.º 5 grounds count). -/
def serviceCompulsory (forcaMaiorOuJustaCausa : Bool) (e : Excuse) : Bool :=
  !(forcaMaiorOuJustaCausa || justified e)

/-- Source: LO 1/2006 [decreto] art. 47 n.ºs 6-7 (vigor 1900-01-01). The excuse is invoked, whenever the elector can, until 3 days before (day ≤ −3), to the mayor, who replaces the member at once from the same assembly. -/
def excuseInvokedOnTime (couldInvoke : Bool) (day : Int) : Prop :=
  couldInvoke = true → day ≤ -3

/-! ### Art. 47.º-A — mobile early-voting desks -/

/-- Where mobile early-voting desks sit. -/
inductive MobileArea | madeira | continente | acores
  deriving DecidableEq, Repr

/-- Source: LO 1/2006 [decreto] art. 47-A n.º 1 (vigor 1900-01-01). Madeira: 11 (one per concelho); continent: 18 (one per district-capital town hall); Açores: 9 (one per island). -/
def mobileDesks : MobileArea → Nat
  | .madeira => 11
  | .continente => 18
  | .acores => 9

theorem mobileDesks_total : mobileDesks .madeira + mobileDesks .continente + mobileDesks .acores = 38 := rfl

/-- Source: LO 1/2006 [decreto] art. 47-A n.º 2 (vigor 1900-01-01). The mayor may dispense a desk with no elector registered by the end of the legal period. -/
def mayDispense (registered : Nat) : Bool := registered == 0

/-- Source: LO 1/2006 [decreto] art. 47-A n.º 3 (vigor 1900-01-01); art. 50 n.º 9 (vigor 2025-01-28). Split allowed (more than one desk) when registrations are "sensivelmente superior a 500", within 24 h of the SGMAI communication of art. 84.º-A n.º 5. -/
def maySplitMobile (sensivelmenteAcima500 : Bool) (hoursAfterCommunication : Nat) : Prop :=
  sensivelmenteAcima500 = true ∧ hoursAfterCommunication ≤ 24

/-- Source: LO 1/2006 [decreto] art. 84-A n.º 7 (vigor 1900-01-01). Mobile early voting takes place on the 7th day before the election. -/
def mobileVoteDay : Int := -7

/-! ### Arts. 49.º–50.º — designation of desk members -/

/-- Source: LO 1/2006 [decreto] art. 49 n.ºs 1-2 (vigor 2025-01-28). Delegates are indicated to the mayor by the 25th day before (mobile desks: on that day). -/
def delegatesOnTime (day : Int) : Prop := day ≤ -25

/-- Source: LO 1/2006 [decreto] art. 50 n.º 1 (vigor 2025-01-28). The delegates meet at the parish seat (mobile desks: town hall, n.º 8 a)) by the 24th day before to choose the desk members. -/
def agreementMeetingOnTime (day : Int) : Prop := day ≤ -24

/-- Source: LO 1/2006 [decreto] art. 50 n.º 2 (vigor 2025-01-28). Failing agreement, each delegate proposes 2 citizens per open seat on the 23rd or 22nd day before; lot within 24 h; without proposals the mayor appoints. -/
def proposalDayOk (day : Int) : Prop := day = -23 ∨ day = -22

def candidatesToPropose (openSeats : Nat) : Nat := 2 * openSeats

def lotOnTime (proposal lot : Int) : Prop := proposal ≤ lot ∧ lot ≤ proposal + 1

/-- Source: LO 1/2006 [decreto] art. 50 n.º 4 (vigor 2025-01-28). Names posted within 48 h; any elector may complain to the mayor within the 2 following days for breach of the legal requisites. -/
def designationEditalOnTime (designation edital : Int) : Prop := designation ≤ edital ∧ edital ≤ designation + 2

def designationComplaintOnTime (edital day : Int) (groundRequisites : Bool) : Prop :=
  groundRequisites = true ∧ edital < day ∧ day ≤ edital + 2

/-- Source: LO 1/2006 [decreto] art. 50 n.º 5 (vigor 2025-01-28). Decision within 24 h; if upheld, new designation by lot at the town hall. -/
def designationComplaintDecided (complaint decision : Int) : Prop :=
  complaint ≤ decision ∧ decision ≤ complaint + 1

/-- Source: LO 1/2006 [decreto] art. 50 n.º 6 (vigor 2025-01-28). Alvará of appointment by the 12th day before. -/
def alvaraOnTime (day : Int) : Prop := day ≤ -12

/-- Source: LO 1/2006 [decreto] art. 50 n.ºs 7-8 (vigor 2025-01-28). Designated members justifying impossibility until 3 days before the elections are replaced at once by the mayor under n.º 2 (also for mobile desks, n.º 8). -/
def memberExcuseOnTime (day : Int) : Prop := day ≤ -3

/-- Source: LO 1/2006 [decreto] art. 50 n.º 3, n.º 8 b) (vigor 2025-01-28). Where qualified citizens are insufficient the mayor appoints from the parish roll (mobile desks: any parish of the concelho). -/
def appointmentPool (mobile : Bool) : String :=
  if mobile then "freguesias do concelho" else "mesma freguesia"

/-- Delegates (day −25) exist before the agreement meeting (day −24) can be held at its latest date. -/
theorem delegates_before_meeting (d : Int) (h : delegatesOnTime d) : d < -24 := by
  unfold delegatesOnTime at h; omega

/-- With every step at its maximum (proposal on day −22, lot +1, edital +2, complaint +2, decision +1),
the chain ends on day −16, four days before the alvará deadline. -/
theorem designation_chain_fits (p l e c k : Int) (hp : proposalDayOk p) (hl : lotOnTime p l)
    (he : designationEditalOnTime l e) (hc : designationComplaintOnTime e c true)
    (hk : designationComplaintDecided c k) : k ≤ -16 ∧ alvaraOnTime k := by
  unfold proposalDayOk lotOnTime designationEditalOnTime designationComplaintOnTime
    designationComplaintDecided alvaraOnTime at *
  omega

/-- **Note.** Via art. 50.º n.º 8, a mobile-desk member may still justify impossibility on days −6 … −3,
after the mobile vote of day −7. -/
theorem mobile_excuse_after_vote : ∀ d : Int, -6 ≤ d → d ≤ -3 → memberExcuseOnTime d ∧ mobileVoteDay < d := by
  intro d h1 h2; unfold memberExcuseOnTime mobileVoteDay; omega

/-! ### Art. 51.º — constitution of the desk -/

/-- Source: LO 1/2006 [decreto] art. 51 n.º 1 (vigor 2025-01-28). Constituting the desk before the meeting hour or elsewhere voids all its acts and the election. -/
def constitutionNull (hour : Nat) (samePlace : Bool) : Bool :=
  decide (hour < meetingHour) || !samePlace

/-- Source: LO 1/2006 [decreto] art. 51 n.º 3 (vigor 2025-01-28). Members must be present one hour before the start of operations. -/
def memberArrivalHour : Nat := meetingHour - 1

/-- Source: LO 1/2006 [decreto] art. 51 n.º 4 (vigor 2025-01-28). If the desk cannot be constituted by one hour after opening, the parish-council president designates substitutes with the unanimous agreement of the delegates present, from reputable electors of that assembly. -/
def substitutesMayBeDesignated (hour : Nat) (constituted unanimousDelegates idoneos inAssembly : Bool) : Bool :=
  decide (meetingHour + 1 ≤ hour) && !constituted && unanimousDelegates && idoneos && inAssembly

theorem members_present_before_late_limit : memberArrivalHour + 2 = meetingHour + 1 := rfl

/-! ### Arts. 55.º–56.º — rolls and materials -/

/-- Source: LO 1/2006 [decreto] art. 55 n.ºs 1-3 (vigor 1900-01-01). Two authenticated copies of the rolls (only the section's pages when split), obtained at the latest 2 days before; delegates may consult them at any time (n.º 4). -/
def rollCopiesOnTime (copies : Nat) (day : Int) : Prop := copies = 2 ∧ day ≤ -2

/-- Source: LO 1/2006 [decreto] art. 56 n.ºs 1-2 (vigor 2025-01-28). Minutes book, forms, ballots and braille matrices delivered by the mayor until 3 days before. -/
def materialsOnTime (day : Int) : Prop := day ≤ -3

end Law.Acts.LO_1_2006.P025
