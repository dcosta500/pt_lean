import Law.Common

/-!
# DL 276/2001: protection of companion animals: definitions, housing permits, upkeep, fairs, transfers (batch 007)

## Articles formalized
* 2: the measurable definitions (n.º 1 e) medium-sized mammal / fish / reptile, f) medium-sized bird,
  s) hygienic hosting), the fair/market exclusion from "alojamento" (n.º 2) and the rule that for-profit breeding
  housing may only breed the holder's own animals, save temporary hosting for mating (n.os 3–4).
* 3-D: DGAV decision within 15 days of the remittance; no tacit approval after 60 days, court remedy.
* 3-F: communication of changes within 15 days, plans for structural works, fallback means.
* 3-G: suspension vs closure (suspension whenever remediable in the short term), suspension period ≤ 180 days,
  closure deadline ≤ 5 working days, then compulsory closure.
* 3-H: control visit within 20 days of the end of the suspension period; decision within 30 days (no visit) or
  10 days after the visit; no tacit approval.
* 5: which records each kind of housing must keep, and for one year.
* 19: return, cession and slaughter of collected animals; who may slaughter (n.os 6–7).
* 27: dogs and cats: exposure at sale from the 8th week, cages at most 15 days, daily exercise, no grid floors.
* 31: aquaria: 45 l minimum, litres per 10 cm of fish, nitrite / oxygen limits, no goldfish in bowls, filtration.
* 34: separation by species at sale places, and by operators-receivers holding animals over 24 hours.
* 35: sale at fairs and markets: welfare conditions, dogs and cats over 8 weeks, authorisation / prior
  communication, ban on itinerant sale.
* 54: documents that must accompany any transfer of ownership.

## Modelling choices and readings
* Periods are elapsed counts supplied by the caller (days, or working days for 3-G n.º 5); the statute fixes no
  counting rule here. Lengths in millimetres, volumes in millilitres, concentrations in µg per litre.
* Judgment facts ("curto prazo", "indispensável", "condições adequadas", the welfare conditions of 35 n.º 1) are
  `Bool` inputs. 3-G n.º 1 lists grounds with "designadamente": an open list, so `otherGround` is an input.
* 2 n.º 1 f) "considerando-se, ainda, igual comprimento, para as asas quando em plena extensão" is read as an
  alternative test: a bird is also medium-sized when its extended wings measure ≥ 50 cm.
* 27 n.º 2 "a partir da 8.ª semana de idade" has two readings: 8 weeks completed (≥ 56 days, `ReadingA`) or the
  start of the 8th week (≥ 49 days, `ReadingB`).
* 31 "2 l ou a 3 l de água por 10 cm de peixe": the worked example ("90 peixes de 2,5 cm em 45 l") matches 2 l
  exactly and not 3 l (`art31_example_matches_2l`, `art31_example_fails_3l`); for salt water the example
  ("10 peixes de 10 cm em 200 l") matches 20 l. The ratio is a parameter. The 200 l salt-water capacity is only
  "desejável", so it is not part of the compliance test; the 45 l minimum of 31 1) a) applies to every aquarium.
* 54 c) "com prazo de pelo menos 15 dias" is read as a validity period of the veterinary declaration ≥ 15 days.
* 19 n.º 7 (police may slaughter immediately for urgent safety) is read as an exception to n.º 6 ("Apenas um médico
  veterinário ou pessoa competente").

## Notes (not findings)
* 27 n.º 2 vs 35 n.º 2 b): a dog or cat of exactly 56 days may be exposed under 27 on either reading but cannot be
  sold at a fair ("idade superior a 8 semanas") (`art27_art35_gap`). 35 is the specific rule for fairs, so a note.
* 3-H: a visit made on the last allowed day (20) gives a decision deadline of day 30, the same as the no-visit
  deadline; a late visit pushes it beyond (`art3H_visit_deadline_le_30`, `art3H_late_visit_extends`).
