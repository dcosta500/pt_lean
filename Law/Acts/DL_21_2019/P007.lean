import Law.Common

/-!
# DL 21/2019 (transfer of education competences to municipalities): school-network planning, school transport,
# support for secondary pupils, staff transition, building finance, councils and commissions, effects

## Articles formalized
DL 21/2019 [decreto] art. 14 (carta educativa: approval sequence, 30-day ministry pronouncement, ministry not bound
while nonconformities are uncorrected), 15 (what is a revision; mandatory revision on nonconformity and every 10
years), 19 (contents of the school transport plan; when special circuits are required: 45/60 minutes), 22 (plan
approved by 1 August, governs the following school year; in-year adjustments), 28 (intermunicipal planning in force
after approval with binding opinion; reassessment every five years), 38-A (cumulative requirements for transport and
housing support: 15 km, 45/60 minutes, absences when over 18), 43 (which workers transit to the municipality, where
they keep working, reassignment by agreement, effect on publication, 90 days for files, ADSE/SNS regime),
50 (priority grounds for investment funding, 30-day mapping and 30-day municipal pronouncement), 51 (annual
conservation/maintenance transfer per m², 20 000 € floor per establishment, inflation update), 60 (CME quorum of half
the members, absolute majority of members for externally effective deliberations), 65 (technical commission
composition, alternates, 30/60-day deadlines), 66 (monitoring commission meets at least quarterly, annual report,
runs until 31 December 2026), 68 (portarias due within one year of entry into force), 76 (effects from 1 January
2019, all competences deemed transferred by 31 March 2022, 2021 opt-out communication by 31 December 2020).

## Modelling choices and readings
* Periods "no prazo de N dias" are elapsed day counts (`Nat`) supplied by the caller (calendar vs business days is
  not decided here); within = elapsed ≤ N. "De N em N anos" is the same calendar day N years later (`yearsLater`).
* The act's entry-into-force date is not in the DB text (there is no art. 77 in the DB); it is a parameter.
* Judgment criteria ("significativamente", "alterações conjunturais", "estado de conservação ... inadequado",
  "não satisfaçam regularmente as necessidades") are `Bool` inputs.
* Art. 38-A d) says "tempos de espera superiores a 45 minutos ou deslocações de 60 minutos"; we read the trip test
  as "at least 60 minutes" (the words "superiores a" are missing for trips, unlike art. 19 n.º 1 g)).
  `trip_tests_differ_at_60` shows the two articles part company exactly at a 60-minute trip.
* Art. 38-A e) "Sendo maior de 18 anos" is read as age ≥ 18; the absence limits of Lei 51/2012 art. 18 are not read
  here and enter as a `Bool` input.
* Art. 51: money in cents, areas in whole m². A building's age and years since requalification are completed years.
  Art. 51 n.º 3 a) categories overlap (a mapped school or a recently requalified one is also "com mais de 10 anos");
  we resolve by specificity: iii) (mapped, intervention pending) before i) (new or requalified < 10 years) before ii).
  n.º 4 is read per establishment (reading A: each establishment gets at least 20 000 €); the alternative reading B
  (compare the municipal total with 20 000 €, then pay 20 000 € per establishment) is also encoded.
  The inflation update of n.º 5 multiplies every value (rates and floor) by `(100000 + inflation)`, kept exact in
  units of 10⁻⁵ cent; the inflation rate is a parameter.

## Findings
* Art. 38-A opening words: «e no n.º 5 do artigo anterior». Only the wrong reference is claimed:
  art. 38 (vigor 2023-12-27) has only four numbers, and the housing support is in n.º 4. The
  amending act DL 125/2023 (arts. 2 and 3, read from the DB) wrote both texts, so this is not a DB
  artefact. That the requirements of 38-A do not apply to the housing support is not claimed: the
  heading of 38-A is «Apoios ao transporte e ao alojamento», and that support is the one of art. 38
  n.º 4 (`housingEligibleIntended`). `housing_literal_admits_ineligible` only shows what the
  reference to the letter would change.
