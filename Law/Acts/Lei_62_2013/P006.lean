import Law.Common
import Law.Prazos.Counting

/-!
# Lei 62/2013 (Lei da Organização do Sistema Judiciário), batch 006: STJ functioning, commission-of-service
# offices of the comarcas, objectives, consultative council, competences, archive, transitional deadlines

## Articles formalized
48 (STJ quorum and seating), 58 (positions outside the establishment), 61 (term of the STJ president), 90 (strategic
objectives: deadlines and periodicities), 91 (comarca objectives: deadlines and limits), 92 (presiding judge:
requirements and term), 98 and 103 (necessary appeal within 20 working days, no suspensive effect), 99 (coordinating
public prosecutor: requirements and term), 104 (judicial administrator: guidance and appointment), 109 (consultative
council: composition, meetings, allowances), 120 (special competence of the central criminal investigation court),
124 (family and minors courts: tutelary and protection competence), 130 (local courts and small-crime courts), 142
(archive), 172, 173, 177, 178 (transitional periods counted from the implementation of the comarcas), 181 (deadline of
the Government), 183 (placement of judges).
Not formalized (triage file): 114 (list of competences of the sentence-enforcement court).

## Modelling choices and readings
* Dates are `Law.Date`. "N anos/meses" are added with the day clamped to the length of the month (`addYears`,
  `addMonths`). A period of months counted from an event (art. 142, 173, 177, 178) ends at the end of the
  corresponding day (CC art. 279 c)), so the act is allowed or the situation holds on the day AFTER that date.
* Art. 48: the quorum is "pelo menos três quartos dos juízes em exercício", i.e. `4 * present >= 3 * inOffice`.
  Art. 48 n.º 4 does not say on which side the most senior judge sits, so it is a parameter.
* Art. 58 n.º 2: "decorridos dois anos sobre a data da sua criação" is read as: the positions are extinct from the
  second anniversary of their creation.
* Art. 61: the five-year term runs from the inauguration (`posse`); the outgoing president stays until the successor
  takes office, so the term is open-ended if the successor never takes office (no bound is stated).
* Art. 90 n.º 3 and art. 91 n.º 2: the dates are dates of the same year in which the act is done; 28 February is read
  literally (also in leap years). Art. 90 n.º 2: "periodicidade trimestral" is read as: two consecutive meetings are at
  most three months apart.
* Art. 92 n.º 2 a) and 99 n.º 2 a) require "classificação de Muito bom em anterior classificação de serviço": read as
  some earlier classification (input `hadMuitoBom`). The b) limbs require the LAST classification to be Muito bom.
  Art. 183 "não inferior a Bom com distinção": classifications are ordered insuficiente < suficiente < bom < bom com
  distinção < muito bom (the art. does not list the scale; this is the scale used by the CSM).
* Art. 98 and 103: working days are those of `Law.Prazos.pt.biz` (weekdays that are not national holidays); the day of the
  notification is excluded (`Law.Prazos.addC`).
* Art. 104 n.º 2: if both exceptions a) and b) apply to a matter (a delegated competence in a matter exclusively of the
  Ministério Público) the article does not say which prevails; b) is given priority because it says "apenas sob a sua
  direção". `orientation_reading_differs` shows the two readings differ exactly there.
* Art. 109 n.º 2 j): "no máximo de três"; art. 109 n.º 3: the president MAY convene on request of one third of the members;
  whether he MUST is not said, so `requestSufficient` only says that the request reaches the one-third threshold.
* Art. 120: "pena superior a 2 anos" is read as the maximum abstract penalty above 24 months. The reference in n.º 1 and
  n.º 2 a) to "a competência a que se refere o n.º 1 do artigo anterior" (art. 119 n.º 1, not in this batch) is an input.
  In n.º 3 "sem prejuízo da alínea b) do número anterior" gives the Lisbon-Relação case to the central court.
* Art. 124 n.º 2 b): "entre os 12 e os 16 anos" and n.º 3 a) "entre os 16 e os 18 anos" are read as the half-open bands
  [12,16) and [16,18) of completed years. With inclusive bands age 16 would be in both (`inclusive_reading_overlaps_16`).
* Art. 142 n.º 1 c) and e): the process is `findo` from the day the event occurs.

## Findings
None.

## Left out
Art. 92 n.º 3 (no vacancy opened), art. 104 n.º 5 (candidate requirements fixed elsewhere); art. 90 n.º 1, 5, 6 (strategic objectives content, incentive decree-law); art. 91 n.º 1, 3, 5, 6 (content of objectives:
judgment); art. 99 n.º 3, 4; art. 109 n.º 4 beyond voting; art. 130 n.º 2 e), f), n.º 3, n.º 5, 6 (content of the duties
of the juízos de proximidade); art. 120 n.º 4 (creation of juízos depends on the "movimento processual"); art. 183 n.º 5
beyond the predicate `mustBeOpened`.
-/

namespace Law.Acts.Lei_62_2013.P006

open Law

/-! ## Calendar helpers -/

/-- Date `n` years later; 29 February becomes the last day of the month when the target year is not leap. -/
def addYears (t : Date) (n : Nat) : Date :=
  let y := t.y + n
  if t.d ≤ Date.daysInMonth y t.m then ⟨y, t.m, t.d⟩ else ⟨y, t.m, Date.daysInMonth y t.m⟩

