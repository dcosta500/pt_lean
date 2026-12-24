import Law.Common
import Law.Prazos.Auxiliares

/-!
# Varios batch 1906: DL 7/2017 (ADSE, I. P.), DL 84/2018 (national emission ceilings), DL 15/2019 (land with no
  known owner), DL 109-D/2021 (permanent representations, digitisation), DL 60/2023 (ESTAMO)

## Articles formalized
* DL 7/2017 art. 10 (conselho diretivo: 3 members, one vogal indicated by the art. 14 n.º 2 c)-e) members, 3-year
  mandate renewable twice), art. 14 (17-member conselho geral e de supervisão, 30-day opinion period with tacit
  compliance, 3-year mandate renewable once), art. 18 (supplementary price ceilings: medicines at the lower of
  PVP/PVH + 40 %, device margin brackets, surgical average over three years valid only above 30 procedures),
  art. 20 (public consultation of at least 20 working days), art. 23 (transitional survival of old rules; 10 working
  days to launch the election; 180 days to complete), art. 24 (180-day deadline for the benefits regulation proposal).
* DL 84/2018 art. 3 b), d), k), p) (LTO altitude, reference year 2005, small farm threshold of 25 000 euro, 200-mile
  control zone), art. 4 n.º 4 c) (ICNF reporting by 31 May 2022 and every four years), art. 7 (flexibility
  mechanisms: adjustment, three-year average, five-year compensation, three-year supply interruption, 9-month
  Commission assessment), art. 10 (PNCPA update every four years; 18-month revision), art. 11 (inventory and
  projection periodicities), art. 14 (dates of transmission to the Commission / EEA).
* DL 15/2019 art. 4 (15-year bar on transfer), art. 6 (180-day publication), art. 7 (180-day hearing, 20-day
  decision), art. 8 (recognition), art. 9 (15-year provisional registration, 30-day BUPi listing, 180-day edital),
  art. 10 (definitive registration after 15 years; 30-day announcement and 30-day hearing), art. 12 (cession of
  management capped at 15 years).
* DL 109-D/2021 art. 5 (5-day cure, 10-day registration, delay notice), art. 14 (digitisation split at 2007-01-01).
* DL 60/2023 art. 6 (ESTAMO preference right, 10 calendar days), art. 10 (management fee = costs + 4 %, plus VAT,
  paid by the end of March).

## Modelling choices and readings
* "N dias" are calendar days counted on `Date.toDays` (day `start + N` is the last day in time); "N dias úteis" use a
  calendar parameter `wd : Date → Bool`. An act within them is done by the last working day (DL
  7/2017 art. 23 n.º 3: the 10th), and not on the weekend that follows. The minimum of 20 working
  days (art. 20) is counted strictly after the start day up to the end day.
  "N meses/anos" use `addMonths` (same day number, clamped to the month end).
* Dates of entry into force are parameters (not in the batch text).
* Money in cents, rates in milli-percent (`Law.Common`); results of `scaled` are in 10⁻⁵ cent.
* DL 7/2017 art. 18 n.º 3 b): the DB shows "5 00(euro)"; read as 500 euro (the next bracket starts at 500 and ends at
  2 500). Brackets are on the acquisition price; the margin is a rate on that price (not marginal). n.º 6 is read as
  taking intraocular lenses out of the b) ceiling altogether (`DeviceKind.intraocularLens`).
* DL 7/2017 art. 18 n.º 4: when only one of PVP / PVH exists, that one is used.
* DL 7/2017 art. 14 n.º 5: in "urgência imperiosa" the text sets no period; modelled as `urgentNoPeriod`.
* DL 109-D/2021 art. 5 n.º 5: the 10 days run from payment confirmation, but only once the documents are delivered;
  read as running from the later of the two dates.
* Judgment facts ("inverno particularmente frio", "esgotada a aplicação de todas as medidas custo-eficazes",
  "custos desproporcionados", "urgência imperiosa") are `Bool` inputs.

