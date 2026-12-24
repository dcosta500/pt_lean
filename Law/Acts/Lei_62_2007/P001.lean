import Law.Common
import Law.Prazos.Counting

/-!
# RJIES (Lei 62/2007): denominations, organic units, private HEIs, installation regime, general council,
# public finance, preventive measures, coimas and transitional rules (batch 001)

## Articles formalized
* 10: lawful denomination, reserved terms, registration before use, tacit approval of a change
  after 60 working days, grounds of refusal/cancellation.
* 13: designation of schools, change of nature by two thirds of the members in office (n.ºs 6–8), integration
  of schools into other kinds of university (n.ºs 9–10), units outside the seat (n.º 11).
* 31-C: automatic conversion of institutos universitários into universities.
* 32, 33, 34, 36: private institutions (founders, recognition, ten-yearly verification, the six-month decision
  period without tacit approval, consequences of operating unrecognised).
* 38: installation regime (five school years, six months' notice, how it ends, exemptions).
* 62: cycles of studies operating without registration.
* 75: disciplinary power (governing regimes, students' sanctions, who may punish).
* 82: council's competences, opinion of the external members, majorities, publicity.
* 109-A, 110, 111, 113, 115, 118, 125: valuation of property, regulations, financial autonomy and
  compensation, budget penalties and retentions, revenue, external audits, personnel reports.
* 154, 164, 166: preventive measures, coima frames, accessory sanctions.
* 174, 175, 178: transitional provisions.

## Modelling choices and readings
* The act has no general rule on how to count. The periods for the Government to decide follow
  the CPA, art. 87, and an end on a day when the service is closed moves to the next working day.
  The 60 days of art. 10 n.º 7 are working days. The six months of art. 34 n.º 1 run without a
  break and only their end moves. Other reading: art. 87 d) sets the suspension of c) aside only
  for periods of «mais de seis meses», so six months would leave out Saturdays, Sundays and
  holidays. The other periods for an act (arts. 32 n.º 2 b) and 174
  n.º 1) follow the Código Civil, arts. 279 and 296: running days or months, and an end on a Sunday
  or holiday moves. The last day is still in time.
* Art. 32 n.º 2 b): the notice to the ministry does not belong to a procedure already open, hence
  the Código Civil. The other reading counts its 30 days as a period of a procedure, in working
  days.
* Art. 110 n.º 3: the month of discussion is a duration, so its end does not move, and the
  regulation is approved after its last day. If it is read as a period for the interested parties
  to comment, an end on a Sunday or holiday also moves.
* Periods in months or years use `Law.Prazos.addMonths` (CC art. 279 c)). Limits, durations and
  recurrences (arts. 33 n.º 5, 36 n.º 1 c), 62, 109-A n.º 3, 174 n.º 5) end on the corresponding
  day.
* Judgment facts ("motivo", "idoneidade", "perturbações graves", "justificada") are `Bool` inputs.
* Art. 118 n.º 2: the mandate length is a parameter `L` in months; the schedule is exact ("de dois em dois
  anos", "preceder em três meses"). "Reportar-se à primeira metade do mandato" is read as an audit
  made in the first half. It can also be read as an audit about the first half, made after it; then
  no schedule fits a four-year mandate (`audit_schedule_other_reading`).
* Art. 36 n.º 1 c): "nos três anos seguintes" is counted from a reference date (the day the unauthorised
  operation is established); a request already filed before it is also refused ("tenha sido ou venha a ser").
* Art. 62 n.º 1 c) is read the same way (two years from a reference date).
* Art. 113 n.º 6 and art. 125 n.º 4: the retention cap is 10 % of the monthly duodécimo per month of delay,
  cumulative; the statute does not say whether the base is always the same duodécimo.
* A notice due some months or years before an act is counted back from the act
  (`Law.Prazos.mesesAntes`): the last day is the corresponding one, or the end of that month.

## Findings
None. `audit_schedule_feasible_iff` shows that the two-yearly cadence and the placement of the
audits fit a mandate only if it lasts between 27 and 54 months. This is a consistency check, not a
defect, because the mandate of the rector is four years (48 months), which is feasible with a
single schedule (21 and 45). It depends on the reading of art. 118 n.º 2 given above; the other
one is not claimed as a finding, because this one works.

## Left out
Art. 164 frames are also in `Law/Coimas/Frames.lean`; here they are kept apart as a small table
with the offence lists. Lists of revenue (art. 115 n.º 1) and of the financial rules of art. 113
n.º 1 are not encoded (no condition to decide). Also not encoded, as references, competences or
duties without a condition: arts. 10 n.ºs 5 and 8, 13 n.ºs 1 to 3, 32 n.º 3, 33 n.ºs 1 and 2, 38
n.º 4, 75 n.ºs 1 and 3, 82 n.ºs 4 and 6, 109-A n.º 5, 110 n.º 2, 111 n.ºs 1, 3 and 9, 113 n.ºs 2
and 4, 115 n.º 4, 118 n.º 3 and 154 n.º 3. The general regime of attempt and negligence is not
applied: art. 164 n.º 3 only declares them punishable.
-/

namespace Law.Acts.Lei_62_2007.P001

open Law
open Law.Prazos (Cal pt addMonths mesesAntes ccEnd ccOpen cpaEnd roll)

/-! ## Art. 10 — Denominação -/

/-- Facts about the name of a higher-education institution (or organic unit). -/
structure Denomination where
  ownInPortuguese : Bool
  identifiesUnequivocally : Bool
  confusableWithOther : Bool
  misleadsAboutNature : Bool
  usesReservedTerm : Bool
  ownerIsHEIOrUnit : Bool
  registered : Bool

/-- Source: Lei 62/2007 [corpo] art. 10 n.ºs 1–3 (vigor 2026-08-01). A lawful name is own, characteristic and in
Portuguese, identifies the institution unequivocally, is not confusable with another institution's or misleading as to
the kind of teaching, and uses a reserved term (Universidade, Faculdade, Escola Superior, …) only if the user is a
higher-education institution or one of its organic units. -/
def Denomination.lawful (d : Denomination) : Prop :=
  d.ownInPortuguese = true ∧ d.identifiesUnequivocally = true ∧ d.confusableWithOther = false ∧
  d.misleadsAboutNature = false ∧ (d.usesReservedTerm = true → d.ownerIsHEIOrUnit = true)

/-- Source: Lei 62/2007 [corpo] art. 10 n.º 4 (vigor 2026-08-01). The name may be used only after it is registered. -/
def Denomination.mayBeUsed (d : Denomination) : Prop := d.registered = true

/-- Source: Lei 62/2007 [corpo] art. 10 n.º 9 (vigor 2026-08-01). Non-compliance with the previous paragraphs is a
ground to refuse or cancel the registration. Only n.ºs 1 to 3 are looked at: use before registration
(n.º 4) and an English designation by another kind of institution (n.º 6) are left out. -/
def Denomination.registrationRefusable (d : Denomination) : Prop := ¬ d.lawful

/-- Source: Lei 62/2007 [corpo] art. 10 n.º 6 (vigor 2026-08-01). Only institutos politécnicos may adopt the English
designation "polytechnic university" (`isPolytechnicInstitute`), within their internationalisation strategy. -/
def mayAdoptPolytechnicUniversity (isPolytechnicInstitute : Bool) : Prop := isPolytechnicInstitute = true

/-- Source: Lei 62/2007 [corpo] art. 10 n.º 7 (vigor 2026-08-01). Last day of the 60 working days
after receipt of the request to register a change of name.
Source: DL 4/2015 [anexo] art. 87 c) and f) (vigor 1900-01-01): the count. -/
def nameChangeDeadline (C : Cal) (received : Date) : Date :=
  Date.ofDays (cpaEnd C false received.toDays 60)

