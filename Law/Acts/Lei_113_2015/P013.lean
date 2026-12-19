import Law.Common
import Law.Prazos.Counting

/-!
# Lei 113/2015 (Estatuto da Ordem dos Arquitetos), batch 013

## Articles formalized
* [decreto] art. 3 (transitional rules: survival of organs and mandates, extinction of the admission councils,
  interim competences, 120 / 180 working days, 180-day adaptation of regulations under pain of caducidade,
  mandate limits only for organs elected after the entry into force) and art. 7 (entry into force 30 days after
  publication).
* [anexo] 6 (60 days to identify the professional organisation), 8 (12-month stage, pay ≥ RMMG + 25 %, presumption
  of work, fee exemption / deferral), 12 (three-year mandates renewable once, no accumulation, substitutes),
  13 (eligibility, incompatibilities, 40 % / 20 % gender rule, lists by the 60th day before the election,
  rejection), 14 (voting rights, voting modes, convocation 90 days before), 16 (general assembly: 5 % request,
  five-member mesa, quorum and second call), 17 (destitution: 5 % participation, more than three quarters),
  18 (assembly of delegates: 21 seats, one per circle, quorum, casting vote), 19 (majorities of b), c), d),
  2 % initiative, 31 March report), 20 (conselho diretivo nacional: composition, three substitutes, monthly
  meeting, quorum, executive commission ≥ 3), 21 (15 February report), 25-A (supervisory council 6 / 6 / 3,
  absolute-majority co-optation, president among non-members), 25-B (homologation of the stage regulation,
  120-day A3ES opinion), 30 (regional disciplinary councils: size, odd number, one third non-members),
  35 (5 % proposals cannot be altered), 36 (binding referendum, dissolution), 38 and 39 (use of the reserve and
  participation funds, 15-day tacit opinion), 42 (31 October regional plans, cover of deficits), 58 f) (30 days),
  61 (suspension of the disciplinary process ≤ one year), 64 (prescription of the disciplinary procedure).

## Modelling choices and readings
* Dates use `Law.Date`; "dias" are counted with `Date.addDays` (start day excluded). "dias úteis" use
  `Law.Prazos.addC` over a working-day predicate on `Date.toDays` numbers, a parameter. Periods in the
  disciplinary regime (art. 61, 64) are whole months on one timeline.
* decreto art. 7: publication 2015-08-28 (DR n.º 168/2015, from the DB header); entry into force read as
  `publication.addDays 30` = 2015-09-27. decreto art. 3 n.ºs 4–5 do not say when the 120 / 180 working days
  start; they are read as running from the entry into force.
* art. 18 n.º 2: whether the seven presidents of the regional assemblies (art. 2 n.º 3 lists seven sections) are
  inside or on top of the 21 elected delegates is a flag (`presidentsExtra`); the quorum of n.º 9 and the
  majorities "dos seus membros" of art. 19 depend on it (`delegates_quorum_readings`). The method for sharing the
  non-guaranteed seats among circles ("proporcionalmente") is not given, so only its constraints are encoded.
* art. 30 n.º 2 "sempre em número ímpar": read on the whole council (president + vogais), flag `vogaisOdd` for the
  other reading; `discipline_odd_readings` shows that under the other reading the bounds "dois" and "seis" never
  bind, which supports the whole-council reading.
* art. 36 n.º 2 "dois terços dos membros efetivos" is read as ≥ 2/3 of all members on the electoral roll.
* art. 38/39 n.º 3 "requerido há mais de 15 dias" is strict (the opinion is presumed from day 16).
* art. 64: the base term is max(3 years, longer criminal term) (n.ºs 1–2); suspensions are added to the
  period running after the last interruption; the n.º 6 a) suspension is bounded by art. 61 n.º 3 (one year).
* Judgment facts (carência económica comprovada, manifest conflict of interests, "convenientemente resolvida",
  falta grave) are `Bool` inputs.

## Findings
None.

## Notes (not findings)
* `n5_electoral_window`: the electoral regulation may be adapted within 180 *working* days (decreto art. 3 n.º 5),
  never earlier than the 180 *calendar* days after which contrary provisions lapse (n.º 10); the specific rule of
  n.º 5 plausibly prevails for that regulation.
* art. 21 n.º 2 asks for the opinion of the conselho de *disciplina* nacional on the report and accounts, while
  art. 19 n.º 1 a) and art. 42 n.º 5 name the conselho *fiscal* nacional; read cumulatively there is no conflict
  (`reportOpinionsOk` requires all three).
