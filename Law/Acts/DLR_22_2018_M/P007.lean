import Law.Common

/-!
# DLR 22/2018/M (corpo), batch 007: licensing of the extraction of inert materials (Madeira)

## Articles formalized
* art. 5 (regime): one licence per holder, ten years, not extendable; window for the new call (n.º 6).
* art. 6 (licenciamento): the seven cumulative requirements (n.º 1), licences per vessel by capacity (n.º 2),
  quota and licence count unchanged in the cases of art. 7 n.ºs 5 to 7 (n.º 3).
* art. 7 (equipamentos): vessel characteristics (n.º 2), monitoring (n.ºs 3, 4), which equipment may be used
  (n.ºs 1, 5, 6, 7, 8), including the two-month wait for common use (n.º 7).
* art. 8 (caução): the formula C = QG x T / L, the 30-day deadline, release at the end of the term.
* art. 9 (seguro): duty, dispensation, and the deadline for the proof.
* art. 15 (AIA): duty once the instruments are in force and zones identified; six-month period.
* art. 16 (transmissão): joint request, 15-day decision, acquirer meets art. 6, 15-day notice of control change,
  10-day information of the others.
* art. 19 (caducidade): return of the title in 15 days.
* art. 20 (extinção): the nine grounds, prior hearing, cessation and return of the title in 15 days.
* art. 24 (coimas): the twelve coima frames.

## Modelling choices and readings
* Money is `Cents`. Day periods are counts of elapsed days given as input (the act does not say whether they are
  calendar or working days). Month and year periods use `addMonths` on `Date`, clamping the day to the month's end.
* Art. 5 n.º 3: the licence runs from the issue date; it lapses on the tenth anniversary (`licenceExpiry`, 120
  months). The n.º 6 window ("seis meses anteriores à caducidade") is from 114 months after issue up to the expiry.
* Art. 6 n.º 2: capacity in whole m3. "a partir de 2100" and "até 2100" both include 2100; "até 1100" and "a partir
  de 1100" both include 1100. Reading A gives the boundary to the higher class, reading B to the lower class.
* Art. 6 n.º 1 a): "adequada à dragagem" is read with the characteristics of art. 7 n.º 2 (which refers back to it).
* Art. 8 n.º 2: the formula has no rounding rule; `cautionCents` truncates to the cent and `caution_exact_bounds`
  states the exact relation. L = 0 cannot occur (the caução is due on a granted licence).
* Art. 15 n.º 3: the six months have no stated trigger; the trigger date is an input (`aiaTrigger`).
* Art. 20: "podem ser extintas" is discretionary: `extinctionGround` only says whether a ground exists; the
  decision also needs the prior hearing (n.º 2). Judgment terms ("devidamente justificados") are `Bool` inputs.
* Art. 24: frames are inclusive; `dolo` doubles the negligence frame in every case (`dolo_doubles_negligence`).

## Findings
* Art. 6 n.º 2 (depends on the reading): if "a partir de" and "até" are both inclusive (their
  ordinary sense), at exactly 2100 m3 the vessel falls in a) ("a partir de 2100 m3", up to four
  licences) and in b) ("até 2100 m3", up to two); at exactly 1100 m3 in b) (up to two) and in c)
  ("até 1100 m3", one). The text does not say which class prevails, and the two ways of choosing one
  differ exactly at those two values (`vessel_licence_readings_differ`). If one of the two limits is
  exclusive, or if "até quatro" and "até duas" are read as maxima that the authority can respect at
  the same time by granting no more than the lower class allows, the defect disappears.

## Notes (not findings)
* Art. 5 n.º 3 limits *attribution* to one licence per holder; art. 16 n.º 2 makes a transfer depend only on art. 6
  requirements, so the text does not say whether a holder may acquire a second licence by transfer.
* Art. 8 does not say the caução must precede the first extraction (unlike the insurance in art. 9 n.º 3).
* Art. 24 frames sit inside the general maxima of DL 433/1982 art. 17 (`coimas_within_rgco`), which apply only "se o
  contrário não resultar de lei"; so no conflict.

