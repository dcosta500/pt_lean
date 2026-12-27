import Law.Common
import Law.Prazos.Auxiliares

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
* Dates are `Law.Date`. "N anos/meses" are added with the day clamped to the length of the month
  (`addMonths`, CC art. 279 c)). A period counted from an event or a date (arts. 58, 61, 90 n.º 4,
  92, 99, 104, 142, 173, 177, 178) ends at the end of the corresponding day: that day still counts,
  and what follows from the end of the period holds only on the day after it.
* The diploma has no counting rule of its own. A last day or fixed date for an act passes from a
  Sunday or holiday to the next working day (CC arts. 279 e) and 296; arts. 90 n.º 3, 91 n.º 2, 173
  and 181). Durations (arts. 58, 61, the commissions), periodicities and the advance of art. 172 do
  not. The calendar is the national one: regional and municipal holidays are not in it.
* Art. 48: the quorum is "pelo menos três quartos dos juízes em exercício", i.e. `4 * present >= 3 * inOffice`.
  Art. 48 n.º 4 does not say on which side the most senior judge sits, so it is a parameter.
* Art. 58 n.º 2: "decorridos dois anos sobre a data da sua criação": the positions are extinct only
  after the second anniversary of their creation.
* Art. 61: the five-year term runs from the inauguration (`posse`); the outgoing president is in
  office until the successor takes office, so there is no bound if the successor never does.
  "Não sendo admitida a reeleição" is read as: whoever held the office is not eligible again. The
  other reading only bars re-election for the following term.
* Art. 90 n.º 3 and art. 91 n.º 2: only the last day is fixed, so an earlier act is in time, also
  one done in the year before. 28 February is read literally (also in leap years). Art. 90 n.º 2:
  "periodicidade trimestral" is read as: two consecutive meetings are at most three months apart.
* Art. 92 n.º 2 a) and 99 n.º 2 a) require "classificação de Muito bom em anterior classificação de
  serviço": read as some earlier classification (input `hadMuitoBom`). The b) limbs require the LAST
  classification to be Muito bom. Art. 183 "não inferior a Bom com distinção": classifications are
  ordered Medíocre < Suficiente < Bom < Bom com distinção < Muito bom (the scale of Lei 21/1985
  art. 32).
* Art. 98 and 103: the 20 working days are counted as in an administrative procedure (CPA art. 87,
  national calendar), without the day of the notification. The text excludes no earlier act, so an
  appeal filed before the notification is in time.
* Art. 104 n.º 2: if both exceptions a) and b) apply to a matter (a delegated competence in a matter exclusively of the
  Ministério Público) the article does not say which prevails; b) is given priority because it says "apenas sob a sua
  direção". `orientation_reading_differs` shows the two readings differ exactly there.
* Art. 109 n.º 2 j): "no máximo de três"; art. 109 n.º 3: "uma vez por trimestre" is read as one
  meeting in each quarter of the civil year (the judicial year is the civil year, art. 27); the
  other reading is a gap of at most three months (`meeting_readings_differ`). The president MAY
  convene on request of one third of the members; whether he MUST is not said, so
  `requestSufficient` only says that the request reaches the one-third threshold.
* Art. 120: "pena superior a 2 anos" is read as the maximum abstract penalty above 24 months. The
  competence of art. 119 n.º 1 (not in this batch) is an input, `art119n1`, and every case of
  n.ºs 1, 2 a) and b), 3 and 5 is within it; only the competence of DL 25/2026 (n.º 2 c)) does not
  need it. In n.º 3 "sem prejuízo da alínea b) do número anterior" gives the Lisbon-Relação case
  to the central court. n.º 6 adds the judge of the area for urgent acts of the inquiry
  (`forumsForAct`).
* Art. 124 n.º 2 b): "entre os 12 e os 16 anos" and n.º 3 a) "entre os 16 e os 18 anos" are read as the half-open bands
  [12,16) and [16,18) of completed years. With inclusive bands age 16 would be in both (`inclusive_reading_overlaps_16`).