## Findings
* DL 15/2019 art. 10 n.º 3 has a wrong reference: the 30 days run «a contar da data da publicitação
  do anúncio referido no artigo anterior», but the «anúncio» is in the previous number, not in the
  previous article. It is the one of art. 10 n.º 2 («mediante anúncio de acesso livre em sítio na
  Internet do IRN»); art. 9 n.º 3 speaks of a «listagem» and an «edital», about 15 years earlier.
  The same words are right in art. 7 n.º 1, which refers to art. 6. The hearing is not closed: the
  30 days run from the announcement of n.º 2 (`art10_intended_hearing_open_example`).
  `art10_hearing_not_open_from_listing` only shows that they cannot run from the listing of art. 9.

## Notes
* DL 7/2017 art. 14: the members of n.º 2 c), d), e) (who also indicate one vogal of the conselho diretivo, art. 10
  n.º 2) are 9 of 17, a majority on their own (`beneficiary_side_majority`). The conselho diretivo may serve 9 years,
  the conselho geral e de supervisão only 6 (`cd_longer_than_cgs`).
* DL 7/2017 art. 18 n.º 3 b): the bracket structure makes the device ceiling non-monotone; a device bought for
  499.99 euro may be sold for more than one bought for 500 euro (`device_cap_cliff_500`). Design of the scale, noted.
* DL 84/2018 art. 4 n.º 4 c) (ICNF by 31 May) feeds art. 14 n.º 2 b) (APA by 1 July) in the same years
  (`icnf_before_apa`); monitoring data years (2019 + 4k) never coincide with site years (2022 + 4k)
  (`data_years_disjoint_site_years`).
* DL 15/2019 art. 4 bar and art. 10 n.º 1 elapse exactly together (`bar_ends_when_art10_opens`).
* DL 7/2017 art. 23 and 24 and DL 84/2018 art. 14 n.º 1 a) / 2 c) first dates are spent deadlines; kept because they
  have a trigger.

## Left out
DL 7/2017 art. 14 n.º 4 competences, n.º 7 attendance; art. 18 n.os 1-2 (ministerial limit kept as an `Option`);
DL 84/2018 art. 3 other definitions, art. 4 other competences, art. 7 n.º 2 (Gothenburg commitments, external),
art. 11 n.os 4 and 6 (annex content); DL 15/2019 publication channels; DL 109-D/2021 art. 5 n.os 1, 7, 8.
DL 84/2018 art. 16 is triaged (expired on 31 December 2019).
-/

namespace Law.Acts.Varios.P1906

open Law
open Law.Prazos (dentroDeDiasUteis porData)

/-! ## Date helpers -/

/-- Add `k` calendar months, keeping the day number and clamping to the end of the target month. -/
def addMonths (t : Date) (k : Nat) : Date :=
  let m0 := t.m - 1 + k
  let y := t.y + m0 / 12
  let m := m0 % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-- Add `k` years (same month and day, 29 February clamped). -/
def addYears (t : Date) (k : Nat) : Date := addMonths t (12 * k)

/-- `d` is within `n` calendar days of `start` (on or after `start`, on or before day `start + n`). -/
def withinDays (start d : Date) (n : Nat) : Bool :=
  start.toDays ≤ d.toDays && d.toDays ≤ start.toDays + n

/-- More than `n` calendar days have run since `start`. -/
def daysElapsed (start d : Date) (n : Nat) : Bool := start.toDays + n < d.toDays

/-- Working days among the `n` days following day number `a` (exclusive of `a`). -/
def wdCountAfter (wd : Date → Bool) (a : Nat) : Nat → Nat
  | 0 => 0
  | n + 1 => wdCountAfter wd a n + (if wd (Date.ofDays (a + n + 1)) then 1 else 0)

/-- Working days strictly after `a` up to and including `b`. -/
def workingDaysBetween (wd : Date → Bool) (a b : Date) : Nat :=
  wdCountAfter wd a.toDays (b.toDays - a.toDays)

/-! ## DL 7/2017 art. 10 and art. 14: ADSE organs -/

/-- Source: DL 7/2017 [decreto] art. 10 n.º 1 (vigor 1900-01-01). Conselho diretivo: a president and two vogais. -/
def cdMembers : Nat := 1 + 2

