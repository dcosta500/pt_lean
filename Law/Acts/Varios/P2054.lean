import Law.Common

/-!
# Varios batch 2054: assorted short acts

## Articles formalized
* Lei 70/2021 art. 3 (time window of the exemption of art. 2: facts after 2021-09-14 and up to 2022-12-31, or
  2023-03-31 for operations whose capital is paid only at the end of the contract).
* Lei 47/2021 art. 2 (30-day deadline for the Government to start negotiations).
* Lei 4/2026 art. 7 (entry into force 30 days after publication).
* Lei 12-B/2026 art. 2 (ISP minimum unit rates 199,89 € petrol, 156,66 € diesel) and art. 3 (in force from the day
  after publication until 2026-12-31).
* Portaria 715/1989 anexo arts. 23 (sea report within 48 hours, after visa), 27 (logbooks kept at least two years),
  31 (grounds for cancelling the registration, 180 days without news), 40 (crew complement fixed within three working
  days, application documents).
* Portaria 566/1990 anexo art. 6 (fishing restrictions in the zone and in area 1: 10 m, 300 m, night, visibility).
* Portaria 578/1994 arts. 2 (access conditions, 10-year land use), 3 (excluded projects, 10 000 / 2 000 contos),
  5 (eligible expenses, overheads up to 12 %), 6 (non-eligible expenses, eggs/juveniles above 5 %), 7 (aid shares
  10/50, 25/50, 25/75 %), 10 (60-day contract, loss of the aid, payment condition), 11 (start within 180 days,
  insurance at least the aid).
* Portaria 592/1995 arts. 11 (CFT: six members, three doctors and three pharmacists, every 15 days) and 13 (CAH:
  weekly meeting with at least 50 % of its members).
* Portaria 940-A/1995 arts. 1 (ages 7 to 16 at the start of the activity), 9 (abandoned clothes after one month),
  11 (refund on withdrawal).
* Portaria 1109-A/2000 anexo art. 5 (applications by 30 November, single application when more than 50 % of the
  animals are in one POR region, documents).

## Modelling choices and readings
* Day periods count from the day after the trigger (`Date.addDays`); the trigger of Lei 47/2021 art. 2 is not stated
  and is read as the law's entry into force (a parameter). Lei 4/2026 art. 7: entry on publication + 30 days.
* Lei 12-B/2026 art. 2: the article does not state the unit of the amounts (they are compared in cents of whatever
  unit the IEC code uses). The minimum binds only on dates in the art. 3 window (`minimumBinds`).
* Portaria 715/1989 art. 23 n.º 2: the start of the 48 hours is not stated ("nos termos legais"); elapsed hours are an
  input, and the visa is a precondition of a compliant sending. Art. 40 n.º 3: working days skip Saturdays, Sundays
  and a caller-supplied holiday predicate; the day of presentation is not counted. Art. 31 d): "ao fim de 180 dias"
  read as at least 180 days.
* Portaria 578/1994: amounts in contos (art. 3) and in a common currency unit elsewhere. Art. 5 n.º 1 f): the cap is
  12 % of the budgeted eligible investment, given as an input. Art. 6 g): only the part of the eggs/juveniles/breeders
  purchase above 5 % of the net eligible investment is non-eligible (the other reading, the whole purchase, is
  `eggsEligibleWhole`). Art. 7: n.º 2 (public promoters) overrides n.º 1, including for pilot units. Art. 10 n.º 2:
  loss only when the contract is not signed within 60 days and the cause is imputable to the candidate.
* Portaria 940-A/1995 art. 1: "entre os 7 e os 16 anos" read inclusively on completed years at the start date.
  Art. 9: "um mês após o termo" is the same day of the next month (clamped to the month end). Art. 11 a): the written
  notice must be at least 30 days before the start of the shift.
* Portaria 592/1995 art. 13: "pelo menos 50 %" compared as `2 * present ≥ members`.

## Findings
None.

## Notes (not findings)
* Lei 12-B/2026 art. 3: the DB vigor of the article (2026-10-20) differs from the date the text gives (day after
  publication on 2026-04-15); this is treated as a DB artefact.
