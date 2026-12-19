import Law.Common
import Law.Coimas.Frames

/-!
# DLR 12/2019/M, batch 007: gas installations in buildings (Madeira)

## Articles formalized
* art. 4 (main elements of a gas installation): the conditional list (3rd-class reducer above 1,5 bar, floor
  branch with more than one dwelling per floor) and the meter that belongs to the installation but not to its owner.
* art. 12 (technical complaints to the DRET): required contents, 10-day decision period with suspension.
* art. 15 (defect types G / NG-1 / NG-2): effect on supply, 60-day repair period for NG-1, 60-day deadline for the
  DRET defect list after entry into force.
* art. 16 (inspection declaration): 3-day sending period, 60-day validity with NG-1, supply with unused points
  capped, no putting into service without one ready appliance.
* art. 18 (complaints about inspections): 10 working days, 10-day EIG opinion, who pays the technical check.
* art. 20 (maintenance): always by an EI, who requests and pays, 30-day extraordinary inspection.
* art. 21 (periodic inspection): 3 / 5-year periods, 60-day window, 10-day notice before the cut, fee ban.
* art. 22 (periodic inspection outcome): G (24 h), NG-1 (60 days + 10-day notice), resumption only with a new
  approved declaration.
* art. 25 (register): contents and 10-day registration period.
* art. 28 (coimas): frames 250–3 500 / 450–40 000 euros, the list of sanctioned provisions and who answers,
  negligence and attempt.
* art. 32 (transitional rules): which models / procedures / defect list apply until the new ones exist; the fee floor
  of 50 % of the Portaria 147/2012 maxima.
* art. 34 (entry into force): 180 days after publication (2019-08-14), i.e. 2020-02-10; art. 25 only from the
  availability of the electronic platform.

## Modelling choices and readings
* Periods "de N dias" are day counts on an abstract day index (`Nat`) from their trigger; "dias úteis" (art. 18 n.º 1)
  takes the count of working days elapsed as input. Whether the CPA's counting rules turn the plain "dias" into
  working days is not modelled. The art. 34 period uses `Date.addDays`.
* Art. 4 n.º 1 b): "superior a 1,5 bar" is strict (pressure in millibar, 1 500 mbar exactly needs no reducer).
  n.º 1 f): the floor branch is conditional on "mais de um fogo por piso"; the dwelling branch ("e derivação de
  fogo") is read as always required. n.º 1 c) "quando aplicável" is an input. n.º 2 (elements from type-specific
  norms) is left out.
* Art. 15 n.º 3 a) / art. 22 n.º 3: the 60-day NG-1 repair period runs from the inspection, as the art. 16 n.º 3
  validity does.
* Art. 18 n.º 4–5 know only two outcomes (favourable to the complainant / to the EIG); a partly favourable decision
  is not provided for and is not modelled.
* Art. 20 n.º 3: the condominium exception (a) is checked before the lease exception (b); the usufructuary, "caso
  exista", displaces the owner.
* Art. 21 n.º 1: an installation that is both of a public use-type (a) and over ten years old without remodelling (b)
  falls under both alíneas; the shorter (3-year) period is taken, which also satisfies (b). Age "há mais de 10 anos"
  is strict. The baseline date of the period is an input (art. 23 n.º 4 is outside this batch).
* Art. 21 n.º 2: "durante os 60 dias anterior aos prazos" is the window [due − 60, due].
* Art. 28 n.º 2: negligence halves both limits; attempt is "especialmente atenuada", which under RGCO art. 18 n.º 3
  also halves both limits, so the two frames coincide (`attempt_frame_eq_negligent_frame`).
* Art. 34 n.º 2: art. 25 takes effect at the later of the platform date and the decree's entry into force.

## Findings
None.

## Notes (not findings)
* Art. 25 n.º 5 says "para efeitos da alínea b) do n.º 1" (n.º 1 b) are the EI compliance declarations); the sense
  is the register of art. 24 n.º 2 b). Harmless.
* Art. 28 n.º 1 c) sanctions the EIG for the whole of art. 16, including n.º 6 (no putting into service without an
  appliance), which is not an EIG act; and n.º 1 leaves unsanctioned the owner's duty to request the periodic
  inspection (art. 21 n.º 2) and the 30-day extraordinary inspection (art. 20 n.º 4); their consequence is the cut
  of art. 21 n.º 4–5 (`owner_periodic_duty_unsanctioned`). Choices of the text.
* Art. 21 n.º 1 imposes no periodic inspection on non-public use-types (I, II) installed ten years ago or less, or
  remodelled (`young_residential_not_periodic`).