* art. 12 n.º 3 ("Não é admitida a acumulação de cargos") read literally would forbid the ex officio seats the
  Statute itself creates (arts. 16 n.º 4, 18 n.º 2, 20 n.º 1 d), 25-A n.º 4); `literal_accumulation_clash`.
  Inerência is read as not being accumulation. Under the same reading art. 13 n.º 2 adds nothing to art. 12 n.º 3
  for elected offices.
* `gender_three_infeasible`: a three-person list (e.g. the smallest regional disciplinary council, art. 30 n.º 2)
  can never meet the 40 % rule of art. 13 n.º 6 unless the 20 % exception applies; the size is left to regulation
  and lists carry two substitutes (n.º 6), so this is not a finding.
* `supervision_matches_lapp`: the 6 / 6 / 3 composition of art. 25-A is exactly the 40 / 40 / 20 % odd composition
  of Lei 2/2013 art. 15-A n.º 3.
* `max_prescription_bound`: with both interruptions of art. 64 n.º 9 and the caps of art. 64 n.º 7 and art. 61
  n.º 3, the 3-year procedure prescribes at the latest 12 years after the infraction.

## Left out
The pure competence lists of arts. 17 n.º 1, 19 n.º 1, 21 n.º 1 and 25-B (except the items above), art. 6 n.º 1,
art. 8 n.ºs 1, 9, 13, 18 (references and composition of the jury), art. 42 n.ºs 1–3, 5, art. 58 a)–e), g),
art. 61 n.ºs 1–2, 4, 6–7 (independence of liabilities, communications) and the voting-mode details of art. 14.
-/

namespace Law.Acts.Lei_113_2015.P013

open Law

/-! ## Decreto art. 7 and art. 3 — entry into force and transitional rules -/

/-- Source: Lei 113/2015 [decreto] art. 7 (vigor 1900-01-01). Publication date (DR n.º 168/2015, 2015-08-28). -/
def publication : Date := ⟨2015, 8, 28⟩

/-- Source: Lei 113/2015 [decreto] art. 7 (vigor 1900-01-01). Entry into force 30 days after publication. -/
def entryIntoForce : Date := publication.addDays 30

theorem entry_into_force_date : entryIntoForce = ⟨2015, 9, 27⟩ := by
  unfold entryIntoForce publication; decide

inductive TransOrgan
  | admissionCouncil   -- conselhos regionais de admissão / conselho nacional de admissão
  | other
  deriving DecidableEq, Repr

/-- Source: Lei 113/2015 [decreto] art. 3 n.ºs 1–2 (vigor 1900-01-01). An organ in office at the entry into force
keeps its composition until the end of its mandate (with its original length), except the admission councils,
which are extinguished. `mandateEnd` is the end of the current mandate. -/
def stillInOffice (o : TransOrgan) (mandateEnd today : Date) : Bool :=
  o != .admissionCouncil && decide (today ≤ mandateEnd)

inductive InterimHolder
  | conselhoNacionalDelegados
  | assembleiaGeral
  | assembleiaDelegados
  deriving DecidableEq, Repr

/-- Source: Lei 113/2015 [decreto] art. 3 n.ºs 6–7 (vigor 1900-01-01). Until the assembly of delegates is
installed, its competences are exercised by the current conselho nacional de delegados, except those that the
DL 176/98 Statute gave to the general assembly, which stay with it. -/
def delegatesCompetenceHolder (installed wasAGCompetenceUnderDL176 : Bool) : InterimHolder :=
  if installed then .assembleiaDelegados
  else if wasAGCompetenceUnderDL176 then .assembleiaGeral
  else .conselhoNacionalDelegados

/-- Source: Lei 113/2015 [decreto] art. 3 n.º 4 (vigor 1900-01-01). The Revisor Oficial de Contas is to be appointed
within 120 working days (read from the entry into force); `util` marks working days on `Date.toDays` numbers. -/
def rocDeadline (util : Nat → Bool) : Nat := Prazos.addC util entryIntoForce.toDays 120

/-- Source: Lei 113/2015 [decreto] art. 3 n.º 5 (vigor 1900-01-01). The electoral regulation is to be adapted within
at most 180 working days (read from the entry into force). -/
def electoralRegDeadline (util : Nat → Bool) : Nat := Prazos.addC util entryIntoForce.toDays 180

/-- Source: Lei 113/2015 [decreto] art. 3 n.º 10 (vigor 1900-01-01). Regulations contrary to Lei 2/2013 or to the
Statute must be amended within 180 days from the entry into force. -/
def regAdaptationDeadline : Date := entryIntoForce.addDays 180

