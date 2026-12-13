import Law.Common

/-!
# Lei 83/2017 (branqueamento de capitais): definitions, deadlines, duties of authorities and allocation of fines

## Articles formalized (Lei 83/2017 [decreto])
* art. 2: n.º 1 u) (indicators of control), w) (close family), cc) (12 months for PEPs), gg) (other political or
  public office holders), n.º 3 (when a parent controls exclusively), n.º 4 (adding and deducting rights).
* art. 9: 30 days of the CNPD, then the Comissão de Coordenação proposes measures.
* art. 19: n.º 5 (periodicity of re-screening, at most one year for business relations), n.º 6 (persons to whom the
  screening applies).
* art. 53: n.º 1, 2 a), 2 b), 4 (duty to collaborate, seven-year look-back, independence from the art. 43 report).
* art. 72: n.º 3 (when a central contact point must be named), n.º 4 (30 days to notify), n.º 5 (opposition of
  Banco de Portugal to removal).
* art. 90: n.º 4 and 5 (annual report of the professional orders, due on 31 March).
* art. 104: n.º 1 and 2 (duty of the authorities to report), n.º 4 (3 days of the Ordem dos ROC to the CMVM).
* art. 111: n.º 1, 2, 5, 7, 8, 11, 12 (assessment of competence and good repute).
* art. 168: n.º 1 and 3 (duty survives the fine; breach of an injunction).
* art. 176: destination of fines and of the seized economic benefit.
* art. 191: entry into force 30 days after publication.

## Modelling choices and readings
* Dates are `Law.Date`. A period of n days ends on trigger + n (nominal count, no transfer of an end falling on a
  closed day); "12 meses" and "um ano" and "sete anos" are the same day and month of the later year (a 29 February
  becomes 28 February at the end of the period, because dates are compared by year, month, day).
* Facts left to judgment (suspicion, adequacy of a period to the risk, relevance of a crime to the office, weight given
  to a circumstance) are `Bool` inputs. The statute's lists (alíneas) are encoded as facts or small enumerations.
* Art. 2 n.º 3 and 4: the votes are natural numbers; the deduction of n.º 4 b) is applied to the total of votes only
  (it speaks of "direitos de voto"), so it is not applied to the right to appoint members (alínea b).
* Art. 2 n.º 1 u) iii): "na sua maioria, compostos pelas mesmas pessoas" is read as: the persons common to both bodies
  are more than half of each body.
* Art. 111 n.º 5 a): "crime punível com pena de prisão superior a seis meses" is read as the abstract maximum penalty
  of the crime, not the sentence imposed.
* Art. 176 c): 60 % of the amount, rounded down to the cent, goes to the State and the rest to the authority; the law
  does not say how to round.
* Art. 191: "no prazo de 30 dias após a sua publicação" is the date 30 days after the publication date. Whether the law
  starts on that day or on the day after is not settled by the text.

## Findings
None.

## Left out
Art. 2 n.º 1 alíneas that only name entities, regulations or crimes (a to t, v, x to z, aa, bb, dd to ff, hh to rr),
n.º 1 b) and cc) list of offices, n.º 2 (inference of intent from objective circumstances) and n.º 5 (references to
crypto-assets). Art. 19 n.º 1 to 4 (procedures and systems "adequados"), art. 53 n.º 2 c) to h) and 3, art. 72 n.º 1, 2,
6 to 11 (duties of the institutions and functions of the contact point, regulation by Banco de Portugal),
art. 90 n.º 1 to 3, 6, 7, art. 104 n.º 3, art. 111 n.º 3, 4, 6, 9, 10, 13, 14 (appraisal and regulation) and art. 168 n.º 2
(power to give injunctions). They are organisational or turn wholly on judgment; the batch triage file is empty
because every article has a computable part.
-/

namespace Law.Acts.Lei_83_2017.P001

open Law