* The frames of art. 28 sit inside the RGCO defaults (art. 17) for both dolo and negligence
  (`frames_within_rgco`).
* Art. 16 n.º 3 validity (60 days) ends exactly when the NG-1 repair period of art. 15 n.º 3 a) ends
  (`ng1_validity_matches_repair`); the earliest cut for an uncorrected NG-1 is day 70 (`ng1_earliest_cut`).
* Art. 32 n.º 5 states only a floor (50 % of the maxima); it is silent on whether the maxima still bind.
-/

namespace Law.Acts.DLR_12_2019_M.P007
open Law

/-! ## Art. 34 — entry into force -/

/-- Publication date of DLR 12/2019/M (Diário da República n.º 155/2019, Série I de 2019-08-14). -/
def publication : Date := ⟨2019, 8, 14⟩

/-- Source: DLR 12/2019/M [corpo] art. 34 n.º 1 (vigor 1900-01-01). "entra em vigor 180 dias após a sua publicação". -/
def entryIntoForce : Date := publication.addDays 180

theorem entryIntoForce_date : entryIntoForce = ⟨2020, 2, 10⟩ := by decide +kernel

/-- Source: DLR 12/2019/M [corpo] art. 34 n.º 2 (vigor 1900-01-01). Art. 25 has effect from the platform date
(not before the decree itself is in force). -/
def art25InEffect (platformAvailable : Option Date) (t : Date) : Bool :=
  match platformAvailable with
  | none => false
  | some p => p.key ≤ t.key && entryIntoForce.key ≤ t.key

/-! ## Art. 4 — main elements -/

inductive Element
  | generalShutoffValve | reducer3rdClass | pressureLimiter | pressureRegulator | riser
  | floorBranch | dwellingBranch | shutoffDevices | meters
  deriving DecidableEq, Repr

structure BuildingSupply where
  /-- supply pressure of the building, in millibar -/
  supplyMilliBar : Nat
  /-- largest number of dwellings (fogos) on one floor -/
  dwellingsPerFloor : Nat
  /-- "Limitador de pressão, quando aplicável" -/
  limiterApplicable : Bool

/-- Source: DLR 12/2019/M [corpo] art. 4 n.º 1 (vigor 1900-01-01). Required main elements of a gas installation. -/
def mainElements (b : BuildingSupply) : List Element :=
  [Element.generalShutoffValve]
  ++ (if b.supplyMilliBar > 1500 then [Element.reducer3rdClass] else [])
  ++ (if b.limiterApplicable then [Element.pressureLimiter] else [])
  ++ [Element.pressureRegulator, Element.riser]
  ++ (if b.dwellingsPerFloor > 1 then [Element.floorBranch] else [])
  ++ [Element.dwellingBranch, Element.shutoffDevices, Element.meters]

/-- Source: DLR 12/2019/M [corpo] art. 4 n.º 3 (vigor 1900-01-01). Every element belongs to the owner of the
installation except the meters, which are part of it nonetheless. -/
def ownedByInstallationOwner (e : Element) : Bool := e != Element.meters

theorem reducer_iff (b : BuildingSupply) :
    Element.reducer3rdClass ∈ mainElements b ↔ b.supplyMilliBar > 1500 := by
  unfold mainElements
  by_cases h : b.supplyMilliBar > 1500 <;> cases b.limiterApplicable <;>
    by_cases h2 : b.dwellingsPerFloor > 1 <;> simp [h, h2]

theorem meters_always_in_not_owned (b : BuildingSupply) :
    Element.meters ∈ mainElements b ∧ ownedByInstallationOwner Element.meters = false := by
  unfold mainElements; simp [ownedByInstallationOwner]

/-! ## Art. 12 — technical complaints to the DRET -/

structure TechComplaint where
  identifiesParties : Bool      -- reclamante, reclamado and installation
  describesGrounds : Bool

/-- Source: DLR 12/2019/M [corpo] art. 12 n.º 1 (vigor 1900-01-01). A complaint must contain the identifications and
the grounds. -/
def TechComplaint.complete (c : TechComplaint) : Bool := c.identifiesParties && c.describesGrounds

/-- Source: DLR 12/2019/M [corpo] art. 12 n.º 2 (vigor 1900-01-01) and n.º 3: decision within 10 days of receipt,
plus the days the period is suspended (pending answers or other DRET diligences). -/
def dretDecisionDue (received suspendedDays : Nat) : Nat := received + 10 + suspendedDays

/-! ## Art. 15 — defects -/

inductive Defect | G | NG1 | NG2
  deriving DecidableEq, Repr

