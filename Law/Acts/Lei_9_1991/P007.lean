import Law.Common
import Law.Majorias.Votes

/-!
# Lei 9/1991 (Estatuto do Provedor de Justiça): designation, mandate, immunities, vacancy, report,
# cooperation, recommendations

## Articles formalized
* 5: designation by the Assembleia da República (2/3 of Deputies present, provided more than the absolute
  majority of Deputies em efetividade de funções), eligibility and reputation of the candidate.
* 6: four-year mandate, at most one re-election, holdover until the successor's posse, designation window
  (30 days before the end of the quadriennium, or 15 days from the first meeting / new session).
* 8: immunities (no civil/criminal liability for acts in functions; detention only with AR authorization except
  flagrante delicto for crimes punishable with more than three years; suspension after definitive accusation;
  suspension while imprisoned).
* 15: exhaustive list of early cessation causes, 30-day designation after vacancy, no retirement age limit.
* 23: annual report by 30 April; participation in parliamentary committees.
* 29: duty of cooperation, its limits (n.º 3), urgent deadline of at least 10 days, crime de desobediência.
* 38: recommendations: 60-day answer, reasoned non-compliance, escalation targets, communication.

## Modelling choices and readings
* Days are day numbers (`Nat`, as from `Date.toDays`); periods are plain calendar days, the statute giving
  no counting rule in these articles. Prison penalties are maximum penalties in months ("superior a três anos"
  = more than 36 months).
* 5 n.º 1 is `Law.Majorias.Votes.qualified`, the same formula as CRP art. 163 h) (read in this session), which
  lists the Provedor among the organs elected that way. The AR eligibility requirements and the "comprovada
  reputação de integridade e independência" are `Bool` inputs.
* 6 n.º 1: "reeleito apenas uma vez" is read as at most two mandates in total (the text does not limit it
  to consecutive mandates).
* 6 n.º 3-4 and 15 n.º 3: whether the AR is dissolved / not in session is an input; the "convocação
  extraordinária" proviso is a flag that makes an earlier election timely.
* 23 n.º 1: the text says "anualmente ... até 30 de abril" without saying which year's activity; we check the
  date in the calendar year in which the report is due.
* 29 n.º 3 limits (segredo de justiça, justified State interest) are `Bool` inputs that remove the breach.

## Findings
* `n3_gap_readings_differ`, `n3_readings_agree_elsewhere`: depends on the reading. By art. 8 n.º 3
  «a Assembleia da República deliberará se o provedor de Justiça deve ou não ser suspenso para
  efeito de seguimento do processo, salvo no caso de crime punível com a pena referida no número
  anterior» (more than three years). N.º 4 only covers imprisonment. For such a crime, after
  definitive accusation and without imprisonment, the article does not say what follows the
  exception:
  - automatic suspension, as CRP art. 157 n.º 4 provides for Deputies («sendo obrigatória a decisão
    de suspensão»);
  - no suspension other than that of n.º 4.
  Each reading gives a rule, and they differ exactly in that case. The defect is that the text does
  not choose: if one of them is taken as what n.º 3 says, there is none.

## Notes (not findings)
* `holdover_unbounded` (art. 6 n.º 2): the 4 + 4 year limit is not a cap on time in office: absent a
  successor's posse the Provedor stays in functions indefinitely. `late_window_after_term` shows that under
  n.º 4 the designation may lawfully fall after the end of the quadriennium, covered by that holdover.
* `officeHolder_no_crime` (art. 29 n.º 5-6): n.º 5 lets the Provedor summon "qualquer titular de órgão sujeito
  ao seu controlo", but the crime de desobediência in n.º 6 only reaches "trabalhador ou representante".
  Probably deliberate (political office-holders); recorded as a note.
* 8 n.º 2 differs from CRP art. 157 n.º 3 for Deputies (no "doloso" qualifier): a different office, not a conflict.

## Left out
* 5 n.º 3 (posse before the President of the AR), 15 n.º 2 (verification under the Regimento), 23 n.º 2
  (annex for the activity of art. 1 n.º 2), 29 n.º 2 detail of collaboration: organisational.
* 46 (180-day mandate to amend Lei 10/78) is triaged as spent.
-/

namespace Law.Acts.Lei_9_1991.P007

open Law Law.Majorias.Votes

/-! ## Art. 5: designation -/

/-- Source: Lei 9/1991 [corpo] art. 5 n.º 1 (vigor 1900-01-01). Vote designating the Provedor: 2/3 of the
Deputies present, provided more than the absolute majority of Deputies em efetividade (`E`), `p` present,
`f` in favour. -/
def designationVotePasses (E p f : Nat) : Prop := qualified E p f