theorem reg_adaptation_deadline_date : regAdaptationDeadline = ⟨2016, 3, 25⟩ := by
  rw [regAdaptationDeadline, entry_into_force_date]; decide

/-- Source: Lei 113/2015 [decreto] art. 3 n.ºs 9–10 (vigor 1900-01-01). A provision of an existing regulation of the
Order applies on `today` unless replaced, and, if contrary to Lei 2/2013 or the Statute, only while not lapsed:
it lapses if not amended by the 180-day deadline. -/
def oldRegProvisionApplies (replaced contrary : Bool) (amendedOn : Option Date) (today : Date) : Bool :=
  !replaced && (!contrary || match amendedOn with
    | some d => decide (d ≤ regAdaptationDeadline) && decide (today < d)
    | none => decide (today ≤ regAdaptationDeadline))

/-- The working-day period of n.º 5 never ends before the calendar-day period of n.º 10. -/
theorem n5_electoral_window (util : Nat → Bool) :
    regAdaptationDeadline.toDays ≤ electoralRegDeadline util := by
  have h := Prazos.addC_ge util entryIntoForce.toDays 180
  have e : regAdaptationDeadline.toDays = entryIntoForce.toDays + 180 := by
    rw [regAdaptationDeadline, entry_into_force_date]; decide
  unfold electoralRegDeadline; omega

/-- Source: Lei 113/2015 [decreto] art. 3 n.º 11 (vigor 1900-01-01). Only mandates of organs elected after the entry
into force count for the limitation of mandates (art. 12 n.º 1 of the Statute). -/
def countedMandates (elections : List Date) : Nat :=
  (elections.filter fun e => decide (entryIntoForce < e)).length

/-! ## Statute art. 6 — establishment -/

/-- Source: Lei 113/2015 [anexo] art. 6 n.ºs 2–3 (vigor 2024-04-01). The professional organisation must be
identified in the recognition request; if the fact occurs after the request, within at most 60 days of it. -/
def organisationIdentifiedInTime (request fact : Date) (identified : Option Date) : Bool :=
  match identified with
  | none => false
  | some d => if fact ≤ request then decide (d ≤ request) else decide (d ≤ fact.addDays 60)

/-! ## Statute art. 8 — professional stage -/

/-- Source: Lei 113/2015 [anexo] art. 8 n.º 12 (vigor 2024-04-01). Duration of the stage: 12 months. -/
def stageMonths : Nat := 12

/-- Source: Lei 113/2015 [anexo] art. 8 n.ºs 14–15 (vigor 2024-04-01). The stage is presumed to involve work
(rebuttable); if it does, the monthly pay must be at least RMMG + 25 % (`rmmg` a parameter, cents). -/
def stagePayOk (rmmg pay : Cents) (presumptionRebutted : Bool) : Bool :=
  presumptionRebutted || decide (4 * pay ≥ 5 * rmmg)

theorem stage_pay_floor (rmmg pay : Cents) (h : stagePayOk rmmg pay false = true) : 4 * pay ≥ 5 * rmmg := by
  simpa [stagePayOk] using h

inductive FeeTreatment | pay | exempt | deferred
  deriving DecidableEq, Repr

/-- Source: Lei 113/2015 [anexo] art. 8 n.ºs 16–17 (vigor 2024-04-01). Access fees: exempt on proven economic
hardship upon request to the supervisory council; deferred upon a duly reasoned request granted by it. -/
def accessFees (requested provenHardship deferralGranted : Bool) : FeeTreatment :=
  if requested && provenHardship then .exempt
  else if requested && deferralGranted then .deferred
  else .pay

/-! ## Statute arts. 12–14 — mandates, eligibility, elections -/

/-- Source: Lei 113/2015 [anexo] art. 12 n.ºs 1 and 12 (vigor 2024-04-01). Mandates last three years and may be
renewed only once; a substitute's partial mandate counts. `consecutive` = mandates already served in a row in the
same organ (counted per decreto art. 3 n.º 11). -/
def mandateYears : Nat := 3
def mayBeElectedAgain (consecutive : Nat) : Bool := consecutive < 2

/-- Source: Lei 113/2015 [anexo] art. 12 n.º 3 (vigor 2024-04-01). No accumulation of offices; `inerenciaCounts`
selects the literal reading in which ex officio seats count as offices. -/
def accumulationOk (elected exOfficio : Nat) (inerenciaCounts : Bool) : Bool :=
  if inerenciaCounts then elected + exOfficio ≤ 1 else elected ≤ 1