/-- Source: DLR 12/2019/M [corpo] art. 15 n.º 2 (vigor 1900-01-01) and n.º 3: classification. Grave danger is G;
otherwise a defect that must be repaired is NG-1, one whose correction is only advisable at the next intervention
is NG-2. -/
def classify (graveDanger mustRepair : Bool) : Defect :=
  if graveDanger then .G else if mustRepair then .NG1 else .NG2

/-- Source: DLR 12/2019/M [corpo] art. 15 n.º 2 (vigor 1900-01-01) and n.º 3: only G prevents or interrupts supply. -/
def supplyPermitted : Defect → Bool
  | .G => false
  | _ => true

/-- Source: DLR 12/2019/M [corpo] art. 15 n.º 3 a) (vigor 1900-01-01). Maximum repair period, in days: 60 for NG-1;
none for NG-2 (only at the next intervention) and G (supply refused until corrected). -/
def repairPeriodDays : Defect → Option Nat
  | .NG1 => some 60
  | _ => none

/-- Source: DLR 12/2019/M [corpo] art. 15 n.º 4 (vigor 1900-01-01). Deadline for the DRET defect list: 60 days after
the decree's entry into force. -/
def defectListDeadline : Date := entryIntoForce.addDays 60

theorem defectListDeadline_date : defectListDeadline = ⟨2020, 4, 10⟩ := by decide +kernel

/-! ## Art. 16 — inspection declaration -/

/-- Source: DLR 12/2019/M [corpo] art. 16 n.º 1 (vigor 1900-01-01). The EIG sends the declaration to the owner within
3 days of the end of the inspection. -/
def declarationSendDue (inspectionDay : Nat) : Nat := inspectionDay + 3

/-- Source: DLR 12/2019/M [corpo] art. 16 n.º 3 (vigor 1900-01-01). With an NG-1 defect the declaration is valid only
60 days from the inspection (last valid day index); otherwise this article sets no limit. -/
def declarationValidUntil (inspectionDay : Nat) (hasNG1 : Bool) : Option Nat :=
  if hasNG1 then some (inspectionDay + 60) else none

/-- Source: DLR 12/2019/M [corpo] art. 16 n.º 4 (vigor 1900-01-01) and n.º 6. Gas may be supplied when there is no
G defect, unused connection points are capped, and at least one appliance is installed and ready. -/
def mayStartSupply (hasG unusedPoints capped : Bool) (readyAppliances : Nat) : Bool :=
  !hasG && (!unusedPoints || capped) && readyAppliances ≥ 1

theorem ng1_validity_matches_repair (d : Nat) :
    declarationValidUntil d true = (repairPeriodDays .NG1).map (d + ·) := rfl

theorem no_service_without_appliance (hasG u c : Bool) : mayStartSupply hasG u c 0 = false := by
  simp [mayStartSupply]

/-! ## Art. 18 — complaints about inspections -/

/-- Source: DLR 12/2019/M [corpo] art. 18 n.º 1 (vigor 1900-01-01). Written complaint to the EIG within 10 working days
of receiving the declaration. -/
def inspectionComplaintTimely (workingDaysSinceReceipt : Nat) (inWriting : Bool) : Bool :=
  inWriting && workingDaysSinceReceipt ≤ 10

/-- Source: DLR 12/2019/M [corpo] art. 18 n.º 2 (vigor 1900-01-01). EIG opinion and referral to the DRET within 10
days of the complaint. -/
def eigOpinionDue (complaintDay : Nat) : Nat := complaintDay + 10

inductive Party | complainant | eig
  deriving DecidableEq, Repr

/-- Source: DLR 12/2019/M [corpo] art. 18 n.º 4 (vigor 1900-01-01) and n.º 5. The cost of the DRET technical check
falls on the party the decision goes against. -/
def technicalCheckPayer (decisionFavours : Party) : Party :=
  match decisionFavours with
  | .complainant => .eig
  | .eig => .complainant

theorem loser_pays (p : Party) : technicalCheckPayer p ≠ p := by cases p <;> decide

/-! ## Art. 20 — maintenance -/

inductive Payer | owner | usufructuary | condominium | tenant
  deriving DecidableEq, Repr

/-- Source: DLR 12/2019/M [corpo] art. 20 n.º 3 (vigor 1900-01-01). Who requests and pays maintenance. -/
def maintenancePayer (commonParts hasUsufructuary leaseTransfersDuty : Bool) : Payer :=
  if commonParts then .condominium
  else if leaseTransfersDuty then .tenant
  else if hasUsufructuary then .usufructuary
  else .owner

/-- Source: DLR 12/2019/M [corpo] art. 20 n.º 2 (vigor 1900-01-01). Maintenance is lawful only if done by an EI. -/
def maintenanceLawful (byEI : Bool) : Bool := byEI