* Art. 124 n.º 3 is applied to the tutelary educational proceedings only: its a) concerns them, the
  same rule is in Lei 166/1999 art. 28 n.º 2, and Lei 147/1999 arts. 5 a) and 63 let a protection
  measure last past 18. The letter of n.º 3 does not distinguish: under it the cessation also
  reaches the promotion and protection proceedings. In b) the 18 years are completed on the
  birthday, so a decision of that day is not after it.
* Art. 130 n.º 4 b) takes its appeals from n.º 2 d), so those assigned to a specialised court or to
  one of enlarged territorial competence are out.
* Art. 142 n.º 1 c) and e): the process is `findo` from the day the event occurs.
* Art. 183: "mais de 10 anos" and "mais de cinco anos" are counted between the day from which the
  service counts and the day of the appointment, so the anniversary is not yet enough. The service
  is taken as uninterrupted, and the seniority of n.º 3 as running from the same day.

## Findings
None.

## Left out
Art. 92 n.º 3 (no vacancy opened), art. 104 n.º 5 (candidate requirements fixed elsewhere); art. 90
n.º 1, 5, 6 (strategic objectives content, incentive decree-law); art. 91 n.º 1, 3, 5, 6 (content of
objectives: judgment); the renewal of the commissions (arts. 93 and 100, not in this batch); art. 99
n.º 3, 4; art. 109 n.º 4 beyond voting; art. 120 n.º 4 (creation of juízos depends on the "movimento
processual"); art. 124 n.º 1 and n.º 2 a), c), d), e) (lists of competences); art. 130 n.º 2 e), f),
n.º 3, n.º 5, 6 (content of the duties of the juízos de proximidade); art. 183 n.º 5 beyond the
predicate `mustBeOpened`.
-/

namespace Law.Acts.Lei_62_2013.P006

open Law
open Law.Prazos (addMonths mesesAntes passaFim fimDoPrazo calendario cpaEnd cpa_ge_cont)

/-- Classification of service of judges and prosecutors, ordered. -/
inductive Rating where
  | mediocre | suficiente | bom | bomComDistincao | muitoBom
  deriving DecidableEq, Repr

def Rating.toNat : Rating → Nat
  | .mediocre => 0 | .suficiente => 1 | .bom => 2 | .bomComDistincao => 3 | .muitoBom => 4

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

/-- Extinct once the two years are complete, after the second anniversary of the creation.
Source: Lei 62/2013 [decreto] art. 58 n.º 2 (vigor 1900-01-01). -/
def positionsExtinct (created today : Date) : Bool := decide (addMonths created (12 * 2) < today)

/-- Created on 10 March 2024, the positions still exist on 10 March 2026. -/
example : positionsExtinct ⟨2024, 3, 10⟩ ⟨2026, 3, 10⟩ = false ∧
    positionsExtinct ⟨2024, 3, 10⟩ ⟨2026, 3, 11⟩ = true := by
  decide +kernel

/-- Source: Lei 62/2013 [decreto] art. 58 n.º 2, 3 (vigor 1900-01-01). A judge appointed to such a position stays outside the establishment until he fills the vacancy that falls to him (art. 57 n.º 3, input); appointment follows the general rules of filling vacancies. -/
def judgeStaysOutside (appointedUnderArt58 filledVacancy : Bool) : Bool :=
  appointedUnderArt58 && !filledVacancy

/-! ## Art. 61: term of the President of the STJ -/

/-- Last day of the term of five years from the inauguration.
Source: Lei 62/2013 [decreto] art. 61 n.º 1 (vigor 1900-01-01). -/
def presidentTermEnd (posse : Date) : Date := addMonths posse (12 * 5)

/-- Reading: whoever already held the office is not eligible; the other reading only bars the
following term.
Source: Lei 62/2013 [decreto] art. 61 n.º 1 (vigor 1900-01-01). -/
def presidentEligible (previousTerms : Nat) : Bool := previousTerms == 0

/-- In office from the inauguration until the successor takes office, also after the five years.
Source: Lei 62/2013 [decreto] art. 61 n.º 2 (vigor 1900-01-01). -/
def presidentInOffice (posse : Date) (successorPosse : Option Date) (today : Date) : Bool :=
  decide (posse ≤ today) && !(successorPosse.any fun s => decide (s ≤ today))

theorem president_stays_until_successor (posse s today : Date) (h1 : posse ≤ today)
    (h2 : today < s) : presidentInOffice posse (some s) today = true := by
  have h3 : ¬ s ≤ today := Nat.not_le.mpr h2
  simp [presidentInOffice, h1, h3]

theorem president_ends_with_successor (posse s today : Date) (h : s ≤ today) :
    presidentInOffice posse (some s) today = false := by
  simp [presidentInOffice, h]

/-! ## Art. 90: strategic objectives -/

/-- Articulated by 15 July of `year`, the one before the judicial year of the objectives; an
earlier act is in time.
Source: Lei 62/2013 [decreto] art. 90 n.º 3 (vigor 2017-01-01). -/
def objectivesArticulatedOnTime (year : Nat) (done : Date) : Bool :=
  decide (done ≤ passaFim ⟨year, 7, 15⟩)

/-- Source: Lei 62/2013 [decreto] art. 90 n.º 2 (vigor 2017-01-01). Monitoring meetings are quarterly: two consecutive meetings are at most three months apart. -/
def monitoringGapOk (previous next : Date) : Bool := decide (previous ≤ next ∧ next ≤ addMonths previous 3)

/-- The review is overdue once the third anniversary of the last one has passed.
Source: Lei 62/2013 [decreto] art. 90 n.º 4 (vigor 2017-01-01). -/
def referenceValuesReviewDue (lastReview today : Date) : Bool :=
  decide (addMonths lastReview (12 * 3) < today)

/-- Late only after 15 July, or after the working day to which it passes. -/
theorem articulation_late_after_end (year : Nat) (d : Date) (h : passaFim ⟨year, 7, 15⟩ < d) :
    objectivesArticulatedOnTime year d = false :=
  decide_eq_false (Nat.not_le.mpr h)

/-- 15 July 2029 is a Sunday. -/
example : objectivesArticulatedOnTime 2029 ⟨2029, 7, 16⟩ = true ∧
    objectivesArticulatedOnTime 2029 ⟨2029, 7, 17⟩ = false := by
  decide +kernel

/-! ## Art. 91: objectives of the comarca -/

/-- Proposals submitted by 31 January of `year`; an earlier submission is in time.
Source: Lei 62/2013 [decreto] art. 91 n.º 2 (vigor 2025-07-25). -/
def proposalOnTime (year : Nat) (submitted : Date) : Bool :=
  decide (submitted ≤ passaFim ⟨year, 1, 31⟩)

/-- Homologation by 28 February of `year` (read literally also in leap years).
Source: Lei 62/2013 [decreto] art. 91 n.º 2 (vigor 2025-07-25). -/
def homologationOnTime (year : Nat) (homologated : Date) : Bool :=
  decide (homologated ≤ passaFim ⟨year, 2, 28⟩)

/-- Source: Lei 62/2013 [decreto] art. 91 n.º 4 (vigor 2025-07-25). Objectives may not impose, limit or condition the decisions in concrete cases, on the merits or on the choice of the procedural form. -/
def objectiveLawful (conditionsMerits conditionsProceduralForm : Bool) : Bool :=
  !conditionsMerits && !conditionsProceduralForm

/-- In a leap year, 29 February is after the literal deadline for homologation. -/
theorem leap_29_february_late : homologationOnTime 2024 ⟨2024, 2, 29⟩ = false := by
  decide +kernel

/-- In 2027 both dates are Sundays; proposals handed in during 2025 for 2026 are in time. -/
example : [1, 2].map (fun d => proposalOnTime 2027 ⟨2027, 2, d⟩) = [true, false] ∧
    [1, 2].map (fun d => homologationOnTime 2027 ⟨2027, 3, d⟩) = [true, false] ∧
    proposalOnTime 2026 ⟨2025, 12, 30⟩ = true := by
  decide +kernel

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
  decide (start ≤ today ∧ today ≤ addMonths start (12 * 3)) && !endedByCsm

/-- A commission begun on 10 March 2024 is still running on 10 March 2027. -/
example : presidentCommissionActive ⟨2024, 3, 10⟩ ⟨2027, 3, 10⟩ false = true ∧
    presidentCommissionActive ⟨2024, 3, 10⟩ ⟨2027, 3, 11⟩ false = false := by
  decide +kernel

/-- Lower-rank limb b): 15 years is a non-strict bound; 14 years does not qualify. -/
theorem commission_b_needs_15 (c : Candidate) (h : c.higherEffective = false) (hb : c.lowerEffective = true)
    (h14 : c.yearsOfService < 15) : commissionRequirement c = false := by
  simp [commissionRequirement, h, hb]; omega