/-- A regional assembly president holds that office plus a seat in the assembly of delegates (art. 18 n.º 2);
under the literal reading this is already forbidden. -/
theorem literal_accumulation_clash :
    accumulationOk 1 1 true = false ∧ accumulationOk 1 1 false = true := by decide

/-- Source: Lei 113/2015 [anexo] art. 13 n.ºs 1–4 (vigor 2024-04-01). Eligibility of a member for an office:
effective member with registration in force and full rights; not holding a public-service management post, a
higher-education management post in the qualifying courses, or a function in manifest conflict of interests;
for executive organs also no direction post in another architects' association nor public political office. -/
structure Candidate where
  effective : Bool
  registrationInForce : Bool
  fullRights : Bool
  publicManagement : Bool
  higherEdManagement : Bool
  manifestConflict : Bool
  otherArchitectsAssocDirection : Bool
  politicalOffice : Bool

def eligible (c : Candidate) (executiveOrgan : Bool) : Bool :=
  c.effective && c.registrationInForce && c.fullRights &&
  !c.publicManagement && !c.higherEdManagement && !c.manifestConflict &&
  (!executiveOrgan || (!c.otherArchitectsAssocDirection && !c.politicalOffice))

/-- Source: Lei 113/2015 [anexo] art. 13 n.º 6 (vigor 2024-04-01). A list of `n` candidates with `a` of one sex
meets the gender rule if each sex is at least 40 %, unless the less represented sex is below 20 % of the
electorate (`lessRep` of `electorate`). -/
def genderOk (n a lessRep electorate : Nat) : Bool :=
  decide (5 * lessRep < electorate) || (decide (a ≤ n) && decide (5 * a ≥ 2 * n) && decide (5 * (n - a) ≥ 2 * n))

theorem gender_three_infeasible (a lr u : Nat) (h : ¬ 5 * lr < u) : genderOk 3 a lr u = false := by
  unfold genderOk; simp only [Bool.or_eq_false_iff, Bool.and_eq_false_iff, decide_eq_false_iff_not]
  constructor
  · exact h
  · omega

theorem gender_five_feasible (lr u : Nat) : genderOk 5 2 lr u = true := by
  simp [genderOk]

/-- Source: Lei 113/2015 [anexo] art. 13 n.ºs 7–8 (vigor 2024-04-01). A list is admitted if lodged by the 60th day
before the election and it contains the declaration of acceptance and, where applicable, the candidates for
president and vice-president. -/
def listAdmitted (lodged election : Date) (acceptance presidentsNamed : Bool) : Bool :=
  decide (lodged.addDays 60 ≤ election) && acceptance && presidentsNamed

/-- Source: Lei 113/2015 [anexo] art. 14 n.º 5 (vigor 1900-01-01). National and regional elections are held on the
same date and convened at least 90 days before it. -/
def convocationOk (convened election : Date) : Bool := decide (convened.addDays 90 ≤ election)

/-- Source: Lei 113/2015 [anexo] art. 14 n.º 2 (vigor 1900-01-01). Only effective individual members with registration
in force and full rights vote. -/
def mayVote (effectiveIndividual registrationInForce fullRights : Bool) : Bool :=
  effectiveIndividual && registrationInForce && fullRights

/-- Source: Lei 113/2015 [anexo] art. 14 n.ºs 3–4 (vigor 1900-01-01). Electronic voting only where the electoral
regulation provides for it; a postal vote must carry the voter's declaration with authenticated signature or a
copy of the identity document. -/
inductive VoteMode | inPerson | electronic | postal
  deriving DecidableEq, Repr

def voteModeOk (m : VoteMode) (regAllowsElectronic authenticatedDecl idCopy : Bool) : Bool :=
  match m with
  | .inPerson => true
  | .electronic => regAllowsElectronic
  | .postal => authenticatedDecl || idCopy

/-! ## Statute arts. 16–17 — general assembly -/

/-- Source: Lei 113/2015 [anexo] art. 16 n.º 3 (vigor 1900-01-01). Members' request for an extraordinary general
assembly: at least 5 % of the effective members in full rights (`m`), `r` requesters. -/
def memberRequestOk (m r : Nat) : Bool := decide (100 * r ≥ 5 * m)

/-- Source: Lei 113/2015 [anexo] art. 16 n.º 4 (vigor 1900-01-01). The mesa has five members: a president and two
secretaries, plus two vice-presidents chosen among the regional assembly presidents. -/
def mesaSize : Nat := 1 + 2 + 2

