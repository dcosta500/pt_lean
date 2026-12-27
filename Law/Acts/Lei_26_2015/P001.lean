import Law.Common
import Law.Prazos.Counting
import Law.Prazos.Auxiliares

/-!
# Lei n.º 26/2015 (entidades de gestão coletiva), batch 001

## Formalized (ctx `decreto`)
arts. 5, 11, 12, 20, 23, 24, 26-A, 29, 30, 31, 32, 33, 34, 35, 36, 36-A, 36-B, 39, 40, 41, 42, 43, 44, 46.

## Modelling choices and readings
* Dates are `Law.Date`. "N dias" is counted in calendar days through `daysSince` (day of the event is day 0; the
  statute does not say, so art. 279.º CC is not reproduced). "N dias úteis" uses `addWorkdays` with a calendar
  predicate `isWork` supplied by the caller (holidays are outside the text); the day of the event is excluded.
  "N meses / anos" is `addMonths` / `addYears` (same day, clamped to the end of the month: a reading).
* Money is `Cents`, rates are `Rate` (milli-percent); `5 %` is `5000`.
* Facts left to judgment ("razões objetivas", "suficientemente representativa", "custos justificados", "caráter
  acessório", "efetiva representatividade") are `Bool` inputs.
* Art. 20 n.º 1: read as two alternative incompatibilities (a holding of at least 5 % OR a gerente/administrador role)
  in an entity whose activity is subject to licensing/payment to the CMO; n.º 2 lifts it when the activity is
  accessory or punctual and economically irrelevant (`accessory ∧ ¬relevant`).
* Art. 23 n.º 1: tie with no casting vote cast (chair absent or abstaining) is read as "not approved".
* Art. 30 n.º 5/6: "parecer vinculativo" is read as: the opinion must be favourable. "Dois terços" is read as at
  least two thirds of the votes cast (abstentions are not votes cast).
* Art. 29 n.º 3 a) refers to "alíneas b) a g) do n.º 1" but the DB text of n.º 1 has no alíneas: only the
  non-member access rule is modelled, with a flag for the kind of action.
* Art. 33 n.º 4 / 34 / 35: the "exercício" end is an input date (the statute does not define the financial year).
* Art. 34 n.º 1: prescribed after the last day of the three years from the end of the exercise,
  passed from a Sunday or holiday (Código Civil arts. 279 e) and 296), as it is the holder's right
  to be paid. The other reading: a prescription is a duration, and its end does not pass.
* Art. 36-A n.º 7: the exclusion takes effect at most 90 days after receipt, or, if the CMO defers, at most at the
  end of the exercise (when that is later).
* Art. 43 n.º 3 b): "30 dias da falta de acordo" counted from the end of the 60 days of n.º 2.
* Art. 46 n.º 1: all five conditions are cumulative; d) is revoked and ignored.
* A notice due some months or years before an act is counted back from the act
  (`Law.Prazos.mesesAntes`): the last day is the corresponding one, or the end of that month.

## Findings
None. (`timeline_before_prescription` shows that the information duties of art. 34 n.º 4-5 end before the
prescription of n.º 1; `pending_excludes_unilateral_b` shows arts. 42 n.º 3 and 43 n.º 3 b) never overlap.)

## Left out
Art. 5 n.º 1 is only the founder predicate; art. 11 n.º 7 (fees); art. 12 n.º 4 (appeal); art. 20 n.º 3 requires
facts about the deliberation as inputs; art. 24 n.º 3; art. 26-A n.º 1 (content of annex I, absent from the text);
art. 29 n.º 2, 5, 7; art. 30 n.º 1-4 are only partially modelled; art. 31 n.º 1 a)-c), 5, 7, 8; art. 32 n.º 3-4;
art. 33 n.º 1-3; art. 35 n.º 1, 4, 5; art. 36 n.º 1, 2, 4; art. 36-A n.º 2, 4, 8-10; art. 39 n.º 1-4, 8; art. 41
n.º 1, 3, 9; art. 42 n.º 2 b) details; art. 44 n.º 1, 4, 7-12; art. 46 n.º 2.
-/

namespace Law.Acts.Lei_26_2015.P001

open Law (Cents Rate Date)
open Law.Prazos (mesesAntes passaFim)

/-! ## Calendar helpers -/

/-- `addMonths d k`: the same day `k` months later, clamped to the end of that month. -/
def addMonths (d : Date) (k : Nat) : Date :=
  let total := d.m - 1 + k
  let y := d.y + total / 12
  let m := total % 12 + 1
  ⟨y, m, min d.d (Date.daysInMonth y m)⟩

/-- `k` years later (twelve months each). -/
def addYears (d : Date) (k : Nat) : Date := addMonths d (12 * k)

/-- Calendar days from `a` to `d` (negative if `d` is before `a`). -/
def daysSince (a d : Date) : Int := (d.toDays : Int) - (a.toDays : Int)

/-- The first working day after `d` (searching at most `fuel` days). -/
def nextWorkday (isWork : Date → Bool) (d : Date) : Nat → Date
  | 0 => d
  | fuel + 1 => let n := d.addDays 1; if isWork n then n else nextWorkday isWork n fuel

/-- `n` working days after `d` (the day of `d` itself is not counted). -/
def addWorkdays (isWork : Date → Bool) (d : Date) : Nat → Date
  | 0 => d
  | n + 1 => nextWorkday isWork (addWorkdays isWork d n) 400

/-! ## Art. 5.º — Constituição -/

/-- Legal forms a collective management entity may take. -/
inductive LegalForm | privateAssociation | privateCooperative | other
  deriving DecidableEq, Repr

/-- Source: Lei 26/2015 [decreto] art. 5 n.º 1 (vigor 1900-01-01). Free initiative to create a CMO belongs to the right holders. -/
def mayInitiateCreation (isRightsHolder : Bool) : Bool := isRightsHolder

/-- Source: Lei 26/2015 [decreto] art. 5 n.º 2 (vigor 1900-01-01). Valid constitution: private association or cooperative, with legal personality, non-profit, at least 10 members. -/
def validConstitution (form : LegalForm) (hasLegalPersonality nonProfit : Bool) (members : Nat) : Bool :=
  (form == .privateAssociation || form == .privateCooperative) && hasLegalPersonality && nonProfit && decide (10 ≤ members)

theorem constitution_needs_ten (f : LegalForm) (p n : Bool) (k : Nat) (h : k < 10) :
    validConstitution f p n k = false := by
  simp [validConstitution]; omega

theorem constitution_ten_suffices :
    validConstitution .privateCooperative true true 10 = true := by decide

/-! ## Art. 11.º — Autorização e registo -/

/-- Where the CMO is established. -/
inductive Establishment | constitutedInPortugal | secondaryEstablishment
  deriving DecidableEq, Repr

/-- How the registration is obtained. -/
inductive Route | authorization | priorCommunication
  deriving DecidableEq, Repr