/-- Same day and month, `n` years later. -/
def addYears (d : Date) (n : Nat) : Date := ⟨d.y + n, d.m, d.d⟩

/-! ## Article 2 -/

/-- Source: Lei 83/2017 [decreto] art. 2 n.º 1 cc) (vigor 2025-12-27). A natural person holds the status of PEP while
holding a listed prominent office anywhere, and for 12 months after leaving it (`none` = still in office). -/
def pepStatus (cessation : Option Date) (today : Date) : Bool :=
  match cessation with
  | none => true
  | some c => decide (today ≤ addYears c 1)

/-- Source: Lei 83/2017 [decreto] art. 2 n.º 1 gg) (vigor 2025-12-27). Holder of another political or public office:
not a PEP, holds or held in the last 12 months, in national territory, one of the offices of arts. 2 and 3 of
Lei 52/2019 (`officeInLei52`). -/
def otherPublicOfficeHolder (isPepNow : Bool) (cessation : Option Date) (today : Date)
    (nationalTerritory officeInLei52 : Bool) : Bool :=
  !isPepNow && nationalTerritory && officeInLei52 && pepStatus cessation today

/-- Kind of line of kinship. -/
inductive Line | direct | collateral
  deriving DecidableEq, Repr

/-- Relationship of a person to a PEP, as listed in art. 2 n.º 1 w). Degrees count from the PEP. -/
inductive FamilyTie
  | spouseOrPartner
  | kinOrAffinity (line : Line) (degree : Nat)
  | partnerOfKin (degree : Nat) (benefitsFromAffinityStatus : Bool)
  | similarPositionAbroad
  deriving DecidableEq, Repr

/-- Source: Lei 83/2017 [decreto] art. 2 n.º 1 w) (vigor 2025-12-27). Close family member of a PEP: spouse or de facto
partner; relatives and in-laws up to the 2nd degree in either line; de facto partners of those relatives who do not
already have the status of in-law; persons in similar positions in other legal systems. -/
def isCloseFamily : FamilyTie → Bool
  | .spouseOrPartner => true
  | .kinOrAffinity _ g => 1 ≤ g && g ≤ 2
  | .partnerOfKin g ben => 1 ≤ g && g ≤ 2 && !ben
  | .similarPositionAbroad => true

/-- Source: Lei 83/2017 [decreto] art. 2 n.º 1 u) iii) (vigor 2025-12-27). Two administrative or supervisory bodies
have mostly the same persons: the common persons are more than half of each body. -/
def sameMajority (bodyA bodyB : List Nat) : Bool :=
  let common := (bodyA.filter (fun p => bodyB.contains p)).length
  decide (bodyA.length < 2 * common) && decide (bodyB.length < 2 * common)

/-- Source: Lei 83/2017 [decreto] art. 2 n.º 1 u) (vigor 2025-12-27). The four indicators of control: i) exclusive
control by a parent (n.º 3), ii) single direction by contract or statutes, iii) same majority in the bodies,
iv) joint control by a limited number of partners. Any one is enough. -/
def controlIndicator (exclusiveParent singleDirection sameBodies jointControl : Bool) : Bool :=
  exclusiveParent || singleDirection || sameBodies || jointControl

/-- Facts for art. 2 n.º 3 and 4. Votes and rights are in units; `ownSharesVotes` are the votes attached to own shares
held by the entity, by a subsidiary or by a person acting for them. -/
structure ControlFacts where
  parentVotes : Nat
  subsidiaryVotes : Nat
  onBehalfVotes : Nat
  agreementVotes : Nat
  totalVotes : Nat
  ownSharesVotes : Nat
  appointRightsParent : Nat
  appointRightsSubsidiaries : Nat
  appointRightsOnBehalf : Nat
  boardSize : Nat
  holdsCapital : Bool
  dominantInfluenceByContractOrStatutes : Bool
  boardMostlyAppointedByVotesThroughout : Bool
  canExerciseDominantInfluence : Bool
  managedAsSingleEntity : Bool