/-- Source: Lei 113/2015 [anexo] art. 16 n.ºs 6–7 (vigor 1900-01-01). Quorum: at the scheduled time at least half
the members; one hour later any number. For a meeting requested by members (n.º 7), the second call does not apply
and the assembly meets only with half the requesters (`r`). -/
def agMayStart (m present r : Nat) (requestedByMembers secondCall : Bool) : Bool :=
  if requestedByMembers then decide (2 * present ≥ r)
  else decide (2 * present ≥ m) || secondCall

/-- Source: Lei 113/2015 [anexo] art. 17 n.º 2 (vigor 2024-04-01). Destitution of members of national organs:
participation of at least 5 % of the effective members and more than three quarters of those present in favour. -/
def destitutionPasses (m present yes : Nat) : Bool :=
  decide (100 * present ≥ 5 * m) && decide (4 * yes > 3 * present)

/-- A members' meeting can open with 2,5 % of the members (n.º 7), but cannot then destitute (needs 5 %). -/
theorem requested_meeting_cannot_destitute :
    agMayStart 1000 25 50 true false = true ∧ ∀ y, destitutionPasses 1000 25 y = false := by
  refine ⟨by decide, fun y => ?_⟩
  simp [destitutionPasses]

/-! ## Collegial quorum shared by arts. 18 n.º 9 and 20 n.º 8 -/

/-- Source: Lei 113/2015 [anexo] art. 18 n.º 9 (vigor 1900-01-01) and art. 20 n.º 8 (vigor 2024-04-01). The organ
may deliberate only with a majority of its members present, including the president or the vice-president;
decisions by plurality, the president (or vice-president in his absence) having a casting vote on a tie. -/
def collegialQuorum (members present : Nat) (presOrVP : Bool) : Bool := decide (2 * present > members) && presOrVP

def collegialPasses (members present yes no : Nat) (presOrVP chairVotesYes : Bool) : Bool :=
  collegialQuorum members present presOrVP && (decide (yes > no) || (decide (yes = no) && chairVotesYes))

/-! ## Statute arts. 18–19 — assembly of delegates -/

/-- Source: Lei 113/2015 [anexo] art. 2 n.º 3 (vigor 1900-01-01). Seven regional sections (the territorial circles
referred to by art. 18 n.º 1). -/
def circles : Nat := 7

/-- Source: Lei 113/2015 [anexo] art. 18 n.ºs 1 and 3 (vigor 1900-01-01). 21 elected delegates; every circle elects
at least one, the rest shared proportionally to the electors (method not given). -/
def electedDelegates : Nat := 21

def apportionmentOk (seats : List Nat) : Bool :=
  seats.length == circles && seats.all (· ≥ 1) && seats.foldl (· + ·) 0 == electedDelegates

/-- Source: Lei 113/2015 [anexo] art. 18 n.º 2 (vigor 1900-01-01). The regional assembly presidents are members of
the assembly; `presidentsExtra` = they sit on top of the 21 elected delegates. -/
def delegatesSize (presidentsExtra : Bool) : Nat :=
  if presidentsExtra then electedDelegates + circles else electedDelegates

theorem delegates_quorum_readings :
    collegialQuorum (delegatesSize false) 11 true = true ∧
    collegialQuorum (delegatesSize true) 11 true = false ∧
    collegialQuorum (delegatesSize true) 15 true = true := by decide

/-- Source: Lei 113/2015 [anexo] art. 19 n.º 1 b), c), d) (vigor 2024-04-01). Fees and their sharing, and
regulations: majority of the members; amendments to the Statute: at least two thirds of the members. -/
inductive DelegatesMatter | fees | statuteAmendment | regulations
  deriving DecidableEq, Repr

def delegatesApproves (size yes : Nat) : DelegatesMatter → Bool
  | .fees | .regulations => decide (2 * yes > size)
  | .statuteAmendment => decide (3 * yes ≥ 2 * size)

/-- Source: Lei 113/2015 [anexo] art. 19 n.º 1 f) (vigor 2024-04-01). Motions and recommendations may be initiated by
2 % of the effective members in full rights. -/
def motionInitiativeOk (m s : Nat) : Bool := decide (100 * s ≥ 2 * m)

/-- Source: Lei 113/2015 [anexo] art. 19 n.º 3 (vigor 2024-04-01). The annual report goes to the Assembleia da
República and the Government by 31 March. -/
def reportToARDeadline (y : Nat) : Date := ⟨y, 3, 31⟩

/-! ## Statute arts. 20–21 — conselho diretivo nacional -/