/-- The elements filed with a request. -/
structure RegistrationRequest where
  establishment : Establishment
  statutesComplete : Bool      -- n.º 2 a)
  mandatesIdentified : Bool    -- n.º 2 b)
  proofOfTitle : Bool          -- n.º 3
  titleProvenInHomeState : Bool -- n.º 4

/-- Source: Lei 26/2015 [decreto] art. 11 n.º 1 (vigor 2017-08-24). Exercise requires authorization (with registration) for CMOs constituted in Portugal or with a secondary establishment here; n.º 4 is the exception. -/
def requiresAuthorization (inPortugal secondary : Bool) : Bool := inPortugal || secondary

/-- Source: Lei 26/2015 [decreto] art. 11 n.º 4 (vigor 2017-08-24). A secondary establishment that has proven its title to the home-State authority registers by mere prior communication; everyone else needs authorization. -/
def registrationRoute (r : RegistrationRequest) : Route :=
  match r.establishment with
  | .secondaryEstablishment => if r.titleProvenInHomeState then .priorCommunication else .authorization
  | .constitutedInPortugal => .authorization

/-- Source: Lei 26/2015 [decreto] art. 11 n.º 2 (vigor 2017-08-24). Request by a CMO constituted in Portugal is instructed with the statutes (with the required content) and the identification of the mandates; n.º 3: a foreign CMO with a secondary establishment files proof of its mandate/title. -/
def requestInstructed (r : RegistrationRequest) : Bool :=
  match r.establishment with
  | .constitutedInPortugal => r.statutesComplete && r.mandatesIdentified
  | .secondaryEstablishment => r.proofOfTitle

/-- Source: Lei 26/2015 [decreto] art. 11 n.º 5 (vigor 2017-08-24). Decision deadline: 30 working days after the request. -/
def decisionDeadline (isWork : Date → Bool) (submitted : Date) : Date := addWorkdays isWork submitted 30

/-- Source: Lei 26/2015 [decreto] art. 11 n.º 5 (vigor 2017-08-24). Tacit approval (for requests under n.º 2 and 3) when no decision was taken by the deadline (`decidedOn = none`: none until `asOf`). -/
def tacitApproval (isWork : Date → Bool) (route : Route) (submitted asOf : Date) (decidedOn : Option Date) : Bool :=
  let dl := decisionDeadline isWork submitted
  route == .authorization && decide (dl < asOf) &&
    (match decidedOn with | none => true | some d => decide (dl < d))

theorem no_tacit_if_decided_in_time (isWork : Date → Bool) (route : Route) (s a d : Date)
    (h : d ≤ decisionDeadline isWork s) : tacitApproval isWork route s a (some d) = false := by
  have : ¬ (decisionDeadline isWork s < d) := fun h2 => by
    have h1 : d.key ≤ (decisionDeadline isWork s).key := h
    have h3 : (decisionDeadline isWork s).key < d.key := h2
    omega
  simp [tacitApproval, this]

theorem no_tacit_for_communication (isWork : Date → Bool) (s a : Date) (d : Option Date) :
    tacitApproval isWork .priorCommunication s a d = false := by
  simp [tacitApproval]

/-- Source: Lei 26/2015 [decreto] art. 11 n.º 6 (vigor 2017-08-24). On a false declaration IGAC may reject the request (any route) or cancel a registration made by communication (n.º 4): returns (may reject, may cancel). -/
def falsityConsequences (route : Route) (declarationFalse : Bool) : Bool × Bool :=
  (declarationFalse, declarationFalse && route == .priorCommunication)

/-! ## Art. 12.º — Indeferimento e revogação -/

/-- Source: Lei 26/2015 [decreto] art. 12 n.º 1 (vigor 1900-01-01). Request liminarily rejected without proof of payment of the fee (it may be renewed). -/
def liminarilyRejected (feeProofAttached : Bool) : Bool := !feeProofAttached

/-- Source: Lei 26/2015 [decreto] art. 12 n.º 2 (vigor 1900-01-01). Request also rejected when the statutes do not comply with the law. -/
def rejectedForStatutes (statutesComply : Bool) : Bool := !statutesComply

/-- Source: Lei 26/2015 [decreto] art. 12 n.º 3 (vigor 1900-01-01). Refusal must be reasoned and notified within 10 working days (counted from the refusal decision: a reading). -/
def refusalNotificationDeadline (isWork : Date → Bool) (refusalDate : Date) : Date := addWorkdays isWork refusalDate 10

/-- Source: Lei 26/2015 [decreto] art. 12 n.º 3 (vigor 1900-01-01). A refusal is valid only if reasoned and notified by the deadline. -/
def refusalValid (isWork : Date → Bool) (reasoned : Bool) (refusalDate notifiedOn : Date) : Bool :=
  reasoned && decide (notifiedOn ≤ refusalNotificationDeadline isWork refusalDate)

/-- Source: Lei 26/2015 [decreto] art. 12 n.º 5 (vigor 1900-01-01). A granted authorization may be revoked when the n.º 2 ground (non-compliant statutes) arises afterwards. -/
def mayRevokeAuthorization (granted statutesNowNonCompliant : Bool) : Bool := granted && statutesNowNonCompliant

/-! ## Art. 20.º — Incompatibilidades e impedimentos -/

/-- Source: Lei 26/2015 [decreto] art. 20 n.º 2 (vigor 2017-08-24). The exception: activity accessory or punctual and without relevant economic expression. -/
def activityExempt (accessoryOrPunctual economicallyRelevant : Bool) : Bool := accessoryOrPunctual && !economicallyRelevant

/-- Source: Lei 26/2015 [decreto] art. 20 n.º 1 (vigor 2017-08-24). A board member is incompatible with holding at least 5 % (5000 milli-percent) of capital, or acting as gerente/administrador, of an entity whose activity is subject to licensing/payment to the CMO, unless n.º 2 applies. -/
def incompatible (holdsBoardOffice : Bool) (holding : Rate) (isManagerOrAdmin entitySubject accessoryOrPunctual economicallyRelevant : Bool) : Bool :=
  holdsBoardOffice && entitySubject && !activityExempt accessoryOrPunctual economicallyRelevant &&
    (decide (5000 ≤ holding) || isManagerOrAdmin)

theorem incompatibility_cliff_at_5_percent :
    incompatible true 5000 false true false false = true ∧ incompatible true 4999 false true false false = false := by decide

theorem exemption_overrides (h : Rate) (m : Bool) :
    incompatible true h m true true false = false := by simp [incompatible, activityExempt]

/-- Line of kinship. -/
inductive Line | direct | collateral
  deriving DecidableEq, Repr

/-- Relationship between a member of a corporate body and the person whose interests are affected. -/
inductive Relation
  | spouseOrDeFacto
  | relativeOrInLaw (line : Line) (degree : Nat)
  | other