/-- Source: Lei 83/2017 [decreto] art. 2 n.º 4 (vigor 2025-12-27). Rights of the parent plus those of its subsidiaries
and of persons acting in their own name for the parent or a subsidiary (alínea a), against the total of votes minus the
votes of own shares (alínea b): true when the aggregated rights are more than half of that net total. -/
def votingMajority (rights total deducted : Nat) : Bool :=
  decide (total - deducted < 2 * rights)

/-- Source: Lei 83/2017 [decreto] art. 2 n.º 3 (vigor 2025-12-27). The parent controls exclusively if any of a) to g):
a) majority of votes; b) right to appoint or remove the majority of the members, while holding capital; c) dominant
influence by contract or statutes while holding capital; d) holding capital in an entity whose board was appointed
only by its votes; e) majority of votes alone through an agreement with other partners; f) can exercise or exercises
dominant influence; g) manages as a single entity. Votes and appointment rights are aggregated as in n.º 4 a), and
own shares are deducted from the votes (n.º 4 b)). -/
def controlsExclusively (f : ControlFacts) : Bool :=
  let agg := f.parentVotes + f.subsidiaryVotes + f.onBehalfVotes
  let appoint := f.appointRightsParent + f.appointRightsSubsidiaries + f.appointRightsOnBehalf
  votingMajority agg f.totalVotes f.ownSharesVotes
  || (f.holdsCapital && decide (f.boardSize < 2 * appoint))
  || (f.holdsCapital && f.dominantInfluenceByContractOrStatutes)
  || (f.holdsCapital && f.boardMostlyAppointedByVotesThroughout)
  || votingMajority (agg + f.agreementVotes) f.totalVotes f.ownSharesVotes
  || f.canExerciseDominantInfluence
  || f.managedAsSingleEntity

/-- More rights never remove a majority. -/
theorem votingMajority_mono {r r' t d : Nat} (h : r ≤ r') (hm : votingMajority r t d = true) :
    votingMajority r' t d = true := by
  simp only [votingMajority, decide_eq_true_eq] at *
  omega

/-- Own shares held inside the group can create control that the plain total hides: 50 of 100 votes is not a majority,
but it is one once 10 votes of own shares are deducted (n.º 4 b)). -/
theorem deduction_creates_majority :
    votingMajority 50 100 0 = false ∧ votingMajority 50 100 10 = true := by decide

/-- Alínea e) is wider than a) on the same facts: agreement votes only add. -/
theorem agreement_widens (f : ControlFacts)
    (h : votingMajority (f.parentVotes + f.subsidiaryVotes + f.onBehalfVotes) f.totalVotes f.ownSharesVotes = true) :
    votingMajority (f.parentVotes + f.subsidiaryVotes + f.onBehalfVotes + f.agreementVotes) f.totalVotes
      f.ownSharesVotes = true :=
  votingMajority_mono (by omega) h

/-- The last day of the 12 months of a PEP: the day itself and the anniversary are in; the next day is out. In a
leap-year case, 29 February 2024 gives 28 February 2025 as the last day. -/
theorem pep_last_day :
    pepStatus (some ⟨2024, 3, 10⟩) ⟨2025, 3, 10⟩ = true ∧ pepStatus (some ⟨2024, 3, 10⟩) ⟨2025, 3, 11⟩ = false ∧
    pepStatus (some ⟨2024, 2, 29⟩) ⟨2025, 2, 28⟩ = true ∧ pepStatus (some ⟨2024, 2, 29⟩) ⟨2025, 3, 1⟩ = false := by
  decide

/-- Lei 83 art. 2 n.º 1 w) covers both lines of kinship alike. -/
theorem closeFamily_line_irrelevant (g : Nat) :
    isCloseFamily (.kinOrAffinity .direct g) = isCloseFamily (.kinOrAffinity .collateral g) := rfl