/-- Source: Lei 113/2015 [anexo] art. 20 n.ºs 1 and 6 (vigor 2024-04-01). President, vice-president and seven vogais
elected, plus the regional presidents ex officio (one per section); lists carry three substitutes. -/
def cdnElected : Nat := 1 + 1 + 7
def cdnSize : Nat := cdnElected + circles
def cdnListSize : Nat := cdnElected + 3

/-- Source: Lei 113/2015 [anexo] art. 20 n.ºs 7 and 9 (vigor 2024-04-01). The council meets at least once a month; the
executive commission has at least three of its elected members. -/
def cdnMeetingsOk (monthsWithMeeting months : Nat) : Bool := monthsWithMeeting == months
def execCommissionOk (size : Nat) : Bool := decide (3 ≤ size) && decide (size ≤ cdnElected)

theorem cdn_quorum : collegialQuorum cdnSize 8 true = false ∧ collegialQuorum cdnSize 9 true = true ∧
    collegialQuorum cdnSize 16 false = false := by decide

/-- Source: Lei 113/2015 [anexo] art. 21 n.º 2 (vigor 2024-04-01). The report and accounts of the previous year go to
the assembly of delegates by 15 February. -/
def reportToDelegatesDeadline (y : Nat) : Date := ⟨y, 2, 15⟩

/-- Source: Lei 113/2015 [anexo] art. 21 n.º 2 (vigor 2024-04-01) with art. 19 n.º 1 a) (vigor 2024-04-01). Opinions
accompanying the report and accounts, read cumulatively: conselho de disciplina nacional, conselho de supervisão
(21 n.º 2) and conselho fiscal nacional (19 n.º 1 a)). -/
def reportOpinionsOk (fiscal discipline supervision : Bool) : Bool := fiscal && discipline && supervision

/-- The assembly of delegates always has at least 44 days between the two deadlines. -/
theorem report_window (y : Nat) (hy : 1 ≤ y) :
    (reportToDelegatesDeadline y).toDays + 44 ≤ (reportToARDeadline y).toDays := by
  simp only [reportToDelegatesDeadline, reportToARDeadline, Date.toDays]
  simp only [show ¬ (3 ≤ 2) from by decide, if_true, if_false, show (2 ≤ 2) from by decide]
  omega

/-! ## Statute arts. 25-A, 25-B — supervisory council -/

/-- Source: Lei 113/2015 [anexo] art. 25-A n.ºs 2 and 4 (vigor 2024-04-01). Fifteen voting members: six architects,
six academics not members, three co-opted personalities not members; the provedor sits without vote. -/
def supArchitects : Nat := 6
def supAcademics : Nat := 6
def supCoopted : Nat := 3
def supVoting : Nat := supArchitects + supAcademics + supCoopted

/-- Source: Lei 113/2015 [anexo] art. 25-A n.º 2 c) (vigor 2024-04-01). Co-optation by absolute majority of the twelve
members of a) and b). -/
def cooptationPasses (yes : Nat) : Bool := decide (2 * yes > supArchitects + supAcademics)

/-- Source: Lei 113/2015 [anexo] art. 25-A n.º 5 (vigor 2024-04-01). The president is elected among the members not
registered in the Order. -/
def presidentEligible (registeredInOrder : Bool) : Bool := !registeredInOrder

/-- Source: Lei 2/2013 [corpo] art. 15-A n.º 3 (vigor 2023-04-27). Odd number of members, with 40 % profession,
40 % academics and 20 % co-opted. -/
def lappSupervisionOk (n a b c : Nat) : Bool :=
  n % 2 == 1 && a + b + c == n && 5 * a == 2 * n && 5 * b == 2 * n && 5 * c == n

theorem supervision_matches_lapp : lappSupervisionOk supVoting supArchitects supAcademics supCoopted = true := by
  decide

/-- Source: Lei 113/2015 [anexo] art. 25-B a) (vigor 2024-04-01). The stage regulation (including any access fee)
approved by the supervisory council takes effect only after homologation by the competent minister. -/
def stageRegulationEffective (approvedBySupervision homologated : Bool) : Bool := approvedBySupervision && homologated

/-- Source: Lei 113/2015 [anexo] art. 25-B b) (vigor 2024-04-01). The binding opinion of the A3ES is due within 120 days
of the request. -/
def a3esOpinionDue (request : Date) : Date := request.addDays 120

/-! ## Statute art. 30 — regional disciplinary councils -/