/-- Date `k` months later, day clamped to the length of the month. -/
def addMonths (t : Date) (k : Nat) : Date :=
  let i := t.y * 12 + (t.m - 1) + k
  let y := i / 12
  let m := i % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-- Date `k` months earlier, day clamped to the length of the month. -/
def subMonths (t : Date) (k : Nat) : Date :=
  let i := t.y * 12 + (t.m - 1) - k
  let y := i / 12
  let m := i % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-- Classification of service of judges and prosecutors, ordered. -/
inductive Rating where
  | insuficiente | suficiente | bom | bomComDistincao | muitoBom
  deriving DecidableEq, Repr

def Rating.toNat : Rating → Nat
  | .insuficiente => 0 | .suficiente => 1 | .bom => 2 | .bomComDistincao => 3 | .muitoBom => 4

/-! ## Art. 48: functioning of the Supremo Tribunal de Justiça -/

/-- The forms in which the STJ functions (art. 48 n.º 1 and 3). -/
inductive StjBody where
  | plenario | plenoSeccoesEspecializadas | seccoesConjuntas | seccao
  deriving DecidableEq, Repr

/-- Source: Lei 62/2013 [decreto] art. 48 n.º 2, 3 (vigor 1900-01-01). The plenary, the full specialised sections and the joint sections can sit only with at least three quarters of the judges in office; a section has no stated quorum here. -/
def stjCanSit (b : StjBody) (present inOffice : Nat) : Bool :=
  match b with
  | .seccao => true
  | _ => decide (3 * inOffice ≤ 4 * present)

/-- Minimum number of judges present for the plenary: ceiling of three quarters. -/
def stjMinPresent (inOffice : Nat) : Nat := (3 * inOffice + 3) / 4

theorem stjPlenarioQuorum_iff (present inOffice : Nat) :
    stjCanSit .plenario present inOffice = true ↔ stjMinPresent inOffice ≤ present := by
  simp [stjCanSit, stjMinPresent]; omega

/-- The quorum of the specialised plenary (n.º 3) is that of the plenary (n.º 2). -/
theorem stjPleno_same_as_plenario (present inOffice : Nat) :
    stjCanSit .plenoSeccoesEspecializadas present inOffice = stjCanSit .plenario present inOffice := rfl

/-- A quorum is never reached with fewer than half of the judges: with an even number of judges in office, three quarters
is strictly more than half. -/
theorem stjQuorum_majority (present inOffice : Nat) (h0 : 0 < inOffice)
    (h : stjCanSit .plenario present inOffice = true) : inOffice < 2 * present := by
  simp [stjCanSit] at h; omega

inductive Side where | right | left
  deriving DecidableEq, Repr

/-- Source: Lei 62/2013 [decreto] art. 48 n.º 4 (vigor 1900-01-01). Judges sit alternately to the right and to the left of the president by seniority; `seniority` 0 is the most senior and `firstOnRight` says on which side he sits (not stated by the article). -/
def seat (firstOnRight : Bool) (seniority : Nat) : Side :=
  if (seniority % 2 = 0) = firstOnRight then .right else .left

theorem seat_alternates (f : Bool) (n : Nat) : seat f (n + 1) ≠ seat f n := by
  unfold seat
  by_cases h : n % 2 = 0
  · have : (n + 1) % 2 ≠ 0 := by omega
    simp [h, this]; cases f <;> simp
  · have : (n + 1) % 2 = 0 := by omega
    simp [h, this]; cases f <;> simp

/-! ## Art. 58: positions outside the establishment -/

/-- Source: Lei 62/2013 [decreto] art. 58 n.º 1, 4 (vigor 1900-01-01). Positions beyond the establishment of the STJ are created only when the service justifies it, on a CSM proposal, approved by portaria of the finance and justice members of the Government. -/
def positionCreationValid (serviceJustifies csmProposed portariaApproved : Bool) : Bool :=
  serviceJustifies && csmProposed && portariaApproved

/-- Source: Lei 62/2013 [decreto] art. 58 n.º 2 (vigor 1900-01-01). The positions are extinct from the second anniversary of their creation. -/
def positionsExtinct (created today : Date) : Bool := decide (addYears created 2 ≤ today)

/-- Source: Lei 62/2013 [decreto] art. 58 n.º 2, 3 (vigor 1900-01-01). A judge appointed to such a position stays outside the establishment until he fills the vacancy that falls to him (art. 57 n.º 3, input); appointment follows the general rules of filling vacancies. -/
def judgeStaysOutside (appointedUnderArt58 filledVacancy : Bool) : Bool :=
  appointedUnderArt58 && !filledVacancy

/-! ## Art. 61: term of the President of the STJ -/

/-- Source: Lei 62/2013 [decreto] art. 61 n.º 1 (vigor 1900-01-01). A term of five years from the inauguration. -/
def presidentTermEnd (posse : Date) : Date := addYears posse 5

/-- Source: Lei 62/2013 [decreto] art. 61 n.º 1 (vigor 1900-01-01). Re-election is not admitted: a person who already held the office is not eligible. -/
def presidentEligible (previousTerms : Nat) : Bool := previousTerms == 0