## Left out
Procedural and declaratory parts only: 5 n.os 1, 2, 4 and 5 (request, form, content of the licence,
notice), 6 n.º 4 (common use of the depot), 8 n.os 1, 3 to 6 and 8 (purpose, means and costs of the
caução), 15 n.os 2 and 4, 16 n.º 5.
-/

namespace Law.Acts.DLR_22_2018_M.P007

open Law

/-- Euros as cents. -/
def euro (n : Int) : Cents := n * 100

/-- Add `k` months, clamping the day to the last day of the target month. -/
def addMonths (t : Date) (k : Nat) : Date :=
  let n := t.m - 1 + k
  let y := t.y + n / 12
  let m := n % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-! ## Art. 5 -/

/-- Source: DLR 22/2018/M [corpo] art. 5 n.º 3 (vigor 1900-01-01). A licence may be attributed only to an applicant
who holds none; the term is ten years and cannot be extended. -/
def mayAttribute (applicantAlreadyHolds : Bool) : Bool := !applicantAlreadyHolds

/-- Source: DLR 22/2018/M [corpo] art. 5 n.º 3 (vigor 1900-01-01). The licence lapses ten years (120 months) after
issue; there is no extension. -/
def licenceExpiry (issue : Date) : Date := addMonths issue 120

/-- Source: DLR 22/2018/M [corpo] art. 5 n.º 3 (vigor 1900-01-01). The licence is in force from issue up to (not
including) the expiry date; requesting an extension has no effect. -/
def licenceInForce (issue today : Date) (_extensionRequested : Bool) : Bool :=
  decide (issue ≤ today) && decide (today < licenceExpiry issue)

/-- Source: DLR 22/2018/M [corpo] art. 5 n.º 6 (vigor 1900-01-01). The department opens a call in the six months
before the licences lapse, or when all licences have been extinguished before the ten years. -/
def callMustOpen (issue today : Date) (allLicencesExtinct : Bool) : Bool :=
  allLicencesExtinct ||
    (decide (addMonths issue 114 ≤ today) && decide (today < licenceExpiry issue))

theorem extension_irrelevant (i t : Date) :
    licenceInForce i t true = licenceInForce i t false := rfl

/-! ## Art. 6 -/

/-- Source: DLR 22/2018/M [corpo] art. 6 n.º 1 (vigor 2021-01-01). The seven cumulative requirements a) to g). -/
structure Application where
  vesselOwnedOrChartered : Bool   -- a) own, or charter valid for the whole licence period
  vesselAdequate : Bool           -- a) adequate to dredging and to the Porto Novo (or authorised) terminal
  positionMonitoring : Bool       -- b)
  landDepot : Bool                -- c) own, or contract valid for the whole period
  taxAndSocialSecurityClear : Bool -- d)
  capacityCertificate : Bool      -- e)
  stabilityBookAndCerts : Bool    -- f)
  cautionCommitment : Bool        -- g)

/-- Source: DLR 22/2018/M [corpo] art. 6 n.º 1 (vigor 2021-01-01). The request is granted only if all of a) to g)
hold. -/
def grantable (a : Application) : Bool :=
  a.vesselOwnedOrChartered && a.vesselAdequate && a.positionMonitoring && a.landDepot &&
    a.taxAndSocialSecurityClear && a.capacityCertificate && a.stabilityBookAndCerts && a.cautionCommitment

/-- Source: DLR 22/2018/M [corpo] art. 6 n.º 2 (vigor 2021-01-01). Maximum licences per vessel by maximum capacity
(m3), reading A: a boundary value goes to the higher class (2100 -> a), 1100 -> b)). -/
def maxLicencesA (cap : Nat) : Nat :=
  if 2100 ≤ cap then 4 else if 1100 ≤ cap then 2 else 1

