import Law.Common

/-!
# Lei n.º 32/2007 (regime jurídico das associações humanitárias de bombeiros) — batch 007

Articles formalized (context `corpo`): 12 (deliberations of the organs, secret ballot, minutes), 16 (convocation of
the general assembly, off-agenda deliberations, cure of irregularities), 17 (quorum and qualified majorities),
18 (conflict-of-interest voting ban and annulability), 21 (quorum of the administration and supervisory organs,
vacancies, extraordinary elections), 27 (when extinction takes effect, standing to seek judicial extinction),
35 (180-day deadline for the labour-regime diploma), 39 (acceptance of inheritances above 20 × RMMG),
51 (two-year deadline to adapt statutes).
Triaged: none (the triage file is empty).

## Modelling choices and readings
* Art. 12 n.º 1 "maioria de votos dos titulares presentes" has two readings: majority of the votes cast (abstentions
  ignored, `passesVotesCast`) or more than half of the members present (`passesPresent`). They differ exactly when
  there are abstentions (`art12_readings_differ`, `art12_readings_agree_without_abstention`). The casting vote
  ("voto de qualidade em caso de empate") is applied only under the votes-cast reading, where a tie is
  `favour = against`. "Salvo disposição legal ou estatutária em contrário" is a `Bool` input (`otherRule`): when
  set, the default rule is not applied and the result is left to the caller (`none`).
* Art. 16 n.º 1: "antecedência mínima de oito dias" is read as at least 8 calendar days between dispatch of the
  notice and the meeting (`Date.toDays` difference ≥ 8). Whether another form is "legal e estatutariamente
  admissível" is a `Bool` input.
* Art. 17: counts are natural numbers; "metade" is `2·present ≥ members`; "três quartos" is `4·favour ≥ 3·base`.
  N.º 4 (statutes may require more) is a statutory threshold in the same form that is taken as the maximum with
  the legal one. N.º 1 applies only to the first convocation; the statute sets no quorum for a second one.
* Art. 18 n.º 2: "essencial à existência da maioria necessária" is read as: removing the impeded members' favourable
  votes, the required majority (computed on the same base) is no longer reached.
* Art. 21 n.º 1 "maioria dos seus titulares" is read as more than half of the seats of the organ.
  N.º 4 is encoded as: after substitutes have been called (n.º 2), the filled seats cannot reach the quorum.
* Art. 27 n.º 1: the AG decision counts if taken no later than 30 days after the date on which the statutory cause
  should operate (last day included). The 30-day count uses calendar days (`Date.addDays`).
* Art. 35: the deadline runs from the original publication date in the DB header (DR 2007-08-13); it binds the
  legislator and is encoded only as the date.
* Art. 39: RMMG is a parameter (cents); "superior" is strict.
* Art. 51: the entry-into-force date is not in this batch, so it is an input; "dois anos" uses `addYears`
  (same month/day, clamped to month end).

## Findings
None.

## Left out
Art. 12 n.º 2 is encoded as a requirement on the ballot type; n.º 3 as a signature requirement on the minutes.
Art. 27 n.º 2 encodes only standing, not the judicial grounds (art. 26 n.º 2 is outside this batch).
-/

namespace Law.Acts.Lei_32_2007.P007

open Law

/-! ## Calendar helpers -/

/-- Same month and day `n` years later; if that day does not exist, the last day of that month. -/
def addYears (t : Date) (n : Nat) : Date :=
  ⟨t.y + n, t.m, min t.d (Date.daysInMonth (t.y + n) t.m)⟩

/-! ## Art. 12 — deliberations of the organs -/

/-- A vote in an organ: counts of members present, in favour, against (the rest abstain), and the president's vote
(`true` = in favour). -/
structure Vote where
  present : Nat
  favour : Nat
  against : Nat
  presidentFavour : Bool
  deriving Repr

/-- Source: Lei 32/2007 [corpo] art. 12 n.º 1 (vigor 1900-01-01). Reading A: majority of votes cast, president's
casting vote on a tie. -/
def passesVotesCast (v : Vote) : Bool :=
  if v.favour > v.against then true
  else if v.favour = v.against then v.presidentFavour
  else false

/-- Source: Lei 32/2007 [corpo] art. 12 n.º 1 (vigor 1900-01-01). Reading B: more than half of the members present. -/
def passesPresent (v : Vote) : Bool := decide (2 * v.favour > v.present)

/-- Source: Lei 32/2007 [corpo] art. 12 n.º 1 (vigor 1900-01-01). Default rule unless a legal or statutory rule
provides otherwise (`otherRule`), in which case the outcome is left to that rule (`none`). -/
def art12Outcome (otherRule : Bool) (v : Vote) : Option Bool :=
  if otherRule then none else some (passesVotesCast v)