/-- Source: DL 7/2017 [decreto] art. 10 n.º 4 (vigor 1900-01-01). Mandate of 3 years, renewable twice: at most 3
mandates. Whether the `k`-th mandate (1-based) is allowed. -/
def cdMandateAllowed (k : Nat) : Bool := 1 ≤ k && k ≤ 1 + 2

/-- Source: DL 7/2017 [decreto] art. 10 n.º 4 (vigor 1900-01-01). Maximum years on the conselho diretivo. -/
def cdMaxYears : Nat := 3 * (1 + 2)

/-- Source: DL 7/2017 [decreto] art. 10 n.os 2-3 (vigor 1900-01-01). One vogal is indicated by the art. 14 n.º 2
c)-e) members; designation by RCM only after acceptance of that indication. -/
def cdDesignationPossible (indicationAccepted : Bool) : Bool := indicationAccepted

/-- Groups of the conselho geral e de supervisão (art. 14 n.º 2 a)-g)). -/
inductive CgsGroup | finance | health | beneficiaries | unions | retirees | anmp | anafre
  deriving DecidableEq, Repr

/-- Source: DL 7/2017 [decreto] art. 14 n.º 2 (vigor 1900-01-01). Seats per group. -/
def cgsSeats : CgsGroup → Nat
  | .finance => 3 | .health => 3 | .beneficiaries => 4 | .unions => 3
  | .retirees => 2 | .anmp => 1 | .anafre => 1

def allGroups : List CgsGroup :=
  [.finance, .health, .beneficiaries, .unions, .retirees, .anmp, .anafre]

/-- Source: DL 7/2017 [decreto] art. 14 n.º 8 (vigor 1900-01-01). Groups c), d), e) indicate the conselho diretivo
vogal (art. 10 n.º 2). -/
def indicatesCdVogal : CgsGroup → Bool
  | .beneficiaries | .unions | .retirees => true
  | _ => false

def cgsTotal : Nat := (allGroups.map cgsSeats).foldl (· + ·) 0

theorem cgs_total_17 : cgsTotal = 17 := by decide

/-- The members who indicate the CD vogal (c, d, e) form an absolute majority of the CGS. -/
theorem beneficiary_side_majority :
    2 * ((allGroups.filter indicatesCdVogal).map cgsSeats).foldl (· + ·) 0 > cgsTotal := by decide

/-- Source: DL 7/2017 [decreto] art. 14 n.º 10 (vigor 1900-01-01). CGS mandate of 3 years renewable once. -/
def cgsMaxYears : Nat := 3 * (1 + 1)

theorem cd_longer_than_cgs : cdMaxYears = 9 ∧ cgsMaxYears = 6 := by decide

/-- Status of an opinion requested from the CGS. -/
inductive OpinionStatus | issued | pending | deemedComplied | urgentNoPeriod
  deriving DecidableEq, Repr

/-- Source: DL 7/2017 [decreto] art. 14 n.os 5-6 (vigor 1900-01-01). 30 days from receipt of the documents; after
that with no opinion the formality is deemed fulfilled; urgency suspends the 30-day rule. -/
def opinionStatus (receipt today : Date) (issued urgent : Bool) : OpinionStatus :=
  if issued then .issued
  else if urgent then .urgentNoPeriod
  else if daysElapsed receipt today 30 then .deemedComplied
  else .pending

/-! ## DL 7/2017 art. 18: supplementary price ceilings -/

/-- Source: DL 7/2017 [decreto] art. 18 n.º 3 a) (vigor 2018-05-16). Medicine mark-up of 40 %. -/
def medicineMarkup : Rate := 40000

/-- Source: DL 7/2017 [decreto] art. 18 n.º 3 a), n.º 4 (vigor 2018-05-16). Medicine ceiling (10⁻⁵ cent): lowest
of PVP / PVH, plus 40 %. `none` if neither price exists. -/
def medicineCap (pvp pvh : Option Cents) : Option Int :=
  let base := match pvp, pvh with
    | some a, some b => some (min a b)
    | some a, none => some a
    | none, some b => some b
    | none, none => none
  base.map fun b => scaled b (100000 + medicineMarkup)