/-- Source: Lei 26/2015 [decreto] art. 20 n.º 3 b) (vigor 2017-08-24). Spouse, de facto partner, relative or in-law up to 2nd degree direct line or 3rd degree collateral. -/
def relationCovered : Relation → Bool
  | .spouseOrDeFacto => true
  | .relativeOrInLaw .direct n => decide (n ≤ 2)
  | .relativeOrInLaw .collateral n => decide (n ≤ 3)
  | .other => false

/-- Source: Lei 26/2015 [decreto] art. 20 n.º 3 (vigor 2017-08-24). A member is barred from a deliberation that may affect his own interests (a), those of a covered relation (b) or of an entity where he works or sits on the bodies (c). -/
def impeded (ownInterest : Bool) (relationsAffected : List Relation) (connectedEntityAffected : Bool) : Bool :=
  ownInterest || relationsAffected.any relationCovered || connectedEntityAffected

/-- Source: Lei 26/2015 [decreto] art. 20 n.º 4 (vigor 2017-08-24). In a collegial body the impeded member's votes do not count for the deliberative quorum. -/
def quorumVotes (presentVotes impededVotes : Nat) : Nat := presentVotes - impededVotes

theorem collateral_fourth_degree_not_covered : relationCovered (.relativeOrInLaw .collateral 4) = false := by decide
theorem direct_third_degree_not_covered : relationCovered (.relativeOrInLaw .direct 3) = false := by decide

/-! ## Art. 23.º — Funcionamento dos órgãos -/

/-- Source: Lei 26/2015 [decreto] art. 23 n.º 1 (vigor 2017-08-24). Default rule: majority of votes cast by those present; on a tie the chair's casting vote (`chairVote`: some true = for, some false = against, none = no vote) decides. -/
def approvedByDefaultRule (favor against : Nat) (chairVote : Option Bool) : Bool :=
  decide (against < favor) || (decide (favor = against) && chairVote == some true)

theorem tie_decided_by_chair (n : Nat) :
    approvedByDefaultRule n n (some true) = true ∧ approvedByDefaultRule n n (some false) = false := by
  simp [approvedByDefaultRule]