instance (E p f : Nat) : Decidable (designationVotePasses E p f) := by
  unfold designationVotePasses; infer_instance

/-- Candidate facts left to other law (eligibility) or judgment (reputation). -/
structure Candidate where
  /-- meets the requisitos de elegibilidade para a Assembleia da República -/
  eligibleAR : Bool
  /-- "goze de comprovada reputação de integridade e independência" -/
  reputedIntegrity : Bool

/-- Source: Lei 9/1991 [corpo] art. 5 n.ºs 1-2 (vigor 1900-01-01). A valid designation: eligible, reputed
candidate and the qualified vote. -/
def validDesignation (c : Candidate) (E p f : Nat) : Prop :=
  c.eligibleAR = true ∧ c.reputedIntegrity = true ∧ designationVotePasses E p f

/-- With a full chamber of 230, 100 yes out of 150 present meets 2/3 of present but not the proviso. -/
theorem designation_proviso_bites :
    twoThirdsPresent 150 100 ∧ ¬ designationVotePasses 230 150 100 := by
  unfold designationVotePasses qualified twoThirdsPresent absEff; omega

/-! ## Art. 6: mandate -/

/-- Source: Lei 9/1991 [corpo] art. 6 n.º 1 (vigor 1900-01-01). Length of a mandate in years. -/
def mandateYears : Nat := 4

/-- Source: Lei 9/1991 [corpo] art. 6 n.º 1 (vigor 1900-01-01). "podendo ser reeleito apenas uma vez":
a person who has already held `served` mandates may be elected again iff `served < 2`. -/
def mayBeElected (served : Nat) : Bool := served < 2

/-- Maximum time in office by the elected mandates alone: 8 years. -/
theorem max_elected_years : ∀ n, mayBeElected n = true → (n + 1) * mandateYears ≤ 8 := by
  intro n h; unfold mayBeElected at h; unfold mandateYears; have : n < 2 := of_decide_eq_true h; omega

/-- Source: Lei 9/1991 [corpo] art. 6 n.º 2 (vigor 1900-01-01). In functions at day `t`, for a mandate
started at `start` and ending at `termEnd`: during the mandate, and afterwards until the successor's posse
(`none` = no successor has taken office). -/
def inFunctions (start termEnd : Nat) (successorPosse : Option Nat) (t : Nat) : Bool :=
  start ≤ t && (t < termEnd ||
    match successorPosse with
    | none => true
    | some s => t < s)

/-- Note: without a successor's posse, the Provedor stays in functions at every later day. -/
theorem holdover_unbounded (start termEnd t : Nat) (h : start ≤ t) :
    inFunctions start termEnd none t = true := by
  simp [inFunctions, h]

/-- Whether the AR is dissolved or not in session when the designation is due (art. 6 n.º 4). -/
inductive ARState | inSession | dissolvedOrNotInSession
  deriving DecidableEq, Repr

/-- Source: Lei 9/1991 [corpo] art. 6 n.ºs 3-4 (vigor 1900-01-01). Timely designation day `d` for a
quadriennium ending at `termEnd`: in session, within the 30 days before the end; dissolved or not in session,
within 15 days from the first meeting of the new Assembly / start of the new session (`firstMeeting`), or at
any time in an extraordinary convocation for the purpose ("sem prejuízo de convocação extraordinária"). -/
def timelyDesignation (st : ARState) (termEnd firstMeeting d : Nat) (extraordinary : Bool) : Bool :=
  match st with
  | .inSession => termEnd - 30 ≤ d && d ≤ termEnd
  | .dissolvedOrNotInSession => extraordinary || (firstMeeting ≤ d && d ≤ firstMeeting + 15)

/-- Note: when the new Assembly first meets after the end of the quadriennium, every timely designation
under n.º 4 (without extraordinary convocation) falls after that end; n.º 2 covers the gap. -/
theorem late_window_after_term (termEnd firstMeeting d : Nat) (hm : termEnd < firstMeeting)
    (h : timelyDesignation .dissolvedOrNotInSession termEnd firstMeeting d false = true) :
    termEnd < d ∧ inFunctions 0 termEnd none d = true := by
  simp [timelyDesignation, inFunctions] at *; omega

/-! ## Art. 8: immunities -/

/-- Source: Lei 9/1991 [corpo] art. 8 n.º 1 (vigor 1900-01-01). No civil or criminal liability for
recommendations, remarks, opinions or acts in the exercise of functions. -/
def civilCriminalImmune (inExerciseOfFunctions : Bool) : Bool := inExerciseOfFunctions