/-- Source: Lei 113/2015 [anexo] art. 30 n.ºs 2–3 (vigor 2024-04-01). A president and two to six vogais, always an odd
number (`vogaisOdd`: of vogais; default: of the whole council), with at least one third non-members. -/
def disciplineCouncilOk (vogais nonMembers : Nat) (vogaisOdd : Bool) : Bool :=
  decide (2 ≤ vogais) && decide (vogais ≤ 6) &&
  (if vogaisOdd then vogais % 2 == 1 else (vogais + 1) % 2 == 1) &&
  decide (3 * nonMembers ≥ vogais + 1)

theorem discipline_odd_readings :
    (∀ v, v < 10 → (disciplineCouncilOk v 3 false = true ↔ v = 2 ∨ v = 4 ∨ v = 6)) ∧
    (∀ v, v < 10 → (disciplineCouncilOk v 3 true = true ↔ v = 3 ∨ v = 5)) := by decide

/-! ## Statute arts. 35–36 — referendums -/

/-- Source: Lei 113/2015 [anexo] art. 35 n.º 4 (vigor 1900-01-01). A referendum proposal subscribed by at least 5 % of
the effective members in full rights cannot be altered. -/
def referendumProposalAlterable (m subscribers : Nat) : Bool := !decide (100 * subscribers ≥ 5 * m)

/-- Source: Lei 113/2015 [anexo] art. 36 n.º 1 (vigor 2024-04-01). Binding if more than half the members vote, or if
the proposal obtains more than 66 % of the votes with participation above 40 %. -/
def referendumBinding (m v y : Nat) : Bool :=
  decide (2 * v > m) || (decide (100 * y > 66 * v) && decide (100 * v > 40 * m))

/-- Source: Lei 113/2015 [anexo] art. 36 n.º 2 (vigor 2024-04-01). Dissolution needs the express vote of two thirds
of the effective members in full rights. -/
def dissolutionApproved (m y : Nat) : Bool := decide (3 * y ≥ 2 * m)

theorem dissolution_implies_binding (m v y : Nat) (hm : 0 < m) (hy : y ≤ v)
    (h : dissolutionApproved m y = true) : referendumBinding m v y = true := by
  simp only [dissolutionApproved, decide_eq_true_eq] at h
  simp only [referendumBinding, Bool.or_eq_true, decide_eq_true_eq]
  left; omega

/-! ## Statute arts. 38, 39, 42 — finances -/

/-- Source: Lei 113/2015 [anexo] art. 38 n.º 3 (vigor 1900-01-01) and art. 39 n.º 3 (vigor 1900-01-01). The fiscal
council's opinion is favourable if given so, or presumed favourable when requested more than 15 days ago without
answer. `answer` = `some b` when it answered with `b`. -/
def fiscalFavourable (requested today : Date) (answer : Option Bool) : Bool :=
  match answer with
  | some b => b
  | none => decide (requested.addDays 15 < today)

/-- Source: Lei 113/2015 [anexo] art. 38 n.º 2 (vigor 1900-01-01). Use of the reserve fund needs the favourable opinion
of the fiscal council and of the assembly of delegates (no presumption for the latter). -/
def reserveFundUsable (requested today : Date) (fiscalAnswer : Option Bool) (delegatesFavourable : Bool) : Bool :=
  fiscalFavourable requested today fiscalAnswer && delegatesFavourable

/-- Source: Lei 113/2015 [anexo] art. 39 n.º 2 (vigor 1900-01-01). Use of the participation fund needs only the
favourable opinion of the fiscal council. -/
def participationFundUsable (requested today : Date) (fiscalAnswer : Option Bool) : Bool :=
  fiscalFavourable requested today fiscalAnswer

theorem tacit_opinion_day16 :
    participationFundUsable ⟨2025, 1, 1⟩ ⟨2025, 1, 16⟩ none = false ∧
    participationFundUsable ⟨2025, 1, 1⟩ ⟨2025, 1, 17⟩ none = true ∧
    reserveFundUsable ⟨2025, 1, 1⟩ ⟨2025, 12, 31⟩ none false = false := by decide

/-- Source: Lei 113/2015 [anexo] art. 42 n.º 4 (vigor 1900-01-01). Regional directive councils send their plan and
budget forecast for the next year by 31 October. -/
def regionalPlanDeadline (y : Nat) : Date := ⟨y, 10, 31⟩

/-- Source: Lei 113/2015 [anexo] art. 42 n.º 6 (vigor 1900-01-01). A deficit plan must be covered by previous years'
balances or by the reserve or participation funds. -/
def deficitCovered (deficit priorBalance reserve participation : Cents) : Bool :=
  decide (deficit ≤ priorBalance + reserve + participation)