* Art. 51 n.º 3 a): «Com menos 10 anos» / «Com mais de 10 anos». Depends on the reading.
  - The age is measured in completed years, as the annual transfer suggests: a covered area aged 10,
    not requalified in the last 10 years and not in the ANMP mapping, falls in no category and has
    no rate (`exactly_ten_years_unclassified`).
  - The age is measured by date: past the tenth anniversary the area has «mais de 10 anos», and the
    ten years end only at the end of that day (Código Civil art. 279 c)), so no area is left out. No
    defect. No theorem encodes this reading.

## Notes (not findings)
* Art. 14 n.º 1 requires the ministry's "pronúncia" before approval and n.º 4 gives it 30 days, but no effect is
  attached to its silence; the deadline is encoded without a silence effect.
* Art. 43 n.º 11 counts the 90 days from «a publicação referida no n.º 7», but the publication of the list is in
  n.º 8 (n.º 7 is the mobility rule for assistentes técnicos). Only one publication exists in the article, so the
  intended trigger is unambiguous; encoded as the n.º 8 publication.
* Art. 43 n.º 2 (exclusion of técnicos especializados) adds nothing to n.º 1, whose closed list of careers already
  leaves them out (`tecnicos_excluded_anyway`).
* Art. 51: with reading A the municipal total is never below reading B (`readingA_ge_readingB`); reading B is not
  monotone in area (`readingB_not_monotone`), which is why reading A is adopted.
* Art. 60: a meeting at exactly the minimum quorum (half the members) can never adopt an externally effective
  deliberation (`half_quorum_cannot_bind_externally`): expected, not a defect.
* Art. 65: government designees always outnumber the ANMP's (`government_majority`).
* Art. 36 e) speaks of the pupil's "agregado familiar" residing in the municipality, art. 38-A a) of the pupil
  residing; we use the 38-A wording.
* Art. 50 n.º 3 and art. 65 n.º 6-7, 68 n.º 3 and 76 n.º 3 are deadlines already spent at the snapshot; they are
  encoded with the entry-into-force date as parameter.

## Left out
Art. 14 n.º 2, 3, 7, 8 and 15 n.º 4 beyond reusing the approval rule (organisational), 19 n.º 2 (subdivision of
plans), 43 n.º 3, 6, 9, 10, 12-14 (continuity of contracts, contents of the list, ADSE/SNS regime kept as a flag),
50 n.º 1 and 6 (sources of funding, standard costs not given), 51 n.º 1 (equipment by portaria), 65 n.º 1-3, 8
and 66 n.º 1-3, 6 (tasks and participation), 68 n.º 1-2 (content of the portarias). Art. 69 is triaged (spent).
-/

namespace Law.Acts.DL_21_2019.P007

open Law

/-- Elapsed-day test: `elapsed` days after the trigger is still within a period of `limit` days. -/
def within (elapsed limit : Nat) : Bool := elapsed ≤ limit

/-- The same calendar day `k` years later. -/
def yearsLater (d : Date) (k : Nat) : Date := ⟨d.y + k, d.m, d.d⟩

/-! ## Art. 14: carta educativa -/

/-- Source: DL 21/2019 [decreto] art. 14 n.º 1 (vigor 1900-01-01). The municipal assembly may approve the carta
educativa (drafted by the câmara) only after the CME's discussion and opinion and the ministry's pronouncement. -/
def cartaApprovalLawful (draftedByCamara cmeOpinion ministryPronounced approvedByAssembly : Bool) : Bool :=
  draftedByCamara && cmeOpinion && ministryPronounced && approvedByAssembly

/-- Source: DL 21/2019 [decreto] art. 14 n.º 4 (vigor 1900-01-01). The ministry pronounces on nonconformities within
30 days of receiving the carta from the câmara. -/
def ministryPronouncementTimely (daysSinceReceipt : Nat) : Bool := within daysSinceReceipt 30