/-- Third degree (uncles, nephews, great-grandparents) is outside, and the partner of a 2nd-degree relative is outside
when already in-law. -/
theorem closeFamily_limits :
    isCloseFamily (.kinOrAffinity .collateral 2) = true ∧ isCloseFamily (.kinOrAffinity .collateral 3) = false ∧
    isCloseFamily (.partnerOfKin 2 true) = false ∧ isCloseFamily (.partnerOfKin 2 false) = true := by decide

/-! ## Article 9 -/

/-- Source: Lei 83/2017 [decreto] art. 9 n.º 1 (vigor 1900-01-01). Last day of the CNPD's period to give its opinion on
data-protection concerns: 30 days from the communication of the Comissão de Coordenação. -/
def cnpdDeadline (communication : Date) : Date := communication.addDays 30

/-- Source: Lei 83/2017 [decreto] art. 9 n.º 1 (vigor 1900-01-01). The CNPD opinion is in time when given on or after
the communication and no later than the deadline. -/
def cnpdInTime (communication opinion : Date) : Bool :=
  decide (communication ≤ opinion) && decide (opinion ≤ cnpdDeadline communication)

/-- Source: Lei 83/2017 [decreto] art. 9 n.º 2 (vigor 1900-01-01). The Comissão de Coordenação may propose measures only
after the period has run ("decorrido o prazo"), that is from the day after the deadline, whether or not the CNPD
answered earlier (the text does not shorten the wait for an early answer). -/
def proposalAllowed (communication today : Date) : Bool :=
  decide (cnpdDeadline communication < today)

/-- The proposal can never be made on the last day of the period. -/
theorem proposal_not_on_deadline (c : Date) : proposalAllowed c (cnpdDeadline c) = false := by
  simp only [proposalAllowed, decide_eq_false_iff_not]
  exact Nat.lt_irrefl _

/-! ## Article 19 -/

/-- Source: Lei 83/2017 [decreto] art. 19 n.º 5 (vigor 1900-01-01). The interval between two post-cessation reviews must
be adequate to the concrete risk (`adequate`, a judgment) and, for business relations, at most one year; for occasional
transactions only the adequacy test applies. -/
def reviewPeriodOk (businessRelation adequate : Bool) (last next : Date) : Bool :=
  adequate && (!businessRelation || decide (next ≤ addYears last 1))

/-- A review more than one year after the last one fails for a business relation, however adequate it is called. -/
theorem review_cap_binds :
    reviewPeriodOk true true ⟨2025, 1, 10⟩ ⟨2026, 1, 11⟩ = false ∧
    reviewPeriodOk true true ⟨2025, 1, 10⟩ ⟨2026, 1, 10⟩ = true ∧
    reviewPeriodOk false true ⟨2025, 1, 10⟩ ⟨2030, 1, 10⟩ = true := by decide

/-- Who the screening may concern (art. 19 n.º 6). -/
inductive Subject
  | client | clientRepresentative | clientBeneficialOwner | lifeInsuranceBeneficiary
  | beneficialOwnerOfLifeBeneficiary
  deriving DecidableEq, Repr

/-- Source: Lei 83/2017 [decreto] art. 19 n.º 6 (vigor 1900-01-01). The duties of the article apply when the quality
(PEP, close family, closely associated, other public office) concerns the client, its representative, its beneficial owner,
the beneficiary of a life insurance contract, or that beneficiary's beneficial owner "quando aplicável"
(`applicable`). -/
def screeningCovers (s : Subject) (applicable : Bool) : Bool :=
  match s with
  | .beneficialOwnerOfLifeBeneficiary => applicable
  | _ => true

/-! ## Article 53 -/

/-- The authorities that can require collaboration under art. 53 n.º 1. -/
inductive Requester
  | dciap | uif | judicialAuthority | policeAuthority | sectoralAuthority | taxAuthority | other
  deriving DecidableEq, Repr

