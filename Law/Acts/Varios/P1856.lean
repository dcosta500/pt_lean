import Law.Common

/-!
# Miscellaneous acts, batch 1856

Articles from Portaria 21/2023 (energy training programme), DLR 7/1999/A (Azores civil-protection and fire service,
SRPCBA), DLR 19/2010/M (Madeira special inspection career), DLR 20/2010/M (Madeira municipal youth councils),
DLR 8/2020/A (Azores delimitation of the public water domain), DL 237/1970 (tax measures) and DL 265/1999
(complemento por dependência).

## Articles formalized
* Portaria 21/2023 art. 21 (entry into force the day after publication 2023-01-06, effects until 2024-12-31
  unless extended).
* DLR 7/1999/A art. 11 (n.os 4, 5: annual ordinary meeting, extraordinary on the president's initiative or at
  the request of at least one third of the members), art. 13 (180-day list, 180-day registration), art. 16
  (duty of permanent availability, 10 % monthly supplement for telecom operators, only for days worked, outside
  the holiday and Christmas subsidies), art. 22 (90-day deadline for the organic regulatory decree).
* DLR 19/2010/M art. 6 (training course of at least six months, probation length), art. 9 (impediments,
  two-year cooling-off and its exception), art. 12 (transition into the special career, effects from
  2007-02-20), art. 14 (secondment cap of 5 % rounded up, six years of service, next pay level, no team lead).
* DLR 20/2010/M art. 4 (composition, seat count, one entity per member, substitutes), art. 7 (which documents
  go before / after approval, 15-day deadline), art. 16 (three ordinary meetings, one-third request, two-thirds
  agenda change), art. 19 n.º 4 (plan by 15 October), art. 21 (90 days after taking office), art. 23 (60-day
  transitional deadlines, 15 days for designations).
* DLR 8/2020/A art. 2 (a) arriba alcantilada > 50 % slope, e) margin cut at the road), art. 7 (two-month and
  fifteen-day deadlines, composition of the commission), art. 18 (coima frame, benefit rule), art. 19 (90 days).
* DL 237/1970 art. 17 (conditional suspension excluded by a doloso infraction in the last five years; relevação
  of non-doloso faults up to publication), art. 18 (1,5 % rate), art. 19 (declaration by end of June 1970).
* DL 265/1999 art. 7 (complemento por dependência as % of IAS; institutional care pays the 1st grade), art. 24
  (30-day declaration duty unless the institution sets another period).

## Modelling choices and readings
* Day periods are calendar days via `Date.addDays`; month and year periods use `addMonths` (same day, clamped).
  Periods "contados da publicação" start on the publication date read from the DB header.
* DLR 7/1999/A art. 16 n.º 4 does not name the base of the 10 % supplement; it is a parameter (`base`).
  N.º 5 ("só é devido relativamente aos dias") is read as proration by days of effective work (or legally
  equivalent days) over the days of the month; the statute gives no rounding, we truncate.
* DLR 19/2010/M art. 9 n.º 2 "dois anos" and n.º 1 b) "há menos de três anos" use `addMonths` with 24 / 36.
* DLR 20/2010/M art. 4 n.º 4 ("preferencialmente, idade inferior a 30 anos") is not a condition and is not
  encoded as one.