/-- With abstentions the two readings of "maioria de votos dos titulares presentes" diverge. -/
theorem art12_readings_differ :
    passesVotesCast ⟨5, 2, 1, false⟩ = true ∧ passesPresent ⟨5, 2, 1, false⟩ = false := by decide

/-- Without abstentions, and with no tie, the two readings agree. -/
theorem art12_readings_agree_without_abstention (v : Vote)
    (h : v.favour + v.against = v.present) (ht : v.favour ≠ v.against) :
    passesVotesCast v = passesPresent v := by
  unfold passesVotesCast passesPresent
  by_cases h1 : v.favour > v.against
  · simp [h1]; omega
  · simp [h1, ht]; omega

/-- The casting vote decides only on a tie: otherwise the president's vote does not change the outcome. -/
theorem art12_casting_vote_only_on_tie (p f a : Nat) (h : f ≠ a) :
    passesVotesCast ⟨p, f, a, true⟩ = passesVotesCast ⟨p, f, a, false⟩ := by
  simp [passesVotesCast, h]

/-- Subject of a deliberation, for the ballot rule. -/
inductive Subject | electionOfOrgans | personalMatter | other
  deriving DecidableEq, Repr

/-- Source: Lei 32/2007 [corpo] art. 12 n.º 2 (vigor 1900-01-01). Secret ballot is mandatory for elections of the
organs and personal matters of their holders, and for any other case the statutes add. -/
def secretBallotRequired (s : Subject) (statutesRequire : Bool) : Bool :=
  s != .other || statutesRequire

/-- Source: Lei 32/2007 [corpo] art. 12 n.º 3 (vigor 1900-01-01). Minutes are always drawn up; they must be signed
by all members present, or, for general-assembly meetings, by the members of the mesa. -/
def minutesProperlySigned (isGeneralAssembly : Bool) (allPresentSigned mesaSigned drawnUp : Bool) : Bool :=
  drawnUp && (if isGeneralAssembly then mesaSigned else allPresentSigned)

/-! ## Art. 16 — convocation of the general assembly -/

/-- A convocation notice. -/
structure Notice where
  postalToEach : Bool        -- aviso postal expedido para cada associado
  otherAdmissibleForm : Bool -- outra forma legal e estatutariamente admissível
  sent : Date
  meeting : Date
  statesDay : Bool
  statesTime : Bool
  statesPlace : Bool
  statesAgenda : Bool

/-- Source: Lei 32/2007 [corpo] art. 16 n.º 1 (vigor 1900-01-01). Regular convocation: admissible form, at least
8 days' notice, and the notice states day, time, place and agenda. -/
def regularConvocation (n : Notice) : Bool :=
  (n.postalToEach || n.otherAdmissibleForm) &&
  decide (n.sent.toDays + 8 ≤ n.meeting.toDays) &&
  n.statesDay && n.statesTime && n.statesPlace && n.statesAgenda

/-- Attendance facts of a meeting. -/
structure Attendance where
  allAttend : Bool          -- todos os associados comparecem
  allAgreeAddition : Bool   -- todos concordam com o aditamento
  someoneOpposes : Bool     -- algum se opõe à realização da assembleia

/-- Source: Lei 32/2007 [corpo] art. 16 n.º 3 (vigor 1900-01-01). Convocation irregularities are cured when all
associates attend and none opposes holding the meeting. -/
def convocationCured (a : Attendance) : Bool := a.allAttend && !a.someoneOpposes

/-- Source: Lei 32/2007 [corpo] art. 16 n.º 2 (vigor 1900-01-01). A deliberation on matter outside the agenda is
annullable unless all associates attend and agree to the addition. -/
def offAgendaAnnullable (onAgenda : Bool) (a : Attendance) : Bool :=
  !onAgenda && !(a.allAttend && a.allAgreeAddition)

/-- Without full attendance, an off-agenda deliberation is always annullable and an irregular convocation is never
cured. -/
theorem art16_partial_attendance (a : Attendance) (h : a.allAttend = false) :
    offAgendaAnnullable false a = true ∧ convocationCured a = false := by
  simp [offAgendaAnnullable, convocationCured, h]

/-- Seven days' notice is short by one day. -/
example : regularConvocation ⟨true, false, ⟨2024, 3, 1⟩, ⟨2024, 3, 8⟩, true, true, true, true⟩ = false := by decide
example : regularConvocation ⟨true, false, ⟨2024, 3, 1⟩, ⟨2024, 3, 9⟩, true, true, true, true⟩ = true := by decide