/-- Source: Lei 62/2013 [decreto] art. 61 n.º 2 (vigor 1900-01-01). The president is in office from his inauguration for five years and afterwards until the successor takes office. -/
def presidentInOffice (posse : Date) (successorPosse : Option Date) (today : Date) : Bool :=
  decide (posse ≤ today) &&
    (decide (today < presidentTermEnd posse) ||
      (match successorPosse with
       | some s => decide (today < s)
       | none => true))

theorem president_stays_until_successor (posse s today : Date) (h1 : posse ≤ today) (h2 : today < s) :
    presidentInOffice posse (some s) today = true := by
  simp [presidentInOffice, h1, h2]

theorem president_ends_with_successor (posse s today : Date) (h1 : presidentTermEnd posse ≤ today)
    (h2 : s ≤ today) : presidentInOffice posse (some s) today = false := by
  simp [presidentInOffice]
  intro _
  exact ⟨fun h => absurd h (by exact Nat.not_lt.mpr h1), Nat.not_lt.mpr h2⟩

/-! ## Art. 90: strategic objectives -/

/-- Source: Lei 62/2013 [decreto] art. 90 n.º 3 (vigor 2017-01-01). The objectives for the following judicial year are articulated by 15 July of the year in which it is done. -/
def objectivesArticulatedOnTime (year : Nat) (done : Date) : Bool := decide (done.y = year ∧ done ≤ ⟨year, 7, 15⟩)

/-- Source: Lei 62/2013 [decreto] art. 90 n.º 2 (vigor 2017-01-01). Monitoring meetings are quarterly: two consecutive meetings are at most three months apart. -/
def monitoringGapOk (previous next : Date) : Bool := decide (previous ≤ next ∧ next ≤ addMonths previous 3)

/-- Source: Lei 62/2013 [decreto] art. 90 n.º 4 (vigor 2017-01-01). The process-reference values are reviewed every three years. -/
def referenceValuesReviewDue (lastReview today : Date) : Bool := decide (addYears lastReview 3 ≤ today)

/-- Source: Lei 62/2013 [decreto] art. 90 n.º 3 (vigor 2017-01-01). The articulation is due by 15 July: late if done after it in that year. -/
theorem articulation_late_after_15_july (year : Nat) (d : Date) (h : (⟨year, 7, 15⟩ : Date) < d) :
    objectivesArticulatedOnTime year d = false := by
  simp [objectivesArticulatedOnTime]
  intro _ h2
  exact absurd h (Nat.not_lt.mpr h2)

/-! ## Art. 91: objectives of the comarca -/

/-- Source: Lei 62/2013 [decreto] art. 91 n.º 2 (vigor 2025-07-25). The proposals are submitted by 31 January of the year and homologated by 28 February of the same year. -/
def proposalOnTime (year : Nat) (submitted : Date) : Bool := decide (submitted.y = year ∧ submitted ≤ ⟨year, 1, 31⟩)

/-- Source: Lei 62/2013 [decreto] art. 91 n.º 2 (vigor 2025-07-25). Homologation by 28 February of the same year (read literally also in leap years). -/
def homologationOnTime (year : Nat) (homologated : Date) : Bool := decide (homologated.y = year ∧ homologated ≤ ⟨year, 2, 28⟩)

/-- Source: Lei 62/2013 [decreto] art. 91 n.º 4 (vigor 2025-07-25). Objectives may not impose, limit or condition the decisions in concrete cases, on the merits or on the choice of the procedural form. -/
def objectiveLawful (conditionsMerits conditionsProceduralForm : Bool) : Bool :=
  !conditionsMerits && !conditionsProceduralForm

/-- In a leap year, 29 February is after the literal deadline for homologation. -/
theorem leap_29_february_late : homologationOnTime 2024 ⟨2024, 2, 29⟩ = false := by decide

/-! ## Art. 92: presiding judge of the comarca -/

inductive JudgeRank where | direito | desembargador
  deriving DecidableEq, Repr

/-- Facts about a candidate magistrate (judge or prosecutor, for art. 99). -/
structure Candidate where
  /-- exercises effective functions in the higher rank (desembargador / procurador-geral-adjunto) -/
  higherEffective : Bool
  /-- exercises effective functions in the lower rank (juiz de direito / procurador da República) -/
  lowerEffective : Bool
  hadMuitoBom : Bool
  lastRating : Rating
  yearsOfService : Nat

/-- Requirements shared by art. 92 n.º 2 and art. 99 n.º 2: a) higher rank and a previous Muito bom; or b) lower rank, at least 15 years in the courts and last classification Muito bom. -/
def commissionRequirement (c : Candidate) : Bool :=
  (c.higherEffective && c.hadMuitoBom) ||
    (c.lowerEffective && decide (15 ≤ c.yearsOfService) && decide (c.lastRating = .muitoBom))

/-- Source: Lei 62/2013 [decreto] art. 92 n.º 2 (vigor 1900-01-01). A presiding judge is chosen by the CSM among judges meeting a) or b). -/
def presidentCandidateOk (c : Candidate) : Bool := commissionRequirement c

/-- Source: Lei 62/2013 [decreto] art. 92 n.º 2, 3 (vigor 1900-01-01). The commission of service lasts three years, but can be ended at any time by reasoned deliberation of the CSM. -/
def presidentCommissionActive (start today : Date) (endedByCsm : Bool) : Bool :=
  decide (start ≤ today ∧ today < addYears start 3) && !endedByCsm