/-- Source: DL 7/2017 [decreto] art. 18 n.º 3 b) i)-vi) (vigor 2018-05-16). Maximum margin (milli-percent) by the
acquisition price of the device (cents). -/
def deviceMarginRate (p : Cents) : Rate :=
  if p < 50000 then 25000
  else if p < 250000 then 20000
  else if p < 500000 then 15000
  else if p < 750000 then 10000
  else if p < 1000000 then 7500
  else 5000

/-- Kinds of goods under art. 18 n.º 3 b). -/
inductive DeviceKind | medicalDevice | intraopProsthesis | osteosynthesis | intraocularLens
  deriving DecidableEq, Repr

/-- Source: DL 7/2017 [decreto] art. 18 n.º 3 b), n.os 5-6 (vigor 2018-05-16). Device ceiling (10⁻⁵ cent):
acquisition price plus the bracket margin; intraocular lenses are not covered (n.º 6). -/
def deviceCap (k : DeviceKind) (p : Cents) : Option Int :=
  if k = .intraocularLens then none else some (scaled p (100000 + deviceMarginRate p))

/-- Source: DL 7/2017 [decreto] art. 18 n.º 3 c), n.º 7 (vigor 2018-05-16). A surgical global price is within the
ceiling iff it does not exceed the average of the last three years' invoices for that procedure type; the ceiling
applies only if more than 30 procedures were invoiced (`none` otherwise). -/
def surgicalWithinCap (invoices : List Cents) (price : Cents) : Option Bool :=
  if invoices.length > 30 then some (decide (price * invoices.length ≤ invoices.foldl (· + ·) 0)) else none

/-- Source: DL 7/2017 [decreto] art. 18 n.os 2-3 (vigor 2018-05-16). The supplementary ceiling applies only when no
ministerial limit was fixed. -/
def applicableCap (ministerial supplementary : Option Int) : Option Int :=
  match ministerial with
  | some m => some m
  | none => supplementary

/-- The margin rate never increases with the acquisition price. -/
theorem device_margin_antitone (p q : Cents) (h : p ≤ q) : deviceMarginRate q ≤ deviceMarginRate p := by
  unfold deviceMarginRate; unfold Cents Rate at *
  repeat' split
  all_goals omega

/-- Cliff at 500 euro: a device bought for 499.99 euro has a higher ceiling than one bought for 500 euro. -/
theorem device_cap_cliff_500 :
    deviceCap .medicalDevice 50000 = some 6000000000 ∧ deviceCap .medicalDevice 49999 = some 6249875000 := by
  decide

/-- The ministerial limit always prevails. -/
theorem ministerial_prevails (m : Int) (s : Option Int) : applicableCap (some m) s = some m := rfl

/-! ## DL 7/2017 art. 20, 23, 24 -/

/-- Source: DL 7/2017 [decreto] art. 20 n.os 1-2 (vigor 1900-01-01). The annual public consultation lasts at least
20 working days. -/
def consultationLongEnough (wd : Date → Bool) (start finish : Date) : Bool :=
  20 ≤ workingDaysBetween wd start finish

/-- Source: DL 7/2017 [decreto] art. 23 n.os 1-2 (vigor 1900-01-01). DR 44/2012 arts. 4-10 survive until the CGS and
CD processes are concluded; Portaria 122/2013 until the new structure is approved. -/
def oldRulesInForce (processesConcluded newStructureApproved : Bool) : Bool × Bool :=
  (!processesConcluded, !newStructureApproved)

/-- Source: DL 7/2017 [decreto] art. 23 n.º 3 (vigor 1900-01-01). The election is launched within 10 working days
of the publication of the art. 14 n.º 9 portaria. -/
def electionLaunchedInTime (wd : Date → Bool) (portariaPub launch : Date) : Bool :=
  portariaPub.toDays ≤ launch.toDays &&
    dentroDeDiasUteis (porData wd) portariaPub 10 launch

/-- From Friday, 9 January 2026, the last day is Friday the 23rd, and Saturday is late. -/
example : [23, 24].map (fun d => electionLaunchedInTime (fun t => decide (t.weekday < 5))
    ⟨2026, 1, 9⟩ ⟨2026, 1, d⟩) = [true, false] := by decide +kernel