* Portaria 578/1994 art. 7: private projects get at most 75 % public money (`private_total_le_75`), public ones 100 %
  (`public_total_100`).
* Portaria 940-A/1995 art. 11 b) and c) carry no time limit: a withdrawal on the day of the start still refunds when
  another candidate takes the place.

## Left out
The content of the exemption of Lei 70/2021 art. 2, the IEC rate intervals of Lei 12-B/2026 art. 2 n.º 2, the
negotiation content of Lei 47/2021 art. 3, which experts may inspect (Portaria 715/1989 art. 23 n.º 1) and which books
are required (art. 27 n.º 1-2, judgment / other legislation).
-/

namespace Law.Acts.Varios.P2054

open Law

/-! ## Lei 70/2021 -/

/-- Source: Lei 70/2021 [corpo] art. 3 (vigor 2022-06-28). Last day of the window: 2023-03-31 for operations whose capital is paid only at the end of the contract (b), otherwise 2022-12-31 (a). -/
def exemptionLastDay (capitalPaidAtEnd : Bool) : Date :=
  if capitalPaidAtEnd then ⟨2023, 3, 31⟩ else ⟨2022, 12, 31⟩

/-- Source: Lei 70/2021 [corpo] art. 3 (vigor 2022-06-28). The exemption applies to a tax fact occurring after 2021-09-14 and by the last day. -/
def exemptionApplies (capitalPaidAtEnd : Bool) (fact : Date) : Bool :=
  decide ((⟨2021, 9, 14⟩ : Date) < fact) && decide (fact ≤ exemptionLastDay capitalPaidAtEnd)

/-- The bullet-capital window contains the general one. -/
theorem exemption_bullet_wider (d : Date) (h : exemptionApplies false d = true) :
    exemptionApplies true d = true := by
  unfold exemptionApplies exemptionLastDay at *
  simp only [Bool.and_eq_true, decide_eq_true_eq, Bool.false_eq_true, if_false, if_true] at *
  obtain ⟨h1, h2⟩ := h
  refine ⟨h1, ?_⟩
  have h3 : d.key ≤ Date.key ⟨2022, 12, 31⟩ := h2
  show d.key ≤ Date.key ⟨2023, 3, 31⟩
  simp only [Date.key] at *
  omega

/-- 14 September 2021 itself is excluded. -/
theorem exemption_excludes_sept14 (b : Bool) : exemptionApplies b ⟨2021, 9, 14⟩ = false := by
  cases b <;> decide

/-! ## Lei 47/2021 -/

/-- Source: Lei 47/2021 [corpo] art. 2 (vigor 2021-07-24). Last day for the Government to start negotiations: 30 days after the trigger (read as entry into force). -/
def negotiationDeadline (trigger : Date) : Date := trigger.addDays 30

/-- Source: Lei 47/2021 [corpo] art. 2 (vigor 2021-07-24). Negotiations started on `start` comply with the deadline. -/
def negotiationInTime (trigger start : Date) : Bool := decide (start ≤ negotiationDeadline trigger)

/-! ## Lei 4/2026 -/

/-- Source: Lei 4/2026 [decreto] art. 7 (vigor 1900-01-01). Entry into force 30 days after publication. -/
def lei4_2026Entry (publication : Date) : Date := publication.addDays 30

/-- Published 2026-01-07 (DR n.º 4/2026): in force on 2026-02-06. -/
example : lei4_2026Entry ⟨2026, 1, 7⟩ = ⟨2026, 2, 6⟩ := by decide

/-! ## Lei 12-B/2026 -/

/-- Fuels covered by Lei 12-B/2026 art. 2. -/
inductive Fuel | petrol | diesel
  deriving DecidableEq, Repr

/-- Source: Lei 12-B/2026 [corpo] art. 2 n.º 1 (vigor 1900-01-01). Minimum ISP unit rate: 199,89 € unleaded petrol (NC 2710 12 41-49), 156,66 € diesel (NC 2710 19 43-48, 2710 20 11-19), in cents. -/
def ispMinimum : Fuel → Cents
  | .petrol => 19989
  | .diesel => 15666