/-- Source: DL 21/2019 [decreto] art. 14 n.º 5 (vigor 1900-01-01). When the ministry identifies nonconformities,
the carta is returned to the câmara for correction. -/
def returnedForCorrection (nonconformitiesIdentified : Bool) : Bool := nonconformitiesIdentified

/-- Source: DL 21/2019 [decreto] art. 14 n.º 6 (vigor 1900-01-01). The ministry is bound by the approved carta only
if no nonconformity was identified or all identified ones were corrected. -/
def ministryBound (approved nonconformitiesIdentified corrected : Bool) : Bool :=
  approved && (!nonconformitiesIdentified || corrected)

theorem uncorrected_never_binds (a : Bool) : ministryBound a true false = false := by
  cases a <;> rfl

/-! ## Art. 15: revision of the carta educativa -/

/-- Source: DL 21/2019 [decreto] art. 15 n.º 1 (vigor 1900-01-01). An alteration is a revision when it significantly
affects the approved network, in particular when it creates or closes establishments. -/
def isRevision (significantEffect createsOrClosesEstablishment : Bool) : Bool :=
  significantEffect || createsOrClosesEstablishment

/-- Source: DL 21/2019 [decreto] art. 15 n.º 3 (vigor 1900-01-01). Date by which the carta must be revised again:
10 years after its approval (or last revision). -/
def nextMandatoryRevision (lastApproval : Date) : Date := yearsLater lastApproval 10

/-- Source: DL 21/2019 [decreto] art. 15 n.º 2 (vigor 1900-01-01). Revision is mandatory when the municipal network
becomes nonconforming with the principles and parameters, or (n.º 3) when 10 years have passed since approval. -/
def revisionMandatory (networkNonconforming : Bool) (lastApproval today : Date) : Bool :=
  networkNonconforming || decide (nextMandatoryRevision lastApproval ≤ today)

/-- Source: DL 21/2019 [decreto] art. 15 n.º 4 (vigor 1900-01-01). A revision follows the approval procedure of
art. 14 n.º 1. -/
def revisionLawful (draftedByCamara cmeOpinion ministryPronounced approvedByAssembly : Bool) : Bool :=
  cartaApprovalLawful draftedByCamara cmeOpinion ministryPronounced approvedByAssembly

/-! ## Art. 19: school transport plan -/

/-- Source: DL 21/2019 [decreto] art. 19 n.º 1 g) (vigor 1900-01-01). Special circuits are required when collective
transport does not regularly meet school timetables, or implies waits over 45 minutes or trips over 60 minutes in
each single journey. -/
def specialCircuitRequired (meetsTimetables : Bool) (waitMin tripMin : Nat) : Bool :=
  !meetsTimetables || decide (waitMin > 45) || decide (tripMin > 60)

/-- The mandatory contents of a school transport plan (art. 19 n.º 1 a)-g)). -/
structure TransportPlan where
  areaMap : Bool
  itineraries : Bool
  roadIdentification : Bool
  schoolDistribution : Bool
  demandProjection : Bool
  meansOfTransport : Bool
  specialCircuits : Bool

/-- Source: DL 21/2019 [decreto] art. 19 n.º 1 (vigor 1900-01-01). A plan is complete only with all of a)-g);
g) is needed only where some special circuit is required. -/
def TransportPlan.complete (p : TransportPlan) (anyCircuitRequired : Bool) : Bool :=
  p.areaMap && p.itineraries && p.roadIdentification && p.schoolDistribution && p.demandProjection &&
  p.meansOfTransport && (!anyCircuitRequired || p.specialCircuits)

/-! ## Art. 22: approval and adjustment of the transport plan -/

/-- Source: DL 21/2019 [decreto] art. 22 n.º 1 (vigor 1900-01-01). The plan must be approved by 1 August of each
year; one approved in year `y` governs the school year that starts in year `y`. -/
def planApprovalTimely (approval : Date) : Bool := decide (approval ≤ (⟨approval.y, 8, 1⟩ : Date))