* 3-G n.º 6 gives the câmaras the execution of the decisions "a que se referem os n.os 3 e 4" (suspension);
  closure (n.º 5) is enforced by the administrative and police authorities.
* 19 n.º 1 still says "DGV" while n.os 2, 8, 9 say "DGAV". 19 n.º 2 (30 days from publication) is spent.
  19 n.º 10 sends dogs and cats to their own legislation. 19 n.º 5 sets no time after which unclaimed animals are
  slaughtered.
* 31 1) a) repeats 31 2) a) word for word among the data "to be indicated" on each aquarium.
* 3-D n.º 1 counts from the remittance of art. 3-C n.º 5 (not read in this batch).

## Findings
none.

## Left out
* The purely qualitative definitions of 2 n.º 1 (a–d, g–r, t–ee), the annex III dimensions (27 n.º 1), the
  qualitative conditions of 27 n.os 5–6, 8 and 31 2) e), 3) b), d).
-/

namespace Law.Acts.DL_276_2001.P007

open Law

/-! ## Art. 2: definitions -/

/-- Source: DL 276/2001 [decreto] art. 2 n.º 1 e) (vigor 2017-08-24). Medium-sized mammal, fish or reptile: adult
with head-to-spine length ≥ 50 cm (500 mm). -/
def mediumMammalFishReptile (adult : Bool) (lengthMm : Nat) : Bool :=
  adult && 500 ≤ lengthMm

/-- Source: DL 276/2001 [decreto] art. 2 n.º 1 f) (vigor 2017-08-24). Medium-sized bird: adult with height ≥ 50 cm,
or (reading) extended wings ≥ 50 cm. -/
def mediumBird (adult : Bool) (heightMm extendedWingMm : Nat) : Bool :=
  adult && (500 ≤ heightMm || 500 ≤ extendedWingMm)

/-- Source: DL 276/2001 [decreto] art. 2 n.º 1 s) (vigor 2017-08-24). Hygienic hosting: temporary, at most twelve
hours, no overnight stay, for external body cleaning. -/
def hygienicHosting (forCleaning : Bool) (minutes : Nat) (overnight : Bool) : Bool :=
  forCleaning && minutes ≤ 12 * 60 && !overnight

/-- Source: DL 276/2001 [decreto] art. 2 n.º 2 (vigor 2017-08-24). A place where companion animals are kept is an
"alojamento" (n.º 1 n)) unless it is a sale place at a fair or market. -/
def isAlojamento (keepsCompanionAnimals atFairOrMarketSale : Bool) : Bool :=
  keepsCompanionAnimals && !atFairOrMarketSale

/-- Source: DL 276/2001 [decreto] art. 2 n.os 3-4 (vigor 2017-08-24). In for-profit housing for reproduction and
breeding, an animal may be bred/kept only if it belongs to the holder, or is hosted temporarily for mating with an
animal housed there. -/
def breedingHousingAdmits (ownedByHolder temporary forMatingWithResident : Bool) : Bool :=
  ownedByHolder || (temporary && forMatingWithResident)

theorem art2_bird_wings_suffice : mediumBird true 300 500 = true := by decide

theorem art2_hygienic_overnight_excluded (c : Bool) (m : Nat) : hygienicHosting c m true = false := by
  simp [hygienicHosting]

/-! ## Art. 3-D: decision on the administrative permission -/

/-- Source: DL 276/2001 [decreto] art. 3-D n.º 1 (vigor 2019-08-13). The director-general decides within 15 days
of the remittance of the file. -/
def art3D_decisionInTime (daysSinceRemittance : Nat) : Bool := daysSinceRemittance ≤ 15

/-- Outcome of a permission request at a given moment. -/
inductive PermitStatus
  | granted | refused | pending | pendingCourtRemedy
  deriving DecidableEq, Repr