/-! ## Art. 17 — quorum and majorities in the general assembly -/

/-- Source: Lei 32/2007 [corpo] art. 17 n.º 1 (vigor 1900-01-01). In first convocation the assembly may deliberate
only with at least half of the associates present; no quorum is set for a later convocation. -/
def quorumOk (firstCall : Bool) (members present : Nat) : Bool :=
  !firstCall || decide (members ≤ 2 * present)

/-- A threshold `num/den` of a base: `favour · den ≥ num · base`. -/
def meets (favour base num den : Nat) : Bool := decide (num * base ≤ den * favour)

/-- Kind of general-assembly deliberation. -/
inductive AGMatter | statutesAmendment | dissolution | ordinary
  deriving DecidableEq, Repr

/-- Source: Lei 32/2007 [corpo] art. 17 n.º 2, 3, 4 (vigor 1900-01-01). Approval of a qualified deliberation:
amendment of statutes needs 3/4 of the associates present, dissolution 3/4 of all associates; the statutes may
require more (`statNum/statDen`, applied on the same base). Ordinary matters follow art. 12 (`none`). -/
def qualifiedApproved (m : AGMatter) (members present favour : Nat) (statNum statDen : Nat) : Option Bool :=
  match m with
  | .statutesAmendment => some (meets favour present 3 4 && meets favour present statNum statDen)
  | .dissolution => some (meets favour members 3 4 && meets favour members statNum statDen)
  | .ordinary => none

/-- A dissolution vote that meets art. 17 n.º 3 necessarily has the first-call quorum of n.º 1. -/
theorem art17_dissolution_implies_quorum (members present favour : Nat) (hf : favour ≤ present)
    (h : meets favour members 3 4 = true) : quorumOk true members present = true := by
  simp [meets, quorumOk] at *; omega

/-- On a second convocation the statutes can be amended by a single associate if only one attends
(art. 17 sets no quorum outside the first convocation). -/
theorem art17_second_call_amendment_by_one (members : Nat) :
    quorumOk false members 1 = true ∧ qualifiedApproved .statutesAmendment members 1 1 0 1 = some true := by
  simp [quorumOk, qualifiedApproved, meets]

/-! ## Art. 18 — conflict of interest -/

/-- Source: Lei 32/2007 [corpo] art. 18 n.º 1 (vigor 1900-01-01). An associate may not vote (himself or as proxy)
where the association's interest conflicts with his own, his spouse's, ascendants' or descendants'. -/
def mayVote (conflictSelf conflictSpouse conflictAscendant conflictDescendant : Bool) : Bool :=
  !(conflictSelf || conflictSpouse || conflictAscendant || conflictDescendant)

/-- Source: Lei 32/2007 [corpo] art. 18 n.º 2 (vigor 1900-01-01). A deliberation is annullable if, without the
impeded associates' favourable votes, the required majority (`required favour`) is no longer reached. -/
def art18Annullable (required : Nat → Bool) (favour impededFavour : Nat) : Bool :=
  required favour && !required (favour - impededFavour)

/-- If the impeded associates did not vote in favour, the deliberation is never annullable under n.º 2. -/
theorem art18_no_impeded_votes (required : Nat → Bool) (favour : Nat) :
    art18Annullable required favour 0 = false := by
  simp [art18Annullable]

/-! ## Art. 21 — administration and supervisory organs -/

/-- Source: Lei 32/2007 [corpo] art. 21 n.º 1 (vigor 1900-01-01). These organs deliberate only with a majority of
their holders present. -/
def organQuorum (seats present : Nat) : Bool := decide (seats < 2 * present)

/-- Source: Lei 32/2007 [corpo] art. 21 n.º 2 (vigor 1900-01-01). Absent a statutory rule, a vacancy is filled by
the first substitute elected, if there is one. Returns the number of seats filled after substitution. -/
def filledAfterSubstitution (statutesProvide : Bool) (seats vacancies substitutes : Nat) : Option Nat :=
  if statutesProvide then none else some (seats - vacancies + min vacancies substitutes)

/-- Source: Lei 32/2007 [corpo] art. 21 n.º 3 (vigor 1900-01-01). The substitute only completes the term: his term
ends when the original holder's would. -/
def substituteTermEnd (originalTermEnd : Date) : Date := originalTermEnd

/-- Source: Lei 32/2007 [corpo] art. 21 n.º 4 (vigor 1900-01-01). Extraordinary elections for the organ are
required when vacancies that cannot be filled leave it unable to reach the quorum. -/
def extraordinaryElections (seats filled : Nat) : Bool := !organQuorum seats filled