/-- Source: DL 7/2017 [decreto] art. 23 n.º 4 (vigor 1900-01-01). Processes concluded within 180 days of entry into
force. -/
def processesInTime (entry concluded : Date) : Bool := withinDays entry concluded 180

/-- Source: DL 7/2017 [decreto] art. 24 (vigor 1900-01-01). Benefits regulation proposal submitted within 180 days
of entry into force. -/
def regulationProposalInTime (entry submitted : Date) : Bool := withinDays entry submitted 180

/-! ## DL 84/2018 art. 3: definitions with thresholds -/

/-- Source: DL 84/2018 [decreto] art. 3 b) (vigor 1900-01-01). An operation belongs to the landing and take-off
cycle iff it takes place below 3000 feet. -/
def inLtoCycle (altitudeFt : Nat) : Bool := altitudeFt < 3000

/-- Source: DL 84/2018 [decreto] art. 3 d) (vigor 1900-01-01). Reference year of the reduction commitments. -/
def referenceYear : Nat := 2005

/-- Source: DL 84/2018 [decreto] art. 3 k) (vigor 1900-01-01). Small / very small farm: standard output value at most
25 000 euro per year. -/
def smallFarm (standardOutput : Cents) : Bool := standardOutput ≤ 2500000

/-- Source: DL 84/2018 [decreto] art. 3 p) (vigor 1900-01-01). A pollution control zone extends at most 200 nautical
miles from the baselines. -/
def validControlZone (extentNm : Nat) : Bool := extentNm ≤ 200

/-! ## DL 84/2018 art. 4 n.º 4 c) and art. 14: reporting dates -/

def everyFourFrom (base y : Nat) : Bool := base ≤ y && (y - base) % 4 == 0

/-- Source: DL 84/2018 [decreto] art. 4 n.º 4 c) (vigor 1900-01-01). ICNF communicates the monitoring sites to APA
by 31 May 2022 and every four years after: the due date in year `y`, if any. -/
def icnfSitesDue (y : Nat) : Option Date := if everyFourFrom 2022 y then some ⟨y, 5, 31⟩ else none

/-- Source: DL 84/2018 [decreto] art. 14 n.º 2 b) (vigor 1900-01-01). APA sends site locations and indicators by
1 July 2022 and every four years after. -/
def apaSitesDue (y : Nat) : Option Date := if everyFourFrom 2022 y then some ⟨y, 7, 1⟩ else none

/-- Source: DL 84/2018 [decreto] art. 14 n.º 2 c) (vigor 1900-01-01). APA sends monitoring data by 1 July 2019 and
every four years after. -/
def apaDataDue (y : Nat) : Option Date := if everyFourFrom 2019 y then some ⟨y, 7, 1⟩ else none

/-- Source: DL 84/2018 [decreto] art. 14 n.º 1 a)-c) (vigor 1900-01-01). PNCPA by 1 April 2019; an update under
art. 10 n.º 2 within two months of approval; flexibility use by 15 February of the reference year. -/
def pncpaDue : Date := ⟨2019, 4, 1⟩

def pncpaUpdateDue (approval : Date) : Date := addMonths approval 2

def flexibilityNoticeDue (referenceYr : Nat) : Date := ⟨referenceYr, 2, 15⟩

theorem icnf_before_apa (y : Nat) (a b : Date) (ha : icnfSitesDue y = some a) (hb : apaSitesDue y = some b) :
    a < b := by
  unfold icnfSitesDue at ha; unfold apaSitesDue at hb
  split at ha <;> simp at ha hb
  · subst ha; obtain ⟨_, hb⟩ := hb; subst hb
    show y * 10000 + 5 * 100 + 31 < y * 10000 + 7 * 100 + 1; omega

theorem data_years_disjoint_site_years (y : Nat) : ¬ (everyFourFrom 2019 y = true ∧ everyFourFrom 2022 y = true) := by
  simp [everyFourFrom]; omega

/-! ## DL 84/2018 art. 7: flexibility mechanisms -/