/-- Source: DLR 12/2019/M [corpo] art. 20 n.º 4 (vigor 1900-01-01). Extraordinary inspection required by a
maintenance intervention: within 30 days of it. -/
def extraordinaryInspectionDue (interventionDay : Nat) : Nat := interventionDay + 30

/-! ## Art. 21 — periodic inspection -/

structure PeriodicCase where
  /-- use-types III to XII, or other buildings receiving the public -/
  publicUseType : Bool
  ageYears : Nat
  remodelled : Bool

/-- Source: DLR 12/2019/M [corpo] art. 21 n.º 1 (vigor 1900-01-01). Periodicity in years (none: no periodic
inspection under this article). When both alíneas apply the shorter period is taken. -/
def periodYears (c : PeriodicCase) : Option Nat :=
  if c.publicUseType then some 3
  else if c.ageYears > 10 && !c.remodelled then some 5
  else none

/-- The due date of the next periodic inspection, `years` after the baseline (same day and month). -/
def dueDate (baseline : Date) (years : Nat) : Date := ⟨baseline.y + years, baseline.m, baseline.d⟩

/-- Source: DLR 12/2019/M [corpo] art. 21 n.º 2 (vigor 1900-01-01). The inspection is done "durante os 60 dias
anterior" to the due date. -/
def inWindow (due t : Date) : Bool := due.toDays ≤ t.toDays + 60 && t.toDays ≤ due.toDays

/-- Source: DLR 12/2019/M [corpo] art. 21 n.º 4 (vigor 1900-01-01) and n.º 5. After notice to the owner, the
distributor cuts the supply once 10 days have run without the inspection being promoted. -/
def periodicCutAllowed (noticeDay today : Nat) (inspectionPromoted : Bool) : Bool :=
  !inspectionPromoted && noticeDay + 10 ≤ today

/-- Source: DLR 12/2019/M [corpo] art. 21 n.º 6 (vigor 1900-01-01). No distributor or installer may charge the
inspector any fee for periodic inspections. -/
def inspectionFeeOnInspectorLawful : Bool := false

theorem young_residential_not_periodic (a : Nat) (r : Bool) (h : a ≤ 10) :
    periodYears ⟨false, a, r⟩ = none := by
  simp [periodYears]; omega

/-- Both alíneas apply to an old, unremodelled public installation; the result is the 3-year period. -/
theorem overlap_takes_three (a : Nat) (_h : a > 10) : periodYears ⟨true, a, false⟩ = some 3 := by
  simp [periodYears]

/-! ## Art. 22 — outcome of the periodic inspection -/

/-- Source: DLR 12/2019/M [corpo] art. 22 n.º 2 (vigor 1900-01-01) and n.º 4. Hours within which the EIG makes the
declaration available to the distributor after a G defect (or a further safety defect found with NG-1). -/
def gDeclarationHours : Nat := 24

/-- Source: DLR 12/2019/M [corpo] art. 22 n.º 3 (vigor 1900-01-01), n.º 5 and n.º 6. For an NG-1 defect, the
distributor may notify only after the 60-day correction period without a new declaration, and cut 10 days after
the notice. -/
def ng1CutAllowed (inspectionDay noticeDay today : Nat) (newDeclaration : Bool) : Bool :=
  !newDeclaration && inspectionDay + 60 ≤ noticeDay && noticeDay + 10 ≤ today

/-- Source: DLR 12/2019/M [corpo] art. 22 n.º 8 (vigor 1900-01-01). After a cut, supply resumes only on a new
approved inspection declaration after correction. -/
def mayResume (corrected newApprovedDeclaration : Bool) : Bool := corrected && newApprovedDeclaration

theorem ng1_earliest_cut (i n t : Nat) (h : ng1CutAllowed i n t false = true) : i + 70 ≤ t := by
  simp [ng1CutAllowed] at h; omega

/-! ## Art. 25 — register -/

inductive RegisterItem | project | complianceDeclaration | definingElements | inspectionDeclaration
  deriving DecidableEq, Repr

/-- Source: DLR 12/2019/M [corpo] art. 25 n.º 1 (vigor 1900-01-01). Contents of the register. -/
def registerContents : List RegisterItem :=
  [.project, .complianceDeclaration, .definingElements, .inspectionDeclaration]

/-- Source: DLR 12/2019/M [corpo] art. 25 n.º 2 (vigor 1900-01-01). Designers, EI, EIG and distributors register each
act within 10 days of performing it. -/
def registrationDue (actDay : Nat) : Nat := actDay + 10