/-- Source: DLR 22/2018/M [corpo] art. 6 n.º 2 (vigor 2021-01-01). Same table, reading B: a boundary value goes to
the lower class (2100 -> b), 1100 -> c)). -/
def maxLicencesB (cap : Nat) : Nat :=
  if 2100 < cap then 4 else if 1100 < cap then 2 else 1

/-- Finding (depends on the reading): if both limits of art. 6 n.º 2 are inclusive, 1100 and 2100 m3
fall in two classes, and giving them to the higher or to the lower class differs exactly there. If
one limit is exclusive, or the numbers of licences are maxima that can be respected together, there
is no such defect. -/
theorem vessel_licence_readings_differ (cap : Nat) :
    maxLicencesA cap ≠ maxLicencesB cap ↔ (cap = 1100 ∨ cap = 2100) := by
  unfold maxLicencesA maxLicencesB
  constructor
  · intro h
    by_cases h1 : 2100 ≤ cap <;> by_cases h2 : 2100 < cap <;> by_cases h3 : 1100 ≤ cap <;>
      by_cases h4 : 1100 < cap <;> simp_all <;> omega
  · rintro (rfl | rfl) <;> decide

theorem maxLicencesA_mono (a b : Nat) (h : a ≤ b) : maxLicencesA a ≤ maxLicencesA b := by
  unfold maxLicencesA; split <;> split <;> (try split) <;> (try split) <;> omega

/-- Source: DLR 22/2018/M [corpo] art. 6 n.º 3 (vigor 2021-01-01). Use of another holder's equipment, substitution or
common use (art. 7 n.ºs 5 to 7) leaves the individual annual quota and the number of licences unchanged. -/
def afterEquipmentArrangement (quota licences : Nat) (_arrangement : Bool) : Nat × Nat := (quota, licences)

/-! ## Art. 7 -/

/-- Source: DLR 22/2018/M [corpo] art. 7 n.º 2 (vigor 2021-01-01). The vessel must be self-propelled, have suction
dredging, and be able to operate deeper than 15 m. -/
def vesselCharacteristicsOk (selfPropelled suctionDredge : Bool) (maxOperatingDepthM : Nat) : Bool :=
  selfPropelled && suctionDredge && decide (15 < maxOperatingDepthM)

/-- Source: DLR 22/2018/M [corpo] art. 7 n.ºs 3 e 4 (vigor 2021-01-01). Real-time position monitoring installed,
working, calibrated, on an approved platform, with free access for the licensing entity. -/
def monitoringOk (installed working calibrated platformApproved freeAccess : Bool) : Bool :=
  installed && working && calibrated && platformApproved && freeAccess

/-- Source: DLR 22/2018/M [corpo] art. 7 n.º 7 (vigor 2021-01-01). Common use of equipment may be authorised only
after two months from the start of extraction, under a commercial agreement validated by the licensing entity. -/
def commonUseAuthorisable (activityStart today : Date) (agreementValidated : Bool) : Bool :=
  agreementValidated && decide (addMonths activityStart 2 ≤ today)

/-- How a holder comes to use a piece of equipment. -/
inductive EquipmentBasis
  | inLicence          -- n.º 1: expressly defined in the licence
  | otherHolders       -- n.º 5: another holder's equipment, authorised on grounds
  | substitution       -- n.º 6: substitution authorised on grounds
  | commonUse          -- n.º 7
  | changed            -- n.º 8: any other alteration
  deriving DecidableEq, Repr

/-- Source: DLR 22/2018/M [corpo] art. 7 n.ºs 1, 5, 6, 7 e 8 (vigor 2021-01-01). Whether the equipment may be used:
always if in the licence; otherwise only with the authorisation of the case (n.ºs 5, 6 need duly justified grounds;
n.º 7 the two-month wait and a validated agreement; n.º 8 express authorisation). -/
def equipmentUseAllowed (b : EquipmentBasis) (authorised dulyJustified : Bool)
    (activityStart today : Date) (agreementValidated : Bool) : Bool :=
  match b with
  | .inLicence => true
  | .otherHolders | .substitution => authorised && dulyJustified
  | .commonUse => authorised && commonUseAuthorisable activityStart today agreementValidated
  | .changed => authorised