/-- Source: DL 84/2018 [decreto] art. 7 n.os 1, 3 (vigor 1900-01-01). Inventory adjustment for non-compliance due to
improved methods; from 2025, significantly different emission factors also require demonstration (a) and
communication to the Commission (b). -/
def adjustmentAdmissible (year : Nat) (improvedMethods sigDiffFactors demoA commB : Bool) : Bool :=
  improvedMethods && (year < 2025 || !sigDiffFactors || (demoA && commB))

/-- Source: DL 84/2018 [decreto] art. 7 n.º 4 (vigor 1900-01-01). Cold winter / dry summer: deemed compliant if the
average of the year, the previous and the next year does not exceed the commitment level. -/
def weatherCompliant (coldOrDry : Bool) (ePrev e eNext level : Nat) : Bool :=
  coldOrDry && ePrev + e + eNext ≤ 3 * level

/-- Source: DL 84/2018 [decreto] art. 7 n.º 5 (vigor 1900-01-01). Commitment stricter than the ETPA 16 cost-effective
reduction, all cost-effective measures exhausted: deemed met for at most five years, each year compensated by an
equivalent reduction of another annex III pollutant. -/
def costEffectiveCompliant (stricterThanEtpa exhausted : Bool) (yearsUsed : Nat) (compensated : Bool) : Bool :=
  stricterThanEtpa && exhausted && yearsUsed ≤ 5 && compensated

/-- Source: DL 84/2018 [decreto] art. 7 n.º 6 (vigor 1900-01-01). Sudden loss of electricity supply / production
capacity: deemed met for at most three years if (a) all efforts made and (b) further measures disproportionate. -/
def supplyLossCompliant (unforeseenLoss : Bool) (yearsUsed : Nat) (effortsA disproportionateB : Bool) : Bool :=
  unforeseenLoss && yearsUsed ≤ 3 && effortsA && disproportionateB

/-- Source: DL 84/2018 [decreto] art. 7 n.º 7 (vigor 1900-01-01). The Commission assesses within nine months of
receipt of the art. 14 n.º 1 c) communication. -/
def commissionAssessmentDue (receipt : Date) : Date := addMonths receipt 9

/-- Averaging never lets a single year exceed three times the commitment level. -/
theorem weather_single_year_bound (c : Bool) (p e n l : Nat) (h : weatherCompliant c p e n l = true) :
    e ≤ 3 * l := by
  simp [weatherCompliant] at h; omega

/-! ## DL 84/2018 art. 10 and art. 11 -/

/-- Source: DL 84/2018 [decreto] art. 10 n.º 1 (vigor 1900-01-01). PNCPA updated at least every four years. -/
def pncpaNextUpdateDue (lastApproval : Date) : Date := addYears lastApproval 4

/-- Source: DL 84/2018 [decreto] art. 10 n.º 2 (vigor 1900-01-01). Measures revised within 18 months of the latest
inventory / projections when commitments are not met or at risk; `none` otherwise. -/
def revisionDue (presentation : Date) (breachOrRisk : Bool) : Option Date :=
  if breachOrRisk then some (addMonths presentation 18) else none

/-- Inventory products of art. 11. -/
inductive Product | inventory | spatialInventory | largePointSources | projections
  deriving DecidableEq, Repr

/-- Source: DL 84/2018 [decreto] art. 11 n.os 1-3 (vigor 1900-01-01). Update period in years. -/
def updatePeriodYears : Product → Nat
  | .inventory => 1
  | .spatialInventory => 4
  | .largePointSources => 4
  | .projections => 2

/-- Source: DL 84/2018 [decreto] art. 11 n.º 5 (vigor 1900-01-01). Recourse to art. 7 is valid only if reasoned and
recorded in that year's informative inventory report. -/
def flexibilityProperlyReported (reasoned inReport : Bool) : Bool := reasoned && inReport

/-! ## DL 15/2019: land with no known owner -/

/-- Source: DL 15/2019 [corpo] art. 6 n.º 2 (vigor 2019-10-10). The announcement stays published for 180 days. -/
def publicationPeriod : Nat := 180