/-- Source: DL 21/2019 [decreto] art. 22 n.º 1 (vigor 1900-01-01). First calendar year of the school year governed by
a plan approved on `approval` ("vigorando no ano letivo seguinte"). -/
def governedSchoolYearStart (approval : Date) : Nat := approval.y

/-- Source: DL 21/2019 [decreto] art. 22 n.º 2 (vigor 1900-01-01). In-year adjustment is allowed on conjunctural
changes, and every entity of n.º 1 must be informed. -/
def adjustmentLawful (conjuncturalChange allEntitiesInformed : Bool) : Bool :=
  conjuncturalChange && allEntitiesInformed

/-! ## Art. 28: intermunicipal planning -/

/-- Source: DL 21/2019 [decreto] art. 28 n.º 1 (vigor 1900-01-01). Intermunicipal planning is in force after
approval by the intermunicipal bodies, given the prior binding opinion of the ministries (it must be favourable). -/
def intermunicipalPlanInForce (approvedByEIM bindingOpinionFavourable : Bool) : Bool :=
  approvedByEIM && bindingOpinionFavourable

/-- Source: DL 21/2019 [decreto] art. 28 n.º 2 (vigor 1900-01-01). Mandatory reassessment every five years. -/
def intermunicipalReassessmentDue (lastAssessment today : Date) : Bool :=
  decide (yearsLater lastAssessment 5 ≤ today)

/-! ## Art. 38-A: transport and housing support for secondary pupils -/

/-- Inputs for the 38-A requirements. -/
structure Pupil where
  municipalityWithoutSecondary : Bool
  enrolledPublicSecondaryME : Bool
  distanceKm : Nat
  transportMeetsTimetables : Bool
  waitMin : Nat
  tripMin : Nat
  age : Nat
  withinAbsenceLimits : Bool   -- Lei 51/2012 art. 18, not read here

/-- Source: DL 21/2019 [decreto] art. 38-A (vigor 2023-12-27). Cumulative requirements a)-e): residence without
secondary offer, enrolment in a public ME secondary school, distance over 15 km, transport failing timetables or
waits over 45 minutes or trips of (at least) 60 minutes, and, when 18 or older, within the absence limits. -/
def eligible38A (p : Pupil) : Bool :=
  p.municipalityWithoutSecondary && p.enrolledPublicSecondaryME && decide (p.distanceKm > 15) &&
  (!p.transportMeetsTimetables || decide (p.waitMin > 45) || decide (p.tripMin ≥ 60)) &&
  (decide (p.age < 18) || p.withinAbsenceLimits)

/-- Source: DL 21/2019 [decreto] art. 38 n.º 4 (vigor 2023-12-27). Housing support may be granted to pupils
residing in a municipality without secondary education. -/
def housingCondition38n4 (p : Pupil) : Bool := p.municipalityWithoutSecondary

/-- Source: DL 21/2019 [decreto] art. 38-A (vigor 2023-12-27). The reference to the letter: 38-A
governs «n.º 5 do artigo anterior», which does not exist, so only art. 38 n.º 4 is left. Not claimed
as the law: see `housingEligibleIntended`. -/
def housingEligibleLiteral (p : Pupil) : Bool := housingCondition38n4 p

/-- Source: DL 21/2019 [decreto] art. 38-A (vigor 2023-12-27). The reference is to n.º 4, so housing
support requires all 38-A requirements. -/
def housingEligibleIntended (p : Pupil) : Bool := housingCondition38n4 p && eligible38A p

/-- Finding (wrong reference only): with the reference to the letter, a pupil living 1 km from the
school, with good transport, would be eligible for housing support; with the reference to n.º 4 the
pupil is not. -/
theorem housing_literal_admits_ineligible :
    let p : Pupil := ⟨true, true, 1, true, 0, 10, 16, true⟩
    housingEligibleLiteral p = true ∧ housingEligibleIntended p = false := by
  decide