/-- Source: Lei 83/2017 [decreto] art. 53 n.º 1 and 4 (vigor 2020-09-01). The duty to collaborate "de forma pronta e
cabal" exists towards the listed authorities, and does not depend on a report having been made under art. 43 (n.º 4). -/
def mustCollaborate (r : Requester) (_reportMade : Bool) : Bool :=
  match r with
  | .other => false
  | _ => true

/-- The art. 43 report is irrelevant to the duty (n.º 4). -/
theorem collaborate_indep_of_report (r : Requester) : mustCollaborate r true = mustCollaborate r false := by
  cases r <;> rfl

/-- Source: Lei 83/2017 [decreto] art. 53 n.º 2 a) (vigor 2020-09-01). A request about business relations "nos últimos
sete anos" covers a relation still running or one that ended less than seven years before the request
(`none` = not ended). -/
def relationInLookback (ended : Option Date) (request : Date) : Bool :=
  match ended with
  | none => true
  | some e => decide (request ≤ addYears e 7)

/-- Source: Lei 83/2017 [decreto] art. 53 n.º 2 a) and b) (vigor 2020-09-01). The answer is in time if it is given no
later than the deadline fixed by the authority (the law gives no default). -/
def answerInTime (deadline answered : Date) : Bool := decide (answered ≤ deadline)

/-- A relation ended seven years and a day ago is outside the question. -/
theorem lookback_edge :
    relationInLookback (some ⟨2018, 5, 4⟩) ⟨2025, 5, 4⟩ = true ∧
    relationInLookback (some ⟨2018, 5, 4⟩) ⟨2025, 5, 5⟩ = false := by decide

/-! ## Article 72 -/

/-- Source: Lei 83/2017 [decreto] art. 72 n.º 3 (vigor 2020-09-01). The institution must name a central contact point at
once if a) it meets the quantitative criteria of Reg. Delegado 2018/1108 art. 3 n.º 1 a) or b); b) Banco de Portugal
notifies that it lacks information to decide; or c) Banco de Portugal, after a risk assessment, notifies the need. -/
def mustNameContactPoint (quantitativeCriteria bdpNoInformationNotice bdpRiskNotice : Bool) : Bool :=
  quantitativeCriteria || bdpNoInformationNotice || bdpRiskNotice

/-- Source: Lei 83/2017 [decreto] art. 72 n.º 4 (vigor 2020-09-01). The details of the contact point must be notified to
Banco de Portugal within 30 days of the day the obligation arose. -/
def contactNotificationInTime (obligationArose notified : Date) : Bool :=
  decide (notified ≤ obligationArose.addDays 30)

/-- Source: Lei 83/2017 [decreto] art. 72 n.º 5 (vigor 2020-09-01). Opposition by Banco de Portugal to the removal of a
contact point named because of criteria a) of n.º 3: within 30 days of being informed that the criteria ceased, and only if
they are still met or situation b) or c) of n.º 3 is verified. -/
def removalOppositionValid (namedByCriteriaA : Bool) (informed opposed : Date)
    (criteriaStillMet situationBorC : Bool) : Bool :=
  namedByCriteriaA && decide (opposed ≤ informed.addDays 30) && (criteriaStillMet || situationBorC)

/-- The contact point of an institution that was named after a notice of Banco de Portugal (b or c) cannot be the object
of the opposition of n.º 5: the rule only exists for those named by criteria a). -/
theorem no_opposition_if_not_criteria_a (informed opposed : Date) (s t : Bool) :
    removalOppositionValid false informed opposed s t = false := by
  simp [removalOppositionValid]

/-! ## Article 90 -/

/-- Source: Lei 83/2017 [decreto] art. 90 n.º 4 (vigor 2020-09-01). The annual report on year `y` is due by 31 March of
year `y + 1`. -/
def orderReportDue (y : Nat) : Date := ⟨y + 1, 3, 31⟩

