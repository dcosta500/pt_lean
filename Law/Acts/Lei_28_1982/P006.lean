import Law.Common

/-!
# Lei 28/1982 (Lei do Tribunal Constitucional) — batch 006

Articles formalized (context `corpo`): 15, 20, 26 (n.º 2-4), 31, 32, 62, 75-A, 77 (n.º 2, 4), 79, 79-A, 79-B, 79-D,
90, 91-C, 97, 103-A, 107, 111.

## Modelling choices and readings
* Time is a natural number of calendar days (`withinDays start event n`: `start ≤ event ≤ start + n`, last day counts).
  The statute says "dias" without "úteis", so no business-day calendar is used.
* Judgment facts are Bool inputs (e.g. "quando o considerar necessário", "se a julgar imprescindível").
* Art. 26 n.º 4: the maximum prison term is given in months, so that "superior a três anos" is strictly `> 36`.
* Art. 31/32: the "vencimento", the ministers' subsidy and the ministers' daily allowance are parameters. The percentage
  is applied exactly (`Law.scaled`, units 10⁻⁵ cent). Art. 32 n.º 2 "um terço" is returned in thirds (`* 3`) to stay exact.
  "mais dois dias por semana" is read as two extra paid days for every week of sessions (`weeks` input).
  Art. 31 n.º 3: the vice-president has the n.º 1 and n.º 2 rights with a 15 % subsidy.