theorem commission_b_exactly_15 (c : Candidate) (h : c.higherEffective = false) (hb : c.lowerEffective = true)
    (h15 : c.yearsOfService = 15) (hr : c.lastRating = .muitoBom) : commissionRequirement c = true := by
  simp [commissionRequirement, h, hb, h15, hr]

/-! ## Art. 98 and 103: necessary appeal -/

/-- Last day to appeal: 20 working days after the notification, counted as in `fimDiasUteis` (day
numbers are `Date.toDays`).
Source: Lei 62/2013 [decreto] art. 98 (vigor 2017-01-01). -/
def appealLastDay (notified : Date) : Nat := cpaEnd calendario false notified.toDays 20

/-- Source: Lei 62/2013 [decreto] art. 98 (vigor 2017-01-01). Administrative acts and regulations of the comarca president may be appealed to the CSM within 20 working days; the appeal is necessary and has no suspensive effect. -/
def appealToCsmOnTime (notified filed : Date) : Bool :=
  decide (filed.toDays ≤ appealLastDay notified)

/-- Source: Lei 62/2013 [decreto] art. 103 (vigor 2017-01-01). Acts and regulations of the coordinating prosecutor may be appealed to the CSMP within 20 working days; necessary appeal, no suspensive effect. -/
def appealToCsmpOnTime (notified filed : Date) : Bool := appealToCsmOnTime notified filed