/-- Source: Lei 62/2007 [corpo] art. 10 n.º 7 (vigor 2026-08-01). A change of name is tacitly approved, and the
registration deemed made for all legal purposes, when the 60-day period has ended on `today` (strictly after the
deadline) and no decision was taken by the deadline (`decidedOn`). -/
def nameChangeTacitlyApproved (C : Cal) (received : Date) (decidedOn : Option Date) (today : Date) :
    Prop :=
  nameChangeDeadline C received < today ∧
  (match decidedOn with
   | none => True
   | some d => nameChangeDeadline C received < d)

/-- A request of 5 January 2026: the last day is 30 March, so a refusal of 20 March is in time. -/
example : nameChangeDeadline pt ⟨2026, 1, 5⟩ = ⟨2026, 3, 30⟩ ∧
    ¬ nameChangeTacitlyApproved pt ⟨2026, 1, 5⟩ (some ⟨2026, 3, 20⟩) ⟨2026, 4, 1⟩ := by
  unfold nameChangeTacitlyApproved
  decide +kernel

/-- A timely decision excludes tacit approval. -/
theorem tacit_excludes_timely_decision (C : Cal) (received d today : Date)
    (h : d ≤ nameChangeDeadline C received) :
    ¬ nameChangeTacitlyApproved C received (some d) today := by
  unfold nameChangeTacitlyApproved
  intro ⟨_, h2⟩
  have : nameChangeDeadline C received < d := h2
  exact absurd h (Nat.not_le.mpr this)

/-- With no decision at all, tacit approval happens exactly once the deadline is past. -/
theorem tacit_without_decision (C : Cal) (received today : Date) :
    nameChangeTacitlyApproved C received none today ↔ nameChangeDeadline C received < today := by
  unfold nameChangeTacitlyApproved; simp

/-- Tacit approval does not look at the lawfulness of the name: a tacitly registered unlawful name exists and
remains a ground for cancellation under n.º 9. -/
theorem tacit_approval_of_unlawful_name_still_cancellable :
    ∃ d : Denomination, d.registrationRefusable ∧
      nameChangeTacitlyApproved pt ⟨2026, 1, 1⟩ none ⟨2026, 6, 1⟩ := by
  refine ⟨⟨true, true, true, false, false, false, true⟩, ?_, ?_⟩
  · unfold Denomination.registrationRefusable Denomination.lawful; simp
  · unfold nameChangeTacitlyApproved
    decide +kernel

/-! ## Art. 13 — Unidades orgânicas -/

/-- The four kinds of institution that may have autonomous organic units. -/
inductive InstitutionKind
  | universidade | universidadePolitecnica | institutoUniversitario | institutoPolitecnico
  deriving DecidableEq, Repr

/-- Possible designations of a school. -/
inductive SchoolName
  | faculdade | institutoSuperior | escolaSuperior | outra
  deriving DecidableEq, Repr

/-- Source: Lei 62/2007 [corpo] art. 13 n.ºs 4–5 (vigor 2026-08-01). Default designation of a school: faculdade or
instituto superior in universities and institutos universitários; escola superior or instituto superior in
universidades politécnicas and institutos politécnicos. -/
def defaultSchoolName : InstitutionKind → SchoolName → Bool
  | .universidade, .faculdade | .universidade, .institutoSuperior => true
  | .institutoUniversitario, .faculdade | .institutoUniversitario, .institutoSuperior => true
  | .universidadePolitecnica, .escolaSuperior | .universidadePolitecnica, .institutoSuperior => true
  | .institutoPolitecnico, .escolaSuperior | .institutoPolitecnico, .institutoSuperior => true
  | _, _ => false

/-- Source: Lei 62/2007 [corpo] art. 13 n.ºs 4–5 (vigor 2026-08-01). A school may also adopt another appropriate name
if the institution's statutes so provide (`statutesAllow`). -/
def schoolNameAllowed (k : InstitutionKind) (n : SchoolName) (statutesAllow : Bool) : Bool :=
  defaultSchoolName k n || (n == .outra && statutesAllow)

/-- The two changes of nature of art. 13 n.ºs 6–7. -/
inductive NatureChange
  | toUniversity   -- a school of a universidade politécnica becomes university-type (n.º 6)
  | toPolytechnic  -- a school of a university becomes polytechnic-type (n.º 7)
  deriving DecidableEq, Repr

/-- Kind of institution that hosts the school concerned. -/
def NatureChange.host : NatureChange → InstitutionKind
  | .toUniversity => .universidadePolitecnica
  | .toPolytechnic => .universidade

/-- Facts of a proposed change of nature of a school. -/
structure NatureChangeCase where
  change : NatureChange
  hostKind : InstitutionKind
  votesFor : Nat
  membersInOffice : Nat
  meetsRequirementsForNewKind : Bool
  networkCoverageSafeguarded : Bool
  opinionOfHigherEducationService : Bool
  opinionOfAccreditationBodies : Bool
  decreeLaw : Bool

/-- Source: Lei 62/2007 [corpo] art. 13 n.ºs 6–7 (vigor 2026-08-01). The proposal of the council is adopted by two thirds
of the members in office, the school belongs to the right kind of institution, it meets the requirements for creating and
running an institution of the new nature, and territorial coverage and accessibility of the network are safeguarded. -/
def NatureChangeCase.proposalValid (c : NatureChangeCase) : Prop :=
  c.hostKind = c.change.host ∧ 2 * c.membersInOffice ≤ 3 * c.votesFor ∧
  c.meetsRequirementsForNewKind = true ∧ c.networkCoverageSafeguarded = true

/-- Source: Lei 62/2007 [corpo] art. 13 n.º 8 (vigor 2026-08-01). The change takes effect by decree-law preceded by
the mandatory opinions of the higher-education service and of the accreditation/evaluation bodies. -/
def NatureChangeCase.effective (c : NatureChangeCase) : Prop :=
  c.proposalValid ∧ c.opinionOfHigherEducationService = true ∧ c.opinionOfAccreditationBodies = true ∧
  c.decreeLaw = true

/-- Source: Lei 62/2007 [corpo] art. 13 n.ºs 9–10 (vigor 2026-08-01). A polytechnic school may be integrated in a
university (n.º 9), a university school in a universidade politécnica (n.º 10), keeping its nature, when justified, by
decree-law preceded by the opinion of the Conselho Coordenador do Ensino Superior. -/
def integrationValid (justified decreeLaw opinionOfCoordinatingCouncil : Bool) : Prop :=
  justified = true ∧ decreeLaw = true ∧ opinionOfCoordinatingCouncil = true

/-- Source: Lei 62/2007 [corpo] art. 13 n.º 11 (vigor 2026-08-01). A unit outside the seat is subject to the law; if it is
a school it must meet the requirements for schools (accreditation and registration of cycles, premises, staff). -/
def unitOutsideSeatLawful (isSchool accreditationAndRegistration premisesAndEquipment staff : Bool) : Prop :=
  isSchool = true → (accreditationAndRegistration = true ∧ premisesAndEquipment = true ∧ staff = true)

/-- Two thirds of the members in office imply an absolute majority of them (when there are any). -/
theorem two_thirds_implies_absolute (votes members : Nat) (hm : 0 < members)
    (h : 2 * members ≤ 3 * votes) : members < 2 * votes := by omega

/-- Two thirds is strictly more demanding than three of five: 3 of 5 members do not suffice. -/
theorem three_of_five_not_enough : ¬ (2 * 5 ≤ 3 * 3) := by decide

/-- Exactly two of three members do suffice, and one fewer does not, for any body size divisible by 3. -/
theorem threshold_exact (k : Nat) : 2 * (3 * k) ≤ 3 * (2 * k) ∧ ¬ (2 * (3 * k) ≤ 3 * (2 * k - 1)) ∨ k = 0 := by
  by_cases h : k = 0
  · exact Or.inr h
  · left; constructor <;> omega

/-- A school of the wrong host kind never has a valid proposal, whatever the vote. -/
theorem wrong_host_invalid (c : NatureChangeCase) (h : c.hostKind ≠ c.change.host) : ¬ c.proposalValid :=
  fun hv => h hv.1