/-- Source: Lei 12-B/2026 [corpo] art. 3 (vigor 2026-10-20). In force from the day after publication until 31 December 2026. -/
def lei12B_inForce (publication d : Date) : Bool :=
  decide (publication.addDays 1 ≤ d) && decide (d ≤ (⟨2026, 12, 31⟩ : Date))

/-- Publication date of Lei 12-B/2026 (DR n.º 73/2026, Suplemento, 2026-04-15). -/
def lei12B_publication : Date := ⟨2026, 4, 15⟩

/-- Source: Lei 12-B/2026 [corpo] art. 2 n.º 1 (vigor 1900-01-01). On date `d`, the minimum of art. 2 binds a rate only within the art. 3 window. -/
def minimumBinds (d : Date) : Bool := lei12B_inForce lei12B_publication d

/-- Source: Lei 12-B/2026 [corpo] art. 2 n.º 1 (vigor 1900-01-01). A unit rate respects the minimum (trivially, outside the window). -/
def rateRespectsMinimum (f : Fuel) (d : Date) (rate : Cents) : Bool :=
  !minimumBinds d || decide (ispMinimum f ≤ rate)

theorem minimum_from_april16 : minimumBinds ⟨2026, 4, 16⟩ = true ∧ minimumBinds ⟨2026, 4, 15⟩ = false := by
  decide

theorem minimum_lapses_2027 (rate : Cents) (f : Fuel) : rateRespectsMinimum f ⟨2027, 1, 1⟩ rate = true := by
  have h : minimumBinds ⟨2027, 1, 1⟩ = false := by decide
  simp [rateRespectsMinimum, h]

/-! ## Portaria 715/1989 -/

/-- Source: Portaria 715/1989 [anexo] art. 23 n.º 2 (vigor 1900-01-01). The sea report is sent in time: already visaed and within 48 hours. -/
def seaReportCompliant (visaed : Bool) (hoursElapsed : Nat) : Bool := visaed && decide (hoursElapsed ≤ 48)

/-- Source: Portaria 715/1989 [anexo] art. 23 n.º 1 (vigor 1900-01-01). A survey is required when a MAR ship calls at a national port with damage to ship or cargo and a survey is found necessary. -/
def surveyRequired (marShip callsNationalPort damage surveyNecessary : Bool) : Bool :=
  marShip && callsNationalPort && damage && surveyNecessary

/-- Source: Portaria 715/1989 [anexo] art. 27 n.º 3 (vigor 1900-01-01). Logbooks of the date `entry` may be discarded on `today` only after at least two years. -/
def logbookMayBeDiscarded (entry today : Date) : Bool :=
  decide ((⟨entry.y + 2, entry.m, entry.d⟩ : Date) ≤ today)

/-- Grounds of Portaria 715/1989 art. 31. -/
inductive CancelGround
  | soldForeignFlag
  | soldForScrap
  | shipwreck
  | presumedLoss (daysWithoutNews : Nat)

/-- Source: Portaria 715/1989 [anexo] art. 31 (vigor 1900-01-01). The owner (or legal representative) may request cancellation: a)-c) outright; d) only after 180 days without news since leaving the last port of call. -/
def cancellationGroundValid : CancelGround → Bool
  | .soldForeignFlag | .soldForScrap | .shipwreck => true
  | .presumedLoss n => decide (180 ≤ n)

/-- Saturday or Sunday (`Date.weekday`: 0 = Monday). -/
def isWeekend (t : Date) : Bool := t.weekday ≥ 5

/-- Source: Portaria 715/1989 [anexo] art. 40 n.º 3 (vigor 1900-01-01). The `n`-th working day after `start` (weekends and `holiday` skipped). -/
def addWorkingDays (holiday : Date → Bool) : Date → Nat → Date
  | t, 0 => t
  | t, n + 1 =>
    let next := nextWorking holiday (t.addDays 1) 10
    addWorkingDays holiday next n