/-- The literal reading is always at least as generous. -/
theorem housing_intended_implies_literal (p : Pupil) :
    housingEligibleIntended p = true → housingEligibleLiteral p = true := by
  simp [housingEligibleIntended, housingEligibleLiteral]
  intro h _; exact h

/-- Art. 19 g) (trip over 60) and art. 38-A d) (trip of 60) disagree exactly at a 60-minute trip. -/
theorem trip_tests_differ_at_60 :
    specialCircuitRequired true 0 60 = false ∧
    eligible38A ⟨true, true, 20, true, 0, 60, 16, true⟩ = true := by
  decide

/-! ## Art. 43: transition of non-teaching staff -/

inductive Career where
  | chefeServicoAdmEscolar | assistenteTecnico | assistenteOperacional | tecnicoEspecializado | other
  deriving DecidableEq, Repr

/-- Source: DL 21/2019 [decreto] art. 43 n.º 1 (vigor 2023-02-28). Public-employment workers of the listed careers
working in ME public schools transit to the câmara of the school's location; n.º 2 excludes técnicos
especializados. -/
def transits (c : Career) (publicEmployment worksInMESchool : Bool) : Bool :=
  publicEmployment && worksInMESchool &&
  (match c with
   | .chefeServicoAdmEscolar | .assistenteTecnico | .assistenteOperacional => true
   | _ => false) &&
  c != .tecnicoEspecializado

theorem tecnicos_excluded_anyway (p w : Bool) : transits .tecnicoEspecializado p w = false := by
  cases p <;> cases w <;> rfl

/-- Source: DL 21/2019 [decreto] art. 43 n.º 4 (vigor 2023-02-28). A transited worker keeps working in the same
school unless the school closes or the worker agrees to move; by n.º 5 the move by option also needs the express
agreement of the director of the school where the worker serves. -/
def mayChangeSchool (schoolCloses workerAgrees directorAgrees : Bool) : Bool :=
  schoolCloses || (workerAgrees && directorAgrees)

/-- Source: DL 21/2019 [decreto] art. 43 n.º 7 (vigor 2023-02-28). Transited assistentes técnicos may also move to
other schools or municipal services under the general mobility regime. -/
def generalMobilityAvailable (c : Career) : Bool := c == .assistenteTecnico

/-- Source: DL 21/2019 [decreto] art. 43 n.º 8 (vigor 2023-02-28). The transition takes effect with the publication
of the homologated nominative list in the 2.ª série. -/
def transitionEffective (listPublishedOn : Option Date) (today : Date) : Bool :=
  match listPublishedOn with
  | some p => decide (p ≤ today)
  | none => false

/-- Source: DL 21/2019 [decreto] art. 43 n.º 11 (vigor 2023-02-28). Individual files are delivered to the câmara
within 90 days of the publication of the list (n.º 8; the text says n.º 7). -/
def filesDeliveredTimely (daysSincePublication : Nat) : Bool := within daysSincePublication 90

/-- Source: DL 21/2019 [decreto] art. 43 n.º 13 (vigor 2023-02-28). Who keeps the central-administration ADSE/SNS
regime: transited workers, substitutes of those who ceased under LTFP art. 289, and new recruits within the
ratios. -/
def adseCentralRegime (transited substituteUnder289 newRecruitWithinRatios : Bool) : Bool :=
  transited || substituteUnder289 || newRecruitWithinRatios

/-! ## Art. 50: investment financing -/

/-- Source: DL 21/2019 [decreto] art. 50 n.º 2 (vigor 1900-01-01). An operation has mandatory priority if it meets
any of a)-e). -/
def investmentPriority (offerShortage poorCondition harmfulMaterials missingEquipment rationalisation : Bool) :
    Bool :=
  offerShortage || poorCondition || harmfulMaterials || missingEquipment || rationalisation