/-- Source: Lei 62/2013 [decreto] art. 98 (vigor 2017-01-01). The appeal does not suspend the effects of the act (also art. 103). -/
def appealSuspendsAct : Bool := false

theorem appeal_at_least_20_days (n : Date) : n.toDays + 20 ≤ appealLastDay n :=
  cpa_ge_cont calendario n.toDays 20

theorem appeal_deadline_after_notification (n : Date) : n.toDays < appealLastDay n := by
  have := appeal_at_least_20_days n
  omega

/-- Filing is possible on the last working day, never after. -/
theorem appeal_late (n f : Date) (h : appealLastDay n < f.toDays) :
    appealToCsmOnTime n f = false := by
  simp [appealToCsmOnTime]
  omega

/-! ## Art. 99: coordinating prosecutor -/

/-- Source: Lei 62/2013 [decreto] art. 99 n.º 2 (vigor 1900-01-01). The coordinating prosecutor is chosen by the CSMP among prosecutors who are procuradores-gerais-adjuntos with a previous Muito bom, or procuradores da República with 15 years of service and last classification Muito bom. -/
def coordinatorCandidateOk (c : Candidate) : Bool := commissionRequirement c

/-- Source: Lei 62/2013 [decreto] art. 99 n.º 2 (vigor 1900-01-01). The commission of service lasts three years. -/
def coordinatorTermEnd (start : Date) : Date := addMonths start (12 * 3)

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
def administratorTermEnd (start : Date) : Date := addMonths start (12 * 3)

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

/-- Quarter of the civil year, 1 to 4. -/
def quarterOf (d : Date) : Nat := (d.m + 2) / 3

/-- Quarter `q` of `year` is over and had no ordinary meeting.
Source: Lei 62/2013 [decreto] art. 109 n.º 3 (vigor 2017-01-01). -/
def quarterWithoutMeeting (year q : Nat) (meetings : List Date) (today : Date) : Bool :=
  decide (year * 4 + q < today.y * 4 + quarterOf today) &&
    !meetings.any fun d => d.y == year && quarterOf d == q