/-- Source: DL 276/2001 [decreto] art. 3-D n.º 2 (vigor 2019-08-13). With no decision 60 days after receipt of the
duly instructed request there is no tacit approval; the applicant may go to the administrative courts. -/
def art3D_status (decision : Option Bool) (daysSinceReceipt : Nat) : PermitStatus :=
  match decision with
  | some true => .granted
  | some false => .refused
  | none => if daysSinceReceipt > 60 then .pendingCourtRemedy else .pending

theorem art3D_no_tacit_approval (d : Nat) : art3D_status none d ≠ .granted := by
  simp only [art3D_status]; split <;> simp

/-! ## Art. 3-F: changes to the housing -/

/-- Source: DL 276/2001 [decreto] art. 3-F n.os 1, 2, 4 (vigor 2019-08-13). A change (structural works, transfer,
cession, cessation, change of vet) is duly communicated: within 15 days of its occurrence, electronically via the
balcão único (or by other legal means if the platform is unavailable), with plans for structural works. -/
def art3F_communicationOk (daysSinceChange : Nat) (viaBalcao platformUnavailable otherLegalMeans : Bool)
    (structuralWorks plansAttached : Bool) : Bool :=
  daysSinceChange ≤ 15 && (viaBalcao || (platformUnavailable && otherLegalMeans))
    && (!structuralWorks || plansAttached)

/-! ## Art. 3-G: suspension and closure -/

/-- Grounds of 3-G n.º 1 (open list). -/
structure Grounds where
  sanitaryRisk : Bool
  illTreatment : Bool
  seriousHealthWelfare : Bool
  lackSafetyOrEnvironment : Bool
  otherGround : Bool

/-- Measure that may be ordered. -/
inductive Measure
  | none | suspension | closure
  deriving DecidableEq, Repr

/-- Source: DL 276/2001 [decreto] art. 3-G n.os 1, 3 (vigor 2019-08-13). If a ground is proven and the DG decides
to act, the measure is suspension whenever the situation can be remedied in the short term, else closure. -/
def art3G_measure (g : Grounds) (dgActs remediableShortTerm : Bool) : Measure :=
  if (g.sanitaryRisk || g.illTreatment || g.seriousHealthWelfare || g.lackSafetyOrEnvironment || g.otherGround)
      && dgActs then
    if remediableShortTerm then .suspension else .closure
  else .none

/-- Source: DL 276/2001 [decreto] art. 3-G n.º 4 (vigor 2019-08-13). The suspension order fixes a period of at
most 180 days for the alterations. -/
def art3G_suspensionPeriodOk (days : Nat) : Bool := days ≤ 180

/-- Source: DL 276/2001 [decreto] art. 3-G n.º 4 (vigor 2019-08-13). After the suspension period, if the
alterations were not made, definitive closure may be ordered. -/
def art3G_closureAfterSuspension (fixedDays elapsedDays : Nat) (alterationsMade : Bool) : Bool :=
  fixedDays < elapsedDays && !alterationsMade

/-- Source: DL 276/2001 [decreto] art. 3-G n.º 5 (vigor 2019-08-13). The closure period fixed by DGAV must not
exceed five working days. -/
def art3G_closurePeriodOk (workingDays : Nat) : Bool := workingDays ≤ 5

/-- Source: DL 276/2001 [decreto] art. 3-G n.º 5 (vigor 2019-08-13). Compulsory closure may be requested once the
fixed period has passed and the housing has not ceased activity. -/
def art3G_compulsoryClosure (fixedWorkingDays elapsedWorkingDays : Nat) (ceased : Bool) : Bool :=
  fixedWorkingDays < elapsedWorkingDays && !ceased

theorem art3G_remediable_never_closure (g : Grounds) (a : Bool) : art3G_measure g a true ≠ .closure := by
  unfold art3G_measure; split <;> simp

/-! ## Art. 3-H: reopening after suspension -/