/-! ## Statute art. 58 f) -/

/-- Source: Lei 113/2015 [anexo] art. 58 f) (vigor 2024-04-01). A change of professional domicile must be notified
within 30 days. -/
def domicileNoticeInTime (change notice : Date) : Bool := decide (notice ≤ change.addDays 30)

/-! ## Statute arts. 61, 64 — disciplinary procedure (months on one timeline) -/

/-- Source: Lei 113/2015 [anexo] art. 61 n.ºs 3 and 5 (vigor 1900-01-01). With a criminal process on the same facts,
the disciplinary process may be suspended for at most one year when a question cannot be conveniently decided in
it; once that period ends unresolved, the question is decided in the disciplinary process. -/
def maxPenalSuspension : Nat := 12

def suspensionOrderOk (cannotResolveConveniently : Bool) (months : Nat) : Bool :=
  cannotResolveConveniently && decide (months ≤ maxPenalSuspension)

def decidedInDisciplinary (suspendedAt now : Nat) (resolvedInPenal : Bool) : Bool :=
  !resolvedInPenal && decide (suspendedAt + maxPenalSuspension ≤ now)

inductive InfractionKind | instantanea | continuada | permanente
  deriving DecidableEq, Repr

/-- Source: Lei 113/2015 [anexo] art. 64 n.ºs 3–4 (vigor 1900-01-01). The term runs from the practice (instantaneous),
the last act (continued) or the end of the consummation (permanent). -/
def runsFrom (k : InfractionKind) (practice lastAct cessation : Nat) : Nat :=
  match k with
  | .instantanea => practice
  | .continuada => lastAct
  | .permanente => cessation

/-- Source: Lei 113/2015 [anexo] art. 64 n.ºs 1–2 (vigor 1900-01-01). Three years, or the longer criminal term if the
infraction is also a crime. -/
def baseMonths (criminalTerm : Option Nat) : Nat := max 36 (criminalTerm.getD 0)

/-- Source: Lei 113/2015 [anexo] art. 64 n.ºs 6–8 (vigor 1900-01-01). Suspension: while the process awaits the
criminal accusation (a), and while the final decision cannot be notified for a reason imputable to the accused (b),
the latter capped at two years. -/
def suspensionMonths (penalWait unnotifiable : Nat) : Nat := penalWait + min unnotifiable 24

/-- Source: Lei 113/2015 [anexo] art. 64 n.ºs 1, 9–10 (vigor 1900-01-01). The term is interrupted by notification of
the instauration and of the accusation, and runs anew after each; the procedure prescribes at the returned month. -/
def prescriptionMonth (start : Nat) (criminalTerm : Option Nat) (interruptions : List Nat)
    (penalWait unnotifiable : Nat) : Nat :=
  interruptions.foldl max start + baseMonths criminalTerm + suspensionMonths penalWait unnotifiable

/-- Source: Lei 113/2015 [anexo] art. 64 n.º 5 (vigor 1900-01-01). It also prescribes if no disciplinary process is
started within one year of the knowledge or participation. -/
def prescribedForInaction (knowledge now : Nat) (instaurated : Option Nat) : Bool :=
  match instaurated with
  | some i => decide (knowledge + 12 < i)
  | none => decide (knowledge + 12 < now)

/-- With both interruptions (each before the running term expires), the one-year cap of art. 61 n.º 3 and the
two-year cap of art. 64 n.º 7, the three-year procedure prescribes at the latest 144 months (12 years) after the
infraction. -/
theorem max_prescription_bound (s i1 i2 pw un : Nat) (h1 : s ≤ i1) (h1' : i1 < s + 36) (h2 : i1 ≤ i2)
    (h2' : i2 < i1 + 36) (hpw : pw ≤ maxPenalSuspension) :
    prescriptionMonth s none [i1, i2] pw un ≤ s + 144 := by
  simp only [prescriptionMonth, baseMonths, suspensionMonths, maxPenalSuspension, List.foldl,
    Option.getD] at *
  have : min un 24 ≤ 24 := Nat.min_le_right _ _
  simp only [Nat.max_def]; split <;> split <;> omega

/-- The two-year cap: unnotifiable time beyond 24 months no longer extends the term. -/
theorem unnotifiable_cap (s : Nat) (c : Option Nat) (is : List Nat) (pw u : Nat) (hu : 24 ≤ u) :
    prescriptionMonth s c is pw u = prescriptionMonth s c is pw 24 := by
  simp [prescriptionMonth, suspensionMonths, Nat.min_eq_right hu]

end Law.Acts.Lei_113_2015.P013