where
  /-- First working day on or after `t` (bounded search; ten days covers any run of weekends and holidays). -/
  nextWorking (holiday : Date → Bool) (t : Date) : Nat → Date
    | 0 => t
    | k + 1 => if isWeekend t || holiday t then nextWorking holiday (t.addDays 1) k else t

/-- Source: Portaria 715/1989 [anexo] art. 40 n.º 3 (vigor 1900-01-01). Deadline for fixing the crew complement: three working days counted from presentation of the application. -/
def lotacaoDeadline (holiday : Date → Bool) (presentation : Date) : Date :=
  addWorkingDays holiday presentation 3

/-- Application filed on Friday 2026-12-11 (no holidays): deadline Wednesday 2026-12-16. -/
example : lotacaoDeadline (fun _ => false) ⟨2026, 12, 11⟩ = ⟨2026, 12, 16⟩ := by decide +kernel

/-- Source: Portaria 715/1989 [anexo] art. 40 n.º 2 (vigor 1900-01-01). Mandatory documents a), b), c), e) (d is optional). -/
structure LotacaoApplication where
  shipSummary : Bool
  generalPlan : Bool
  lifesavingMeans : Bool
  reasonedProposal : Bool

/-- Source: Portaria 715/1989 [anexo] art. 40 n.º 1 (vigor 1900-01-01). The application by the owner (armador) or legal representative is complete. -/
def lotacaoApplicationComplete (byOwnerOrRep : Bool) (a : LotacaoApplication) : Bool :=
  byOwnerOrRep && a.shipSummary && a.generalPlan && a.lifesavingMeans && a.reasonedProposal

/-! ## Portaria 566/1990 -/

/-- A fishing activity in the zone of Portaria 566/1990. Distances in metres. -/
structure Fishing where
  unauthorisedGearUsedOrAboard : Bool       -- 1 a), b)
  fromLand : Bool
  landGearAllowed : Bool                    -- cana de pesca, linha de mão, rapeta (1 c)
  harmsGearAlreadySet : Bool                -- 1 d)
  gearFixedToLand : Bool                    -- 1 e)
  beatingWater : Bool                       -- 1 f)
  lightLure : Bool                          -- 1 g)
  targetsMeixao : Bool
  atNight : Bool                            -- 1 h): from sunset to sunrise
  rapeta : Bool
  forbiddenMeans : Bool                     -- 1 i)
  roeBait : Bool                            -- 1 j)
  lowWaterArea : Bool                       -- 1 l)
  dgpExceptionalAuthorisation : Bool
  inArea1 : Bool
  hookFromAnchoredBoat : Bool               -- 2 a) 1)
  distanceToBank : Nat
  bathingZoneInSeason : Bool                -- 2 a) 2)
  distanceToBeachLine : Nat
  poorVisibility : Bool                     -- 2 b)

/-- Source: Portaria 566/1990 [anexo] art. 6 n.º 1 (vigor 1900-01-01). The general restrictions of the zone are met. -/
def zoneRestrictionsMet (f : Fishing) : Bool :=
  !f.unauthorisedGearUsedOrAboard
  && (!f.fromLand || f.landGearAllowed)
  && !f.harmsGearAlreadySet && !f.gearFixedToLand && !f.beatingWater
  && (!f.lightLure || f.targetsMeixao)
  && (!f.atNight || f.rapeta)
  && !f.forbiddenMeans && !f.roeBait
  && (!f.lowWaterArea || f.dgpExceptionalAuthorisation)

/-- Source: Portaria 566/1990 [anexo] art. 6 n.º 2 (vigor 1900-01-01). Additional safety restrictions in area 1: not under 10 m from the banks with hook gear from anchored boats, not under 300 m from the beach line in bathing zones in season, not with poor visibility. -/
def area1RestrictionsMet (f : Fishing) : Bool :=
  !f.inArea1 ||
    (!(f.hookFromAnchoredBoat && decide (f.distanceToBank < 10))
     && !(f.bathingZoneInSeason && decide (f.distanceToBeachLine < 300))
     && !f.poorVisibility)