* IAS, the margin width of the sea and the pay levels are parameters. Judgment facts ("motivo excepcional
  devidamente justificado", "experiência e competências profissionais adequadas") are `Bool` inputs.

## Notes (not findings)
* DLR 19/2010/M art. 6: since n.º 1 requires a course of at least six months, the n.º 3 probation
  "seis meses ou a duração do curso ..., se esta for superior" always equals the course length
  (`probation_is_course_length`); the six-month branch is redundant.
* DLR 7/1999/A art. 11 n.º 7 "As reuniões são plenárias" sits next to n.º 6, which allows sectioned meetings
  of a commission or working group; read as general rule and exception.
* DLR 20/2010/M art. 7 n.º 2: plan and budget are sent "imediatamente após a sua aprovação" by the executive;
  the opinion goes (n.º 4) to the body with the final deliberation (the assembly), so it is not too late.
* DLR 20/2010/M art. 19 n.º 4 "plano de catividades" is a typo for "atividades".
* DLR 8/2020/A art. 18: an offence with economic benefit at or above the ceiling cannot be fined above the
  benefit (`benefit_rule_impossible_above_max`); n.º 3 says "sempre que possível", so this is anticipated.
* Spent transitional rules (DLR 7/1999/A arts. 13, 22; DLR 20/2010/M art. 23; DL 237/1970 arts. 17 n.º 3, 19;
  DLR 8/2020/A art. 19) are encoded with their dates; Portaria 21/2023 lapsed on 2024-12-31 unless extended.

## Left out
DLR 7/1999/A art. 11 n.os 1-3, 6-8 (competences, composition), art. 13 n.os 1, 3, art. 16 n.os 2, 3;
DLR 19/2010/M art. 6 n.º 2, art. 9 n.º 4, art. 12 n.º 2 (DL 112/2001 integration taken as given);
DLR 20/2010/M art. 7 n.os 5, 6, art. 16 n.os 4-6, art. 19 n.os 1-3, art. 21 n.º 1; DLR 8/2020/A art. 2 b)-d),
f), g), art. 7 n.º 4, art. 18 n.os 4, 5; DL 237/1970 art. 17 n.º 2, art. 19 n.º 2 (multas of CCI art. 142,
not read).
-/

namespace Law.Acts.Varios.P1856

open Law