/-- Source: DL 276/2001 [decreto] art. 3-H n.º 1 (vigor 2019-08-13). The control visit takes place within 20 days
of the end of the suspension period. -/
def art3H_visitInTime (daysAfterTerm : Nat) : Bool := daysAfterTerm ≤ 20

/-- Source: DL 276/2001 [decreto] art. 3-H n.º 2 (vigor 2019-08-13). Decision deadline, in days after the end of
the suspension period: 10 days after the visit if one was made, else 30 days. -/
def art3H_decisionDeadline (visitDay : Option Nat) : Nat :=
  match visitDay with
  | some v => v + 10
  | none => 30

/-- Source: DL 276/2001 [decreto] art. 3-H n.º 2 (vigor 2019-08-13). No decision by the deadline: no tacit
approval, court remedy. -/
def art3H_status (decision : Option Bool) (visitDay : Option Nat) (daysAfterTerm : Nat) : PermitStatus :=
  match decision with
  | some true => .granted
  | some false => .refused
  | none => if daysAfterTerm > art3H_decisionDeadline visitDay then .pendingCourtRemedy else .pending

theorem art3H_visit_deadline_le_30 (v : Nat) (h : art3H_visitInTime v = true) :
    art3H_decisionDeadline (some v) ≤ art3H_decisionDeadline none := by
  simp [art3H_visitInTime, art3H_decisionDeadline] at *; omega

theorem art3H_late_visit_extends (v : Nat) (h : art3H_visitInTime v = false) :
    art3H_decisionDeadline none < art3H_decisionDeadline (some v) := by
  simp [art3H_visitInTime, art3H_decisionDeadline] at *; omega

theorem art3H_no_tacit_approval (v : Option Nat) (d : Nat) : art3H_status none v d ≠ .granted := by
  simp only [art3H_status]; split <;> simp

/-! ## Art. 5: records -/

/-- Kind of housing for the record duty. -/
structure Facility where
  nonProfit : Bool
  saleOnly : Bool
  collectionCentre : Bool
  hygienic : Bool

/-- Records that must be kept (art. 5 n.º 1 a)–d)). -/
structure Records where
  holderId : Bool
  animalId : Bool
  countBySpecies : Bool
  monthlyMovement : Bool
  deriving DecidableEq, Repr

/-- Source: DL 276/2001 [decreto] art. 5 n.os 1-3 (vigor 2012-12-17). Required records: a) except non-profit,
sale-only housing and collection centres; b) always; c) and d) except hygienic hosting. -/
def art5_required (f : Facility) : Records :=
  { holderId := !(f.nonProfit || f.saleOnly || f.collectionCentre)
    animalId := true
    countBySpecies := !f.hygienic
    monthlyMovement := !f.hygienic }

/-- Source: DL 276/2001 [decreto] art. 5 n.º 1 (vigor 2012-12-17). Records are kept for one year: still required on
`today` if it is before the same calendar day one year after the record. -/
def art5_mustKeep (recorded today : Date) : Bool :=
  decide (today < { recorded with y := recorded.y + 1 })

theorem art5_nonprofit_hygienic_only_id :
    art5_required ⟨true, false, false, true⟩ = ⟨false, true, false, false⟩ := by decide

/-! ## Art. 19: collected animals -/

/-- Source: DL 276/2001 [decreto] art. 19 n.º 3 (vigor 2012-12-17). A collected animal may be returned to its holder
if the prophylaxis rules are met and the upkeep expenses at the collection centre are paid. -/
def art19_mayReturn (prophylaxisOk expensesPaid : Bool) : Bool := prophylaxisOk && expensesPaid

/-- Source: DL 276/2001 [decreto] art. 19 n.º 4 (vigor 2012-12-17). An unclaimed animal may be ceded free of
charge, after the mandatory opinion of the municipal vet, to a private person or to a legal animal-welfare
institution with adequate conditions. -/
def art19_mayCede (claimed vetOpinionGiven : Bool) (toPrivate institutionLegalSuitable : Bool) : Bool :=
  !claimed && vetOpinionGiven && (toPrivate || institutionLegalSuitable)