theorem chair_irrelevant_off_tie (f a : Nat) (h : f ≠ a) (c c' : Option Bool) :
    approvedByDefaultRule f a c = approvedByDefaultRule f a c' := by
  simp [approvedByDefaultRule, h]

/-- Source: Lei 26/2015 [decreto] art. 23 n.º 2 (vigor 2017-08-24). Elections of corporate bodies and matters personal to members are decided by secret ballot. -/
def requiresSecretBallot (election personalMatter : Bool) : Bool := election || personalMatter

/-- Source: Lei 26/2015 [decreto] art. 23 n.º 3 (vigor 2017-08-24). Minutes must always be drawn up for any meeting. -/
def minutesRequired (_meetingHeld : Bool) : Bool := true

/-! ## Art. 24.º — Mandatos -/

/-- Source: Lei 26/2015 [decreto] art. 24 n.º 1 (vigor 1900-01-01). Term in years of board/directing members: 4 unless the statutes provide a shorter one. -/
def boardTermYears (statutory : Option Nat) : Nat :=
  match statutory with | none => 4 | some s => min 4 s

/-- Source: Lei 26/2015 [decreto] art. 24 n.º 1 (vigor 1900-01-01). Renewable only twice, for equal periods: a further term is allowed only if fewer than 2 renewals so far. -/
def mayRenewBoardMandate (renewalsSoFar : Nat) : Bool := decide (renewalsSoFar < 2)

/-- Source: Lei 26/2015 [decreto] art. 24 n.º 1 (vigor 1900-01-01). Longest uninterrupted tenure in the board: the original term plus two renewals. -/
def maxBoardTenureYears (statutory : Option Nat) : Nat := 3 * boardTermYears statutory

theorem max_board_tenure_le_12 (s : Option Nat) : maxBoardTenureYears s ≤ 12 := by
  unfold maxBoardTenureYears boardTermYears; cases s <;> simp <;> omega

theorem third_renewal_forbidden : mayRenewBoardMandate 2 = false := by decide

/-- Source: Lei 26/2015 [decreto] art. 24 n.º 2 (vigor 1900-01-01). Other corporate bodies: 4 years unless shorter in the statutes; no limit on renewals by law. -/
def otherBodyTermYears (statutory : Option Nat) : Nat := boardTermYears statutory

/-- Source: Lei 26/2015 [decreto] art. 24 n.º 3 (vigor 1900-01-01). The statutes may cap consecutive mandates in the other bodies (`limit`). -/
def mayRunForOtherBody (consecutive : Nat) (limit : Option Nat) : Bool :=
  match limit with | none => true | some l => decide (consecutive < l)

/-- Source: Lei 26/2015 [decreto] art. 24 n.º 4 (vigor 1900-01-01). When the board that designated the executive body ends, the executive continues only if the new board decides so; until then it may only perform current-management acts. -/
def executiveMayAct (boardMandateEnded newBoardDecidedToContinue currentManagementAct : Bool) : Bool :=
  !boardMandateEnded || newBoardDecidedToContinue || currentManagementAct

/-! ## Art. 26.º-A — Relatório anual sobre a transparência -/

/-- Source: Lei 26/2015 [decreto] art. 26-A n.º 2 (vigor 2017-08-24). Publication deadline: end of April of the year after the exercise (`exerciseYear`). -/
def transparencyReportDeadline (exerciseYear : Nat) : Date := ⟨exerciseYear + 1, 4, 30⟩

/-- Source: Lei 26/2015 [decreto] art. 26-A n.º 2 (vigor 2017-08-24). Report published on the website on time and kept available at least five years from publication. -/
def transparencyReportPublicationOk (exerciseYear : Nat) (publishedOn availableUntil : Date) : Bool :=
  decide (publishedOn ≤ transparencyReportDeadline exerciseYear) && decide (addYears publishedOn 5 ≤ availableUntil)

/-- Source: Lei 26/2015 [decreto] art. 26-A n.º 3 (vigor 2017-08-24). The ROC opines on the report in the legal certification and the audit report is published in full with it. -/
def transparencyAuditOk (rocOpined auditReportPublishedInFull : Bool) : Bool := rocOpined && auditReportPublishedInFull

/-! ## Art. 29.º — Função social e cultural -/

/-- One allocation of revenue and whether it falls in a purpose listed in n.º 1 and has no remuneration aim. -/
structure Allocation where
  amount : Cents
  qualifying : Bool

/-- Total of the qualifying allocations. -/
def qualifyingTotal (xs : List Allocation) : Cents :=
  xs.foldl (fun acc a => if a.qualifying then acc + a.amount else acc) 0

/-- Source: Lei 26/2015 [decreto] art. 29 n.º 6 (vigor 2019-07-09). The 5 % duty does not apply during the first four years after registration. -/
def socialFunctionExempt (registeredOn asOf : Date) : Bool := decide (asOf < addYears registeredOn 4)

/-- Source: Lei 26/2015 [decreto] art. 29 n.º 1 (vigor 2019-07-09). CMOs constituted in Portugal must allocate at least 5 % of revenue to the social/cultural purposes (qualifying allocations only), except in the first four years (n.º 6). -/
def socialFunctionCompliant (constitutedInPortugal : Bool) (revenue : Cents) (allocs : List Allocation) (registeredOn asOf : Date) : Bool :=
  !constitutedInPortugal || socialFunctionExempt registeredOn asOf ||
    decide (Law.scaled revenue 5000 ≤ qualifyingTotal allocs * 100000)

theorem exemption_boundary :
    socialFunctionExempt ⟨2020, 3, 1⟩ ⟨2024, 2, 29⟩ = true ∧ socialFunctionExempt ⟨2020, 3, 1⟩ ⟨2024, 3, 1⟩ = false := by decide

theorem exactly_five_percent_complies :
    socialFunctionCompliant true 100000 [⟨5000, true⟩] ⟨2000, 1, 1⟩ ⟨2026, 1, 1⟩ = true := by decide

theorem nonqualifying_does_not_count :
    socialFunctionCompliant true 100000 [⟨5000, false⟩] ⟨2000, 1, 1⟩ ⟨2026, 1, 1⟩ = false := by decide

/-- Source: Lei 26/2015 [decreto] art. 29 n.º 3 (vigor 2019-07-09). Represented non-members may access cultural actions under equitable published criteria approved by the general assembly, and social actions by decision of the deliberative body under objective criteria in approved statutes/regulations. -/
def nonMemberMayAccess (isCultural : Bool) (criteriaApprovedAndPublished decidedByDeliberativeBody objectiveCriteriaInStatutes : Bool) : Bool :=
  if isCultural then criteriaApprovedAndPublished else decidedByDeliberativeBody && objectiveCriteriaInStatutes

/-- Source: Lei 26/2015 [decreto] art. 29 n.º 4 (vigor 2019-07-09). Reduced special tariffs are required for non-profit legal persons when the venue has unpaid access. -/
def reducedTariffRequired (nonProfitLegalPerson freeAccessVenue : Bool) : Bool := nonProfitLegalPerson && freeAccessVenue

/-! ## Art. 30.º — Comissão de gestão e outras deduções -/

/-- Source: Lei 26/2015 [decreto] art. 30 n.º 1 (vigor 2017-08-24). Right holders must be informed of commissions and deductions before they consent to the management. -/
def informedBeforeConsent (informedOn consentOn : Date) : Bool := decide (informedOn ≤ consentOn)

/-- Source: Lei 26/2015 [decreto] art. 30 n.º 2 (vigor 2017-08-24). Commissions and deductions must not exceed the justified, documented costs and investments. -/
def deductionsWithinCosts (deductions justifiedCosts : Cents) : Bool := decide (deductions ≤ justifiedCosts)

/-- Source: Lei 26/2015 [decreto] art. 30 n.º 5 (vigor 2017-08-24). Operating costs at most 20 % of rights revenue collected in the year. -/
def costsWithinCap (costs revenue : Cents) : Bool := decide (costs * 100000 ≤ Law.scaled revenue 20000)

/-- Source: Lei 26/2015 [decreto] art. 30 n.º 5 (vigor 2017-08-24). The 20 % cap may be exceeded only after a significant, supervening drop in revenue not attributable to the CMO, with a reasoned board decision and a favourable binding opinion of the supervisory board. -/
def costsPermitted (costs revenue : Cents) (significantUnattributableDrop boardDecisionReasoned fiscalOpinionFavourable : Bool) : Bool :=
  costsWithinCap costs revenue || (significantUnattributableDrop && boardDecisionReasoned && fiscalOpinionFavourable)

theorem excess_needs_drop (c r : Cents) (d b f : Bool) (h : costsPermitted c r d b f = true) :
    costsWithinCap c r = true ∨ d = true := by
  simp [costsPermitted] at h
  rcases h with h | ⟨h, _⟩
  · exact Or.inl (by simpa using h)
  · exact Or.inr h.1

/-- Source: Lei 26/2015 [decreto] art. 30 n.º 6 (vigor 2017-08-24). An exceptionally higher management commission needs a reasoned proposal, a favourable binding opinion of the supervisory board and approval in the budget by at least two thirds of the votes cast in general assembly. -/
def higherCommissionApproved (proposalReasoned fiscalOpinionFavourable : Bool) (votesFor votesAgainst : Nat) : Bool :=
  proposalReasoned && fiscalOpinionFavourable && decide (2 * (votesFor + votesAgainst) ≤ 3 * votesFor)

theorem two_thirds_boundary :
    higherCommissionApproved true true 2 1 = true ∧ higherCommissionApproved true true 199 100 = false := by decide

/-! ## Art. 31.º — Direitos dos titulares -/

/-- A mandate given to a CMO for a type of use in a territory over a period. -/
structure Mandate where
  cmo : Nat
  useType : Nat
  territory : Nat
  start : Date
  finish : Date

/-- Source: Lei 26/2015 [decreto] art. 31 n.º 2 (vigor 2017-08-24). Two mandates conflict if they go to different CMOs for the same use type, territory (equality of the identifier: a simplification) and overlapping period. -/
def mandatesConflict (a b : Mandate) : Bool :=
  a.cmo != b.cmo && a.useType == b.useType && a.territory == b.territory &&
    decide (a.start ≤ b.finish) && decide (b.start ≤ a.finish)

theorem mandatesConflict_symm (a b : Mandate) : mandatesConflict a b = mandatesConflict b a := by
  rw [Bool.eq_iff_iff]
  simp only [mandatesConflict, Bool.and_eq_true, bne_iff_ne, ne_eq, beq_iff_eq, decide_eq_true_eq]
  constructor <;> rintro ⟨⟨⟨⟨h1, h2⟩, h3⟩, h4⟩, h5⟩ <;>
    exact ⟨⟨⟨⟨fun h => h1 h.symm, h2.symm⟩, h3.symm⟩, h5⟩, h4⟩

/-- Source: Lei 26/2015 [decreto] art. 31 n.º 3 (vigor 2017-08-24). Revocation of a mandate is in writing with 90 days' notice: it is effective 90 days after communication; without writing there is no valid revocation. -/
def revocationEffectiveDate (inWriting : Bool) (communicatedOn : Date) : Option Date :=
  if inWriting then some (communicatedOn.addDays 90) else none

/-- Source: Lei 26/2015 [decreto] art. 31 n.º 4 (vigor 2017-08-24). Against third parties who contracted with the CMO for a longer period, revocation takes effect only at the end of the exercise in which it was communicated (`exerciseEnd`). -/
def revocationEffectAgainstThirds (thirdPartyContractLongerThanNotice : Bool) (noticeEffective exerciseEnd : Date) : Date :=
  if thirdPartyContractLongerThanNotice then exerciseEnd else noticeEffective

/-- Source: Lei 26/2015 [decreto] art. 31 n.º 6 (vigor 2017-08-24). The holder may exercise rights directly only for non-commercial uses and after prior written notice to the CMO. -/
def mayExerciseDirectly (nonCommercialUse priorWrittenNotice : Bool) : Bool := nonCommercialUse && priorWrittenNotice

/-! ## Art. 32.º — Contrato de gestão e representação -/

/-- Source: Lei 26/2015 [decreto] art. 32 n.º 1 (vigor 1900-01-01). The management contract lasts at most five years. -/
def contractDurationValid (years : Nat) : Bool := decide (years ≤ 5)

/-- Source: Lei 26/2015 [decreto] art. 32 n.º 1 (vigor 1900-01-01). Automatic renewal for equal periods absent opposition: end of the current term. -/
def contractTermEnd (start : Date) (years : Nat) : Date := addYears start years

/-- Source: Lei 26/2015 [decreto] art. 32 n.º 1 (vigor 1900-01-01). Whether the contract renews at the end of the term. -/
def contractRenews (opposed : Bool) : Bool := !opposed

/-- Source: Lei 26/2015 [decreto] art. 32 n.º 2 (vigor 1900-01-01). The contract must state the conditions of opposition to renewal and may not oblige management of all modalities of exploitation. -/
def contractContentValid (statesOppositionConditions obligesAllModalities : Bool) : Bool :=
  statesOppositionConditions && !obligesAllModalities

/-! ## Art. 33.º — Distribuição dos montantes -/

/-- Source: Lei 26/2015 [decreto] art. 33 n.º 4 (vigor 2017-08-24). Distribution deadline: nine months from the end of the exercise in which the revenue was collected. -/
def distributionDeadline (exerciseEnd : Date) : Date := addMonths exerciseEnd 9

/-- Source: Lei 26/2015 [decreto] art. 33 n.º 4 (vigor 2017-08-24). Distribution is compliant if paid by the deadline or if objective reasons prevent it. -/
def distributionCompliant (exerciseEnd paidOn : Date) (objectiveReasons : Bool) : Bool :=
  decide (paidOn ≤ distributionDeadline exerciseEnd) || objectiveReasons

/-- Source: Lei 26/2015 [decreto] art. 33 n.º 5 (vigor 2017-08-24). Undistributable amounts of unidentified/unlocated holders must be booked and identified separately once the deadline passed and no derogation applies. -/
def mustBookSeparately (exerciseEnd asOf : Date) (holderUnidentified derogationApplies : Bool) : Bool :=
  holderUnidentified && !derogationApplies && decide (distributionDeadline exerciseEnd < asOf)

/-! ## Art. 34.º — Prescrição -/

/-- Source: Lei 26/2015 [decreto] art. 34 n.º 2 (vigor 2017-08-24). The day named by the three years
of n.º 1, which run from the end of the exercise of collection, before any passing. -/
def prescriptionNamedDay (exerciseEnd : Date) : Date := addYears exerciseEnd 3

/-- Source: Lei 26/2015 [decreto] art. 34 n.ºs 1 e 2 (vigor 2017-08-24). Last day of the
prescription: the named day, passed from a Sunday or holiday. -/
def prescriptionDate (exerciseEnd : Date) : Date := passaFim (prescriptionNamedDay exerciseEnd)

/-- Source: Lei 26/2015 [decreto] art. 34 n.º 3 (vigor 2017-08-24). The CMO may invoke prescription only after the period ran and if it shows it took all measures to identify, locate and notify the holders. -/
def mayInvokePrescription (exerciseEnd asOf : Date) (allMeasuresDemonstrated : Bool) : Bool :=
  decide (prescriptionDate exerciseEnd < asOf) && allMeasuresDemonstrated

/-- The three years from 31 December 2025 end on a Sunday, before a holiday: 2 January 2029 is
still in time. -/
example : mayInvokePrescription ⟨2025, 12, 31⟩ ⟨2029, 1, 2⟩ true = false ∧
    mayInvokePrescription ⟨2025, 12, 31⟩ ⟨2029, 1, 3⟩ true = true := by
  decide +kernel

/-- Source: Lei 26/2015 [decreto] art. 34 n.º 4 (vigor 2017-08-24). The list of works with unidentified holders is due three months after the distribution deadline. -/
def unidentifiedListDeadline (exerciseEnd : Date) : Date := addMonths (distributionDeadline exerciseEnd) 3

/-- Source: Lei 26/2015 [decreto] art. 34 n.º 5 (vigor 2017-08-24). If those measures fail, the information goes on the website within one year after the three-month period. -/
def unidentifiedWebsiteDeadline (exerciseEnd : Date) : Date := addYears (unidentifiedListDeadline exerciseEnd) 1

/-- Source: Lei 26/2015 [decreto] art. 34 n.º 6 (vigor 2017-08-24). Once prescription operates, the amounts revert to the social and cultural function of art. 29. -/
def prescribedAmountsRevertToSocialFunction (prescribed : Bool) : Bool := prescribed

/-- The information duties end (in calendar years) before the named day of the prescription, which
passing can only postpone: the CMO can always complete the three-month list and the website
publication before it may invoke prescription. -/
theorem timeline_before_prescription (e : Date) (h1 : 1 ≤ e.m) (h2 : e.m ≤ 12) :
    (unidentifiedWebsiteDeadline e).y < (prescriptionNamedDay e).y := by
  simp only [unidentifiedWebsiteDeadline, unidentifiedListDeadline, distributionDeadline,
    prescriptionNamedDay,
    addYears, addMonths]
  omega

/-! ## Art. 35.º — Acordos de representação -/

/-- Kinds of deduction from rights revenue. -/
inductive Deduction | managementCommission | socialAndCultural | other
  deriving DecidableEq, Repr

/-- Source: Lei 26/2015 [decreto] art. 35 n.º 3 (vigor 2017-08-24). Only management commission and social/cultural deductions (as applied to members) are allowed on revenue of another CMO, others need that CMO's express authorization. -/
def deductionAllowed (d : Deduction) (expresslyAuthorized : Bool) : Bool :=
  d != .other || expresslyAuthorized

/-- Source: Lei 26/2015 [decreto] art. 35 n.º 6 (vigor 2017-08-24). Payment to other CMOs: nine months from the end of the exercise of collection. -/
def paymentToOtherCmoDeadline (exerciseEnd : Date) : Date := addMonths exerciseEnd 9

/-- Source: Lei 26/2015 [decreto] art. 35 n.º 7 (vigor 2017-08-24). The receiving CMO (or its members) pays within six months from receipt. -/
def onwardPaymentDeadline (receivedOn : Date) : Date := addMonths receivedOn 6

/-- Source: Lei 26/2015 [decreto] art. 35 n.º 6 (vigor 2017-08-24). Payment is compliant when on time or objective reasons prevent it (same for n.º 7). -/
def paymentCompliant (deadline paidOn : Date) (objectiveReasons : Bool) : Bool :=
  decide (paidOn ≤ deadline) || objectiveReasons

/-- Source: Lei 26/2015 [decreto] art. 35 n.º 5 (vigor 2017-08-24). Information must be supplied electronically, updated at least annually and state the period covered. -/
def informationDeliveryValid (electronic : Bool) (monthsSinceUpdate : Nat) (statesPeriod : Bool) : Bool :=
  electronic && decide (monthsSinceUpdate ≤ 12) && statesPeriod

/-! ## Art. 36.º — Relações com os utilizadores -/

/-- Source: Lei 26/2015 [decreto] art. 36 n.º 3 (vigor 2017-08-24). For an online service available to the public for under three years, the CMO is not obliged to use the licence terms agreed with the user as reference for other services. -/
def mustUseAsReference (newServiceAvailableSince asOf : Date) : Bool :=
  !decide (asOf < addYears newServiceAvailableSince 3)

/-- Source: Lei 26/2015 [decreto] art. 36 n.º 5 (vigor 2017-08-24). Users must supply usage information free of charge, except those of n.º 7 (only public performance of phonograms/videograms). -/
def mustSupplyUsageInfo (onlyPublicPerformanceOfRecordings : Bool) : Bool := !onlyPublicPerformanceOfRecordings

/-- Source: Lei 26/2015 [decreto] art. 36 n.º 8 (vigor 2017-08-24). Users of n.º 7 must accept monitoring devices (at the CMO's expense) or, alternatively, access by accredited persons. -/
def mustAcceptMonitoringOrAccess (onlyPublicPerformanceOfRecordings : Bool) : Bool := onlyPublicPerformanceOfRecordings

/-- Source: Lei 26/2015 [decreto] art. 36 n.º 9 (vigor 2017-08-24). Breach of the information, access or monitoring duties lets the CMO unilaterally revoke the authorization. -/
def mayRevokeUnilaterally (onlyPublicPerformanceOfRecordings infoBreach monitoringAndAccessRefused : Bool) : Bool :=
  (mustSupplyUsageInfo onlyPublicPerformanceOfRecordings && infoBreach) ||
  (mustAcceptMonitoringOrAccess onlyPublicPerformanceOfRecordings && monitoringAndAccessRefused)

theorem info_breach_irrelevant_for_performance_users (m : Bool) :
    mayRevokeUnilaterally true true m = m := by simp [mayRevokeUnilaterally, mustSupplyUsageInfo, mustAcceptMonitoringOrAccess]

/-! ## Art. 36.º-A — Licenças coletivas com efeitos alargados -/

/-- Source: Lei 26/2015 [decreto] art. 36-A n.º 1 (vigor 2023-07-04). An extended-effect licence needs: express legal permission, identified and delimited uses, individual clearance excessively onerous and impractical, and (n.º 3) sufficient representativeness. -/
def extendedLicenceAllowed (lawPermits delimitedUses individualClearanceImpractical sufficientlyRepresentative : Bool) : Bool :=
  lawPermits && delimitedUses && individualClearanceImpractical && sufficientlyRepresentative

/-- Source: Lei 26/2015 [decreto] art. 36-A n.º 5 (vigor 2023-07-04). Non-mandating holders may exclude their works at any time, even after the licence was granted or use began. -/
def mayExclude (mandatedTheCmo : Bool) : Bool := !mandatedTheCmo

/-- Source: Lei 26/2015 [decreto] art. 36-A n.º 6 (vigor 2023-07-04). The exclusion communication must come with proof of ownership. -/
def exclusionCommunicationValid (proofOfOwnershipAttached : Bool) : Bool := proofOfOwnershipAttached

/-- Source: Lei 26/2015 [decreto] art. 36-A n.º 7 (vigor 2023-07-04). Latest date for the exclusion to take effect: 90 days after receipt, or, if the CMO defers, the end of the exercise of the communication when later. -/
def exclusionLatestEffect (receivedOn exerciseEnd : Date) (cmoDefers : Bool) : Date :=
  let ninety := receivedOn.addDays 90
  if cmoDefers && ninety < exerciseEnd then exerciseEnd else ninety

theorem no_deferral_is_ninety_days (r e : Date) : exclusionLatestEffect r e false = r.addDays 90 := by
  simp [exclusionLatestEffect]

/-- Source: Lei 26/2015 [decreto] art. 36-A n.º 7 (vigor 2023-07-04). The exclusion does not affect remuneration for use actually made under the licence. -/
def remunerationOwedForActualUse (useMadeUnderLicence : Bool) : Bool := useMadeUnderLicence

/-! ## Art. 36.º-B — Procedimento e publicitação -/

/-- Source: Lei 26/2015 [decreto] art. 36-B (vigor 2023-07-04); DL 47344/1966 [anexo] art. 279 c)
(vigor 1900-01-01), counted back. First day on which licences may be offered: the electronic
communication to IGAC (a) and the website notice (b) both come at least six months before it. -/
def earliestExtendedLicenceDate (communicatedToIgac publishedOnWebsite : Date) : Date :=
  let notice :=
    if communicatedToIgac ≤ publishedOnWebsite then publishedOnWebsite else communicatedToIgac
  let d := addMonths notice 6
  if notice ≤ mesesAntes d 6 then d else d.addDays 1

/-- Notices on 31 August: 28 February is too early (its last day is 28 August), 1 March is not. -/
example : earliestExtendedLicenceDate ⟨2025, 8, 31⟩ ⟨2025, 8, 1⟩ = ⟨2026, 3, 1⟩ := by decide +kernel

/-- For every notice of 2024 to 2027, that day is the first one with the notice six months before.
-/
theorem earliestExtendedLicenceDate_first_bounded :
    ((List.range 1461).all fun k =>
      let a := Date.ofDays (Date.toDays ⟨2024, 1, 1⟩ + k)
      let d := earliestExtendedLicenceDate a a
      decide (a ≤ mesesAntes d 6) &&
        decide (mesesAntes (Date.ofDays (d.toDays - 1)) 6 < a)) = true := by
  decide +kernel

/-- Source: Lei 26/2015 [decreto] art. 36-B (vigor 2023-07-04). Both steps must have been done and the six months elapsed. -/
def mayOfferExtendedLicences (igacDone websiteDone : Bool) (igacDate webDate offerDate : Date) : Bool :=
  igacDone && websiteDone && decide (earliestExtendedLicenceDate igacDate webDate ≤ offerDate)

/-! ## Art. 39.º — Fixação dos tarifários gerais por negociação -/

/-- Source: Lei 26/2015 [decreto] art. 39 n.º 6 (vigor 2017-08-24). Duty to negotiate: the user entities show a significant number of users and one of a) no deposited agreement in force, b) they represent more users than the signatory entities, c) two years after the deposit of the last expert decision. -/
def dutyToNegotiate (representativeOfSignificantNumber : Bool) (depositedAgreementInForce : Bool)
    (representMoreThanSignatories : Bool) (lastExpertDecisionDeposit : Option Date) (asOf : Date) : Bool :=
  representativeOfSignificantNumber &&
    (!depositedAgreementInForce ||
     (depositedAgreementInForce && representMoreThanSignatories) ||
     (match lastExpertDecisionDeposit with | none => false | some d => decide (addYears d 2 ≤ asOf)))