/-- The other reading of "uma vez por trimestre": two consecutive ordinary meetings are at most
three months apart.
Source: Lei 62/2013 [decreto] art. 109 n.º 3 (vigor 2017-01-01). -/
def ordinaryMeetingGapOk (previous next : Date) : Bool :=
  decide (previous ≤ next ∧ next ≤ addMonths previous 3)

/-- Meetings on 10 January and 20 May 2026 leave no quarter without one, but are more than three
months apart. -/
theorem meeting_readings_differ :
    [1, 2].map (fun q =>
        quarterWithoutMeeting 2026 q [⟨2026, 1, 10⟩, ⟨2026, 5, 20⟩] ⟨2026, 7, 1⟩) =
      [false, false] ∧
    ordinaryMeetingGapOk ⟨2026, 1, 10⟩ ⟨2026, 5, 20⟩ = false := by
  decide +kernel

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
  | tcic | juizoInstrucaoSedeRelacao | tcicAndPortoMilitar | ordinary | areaInstructionJudge
  deriving DecidableEq, Repr

/-- Which court has the investigation competence. `art119n1`: the matter is within the competence of
art. 119 n.º 1; `dl25_2026`: that of art. 3 n.º 2 of DL 25/2026, which does not depend on it.
Source: Lei 62/2013 [decreto] art. 120 n.º 1, 2, 3, 5 (vigor 2026-03-29). -/
def investigationForum (o : Offence) (s : Spread) (art119n1 lisbonMunicipality dl25_2026 : Bool) :
    Forum :=
  if art119n1 && o.strictlyMilitary then .tcicAndPortoMilitar
  else if art119n1 && listedCrime o && decide (s = .severalRelacoes) then .tcic
  else if art119n1 && lisbonMunicipality then .tcic
  else if art119n1 && listedCrime o && decide (s = .severalComarcasLisbonRelacao) then .tcic
  else if dl25_2026 then .tcic
  else if art119n1 && listedCrime o && decide (s = .severalComarcasOneRelacao) then
    .juizoInstrucaoSedeRelacao
  else .ordinary

/-- For an urgent jurisdictional act of the inquiry the instruction judge of the area where it must
be done is competent too, beside the court of the other numbers.
Source: Lei 62/2013 [decreto] art. 120 n.º 6 (vigor 2026-03-29). -/
def forumsForAct (forum : Forum) (urgentInquiryAct : Bool) : List Forum :=
  if urgentInquiryAct then [forum, .areaInstructionJudge] else [forum]

/-- Terrorism across several Relações: outside art. 119 n.º 1 the central court has no competence;
within it, an urgent act of the inquiry may also go to the judge of the area. -/
example :
    investigationForum ⟨.organizacaoTerrorista, 0, false, false, false⟩ .severalRelacoes
      false false false = .ordinary ∧
    forumsForAct (investigationForum ⟨.organizacaoTerrorista, 0, false, false, false⟩
      .severalRelacoes true false false) true = [.tcic, .areaInstructionJudge] := by
  decide +kernel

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
    investigationForum o .severalComarcasLisbonRelacao true false false = .tcic := by
  simp [investigationForum, h, hm]

theorem other_relacao_goes_to_seat (o : Offence) (h : listedCrime o = true) (hm : o.strictlyMilitary = false) :
    investigationForum o .severalComarcasOneRelacao true false false =
      .juizoInstrucaoSedeRelacao := by
  simp [investigationForum, h, hm]

/-! ## Art. 124: family and minors courts -/

/-- Source: Lei 62/2013 [decreto] art. 124 n.º 2 b) (vigor 2017-01-01). Tutelary measures apply to facts qualified as crime committed by a minor of 12 to under 16 (completed years). -/
def tutelaryAge (ageAtFact : Nat) : Bool := decide (12 ≤ ageAtFact ∧ ageAtFact < 16)

/-- Cessation of the competence in the tutelary educational proceedings (`tutelary`). `decision` is
the date of the first-instance decision or, while there is none, today. On the 18th birthday the
18 years are not yet completed before that date.
Source: Lei 62/2013 [decreto] art. 124 n.º 3 (vigor 2017-01-01). -/
def familyCourtCompetenceCeases (tutelary : Bool) (ageAtFact : Nat) (effectiveImprisonment : Bool)
    (birth decision : Date) : Bool :=
  tutelary && ((decide (16 ≤ ageAtFact ∧ ageAtFact < 18) && effectiveImprisonment) ||
    decide (addMonths birth (12 * 18) < decision))