/-- Source: DL 276/2001 [decreto] art. 19 n.º 5 (vigor 2012-12-17). Animals neither claimed nor ceded are
slaughtered by the municipal vet. -/
def art19_toBeSlaughtered (claimed ceded : Bool) : Bool := !claimed && !ceded

/-- Who may slaughter a companion animal. -/
inductive Actor
  | vet | competentPerson | police | other
  deriving DecidableEq, Repr

/-- Source: DL 276/2001 [decreto] art. 19 n.os 6-7 (vigor 2012-12-17). Only a vet or a competent person may
slaughter; police may slaughter immediately when urgent safety of people or other animals is at stake. -/
def art19_mayKill (a : Actor) (urgentSafety : Bool) : Bool :=
  match a with
  | .vet | .competentPerson => true
  | .police => urgentSafety
  | .other => false

theorem art19_police_only_urgent : art19_mayKill .police false = false ∧ art19_mayKill .police true = true :=
  ⟨rfl, rfl⟩

/-! ## Art. 27: dogs and cats -/

/-- Readings of "a partir da 8.ª semana de idade". -/
inductive WeekReading
  | ReadingA   -- 8 weeks completed (≥ 56 days)
  | ReadingB   -- start of the 8th week (≥ 49 days)
  deriving DecidableEq, Repr

/-- Source: DL 276/2001 [decreto] art. 27 n.º 2 (vigor 2003-12-22). Dogs and cats may be exposed at sale places
from the 8th week of age. -/
def art27_mayExpose (r : WeekReading) (ageDays : Nat) : Bool :=
  match r with
  | .ReadingA => 56 ≤ ageDays
  | .ReadingB => 49 ≤ ageDays

/-- Source: DL 276/2001 [decreto] art. 27 n.os 3-4, 7 (vigor 2003-12-22). Cage housing of dogs and cats: at most 15
days from entry; exercise at least once a day (for dogs in an outdoor enclosure); no grid floors in dog cages. -/
def art27_cageOk (isDog : Bool) (daysSinceEntry exercisesPerDay : Nat) (outdoorExercise gridFloor : Bool) : Bool :=
  daysSinceEntry ≤ 15 && 1 ≤ exercisesPerDay && (!isDog || (outdoorExercise && !gridFloor))

/-! ## Art. 31: fish -/

/-- Source: DL 276/2001 [decreto] art. 31 1) a), 2) a), 3) a) (vigor 2003-12-22). Minimum water (ml) for a total
fish length (mm) at `litresPer10cm` litres per 10 cm. -/
def art31_requiredMl (litresPer10cm totalFishMm : Nat) : Nat := litresPer10cm * 10 * totalFishMm

/-- Source: DL 276/2001 [decreto] art. 31 1) a), 2) a)-d) (vigor 2003-12-22). Freshwater aquarium: ≥ 45 l and
enough water for the fish; no goldfish in a spherical tank; filtration (permanent if heavily stocked with fragile
species); nitrite < 0.3 mg/l, oxygen > 5 mg/l. -/
def art31_freshwaterOk (litresPer10cm volumeMl totalFishMm : Nat) (goldfish spherical : Bool)
    (filtered permanentFiltration heavyFragile : Bool) (nitriteUgL oxygenUgL : Nat) : Bool :=
  45000 ≤ volumeMl && art31_requiredMl litresPer10cm totalFishMm ≤ volumeMl
    && !(goldfish && spherical) && filtered && (!heavyFragile || permanentFiltration)
    && nitriteUgL < 300 && 5000 < oxygenUgL