/-- Source: Portaria 566/1990 [anexo] art. 6 (vigor 1900-01-01). Fishing is permitted. -/
def fishingPermitted (f : Fishing) : Bool := zoneRestrictionsMet f && area1RestrictionsMet f

/-! ## Portaria 578/1994 -/

/-- Source: Portaria 578/1994 [corpo] art. 2 n.º 1 (vigor 1998-08-01). Access: legally constituted at application, installation authorisation obtained, and land owned or usable for at least 10 years. -/
def aquacultureApplicantEligible (constituted authorised ownsLand : Bool) (yearsOfUseRight : Nat) : Bool :=
  constituted && authorised && (ownsLand || decide (10 ≤ yearsOfUseRight))

/-- Source: Portaria 578/1994 [corpo] art. 2 n.º 2 (vigor 1998-08-01). The application includes the technical project and the economic-financial feasibility study. -/
def aquacultureApplicationComplete (technicalProject feasibilityStudy : Bool) : Bool :=
  technicalProject && feasibilityStudy

/-- Source: Portaria 578/1994 [corpo] art. 3 c) (vigor 1998-08-01). Minimum global investment in contos: 2 000 for equipment acquisition, otherwise 10 000. -/
def minimumInvestmentContos (equipmentOnly : Bool) : Nat := if equipmentOnly then 2000 else 10000

/-- Source: Portaria 578/1994 [corpo] art. 3 (vigor 1998-08-01). A project is excluded when outside art. 1's objectives (a), aimed at species in surplus (b), or below the minimum investment (c). -/
def projectExcluded (fitsObjectives surplusSpecies equipmentOnly : Bool) (investmentContos : Nat) : Bool :=
  !fitsObjectives || surplusSpecies || decide (investmentContos < minimumInvestmentContos equipmentOnly)

/-- Source: Portaria 578/1994 [corpo] art. 5 n.º 1 f) (vigor 1998-08-01). Eligible overheads and contingencies: at most 12 % of the budgeted eligible investment (exact, `Rate` scale ×10⁵). -/
def eligibleOverheadsScaled (overheads budgetedEligible : Cents) : Int :=
  min (overheads * 100000) (scaled budgetedEligible 12000)

/-- Source: Portaria 578/1994 [corpo] art. 6 g) (vigor 1998-08-01). Eligible part of eggs/juveniles/breeders: up to 5 % of the net eligible investment (exact, scale ×10⁵). -/
def eggsEligibleScaled (eggs netEligible : Cents) : Int :=
  min (eggs * 100000) (scaled netEligible 5000)

/-- Source: Portaria 578/1994 [corpo] art. 6 g) (vigor 1998-08-01). Alternative reading: the whole purchase is non-eligible once it exceeds 5 %. -/
def eggsEligibleWhole (eggs netEligible : Cents) : Int :=
  if eggs * 100000 ≤ scaled netEligible 5000 then eggs * 100000 else 0

/-- The two readings of art. 6 g) differ exactly when the purchase exceeds 5 % of the net investment. -/
theorem eggs_readings_differ (eggs net : Cents) (h : net * 5000 < eggs * 100000) :
    eggsEligibleWhole eggs net = 0 ∧ eggsEligibleScaled eggs net = net * 5000 := by
  unfold eggsEligibleWhole eggsEligibleScaled scaled
  have hx : ¬ (eggs * 100000 ≤ net * 5000) := by unfold Cents at *; omega
  refine ⟨if_neg hx, ?_⟩
  rw [Int.min_def, if_neg hx]

/-- Source: Portaria 578/1994 [corpo] art. 6 b) (vigor 1998-08-01). Office material is non-eligible unless it is computer/telematic equipment (including CCTV needed for the project). -/
def officeMaterialEligible (isITorTelematic : Bool) : Bool := isITorTelematic

/-- Promoter type and project kind for Portaria 578/1994 art. 7. -/
structure AidCase where
  publicPromoter : Bool
  pilotUnit : Bool