/-! ## Art. 31-C — Conversão de institutos universitários -/

/-- Outcome of the institutional accreditation by A3ES. -/
inductive Accreditation
  | semCondicoes | comCondicoes | recusada
  deriving DecidableEq, Repr

/-- Source: Lei 62/2007 [corpo] art. 31-C (vigor 1900-01-01). A instituto universitário converts automatically into a
university if its institutional accreditation is "sem condições"; it then may use the name and its statutes are deemed
amended. -/
def convertsAutomatically (isInstitutoUniversitario : Bool) (a : Accreditation) : Prop :=
  isInstitutoUniversitario = true ∧ a = .semCondicoes

/-- Only an unconditional accreditation triggers the conversion; a conditional one never does. -/
theorem conditional_accreditation_does_not_convert (b : Bool) : ¬ convertsAutomatically b .comCondicoes := by
  unfold convertsAutomatically; intro ⟨_, h⟩; cases h

/-! ## Arts. 32, 33, 34, 36 — Private institutions -/

/-- Legal form of a founding entity. -/
inductive LegalForm
  | fundacao | associacao | cooperativa | sociedadeQuotas | sociedadeAnonima | culturalSocialSemFins
  deriving DecidableEq, Repr

/-- Facts about a founding entity. -/
structure Founder where
  form : LegalForm
  setUpSpecifically : Bool
  highEducationAmongPurposes : Bool
  partnersAndOrgansListedAtInstitution : Bool
  changesCommunicatedInTime : Bool
  suitableAndFinanciallySound : Bool
  patrimonialGuaranteesOrInsurance : Bool

/-- Source: Lei 62/2007 [corpo] art. 32 n.ºs 1–2 (vigor 2026-08-01). A foundation, association or cooperative set up
specifically, or a non-profit cultural/social entity with higher education among its purposes, may found a private
institution (n.º 1); a sociedade por quotas or anónima set up specifically may too, if the act lists all partners and
organ members (or all holders of significant holdings) and changes are communicated (n.º 2). -/
def Founder.formAllowed (f : Founder) : Prop :=
  match f.form with
  | .fundacao | .associacao | .cooperativa => f.setUpSpecifically = true
  | .culturalSocialSemFins => f.highEducationAmongPurposes = true
  | .sociedadeQuotas | .sociedadeAnonima =>
      f.setUpSpecifically = true ∧ f.partnersAndOrgansListedAtInstitution = true ∧ f.changesCommunicatedInTime = true

/-- Source: Lei 62/2007 [corpo] art. 32 n.º 2 b) (vigor 2026-08-01). A change in the list of partners is communicated
within 30 days after it occurs.
Source: DL 47344/1966 [anexo] art. 279 e) (vigor 1900-01-01): the end of the period. -/
def partnerChangeCommunicatedInTime (C : Cal) (occurred communicated : Date) : Prop :=
  occurred ≤ communicated ∧ communicated ≤ Date.ofDays (ccEnd C occurred.toDays 30)

/-- A change of 1 May 2026: day 30 is Sunday 31 May, and the last day is 1 June. -/
example : partnerChangeCommunicatedInTime pt ⟨2026, 5, 1⟩ ⟨2026, 6, 1⟩ ∧
    ¬ partnerChangeCommunicatedInTime pt ⟨2026, 5, 1⟩ ⟨2026, 6, 2⟩ := by
  unfold partnerChangeCommunicatedInTime
  decide +kernel

/-- Source: Lei 62/2007 [corpo] art. 32 n.º 4 (vigor 2026-08-01). The founder must be institutionally suitable,
financially sustainable and obligatorily offer sufficient patrimonial guarantees or insurance. -/
def Founder.requirementsMet (f : Founder) : Prop :=
  f.suitableAndFinanciallySound = true ∧ f.patrimonialGuaranteesOrInsurance = true

/-- Source: Lei 62/2007 [corpo] art. 32 n.ºs 1, 2 and 4 (vigor 2026-08-01). Founder admitted: allowed form and
requirements met. -/
def Founder.mayFound (f : Founder) : Prop := f.formAllowed ∧ f.requirementsMet

/-- Source: Lei 62/2007 [corpo] art. 33 n.º 4 (vigor 2026-08-01). Operating without recognition of
public interest and registered statutes. It is the condition of the nullity of art. 33 n.º 4 only:
art. 36 and offence 164 n.º 1 b) speak of recognition alone. -/
def operatesUnlawfully (operating recognised statutesRegistered : Bool) : Prop :=
  operating = true ∧ (recognised = false ∨ statutesRegistered = false)

/-- Source: Lei 62/2007 [corpo] art. 33 n.º 4 (vigor 2026-08-01). Academic acts are null if the establishment operates
without recognition and registered statutes. -/
def academicActsNull (operating recognised statutesRegistered : Bool) : Prop :=
  operatesUnlawfully operating recognised statutesRegistered

/-- Source: Lei 62/2007 [corpo] art. 33 n.º 5 (vigor 2026-08-01). Last day by which the assumptions of recognition must
have been verified again: ten years after the previous verification. -/
def verificationDeadline (lastVerified : Date) : Date := addMonths lastVerified 120

/-- Source: Lei 62/2007 [corpo] art. 33 n.º 5 (vigor 2026-08-01). A verification is due now if there are indications
that some assumption fails, or if the ten-year deadline has passed. -/
def verificationDue (lastVerified today : Date) (indications : Bool) : Prop :=
  indications = true ∨ verificationDeadline lastVerified < today

/-- Source: Lei 62/2007 [corpo] art. 33 n.º 6 (vigor 2026-08-01). Recognition is revoked when any assumption fails. -/
def recognitionRevoked (assumptions : List Bool) : Prop := ∃ a ∈ assumptions, a = false

/-- Source: Lei 62/2007 [corpo] art. 34 n.º 1 (vigor 2026-08-01). The decision on recognition is due six months after
the file is complete (including accreditation of the initial cycles).
Source: DL 4/2015 [anexo] art. 87 f) (vigor 1900-01-01): the end of the period. -/
def recognitionDeadline (C : Cal) (fileComplete : Date) : Date :=
  Date.ofDays (roll C.opn (addMonths fileComplete 6).toDays)

/-- A file complete on 28 August 2026: 28 February 2027 is a Sunday, and the last day is 1 March. -/
example : recognitionDeadline pt ⟨2026, 8, 28⟩ = ⟨2027, 3, 1⟩ := by decide +kernel

/-- Status of a request for recognition. -/
inductive RecognitionStatus
  | pending | overdueUndecided | granted | refused
  deriving DecidableEq, Repr

/-- Source: Lei 62/2007 [corpo] art. 34 n.ºs 1–2 (vigor 2026-08-01). Missing the six-month deadline "não tem o valor
de deferimento": without a decision the request stays undecided (overdue) and is never granted. A late decision is
still a decision. `decision = some true` means granted. -/
def recognitionStatus (C : Cal) (fileComplete : Date) (decision : Option Bool) (today : Date) :
    RecognitionStatus :=
  match decision with
  | some true => .granted
  | some false => .refused
  | none => if recognitionDeadline C fileComplete < today then .overdueUndecided else .pending

/-- Without a decision there is never a grant, however long the administration waits. -/
theorem no_grant_without_decision (C : Cal) (c t : Date) :
    recognitionStatus C c none t ≠ .granted := by
  unfold recognitionStatus; simp; split <;> simp

/-- A grant exists only by an express decision. -/
theorem granted_iff_decision (C : Cal) (c t : Date) (d : Option Bool) :
    recognitionStatus C c d t = .granted ↔ d = some true := by
  cases d with
  | none => unfold recognitionStatus; simp; split <;> simp
  | some b => cases b <;> simp [recognitionStatus]