/-- Add `k` calendar months, keeping the day (clamped to the month's length). -/
def addMonths (t : Date) (k : Nat) : Date :=
  let m0 := t.m - 1 + k
  let y := t.y + m0 / 12
  let m := m0 % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-- `a` is at least one third of `n` (exact, no rounding). -/
def atLeastThird (a n : Nat) : Bool := decide (n ≤ 3 * a)

/-! ## Portaria 21/2023 art. 21 -/

/-- Source: Portaria 21/2023 [corpo] art. 21 (vigor 2024-01-06). Effective from the day after publication (2023-01-06)
until 2024-12-31, or later if extended (`extendedUntil`). -/
def port21_effective (extendedUntil : Option Date) (t : Date) : Bool :=
  decide ((⟨2023, 1, 6⟩ : Date).addDays 1 ≤ t) && decide (t ≤ extendedUntil.getD ⟨2024, 12, 31⟩)

theorem port21_lapsed_without_extension : port21_effective none ⟨2025, 1, 1⟩ = false := by decide

/-! ## DLR 7/1999/A -/

/-- Source: DLR 7/1999/A [corpo] art. 24 (vigor 1900-01-01). Entry into force the day after publication (1999-03-19). -/
def dlr7_entry : Date := (⟨1999, 3, 19⟩ : Date).addDays 1

/-- Who calls an extraordinary meeting of the regional fire council. -/
structure CouncilRequest where
  presidentInitiative : Bool
  requesters : Nat
  members : Nat

/-- Source: DLR 7/1999/A [corpo] art. 11 n.º 4 (vigor 2025-01-09). Extraordinary meeting when convened by the president, on
his initiative or at the request of at least one third of the members (ordinary meeting once a year).
Source: DLR 7/1999/A [corpo] art. 11 n.º 5 (vigor 2025-01-09). The same trigger for inviting outside entities. -/
def fireCouncilExtraordinary (r : CouncilRequest) : Bool :=
  r.presidentInitiative || atLeastThird r.requesters r.members

/-- Source: DLR 7/1999/A [corpo] art. 11 n.º 4 (vigor 2025-01-09). Ordinary meetings per year. -/
def fireCouncilOrdinaryPerYear : Nat := 1

theorem fireCouncil_third_suffices (n : Nat) :
    fireCouncilExtraordinary ⟨false, (n + 2) / 3, n⟩ = true := by
  simp [fireCouncilExtraordinary, atLeastThird]; omega

/-- Source: DLR 7/1999/A [corpo] art. 13 n.º 2 (vigor 1900-01-01). SRPCBA list of initial assets within 180 days of entry into force. -/
def dlr7_assetListDeadline : Date := dlr7_entry.addDays 180

/-- Source: DLR 7/1999/A [corpo] art. 13 n.º 4 (vigor 1900-01-01). Registration within 180 days of the publication, in the
Jornal Oficial, of the joint despacho approving the list. -/
def dlr7_registrationDeadline (despachoPublished : Date) : Date := despachoPublished.addDays 180

theorem dlr7_assetListDeadline_val : dlr7_assetListDeadline = ⟨1999, 9, 16⟩ := by decide +kernel

/-- Source: DLR 7/1999/A [corpo] art. 16 n.os 1, 2 (vigor 2006-11-01). During an imminent or actual serious accident,
catastrophe or calamity, staff absent from service without an exceptional duly justified reason incur
disciplinary liability. -/
def availabilityBreach (emergency absent exceptionalJustifiedReason : Bool) : Bool :=
  emergency && absent && !exceptionalJustifiedReason

/-- Source: DLR 7/1999/A [corpo] art. 16 n.º 4 (vigor 2006-11-01). Monthly supplement rate of telecom operators: 10 %. -/
def telecomSupplementRate : Rate := 10000

/-- Source: DLR 7/1999/A [corpo] art. 16 n.os 4, 5 (vigor 2006-11-01). Monthly supplement of telecom operators: 10 % of
`base`, due only for days of effective work or legally equivalent situations (prorated, truncated). -/
def telecomSupplement (base : Cents) (daysWorked daysInMonth : Nat) : Cents :=
  if daysInMonth = 0 then 0
  else scaled base telecomSupplementRate * (min daysWorked daysInMonth) / (100000 * daysInMonth)

/-- Source: DLR 7/1999/A [corpo] art. 16 n.º 5 (vigor 2006-11-01). The supplement is not counted for the holiday and
Christmas subsidies: their base is the pay without it. -/
def subsidyBase (pay _supplement : Cents) : Cents := pay

theorem telecomSupplement_zero_days (b : Cents) (n : Nat) : telecomSupplement b 0 n = 0 := by
  unfold telecomSupplement; split <;> simp

/-- Source: DLR 7/1999/A [corpo] art. 22 (vigor 1900-01-01). Organic regulatory decree within 90 days of publication (1999-03-19). -/
def dlr7_organicDeadline : Date := (⟨1999, 3, 19⟩ : Date).addDays 90

/-! ## DLR 19/2010/M -/

/-- Source: DLR 19/2010/M [decreto] art. 6 n.º 1 (vigor 1900-01-01). Integration in the special inspection career requires
passing a specific training course of at least six months held during the probation period. -/
def integratesCareer (courseMonths : Nat) (passed heldDuringProbation : Bool) : Bool :=
  decide (6 ≤ courseMonths) && passed && heldDuringProbation

/-- Source: DLR 19/2010/M [decreto] art. 6 n.º 3 (vigor 1900-01-01). Probation of recruits already exercising inspection
functions: six months or the course length, if longer. -/
def probationMonths (courseMonths : Nat) : Nat := max 6 courseMonths

theorem probation_is_course_length (c : Nat) (h : 6 ≤ c) : probationMonths c = c := by
  unfold probationMonths; omega

/-- A family relation: `direct` line or collateral, degree, by blood or affinity. -/
structure Kinship where
  direct : Bool
  degree : Nat
  affinity : Bool

/-- Facts about an inspective or disciplinary action and the inspector. -/
structure InspectionCase where
  relativeWorksThere : Option Kinship
  workedThereUntil : Option Date     -- end of past functions in the inspected entity
  accumulatesThere : Bool
  hostedByInspectedManager : Bool     -- lodging owned by managers of the inspected body
  actionDate : Date

/-- Source: DLR 19/2010/M [decreto] art. 9 n.º 1 a) (vigor 1900-01-01). Kinship barring an action: direct line any degree,
collateral up to the 3rd degree (blood or affinity). -/
def barringKinship (k : Kinship) : Bool := k.direct || decide (k.degree ≤ 3)

/-- Source: DLR 19/2010/M [decreto] art. 9 n.º 1 (vigor 1900-01-01). The inspector is barred from the action: a) relatives
there, b) worked there less than three years ago or accumulates there, c) accepted lodging from managers. -/
def inspectionBarred (c : InspectionCase) : Bool :=
  (match c.relativeWorksThere with | some k => barringKinship k | none => false) ||
  (match c.workedThereUntil with | some e => decide (c.actionDate < addMonths e 36) | none => false) ||
  c.accumulatesThere || c.hostedByInspectedManager

/-- Source: DLR 19/2010/M [decreto] art. 9 n.os 2, 3 (vigor 1900-01-01). Barred from working, for two years after the end
of inspective activity, in an entity where an action was carried out, except returning to the activity held at the
date of appointment. -/
def coolingOffBreach (inspectiveEnd start : Date) (actedOnEntity returnToPreviousActivity : Bool) : Bool :=
  actedOnEntity && !returnToPreviousActivity && decide (start < addMonths inspectiveEnd 24)