/-- Source: DL 21/2019 [decreto] art. 50 n.º 3 (vigor 1900-01-01). The mapping is due within 30 days of entry into
force. -/
def mappingDeadline (entryIntoForce : Date) : Date := entryIntoForce.addDays 30

/-- Source: DL 21/2019 [decreto] art. 50 n.º 4 (vigor 1900-01-01). Municipalities pronounce within 30 days of
receiving the notification (n.º 5: also those told they have no listed building). -/
def municipalPronouncementTimely (daysSinceNotification : Nat) : Bool := within daysSinceNotification 30

/-! ## Art. 51: conservation and maintenance transfers -/

inductive CoveredClass where
  | young   -- i) under 10 years or requalified under 10 years ago
  | old     -- ii) over 10 years
  | mapped  -- iii) in the Government/ANMP mapping, intervention pending
  deriving DecidableEq, Repr

/-- Source: DL 21/2019 [decreto] art. 51 n.º 3 a) (vigor 2023-02-28). Category of a covered area (iii before i
before ii); `none` when no category applies. -/
def classify (ageYears : Nat) (yearsSinceRequal : Option Nat) (inMapping interventionDone : Bool) :
    Option CoveredClass :=
  if inMapping && !interventionDone then some .mapped
  else if ageYears < 10 || (match yearsSinceRequal with | some r => decide (r < 10) | none => false) then
    some .young
  else if ageYears > 10 then some .old
  else none

/-- Source: DL 21/2019 [decreto] art. 51 n.º 3 a) (vigor 2023-02-28). Annual rate per m² in cents: 4 €, 6 €, 8 €. -/
def coveredRate : CoveredClass → Cents
  | .young => 400
  | .old => 600
  | .mapped => 800

/-- Source: DL 21/2019 [decreto] art. 51 n.º 3 b) (vigor 2023-02-28). Uncovered area: 0,50 €/m². -/
def uncoveredRate : Cents := 50

/-- Source: DL 21/2019 [decreto] art. 51 n.º 4 (vigor 2023-02-28). Minimum transfer per establishment or residence:
20 000 €. -/
def floorPerEstablishment : Cents := 2000000

/-- Finding that depends on the reading: with the age in completed years, a covered area aged 10,
not requalified in the last 10 years and outside the mapping, has no category. With the age by date
no area is left out. -/
theorem exactly_ten_years_unclassified (r : Option Nat) (h : ∀ k, r = some k → k ≥ 10) :
    classify 10 r false false = none := by
  cases r with
  | none => rfl
  | some k =>
    have := h k rfl
    simp [classify]; omega

/-- A covered block: area in m² and its category. -/
structure Block where
  area : Nat
  cls : CoveredClass

/-- An establishment or school residence: covered blocks and uncovered area (m²). -/
structure Establishment where
  blocks : List Block
  uncovered : Nat

/-- Source: DL 21/2019 [decreto] art. 51 n.º 3 (vigor 2023-02-28). Raw annual amount for an establishment. -/
def rawAmount (e : Establishment) : Cents :=
  (e.blocks.map (fun b => coveredRate b.cls * b.area)).foldr (· + ·) 0 + uncoveredRate * e.uncovered

/-- Source: DL 21/2019 [decreto] art. 51 n.º 4 (vigor 2023-02-28). Reading A: each establishment gets at least
20 000 €. -/
def establishmentTransfer (e : Establishment) : Cents := max (rawAmount e) floorPerEstablishment

def sumInt : List Int → Int
  | [] => 0
  | x :: xs => x + sumInt xs

/-- Source: DL 21/2019 [decreto] art. 51 n.º 3 (vigor 2023-02-28). Annual transfer to a municipality, reading A. -/
def municipalTransferA (es : List Establishment) : Cents := sumInt (es.map establishmentTransfer)