/-- Contrast with art. 10 n.º 7: a change of name is tacitly approved after the 60 working days,
but the recognition of a whole establishment never is, however late. -/
theorem tacit_name_but_no_tacit_recognition :
    nameChangeTacitlyApproved pt ⟨2026, 1, 1⟩ none ⟨2027, 1, 1⟩ ∧
    recognitionStatus pt ⟨2026, 1, 1⟩ none ⟨2027, 1, 1⟩ = .overdueUndecided := by
  constructor
  · unfold nameChangeTacitlyApproved
    decide +kernel
  · decide +kernel

/-- Consequences of operating a private establishment without recognition. -/
structure UnrecognisedOperation where
  closeImmediately : Bool
  teachingIrrelevant : Bool

/-- Source: Lei 62/2007 [corpo] art. 36 n.º 1 a)–b) (vigor 2026-08-01). Operating without prior recognition entails
immediate closure and irrelevance of the teaching given for all purposes. -/
def consequencesOfUnrecognised (operating recognised : Bool) : UnrecognisedOperation :=
  if operating && !recognised then ⟨true, true⟩ else ⟨false, false⟩

/-- Source: Lei 62/2007 [corpo] art. 36 n.º 1 c) (vigor 2026-08-01). Automatic refusal of any request by the same
founding entity, for the same or another establishment, filed before or within three years after the reference date. -/
def requestAutomaticallyRefused (sameFounder : Bool) (requestFiled reference : Date) : Prop :=
  sameFounder = true ∧ requestFiled ≤ addMonths reference 36

/-- Source: Lei 62/2007 [corpo] art. 36 n.ºs 2–3 (vigor 2026-08-01). The measures are ordered by despacho of the
member of the Government, and closure is requested from the administrative and police authorities with the despacho. -/
def measuresOrdered (despacho : Bool) (closureRequestedWithDespacho : Bool) : Prop :=
  despacho = true ∧ closureRequestedWithDespacho = true

/-- A request filed before the reference date is also caught: the window is open at the start. -/
theorem refusal_covers_earlier_requests (reference req : Date) (hm : reference.m ≤ 12) (hd : reference.d ≤ 31)
    (h : req ≤ reference) :
    requestAutomaticallyRefused true req reference := by
  refine ⟨rfl, ?_⟩
  have : reference ≤ addMonths reference 36 := by
    obtain ⟨y, m, d⟩ := reference
    show Date.key _ ≤ Date.key (addMonths _ 36)
    unfold addMonths
    simp only [Date.key]
    have : (m - 1 + 36) / 12 ≥ 3 := by omega
    have h2 : (m - 1 + 36) % 12 + 1 ≥ 1 := by omega
    have h3 : (y + (m - 1 + 36) / 12) * 10000 ≥ y * 10000 + 30000 := by omega
    have hm' : m ≤ 12 := hm
    have hd' : d ≤ 31 := hd
    have h5 : min d (Date.daysInMonth (y + (m - 1 + 36) / 12) ((m - 1 + 36) % 12 + 1)) ≥ 0 := Nat.zero_le _
    omega
  exact Nat.le_trans h this

/-! ## Art. 38 — Regime de instalação -/

/-- Public or private institution. -/
inductive Sector
  | publico | privado
  deriving DecidableEq, Repr

/-- Source: Lei 62/2007 [corpo] art. 38 n.º 1 and n.º 9 (vigor 2026-08-01). A new institution
starts in installation regime as a rule, except universidades politécnicas resulting from the
transformation of institutos politécnicos and universities resulting from the transformation of
institutos universitários. "Em regra" may allow other exceptions, which the article does not name;
they are left out. -/
def installationRegimeApplies (fromPolytechnicTransformation fromUniversityInstituteTransformation : Bool) : Bool :=
  !(fromPolytechnicTransformation || fromUniversityInstituteTransformation)

/-- Source: Lei 62/2007 [corpo] art. 38 n.º 6 (vigor 2026-08-01). Last school year (named by its first calendar year)
of the installation regime: five school years from the school year in which teaching began. -/
def lastInstallationYear (firstTeachingYear : Nat) : Nat := firstTeachingYear + 4

/-- Source: Lei 62/2007 [corpo] art. 38 n.º 6 (vigor 2026-08-01). Whether school year `y` is still within the maximum
duration. -/
def withinInstallationMax (firstTeachingYear y : Nat) : Prop := firstTeachingYear ≤ y ∧ y ≤ lastInstallationYear firstTeachingYear

/-- Source: Lei 62/2007 [corpo] art. 38 n.º 7 (vigor 2026-08-01); DL 47344/1966 [anexo] art. 279 c)
(vigor 1900-01-01), counted back. The process to end the regime must start no later than six months
before the end of the installation period. -/
def endProcessInTime (started endOfPeriod : Date) : Prop := started ≤ mesesAntes endOfPeriod 6

/-- A process of 31 August for a period that ends on 28 February: the last day was 28 August. -/
example : ¬ endProcessInTime ⟨2025, 8, 31⟩ ⟨2026, 2, 28⟩ := by
  unfold endProcessInTime
  decide

/-- Source: Lei 62/2007 [corpo] art. 38 n.º 8 (vigor 2026-08-01). The regime may end at any time: in a public
institution after the statutes are homologated and the organs they set up are operating; in a private one by despacho
after a reasoned request of the founding entity. -/
def mayEndInstallation (s : Sector) (statutesHomologated organsOperating despachoAfterRequest : Bool) : Bool :=
  match s with
  | .publico => statutesHomologated && organsOperating
  | .privado => despachoAfterRequest

/-- Who holds a power in the installation regime. -/
inductive Authority
  | governmentMember | generalCouncil | rector
  deriving DecidableEq, Repr

/-- Source: Lei 62/2007 [corpo] art. 38 n.ºs 2–3 (vigor 2026-08-01). In a public institution the provisional statutes are
approved by portaria of the member of the Government and the organs are freely appointed and dismissed by that member;
in an organic unit the statutes are approved by the general council and the organs appointed and dismissed by the rector.
Returns (approver of provisional statutes, appointer of organs); `unit` is true for an organic unit. -/
def installationAuthorities (unit : Bool) : Authority × Authority :=
  if unit then (.generalCouncil, .rector) else (.governmentMember, .governmentMember)

instance (y0 y : Nat) : Decidable (withinInstallationMax y0 y) :=
  inferInstanceAs (Decidable (_ ∧ _))

/-- Starting in school year 3 (a toy numbering), the regime covers exactly years 3 to 7. -/
theorem installation_covers_five_years :
    (List.range 12).filter (fun y => decide (withinInstallationMax 3 y)) = [3, 4, 5, 6, 7] := by
  decide

/-! ## Art. 62 — Ciclos de estudos não registados -/

/-- Source: Lei 62/2007 [corpo] art. 62 n.º 1 (vigor 1900-01-01). Operating a degree-awarding cycle without prior
registration: the request is dismissed outright, the cycle is closed, and neither it nor a similar cycle can be
registered in the following two years (from `reference`). -/
def cycleRegistrationBarred (reference requestDate : Date) : Prop := requestDate ≤ addMonths reference 24

/-- Source: Lei 62/2007 [corpo] art. 62 n.º 2 (vigor 1900-01-01). Teaching in unregistered cycles cannot be recognised
or declared equivalent for the award of higher-education degrees. -/
def teachingRecognisable (cycleRegistered : Bool) : Prop := cycleRegistered = true

/-- Source: Lei 62/2007 [corpo] art. 62 n.º 3 (vigor 1900-01-01). Duty to say clearly whether a cycle awards a degree
and, if so, to give its registration data. -/
def disclosureOk (awardsDegree clearlyStated registrationDataGiven : Bool) : Prop :=
  clearlyStated = true ∧ (awardsDegree = true → registrationDataGiven = true)

/-! ## Art. 75 — Autonomia disciplinar -/