theorem coolingOff_over_after_two_years (e : Date) (a r : Bool) :
    coolingOffBreach e (addMonths e 24) a r = false := by
  unfold coolingOffBreach
  have : ¬ (addMonths e 24 < addMonths e 24) := Nat.lt_irrefl _
  simp [this]

/-- Extinct inspection careers of DLR 19/2010/M art. 12 n.º 1. -/
inductive OldCareer | altoNivel | inspectorSuperior | inspectorTecnico | tecnicaSuperiorInspecao
  deriving DecidableEq, Repr

/-- Source: DLR 19/2010/M [decreto] art. 12 n.º 1 (vigor 1900-01-01). Workers of the art. 2 n.º 1 services in an extinct
inspection career transit to the special career; career d) only from the Inspecção Regional de Educação. -/
def transitsToSpecialCareer (inListedService : Bool) (c : OldCareer) (inEducationInspectorate : Bool) : Bool :=
  inListedService && (c != .tecnicaSuperiorInspecao || inEducationInspectorate)

/-- Source: DLR 19/2010/M [decreto] art. 12 n.º 3 (vigor 1900-01-01). Integration under DL 112/2001 (as applied by DLR
2/2002/M) counts with effects back to 2007-02-20. -/
def transitionIntegrationEffectsFrom : Date := ⟨2007, 2, 20⟩

/-- Source: DLR 19/2010/M [decreto] art. 14 n.º 1 (vigor 1900-01-01). Cap on secondments: 5 % of the career workers of the
service, rounded up to the next unit. -/
def secondmentCap (careerWorkers : Nat) : Nat := (5 * careerWorkers + 99) / 100

theorem secondmentCap_pos (n : Nat) (h : 0 < n) : 0 < secondmentCap n := by
  unfold secondmentCap; omega

theorem secondmentCap_ge_five_percent (n : Nat) : 5 * n ≤ 100 * secondmentCap n := by
  unfold secondmentCap; omega

/-- Source: DLR 19/2010/M [decreto] art. 14 n.os 1, 2 (vigor 1900-01-01). A secondment is possible on a reasoned proposal of
the head of service, for an indefinite-term public worker with six years of service and adequate experience in one
of the areas a)-e), within the cap. -/
def secondmentAllowed (reasonedProposal indefiniteTerm : Bool) (yearsService : Nat) (adequateExperience : Bool)
    (current careerWorkers : Nat) : Bool :=
  reasonedProposal && indefiniteTerm && decide (6 ≤ yearsService) && adequateExperience &&
    decide (current < secondmentCap careerWorkers)

/-- Source: DLR 19/2010/M [decreto] art. 14 n.º 3 (vigor 1900-01-01). Pay in secondment: the level immediately above the
origin level (`level` maps a level index to pay). -/
def secondmentPay (level : Nat → Cents) (originLevel : Nat) : Cents := level (originLevel + 1)

/-- Source: DLR 19/2010/M [decreto] art. 14 n.º 5 (vigor 1900-01-01). Seconded inspectors may not lead multidisciplinary teams. -/
def mayLeadTeam (seconded : Bool) : Bool := !seconded

/-! ## DLR 20/2010/M -/

/-- Source: DLR 20/2010/M [corpo] art. 24 (vigor 2018-02-09). Entry into force the day after publication (2010-08-20). -/
def dlr20_entry : Date := (⟨2010, 8, 20⟩ : Date).addDays 1

/-- Counts of represented entities in a municipality. -/
structure YouthCouncilEntities where
  partiesInAssembly : Nat
  youthAssociations : Nat
  basicSecondaryStudentAssocs : Nat
  higherEdStudentAssocs : Nat
  studentFederations : Nat
  partyYouthOrgs : Nat
  equivalentAssocsAndGroups : Nat
  socioprofessionalAssocs : Nat
  parishes : Nat