/-- Source: DL 21/2019 [decreto] art. 51 n.º 4 (vigor 2023-02-28). Reading B: if the municipal total is below
20 000 €, pay 20 000 € per establishment. -/
def municipalTransferB (es : List Establishment) : Cents :=
  let raw := sumInt (es.map rawAmount)
  if raw < floorPerEstablishment then floorPerEstablishment * es.length else raw

/-- Source: DL 21/2019 [decreto] art. 51 n.º 5 (vigor 2023-02-28). Automatic yearly update of every value by the
previous year's inflation (milli-percent), exact in units of 10⁻⁵ cent. -/
def updated (v : Cents) (inflation : Rate) : Int := v * (100000 + inflation)

theorem readingA_ge_readingB (es : List Establishment) : municipalTransferB es ≤ municipalTransferA es := by
  have h1 : ∀ l : List Establishment, sumInt (l.map rawAmount) ≤ sumInt (l.map establishmentTransfer) := by
    intro l; induction l with
    | nil => simp [sumInt]
    | cons e t ih =>
      simp only [List.map_cons, sumInt, establishmentTransfer]
      exact Int.add_le_add (Int.le_max_left _ _) ih
  have h2 : ∀ l : List Establishment,
      floorPerEstablishment * l.length ≤ sumInt (l.map establishmentTransfer) := by
    intro l; induction l with
    | nil => simp [sumInt]
    | cons e t ih =>
      simp only [List.map_cons, sumInt, establishmentTransfer, List.length_cons]
      rw [Int.natCast_add, Int.mul_add, Int.add_comm]
      have := Int.add_le_add (Int.le_max_right (rawAmount e) floorPerEstablishment) ih
      simpa [Int.mul_one] using this
  unfold municipalTransferB municipalTransferA
  simp only
  split
  · exact h2 es
  · exact h1 es

/-- Reading B is not monotone: adding 15 m² of uncovered area cuts the transfer from 40 000 € to 20 000 €
(reading A gives 40 000 € in both cases). -/
theorem readingB_not_monotone :
    municipalTransferB [⟨[⟨2499, .mapped⟩], 1⟩, ⟨[], 0⟩] = 4000000 ∧
    municipalTransferB [⟨[⟨2499, .mapped⟩], 16⟩, ⟨[], 0⟩] = 2000000 ∧
    municipalTransferA [⟨[⟨2499, .mapped⟩], 16⟩, ⟨[], 0⟩] = 4000000 := by
  decide

/-! ## Art. 60: CME rules of procedure -/

/-- Source: DL 21/2019 [decreto] art. 60 a) (vigor 1900-01-01). Quorum: at least half the members present. -/
def cmeQuorum (members present : Nat) : Bool := decide (2 * present ≥ members)

/-- Source: DL 21/2019 [decreto] art. 60 b) (vigor 1900-01-01). Externally effective deliberations need an absolute
majority of the members (not of those present). -/
def cmeExternalDeliberation (members present votesFor : Nat) : Bool :=
  cmeQuorum members present && decide (votesFor ≤ present) && decide (2 * votesFor > members)

theorem half_quorum_cannot_bind_externally (n v : Nat) :
    cmeExternalDeliberation (2 * n) n v = false := by
  simp [cmeExternalDeliberation, cmeQuorum] <;> omega

/-! ## Art. 65: technical development commission -/

/-- Source: DL 21/2019 [decreto] art. 65 n.º 4 (vigor 2023-02-28). Members designated by the Government: finance,
local authorities, education, plus transport when school transport (n.º 2 b)) is dealt with. -/
def govMembers (transportMatter : Bool) : Nat := 3 + (if transportMatter then 1 else 0)

/-- Source: DL 21/2019 [decreto] art. 65 n.º 4 d) (vigor 2023-02-28). Members designated by the ANMP: two. -/
def anmpMembers : Nat := 2

/-- Source: DL 21/2019 [decreto] art. 65 n.º 5 (vigor 2023-02-28). Alternates: one per Government entity, two for the
ANMP. -/
def alternates (transportMatter : Bool) : Nat := govMembers transportMatter + 2