/-- Kind of person subject to the disciplinary power. -/
inductive Subject
  | publicEmployment | privateLaw | student
  deriving DecidableEq, Repr

/-- Sources of the disciplinary regime. -/
inductive Regime
  | lgtfp | codigoTrabalho | studentRules
  deriving DecidableEq, Repr

/-- Source: Lei 62/2007 [corpo] art. 75 n.º 2 (vigor 2026-08-01). Regimes governing the exercise of the power, in order
of application: LGTFP for public employment; Código do Trabalho for private-law workers; the student rules (n.ºs 4–6,
statutes, regulation) with the LGTFP regime as subsidiary for students. -/
def governingRegimes : Subject → List Regime
  | .publicEmployment => [.lgtfp]
  | .privateLaw => [.codigoTrabalho]
  | .student => [.studentRules, .lgtfp]

/-- Student sanctions, in the statutory order of gravity. -/
inductive StudentSanction
  | advertencia | multa | suspensaoAtividades | suspensaoAvaliacao | interdicao (years : Nat)
  deriving DecidableEq, Repr

/-- Source: Lei 62/2007 [corpo] art. 75 n.º 5 (vigor 2026-08-01). The ban from attending the institution lasts up to
five years; the suspension of evaluation lasts one year. -/
def StudentSanction.valid : StudentSanction → Prop
  | .interdicao y => 0 < y ∧ y ≤ 5
  | _ => True

/-- Source: Lei 62/2007 [corpo] art. 75 n.º 5 (vigor 2026-08-01). Gravity rank of the listed sanctions (a)–(e). -/
def StudentSanction.rank : StudentSanction → Nat
  | .advertencia => 1 | .multa => 2 | .suspensaoAtividades => 3 | .suspensaoAvaliacao => 4 | .interdicao _ => 5

/-- Source: Lei 62/2007 [corpo] art. 75 n.º 4 (vigor 2026-08-01). Student offences: culpable breach of duties, or acts of
violence or physical or psychological coercion on other students, namely in "praxes". -/
def studentOffence (culpableBreachOfDuty violenceOrCoercion : Bool) : Prop :=
  culpableBreachOfDuty = true ∨ violenceOrCoercion = true

/-- Source: Lei 62/2007 [corpo] art. 75 n.º 6 (vigor 2026-08-01). The power belongs to the rector and may be delegated to
the directors or presidents of the organic units (with appeal to the rector). -/
def mayPunish (isRector isUnitHead delegated : Bool) : Prop :=
  isRector = true ∨ (isUnitHead = true ∧ delegated = true)

/-- The only sanction with a variable term is the ban, and a valid ban is at most five years. -/
theorem valid_ban_at_most_five (y : Nat) (h : (StudentSanction.interdicao y).valid) : y ≤ 5 := h.2

/-- The five sanctions are listed in strictly increasing gravity. -/
theorem sanctions_ordered (y : Nat) :
    StudentSanction.advertencia.rank < StudentSanction.multa.rank ∧
    StudentSanction.multa.rank < StudentSanction.suspensaoAtividades.rank ∧
    StudentSanction.suspensaoAtividades.rank < StudentSanction.suspensaoAvaliacao.rank ∧
    StudentSanction.suspensaoAvaliacao.rank < (StudentSanction.interdicao y).rank := by
  simp [StudentSanction.rank]

/-! ## Art. 82 — Competência do conselho geral -/

/-- Majority required for a deliberation. -/
inductive Majority
  | simple | absolute | qualified (num den : Nat)
  deriving DecidableEq, Repr

/-- Source: Lei 62/2007 [corpo] art. 82 n.º 5 (vigor 2026-08-01). Votes for/against, `members` in office. Simple majority:
more votes for than against (abstentions do not count); absolute: more than half of the members; qualified `num/den`: at
least that fraction of the members. -/
def Majority.reached (m : Majority) (members votesFor votesAgainst : Nat) : Prop :=
  match m with
  | .simple => votesAgainst < votesFor
  | .absolute => members < 2 * votesFor
  | .qualified n d => n * members ≤ d * votesFor

/-- Source: Lei 62/2007 [corpo] art. 82 n.º 5 (vigor 2026-08-01). The majority applying to the council: simple, unless the
law or statutes require absolute or higher (`required`). -/
def councilMajority (required : Option Majority) : Majority := required.getD .simple

/-- Source: Lei 62/2007 [corpo] art. 82 n.º 1 a) (vigor 2026-08-01). The council's president is elected by absolute
majority of its members (`members`) from among the external members. -/
def presidentElected (members votesFor : Nat) (isExternalMember : Bool) : Prop :=
  members < 2 * votesFor ∧ isExternalMember = true

/-- The matters of art. 82 n.º 2, decided on the rector's proposal. -/
inductive CouncilMatter
  | strategicPlans | guidelines | unitsCreation | annualPlans | budget | accounts | tuition | propertyAndCredit | otherSubmitted
  deriving DecidableEq, Repr

/-- Source: Lei 62/2007 [corpo] art. 82 n.º 3 (vigor 2026-08-01). Deliberations on a), b), c), d) and f) of n.º 2
(strategic plans, guidelines, units, annual plans, accounts) are preceded by the opinion of the external members. -/
def CouncilMatter.needsExternalOpinion : CouncilMatter → Bool
  | .strategicPlans | .guidelines | .unitsCreation | .annualPlans | .accounts => true
  | _ => false

/-- Source: Lei 62/2007 [corpo] art. 82 n.º 2 (vigor 2026-08-01). The matters listed are approved on the rector's
proposal; those needing an opinion also need it to have been given; and the matter of alínea i) is dealt with only if an
absolute majority of the members recognises its relevance (`recognising`). -/
def deliberationValid (m : CouncilMatter) (members : Nat) (proposedByRector opinionGiven : Bool) (recognising : Nat) : Prop :=
  proposedByRector = true ∧ (m.needsExternalOpinion = true → opinionGiven = true) ∧
  (m = .otherSubmitted → members < 2 * recognising)

/-- Source: Lei 62/2007 [corpo] art. 82 n.ºs 7–8 (vigor 2026-08-01). Deliberations and minutes are published on the
website, except classified documents. -/
def mustPublish (classified : Bool) : Prop := classified = false

/-- If votes cast do not exceed the members, an absolute majority is also a simple one. -/
theorem absolute_implies_simple (members f a : Nat) (h : f + a ≤ members) (h2 : members < 2 * f) : a < f := by omega

/-- The converse fails: 3 for, 0 against of 10 is a simple but not an absolute majority. -/
theorem simple_not_absolute :
    (Majority.simple.reached 10 3 0) ∧ ¬ (Majority.absolute.reached 10 3 0) := by
  simp [Majority.reached]

/-- External opinion is required for exactly five of the nine matters. -/
theorem five_matters_need_opinion :
    ([CouncilMatter.strategicPlans, .guidelines, .unitsCreation, .annualPlans, .budget, .accounts, .tuition,
      .propertyAndCredit, .otherSubmitted].filter CouncilMatter.needsExternalOpinion).length = 5 := by decide

/-! ## Art. 109-A — Avaliação de imóveis -/

/-- Source: Lei 62/2007 [corpo] art. 109-A n.º 3 (vigor 1900-01-01). The ROC must not have had paid activity at the
institution in the two years before starting as appraiser (activities dated before `start`). -/
def rocEligibleBefore (start : Date) (paidActivityDates : List Date) : Bool :=
  paidActivityDates.all fun a => !(a < start) || decide (addMonths a 24 < start)

/-- Source: Lei 62/2007 [corpo] art. 109-A n.º 3 (vigor 1900-01-01). The ROC cannot hold any office or professional
function in the institution for two years from delivering the appraisal report. -/
def rocBarredAfter (report d : Date) : Prop := report ≤ d ∧ d ≤ addMonths report 24