/-- Source: Lei 9/1991 [corpo] art. 8 n.º 2 (vigor 1900-01-01). Crime punishable with prison of more than
three years (maximum penalty in months). -/
def seriousCrime (maxPrisonMonths : Nat) : Bool := maxPrisonMonths > 36

/-- Source: Lei 9/1991 [corpo] art. 8 n.º 2 (vigor 1900-01-01). Detention or imprisonment is lawful iff the
AR authorized it, or the crime is serious and in flagrante delicto. -/
def mayBeDetained (arAuthorized : Bool) (maxPrisonMonths : Nat) (flagrante : Bool) : Bool :=
  arAuthorized || (seriousCrime maxPrisonMonths && flagrante)

/-- Source: Lei 9/1991 [corpo] art. 8 n.º 3 (vigor 1900-01-01). After definitive accusation, the AR
deliberates on suspension, except for serious crimes. -/
def arDeliberatesSuspension (definitivelyAccused : Bool) (maxPrisonMonths : Nat) : Bool :=
  definitivelyAccused && !seriousCrime maxPrisonMonths

/-- Readings of what follows for a serious crime under art. 8 n.º 3 ("salvo ..."). -/
inductive SuspensionReading
  /-- suspension is automatic (as CRP art. 157 n.º 4 for Deputies) -/
  | automatic
  /-- no suspension (only n.º 4, while imprisoned) -/
  | noSuspension
  deriving DecidableEq, Repr

/-- Source: Lei 9/1991 [corpo] art. 8 n.ºs 3-4 (vigor 1900-01-01). Suspended from functions: while
imprisoned in the hypothesis of n.º 2 (n.º 4); by AR deliberation after definitive accusation for a
non-serious crime (n.º 3); for a serious crime after definitive accusation, according to the reading. -/
def suspended (r : SuspensionReading) (definitivelyAccused : Bool) (maxPrisonMonths : Nat)
    (imprisoned arVotesSuspension : Bool) : Bool :=
  imprisoned ||
  (arDeliberatesSuspension definitivelyAccused maxPrisonMonths && arVotesSuspension) ||
  (definitivelyAccused && seriousCrime maxPrisonMonths && r == .automatic)

/-- **Finding that depends on the reading.** For a definitively accused Provedor, serious crime, not
imprisoned, the exception of art. 8 n.º 3 means automatic suspension or no suspension: each reading
gives a rule, and the text does not say which. -/
theorem n3_gap_readings_differ (v : Bool) :
    suspended .automatic true 48 false v = true ∧ suspended .noSuspension true 48 false v = false := by
  cases v <;> decide

/-- ... and they agree in every other case. -/
theorem n3_readings_agree_elsewhere (acc : Bool) (m : Nat) (imp v : Bool)
    (h : ¬ (acc = true ∧ seriousCrime m = true ∧ imp = false)) :
    suspended .automatic acc m imp v = suspended .noSuspension acc m imp v := by
  cases acc <;> cases imp <;> cases hs : seriousCrime m <;>
    simp_all [suspended, arDeliberatesSuspension]

/-- For a serious crime caught in flagrante the AR has no say at all: neither on detention nor on
suspension. -/
theorem serious_flagrante_no_ar_role (m : Nat) (hm : m > 36) (acc : Bool) :
    mayBeDetained false m true = true ∧ arDeliberatesSuspension acc m = false := by
  simp [mayBeDetained, arDeliberatesSuspension, seriousCrime, hm]

/-! ## Art. 15: vacancy -/

/-- Possible grounds for ending functions before the end of the quadriennium. -/
inductive CessationCause
  | death | permanentPhysicalIncapacity | lossOfEligibility | supervenientIncompatibility | resignation
  /-- retirement / age limit (n.º 4) -/
  | ageLimit
  /-- any other ground -/
  | other
  deriving DecidableEq, Repr

/-- Source: Lei 9/1991 [corpo] art. 15 n.ºs 1 e 4 (vigor 1900-01-01). Functions cease early only on the
grounds a)-d); the legal retirement age limit does not apply. -/
def ceasesEarly : CessationCause → Bool
  | .death | .permanentPhysicalIncapacity | .lossOfEligibility | .supervenientIncompatibility
  | .resignation => true
  | .ageLimit | .other => false