theorem no_duty_without_representativeness (a b : Bool) (l : Option Date) (d : Date) :
    dutyToNegotiate false a b l d = false := by simp [dutyToNegotiate]

/-- Source: Lei 26/2015 [decreto] art. 39 n.º 7 (vigor 2017-08-24). On request in case of doubt, IGAC notifies the entities, which have five working days to prove their number of members. -/
def representativenessProofDeadline (isWork : Date → Bool) (notifiedOn : Date) : Date := addWorkdays isWork notifiedOn 5

/-! ## Art. 40.º — Formalismo da negociação -/

/-- Source: Lei 26/2015 [decreto] art. 40 n.º 1 (vigor 1900-01-01). A written proposal must contain at least uses, licence term, validity of the agreement and tariffs (value, conditions, requirements, criteria and method). -/
structure Proposal where
  uses : Bool
  licenceTerm : Bool
  agreementValidity : Bool
  tariffValue : Bool
  tariffConditionsAndRequirements : Bool
  valuationCriteriaAndMethod : Bool

/-- Source: Lei 26/2015 [decreto] art. 40 n.º 1 (vigor 1900-01-01). Content complete. -/
def Proposal.complete (p : Proposal) : Bool :=
  p.uses && p.licenceTerm && p.agreementValidity && p.tariffValue && p.tariffConditionsAndRequirements && p.valuationCriteriaAndMethod