theorem no_common_use_in_first_two_months (s t : Date) (auth v j : Bool) (h : t < addMonths s 2) :
    equipmentUseAllowed .commonUse auth j s t v = false := by
  simp only [equipmentUseAllowed, commonUseAuthorisable]
  have : ¬ (addMonths s 2 ≤ t) := by
    intro h'; exact Nat.lt_irrefl t.key (Nat.lt_of_lt_of_le h h')
  simp [this]

/-! ## Art. 8 -/

/-- Source: DLR 22/2018/M [corpo] art. 8 n.º 2 (vigor 1900-01-01). Caução C = QG x T / L in cents, truncated:
QG prior-year global quota (m3), T unit tax of that year (cents/m3), L licences attributed. -/
def cautionCents (qg tCentsPerM3 l : Nat) : Nat := qg * tCentsPerM3 / l

theorem caution_exact_bounds (qg t l : Nat) (hl : 0 < l) :
    cautionCents qg t l * l ≤ qg * t ∧ qg * t < (cautionCents qg t l + 1) * l := by
  unfold cautionCents
  constructor
  · exact Nat.div_mul_le_self _ _
  · have := Nat.lt_div_mul_add (a := qg * t) hl
    rw [Nat.add_mul, Nat.one_mul]; exact this

/-- All licences together never guarantee more than one prior year of the tax at the global quota. -/
theorem total_caution_le_one_year_tax (qg t l : Nat) :
    l * cautionCents qg t l ≤ qg * t := by
  unfold cautionCents; rw [Nat.mul_comm]; exact Nat.div_mul_le_self _ _

/-- More licences, smaller individual caução. -/
theorem caution_antitone_in_licences (qg t l l' : Nat) (hl : 0 < l) (h : l ≤ l') :
    cautionCents qg t l' ≤ cautionCents qg t l := by
  unfold cautionCents; exact Nat.div_le_div_left h hl

/-- Source: DLR 22/2018/M [corpo] art. 8 n.º 2 (vigor 1900-01-01). The caução is provided within 30 days from the
issue of the licence. -/
def cautionOnTime (daysAfterIssue : Nat) : Bool := decide (daysAfterIssue ≤ 30)

/-- Source: DLR 22/2018/M [corpo] art. 8 n.º 7 (vigor 1900-01-01). The caução is released at the end of the
licence term, once the holder's obligations are fulfilled. -/
def cautionReleased (issue today : Date) (obligationsFulfilled : Bool) : Bool :=
  obligationsFulfilled && decide (licenceExpiry issue ≤ today)

/-! ## Art. 9 -/

/-- Source: DLR 22/2018/M [corpo] art. 9 n.ºs 1 e 2 (vigor 1900-01-01). Own civil-liability insurance is required
unless the entity dispenses it because the holder proves another mandatory insurance covering the same damage. -/
def ownInsuranceRequired (otherMandatoryCovers dispensed : Bool) : Bool :=
  !(otherMandatoryCovers && dispensed)

/-- Source: DLR 22/2018/M [corpo] art. 9 n.º 3 (vigor 1900-01-01). Proof of insurance is filed within 30 days of
issue and in any case before the first extraction (`firstExtractionDay` = day of the first extraction, if any). -/
def insuranceProofOnTime (proofDay : Nat) (firstExtractionDay : Option Nat) : Bool :=
  decide (proofDay ≤ 30) &&
    (match firstExtractionDay with
     | none => true
     | some e => decide (proofDay < e))

theorem extraction_before_proof_is_late (p e : Nat) (h : e ≤ p) :
    insuranceProofOnTime p (some e) = false := by
  simp [insuranceProofOnTime]; omega

/-! ## Art. 15 -/

/-- Source: DLR 22/2018/M [corpo] art. 15 n.º 1 (vigor 1900-01-01). The AIA duty arises once the planning instruments
of art. 3 n.º 1 are in force and the extraction zones identified. -/
def aiaDue (instrumentsInForce zonesIdentified : Bool) : Bool := instrumentsInForce && zonesIdentified