/-- Source: Lei 62/2007 [corpo] art. 109-A n.ºs 1–2 and 4 (vigor 1900-01-01). A property valuation is usable in a
property operation only if made by an appraiser, preceded by the ROC's report, and homologated by the rector. -/
def valuationUsable (byAppraiser rocReport homologatedByRector : Bool) : Prop :=
  byAppraiser = true ∧ rocReport = true ∧ homologatedByRector = true

/-! ## Art. 110 — Autonomia administrativa -/

/-- Source: Lei 62/2007 [corpo] art. 110 n.º 3 (vigor 1900-01-01). Regulations are approved only after the draft was
published and discussed for a month, except in duly justified urgency.
Source: DL 47344/1966 [anexo] art. 279 c) (vigor 1900-01-01): the last day of the month ends at
24:00, so the approval comes on a later day. -/
def regulationApprovalOk (draftPublished approved : Date) (urgentAndJustified : Bool) : Prop :=
  urgentAndJustified = true ∨ addMonths draftPublished 1 < approved

/-- A draft of 2 March 2026 is still open to discussion on 2 April. -/
example : ¬ regulationApprovalOk ⟨2026, 3, 2⟩ ⟨2026, 4, 2⟩ false ∧
    regulationApprovalOk ⟨2026, 3, 2⟩ ⟨2026, 4, 3⟩ false := by
  unfold regulationApprovalOk
  decide +kernel

/-- Source: Lei 62/2007 [corpo] art. 110 n.º 1 (vigor 1900-01-01). The acts of public institutions are open only to
judicial challenge unless the law provides otherwise (`lawProvidesAppeal`). -/
def administrativeAppealAvailable (lawProvidesAppeal : Bool) : Prop := lawProvidesAppeal = true

/-- Urgency is the only way to shorten the one-month discussion. -/
theorem no_shortcut_without_urgency (d a : Date) (h : regulationApprovalOk d a false) :
    addMonths d 1 < a := by
  rcases h with h | h
  · cases h
  · exact h

/-! ## Art. 111 — Autonomia financeira -/

/-- Source: Lei 62/2007 [corpo] art. 111 n.ºs 2 e) (vigor 2026-08-01). Institutions make all budget changes except those
reserved to the Assembleia da República and those incompatible with earmarked revenue. -/
def mayAmendBudget (reservedToAssembly incompatibleWithEarmarked : Bool) : Prop :=
  reservedToAssembly = false ∧ incompatibleWithEarmarked = false

/-- Source: Lei 62/2007 [corpo] art. 111 n.ºs 4–5 (vigor 2026-08-01). A measure that lowers revenue or raises spending is
offset in tax revenue so that its budget impact is neutral: the reinforcement equals the loss plus the increase. -/
def requiredReinforcement (revenueLoss expenseIncrease : Cents) : Cents := revenueLoss + expenseIncrease

/-- Source: Lei 62/2007 [corpo] art. 111 n.ºs 6–7 (vigor 2026-08-01). Compensation due in year `y` for a measure in force
from `from_` until `until` (none: still in force). It is consolidated in the following years' budgets while the measure
lasts and ends with it. -/
def compensationInYear (amount : Cents) (from_ : Nat) (untilY : Option Nat) (y : Nat) : Cents :=
  if decide (from_ ≤ y) && (match untilY with | none => true | some u => decide (y ≤ u)) then amount else 0

/-- Source: Lei 62/2007 [corpo] art. 111 n.º 8 (vigor 2026-08-01). Insurance is permitted only if covered by own revenue
or European funds. -/
def insurancePermitted (cost ownRevenue europeanFunds : Cents) : Prop := cost ≤ ownRevenue + europeanFunds

/-- After the measure ends, no compensation is due. -/
theorem compensation_ends_with_measure (amount : Cents) (f u y : Nat) (h : u < y) :
    compensationInYear amount f (some u) y = 0 := by
  unfold compensationInYear
  have : decide (y ≤ u) = false := by simp; omega
  simp [this]

/-- While the measure lasts, the compensation is the same every year. -/
theorem compensation_constant (amount : Cents) (f y1 y2 : Nat) (h1 : f ≤ y1) (h2 : f ≤ y2) :
    compensationInYear amount f none y1 = compensationInYear amount f none y2 := by
  unfold compensationInYear; simp [h1, h2]

/-! ## Arts. 113 and 125 — Budget penalties and retentions -/

/-- Source: Lei 62/2007 [corpo] art. 113 n.º 5 (vigor 2026-08-01). Largest deduction from the State transfer in the next
budget year after breaching the balance rule: 100 % of the deficit recorded. -/
def maxDeficitPenalty (deficit : Cents) (breachedBalanceRule : Bool) : Cents :=
  if breachedBalanceRule && 0 < deficit then deficit else 0

/-- Source: Lei 62/2007 [corpo] art. 113 n.º 6 (vigor 2026-08-01). Largest retention of current transfers for unjustified
failure to report: 10 % of the monthly duodécimo for each month of delay. -/
def maxRetention (duodecimo : Cents) (monthsLate : Nat) : Cents := duodecimo * 10 * monthsLate / 100

/-- Source: Lei 62/2007 [corpo] art. 125 n.º 4 (vigor 2026-08-01). Same cap for failure to report personnel data. -/
def maxRetentionPersonnel (duodecimo : Cents) (monthsLate : Nat) : Cents := maxRetention duodecimo monthsLate

/-- Source: Lei 62/2007 [corpo] art. 113 n.º 7 (vigor 2026-08-01). Decisions ordering or authorising illegal expenditure or
expenditure without budget cover are null and entail financial responsibility. -/
def decisionNull (illegal withoutBudgetCover : Bool) : Prop := illegal = true ∨ withoutBudgetCover = true

/-- Source: Lei 62/2007 [corpo] art. 113 n.º 3 (vigor 2026-08-01). The balance rule of the budget framework law applies
unless the institution is exempted (`exempt`). -/
def balanceRuleApplies (exempt : Bool) : Prop := exempt = false

/-- Source: Lei 62/2007 [corpo] art. 125 n.º 2 (vigor 2026-08-01). The report on personnel evolution is sent at the start
of calendar year `y` and refers to year `y - 1`. -/
def personnelReportCovers (y : Nat) : Nat := y - 1

/-- Source: Lei 62/2007 [corpo] art. 125 n.º 1 (vigor 2026-08-01). Free management of personnel is subject to budget
availability and to the limits of the article on personnel expenditure (`withinLimits`). -/
def mayHire (cost availableBudget : Cents) (withinLimits : Bool) : Prop := cost ≤ availableBudget ∧ withinLimits = true

/-- The retention never exceeds what was due, per month, and grows with the delay. -/
theorem retention_monotone (d : Int) (m1 m2 : Nat) (hd : 0 ≤ d) (h : m1 ≤ m2) :
    maxRetention d m1 ≤ maxRetention d m2 := by
  unfold maxRetention
  have : d * 10 * (m1 : Int) ≤ d * 10 * (m2 : Int) :=
    Int.mul_le_mul_of_nonneg_left (by exact_mod_cast h) (by omega)
  exact Int.ediv_le_ediv (by decide) this

/-- After ten months of delay the cap equals a whole duodécimo, and after eleven it exceeds it (for a duodécimo of at least 10 cents, so that rounding does not hide the excess). -/
theorem retention_exceeds_duodecimo (d : Int) (hd : 10 ≤ d) :
    maxRetention d 10 = d ∧ d < maxRetention d 11 := by
  unfold maxRetention
  show d * 10 * 10 / 100 = d ∧ d < d * 10 * 11 / 100
  constructor <;> omega

/-- The penalty never exceeds the deficit. -/
theorem penalty_le_deficit (d : Int) (b : Bool) (h : 0 ≤ d) : maxDeficitPenalty d b ≤ d := by
  unfold maxDeficitPenalty; split <;> simp_all

/-! ## Art. 115 — Receitas -/