/-- Source: DLR 20/2010/M [corpo] art. 4 n.º 1 (vigor 2018-02-09). Seats: the president (a), one per entity in b), d)-k)
(c revoked), one designated by the municipal assembly (l). -/
def youthCouncilSeats (e : YouthCouncilEntities) : Nat :=
  1 + e.partiesInAssembly + e.youthAssociations + e.basicSecondaryStudentAssocs + e.higherEdStudentAssocs +
    e.studentFederations + e.partyYouthOrgs + e.equivalentAssocsAndGroups + e.socioprofessionalAssocs +
    e.parishes + 1

/-- Source: DLR 20/2010/M [corpo] art. 4 n.º 5 (vigor 2018-02-09). Every entity except a) names a substitute. -/
def youthCouncilSubstitutes (e : YouthCouncilEntities) : Nat := youthCouncilSeats e - 1

/-- Source: DLR 20/2010/M [corpo] art. 4 n.º 3 (vigor 2018-02-09). No member represents more than one entity. -/
def representationValid (entitiesRepresented : Nat) : Bool := decide (entitiesRepresented ≤ 1)

/-- Source: DLR 20/2010/M [corpo] art. 4 n.º 1 g) (vigor 2018-02-09). A student federation sits if limited to the municipality
or if the municipality's student associations hold more than 50 % of its members. -/
def federationSits (municipalScope : Bool) (localMembers totalMembers : Nat) : Bool :=
  municipalScope || decide (totalMembers < 2 * localMembers)

theorem youthCouncil_min_two (e : YouthCouncilEntities) : 2 ≤ youthCouncilSeats e := by
  unfold youthCouncilSeats; omega

/-- Matters of mandatory opinion, DLR 20/2010/M art. 7 n.º 1. -/
inductive OpinionMatter | activityPlan | budget | regulations | participatoryBudget | accounts
  deriving DecidableEq, Repr

/-- Source: DLR 20/2010/M [corpo] art. 7 n.os 2, 3 (vigor 2018-02-09). `true` if the executive sends the documents
immediately after approving them (a, b); `false` if before approval (c, d, e). -/
def sentAfterApproval : OpinionMatter → Bool
  | .activityPlan | .budget => true
  | _ => false

/-- Source: DLR 20/2010/M [corpo] art. 7 n.º 4 (vigor 2018-02-09). Mandatory opinions go to the body with the final
deliberation within 15 days of the request. -/
def opinionDeadline (requested : Date) : Date := requested.addDays 15

/-- Source: DLR 20/2010/M [corpo] art. 16 n.º 1 (vigor 2018-02-09). Ordinary plenary meetings per year. -/
def youthPlenaryOrdinaryPerYear : Nat := 3

/-- Source: DLR 20/2010/M [corpo] art. 16 n.º 2 (vigor 2018-02-09). Extraordinary plenary on the president's initiative or
on request of at least one third of the members with voting rights. -/
def youthPlenaryExtraordinary (presidentInitiative : Bool) (requesters votingMembers : Nat) : Bool :=
  presidentInitiative || atLeastThird requesters votingMembers

/-- Source: DLR 20/2010/M [corpo] art. 16 n.º 3 (vigor 2018-02-09). The agenda can be changed by two thirds of members present. -/
def agendaChangeApproved (inFavour present : Nat) : Bool := decide (2 * present ≤ 3 * inFavour)

/-- Source: DLR 20/2010/M [corpo] art. 19 n.º 4 (vigor 2018-02-09). Plan proposal to the municipal executive by 15 October. -/
def planProposalTimely (year : Nat) (submitted : Date) : Bool := decide (submitted ≤ ⟨year, 10, 15⟩)

/-- Source: DLR 20/2010/M [corpo] art. 21 n.º 2 (vigor 2018-02-09). Council constituted within 90 days of taking office. -/
def constitutionDeadline (tookOffice : Date) : Date := tookOffice.addDays 90

/-- Source: DLR 20/2010/M [corpo] art. 23 n.os 1, 2 (vigor 2018-02-09). Adaptation or institution within 60 days of entry
into force (institution excused in an express and justified impossibility). -/
def dlr20_transitionDeadline : Date := dlr20_entry.addDays 60

/-- Source: DLR 20/2010/M [corpo] art. 23 n.º 2 (vigor 2018-02-09). A municipality without a council breaches the duty if not
instituted by the deadline and no express justified impossibility. -/
def institutionLate (instituted : Option Date) (justifiedImpossibility : Bool) : Bool :=
  !justifiedImpossibility && match instituted with
    | some t => decide (dlr20_transitionDeadline < t)
    | none => true