/-- Lower-rank limb b): 15 years is a non-strict bound; 14 years does not qualify. -/
theorem commission_b_needs_15 (c : Candidate) (h : c.higherEffective = false) (hb : c.lowerEffective = true)
    (h14 : c.yearsOfService < 15) : commissionRequirement c = false := by
  simp [commissionRequirement, h, hb]; omega

theorem commission_b_exactly_15 (c : Candidate) (h : c.higherEffective = false) (hb : c.lowerEffective = true)
    (h15 : c.yearsOfService = 15) (hr : c.lastRating = .muitoBom) : commissionRequirement c = true := by
  simp [commissionRequirement, h, hb, h15, hr]

/-! ## Art. 98 and 103: necessary appeal -/

/-- Last day to appeal: 20 working days after the notification (day numbers are `Date.toDays`). -/
def appealLastDay (notified : Date) : Nat := Law.Prazos.addC Law.Prazos.pt.biz notified.toDays 20

/-- Source: Lei 62/2013 [decreto] art. 98 (vigor 2017-01-01). Administrative acts and regulations of the comarca president may be appealed to the CSM within 20 working days; the appeal is necessary and has no suspensive effect. -/
def appealToCsmOnTime (notified filed : Date) : Bool := decide (notified.toDays ≤ filed.toDays ∧ filed.toDays ≤ appealLastDay notified)

/-- Source: Lei 62/2013 [decreto] art. 103 (vigor 2017-01-01). Acts and regulations of the coordinating prosecutor may be appealed to the CSMP within 20 working days; necessary appeal, no suspensive effect. -/
def appealToCsmpOnTime (notified filed : Date) : Bool := appealToCsmOnTime notified filed

/-- Source: Lei 62/2013 [decreto] art. 98 (vigor 2017-01-01). The appeal does not suspend the effects of the act (also art. 103). -/
def appealSuspendsAct : Bool := false

theorem appeal_deadline_after_notification (n : Date) : n.toDays < appealLastDay n := by
  unfold appealLastDay
  have := Law.Prazos.addC_strict Law.Prazos.pt.biz n.toDays (j := 0) (k := 20) (by omega)
  simpa [Law.Prazos.addC] using this

theorem appeal_at_least_20_days (n : Date) : n.toDays + 20 ≤ appealLastDay n := by
  unfold appealLastDay
  exact Law.Prazos.addC_ge Law.Prazos.pt.biz n.toDays 20

/-- Filing is possible on the last working day, never after. -/
theorem appeal_late (n f : Date) (h : appealLastDay n < f.toDays) : appealToCsmOnTime n f = false := by
  simp [appealToCsmOnTime]; intro _; omega

/-! ## Art. 99: coordinating prosecutor -/

/-- Source: Lei 62/2013 [decreto] art. 99 n.º 2 (vigor 1900-01-01). The coordinating prosecutor is chosen by the CSMP among prosecutors who are procuradores-gerais-adjuntos with a previous Muito bom, or procuradores da República with 15 years of service and last classification Muito bom. -/
def coordinatorCandidateOk (c : Candidate) : Bool := commissionRequirement c

/-- Source: Lei 62/2013 [decreto] art. 99 n.º 2 (vigor 1900-01-01). The commission of service lasts three years. -/
def coordinatorTermEnd (start : Date) : Date := addYears start 3

/-! ## Art. 104: judicial administrator -/

inductive Orientation where
  | presidente | mpCoordinator | ministerioJustica
  deriving DecidableEq, Repr

/-- Source: Lei 62/2013 [decreto] art. 104 n.º 2 (vigor 2025-07-25). Under whose guidance the administrator acts: the court president, except matters exclusively of the Ministério Público (coordinating prosecutor) and delegated competences of the Ministry of Justice (acts only under its direction; given priority). -/
def orientation (exclusivelyMP delegatedByMJ : Bool) : Orientation :=
  if delegatedByMJ then .ministerioJustica else if exclusivelyMP then .mpCoordinator else .presidente

/-- Alternative reading: the exclusively-MP exception prevails over the delegated competence. -/
def orientationAlt (exclusivelyMP delegatedByMJ : Bool) : Orientation :=
  if exclusivelyMP then .mpCoordinator else if delegatedByMJ then .ministerioJustica else .presidente

theorem orientation_reading_differs (a b : Bool) :
    orientation a b ≠ orientationAlt a b ↔ (a = true ∧ b = true) := by
  cases a <;> cases b <;> simp [orientation, orientationAlt]

inductive Appointer where | joint | presidentAlone
  deriving DecidableEq, Repr

/-- Source: Lei 62/2013 [decreto] art. 104 n.º 3, 4 (vigor 2025-07-25). The administrator is appointed from the Ministry's list of apt candidates, jointly by the president and the coordinating prosecutor; if a joint appointment is not possible, by the president alone after hearing the prosecutor. -/
def appointmentLawful (a : Appointer) (jointPossible heardMP fromList : Bool) : Bool :=
  fromList && (match a with
    | .joint => jointPossible
    | .presidentAlone => !jointPossible && heardMP)