/-- Source: Lei 83/2017 [decreto] art. 90 n.º 4 (vigor 2020-09-01). The report for year `y` sent on `sent` is in time. -/
def orderReportInTime (y : Nat) (sent : Date) : Bool := decide (sent ≤ orderReportDue y)

/-- The items that art. 90 n.º 5 says must be considered in the report. -/
structure OrderReportContent where
  sanctions : Bool
  irregularityReports : Bool
  suspiciousReportsReceived : Bool
  suspiciousReportsForwardedToUif : Bool
  verificationMeasures : Bool

/-- Source: Lei 83/2017 [decreto] art. 90 n.º 5 (vigor 2020-09-01). The report is complete only if all five items
(sanctions; irregularity reports; reports received; reports forwarded to the UIF; verification measures for arts. 74
and 79) are present. -/
def orderReportComplete (c : OrderReportContent) : Bool :=
  c.sanctions && c.irregularityReports && c.suspiciousReportsReceived && c.suspiciousReportsForwardedToUif &&
    c.verificationMeasures

/-- The deadline is the same whatever the year, and 31 March exists in every year. -/
theorem report_due_valid (y : Nat) : (orderReportDue y).valid = true := by
  simp [orderReportDue, Date.valid, Date.daysInMonth]

/-! ## Article 104 -/

/-- Who is bound to report under art. 104 n.º 1 and 2. -/
inductive Reporter
  | sectoralAuthority | marketInfrastructureSupervisor | taxAuthority | other
  deriving DecidableEq, Repr

/-- Source: Lei 83/2017 [decreto] art. 104 n.º 1 and 2 (vigor 1900-01-01). An authority must report at once to the DCIAP
and the UIF when it knows or suspects (`suspects`, a judgment) facts linked to criminal proceeds or terrorist financing
and no report has been made yet. Sectoral authorities and the supervisors of market infrastructures are bound in any
of their functions; the tax authority only in the exercise of its functions. -/
def mustReportToDciap (r : Reporter) (suspects alreadyReported inItsFunctions : Bool) : Bool :=
  suspects && !alreadyReported &&
    match r with
    | .sectoralAuthority | .marketInfrastructureSupervisor => true
    | .taxAuthority => inItsFunctions
    | .other => false

/-- Source: Lei 83/2017 [decreto] art. 104 n.º 4 (vigor 1900-01-01). The Ordem dos ROC reports denunciations or other
elements to the CMVM within three days of receiving them. -/
def rocReportDeadline (received : Date) : Date := received.addDays 3

/-- Source: Lei 83/2017 [decreto] art. 104 n.º 4 (vigor 1900-01-01). The communication of the Ordem dos ROC is in time. -/
def rocReportInTime (received sent : Date) : Bool := decide (sent ≤ rocReportDeadline received)

/-- The duty of the tax authority is limited to its functions; the sectoral authority is not. -/
theorem tax_authority_limited :
    mustReportToDciap .taxAuthority true false false = false ∧
    mustReportToDciap .sectoralAuthority true false false = true := by decide

/-! ## Article 111 -/

/-- The activities of art. 4 n.º 1 that matter to art. 111 n.º 1. -/
inductive Art4Class | j | m | n | other
  deriving DecidableEq, Repr

/-- Source: Lei 83/2017 [decreto] art. 111 n.º 1 and 2 (vigor 2020-09-01). People in management roles of obliged entities
must be considered competent and of good repute, except those of entities of art. 4 n.º 1 j), m) and n). The rule applies
only where the sectoral rules do not already cover it (`sectoralCovers`) and it does not contradict EU law
(`contraryToEuLaw`); read as all or nothing, although the text says "na medida em que". -/
def assessmentApplies (c : Art4Class) (sectoralCovers contraryToEuLaw : Bool) : Bool :=
  (match c with | .other => true | _ => false) && !sectoralCovers && !contraryToEuLaw