/-- Source: Portaria 578/1994 [corpo] art. 7 n.º 1-2 (vigor 1998-08-01). Share of the Portuguese State in the eligible investment (milli-percent): 25 % for public promoters and pilot units, otherwise 10 %. -/
def stateShare (c : AidCase) : Rate :=
  if c.publicPromoter then 25000 else if c.pilotUnit then 25000 else 10000

/-- Source: Portaria 578/1994 [corpo] art. 7 n.º 1-2 (vigor 1998-08-01). Share of IFOP: 75 % for public promoters, otherwise 50 %. -/
def ifopShare (c : AidCase) : Rate := if c.publicPromoter then 75000 else 50000

theorem public_total_100 (pilot : Bool) : stateShare ⟨true, pilot⟩ + ifopShare ⟨true, pilot⟩ = 100000 := by
  cases pilot <;> decide

theorem private_total_le_75 (c : AidCase) (h : c.publicPromoter = false) :
    stateShare c + ifopShare c ≤ 75000 := by
  cases c with
  | mk p u => cases p <;> cases u <;> simp_all [stateShare, ifopShare] <;> decide

/-- Source: Portaria 578/1994 [corpo] art. 10 n.º 1 (vigor 1998-08-01). Last day to sign the aid contract with IFADAP: 60 days after communication of the award. -/
def contractDeadline (communication : Date) : Date := communication.addDays 60

/-- Source: Portaria 578/1994 [corpo] art. 10 n.º 2 (vigor 1998-08-01). The right to the aid is lost when the contract is not signed by the deadline for a cause imputable to the candidate. -/
def aidLost (communication : Date) (signed : Option Date) (imputable : Bool) : Bool :=
  imputable && match signed with
    | none => true
    | some s => decide (contractDeadline communication < s)

/-- Source: Portaria 578/1994 [corpo] art. 10 n.º 3 (vigor 1998-08-01). Payment only with tax and social-security situation regularised. -/
def aidPayable (contractSigned taxRegular socialSecurityRegular : Bool) : Bool :=
  contractSigned && taxRegular && socialSecurityRegular

/-- Source: Portaria 578/1994 [corpo] art. 11 a) (vigor 1998-08-01). Execution must start within 180 days of the contract. -/
def executionStartInTime (contract start : Date) : Bool := decide (start ≤ contract.addDays 180)

/-- Source: Portaria 578/1994 [corpo] art. 11 d) (vigor 1998-08-01). Insurance of at least the aid granted when buildings or installations are built or bought. -/
def insuranceCompliant (buildings : Bool) (insured aid : Cents) : Bool := !buildings || decide (aid ≤ insured)

/-! ## Portaria 592/1995 -/

/-- Source: Portaria 592/1995 [corpo] art. 11 n.º 1-2 (vigor 1900-01-01). The CFT has six members, three doctors and three pharmacists, chaired by the clinical director or a deputy he designates. -/
def cftCompositionValid (doctors pharmacists : Nat) (chairIsClinicalDirectorOrDeputy : Bool) : Bool :=
  decide (doctors = 3) && decide (pharmacists = 3) && chairIsClinicalDirectorOrDeputy

/-- Source: Portaria 592/1995 [corpo] art. 11 n.º 3 (vigor 1900-01-01). Next ordinary CFT session: 15 days after the last. -/
def cftNextOrdinary (last : Date) : Date := last.addDays 15

/-- Source: Portaria 592/1995 [corpo] art. 13 n.º 2 (vigor 1900-01-01). The CAH meets with at least 50 % of its members. -/
def cahQuorum (members present : Nat) : Bool := decide (members ≤ 2 * present)

/-- With an odd membership the quorum is a strict majority. -/
theorem cah_quorum_odd (k p : Nat) : cahQuorum (2 * k + 1) p = true ↔ k + 1 ≤ p := by
  simp [cahQuorum]; omega

/-! ## Portaria 940-A/1995 -/

/-- Completed years of age on `on` for someone born on `birth`. -/
def ageOn (birth on : Date) : Nat :=
  if on.m * 100 + on.d < birth.m * 100 + birth.d then on.y - birth.y - 1 else on.y - birth.y