/-- If the competence ceases the tutelary process is not started or is archived.
Source: Lei 62/2013 [decreto] art. 124 n.º 3, 4 (vigor 2017-01-01). -/
def tutelaryProcessMustEnd (ageAtFact : Nat) (effectiveImprisonment : Bool)
    (birth decision : Date) : Bool :=
  familyCourtCompetenceCeases true ageAtFact effectiveImprisonment birth decision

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

/-- Turning 18 before the first-instance decision always ends the tutelary competence. -/
theorem age18_before_decision_ends (a : Nat) (e : Bool) (birth decision : Date)
    (h : addMonths birth (12 * 18) < decision) :
    familyCourtCompetenceCeases true a e birth decision = true := by
  simp [familyCourtCompetenceCeases, h]

/-- Born on 10 March 2008: a decision of the 18th birthday is still within the competence. -/
example : familyCourtCompetenceCeases true 15 false ⟨2008, 3, 10⟩ ⟨2026, 3, 10⟩ = false ∧
    familyCourtCompetenceCeases true 15 false ⟨2008, 3, 10⟩ ⟨2026, 3, 11⟩ = true ∧
    familyCourtCompetenceCeases false 15 false ⟨2008, 3, 10⟩ ⟨2026, 3, 11⟩ = false := by
  decide +kernel

/-! ## Art. 130: local courts and small-crime courts -/

/-- Source: Lei 62/2013 [decreto] art. 130 n.º 1 (vigor 2019-02-20). Local civil, local criminal and generic courts are competent in their area for causes not assigned to other courts or to a court of enlarged territorial competence. -/
def localCourtCompetent (inTheirArea assignedElsewhere : Bool) : Bool := inTheirArea && !assignedElsewhere

/-- Residual functions of the local courts: (a) instruction where there is no investigation court or
judge; (b) the inquiry outside the municipalities with an investigation court; (c) enforcement where
there is neither an enforcement court nor another competent specialised court.
Source: Lei 62/2013 [decreto] art. 130 n.º 2 a), b), c) (vigor 2019-02-20). -/
def localCourtResidual (hasInvestigationCourt municipalityHostsInvestigation hasEnforcementCourt
    hasOtherCompetentCourt : Bool) : Bool × Bool × Bool :=
  (!hasInvestigationCourt, !municipalityHostsInvestigation,
    !(hasEnforcementCourt || hasOtherCompetentCourt))

/-- Appeals of administrative decisions in contraordenação cases are heard unless expressly assigned
to a specialised court or to one of enlarged territorial competence (`assignedElsewhere`).
Source: Lei 62/2013 [decreto] art. 130 n.º 2 d) (vigor 2019-02-20). -/
def localCourtHearsAppeal (assignedElsewhere : Bool) : Bool := !assignedElsewhere

/-- Forms of criminal procedure. -/
inductive ProcessForm where | comum | sumario | abreviado | sumarissimo
  deriving DecidableEq, Repr

/-- Small-crime courts try summary, abbreviated and sumaríssimo proceedings, and the appeals of
n.º 2 d) where the applicable coima is at most 15 000 euros, whatever the accessory sanction.
Source: Lei 62/2013 [decreto] art. 130 n.º 4 (vigor 2019-02-20). -/
def smallCrimeCourtCompetent (form : ProcessForm) (isContraordenacaoAppeal assignedElsewhere : Bool)
    (coimaCents : Cents) : Bool :=
  (!isContraordenacaoAppeal && decide (form ≠ .comum)) ||
    (isContraordenacaoAppeal && localCourtHearsAppeal assignedElsewhere &&
      decide (coimaCents ≤ 1500000))

theorem coima_15000_boundary :
    smallCrimeCourtCompetent .comum true false 1500000 = true ∧
      smallCrimeCourtCompetent .comum true false 1500001 = false := by
  decide