theorem government_majority (t : Bool) : govMembers t > anmpMembers := by
  cases t <;> decide

/-- Source: DL 21/2019 [decreto] art. 65 n.º 6 (vigor 2023-02-28). Representatives and alternates are designated within
30 days of entry into force. -/
def designationDeadline (entryIntoForce : Date) : Date := entryIntoForce.addDays 30

/-- Source: DL 21/2019 [decreto] art. 65 n.º 7 (vigor 2023-02-28). The education member convenes the first meeting
within 60 days of entry into force. -/
def firstMeetingConvocationDeadline (entryIntoForce : Date) : Date := entryIntoForce.addDays 60

/-! ## Art. 66: monitoring commission -/

def quarter (m : Nat) : Nat := (m + 2) / 3

/-- Source: DL 21/2019 [decreto] art. 66 n.º 4 (vigor 2023-02-28). The commission meets at least quarterly: every
quarter of the year has a meeting. -/
def meetsQuarterly (year : Nat) (meetings : List Date) : Bool :=
  [1, 2, 3, 4].all (fun q => meetings.any (fun d => d.y == year && quarter d.m == q))

/-- Source: DL 21/2019 [decreto] art. 66 n.º 7 (vigor 2023-02-28). The commission functions until 31 December 2026. -/
def monitoringCommissionFunctioning (d : Date) : Bool := decide (d ≤ (⟨2026, 12, 31⟩ : Date))

theorem functioning_at_snapshot : monitoringCommissionFunctioning snapshot = true := by decide

/-! ## Art. 68: regulations -/

/-- Source: DL 21/2019 [decreto] art. 68 n.º 3 (vigor 2019-06-29). The portarias of n.º 1 and 2 are approved within
one year of entry into force. -/
def portariasDeadline (entryIntoForce : Date) : Date := yearsLater entryIntoForce 1

/-! ## Art. 76: production of effects -/

/-- Source: DL 21/2019 [decreto] art. 76 n.º 1 (vigor 2020-08-13). The decree produces effects from 1 January 2019. -/
def effectsStart : Date := ⟨2019, 1, 1⟩

/-- Source: DL 21/2019 [decreto] art. 76 n.º 2 (vigor 2020-08-13). A municipality holds the competences from the
date it accepted them (not before 1 January 2019), and in any case from 31 March 2022. -/
def competencesTransferred (acceptedOn : Option Date) (d : Date) : Bool :=
  decide (effectsStart ≤ d) &&
  ((match acceptedOn with | some a => decide (a ≤ d) | none => false) || decide ((⟨2022, 3, 31⟩ : Date) ≤ d))

/-- Source: DL 21/2019 [decreto] art. 76 n.º 3 (vigor 2020-08-13). A municipality not accepting for 2021 communicates
this to the DGAL, after deliberation of its deliberative body, by 31 December 2020. -/
def optOut2021Valid (deliberated : Bool) (communicatedOn : Date) : Bool :=
  deliberated && decide (communicatedOn ≤ (⟨2020, 12, 31⟩ : Date))

/-- Source: DL 21/2019 [decreto] art. 76 n.º 4 (vigor 2020-08-13). Planning competences and the CMEs produce effects
from the start of the 2019/2020 school year (a parameter), whatever the municipality's deliberation. -/
def planningEffective (schoolYear2019Start d : Date) : Bool := decide (schoolYear2019Start ≤ d)

theorem all_transferred_after_cutoff (a : Option Date) (d : Date) (h : (⟨2022, 3, 31⟩ : Date) ≤ d) :
    competencesTransferred a d = true := by
  have h' : (⟨2022, 3, 31⟩ : Date).key ≤ d.key := h
  have h2 : effectsStart ≤ d := by
    show effectsStart.key ≤ d.key
    unfold effectsStart Date.key at *; simp only at *; omega
  simp [competencesTransferred, h, h2]

end Law.Acts.DL_21_2019.P007