/-- Source: DLR 22/2018/M [corpo] art. 15 n.º 3 (vigor 1900-01-01). The holders must secure the environmental impact
declaration within six months (from the trigger date, an input). -/
def aiaOnTime (aiaTrigger diaDate : Date) : Bool := decide (diaDate ≤ addMonths aiaTrigger 6)

/-! ## Art. 16 -/

/-- Source: DLR 22/2018/M [corpo] art. 16 n.ºs 1 e 2 (vigor 1900-01-01). A transfer may be authorised on a joint
request of transferor and acquirer, the acquirer meeting all art. 6 requirements. -/
def transferAuthorisable (jointRequest : Bool) (acquirer : Application) : Bool :=
  jointRequest && grantable acquirer

/-- Source: DLR 22/2018/M [corpo] art. 16 n.º 2 (vigor 1900-01-01). The decision is due within 15 days from the
complete request. -/
def transferDecisionOnTime (daysAfterRequest : Nat) : Bool := decide (daysAfterRequest ≤ 15)

/-- Source: DLR 22/2018/M [corpo] art. 16 n.º 3 (vigor 1900-01-01). Transfer of controlling shareholdings is notified
within 15 days of the transfer. -/
def controlChangeNoticeOnTime (daysAfterTransfer : Nat) : Bool := decide (daysAfterTransfer ≤ 15)

/-- Source: DLR 22/2018/M [corpo] art. 16 n.º 4 (vigor 1900-01-01). The acquirer takes over the remaining term:
the expiry date is that of the original title. -/
def expiryAfterTransfer (originalIssue _transferDate : Date) : Date := licenceExpiry originalIssue

/-- Source: DLR 22/2018/M [corpo] art. 16 n.º 6 (vigor 1900-01-01). The entity informs the other authorities and
holders within 10 days of the decision. -/
def transferInfoOnTime (daysAfterDecision : Nat) : Bool := decide (daysAfterDecision ≤ 10)

/-! ## Arts. 19 and 20 -/

/-- Source: DLR 22/2018/M [corpo] art. 19 (vigor 1900-01-01). On lapse the title is returned within 15 days. -/
def titleReturnOnTimeLapse (daysAfterLapse : Nat) : Bool := decide (daysAfterLapse ≤ 15)

/-- Source: DLR 22/2018/M [corpo] art. 20 n.º 1 (vigor 1900-01-01). Facts relevant to the extinction grounds. -/
structure ExtinctionFacts where
  requirementsBreached : Bool      -- a)
  daysIssueToStart : Option Nat    -- b) none = not yet started
  daysSinceIssue : Nat
  monthsConsecutiveUnused : Nat    -- c)
  nonUseJustified : Bool
  monthsFeesUnpaid : Nat           -- d)
  unauthorisedZones : Bool         -- e)
  art15Breached : Bool             -- f)
  legalPersonExtinct : Bool        -- g)
  insolvent : Bool                 -- h)
  naturalPersonDied : Bool         -- i)

/-- Source: DLR 22/2018/M [corpo] art. 20 n.º 1 (vigor 1900-01-01). Whether some ground a) to i) exists. b): two
months read as 60 days counted from the issue of the title. -/
def extinctionGround (f : ExtinctionFacts) : Bool :=
  f.requirementsBreached ||
  (match f.daysIssueToStart with
   | none => decide (60 < f.daysSinceIssue)
   | some d => decide (60 < d)) ||
  (decide (12 ≤ f.monthsConsecutiveUnused) && !f.nonUseJustified) ||
  decide (6 ≤ f.monthsFeesUnpaid) ||
  f.unauthorisedZones || f.art15Breached || f.legalPersonExtinct || f.insolvent || f.naturalPersonDied

/-- Source: DLR 22/2018/M [corpo] art. 20 n.º 2 (vigor 1900-01-01). Extinction may be notified only if a ground
exists, after the hearing of the interested parties, and is discretionary. -/
def mayExtinguish (f : ExtinctionFacts) (hearingHeld entityDecides : Bool) : Bool :=
  extinctionGround f && hearingHeld && entityDecides