/-- An appeal assigned to another court, such as one against the Autoridade da Concorrência (art.
112), is outside whatever the coima. -/
example : smallCrimeCourtCompetent .comum true true 1000000 = false := by decide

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
def managementAppointedOnTime (appointed implementation : Date) : Bool :=
  decide (appointed ≤ mesesAntes implementation 6)

/-- Constituted within three months after the implementation of the comarca; the end passes from a
Sunday or holiday.
Source: Lei 62/2013 [decreto] art. 173 (vigor 1900-01-01). -/
def councilConstitutedOnTime (implementation constituted : Date) : Bool :=
  decide (constituted ≤ passaFim (addMonths implementation 3))

/-- From 15 December 2025 the three months end on Sunday, 15 March 2026. -/
example : councilConstitutedOnTime ⟨2025, 12, 15⟩ ⟨2026, 3, 16⟩ = true ∧
    councilConstitutedOnTime ⟨2025, 12, 15⟩ ⟨2026, 3, 17⟩ = false := by
  decide +kernel

/-- Source: Lei 62/2013 [decreto] art. 177 (vigor 1900-01-01). Changes to the initial staff tables are possible only after a period of 12 months from the implementation of the comarca. -/
def staffTableChangeAllowed (implementation today : Date) : Bool := decide (addMonths implementation 12 < today)

/-- Source: Lei 62/2013 [decreto] art. 178 (vigor 1900-01-01). In the year of implementation the management report of art. 108 n.º 2 f) is prepared after six months from the installation. -/
def managementReportMayBePrepared (installation today : Date) : Bool := decide (addMonths installation 6 < today)

/-- Last day for the regulating decree-law: 60 days from the publication, passed from a Sunday or
holiday.
Source: Lei 62/2013 [decreto] art. 181 (vigor 1900-01-01). -/
def regulationDeadline (publication : Date) : Date := fimDoPrazo publication 60

/-- Spent: the 60 days from 2013-08-26 (publication of the law) ended on 2013-10-25. -/
theorem regulationDeadline_2013 : regulationDeadline ⟨2013, 8, 26⟩ = ⟨2013, 10, 25⟩ := by
  decide +kernel