/-- Source: Lei 62/2007 [corpo] art. 115 n.º 2 (vigor 2026-08-01). Credit needs authorisation by despacho of both the
finance and the higher-education members of the Government. -/
def creditAuthorised (financeMember higherEducationMember : Bool) : Prop :=
  financeMember = true ∧ higherEducationMember = true

/-- Source: Lei 62/2007 [corpo] art. 115 n.º 3 (vigor 2026-08-01). Revenue may be deposited in any bank except State
budget transfers and balances from them. -/
def mayDepositInAnyBank (isStateTransfer isBalanceOfStateTransfer : Bool) : Prop :=
  isStateTransfer = false ∧ isBalanceOfStateTransfer = false

/-- Source: Lei 62/2007 [corpo] art. 115 n.º 5 (vigor 2026-08-01). Financial investments must be made with the Treasury,
except an amount not exceeding 25 % of the total. -/
def investmentsOk (total inTreasury : Cents) : Prop := 0 ≤ inTreasury ∧ inTreasury ≤ total ∧ 4 * (total - inTreasury) ≤ total

/-- Source: Lei 62/2007 [corpo] art. 115 n.º 6 (vigor 2026-08-01). The principle of non-earmarking does not apply to
State funds for specific spending or projects, nor to revenue earmarked by law or contract. -/
def nonEarmarkingApplies (stateFundsForSpecificSpending earmarkedByLawOrContract : Bool) : Prop :=
  stateFundsForSpecificSpending = false ∧ earmarkedByLawOrContract = false

/-- The most that may be held outside the Treasury is a quarter of the total. -/
theorem outside_treasury_at_most_quarter (total t : Int) (h : investmentsOk total t) : total - t ≤ total / 4 := by
  have h' : (0:Int) ≤ t ∧ t ≤ total ∧ 4 * (total - t) ≤ total := h
  omega

/-- Holding the whole total outside the Treasury is never allowed when there is anything to invest. -/
theorem all_outside_treasury_forbidden (total : Int) (h : 0 < total) : ¬ investmentsOk total 0 := by
  intro h'
  have h'' : (0:Int) ≤ 0 ∧ (0:Int) ≤ total ∧ 4 * (total - 0) ≤ total := h'
  omega

/-! ## Art. 118 — Controlo financeiro -/

/-- Source: Lei 62/2007 [corpo] art. 118 n.º 2 (vigor 2026-08-01). External audits every two years: the first in the first
half of the rector's mandate (month `a` of a mandate of `L` months), the following three months before its end, two years
after the first. Reading: "reportar-se à primeira metade" says when the first audit is made. -/
def auditScheduleOk (L a b : Nat) : Prop := 2 * a ≤ L ∧ b + 3 = L ∧ b = a + 24

/-- Source: Lei 62/2007 [corpo] art. 118 n.º 1 (vigor 2026-08-01). The institution must contract external audits from
auditors of recognised merit, besides those ordered by the State. -/
def externalAuditCompliant (contracted recognisedMerit : Bool) : Prop := contracted = true ∧ recognisedMerit = true

/-- A schedule exists iff the mandate lasts between 27 and 54 months. -/
theorem audit_schedule_feasible_iff (L : Nat) : (∃ a b, auditScheduleOk L a b) ↔ 27 ≤ L ∧ L ≤ 54 := by
  unfold auditScheduleOk
  constructor
  · rintro ⟨a, b, h1, h2, h3⟩; omega
  · intro h; exact ⟨L - 27, L - 3, by omega, by omega, by omega⟩

/-- For a four-year mandate the schedule is forced: audits in month 21 and month 45. -/
theorem audit_schedule_four_years (a b : Nat) (h : auditScheduleOk 48 a b) : a = 21 ∧ b = 45 := by
  unfold auditScheduleOk at h; omega

/-- The other reading of "reportar-se à primeira metade do mandato": an audit about the first
half, made after month 24. No schedule fits a four-year mandate then. -/
theorem audit_schedule_other_reading (a b : Nat) : ¬ (24 ≤ a ∧ b + 3 = 48 ∧ b = a + 24) := by omega

/-- Successive mandates fit: the second audit of one mandate and the first of the next are 24 months apart. -/
theorem audits_across_mandates (a b : Nat) (h : auditScheduleOk 48 a b) : (48 + a) - b = 24 := by
  unfold auditScheduleOk at h; omega

/-! ## Art. 154 — Medidas preventivas -/

/-- Preventive measures. -/
inductive PreventiveMeasure
  | formalWarning (deadlineDays : Option Nat)
  | suspendCycles
  | suspendTeaching (months : Nat)
  deriving DecidableEq, Repr

/-- Source: Lei 62/2007 [corpo] art. 154 n.º 1 c) (vigor 2026-08-01). Suspension of teaching lasts at most three months. -/
def PreventiveMeasure.valid : PreventiveMeasure → Prop
  | .suspendTeaching m => 0 < m ∧ m ≤ 3
  | _ => True

/-- Source: Lei 62/2007 [corpo] art. 154 n.ºs 1–2 (vigor 2026-08-01). The member of the Government may impose a measure in
case of non-compliance with the law or serious disturbance of operation, after hearing the institution. -/
def mayImpose (breachOrDisturbance heard : Bool) (m : PreventiveMeasure) : Prop :=
  breachOrDisturbance = true ∧ heard = true ∧ m.valid

/-- Without a hearing no measure can be imposed. -/
theorem hearing_required (b : Bool) (m : PreventiveMeasure) : ¬ mayImpose b false m := by
  unfold mayImpose; intro ⟨_, h, _⟩; cases h

/-! ## Art. 164 — Ilícitos em especial -/

/-- Whom the coima is imposed on. -/
inductive Agent
  | collective | natural
  deriving DecidableEq, Repr

/-- The two tiers of art. 164 (n.º 1 and n.º 2). -/
inductive Tier
  | one | two
  deriving DecidableEq, Repr

/-- Source: Lei 62/2007 [corpo] art. 164 n.ºs 1–2 (vigor 2026-08-01). Minimum and maximum coima in cents: tier 1 10 000 to
100 000 € (collective) or 1 000 to 5 000 € (natural); tier 2 2 000 to 20 000 € or 500 to 5 000 €. -/
def frame : Tier → Agent → Cents × Cents
  | .one, .collective => (1000000, 10000000)
  | .one, .natural => (100000, 500000)
  | .two, .collective => (200000, 2000000)
  | .two, .natural => (50000, 500000)

/-- Source: Lei 62/2007 [corpo] art. 164 n.ºs 1–2 (vigor 2026-08-01). The coima lies within the frame. -/
def coimaInFrame (t : Tier) (a : Agent) (x : Cents) : Prop := (frame t a).1 ≤ x ∧ x ≤ (frame t a).2

/-- Offences of n.º 1, a) to i). -/
inductive Offence1
  | franchise | noRecognition | requirementsLost | unitOutsideSeat | schoolWithoutApproval | cycleUnregistered
  | statutesNotHomologated | organsComposition | reportNotPublished
  deriving DecidableEq, Repr

/-- Offences of n.º 2, a) to g). -/
inductive Offence2
  | unregisteredOrReservedName | conflictOfInterest | refusesExternalEvaluation | obstructsInspection
  | obstructsStateSupervision | infoNotPublic | falseInformation
  deriving DecidableEq, Repr

/-- Source: Lei 62/2007 [corpo] art. 164 n.º 1 b) (vigor 2026-08-01). Operating "sem o prévio
reconhecimento de interesse público". Statutes not yet registered do not matter here. -/
def offence1b (operating recognised : Bool) : Prop := operating = true ∧ recognised = false

/-- A recognised establishment that operates before its statutes are registered performs null
academic acts (art. 33 n.º 4) but does not commit offence b). -/
theorem unregistered_statutes_null_acts_no_offence :
    academicActsNull true true false ∧ ¬ offence1b true true := by
  unfold academicActsNull operatesUnlawfully offence1b
  decide