/-- Source: DLR 20/2010/M [corpo] art. 23 n.º 3 (vigor 2018-02-09). Represented entities designate within 15 days of the
institution or adaptation. -/
def designationDeadline (institutedOrAdapted : Date) : Date := institutedOrAdapted.addDays 15

theorem dlr20_transitionDeadline_val : dlr20_transitionDeadline = ⟨2010, 10, 20⟩ := by decide +kernel

/-! ## DLR 8/2020/A -/

/-- Source: DLR 8/2020/A [corpo] art. 2 a) (vigor 1900-01-01). An arriba alcantilada has a slope above 50 % (milli-percent). -/
def isArribaAlcantilada (slope : Rate) (coastalCoherentAbrupt : Bool) : Bool :=
  coastalCoherentAbrupt && decide (50000 < slope)

/-- Source: DLR 8/2020/A [corpo] art. 2 e) (vigor 1900-01-01). The sea margin, when it reaches an existing regional or
municipal road, extends only up to the road (distances in cm). -/
def seaMarginWidth (legalWidth : Nat) (roadDistance : Option Nat) : Nat :=
  match roadDistance with
  | some d => min legalWidth d
  | none => legalWidth

theorem seaMargin_le_legal (w : Nat) (r : Option Nat) : seaMarginWidth w r ≤ w := by
  cases r with
  | none => exact Nat.le_refl _
  | some d => exact Nat.min_le_left _ _

/-- Source: DLR 8/2020/A [corpo] art. 7 n.º 1 (vigor 1900-01-01). Proposal for the commission within two months of the
publicity of art. 6 n.º 1; representatives indicated within at most fifteen days of the request. -/
def commissionProposalDeadline (publicised : Date) : Date := addMonths publicised 2

/-- Source: DLR 8/2020/A [corpo] art. 7 n.º 1 (vigor 1900-01-01). Representatives indicated within fifteen days of the request. -/
def representativesDeadline (requested : Date) : Date := requested.addDays 15

/-- Kind of public water domain under delimitation. -/
inductive Domain | lacustre | maritimo
  deriving DecidableEq, Repr

/-- Members of the delimitation commission. -/
inductive CommissionMember | waterResources | coastManagement | landPlanning | localAuthority | maritimeAuthority
    | applicant
  deriving DecidableEq, Repr

/-- Source: DLR 8/2020/A [corpo] art. 7 n.º 2 (vigor 1900-01-01). Commission members by domain: a) lacustre, b) and e)
maritime, c), d) always, f) when there is an applicant. -/
def commissionMembers (d : Domain) (hasApplicant : Bool) : List CommissionMember :=
  (match d with
    | .lacustre => [.waterResources]
    | .maritimo => [.coastManagement, .maritimeAuthority]) ++
  [.landPlanning, .localAuthority] ++ (if hasApplicant then [.applicant] else [])

/-- Source: DLR 8/2020/A [corpo] art. 18 n.º 2 (vigor 1900-01-01). Coima frame: 250,00 € to 3 740,98 €, or 44 891,81 €
for legal persons. -/
def coimaFrame (legalPerson : Bool) : Cents × Cents :=
  (25000, if legalPerson then 4489181 else 374098)

/-- Source: DLR 8/2020/A [corpo] art. 18 n.º 2 (vigor 1900-01-01). A concrete coima is lawful within the frame. -/
def coimaLawful (legalPerson : Bool) (c : Cents) : Bool :=
  decide ((coimaFrame legalPerson).1 ≤ c) && decide (c ≤ (coimaFrame legalPerson).2)

/-- Source: DLR 8/2020/A [corpo] art. 18 n.º 3 (vigor 1900-01-01). The coima should exceed the benefit whenever possible:
possible iff a lawful coima above the benefit exists. -/
def benefitRulePossible (legalPerson : Bool) (benefit : Cents) : Bool :=
  decide (benefit < (coimaFrame legalPerson).2)

theorem benefit_rule_impossible_above_max (lp : Bool) (b c : Cents)
    (hb : (coimaFrame lp).2 ≤ b) (hc : coimaLawful lp c = true) : c ≤ b := by
  simp only [coimaLawful, Bool.and_eq_true, decide_eq_true_eq] at hc
  exact Int.le_trans hc.2 hb