/-- Under the default substitution rule, elections are required exactly when the unfilled vacancies are at least
half the seats. -/
theorem art21_elections_iff (seats vacancies substitutes : Nat) (hv : vacancies ≤ seats) :
    extraordinaryElections seats (seats - vacancies + min vacancies substitutes) = true ↔
      seats ≤ 2 * (vacancies - min vacancies substitutes) := by
  simp [extraordinaryElections, organQuorum]; omega

/-! ## Art. 27 — when extinction takes effect -/

/-- Extinction causes of art. 26 n.º 1 (read from the DB, outside this batch). -/
inductive Cause | agDeliberation | statutoryCause | allMembersGone | insolvency
  deriving DecidableEq, Repr

/-- Source: Lei 32/2007 [corpo] art. 27 n.º 1 (vigor 1900-01-01). For a statutory cause (art. 26 n.º 1 b)), the
association is extinct on `t` only if more than 30 days have passed since the date it should operate and the
general assembly did not, within those 30 days, decide extension or amendment of the statutes. -/
def statutoryExtinct (causeDate : Date) (agDecision : Option Date) (t : Date) : Bool :=
  let limit := causeDate.addDays 30
  decide (limit.toDays < t.toDays) &&
  (match agDecision with
   | some d => !decide (d.toDays ≤ limit.toDays)
   | none => true)

/-- A timely AG decision prevents the statutory extinction forever. -/
theorem art27_timely_decision_blocks (c d t : Date) (h : d.toDays ≤ (c.addDays 30).toDays) :
    statutoryExtinct c (some d) t = false := by
  simp [statutoryExtinct, h]

/-- Who asks for judicial extinction. -/
inductive Applicant | ministerioPublico | interested | other
  deriving DecidableEq, Repr

/-- Source: Lei 32/2007 [corpo] art. 27 n.º 2 (vigor 1900-01-01). In the cases of art. 26 n.º 2, judicial
extinction may be requested by the Ministério Público or any interested party. -/
def hasStanding (a : Applicant) : Bool := a != .other

/-- Source: Lei 32/2007 [corpo] art. 27 n.º 3 (vigor 1900-01-01). Extinction by insolvency results from the
declaration itself: the association is extinct from the declaration date. -/
def insolvencyExtinct (declaration t : Date) : Bool := decide (declaration.toDays ≤ t.toDays)

/-! ## Art. 35 — labour regime diploma -/

/-- Original publication date (DR n.º 155/2007, 2007-08-13). -/
def publication : Date := ⟨2007, 8, 13⟩

/-- Source: Lei 32/2007 [corpo] art. 35 (vigor 1900-01-01). The labour-contract regime for paid command and active
staff was to be published within 180 days of the law's publication. -/
def labourDiplomaDeadline : Date := publication.addDays 180

/-- Source: Lei 32/2007 [corpo] art. 35 (vigor 1900-01-01). A diploma published on `d` meets the deadline. -/
def labourDiplomaOnTime (d : Date) : Bool := decide (d.toDays ≤ labourDiplomaDeadline.toDays)

/-- The 180-day deadline falls on 2008-02-09. -/
theorem art35_deadline : labourDiplomaDeadline = ⟨2008, 2, 9⟩ := by decide +kernel

/-! ## Art. 39 — inheritances -/

/-- Source: Lei 32/2007 [corpo] art. 39 (vigor 1900-01-01). An inheritance worth more than 20 × RMMG may be
accepted only "a benefício de inventário". -/
def inventoryRequired (value rmmg : Cents) : Bool := decide (value > 20 * rmmg)

/-- Source: Lei 32/2007 [corpo] art. 39 (vigor 1900-01-01). Lawful acceptance. -/
def acceptanceLawful (value rmmg : Cents) (withInventory : Bool) : Bool :=
  !inventoryRequired value rmmg || withInventory

/-- Exactly 20 × RMMG may still be accepted purely. -/
theorem art39_threshold_inclusive (rmmg : Cents) : acceptanceLawful (20 * rmmg) rmmg false = true := by
  simp [acceptanceLawful, inventoryRequired]

/-! ## Art. 51 — transitional adaptation of statutes -/

/-- Source: Lei 32/2007 [corpo] art. 51 (vigor 1900-01-01). Associations and federations existing at entry into
force, and the Liga dos Bombeiros Portugueses, must adapt their statutes within two years. Returns whether the
adaptation date is on time (`true` if the entity is not covered). -/
def adaptationOnTime (existedAtEntry isLiga : Bool) (entryIntoForce adapted : Date) : Bool :=
  !(existedAtEntry || isLiga) || decide ((adapted.toDays) ≤ (addYears entryIntoForce 2).toDays)

end Law.Acts.Lei_32_2007.P007