/-- Source: DL 276/2001 [decreto] art. 31 1) a), 3) a), c) (vigor 2003-12-22). Saltwater aquarium: ≥ 45 l
(1) a)), enough water at 20–30 l per 10 cm (3) a)), permanent filtration. The 200 l of 3) a) is only desirable. -/
def art31_saltwaterOk (litresPer10cm volumeMl totalFishMm : Nat) (permanentFiltration : Bool) : Bool :=
  45000 ≤ volumeMl && art31_requiredMl litresPer10cm totalFishMm ≤ volumeMl && permanentFiltration

theorem art31_example_matches_2l : art31_requiredMl 2 (90 * 25) = 45000 := by decide
theorem art31_example_fails_3l : art31_requiredMl 3 (90 * 25) > 45000 := by decide
theorem art31_salt_example_matches_20l : art31_requiredMl 20 (10 * 100) = 200000 := by decide

theorem art31_required_mono (r n n' : Nat) (h : n ≤ n') : art31_requiredMl r n ≤ art31_requiredMl r n' := by
  unfold art31_requiredMl; exact Nat.mul_le_mul_left _ h

/-! ## Art. 34: separation by species -/

/-- Who keeps the animals. -/
inductive Keeper
  | salePlace | operatorReceiver | other
  deriving DecidableEq, Repr

/-- Source: DL 276/2001 [decreto] art. 34 n.os 1-2 (vigor 2003-12-22). Animals must be separated by species at
sale places, and by operators-receivers that hold them more than 24 hours. -/
def art34_separationRequired (k : Keeper) (hoursHeld : Nat) : Bool :=
  match k with
  | .salePlace => true
  | .operatorReceiver => 24 < hoursHeld
  | .other => false

/-! ## Art. 35: fairs and markets -/

/-- Inputs for a sale at a fair or market. -/
structure FairSale where
  welfareConditions : Bool    -- n.º 1 a)-e)
  dogOrCat : Bool
  dogCatRequirements : Bool   -- n.º 2 a) and art. 27 with adaptations
  ageDays : Nat
  privateOrganizer : Bool
  municipalAuthorisation : Bool
  priorCommunication : Bool   -- n.º 3 b), n.os 4-5
  itinerant : Bool

/-- Source: DL 276/2001 [decreto] art. 35 n.os 1-3, 6 (vigor 2012-12-17). A sale at a fair or market is allowed iff
the welfare conditions hold, dogs and cats meet their requirements and are over 8 weeks old, a private organiser
has the municipal authorisation, the prior communication was made, and the sale is not itinerant. -/
def art35_saleAllowed (s : FairSale) : Bool :=
  s.welfareConditions && (!s.dogOrCat || (s.dogCatRequirements && 56 < s.ageDays))
    && (!s.privateOrganizer || s.municipalAuthorisation) && s.priorCommunication && !s.itinerant

theorem art27_art35_gap (r : WeekReading) :
    art27_mayExpose r 56 = true ∧
    art35_saleAllowed ⟨true, true, true, 56, false, false, true, false⟩ = false := by
  cases r <;> decide

/-! ## Art. 54: transfer of ownership -/

/-- Source: DL 276/2001 [decreto] art. 54 (vigor 1900-01-01). A transfer of a companion animal is accompanied by:
a) cession declaration / contract and invoice / donation proof; b) electronic identification proof for dogs and
cats; c) a vet health declaration valid for at least 15 days; d) vaccination and clinical history. -/
def art54_documentsComplete (cessionDoc dogOrCat electronicIdProof : Bool) (vetDeclValidityDays : Option Nat)
    (vaccineHistory : Bool) : Bool :=
  cessionDoc && (!dogOrCat || electronicIdProof)
    && (match vetDeclValidityDays with | some d => 15 ≤ d | none => false) && vaccineHistory

theorem art54_non_dogcat_no_id (d : Nat) (h : 15 ≤ d) :
    art54_documentsComplete true false false (some d) true = true := by
  simp [art54_documentsComplete, h]

end Law.Acts.DL_276_2001.P007