/-- Source: Lei 26/2015 [decreto] art. 40 n.º 2 (vigor 1900-01-01). Sent by registered mail or with proof of delivery, with IGAC informed the same date. -/
def proposalDispatchValid (registeredOrProofOfDelivery : Bool) (sentOn igacInformedOn : Date) : Bool :=
  registeredOrProofOfDelivery && sentOn == igacInformedOn

/-- Source: Lei 26/2015 [decreto] art. 40 n.º 3 (vigor 1900-01-01). If the user entity did not inform IGAC, the CMO forwards the proposal to IGAC within three working days of receipt. -/
def igacForwardDeadline (isWork : Date → Bool) (receivedOn : Date) : Date := addWorkdays isWork receivedOn 3

/-- Source: Lei 26/2015 [decreto] art. 40 n.º 4 (vigor 1900-01-01). A proposal may not be addressed to more than one entity. -/
def addresseesValid (addressees : Nat) : Bool := decide (addressees ≤ 1)

/-- Source: Lei 26/2015 [decreto] art. 40 n.º 6 (vigor 1900-01-01). The addressee has 30 days from receipt to accept or counter-propose. -/
def withinResponsePeriod (receivedOn answeredOn : Date) : Bool := decide (daysSince receivedOn answeredOn ≤ 30)