/-- Source: Portaria 940-A/1995 [decreto] art. 1 (vigor 1995-08-31). A child of an SOFE beneficiary aged 7 to 16 (inclusive, completed years) at the start of the activity may attend. -/
def colonyEligible (childOfBeneficiary : Bool) (birth start : Date) : Bool :=
  childOfBeneficiary && decide (7 ≤ ageOn birth start) && decide (ageOn birth start ≤ 16)

/-- Turning 17 the day before the start excludes; turning 7 on the start day includes. -/
example : colonyEligible true ⟨2009, 7, 31⟩ ⟨2026, 8, 1⟩ = false ∧
    colonyEligible true ⟨2019, 8, 1⟩ ⟨2026, 8, 1⟩ = true := by decide

/-- Same day one month later, clamped to the end of the month. -/
def addOneMonth (t : Date) : Date :=
  let y := if t.m = 12 then t.y + 1 else t.y
  let m := if t.m = 12 then 1 else t.m + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-- Source: Portaria 940-A/1995 [decreto] art. 9 n.º 3 (vigor 1900-01-01). SOFE may dispose of abandoned clothes and objects not claimed within one month after the end of the colony. -/
def sofeMayDispose (colonyEnd today : Date) (claimed : Bool) : Bool :=
  !claimed && decide (addOneMonth colonyEnd < today)

/-- Source: Portaria 940-A/1995 [decreto] art. 11 (vigor 1995-08-31). A withdrawal refunds the contribution paid only with written notice at least 30 days before the shift (a), proven health reasons (b), or another candidate taking the place (c). -/
def withdrawalRefund (writtenNotice : Option Date) (shiftStart : Date) (healthProven replaced : Bool) : Bool :=
  (match writtenNotice with
    | some n => decide (n.toDays + 30 ≤ shiftStart.toDays)
    | none => false)
  || healthProven || replaced

/-- A late notice (29 days before) without b) or c) gives no refund. -/
example : withdrawalRefund (some ⟨2026, 7, 3⟩) ⟨2026, 8, 1⟩ false false = false ∧
    withdrawalRefund (some ⟨2026, 7, 2⟩) ⟨2026, 8, 1⟩ false false = true := by decide

/-! ## Portaria 1109-A/2000 -/

/-- Source: Portaria 1109-A/2000 [anexo] art. 5 n.º 1 (vigor 2006-04-25). Applications are filed with the DRA by 30 November of each year. -/
def applicationInTime (filed : Date) : Bool := decide (filed ≤ (⟨filed.y, 11, 30⟩ : Date))

/-- Breed groups of Portaria 1109-A/2000 art. 5. -/
inductive BreedGroup | autochthonous | exotic | friesian
  deriving DecidableEq

/-- Source: Portaria 1109-A/2000 [anexo] art. 5 n.º 2-3 (vigor 2006-04-25). A single application to one POR is allowed only for autochthonous breeds with more than 50 % of the animals in that POR's region (or when all animals are in one POR); otherwise one per POR involved. -/
def singleApplicationAllowed (g : BreedGroup) (porsInvolved animalsInRegion totalAnimals : Nat) : Bool :=
  decide (porsInvolved ≤ 1) ||
    (decide (g = .autochthonous) && decide (totalAnimals < 2 * animalsInRegion))

/-- Source: Portaria 1109-A/2000 [anexo] art. 5 n.º 4 (vigor 2006-04-25). The application file is complete: documents a) to j), i) only when applicable. -/
def applicationFileComplete (docsAtoH : Fin 8 → Bool) (financialDocsApplicable financialDocs plan : Bool) : Bool :=
  (List.finRange 8).all docsAtoH && (!financialDocsApplicable || financialDocs) && plan

/-- Friesian and exotic breeds spread over two PORs always need one file per POR. -/
theorem friesian_two_por (inReg tot : Nat) : singleApplicationAllowed .friesian 2 inReg tot = false := by
  simp [singleApplicationAllowed]

end Law.Acts.Varios.P2054