/-- Source: Lei 9/1991 [corpo] art. 15 n.º 3 (vigor 1900-01-01). Timely designation after a vacancy at day
`v`: within the 30 following days, or under art. 6 n.º 4 when the AR is dissolved or not in session. -/
def timelyVacancyDesignation (st : ARState) (v firstMeeting d : Nat) (extraordinary : Bool) : Bool :=
  match st with
  | .inSession => v ≤ d && d ≤ v + 30
  | .dissolvedOrNotInSession => extraordinary || (firstMeeting ≤ d && d ≤ firstMeeting + 15)

/-! ## Art. 23: report and committees -/

/-- Source: Lei 9/1991 [corpo] art. 23 n.º 1 (vigor 2013-02-23). The annual report due in year `y` is
timely iff sent in `y` no later than 30 April. -/
def reportTimely (y : Nat) (sent : Date) : Bool :=
  sent.y == y && decide (sent ≤ ⟨y, 4, 30⟩)

/-- Source: Lei 9/1991 [corpo] art. 23 n.º 3 (vigor 2013-02-23). The Provedor may take part in the work of
the competent committees when he deems it convenient, and whenever they request his presence. -/
def takesPartInCommittee (provedorDeemsConvenient committeeRequests : Bool) : Bool :=
  provedorDeemsConvenient || committeeRequests

/-! ## Art. 29: duty of cooperation -/

/-- Who fails to cooperate. -/
inductive Subject | worker | representative | officeHolder
  deriving DecidableEq, Repr

/-- Source: Lei 9/1991 [corpo] art. 29 n.º 4 (vigor 2013-02-23). An urgent request's deadline, fixed in
writing, is valid iff it is at least 10 days. -/
def validUrgentDeadline (inWriting : Bool) (days : Nat) : Bool := inWriting && days ≥ 10

/-- Source: Lei 9/1991 [corpo] art. 29 n.ºs 1-3 (vigor 2013-02-23). A refusal of information or
collaboration is a breach unless covered by segredo de justiça or by a duly justified invocation of a
superior State interest (security, defence, international relations). -/
def breachOfCooperation (refused secretoJustica justifiedStateInterest : Bool) : Bool :=
  refused && !secretoJustica && !justifiedStateInterest

/-- Source: Lei 9/1991 [corpo] art. 29 n.º 6 (vigor 2013-02-23). Unjustified breach of the duties of
n.ºs 1, 2, 4 and 5 by a worker or representative is crime de desobediência (besides discipline). -/
def disobedienceCrime (s : Subject) (breach justified : Bool) : Bool :=
  (s == .worker || s == .representative) && breach && !justified

/-- Note: an office-holder summoned under n.º 5 who refuses without justification is outside n.º 6. -/
theorem officeHolder_no_crime (b j : Bool) : disobedienceCrime .officeHolder b j = false := by
  cases b <;> cases j <;> rfl

/-! ## Art. 38: recommendations -/

/-- Source: Lei 9/1991 [corpo] art. 38 n.º 2 (vigor 2013-02-23). The addressee must state its position
within 60 days of receipt. -/
def positionTimely (receipt answer : Nat) : Bool := receipt ≤ answer && answer ≤ receipt + 60

/-- Source: Lei 9/1991 [corpo] art. 38 n.º 3 (vigor 2013-02-23). A position is valid iff it accepts the
recommendation or, rejecting it, is reasoned. -/
def positionValid (accepts reasoned : Bool) : Bool := accepts || reasoned

/-- Bodies the Provedor may turn to. -/
inductive Target | hierarchicalSuperior | supervisingMinister | localDeliberativeAssembly | assembleia
  deriving DecidableEq, Repr

/-- Source: Lei 9/1991 [corpo] art. 38 n.ºs 4-6 (vigor 2013-02-23). Escalation: recommendation not heeded
or collaboration not obtained → hierarchical superior or (`ministerCase`, "sendo caso disso") supervising
minister, and the AR; a local executive organ not heeding → its deliberative assembly. -/
def mayTurnTo (notHeeded noCollaboration ministerCase localExecutive : Bool) : Target → Bool
  | .hierarchicalSuperior => notHeeded || noCollaboration
  | .supervisingMinister => (notHeeded || noCollaboration) && ministerCase
  | .localDeliberativeAssembly => localExecutive && notHeeded
  | .assembleia => notHeeded || noCollaboration

/-- Source: Lei 9/1991 [corpo] art. 38 n.º 7 (vigor 2013-02-23). Recommendations are communicated to the
organs or agents concerned, and to the complainant iff they originate in a complaint. -/
def communicatedToComplainant (fromComplaint : Bool) : Bool := fromComplaint

end Law.Acts.Lei_9_1991.P007