/-- Source: Lei 62/2013 [decreto] art. 104 n.º 3 (vigor 2025-07-25). The commission of service lasts three years. -/
def administratorTermEnd (start : Date) : Date := addYears start 3

theorem appointment_requires_list (a : Appointer) (j h : Bool) : appointmentLawful a j h false = false := by
  cases a <;> simp [appointmentLawful]

/-! ## Art. 109: consultative council of the comarca -/

/-- Number of members of each category in a council (art. 109 n.º 2). -/
structure Council where
  president : Nat
  coordinator : Nat
  administrator : Nat
  judgeRep : Nat
  mpRep : Nat
  officerRep : Nat
  lawyerRep : Nat
  solicitorRep : Nat
  municipalities : Nat
  users : Nat

/-- Source: Lei 62/2013 [decreto] art. 109 n.º 2 (vigor 2017-01-01). One member in each of a) to h), two municipal representatives and at most three co-opted user representatives. -/
def councilComposed (c : Council) : Bool :=
  c.president == 1 && c.coordinator == 1 && c.administrator == 1 && c.judgeRep == 1 && c.mpRep == 1 &&
  c.officerRep == 1 && c.lawyerRep == 1 && c.solicitorRep == 1 && c.municipalities == 2 && decide (c.users ≤ 3)

def Council.size (c : Council) : Nat :=
  c.president + c.coordinator + c.administrator + c.judgeRep + c.mpRep + c.officerRep + c.lawyerRep +
    c.solicitorRep + c.municipalities + c.users

theorem council_size_bounds (c : Council) (h : councilComposed c = true) : 10 ≤ c.size ∧ c.size ≤ 13 := by
  simp [councilComposed] at h
  obtain ⟨⟨⟨⟨⟨⟨⟨⟨⟨h1, h2⟩, h3⟩, h4⟩, h5⟩, h6⟩, h7⟩, h8⟩, h9⟩, h10⟩ := h
  simp [Council.size]; omega

/-- Source: Lei 62/2013 [decreto] art. 109 n.º 3 (vigor 2017-01-01). Ordinary meetings once per quarter: two consecutive ordinary meetings are at most three months apart. -/
def ordinaryMeetingGapOk (previous next : Date) : Bool := decide (previous ≤ next ∧ next ≤ addMonths previous 3)

/-- Source: Lei 62/2013 [decreto] art. 109 n.º 3 (vigor 2017-01-01). An extraordinary meeting is convened by the president on his initiative or when at least one third of the members request it. -/
def requestSufficient (requesting members : Nat) : Bool := decide (members ≤ 3 * requesting)

/-- Roles of council members for art. 109 n.º 5. -/
inductive CouncilRole where
  | president | coordinator | administrator | judgeRep | mpRep | officerRep | lawyerRep | solicitorRep
  | municipalRep | userRep
  deriving DecidableEq, Repr

/-- Source: Lei 62/2013 [decreto] art. 109 n.º 5 (vigor 2017-01-01). Offices are unpaid; allowances are paid on request only to the representatives of alíneas d) to h), when the meeting implies travel between municipalities. -/
def allowanceDue (r : CouncilRole) (requested travelBetweenMunicipalities : Bool) : Bool :=
  (match r with
   | .judgeRep | .mpRep | .officerRep | .lawyerRep | .solicitorRep => true
   | _ => false) && requested && travelBetweenMunicipalities

theorem no_allowance_for_municipal_rep (a b : Bool) : allowanceDue .municipalRep a b = false := by
  simp [allowanceDue]

/-! ## Art. 120: special competence of the central criminal investigation court -/

inductive CrimeKind where
  | contraPazHumanidade | organizacaoTerrorista | segurancaEstado | segurancaEstadoEleitoral
  | traficoDistribuicaoDireta | traficoOutro | associacaoTrafico | branqueamento
  | corrupcao | peculato | recebimentoIndevido | traficoInfluencia | participacaoEconomica | prevaricacao
  | insolvenciaDolosa | administracaoDanosaSectorPublico | fraudeSubsidio
  | econFinanceira | outro
  deriving DecidableEq, Repr

structure Offence where
  kind : CrimeKind
  /-- maximum abstract penalty, in months -/
  maxPenaltyMonths : Nat
  organised : Bool
  international : Bool
  /-- strictly military crime (n.º 5) -/
  strictlyMilitary : Bool

/-- Source: Lei 62/2013 [decreto] art. 120 n.º 1 a) a k) (vigor 2026-03-29). The list of crimes of n.º 1 (prevaricação only when punishable above 2 years; economic-financial crimes when organised or of international dimension). -/
def listedCrime (o : Offence) : Bool :=
  match o.kind with
  | .contraPazHumanidade | .organizacaoTerrorista | .segurancaEstado => true
  | .traficoOutro | .associacaoTrafico | .branqueamento => true
  | .corrupcao | .peculato | .recebimentoIndevido | .traficoInfluencia | .participacaoEconomica => true
  | .prevaricacao => decide (24 < o.maxPenaltyMonths)
  | .insolvenciaDolosa | .administracaoDanosaSectorPublico | .fraudeSubsidio => true
  | .econFinanceira => o.organised || o.international
  | .segurancaEstadoEleitoral | .traficoDistribuicaoDireta | .outro => false