/-- Facts of art. 111 n.º 5. -/
structure ReputeFacts where
  finalConviction : Bool
  maxPenaltyMonths : Nat
  crimeRelevantToOffice : Bool
  insolvencyDeclared : Bool
  authorisationRefusedOrRevoked : Bool
  banFromManagement : Bool

/-- Source: Lei 83/2017 [decreto] art. 111 n.º 5 (vigor 2020-09-01). A situation of n.º 5 exists if a) a final conviction,
here or abroad, for a crime punishable by more than six months of prison (abstract maximum) and relevant to the office;
b) a judicial declaration of insolvency; c) refusal, revocation or ending of a registration or licence, or removal from
an office; or d) a ban on acting as administrator or manager. -/
def reputeSituation (f : ReputeFacts) : Bool :=
  (f.finalConviction && decide (6 < f.maxPenaltyMonths) && f.crimeRelevantToOffice)
  || f.insolvencyDeclared || f.authorisationRefusedOrRevoked || f.banFromManagement

/-- Source: Lei 83/2017 [decreto] art. 111 n.º 6 and 7 (vigor 2020-09-01). The person is found unfit only if there is a
situation of n.º 5 or another relevant circumstance (`otherRelevant`) and the authority, weighing the activity and the risk,
treats it as decisive (`weighedDecisive`); a situation of n.º 5 alone is not enough (n.º 7). -/
def unfit (f : ReputeFacts) (otherRelevant weighedDecisive : Bool) : Bool :=
  (reputeSituation f || otherRelevant) && weighedDecisive

/-- A conviction for a crime whose maximum is exactly six months does not count; one of seven months does. -/
theorem six_months_edge :
    reputeSituation ⟨true, 6, true, false, false, false⟩ = false ∧
    reputeSituation ⟨true, 7, true, false, false, false⟩ = true := by decide

/-- A situation of n.º 5 does not by itself make a person unfit (n.º 7). -/
theorem situation_not_sufficient :
    ∃ f : ReputeFacts, reputeSituation f = true ∧ unfit f false false = false :=
  ⟨⟨false, 0, false, true, false, false⟩, by decide, by decide⟩

/-- Measures of n.º 11. -/
inductive Measure | fixDeadline | suspend | fixBodyChangeDeadline | revoke
  deriving DecidableEq, Repr

/-- Source: Lei 83/2017 [decreto] art. 111 n.º 11 (vigor 2020-09-01). When the requirements lapse the authority may fix a
deadline, suspend, or fix a deadline for changing the body; it may revoke only if a deadline was fixed (by a) or c)) and
the measures were not taken within it. -/
def measureAllowed (m : Measure) (deadlineFixed measuresTakenInTime : Bool) : Bool :=
  match m with
  | .revoke => deadlineFixed && !measuresTakenInTime
  | _ => true

/-- Revocation cannot be the first measure. -/
theorem revoke_needs_prior_deadline (taken : Bool) : measureAllowed .revoke false taken = false := by
  simp [measureAllowed]

/-- Source: Lei 83/2017 [decreto] art. 111 n.º 8 and 12 (vigor 2020-09-01). Votes and other rights of a beneficial owner
of an obliged entity may be inhibited, while needed to cure the lack, when the person is a beneficial owner and lacks the
requirements (originally or by supervening change). -/
def mayInhibitRights (isBeneficialOwner requirementsLacking : Bool) : Bool :=
  isBeneficialOwner && requirementsLacking

/-! ## Article 168 -/

/-- Source: Lei 83/2017 [decreto] art. 168 n.º 1 (vigor 1900-01-01). The sanction and the payment of the fine do not
release from the duty violated, if it can still be performed. -/
def dutyStillOwed (infringementIsViolationOfDuty stillPossible : Bool) : Bool :=
  infringementIsViolationOfDuty && stillPossible