/-! ## Art. 28 — coimas -/

inductive Offender | natural | legal
  deriving DecidableEq, Repr

/-- Source: DLR 12/2019/M [corpo] art. 28 n.º 1 (vigor 2023-07-07). Frame (min, max) in cents for intentional
offences. -/
def frame : Offender → Nat × Nat
  | .natural => (25000, 350000)
  | .legal => (45000, 4000000)

/-- Source: DLR 12/2019/M [corpo] art. 28 n.º 2 (vigor 2023-07-07). Negligence: both limits halved. -/
def negligentFrame (o : Offender) : Nat × Nat := ((frame o).1 / 2, (frame o).2 / 2)

/-- Source: DLR 12/2019/M [corpo] art. 28 n.º 2 (vigor 2023-07-07). Attempt: the consummated frame especially
attenuated, i.e. (RGCO art. 18 n.º 3) both limits halved. -/
def attemptAllows (o : Offender) (c : Nat) : Prop := Law.Coimas.attenAllows (frame o).1 (frame o).2 c

inductive Actor | anyone | ei | eig | distributor | owner
  deriving DecidableEq, Repr

/-- Source: DLR 12/2019/M [corpo] art. 28 n.º 1 (vigor 2023-07-07). Whether breaching art. `a` n.º `n` (n = 0: the
whole article) by `who` is a contra-ordenação. -/
def sanctioned (who : Actor) (a n : Nat) : Bool :=
  -- a) anyone
  (a == 3) || (a == 5 && [1, 2, 3, 5].contains n) || (a == 8) || (a == 9 && [2, 3, 6].contains n)
  -- b) EI
  || (who == .ei && (a == 11 || (a == 20 && n == 2)))
  -- c) EIG
  || (who == .eig && (a == 14 || a == 16 || (a == 18 && n == 2) || (a == 22 && [2, 3, 4].contains n)))
  -- d) distributors
  || (who == .distributor && ((a == 21 && [3, 4, 5].contains n) || (a == 22 && [5, 6, 7, 8].contains n)))
  -- e) anyone
  || (a == 25 && [2, 5].contains n)
  -- f) distributors or EI
  || ((who == .distributor || who == .ei) && ((a == 21 && n == 6) || (a == 23 && n == 5)))

theorem owner_periodic_duty_unsanctioned :
    sanctioned .owner 21 2 = false ∧ sanctioned .owner 20 4 = false := by decide

theorem attempt_frame_eq_negligent_frame (o : Offender) (c : Nat) :
    attemptAllows o c ↔ (negligentFrame o).1 ≤ c ∧ c ≤ (negligentFrame o).2 := by
  cases o <;> simp [attemptAllows, Law.Coimas.attenAllows, negligentFrame, frame] <;> omega

theorem frames_within_rgco :
    Law.Coimas.rgcoMinNat ≤ (frame .natural).1 ∧ (frame .natural).2 ≤ Law.Coimas.rgcoMaxNat ∧
    (frame .legal).2 ≤ Law.Coimas.rgcoMaxLeg ∧
    (negligentFrame .natural).2 ≤ Law.Coimas.rgcoNegMaxNat ∧
    (negligentFrame .legal).2 ≤ Law.Coimas.rgcoNegMaxLeg := by decide

/-! ## Art. 32 — transitional rules -/

inductive DefectListSource | dretList | portaria145Art10PlusCO
  deriving DecidableEq, Repr

/-- Source: DLR 12/2019/M [corpo] art. 32 n.º 3 (vigor 1900-01-01). Until the art. 15 n.º 4 list is published, the
defect list is art. 10 of annex I of Portaria 145/2012 plus CO concentrations above the procedure's limit. -/
def defectListSource (listPublished : Bool) : DefectListSource :=
  if listPublished then .dretList else .portaria145Art10PlusCO

/-- Source: DLR 12/2019/M [corpo] art. 32 n.º 1 (vigor 1900-01-01), n.º 2 and n.º 4. The old models, the Portaria
145/2012 procedures and access to documents through the owner / EI apply while the new forms, the published
procedures or the platform are not available. -/
def oldRegimeApplies (newAvailable : Bool) : Bool := !newAvailable

/-- Source: DLR 12/2019/M [corpo] art. 32 n.º 5 (vigor 1900-01-01). Until a new fee framework, inspectors may not
charge less than 50 % of the Portaria 147/2012 maximum (`maxFee`, a parameter). -/
def inspectionFeeLawful (newFrameworkPublished : Bool) (maxFee fee : Nat) : Bool :=
  newFrameworkPublished || maxFee ≤ 2 * fee

end Law.Acts.DLR_12_2019_M.P007