/-- Spread of the criminal activity. -/
inductive Spread where
  | oneComarca
  /-- several comarcas, all in the area of the Relação of Lisbon -/
  | severalComarcasLisbonRelacao
  /-- several comarcas, all in the area of one other Relação -/
  | severalComarcasOneRelacao
  | severalRelacoes
  deriving DecidableEq, Repr

inductive Forum where
  | tcic | juizoInstrucaoSedeRelacao | tcicAndPortoMilitar | ordinary
  deriving DecidableEq, Repr

/-- Source: Lei 62/2013 [decreto] art. 120 n.º 1, 2, 3, 5 (vigor 2026-03-29). Which court has the investigation competence: the central court (several Relações; Lisbon municipality; several comarcas of the Lisbon Relação; art. 119 n.º 1 competence in Lisbon; the Decreto-Lei 25/2026 competence), the investigation court of the seat of the Relação for several comarcas of another single Relação, and for strictly military crimes the central court and the Porto unit. `art119n1` says that the facts fall under the competence of art. 119 n.º 1 (input); `dl25_2026` the competence of art. 3 n.º 2 of DL 25/2026. -/
def investigationForum (o : Offence) (s : Spread) (art119n1 lisbonMunicipality dl25_2026 : Bool) : Forum :=
  if o.strictlyMilitary && art119n1 then .tcicAndPortoMilitar
  else if listedCrime o && decide (s = .severalRelacoes) then .tcic
  else if art119n1 && lisbonMunicipality then .tcic
  else if listedCrime o && decide (s = .severalComarcasLisbonRelacao) then .tcic
  else if dl25_2026 then .tcic
  else if listedCrime o && decide (s = .severalComarcasOneRelacao) then .juizoInstrucaoSedeRelacao
  else .ordinary

/-- Source: Lei 62/2013 [decreto] art. 120 n.º 1 d) (vigor 2026-03-29). Direct distribution to the consumer is excluded from the central court competence, association for trafficking is not. -/
theorem direct_distribution_not_listed (m : Nat) (b c : Bool) :
    listedCrime ⟨.traficoDistribuicaoDireta, m, b, c, false⟩ = false ∧
    listedCrime ⟨.associacaoTrafico, m, b, c, false⟩ = true := by
  simp [listedCrime]

/-- Source: Lei 62/2013 [decreto] art. 120 n.º 1 f) (vigor 2026-03-29). Prevaricação is listed only above two years: two years exactly is out, 25 months in. -/
theorem prevaricacao_threshold :
    listedCrime ⟨.prevaricacao, 24, false, false, false⟩ = false ∧
    listedCrime ⟨.prevaricacao, 25, false, false, false⟩ = true := by
  decide

/-- Art. 120 n.º 3 gives the seat-of-Relação courts only the cases of other Relações: for several comarcas of the Lisbon Relação the central court is competent. -/
theorem lisbon_relacao_goes_to_tcic (o : Offence) (h : listedCrime o = true) (hm : o.strictlyMilitary = false) :
    investigationForum o .severalComarcasLisbonRelacao false false false = .tcic := by
  simp [investigationForum, h, hm]

theorem other_relacao_goes_to_seat (o : Offence) (h : listedCrime o = true) (hm : o.strictlyMilitary = false) :
    investigationForum o .severalComarcasOneRelacao false false false = .juizoInstrucaoSedeRelacao := by
  simp [investigationForum, h, hm]

/-! ## Art. 124: family and minors courts -/

/-- Source: Lei 62/2013 [decreto] art. 124 n.º 2 b) (vigor 2017-01-01). Tutelary measures apply to facts qualified as crime committed by a minor of 12 to under 16 (completed years). -/
def tutelaryAge (ageAtFact : Nat) : Bool := decide (12 ≤ ageAtFact ∧ ageAtFact < 16)

/-- Source: Lei 62/2013 [decreto] art. 124 n.º 3, 4 (vigor 2017-01-01). The competence of the family and minors court ceases when effective imprisonment is imposed in criminal proceedings for a crime committed at 16 or 17, or when the minor turns 18 before the first-instance decision; the process is then not started or is archived. -/
def familyCourtCompetenceCeases (ageAtFact : Nat) (effectiveImprisonment : Bool) (ageAtDecision : Nat) : Bool :=
  (decide (16 ≤ ageAtFact ∧ ageAtFact < 18) && effectiveImprisonment) || decide (18 ≤ ageAtDecision)

/-- Source: Lei 62/2013 [decreto] art. 124 n.º 3, 4 (vigor 2017-01-01). If the competence ceases the process is not started or is archived. -/
def tutelaryProcessMustEnd (ageAtFact : Nat) (effectiveImprisonment : Bool) (ageAtDecision : Nat) : Bool :=
  familyCourtCompetenceCeases ageAtFact effectiveImprisonment ageAtDecision

inductive MinorsForum where
  | familyMinors | localCriminalOrGeneric | localCivilOrGeneric | genericUrgent
  deriving DecidableEq, Repr