/-- Source: DLR 8/2020/A [corpo] art. 19 (vigor 1900-01-01). The implementing portarias within 90 days of publication (2020-03-30). -/
def dlr8_portariasDeadline : Date := (⟨2020, 3, 30⟩ : Date).addDays 90

theorem dlr8_portariasDeadline_val : dlr8_portariasDeadline = ⟨2020, 6, 28⟩ := by decide +kernel

/-! ## DL 237/1970 -/

/-- Source: DL 237/1970 [corpo] art. 17 n.º 1 (vigor 1900-01-01). Conditional suspension of penalties for Imposto de
Transacções offences is admitted unless the offender committed a doloso offence against the Code in the last five years
(dates of previous doloso offences). -/
def suspensionAdmissible (sentence : Date) (previousDoloso : List Date) : Bool :=
  !(previousDoloso.any fun t => decide (t ≤ sentence) && decide (sentence < addMonths t 60))

/-- Source: DL 237/1970 [corpo] art. 17 n.º 3 (vigor 1900-01-01). Relevação possible for faults committed up to publication
(1970-05-25) without dolo, after setting the conditions of n.º 2. -/
def relevacaoPossible (committed : Date) (dolo conditionsSet : Bool) : Bool :=
  decide (committed ≤ ⟨1970, 5, 25⟩) && !dolo && conditionsSet

/-- Source: DL 237/1970 [corpo] art. 18 (vigor 1900-01-01). Rate of DL 45080 art. 1 fixed at 1,5 % (milli-percent). -/
def fundoDesempregoRate : Rate := 1500

/-- Source: DL 237/1970 [corpo] art. 18 (vigor 1900-01-01). Contribution at that rate on `base` (exact, 10⁻⁵ cent). -/
def fundoDesempregoContribution (base : Cents) : Int := scaled base fundoDesempregoRate

/-- Source: DL 237/1970 [corpo] art. 19 n.º 1 (vigor 1900-01-01). Fishermen losing the industrial-contribution exemption file
the CCI art. 111 declaration by the end of June 1970. -/
def fishingDeclarationTimely (fishingAtEntry losesExemption : Bool) (filed : Date) : Bool :=
  !(fishingAtEntry && losesExemption) || decide (filed ≤ ⟨1970, 6, 30⟩)

/-! ## DL 265/1999 -/

/-- Pension regime groups of DL 265/1999 art. 7 n.º 1. -/
inductive DepRegime | general | agriculturalNonContributive
  deriving DecidableEq, Repr

/-- Source: DL 265/1999 [corpo] art. 7 n.º 1 (vigor 2026-08-14). Complemento por dependência as % of IAS (milli-percent):
a) general regime 24,426 % / 43,967 %; b) agricultural, non-contributive-equivalent, invalidity majoration or over the
normal pension age 21,983 % / 41,524 % (grade 1 / grade 2). -/
def depRate : DepRegime → Bool → Rate
  | .general, false => 24426
  | .general, true => 43967
  | .agriculturalNonContributive, false => 21983
  | .agriculturalNonContributive, true => 41524

/-- Source: DL 265/1999 [corpo] art. 7 n.º 2 (vigor 2026-08-14). With assistance in a publicly funded non-profit social
establishment the amount is the 1st grade of the regime. `secondGrade` = dependency of the 2nd grade. Result exact
(10⁻⁵ cent). -/
def complementoDependencia (ias : Cents) (r : DepRegime) (secondGrade institutional : Bool) : Int :=
  scaled ias (depRate r (secondGrade && !institutional))

theorem depRate_grade2_higher (r : DepRegime) : depRate r false < depRate r true := by
  cases r <;> decide

theorem depRate_general_higher (g : Bool) : depRate .agriculturalNonContributive g < depRate .general g := by
  cases g <;> decide

theorem institutional_caps_at_grade1 (ias : Cents) (r : DepRegime) (g : Bool) :
    complementoDependencia ias r g true = complementoDependencia ias r false false := by
  cases g <;> rfl

/-- Source: DL 265/1999 [corpo] art. 24 (vigor 1900-01-01). Suspension/cessation facts are declared within 30 days of the
event, unless the institution sets another period (in days). -/
def declarationDeadline (event : Date) (institutionPeriod : Option Nat) : Date :=
  event.addDays (institutionPeriod.getD 30)

end Law.Acts.Varios.P1856