/-- Source: Lei 26/2015 [decreto] art. 40 n.º 7 (vigor 1900-01-01). Silence counts as acceptance (of the proposal and of the counter-proposal): no answer after the 30 days. -/
def silenceIsAcceptance (receivedOn asOf : Date) (answered : Bool) : Bool := !answered && decide (30 < daysSince receivedOn asOf)

/-- Who made the proposal. -/
inductive Proposer | cmo | userEntity
  deriving DecidableEq, Repr

/-- Source: Lei 26/2015 [decreto] art. 40 n.º 8 (vigor 1900-01-01). Within 10 days of receipt the recipient may refuse to negotiate: a CMO only by showing the art. 39 n.º 6 requirements are unmet (n.º 8 a); a user entity may refuse (n.º 9) freely. -/
def mayRefuseNegotiation (proposer : Proposer) (receivedOn refusedOn : Date) (dutyToNegotiateExists : Bool) : Bool :=
  decide (daysSince receivedOn refusedOn ≤ 10) &&
    (match proposer with | .userEntity => !dutyToNegotiateExists | .cmo => true)

theorem refusal_window_inside_response_window (r d : Date) (p : Proposer) (b : Bool)
    (h : mayRefuseNegotiation p r d b = true) : withinResponsePeriod r d = true := by
  simp only [mayRefuseNegotiation, withinResponsePeriod, Bool.and_eq_true, decide_eq_true_eq] at h ⊢
  omega

/-! ## Art. 41.º — Depósito dos acordos -/

/-- Source: Lei 26/2015 [decreto] art. 41 n.º 2 (vigor 2017-08-24). With several user entities, the agreement is deposited only if signed by the entities representing the most users. -/
def depositAllowed (severalUserEntities signedByLargestRepresentation : Bool) : Bool :=
  !severalUserEntities || signedByLargestRepresentation

/-- Source: Lei 26/2015 [decreto] art. 41 n.º 4 (vigor 2017-08-24). The binding effect lasts for the agreement's validity or a shorter period set by the deposit act at both parties' request. -/
def bindingEnd (agreementEnd : Date) (shorterLimit : Option Date) : Date :=
  match shorterLimit with
  | some l => if l ≤ agreementEnd then l else agreementEnd
  | none => agreementEnd

theorem binding_end_le (a : Date) (l : Option Date) : bindingEnd a l ≤ a := by
  unfold bindingEnd
  cases l with
  | none => exact Nat.le_refl _
  | some l => simp only; split <;> rename_i h
              · exact h
              · exact Nat.le_refl _

/-- Source: Lei 26/2015 [decreto] art. 41 n.º 5 (vigor 2017-08-24). The deposit lapses on the date the agreement ceases (caducidade, denúncia, resolução, revogação, anulação, nulidade). -/
def depositLapseDate (agreementCeasedOn : Date) : Date := agreementCeasedOn

/-- Source: Lei 26/2015 [decreto] art. 41 n.º 7 (vigor 2017-08-24). Within 30 days of deposit the entity representing most potential users may prevent the effects of n.º 3, which n.º 8 requires it to do by starting negotiations (proposal sent, IGAC informed). -/
def depositEffectsPrevented (depositedOn objectedOn : Date) (isLargestRepresentative proposalSentAndIgacInformed : Bool) : Bool :=
  decide (daysSince depositedOn objectedOn ≤ 30) && isLargestRepresentative && proposalSentAndIgacInformed