/-- Source: Lei 62/2013 [decreto] art. 124 n.º 5, 6 (vigor 2017-01-01). Outside the family and minors jurisdiction the tutelary educational proceedings go to the local criminal or generic court, the promotion and protection proceedings to the local civil or generic court; urgent acts are done by the generic court when the family court is in a different municipality. -/
def minorsForum (hasFamilyCourt urgent familyCourtInOtherMunicipality tutelary : Bool) : MinorsForum :=
  if urgent && hasFamilyCourt && familyCourtInOtherMunicipality then .genericUrgent
  else if hasFamilyCourt then .familyMinors
  else if tutelary then .localCriminalOrGeneric else .localCivilOrGeneric

/-- With inclusive bands age 16 would be both within art. 124 n.º 2 b) and n.º 3 a); the half-open reading avoids it. -/
theorem inclusive_reading_overlaps_16 :
    (12 ≤ 16 ∧ 16 ≤ 16) ∧ (16 ≤ 16 ∧ 16 ≤ 18) ∧ tutelaryAge 16 = false := by
  decide

/-- Turning 18 before the first-instance decision always ends the competence. -/
theorem age18_at_decision_ends (a : Nat) (e : Bool) (d : Nat) (h : 18 ≤ d) :
    familyCourtCompetenceCeases a e d = true := by
  simp [familyCourtCompetenceCeases, h]

/-! ## Art. 130: local courts and small-crime courts -/

/-- Source: Lei 62/2013 [decreto] art. 130 n.º 1 (vigor 2019-02-20). Local civil, local criminal and generic courts are competent in their area for causes not assigned to other courts or to a court of enlarged territorial competence. -/
def localCourtCompetent (inTheirArea assignedElsewhere : Bool) : Bool := inTheirArea && !assignedElsewhere

/-- Source: Lei 62/2013 [decreto] art. 130 n.º 2 a), b), c) (vigor 2019-02-20). Local courts do the criminal investigation where there is no investigation court or judge (a), inquiry jurisdictional functions outside the municipalities hosting an investigation court (b), and enforcement functions where there is no enforcement court (c). -/
def localCourtResidual (hasInvestigationCourt municipalityHostsInvestigation hasEnforcementCourt : Bool) :
    Bool × Bool × Bool :=
  (!hasInvestigationCourt, !municipalityHostsInvestigation, !hasEnforcementCourt)

/-- Forms of criminal procedure. -/
inductive ProcessForm where | comum | sumario | abreviado | sumarissimo
  deriving DecidableEq, Repr

/-- Source: Lei 62/2013 [decreto] art. 130 n.º 4 (vigor 2019-02-20). Small-crime courts try summary, abbreviated and special (sumaríssimo) proceedings, and appeals of administrative decisions in contraordenação cases when the applicable coima is at most 15 000 euros (1 500 000 cents), whatever the accessory sanction. -/
def smallCrimeCourtCompetent (form : ProcessForm) (isContraordenacaoAppeal : Bool) (coimaCents : Cents) : Bool :=
  (!isContraordenacaoAppeal && decide (form ≠ .comum)) ||
    (isContraordenacaoAppeal && decide (coimaCents ≤ 1500000))

theorem coima_15000_boundary :
    smallCrimeCourtCompetent .comum true 1500000 = true ∧ smallCrimeCourtCompetent .comum true 1500001 = false := by
  decide

/-! ## Art. 142: archive -/

inductive ArchiveKind where
  | civil | criminalNonConviction | interruptedInstance | inquiryArchived | otherMP
  deriving DecidableEq, Repr

/-- Source: Lei 62/2013 [decreto] art. 142 n.º 1 (vigor 1900-01-01). A process is `findo` for archive purposes three months after the final non-appealable decision (civil), after the acquittal or other non-conviction, the extinction of the penalty or security measure (criminal), or after the order closing the inquiry; immediately upon interruption of the instance or when the purpose of the MP's other processes is met. `event` is the date of the relevant event. -/
def processFindo (k : ArchiveKind) (event today : Date) : Bool :=
  match k with
  | .civil | .criminalNonConviction | .inquiryArchived => decide (addMonths event 3 < today)
  | .interruptedInstance | .otherMP => decide (event ≤ today)

/-- Source: Lei 62/2013 [decreto] art. 142 n.º 2 (vigor 1900-01-01). Files enter the archive after MP supervision and the correição, unless archiving is automatic by the information system. -/
def mayEnterArchive (findo mpSupervised correicaoDone automatic : Bool) : Bool :=
  findo && (automatic || (mpSupervised && correicaoDone))

theorem civil_not_findo_on_third_month (e : Date) : processFindo .civil e (addMonths e 3) = false := by
  simp [processFindo]
  exact Nat.lt_irrefl _

/-! ## Art. 172, 173, 177, 178, 181: transitional periods -/

/-- Source: Lei 62/2013 [decreto] art. 172 (vigor 1900-01-01). The president, coordinating prosecutor and administrator are appointed at least six months before the implementation of the comarca. -/
def managementAppointedOnTime (appointed implementation : Date) : Bool := decide (appointed ≤ subMonths implementation 6)

/-- Source: Lei 62/2013 [decreto] art. 173 (vigor 1900-01-01). The consultative council is constituted within three months after the implementation of the comarca. -/
def councilConstitutedOnTime (implementation constituted : Date) : Bool := decide (constituted ≤ addMonths implementation 3)

/-- Source: Lei 62/2013 [decreto] art. 177 (vigor 1900-01-01). Changes to the initial staff tables are possible only after a period of 12 months from the implementation of the comarca. -/
def staffTableChangeAllowed (implementation today : Date) : Bool := decide (addMonths implementation 12 < today)