/-- Source: Lei 62/2007 [corpo] art. 164 n.º 2 a) (vigor 2026-08-01). Use of a name not
registered, or of a reserved name by an entity that is not a higher-education institution.
Reading: "uma instituição de outra natureza" may also be another kind of higher-education
institution, such as a polytechnic that calls itself "Universidade"; that case is left out. -/
def offence2a (d : Denomination) : Prop := ¬ d.mayBeUsed ∨ (d.usesReservedTerm = true ∧ d.ownerIsHEIOrUnit = false)

/-- Source: Lei 62/2007 [corpo] art. 164 n.º 3 (vigor 2026-08-01). Attempt and negligence are punishable. -/
def punishable (consummated attempt negligent : Bool) : Prop := consummated = true ∨ attempt = true ∨ negligent = true

/-- All four frames are well formed: positive and ordered. -/
theorem frames_wellformed : ∀ t a, 0 < (frame t a).1 ∧ (frame t a).1 ≤ (frame t a).2 := by
  intro t a; cases t <;> cases a <;> simp [frame]

/-- Within each tier the collective frame is higher than the natural one at both ends. -/
theorem collective_above_natural : ∀ t, (frame t .natural).1 < (frame t .collective).1 ∧
    (frame t .natural).2 < (frame t .collective).2 := by
  intro t; cases t <;> simp [frame]

/-- For each agent, tier 1 is at least tier 2 at both ends. -/
theorem tier_monotone : ∀ a, (frame .two a).1 ≤ (frame .one a).1 ∧ (frame .two a).2 ≤ (frame .one a).2 := by
  intro a; cases a <;> simp [frame]

/-- For individuals, the ceiling does not distinguish the tiers: both top out at 5 000 €. Only the floor differs. -/
theorem natural_ceiling_same : (frame .one .natural).2 = (frame .two .natural).2 := rfl

/-- The tier 2 collective frame overlaps the tier 1 natural one (2 000 to 5 000 €): a fine of 3 000 € may be imposed
on a company for a minor offence or on a person for a major one. -/
theorem overlap_tier2_collective_tier1_natural :
    ∃ x, coimaInFrame .two .collective x ∧ coimaInFrame .one .natural x := ⟨300000, by unfold coimaInFrame frame; decide, by unfold coimaInFrame frame; decide⟩

/-- A company's minimum for a major offence exceeds any individual's maximum in either tier. -/
theorem tier1_collective_floor_above_all_natural (t : Tier) :
    (frame t .natural).2 < (frame .one .collective).1 := by
  cases t <;> simp [frame]

/-! ## Art. 166 — Sanções acessórias -/

/-- Accessory sanctions. -/
inductive Accessory
  | revokeRecognition | loseSubsidies | seizure
  deriving DecidableEq, Repr

/-- Source: Lei 62/2007 [corpo] art. 166 (vigor 1900-01-01). Accessory sanctions may be applied only together with a
coima of art. 164. -/
def accessoryMayApply (coimaImposed : Bool) (_ : Accessory) : Prop := coimaImposed = true

/-- Without a coima no accessory sanction is available. -/
theorem no_accessory_without_coima (s : Accessory) : ¬ accessoryMayApply false s := by
  unfold accessoryMayApply; intro h; cases h

/-! ## Arts. 174, 175, 178 — Transitional rules -/

/-- Source: Lei 62/2007 [corpo] art. 174 n.º 1 (vigor 1900-01-01). New organs are elected or designated within four months
after publication of the new statutes.
Source: DL 47344/1966 [anexo] art. 279 c) and e) (vigor 1900-01-01): the end of the period. -/
def newOrgansDeadline (C : Cal) (statutesPublished : Date) : Date :=
  Date.ofDays (roll (ccOpen C) (addMonths statutesPublished 4).toDays)

/-- Statutes of 14 October 2026: 14 February 2027 is a Sunday, and the last day is the 15th. -/
example : newOrgansDeadline pt ⟨2026, 10, 14⟩ = ⟨2027, 2, 15⟩ := by decide +kernel

/-- Source: Lei 62/2007 [corpo] art. 174 n.º 2 (vigor 1900-01-01). Holders whose mandate ends after the statutes are
published stay in office until the new organs take office. `takeOffice` is the date the new organs take office. -/
def incumbentStillInOffice (statutesPublished mandateEnd takeOffice today : Date) : Prop :=
  statutesPublished < mandateEnd ∧ today ≤ takeOffice

/-- Source: Lei 62/2007 [corpo] art. 174 n.º 4 (vigor 1900-01-01). A holder who could not run for another consecutive term
under earlier laws or statutes, having exceeded the number of consecutive terms, may not run under this law. -/
def mayRunAgain (exceededOldLimit : Bool) : Prop := exceededOldLimit = false

/-- Source: Lei 62/2007 [corpo] art. 174 n.º 5 (vigor 1900-01-01). A holder of an office that becomes incompatible may
finish the mandate, but not beyond four years from the law's entry into force. -/
def incompatibleMandateEnd (mandateEnd entryIntoForce : Date) : Date :=
  if mandateEnd ≤ addMonths entryIntoForce 48 then mandateEnd else addMonths entryIntoForce 48

/-- Source: Lei 62/2007 [corpo] art. 174 n.º 3 (vigor 1900-01-01). Rectors, presidents and heads of units whose mandates
had not ended may complete them, with the status and powers of the new law. -/
def mayCompleteMandate (mandateEnded : Bool) : Prop := mandateEnded = false

/-- Source: Lei 62/2007 [corpo] art. 175 (vigor 1900-01-01). Publication date of the Lei (DR 174, Série I, 2007-09-10). -/
def publicationDate : Date := ⟨2007, 9, 10⟩

/-- Source: Lei 62/2007 [corpo] art. 175 (vigor 1900-01-01). The inventory of real estate, and of State property assigned,
had to be updated within 18 months after publication. -/
def inventoryDeadline : Date := addMonths publicationDate 18

/-- Source: Lei 62/2007 [corpo] art. 178 n.º 1 (vigor 1900-01-01). Until the teaching-career statutes are amended, the
weekly teaching-hours limit referred to in art. 51 n.º 1 is six hours (`permanent` is the value after amendment). -/
def weeklyHoursLimit (careerStatutesAmended : Bool) (permanent : Nat) : Nat :=
  if careerStatutesAmended then permanent else 6

/-- Ranks of the polytechnic career. -/
inductive PolyRank
  | adjunto | coordenador | other
  deriving DecidableEq, Repr

/-- Source: Lei 62/2007 [corpo] art. 178 n.º 2 (vigor 1900-01-01). Until the evaluation of the law's application, and only
for the purposes of the rule on specialists, adjuntos and coordenadores of the polytechnic career recruited by public-test
competition are deemed holders of the title of specialist. -/
def deemedSpecialist (r : PolyRank) (recruitedByPublicTests evaluationDone forSpecialistRule : Bool) : Prop :=
  (r = .adjunto ∨ r = .coordenador) ∧ recruitedByPublicTests = true ∧ evaluationDone = false ∧ forSpecialistRule = true

/-- Source: Lei 62/2007 [corpo] art. 178 n.º 3 (vigor 1900-01-01). The scope clause does not exclude artistic and
distance-learning institutions, to which the law applies except what is incompatible with their specificity. -/
def appliesToArtisticAndDistance (incompatibleWithSpecificity : Bool) : Prop := incompatibleWithSpecificity = false

/-- The inventory deadline of art. 175 is 10 March 2009, a Tuesday, so the end does not move. -/
theorem inventory_deadline_value : inventoryDeadline = ⟨2009, 3, 10⟩ := by
  unfold inventoryDeadline publicationDate addMonths; decide

/-- Until the statutes are amended the limit is six hours, whatever the permanent one is. -/
theorem transitional_limit_six (p : Nat) : weeklyHoursLimit false p = 6 := rfl

end Law.Acts.Lei_62_2007.P001