* Art. 75-A n.º 4 (alínea i): "com as necessárias adaptações" is read as requiring only the n.º 1 elements; the
  adaptation of n.º 2/3 is not decidable from the text. If a judge invited and the applicant stayed silent, the text states no
  consequence (n.º 7 speaks only of the relator's invitation): `Outcome.noConsequenceStated`.
* Art. 103-A / 111: "resposta pelo recorrente no mesmo prazo" has two readings, concurrent with the Ministério Público's
  10 days, or a fresh 10 days after its opinion; both are defined and `reply_readings_differ` shows they differ.
* Art. 79-D n.º 3: the MP's vista applies only if it is not the appellant.
* Art. 107 n.º 5: effects run from the res judicata, not from publication.

## Findings
None.

## Left out
Art. 20 n.º 2 (oath text, nothing computable beyond the wording); art. 26 n.º 1 (reference to STJ rules); art. 62 n.º 2
cross-references' content (arts. 51 n.º 3, 52 n.º 2); art. 77 n.º 1 and 3 (composition of conference, "questão simples" judgment);
art. 79 n.º 1; art. 79-D n.º 2, 4, 5, 6, 7; art. 90 n.º 2 evidence steps; art. 91-C n.º 3 (adaptation of art. 102-B);
art. 97 n.º 1, 5; art. 103-A n.º 2; art. 107 n.º 3; art. 111 n.º 2.
-/

namespace Law.Acts.Lei_28_1982.P006

/-- Helper: `event` falls within `n` days after `start` (both inclusive). -/
def withinDays (start event n : Nat) : Prop := start ≤ event ∧ event ≤ start + n

instance (a b n : Nat) : Decidable (withinDays a b n) := by unfold withinDays; infer_instance

/-! ## Art. 15 -/

/-- Source: Lei 28/1982 [corpo] art. 15 (vigor 1900-01-01). The list of candidates is organised at the latest 2 days before the election meeting. -/
def relationOrganisedInTime (organised meeting : Nat) : Prop := organised + 2 ≤ meeting

/-! ## Art. 20 -/

/-- Source: Lei 28/1982 [corpo] art. 20 n.º 1 (vigor 1900-01-01). A judge takes office before the President of the Republic within 10 days of the publication of the election or co-optation. -/
def takesOfficeInTime (publication posse : Nat) : Prop := withinDays publication posse 10

/-! ## Art. 26 -/

/-- Source: Lei 28/1982 [corpo] art. 26 n.º 2 (vigor 1998-02-27). Criminal proceedings against an accused judge for a crime in office may continue only if the Assembleia da República deliberates so. -/
def proceedingMayContinue (accused crimeInOffice arAuthorises : Bool) : Prop :=
  (accused = true ∧ crimeInOffice = true) → arAuthorises = true

/-- Source: Lei 28/1982 [corpo] art. 26 n.º 3 (vigor 1998-02-27). When the AR authorises the continuation (n.º 2 case), the Tribunal suspends the judge. -/
def mustSuspendAfterAuthorisation (accused crimeInOffice arAuthorises : Bool) : Bool :=
  accused && crimeInOffice && arAuthorises

/-- Outcome of the suspension question for a crime unrelated to the office. -/
inductive Suspension where
  | notApplicable | courtDecides | mandatory
  deriving DecidableEq, Repr

/-- Source: Lei 28/1982 [corpo] art. 26 n.º 4 (vigor 1998-02-27). Accusation for a crime unrelated to office: the Tribunal decides on suspension, which is mandatory for a wilful crime with maximum prison term above 3 years (36 months, strict). -/
def suspensionForOtherCrime (accusedUnrelated wilful : Bool) (maxPrisonMonths : Nat) : Suspension :=
  if accusedUnrelated then
    (if wilful && decide (36 < maxPrisonMonths) then .mandatory else .courtDecides)
  else .notApplicable

theorem suspension_threshold_strict :
    suspensionForOtherCrime true true 36 = .courtDecides ∧
    suspensionForOtherCrime true true 37 = .mandatory ∧
    suspensionForOtherCrime true false 600 = .courtDecides := by decide

/-! ## Art. 31 -/

/-- Judges holding a representation office. -/
inductive Office where
  | president | vicePresident
  deriving DecidableEq, Repr

/-- Counties in art. 32 n.º 1. -/
def lisbonAreaCounties : List String :=
  ["Lisboa", "Oeiras", "Cascais", "Loures", "Sintra", "Vila Franca de Xira", "Almada", "Seixal", "Barreiro", "Amadora"]

/-- Source: Lei 28/1982 [corpo] art. 31 n.º 1 and 3 (vigor 1998-02-27). Representation subsidy as a rate of the salary: 20 % for the president, 15 % for the vice-president (milli-percent). -/
def representationRate : Office → Law.Rate
  | .president => 20000
  | .vicePresident => 15000

/-- Source: Lei 28/1982 [corpo] art. 31 n.º 1 and 3 (vigor 1998-02-27). Representation subsidy, exact, in units of 10⁻⁵ cent. -/
def representationSubsidy (o : Office) (salary : Law.Cents) : Int := Law.scaled salary (representationRate o)

/-- Source: Lei 28/1982 [corpo] art. 31 n.º 1 and 3 (vigor 1998-02-27). Both president and vice-president are entitled to an official car. -/
def officialCar (_ : Office) : Bool := true

/-- Source: Lei 28/1982 [corpo] art. 31 n.º 2 and 3 (vigor 1998-02-27). Additional subsidy of the ministers' amount when the holder does not habitually reside in any county of art. 32 n.º 1. -/
def extraMinisterSubsidy (_ : Office) (residence : String) (ministerSubsidy : Law.Cents) : Law.Cents :=
  if residence ∈ lisbonAreaCounties then 0 else ministerSubsidy

theorem vice_subsidy_less (s : Int) (hs : 0 < s) :
    representationSubsidy .vicePresident s < representationSubsidy .president s := by
  simp [representationSubsidy, representationRate, Law.scaled]; omega

/-! ## Art. 32 -/

/-- Source: Lei 28/1982 [corpo] art. 32 n.º 1 and 2 (vigor 1989-09-12). Allowance (in thirds of a cent) = session days attended plus 2 days per week; full amount (3 thirds) if resident outside the listed counties, one third if inside. -/
def allowanceThirds (residence : String) (dailyAllowance : Law.Cents) (sessionDays weeks : Nat) : Int :=
  let days : Int := (sessionDays + 2 * weeks : Nat)
  if residence ∈ lisbonAreaCounties then dailyAllowance * days else 3 * dailyAllowance * days

/-- Source: Lei 28/1982 [corpo] art. 32 n.º 3 (vigor 1989-09-12). Weekly reimbursement of own-car trips Lisbon-residence for judges living outside the listed counties, once a week, for court functioning reasons. -/
def weeklyTravelReimbursable (residence : String) (ownCar needForCourt : Bool) (tripsThisWeek : Nat) : Prop :=
  residence ∉ lisbonAreaCounties ∧ ownCar = true ∧ needForCourt = true ∧ tripsThisWeek ≤ 1

/-- Source: Lei 28/1982 [corpo] art. 32 n.º 4 (vigor 1989-09-12). Judges living in the listed counties other than Lisboa, using own car between residence and Tribunal, are reimbursed per kilometre actually travelled. -/
def localTravelReimbursable (residence : String) (ownCar : Bool) : Prop :=
  residence ∈ lisbonAreaCounties ∧ residence ≠ "Lisboa" ∧ ownCar = true

theorem outside_is_triple_inside (r r' : String) (hr : r ∉ lisbonAreaCounties) (hr' : r' ∈ lisbonAreaCounties)
    (a : Law.Cents) (d w : Nat) : allowanceThirds r a d w = 3 * allowanceThirds r' a d w := by
  simp [allowanceThirds, hr, hr', Int.mul_assoc]

theorem lisboa_no_local_reimbursement : ¬ localTravelReimbursable "Lisboa" true := by
  simp [localTravelReimbursable]

/-! ## Art. 62 -/

/-- Source: Lei 28/1982 [corpo] art. 62 n.º 1 (vigor 1998-02-27). Requests under art. 281 n.º 1 a)-c) CRP have no time limit. -/
def requestTimely (_filed : Nat) : Prop := True

/-- Source: Lei 28/1982 [corpo] art. 62 n.º 2 (vigor 1998-02-27). The registry records and presents the request to the president within 5 days. -/
def registryInTime (received presented : Nat) : Prop := withinDays received presented 5

/-- Source: Lei 28/1982 [corpo] art. 62 n.º 2 (vigor 1998-02-27). The president decides on admission (or uses the powers of art. 51 n.º 3 / 52 n.º 2) within 10 days. -/
def presidentDecidesInTime (presented decided : Nat) : Prop := withinDays presented decided 10

/-- Source: Lei 28/1982 [corpo] art. 62 n.º 3 (vigor 1998-02-27). The applicant supplies deficiencies within 10 days. -/
def deficienciesSuppliedInTime (notified supplied : Nat) : Prop := withinDays notified supplied 10

/-- Source: Lei 28/1982 [corpo] art. 62 n.º 2 (vigor 1998-02-27). Latest date for the president's decision from receipt by the registry: 5 + 10 days. -/
def latestAdmissionDecision (received : Nat) : Nat := received + 5 + 10

theorem decision_within_fifteen (r p d : Nat) (h1 : registryInTime r p) (h2 : presidentDecidesInTime p d) :
    d ≤ latestAdmissionDecision r := by
  simp only [registryInTime, presidentDecidesInTime, withinDays, latestAdmissionDecision] at *; omega

/-! ## Art. 75-A -/

/-- Paragraph letters of art. 70 n.º 1 (recurso de constitucionalidade). -/
inductive Alinea where
  | a | b | c | d | e | f | g | h | i
  deriving DecidableEq, Repr

/-- Content of a notice of appeal. -/
structure Notice where
  alinea : Alinea
  indicatesAlinea : Bool
  indicatesNorm : Bool
  indicatesViolatedNorm : Bool
  indicatesProceduralPiece : Bool
  identifiesPriorDecision : Bool

/-- Source: Lei 28/1982 [corpo] art. 75-A n.º 1 to 4 (vigor 1998-02-27). The notice has every required element: alínea and norm (all); violated norm and procedural piece (b, f); prior decision (g, h). -/
def Notice.complete (n : Notice) : Prop :=
  n.indicatesAlinea = true ∧ n.indicatesNorm = true ∧
  ((n.alinea = .b ∨ n.alinea = .f) → n.indicatesViolatedNorm = true ∧ n.indicatesProceduralPiece = true) ∧
  ((n.alinea = .g ∨ n.alinea = .h) → n.identifiesPriorDecision = true)

instance (n : Notice) : Decidable n.complete := by unfold Notice.complete; infer_instance

/-- Who invited the applicant to complete the notice. -/
inductive Inviter where
  | judge | relator
  deriving DecidableEq, Repr

/-- Result of the procedure on the notice. -/
inductive Outcome where
  | proceeds | invite | deserto | noConsequenceStated
  deriving DecidableEq, Repr

/-- Source: Lei 28/1982 [corpo] art. 75-A n.º 5 (vigor 1998-02-27). Period (days) for the applicant to give the missing indications. -/
def inviteDays : Nat := 10

/-- Source: Lei 28/1982 [corpo] art. 75-A n.º 5 to 7 (vigor 1998-02-27). Incomplete notice: invitation (by the judge, or by the relator if the judge did not); relator's invitation unanswered makes the appeal deserted. -/
def noticeOutcome (n : Notice) (invitation : Option Inviter) (responded : Bool) : Outcome :=
  if n.complete then .proceeds
  else match invitation with
    | none => .invite
    | some who =>
      if responded then .proceeds
      else if who = .relator then .deserto else .noConsequenceStated

theorem incomplete_unanswered_relator_deserto (n : Notice) (h : ¬ n.complete) :
    noticeOutcome n (some .relator) false = .deserto := by
  simp [noticeOutcome, h]

/-- Source: Lei 28/1982 [corpo] art. 75-A n.º 5 (vigor 1998-02-27). The answer to the invitation is in time if within 10 days. -/
def answerInTime (invited answered : Nat) : Prop := withinDays invited answered inviteDays

/-! ## Art. 77 -/

/-- Source: Lei 28/1982 [corpo] art. 77 n.º 2 (vigor 1998-02-27). Days of vista in a complaint: 10 for the relator, 5 for the Ministério Público and the other judges. -/
def reclamationVistaDays (isRelator : Bool) : Nat := if isRelator then 10 else 5

/-- Source: Lei 28/1982 [corpo] art. 77 n.º 4 (vigor 1998-02-27). The decision on the complaint cannot be challenged. -/
def reclamationDecisionAppealable : Bool := false

/-- Source: Lei 28/1982 [corpo] art. 77 n.º 4 (vigor 1998-02-27). A decision revoking the refusal is res judicata on the admissibility of the appeal. -/
def reclamationResJudicata (revokesRefusal : Bool) : Bool := revokesRefusal

/-! ## Art. 79 -/

/-- Source: Lei 28/1982 [corpo] art. 79 n.º 2 (vigor 1998-02-27). Briefs: 30 days from notification; in appeals of art. 43 n.º 3 to 5 the relator fixes a period between 10 and 20 days (inclusive). -/
def briefPeriodValid (art43Appeal : Bool) (days : Nat) : Prop :=
  if art43Appeal then 10 ≤ days ∧ days ≤ 20 else days = 30

instance (b : Bool) (d : Nat) : Decidable (briefPeriodValid b d) := by unfold briefPeriodValid; infer_instance

/-- Source: Lei 28/1982 [corpo] art. 79 n.º 2 (vigor 1998-02-27). A brief is filed in time if within the applicable period from notification. -/
def briefInTime (notified filed days : Nat) : Prop := withinDays notified filed days

theorem art43_brief_shorter (d : Nat) (h : briefPeriodValid true d) : d < 30 := by
  simp [briefPeriodValid] at h; omega

/-! ## Art. 79-A -/

/-- Source: Lei 28/1982 [corpo] art. 79-A n.º 1 (vigor 1998-02-27). The president may, with the Tribunal's agreement, send the judgment to the plenary if needed to avoid divergence or justified by the nature of the question. -/
def plenaryReferralValid (presidentDetermines tribunalAgrees avoidsDivergence natureJustifies : Bool) : Prop :=
  presidentDetermines = true ∧ tribunalAgrees = true ∧ (avoidsDivergence = true ∨ natureJustifies = true)

/-- Source: Lei 28/1982 [corpo] art. 79-A n.º 1 and 3 (vigor 1998-02-27). Days of vista for each judge who has not yet examined the case: 10 (none fixed here for complaints under art. 77, where art. 77 n.º 2 applies). -/
def plenaryVistaDays (isReclamation : Bool) : Option Nat := if isReclamation then none else some 10

/-- Source: Lei 28/1982 [corpo] art. 79-A n.º 2 (vigor 1998-02-27). Timing: in criminal appeals before the distribution; otherwise up to the moment the case is ordered into the table. -/
def plenaryTimingOk (criminal : Bool) (t distribution tabela : Nat) : Prop :=
  if criminal then t < distribution else t ≤ tabela

instance (c : Bool) (a b d : Nat) : Decidable (plenaryTimingOk c a b d) := by unfold plenaryTimingOk; infer_instance

theorem criminal_window_inside (t dist tab : Nat) (h : dist ≤ tab) (hc : plenaryTimingOk true t dist tab) :
    plenaryTimingOk false t dist tab := by
  simp only [plenaryTimingOk] at *; simp at *; omega

theorem noncriminal_after_distribution_allowed :
    plenaryTimingOk false 5 3 7 ∧ ¬ plenaryTimingOk true 5 3 7 := by decide

/-! ## Art. 79-B -/

/-- Source: Lei 28/1982 [corpo] art. 79-B n.º 3 (vigor 1998-02-27). Periods are halved in cases of art. 43 n.º 3 and 5 and in cases on personal rights, freedoms and guarantees. -/
def halved (art43n3or5 personalRights : Bool) : Bool := art43n3or5 || personalRights

/-- Source: Lei 28/1982 [corpo] art. 79-B n.º 1 and 3 (vigor 1998-02-27). Days of vista for each section judge: 10, halved (5) in priority cases. -/
def sectionVistaDays (priority : Bool) : Nat := if priority then 5 else 10

/-- Source: Lei 28/1982 [corpo] art. 79-B n.º 1 and 3 (vigor 1998-02-27). Relator's period for the memorandum or draft ruling: 30 days, 15 in priority cases. -/
def relatorMemoDays (priority : Bool) : Nat := if priority then 15 else 30

/-- Source: Lei 28/1982 [corpo] art. 79-B n.º 2 and 3 (vigor 1998-02-27). Period to write the ruling after the discussion: 30 days, 15 in priority cases. -/
def rulingDays (priority : Bool) : Nat := if priority then 15 else 30

theorem priority_halves :
    2 * sectionVistaDays true = sectionVistaDays false ∧ 2 * relatorMemoDays true = relatorMemoDays false ∧
    2 * rulingDays true = rulingDays false := by decide

/-! ## Art. 79-D -/

/-- Source: Lei 28/1982 [corpo] art. 79-D n.º 1 (vigor 1989-09-12). Appeal to the plenary lies when a section's judgment diverges from a previous section's on the same norm. -/
def plenaryAppealLies (divergentJudgment : Bool) : Bool := divergentJudgment

/-- Source: Lei 28/1982 [corpo] art. 79-D n.º 1 (vigor 1989-09-12). The appeal is obligatory for the Ministério Público when it takes part as appellant or respondent. -/
def plenaryAppealObligatoryForMP (mpIsAppellant mpIsRespondent : Bool) : Bool := mpIsAppellant || mpIsRespondent

/-- Source: Lei 28/1982 [corpo] art. 79-D n.º 3 (vigor 1989-09-12). After the briefing period: vista to the MP for 10 days if it is not the appellant, then 5 days to all judges. -/
def plenaryVistaSchedule (mpIsAppellant : Bool) : List Nat := if mpIsAppellant then [5] else [10, 5]

theorem plenary_vista_total (b : Bool) : (plenaryVistaSchedule b).sum = if b then 5 else 15 := by
  cases b <;> rfl

/-! ## Art. 90 -/

/-- Applicants for the verification of loss of the President's office. -/
inductive Requester where
  | presidentAR | other
  deriving DecidableEq, Repr

/-- Source: Lei 28/1982 [corpo] art. 90 n.º 1 (vigor 1998-02-27). Only the President of the Assembleia da República requests the verification of loss of office. -/
def canRequestLoss (r : Requester) : Prop := r = .presidentAR

/-- Source: Lei 28/1982 [corpo] art. 90 n.º 2 (vigor 1998-02-27). The Tribunal meets in plenary within 2 days of the request. -/
def plenaryMeetsInTime (request session : Nat) : Prop := withinDays request session 2

/-! ## Art. 91-C -/

/-- Applicants for verification of loss of an MEP's mandate. -/
inductive Applicant where
  | mep | party | procuradorGeral | other
  deriving DecidableEq, Repr

/-- Source: Lei 28/1982 [corpo] art. 91-C n.º 1 (vigor 2022-01-09). Standing: any MEP; a party represented in the European Parliament or that elected MEPs in the current mandate; the Procurador-Geral da República. -/
def hasStandingMEP (a : Applicant) (partyRepresented partyElectedThisMandate : Bool) : Prop :=
  match a with
  | .mep => True
  | .party => partyRepresented = true ∨ partyElectedThisMandate = true
  | .procuradorGeral => True
  | .other => False

/-- Source: Lei 28/1982 [corpo] art. 91-C n.º 2 (vigor 2022-01-09). The case is distributed and registered within 5 days. -/
def distributedInTime (filed registered : Nat) : Prop := withinDays filed registered 5

/-- Source: Lei 28/1982 [corpo] art. 91-C n.º 2 (vigor 2022-01-09). The MEP answers within 20 days of notification. -/
def mepAnswersInTime (notified answered : Nat) : Prop := withinDays notified answered 20

/-- Source: Lei 28/1982 [corpo] art. 91-C n.º 3 (vigor 2022-01-09). The Tribunal decides within 20 days from the end of the investigative steps. -/
def tribunalDecidesInTime (investigationEnd decided : Nat) : Prop := withinDays investigationEnd decided 20

/-- Source: Lei 28/1982 [corpo] art. 91-C n.º 4 (vigor 2022-01-09). A final decision verifying the loss is communicated to the European Parliament. -/
def mustCommunicateToEP (finalDecision verifiesLoss : Bool) : Bool := finalDecision && verifiesLoss

/-! ## Art. 97 -/

/-- Source: Lei 28/1982 [corpo] art. 97 n.º 2 (vigor 1998-02-27). Number of medical experts requested to verify the candidate's incapacity. -/
def expertsRequested : Nat := 3

/-- Source: Lei 28/1982 [corpo] art. 97 n.º 3 (vigor 1998-02-27). The plenary verifies the death or appoints the experts within at most 1 day. -/
def plenaryActsInTime (request acted : Nat) : Prop := withinDays request acted 1

/-- Source: Lei 28/1982 [corpo] art. 97 n.º 4 (vigor 1998-02-27). The experts' report is due in 1 day unless the Tribunal fixes another period. -/
def reportDeadline (appointed : Nat) (fixedByTribunal : Option Nat) : Nat := appointed + fixedByTribunal.getD 1

theorem default_report_one_day (a : Nat) : reportDeadline a none = a + 1 := rfl

/-! ## Art. 103-A and 111 -/

/-- Source: Lei 28/1982 [corpo] art. 103-A n.º 1 (vigor 2018-04-20). The Ministério Público states its opinion within 10 days of vista. -/
def mpOpinionInTime103 (vista opinion : Nat) : Prop := withinDays vista opinion 10

/-- Source: Lei 28/1982 [corpo] art. 103-A n.º 1 (vigor 2018-04-20). Reading A: the appellant's reply falls in the same 10-day window as the MP's. -/
def replyInTimeConcurrent103 (vista reply : Nat) : Prop := withinDays vista reply 10

/-- Source: Lei 28/1982 [corpo] art. 103-A n.º 1 (vigor 2018-04-20). Reading B: the appellant has 10 days counted from the MP's opinion. -/
def replyInTimeSequential103 (opinion reply : Nat) : Prop := withinDays opinion reply 10

/-- Source: Lei 28/1982 [corpo] art. 103-A n.º 3 (vigor 2018-04-20). Appealing suspends the appealed decision. -/
def appealSuspends103 : Bool := true

theorem reply_readings_differ :
    ∃ vista opinion reply, mpOpinionInTime103 vista opinion ∧ replyInTimeSequential103 opinion reply ∧
      ¬ replyInTimeConcurrent103 vista reply :=
  ⟨0, 10, 20, by simp [mpOpinionInTime103, withinDays], by simp [replyInTimeSequential103, withinDays],
    by simp [replyInTimeConcurrent103, withinDays]⟩

/-- Source: Lei 28/1982 [corpo] art. 111 n.º 1 (vigor 1900-01-01). The Ministério Público states its opinion within 10 days of vista. -/
def mpOpinionInTime111 (vista opinion : Nat) : Prop := withinDays vista opinion 10

/-- Source: Lei 28/1982 [corpo] art. 111 n.º 1 (vigor 1900-01-01). Reading A of the appellant's reply: the same 10-day window. -/
def replyInTimeConcurrent111 (vista reply : Nat) : Prop := withinDays vista reply 10

/-- Source: Lei 28/1982 [corpo] art. 111 n.º 1 (vigor 1900-01-01). Reading B of the appellant's reply: 10 days from the MP's opinion. -/
def replyInTimeSequential111 (opinion reply : Nat) : Prop := withinDays opinion reply 10

/-- Source: Lei 28/1982 [corpo] art. 111 n.º 3 (vigor 1900-01-01). Appealing has suspensive effect. -/
def appealSuspends111 : Bool := true

/-! ## Art. 107 -/

/-- Source: Lei 28/1982 [corpo] art. 107 n.º 1 (vigor 1900-01-01). The file is sent to the Ministério Público when, after notification, the Entidade para a Transparência finds non-compliance. -/
def sendsFileToMP (notified nonCompliance : Bool) : Bool := notified && nonCompliance

/-- Source: Lei 28/1982 [corpo] art. 107 n.º 2 (vigor 1900-01-01). The declarant answers the MP's request within 20 days of notification. -/
def declarantAnswersInTime (notified answered : Nat) : Prop := withinDays notified answered 20

/-- Source: Lei 28/1982 [corpo] art. 107 n.º 4 (vigor 1900-01-01). Exceptionally, further evidence before the Tribunal may be admitted (on request or ex officio) if it judges it indispensable. -/
def complementaryEvidenceAdmissible (exceptional requestedOrOfficio indispensable : Bool) : Prop :=
  exceptional = true ∧ requestedOrOfficio = true ∧ indispensable = true

/-- Source: Lei 28/1982 [corpo] art. 107 n.º 5 (vigor 1900-01-01). A decision ordering loss of mandate or dismissal takes effect from the date it becomes res judicata (not from publication). -/
def lossEffectiveDate (_publication resJudicata : Nat) : Nat := resJudicata

end Law.Acts.Lei_28_1982.P006