/-! ## Art. 42.º — Pendência das negociações -/

/-- Source: Lei 26/2015 [decreto] art. 42 n.º 3 (vigor 1900-01-01). Negotiation is pending from receipt of the proposal until the end of the 60th day after it (inclusive). -/
def negotiationPending (receivedOn asOf : Date) : Bool :=
  decide (0 ≤ daysSince receivedOn asOf) && decide (daysSince receivedOn asOf ≤ 60)

/-- Kinds of tariff existing when negotiations start (n.º 2). -/
inductive TariffKind | generalAgreement | individualAgreement | priorDeposit | expertDecision | unilateral
  deriving DecidableEq, Repr

/-- Status of a tariff during the pendency. -/
inductive PendingStatus | maintainedForAll | maintainedForPartiesOnly | collectionSuspended
  deriving DecidableEq, Repr

/-- Source: Lei 26/2015 [decreto] art. 42 n.º 2 (vigor 1900-01-01). During the pendency agreed/deposited/expert tariffs stay provisionally (individual agreements only for their parties, even if lapsed); unilateral tariffs are suspended. -/
def tariffDuringPendency : TariffKind → PendingStatus
  | .generalAgreement => .maintainedForAll
  | .individualAgreement => .maintainedForPartiesOnly
  | .priorDeposit => .maintainedForAll
  | .expertDecision => .maintainedForAll
  | .unilateral => .collectionSuspended

/-- Source: Lei 26/2015 [decreto] art. 42 n.º 1 (vigor 1900-01-01). Provisional licences are valid until 15 days after the end of the negotiations, or less if the user asks. -/
def provisionalLicenceLastDay (negotiationsEnd : Date) (userRequestedEarlier : Option Date) : Date :=
  let ordinary := negotiationsEnd.addDays 15
  match userRequestedEarlier with | some r => if r < ordinary then r else ordinary | none => ordinary

/-- Source: Lei 26/2015 [decreto] art. 42 n.º 4 (vigor 1900-01-01). Where tariffs were set unilaterally (n.º 2 b), the CMO must issue the provisional licence only if the user declares in writing that he owes the amounts that result from the agreed or, failing agreement, the CMO-set tariffs. -/
def provisionalLicenceMandatory (kind : TariffKind) (userWrittenDeclaration : Bool) : Bool :=
  if kind == .unilateral then userWrittenDeclaration else true

/-! ## Art. 43.º — Falta de acordo -/

/-- Source: Lei 26/2015 [decreto] art. 43 n.º 2 (vigor 2017-08-24). Without agreement 60 days after receipt of the proposal, the parties must (on either one's initiative) go to the expert commission. -/
def mustGoToExperts (receivedOn asOf : Date) (agreed : Bool) : Bool := !agreed && decide (60 < daysSince receivedOn asOf)

/-- Source: Lei 26/2015 [decreto] art. 43 n.º 3 (vigor 2017-08-24). The CMO may fix tariffs unilaterally when a) the user entity refused under art. 40 n.º 9 and no collective agreement/expert decision is in force, or b) the parties did not go to the experts within 30 days after the lack of agreement (60 + 30 days from receipt). -/
def mayFixUnilaterally (userEntityRefused agreementOrDecisionInForce : Bool) (receivedOn asOf : Date) (agreed wentToExperts : Bool) : Bool :=
  (userEntityRefused && !agreementOrDecisionInForce) ||
  (!agreed && !wentToExperts && decide (90 < daysSince receivedOn asOf))

theorem pending_excludes_unilateral_b (r a : Date) (ag w : Bool) :
    negotiationPending r a = true → mayFixUnilaterally false false r a ag w = false := by
  simp only [negotiationPending, mayFixUnilaterally, Bool.and_eq_true, decide_eq_true_eq]
  intro h
  simp only [Bool.false_and, Bool.false_or, Bool.and_eq_false_iff, decide_eq_false_iff_not]
  right; omega

/-! ## Art. 44.º — Comissão de peritos -/

/-- Source: Lei 26/2015 [decreto] art. 44 n.º 2 (vigor 2019-07-09). Three experts: each party designates one and those two choose the third, who presides. -/
def commissionComposed (designatedByParties chosenByDesignated : Nat) (chosenIsPresident : Bool) : Bool :=
  designatedByParties == 2 && chosenByDesignated == 1 && chosenIsPresident

/-- Source: Lei 26/2015 [decreto] art. 44 n.º 6 (vigor 2019-07-09). The decision is due within six months of the commission's constitution. -/
def decisionDueDate (constitutedOn : Date) : Date := addMonths constitutedOn 6

/-- Source: Lei 26/2015 [decreto] art. 44 n.º 6 (vigor 2019-07-09). Decision rendered on time. -/
def decisionOnTime (constitutedOn decidedOn : Date) : Bool := decide (decidedOn ≤ decisionDueDate constitutedOn)

/-- Source: Lei 26/2015 [decreto] art. 44 n.º 5 (vigor 2019-07-09). The commission decides a collective procedure (general tariff for an activity/category) or an individual one (tariff for a specific user or set of users that should be covered by a general tariff). -/
inductive DecisionObject | collectiveGeneralTariff | individualTariff
  deriving DecidableEq, Repr

/-! ## Art. 46.º — Procedimento individual -/

/-- Source: Lei 26/2015 [decreto] art. 46 n.º 1 (vigor 2023-07-04). The individual procedure is open only if all hold: a) no deposited agreement and no pending collective negotiation; b) no expert decision deposited less than two years ago; c) no pending collective procedure; e) four months passed since negotiations began without agreement. -/
def individualProcedureOpen (depositedAgreementInForce collectiveNegotiationPending : Bool)
    (lastExpertDecisionDeposit : Option Date) (collectiveProcedurePending : Bool)
    (negotiationsStart asOf : Date) (agreed : Bool) : Bool :=
  !depositedAgreementInForce && !collectiveNegotiationPending &&
  (match lastExpertDecisionDeposit with | none => true | some d => decide (addYears d 2 ≤ asOf)) &&
  !collectiveProcedurePending && decide (addMonths negotiationsStart 4 ≤ asOf) && !agreed

theorem individual_closed_by_pending_collective (a b : Bool) (l : Option Date) (s t : Date) (g : Bool) :
    individualProcedureOpen a true l b s t g = false := by simp [individualProcedureOpen]

theorem individual_closed_within_two_years (a b : Bool) (d s t : Date) (g : Bool) (h : t < addYears d 2) :
    individualProcedureOpen a b (some d) false s t g = false := by
  have h' : t.key < (addYears d 2).key := h
  have : ¬ ((addYears d 2).key ≤ t.key) := by omega
  have h2 : ¬ (addYears d 2 ≤ t) := this
  simp [individualProcedureOpen, h2]

end Law.Acts.Lei_26_2015.P001