theorem report_in_next_year_if_installed_after_june (t : Date) (h : 6 < t.m) (h' : t.m ≤ 12) :
    (addMonths t 6).y = t.y + 1 := by
  show t.y + (t.m - 1 + 6) / 12 = t.y + 1
  omega

/-! ## Art. 183: placement of judges -/

/-- A candidate judge de direito. -/
structure JudgeCand where
  id : Nat
  /-- day from which the service as juiz de direito counts -/
  serviceStart : Date
  rating : Rating
  deriving Repr

inductive SeatTier where | high | ordinary
  deriving DecidableEq, Repr

/-- More than 10 years of service and at least Bom com distinção for the courts of n.º 1 (high
tier), more than five and at least Bom for those of n.º 2, on the day `atDate`.
Source: Lei 62/2013 [decreto] art. 183 n.º 1, 2 (vigor 2017-01-01). -/
def meetsRequirements (t : SeatTier) (atDate : Date) (j : JudgeCand) : Bool :=
  match t with
  | .high => decide (addMonths j.serviceStart (12 * 10) < atDate) && decide (3 ≤ j.rating.toNat)
  | .ordinary => decide (addMonths j.serviceStart (12 * 5) < atDate) && decide (2 ≤ j.rating.toNat)

/-- Source: Lei 62/2013 [decreto] art. 183 n.º 3 (vigor 2017-01-01). Factors in decreasing order of preference: classification, then seniority. `better a b` is true if `a` is preferred to `b`. -/
def better (a b : JudgeCand) : Bool :=
  decide (b.rating.toNat < a.rating.toNat) ||
    (decide (a.rating.toNat = b.rating.toNat) && decide (a.serviceStart < b.serviceStart))

def bestOf : List JudgeCand → Option JudgeCand
  | [] => none
  | j :: js => match bestOf js with
    | none => some j
    | some k => if better k j then some k else some j

/-- Source: Lei 62/2013 [decreto] art. 183 n.º 3, 4 (vigor 2017-01-01). The judge nominated: the best of those meeting the requirements; if none meets them, the best of all candidates by the same factors. -/
def nominate (t : SeatTier) (atDate : Date) (cands : List JudgeCand) : Option JudgeCand :=
  match cands.filter (meetsRequirements t atDate) with
  | [] => bestOf cands
  | qs => bestOf qs

/-- Only a holder who had the requirements, at the appointment or later (`hadRequirements`), can
lose them: one appointed under n.º 4 who never had them is not affected.
Source: Lei 62/2013 [decreto] art. 183 n.º 5 (vigor 2017-01-01). -/
def mustBeOpened (t : SeatTier) (hadRequirements : Bool) (today : Date) (holder : JudgeCand) :
    Bool :=
  hadRequirements && !meetsRequirements t today holder

theorem high_tier_strict_10 (atDate : Date) (j : JudgeCand)
    (h : atDate ≤ addMonths j.serviceStart (12 * 10)) :
    meetsRequirements .high atDate j = false := by
  have h' : ¬ addMonths j.serviceStart (12 * 10) < atDate := Nat.not_lt.mpr h
  simp [meetsRequirements, h']

/-- The fifth anniversary of a day comes before the tenth. -/
theorem five_years_before_ten (d : Date) : addMonths d (12 * 5) < addMonths d (12 * 10) := by
  show Date.key _ < Date.key _
  have hm : (d.m - 1 + 12 * 10) % 12 = (d.m - 1 + 12 * 5) % 12 := by omega
  have hy : (d.m - 1 + 12 * 10) / 12 = (d.m - 1 + 12 * 5) / 12 + 5 := by omega
  have hdim : ∀ y m, Date.daysInMonth y m ≤ 31 := fun y m => by
    simp only [Date.daysInMonth]
    repeat' split
    all_goals omega
  have h5 := hdim (d.y + (d.m - 1 + 12 * 5) / 12) ((d.m - 1 + 12 * 5) % 12 + 1)
  simp only [addMonths, Date.key, hm, hy]
  omega

theorem high_implies_ordinary (atDate : Date) (j : JudgeCand)
    (h : meetsRequirements .high atDate j = true) :
    meetsRequirements .ordinary atDate j = true := by
  simp only [meetsRequirements, Bool.and_eq_true, decide_eq_true_eq] at *
  exact ⟨Nat.lt_trans (five_years_before_ten j.serviceStart) h.1, by omega⟩

/-- Ten years and six months of service are more than ten; on the tenth anniversary they are not.
Who never had the requirements does not lose the seat. -/
example :
    meetsRequirements .high ⟨2026, 3, 1⟩ ⟨1, ⟨2015, 9, 1⟩, .bomComDistincao⟩ = true ∧
    meetsRequirements .high ⟨2025, 9, 1⟩ ⟨1, ⟨2015, 9, 1⟩, .bomComDistincao⟩ = false ∧
    mustBeOpened .high false ⟨2026, 3, 1⟩ ⟨2, ⟨2018, 3, 1⟩, .bom⟩ = false := by
  decide +kernel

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
theorem nominate_qualified (t : SeatTier) (atDate : Date) (cands : List JudgeCand)
    (j : JudgeCand) (hq : ∃ q ∈ cands, meetsRequirements t atDate q = true)
    (h : nominate t atDate cands = some j) :
    j ∈ cands ∧ meetsRequirements t atDate j = true := by
  obtain ⟨q, hq1, hq2⟩ := hq
  have hne : cands.filter (meetsRequirements t atDate) ≠ [] := by
    intro he
    have : q ∈ cands.filter (meetsRequirements t atDate) := List.mem_filter.mpr ⟨hq1, hq2⟩
    rw [he] at this; simp at this
  unfold nominate at h
  generalize hf : cands.filter (meetsRequirements t atDate) = f at h hne
  cases f with
  | nil => exact absurd rfl hne
  | cons x xs =>
    have hm := bestOf_mem _ _ h
    have : j ∈ cands.filter (meetsRequirements t atDate) := by
      rw [hf]
      exact hm
    exact List.mem_filter.mp this

end Law.Acts.Lei_62_2013.P006