/-- Source: Lei 83/2017 [decreto] art. 168 n.º 3 (vigor 1900-01-01). A fresh offence under art. 170 arises if the
injunction is not complied with by the deadline fixed (`none` = never complied with). -/
def injunctionBreached (deadline : Date) (compliedOn : Option Date) : Bool :=
  match compliedOn with
  | none => true
  | some d => decide (deadline < d)

/-- Compliance on the deadline day itself avoids the sanction; the next day does not. -/
theorem injunction_edge (d : Date) :
    injunctionBreached d (some d) = false ∧ injunctionBreached d none = true := by
  refine ⟨?_, rfl⟩
  simp only [injunctionBreached, decide_eq_false_iff_not]
  exact Nat.lt_irrefl _

/-! ## Article 176 -/

/-- Who conducted the investigation of the contraordenação. -/
inductive Investigator
  | bancoDePortugal | cmvm | gamingServiceOrIgfOrIgmtOrImpicOrAsae | otherSectoral
  deriving DecidableEq, Repr

/-- Destination of an amount. -/
structure Allocation where
  depositGuaranteeFund : Cents
  investorCompensation : Cents
  state : Cents
  authority : Cents
  deriving DecidableEq, Repr

/-- Source: Lei 83/2017 [decreto] art. 176 (vigor 1900-01-01). Fines and seized economic benefit: all to the Fundo de
Garantia de Depósitos if Banco de Portugal investigated; all to the Sistema de Indemnização aos Investidores if the CMVM
did; 60 % to the State and 40 % to the authority (SRIJ, IGMTSSS, IMPIC, ASAE); otherwise all to the sectoral authority.
The State's 60 % is rounded down to the cent. The stage at which the decision becomes final does not matter. -/
def allocate (i : Investigator) (amount : Cents) : Allocation :=
  match i with
  | .bancoDePortugal => ⟨amount, 0, 0, 0⟩
  | .cmvm => ⟨0, amount, 0, 0⟩
  | .gamingServiceOrIgfOrIgmtOrImpicOrAsae => ⟨0, 0, amount * 60 / 100, amount - amount * 60 / 100⟩
  | .otherSectoral => ⟨0, 0, 0, amount⟩

/-- Total of an allocation. -/
def Allocation.total (a : Allocation) : Cents := a.depositGuaranteeFund + a.investorCompensation + a.state + a.authority

/-- Whatever the investigator, every cent is allocated exactly once. -/
theorem allocate_total (i : Investigator) (x : Cents) : (allocate i x).total = x := by
  cases i <;> simp [allocate, Allocation.total]
  all_goals (show (_ : Int) = _; omega)

/-- Arithmetic of rounding 60 % down. -/
theorem floor60 (x b r : Int) (h2 : 0 ≤ r) (h3 : r < 100) (h1 : 100 * b + r = x * 60) :
    5 * b ≤ 3 * x ∧ 3 * x < 5 * b + 5 := by
  omega

/-- For the 60/40 split the State's share is 60 % rounded down (less than one cent short). -/
theorem split_6040_bounds (x : Int) :
    5 * (allocate .gamingServiceOrIgfOrIgmtOrImpicOrAsae x).state ≤ 3 * x ∧
    3 * x < 5 * (allocate .gamingServiceOrIgfOrIgmtOrImpicOrAsae x).state + 5 :=
  floor60 x (x * 60 / 100) (x * 60 % 100) (Int.emod_nonneg _ (by decide))
    (Int.emod_lt_of_pos _ (by decide)) (Int.ediv_add_emod (x * 60) 100)

/-! ## Article 191 -/

/-- Source: Lei 83/2017 [decreto] art. 191 (vigor 1900-01-01). The law enters into force 30 days after publication. -/
def entryIntoForce (published : Date) : Date := published.addDays 30

/-- The law was published on 2017-08-18 (Diário da República n.º 159), so it enters into force on 2017-09-17. -/
theorem entry_2017 : entryIntoForce ⟨2017, 8, 18⟩ = ⟨2017, 9, 17⟩ := by decide

end Law.Acts.Lei_83_2017.P001