/-- Source: DL 15/2019 [corpo] art. 7 n.os 1, 3 (vigor 1900-01-01). Any interested party may object within 180 days
of the announcement; the IRN board decides within 20 days. -/
def objectionInTime (announcement d : Date) : Bool := withinDays announcement d 180

def objectionDecisionInTime (objection decision : Date) : Bool := withinDays objection decision 20

/-- Outcome of an objection. -/
inductive Objection | none | pending | upheld | rejected
  deriving DecidableEq, Repr

/-- Source: DL 15/2019 [corpo] art. 8 (vigor 1900-01-01). After the 180 days, with no objection or with the objection
rejected, the land is recognised as having no known owner. -/
def recognised (announcement today : Date) (o : Objection) : Bool :=
  daysElapsed announcement today 180 && (o == .none || o == .rejected)

theorem upheld_never_recognised (a t : Date) : recognised a t .upheld = false := by
  simp [recognised]

/-- Source: DL 15/2019 [corpo] art. 9 n.os 1, 3 (vigor 2019-10-10). Provisional registration in favour of the State
lasts 15 years; BUPi listing within 30 days; edital posted for 180 days from the registration. -/
def provisionalEnds (provReg : Date) : Date := addYears provReg 15

def bupiListingInTime (provReg listing : Date) : Bool := withinDays provReg listing 30

def editalPosted (provReg d : Date) : Bool := withinDays provReg d 180

/-- Source: DL 15/2019 [corpo] art. 4 n.º 3 (vigor 1900-01-01). For 15 years from the provisional registration the
manager may not transfer ownership or create lesser real rights (it may encumber or cede management precariously). -/
def transferBarred (provReg d : Date) : Bool := decide (d < addYears provReg 15)

/-- Source: DL 15/2019 [corpo] art. 10 n.os 1-2 (vigor 1900-01-01). After 15 years without proof of title the
definitive registration procedure opens (announcement for 30 days). -/
def definitiveProcedureOpens (provReg d : Date) (titleProved : Bool) : Bool :=
  decide (addYears provReg 15 ≤ d) && !titleProved

def art10AnnouncementPeriod : Nat := 30

/-- Source: DL 15/2019 [corpo] art. 10 n.º 3 (vigor 1900-01-01). 30-day hearing counted from an
anchor date: the announcement of n.º 2, which the text wrongly places in the "artigo anterior". -/
def art10HearingOpen (anchor d : Date) : Bool := withinDays anchor d 30

/-- The art. 4 bar ends exactly when the art. 10 procedure may open (no gap, no overlap). -/
theorem bar_ends_when_art10_opens (r d : Date) :
    transferBarred r d = !definitiveProcedureOpens r d false := by
  simp only [transferBarred, definitiveProcedureOpens, Bool.not_false, Bool.and_true]
  by_cases h : d < addYears r 15
  · have : ¬ addYears r 15 ≤ d := by
      show ¬ (addYears r 15).key ≤ d.key; have : d.key < (addYears r 15).key := h; omega
    simp [h, this]
  · have : addYears r 15 ≤ d := by
      show (addYears r 15).key ≤ d.key; have : ¬ d.key < (addYears r 15).key := h; omega
    simp [h, this]

/-- Finding (wrong reference): the 30 days of art. 10 n.º 3 cannot run from the art. 9 BUPi listing,
made within 30 days of the provisional registration, because they would end before the art. 10
announcement, at least 15 years (taken here as at least 5475 days) after that registration. The
reference should be to n.º 2; the hearing itself is not closed. -/
theorem art10_hearing_not_open_from_listing (provReg listing announcement d : Date)
    (hList : bupiListingInTime provReg listing = true)
    (h15 : provReg.toDays + 15 * 365 ≤ announcement.toDays)
    (hd : announcement.toDays ≤ d.toDays) :
    art10HearingOpen listing d = false := by
  simp [bupiListingInTime, withinDays] at hList
  simp [art10HearingOpen, withinDays]; omega