/-- Source: Lei 62/2013 [decreto] art. 178 (vigor 1900-01-01). In the year of implementation the management report of art. 108 n.º 2 f) is prepared after six months from the installation. -/
def managementReportMayBePrepared (installation today : Date) : Bool := decide (addMonths installation 6 < today)

/-- Source: Lei 62/2013 [decreto] art. 181 (vigor 1900-01-01). The Government approves the regulating decree-law within 60 days of publication of the law. -/
def regulationDeadline (publication : Date) : Date := Date.addDays publication 60

/-- Spent: the 60 days from 2013-08-26 (publication of the law) ended on 2013-10-25. -/
theorem regulationDeadline_2013 : regulationDeadline ⟨2013, 8, 26⟩ = ⟨2013, 10, 25⟩ := by decide

theorem report_in_next_year_if_installed_after_june :
    (addMonths ⟨2014, 9, 1⟩ 6).y = 2015 := by decide

/-! ## Art. 183: placement of judges -/

/-- A candidate judge de direito. -/
structure JudgeCand where
  id : Nat
  yearsOfService : Nat
  rating : Rating
  deriving Repr

inductive SeatTier where | high | ordinary
  deriving DecidableEq, Repr

/-- Source: Lei 62/2013 [decreto] art. 183 n.º 1, 2 (vigor 2017-01-01). Requirements: over 10 years of service and at least Bom com distinção for the courts of n.º 1 (high tier); over five years and at least Bom for those of n.º 2. -/
def meetsRequirements (t : SeatTier) (j : JudgeCand) : Bool :=
  match t with
  | .high => decide (10 < j.yearsOfService) && decide (3 ≤ j.rating.toNat)
  | .ordinary => decide (5 < j.yearsOfService) && decide (2 ≤ j.rating.toNat)

/-- Source: Lei 62/2013 [decreto] art. 183 n.º 3 (vigor 2017-01-01). Factors in decreasing order of preference: classification, then seniority. `better a b` is true if `a` is preferred to `b`. -/
def better (a b : JudgeCand) : Bool :=
  decide (b.rating.toNat < a.rating.toNat) ||
    (decide (a.rating.toNat = b.rating.toNat) && decide (b.yearsOfService < a.yearsOfService))

def bestOf : List JudgeCand → Option JudgeCand
  | [] => none
  | j :: js => match bestOf js with
    | none => some j
    | some k => if better k j then some k else some j

/-- Source: Lei 62/2013 [decreto] art. 183 n.º 3, 4 (vigor 2017-01-01). The judge nominated: the best of those meeting the requirements; if none meets them, the best of all candidates by the same factors. -/
def nominate (t : SeatTier) (cands : List JudgeCand) : Option JudgeCand :=
  match cands.filter (meetsRequirements t) with
  | [] => bestOf cands
  | qs => bestOf qs

/-- Source: Lei 62/2013 [decreto] art. 183 n.º 5 (vigor 2017-01-01). Loss of the requirements of n.º 1 or 2 puts the seat up for competition in the next judicial movement. -/
def mustBeOpened (t : SeatTier) (holder : JudgeCand) : Bool := !meetsRequirements t holder

theorem high_tier_strict_10 (j : JudgeCand) (h : j.yearsOfService = 10) : meetsRequirements .high j = false := by
  simp [meetsRequirements, h]

theorem high_implies_ordinary (j : JudgeCand) (h : meetsRequirements .high j = true) :
    meetsRequirements .ordinary j = true := by
  simp [meetsRequirements] at *; omega

theorem bestOf_mem : ∀ (l : List JudgeCand) (j : JudgeCand), bestOf l = some j → j ∈ l
  | [], j, h => by simp [bestOf] at h
  | x :: xs, j, h => by
    unfold bestOf at h
    cases hb : bestOf xs with
    | none => rw [hb] at h; simp at h; simp [h]
    | some k =>
      rw [hb] at h
      have hk := bestOf_mem xs k hb
      by_cases hc : better k x = true
      · simp [hc] at h; subst h; simp [hk]
      · simp [hc] at h; subst h; simp

/-- When some candidate meets the requirements, the nominee is a candidate who meets them (the fall-back of n.º 4 is
not used). -/
theorem nominate_qualified (t : SeatTier) (cands : List JudgeCand) (j : JudgeCand)
    (hq : ∃ q ∈ cands, meetsRequirements t q = true) (h : nominate t cands = some j) :
    j ∈ cands ∧ meetsRequirements t j = true := by
  obtain ⟨q, hq1, hq2⟩ := hq
  have hne : cands.filter (meetsRequirements t) ≠ [] := by
    intro he
    have : q ∈ cands.filter (meetsRequirements t) := List.mem_filter.mpr ⟨hq1, hq2⟩
    rw [he] at this; simp at this
  unfold nominate at h
  generalize hf : cands.filter (meetsRequirements t) = f at h hne
  cases f with
  | nil => exact absurd rfl hne
  | cons x xs =>
    have hm := bestOf_mem _ _ h
    have : j ∈ cands.filter (meetsRequirements t) := by rw [hf]; exact hm
    exact List.mem_filter.mp this

end Law.Acts.Lei_62_2013.P006