/-- Source: DLR 22/2018/M [corpo] art. 20 n.º 3 (vigor 1900-01-01). Extinction ends extraction at once; the title is
returned within 15 days. -/
def titleReturnOnTimeExtinction (daysAfterExtinction : Nat) : Bool := decide (daysAfterExtinction ≤ 15)

theorem no_extinction_without_hearing (f : ExtinctionFacts) (d : Bool) :
    mayExtinguish f false d = false := by simp [mayExtinguish]

/-! ## Art. 24 -/

/-- A coima frame, both bounds inclusive, in cents. -/
structure Frame where
  lo : Cents
  hi : Cents
  deriving DecidableEq, Repr

inductive Severity | leve | grave | muitoGrave deriving DecidableEq, Repr

/-- Source: DLR 22/2018/M [corpo] art. 24 n.ºs 1 a 3 (vigor 1900-01-01). Coima frame by severity, natural vs legal
person and negligence vs dolo. -/
def coimaFrame : Severity → (legalPerson : Bool) → (dolo : Bool) → Frame
  | .leve, false, false => ⟨euro 250, euro 500⟩
  | .leve, false, true => ⟨euro 500, euro 1000⟩
  | .leve, true, false => ⟨euro 1250, euro 3750⟩
  | .leve, true, true => ⟨euro 2500, euro 7500⟩
  | .grave, false, false => ⟨euro 500, euro 1000⟩
  | .grave, false, true => ⟨euro 1000, euro 2000⟩
  | .grave, true, false => ⟨euro 2500, euro 7500⟩
  | .grave, true, true => ⟨euro 5000, euro 15000⟩
  | .muitoGrave, false, false => ⟨euro 1000, euro 1850⟩
  | .muitoGrave, false, true => ⟨euro 2000, euro 3700⟩
  | .muitoGrave, true, false => ⟨euro 4000, euro 22000⟩
  | .muitoGrave, true, true => ⟨euro 8000, euro 44000⟩

theorem dolo_doubles_negligence (s : Severity) (lp : Bool) :
    (coimaFrame s lp true).lo = 2 * (coimaFrame s lp false).lo ∧
    (coimaFrame s lp true).hi = 2 * (coimaFrame s lp false).hi := by
  cases s <;> cases lp <;> decide

def Severity.rank : Severity → Nat | .leve => 0 | .grave => 1 | .muitoGrave => 2

theorem frames_monotone_in_severity (s s' : Severity) (lp d : Bool) (h : s.rank ≤ s'.rank) :
    (coimaFrame s lp d).lo ≤ (coimaFrame s' lp d).lo ∧ (coimaFrame s lp d).hi ≤ (coimaFrame s' lp d).hi := by
  cases s <;> cases s' <;> cases lp <;> cases d <;> simp [Severity.rank] at h <;> decide

theorem legal_person_frames_higher (s : Severity) (d : Bool) :
    (coimaFrame s false d).lo < (coimaFrame s true d).lo ∧ (coimaFrame s false d).hi < (coimaFrame s true d).hi := by
  cases s <;> cases d <;> decide

/-- Source: DL 433/1982 [corpo] art. 17 n.ºs 1 a 3 (vigor 2002-01-01). General maxima, unless the law provides
otherwise: natural persons 3740,98 € (negligence 1870,49 €), legal persons 44891,81 € (negligence 22445,91 €). -/
def rgcoMax (legalPerson dolo : Bool) : Cents :=
  match legalPerson, dolo with
  | false, true => 374098
  | false, false => 187049
  | true, true => 4489181
  | true, false => 2244591

theorem coimas_within_rgco (s : Severity) (lp d : Bool) :
    (coimaFrame s lp d).hi ≤ rgcoMax lp d := by
  cases s <;> cases lp <;> cases d <;> decide

end Law.Acts.DLR_22_2018_M.P007