/-- Same dates: the hearing is open when counted from the announcement of art. 10 n.º 2, the right
reference, and would be closed if counted from the listing of art. 9. -/
theorem art10_intended_hearing_open_example :
    art10HearingOpen ⟨2035, 1, 15⟩ ⟨2035, 1, 20⟩ = true ∧
    art10HearingOpen ⟨2020, 2, 1⟩ ⟨2035, 1, 20⟩ = false ∧
    bupiListingInTime ⟨2020, 1, 10⟩ ⟨2020, 2, 1⟩ = true ∧
    provisionalEnds ⟨2020, 1, 10⟩ = ⟨2035, 1, 10⟩ := by decide

/-- Source: DL 15/2019 [corpo] art. 12 n.º 3 (vigor 1900-01-01). Cession of management of such land for at most
15 years (renewable at term). -/
def cessionTermValid (years : Nat) : Bool := years ≤ 15

/-! ## DL 109-D/2021 -/

/-- Source: DL 109-D/2021 [corpo] art. 5 n.º 2 (vigor 2024-04-04). Missing documents sent within 5 days of the
invitation. -/
def missingDocsInTime (invitation sent : Date) : Bool := withinDays invitation sent 5

/-- Source: DL 109-D/2021 [corpo] art. 5 n.os 5-6 (vigor 2024-04-04). Registration within 10 days from payment
confirmation, once documents are delivered (from the later date); if late, the applicant must be notified of the
reasons. Returns (deadline day number, notice due at `registered`). -/
def registrationDeadline (paymentConfirmed docsDelivered : Date) : Nat :=
  max paymentConfirmed.toDays docsDelivered.toDays + 10

def delayNoticeDue (paymentConfirmed docsDelivered registered : Date) : Bool :=
  registrationDeadline paymentConfirmed docsDelivered < registered.toDays

/-- How a registry document is held. -/
inductive Digitise | exOfficio | onRequest | notNeeded
  deriving DecidableEq, Repr

/-- Source: DL 109-D/2021 [corpo] art. 14 n.os 1-2 (vigor 1900-01-01). Paper documents archived from 1 January 2007
are digitised ex officio; those archived up to 31 December 2006 upon a registration request for the entity. -/
def digitise (archived : Date) (alreadyElectronic : Bool) : Digitise :=
  if alreadyElectronic then .notNeeded
  else if (⟨2007, 1, 1⟩ : Date) ≤ archived then .exOfficio else .onRequest

/-! ## DL 60/2023 -/

/-- Source: DL 60/2023 [decreto] art. 6 n.os 1-2 (vigor 1900-01-01). ESTAMO's preference right on sales / real rights
over property of indirect State administration or State-sector companies not under its management, exercised within
10 calendar days. -/
def estamoPreferenceInTime (entityInScope underEstamoManagement : Bool) (notice exercise : Date) : Bool :=
  entityInScope && !underEstamoManagement && withinDays notice exercise 10

/-- Source: DL 60/2023 [decreto] art. 6 n.º 2 (vigor 1900-01-01). With plural preference rights, the best ranked
entity prevails (rank supplied by other regimes; lower = better). -/
def preferenceWinner (estamoRank otherRank : Nat) : Bool := estamoRank < otherRank

/-- Source: DL 60/2023 [decreto] art. 10 n.os 1, 3 (vigor 2024-12-21). Management fee (10⁻⁵ cent): operating costs
of the activity on behalf of the State plus 4 %. -/
def managementFee (costs : Cents) : Int := scaled costs 104000

/-- Source: DL 60/2023 [decreto] art. 10 n.º 1 (vigor 2024-12-21). Fee plus VAT at the legal rate (10⁻¹⁰ cent). -/
def managementFeeWithVat (costs : Cents) (vat : Rate) : Int := managementFee costs * (100000 + vat)

/-- Source: DL 60/2023 [decreto] art. 10 n.º 2 (vigor 2024-12-21). Paid by the end of March of each year. -/
def feePaymentDue (y : Nat) : Date := ⟨y, 3, 31⟩

theorem fee_covers_costs (c : Cents) (h : 0 ≤ c) : c * 100000 ≤ managementFee c := by
  unfold managementFee scaled; unfold Cents at *; omega

end Law.Acts.Varios.P1906
