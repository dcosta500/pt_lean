import Law.Common
import Law.Prazos.Auxiliares

/-!
# Varios, batch 1816 — PCB disposal (DL 277/1999), fishing wage-compensation fund (DL 311/1999),
# port tariffs (DL 273/2000), pharmacy opening hours and night service (DL 53/2007), machinery notified
# bodies (DL 103/2008), digital public services (DL 74/2014), land-use framework law (Lei 31/2014)

## Articles formalized
* DL 277/1999 [decreto] art. 3 (end-2010 disposal deadline for inventoried PCB), art. 4 (> 5 dm³ inventory
  threshold, 31 January annual return, 0,005–0,05 % labelling band, 20 working days for changes, marking),
  art. 5 (delivery, register, certificate, ≤ 18 months temporary storage), art. 6 (transformer decontamination
  target and the end-of-life derogation for the 0,005–0,05 % band).
* DL 311/1999 [corpo] art. 4 (grounds: > 3 consecutive / 7 interpolated days in 30, ≥ 8-day ban, migratory
  species; proof of no pay; 12-month application window), art. 5 (1/30 RMMG per day, from day 4, 60 / 90 days a
  year cap), art. 8 (3-year renewable term, removal and attendance fees except the director-general), art. 11
  (Docapesca forwards within 3 days), art. 12 (fund revenue shares 60 % / 100 % / 50 %; mainland only), art. 13
  (coima 498–2 494 €), art. 16 (entry into force 90 days after publication).
* DL 273/2000 [decreto] art. 2 (120-day deadline for tariff regulations, approval route, CNMP hearing,
  homologation after an unfavourable opinion).
* DL 53/2007 [corpo] art. 6 (quarterly communication deadlines, default carry-over, modification only on
  justified grounds), art. 10 (duty to join the night-service rota and its three exceptions, 2 km), art. 11
  (minimum criteria a)–c): ≤ 4 pharmacies and capitation < 2 500; one permanent pharmacy, two above 100 000
  inhabitants plus one per further 100 000), art. 13 (coima 1 000–3 740,98 €, accessory sanctions), art. 16
  (art. 4 in force 60 days after publication).
* DL 103/2008 [decreto] art. 9 (withdrawal of notification, suspension of certificates unless corrected, appeal
  to DGAE within 10 working days).
* DL 74/2014 [corpo] art. 10 (120-day adaptation deadline).
* Lei 31/2014 [corpo] art. 18 (lapse of land reservations: plan deadline or 5 years), art. 78 (special plans
  stop binding private parties after 13 July 2021; CCDR one-year identification; no alteration after
  transposition), art. 81 (six-month deadline for complementary legislation).

Triaged: DL 53/2007 art. 4 (reference-only), Lei 31/2014 art. 72 (organisational).

## Modelling choices and readings
* PCB contents in parts per million by weight (0,05 % = 500 ppm, 0,005 % = 50 ppm); volumes in cm³ (5 dm³ =
  5 000 cm³). For capacitors the threshold applies to the sum over all elements of the set (art. 4 n.º 1).
* "entre 0,05% e 0,005%" (art. 4 n.º 3, art. 6 n.º 2) is read inclusively; with the exclusive reading a transformer
  at exactly 500 ppm falls in neither art. 6 n.º 1 ("mais de 0,05%") nor n.º 2 (`exclusive_reading_gap_at_500`).
  Boundary point only: a note, not a finding.
* Art. 3 n.º 2 + art. 6 n.º 2: inventoried transformers in the 50–500 ppm band have no fixed date (end of useful
  life); every other inventoried item has 31 December 2010 (`derogation_bites`). Non-inventoried items only carry
  the "logo que possível" duty (art. 3 n.º 1), modelled as no fixed date.
* Months and years (18 months, 12 months, 6 months, 1 and 5 years) use `Law.Prazos.addMonths` (CC
  art. 279 c)): the corresponding day, or the last one of the month.
* Working days = Monday–Friday minus a holiday predicate (input), except in art. 11 n.º 2 of
  DL 311/1999.
* The last day of a period to do an act, or a fixed date for it, passes from a Sunday or holiday to
  the next working day (CC arts. 279 e) and 296, `passaFim`, `fimDoPrazo`, national calendar):
  DL 277/1999 art. 4 n.º 2, DL 311/1999 art. 4 n.º 3, DL 273/2000 art. 2 n.º 1, DL 53/2007 art. 6
  n.º 1, DL 74/2014 art. 10, Lei 31/2014 arts. 78 n.º 2 and 81. The other reading, that the date
  stays, is not modelled. The counting rule of DL 311/1999 arts. 4 n.º 4 and 5 n.º 5 covers only the
  periods of arts. 4 n.º 1 and 5 n.º 3. Regional and municipal holidays are not in the calendar.
* Not passed: the 18 months of storage (DL 277/1999 art. 5 n.º 5), the five years of Lei 31/2014
  art. 18 n.º 2 (durations) and the entries into force. The plan deadline of art. 18 n.º 1 is an
  input taken as the last day; the other reading passes it from a Sunday or holiday.
* DL 311/1999 art. 11 n.º 2: the three days are working ones (CPA art. 87), as a step of the
  procedure that awards the support; the decree says when Saturdays, Sundays and holidays count
  (arts. 4 n.º 4 and 5 n.º 5) and does not say it here. The other reading, three consecutive days
  because Docapesca is a company, is not modelled.
* Lei 31/2014 art. 18: the exception for a delay due to the owner is written in n.º 1 only; it is
  read as also covering the five years of n.º 2.
* DL 311/1999 art. 5 n.º 3: days are given as offsets (0 = date of immobilisation or of the ban
  decision); paid days are those at offset ≥ 3 ("a partir do 4.º dia contado da data"): the date
  itself is the 1st day. The other reading, CC art. 279 b) (the day of the event is not counted),
  starts at offset 4: a stoppage of four days then pays nothing, and a ban of eight days four days.
  For ground a) with interpolated days the text does not say whether "4.º dia" is the 4th calendar
  day or the 4th day of immobilisation; `interpolated_readings_differ` gives a case where they
  part. Note, not a finding.
* DL 311/1999 art. 5: the daily amount RMMG/30 is kept exact (`rmmg * days / 30` is floored only once, on the
  total; the statute does not say how to round). RMMG is a parameter.
* DL 53/2007 art. 11 n.º 1 c) "acrescendo uma farmácia para cada mais 100 000 habitantes": reading A counts each
  further full 100 000 above 100 000 (`2 + (pop − 100 000)/100 000`); reading B counts each started block
  (`⌈pop / 100 000⌉`). They agree except at exact multiples of 100 000 from 200 000 up
  (`permanent_readings_differ_iff`). Note only.
* DL 53/2007 art. 11: capitation "< 2 500 habitantes por farmácia" is cross-multiplied (inhabitants < 2 500 ×
  pharmacies), so a municipality with no pharmacy falls under b).
* Entry into force of DL 273/2000, DL 74/2014 and Lei 31/2014 is a parameter. Lei 31/2014 art. 84
  sets it 30 days after publication (29 June 2014); no such article of the other two was found in
  the DB.
* Judgment calls (attestation by the authority, "motivos devidamente justificados", "falta de iniciativa do
  proprietário", "de forma grave", corrective measures) are Bool inputs.

## Notes (not findings)
* DL 53/2007 art. 6 n.º 2 deems the previous schedule to continue when no communication is made, while art. 13
  n.º 1 c) still makes the missing communication a contra-ordenação: deeming rule and sanction coexist.
* DL 311/1999 art. 4 a) threshold "> 3 consecutive days" is aligned with payment from the 4th day: any qualifying
  consecutive stoppage yields at least one paid day (`consecutive_ground_pays`); a ≥ 8-day ban yields at least 5
  (`ban_ground_pays`). Both hold under the offset ≥ 3 reading only.
* DL 273/2000 art. 2 n.º 5: for port institutes the approval is already a ministerial portaria (n.º 3), so the
  homologation route after an unfavourable CNMP opinion adds nothing for them.
* DL 311/1999 art. 13 n.º 1 points to art. 6 n.º 2, which is outside the batch; only the coima frame is encoded.

## Findings
None.

## Left out
Contents of the annexes of DL 277/1999 (forms and inscriptions), the portaria on minimum opening hours, the
regimes cited by reference (DL 85/2005, RPE, Portaria 335/97, art. 46 of Lei 31/2014, art. 7 of DL 103/2008).
-/

namespace Law.Acts.Varios.P1816

open Law Law.Prazos

/-! ### Shared helpers -/

/-- Monday–Friday and not a holiday. -/
def isBusinessDay (hol : Date → Bool) (t : Date) : Bool := t.weekday < 5 && !hol t

/-- First working day strictly after `t` (bounded search). -/
def nextBusinessDay (hol : Date → Bool) (t : Date) : Nat → Date
  | 0 => t.addDays 1
  | fuel + 1 =>
    let u := t.addDays 1
    if isBusinessDay hol u then u else nextBusinessDay hol u fuel

/-- `k` working days after `t`. -/
def addBusinessDays (hol : Date → Bool) (t : Date) : Nat → Date
  | 0 => t
  | k + 1 => addBusinessDays hol (nextBusinessDay hol t 30) k

def maxDate (a b : Date) : Date := if a ≤ b then b else a

/-! ## DL 277/1999 — PCB -/

/-- Source: DL 277/1999 [decreto] art. 4 n.º 1 (vigor 2007-04-01). Inventory threshold: more than 5 dm³ (5 000 cm³)
of PCB; for capacitors the volumes of all elements of the set are summed. -/
def subjectToInventory (elementVolumesCm3 : List Nat) : Bool := elementVolumesCm3.sum > 5000

/-- Source: DL 277/1999 [decreto] art. 4 n.º 2 (vigor 2007-04-01). The annual inventory for year `y`
is due by 31 January of the following year, passing from a Sunday or holiday. -/
def inventoryReturnDue (y : Nat) : Date := passaFim ⟨y + 1, 1, 31⟩

def inventoryReturnOnTime (y : Nat) (filed : Date) : Bool := decide (filed ≤ inventoryReturnDue y)

/-- The data of 2009 are due on Sunday, 31 January 2010, so on Monday, 1 February. -/
example : inventoryReturnOnTime 2009 ⟨2010, 2, 1⟩ = true := by
  decide +kernel

/-- "entre 0,05% e 0,005%" read inclusively: 50–500 ppm. -/
def bandInclusive (ppm : Nat) : Bool := 50 ≤ ppm && ppm ≤ 500

/-- Source: DL 277/1999 [decreto] art. 4 n.º 3 (vigor 2007-04-01). Equipment of n.º 1 (more than
5 dm³) whose fluid is in the 0,005–0,05 % band is labelled 'PCB contaminados < 0,05%'. -/
def contaminatedLabelRequired (elementVolumesCm3 : List Nat) (ppm : Nat) : Bool :=
  subjectToInventory elementVolumesCm3 && bandInclusive ppm

/-- With 5 dm³ exactly the equipment is not one of n.º 1: no label. -/
example : contaminatedLabelRequired [5000] 300 = false ∧
    contaminatedLabelRequired [5001] 300 = true := by
  decide +kernel

/-- Source: DL 277/1999 [decreto] art. 4 n.º 4 (vigor 2007-04-01). Any change to the information sent must be
communicated within 20 working days of the change. -/
def changeCommunicationDue (hol : Date → Bool) (changed : Date) : Date := addBusinessDays hol changed 20

/-- Source: DL 277/1999 [decreto] art. 4 n.º 7 (vigor 2007-04-01). PCB packaging and inventoried equipment must
bear the annex II inscription, and the doors of the premises a similar one. -/
def markingCompliant (onItem onDoors : Bool) : Bool := onItem && onDoors

inductive EquipKind | transformer | other
  deriving DecidableEq, Repr

structure PcbItem where
  kind : EquipKind
  elementVolumesCm3 : List Nat
  ppm : Nat

/-- Source: DL 277/1999 [decreto] art. 3 n.º 2 (vigor 1900-01-01). Inventoried PCB and equipment must be
decontaminated or eliminated by the end of 2010; others only "logo que possível" (n.º 1, no fixed date).
Source: DL 277/1999 [decreto] art. 6 n.º 2 (vigor 1900-01-01). Derogation: transformers in the 0,005–0,05 % band
may instead be decontaminated or eliminated at the end of their useful life (no fixed date). -/
def disposalDeadline (it : PcbItem) : Option Date :=
  if subjectToInventory it.elementVolumesCm3 then
    if it.kind = .transformer && bandInclusive it.ppm then none else some ⟨2010, 12, 31⟩
  else none

/-- Source: DL 277/1999 [decreto] art. 3 n.º 3 (vigor 1900-01-01). Non-inventoried PCB equipment that is part of
other equipment must, where feasible, be removed and collected separately when the main equipment is
decommissioned, recycled or eliminated. -/
def separateRemovalRequired (inventoried partOfOther feasible mainDecommissioned : Bool) : Bool :=
  !inventoried && partOfOther && feasible && mainDecommissioned

/-- Source: DL 277/1999 [decreto] art. 5 n.º 5 (vigor 2007-04-01). Temporary storage before elimination for no
more than 18 months, following the ANR president's instructions. -/
def storageLawful (start t : Date) (followsInstructions : Bool) : Bool :=
  followsInstructions && decide (t ≤ addMonths start 18)

/-- Source: DL 277/1999 [decreto] art. 5 n.º 2 (vigor 2007-04-01). The elimination company keeps a register
(quantity, origin, nature, PCB content) and sends it to the ANR.
Source: DL 277/1999 [decreto] art. 5 n.º 3 (vigor 2007-04-01). It issues a delivery certificate to the holder. -/
def companyCompliant (register sentToAnr certificateIssued : Bool) : Bool :=
  register && sentToAnr && certificateIssued

/-- Source: DL 277/1999 [decreto] art. 6 n.º 1 (vigor 1900-01-01). Transformers with more than 0,05 % PCB must be
decontaminated. -/
def mustDecontaminate (ppm : Nat) : Bool := ppm > 500

/-- Source: DL 277/1999 [decreto] art. 6 n.º 1 a) (vigor 1900-01-01). Target: below 0,05 %, and if possible not
above 0,005 %; b)–d) are conditions on the substitute fluid and the new annex III inscription. -/
def decontaminationOk (afterPpm : Nat) (possibleToReach50 safer noHarmToElimination relabelled : Bool) : Bool :=
  afterPpm < 500 && (!possibleToReach50 || afterPpm ≤ 50) && safer && noHarmToElimination && relabelled

/-- Exclusive reading of "entre 0,05% e 0,005%". -/
def bandExclusive (ppm : Nat) : Bool := 50 < ppm && ppm < 500

/-- Inclusive reading closes the gap between art. 6 n.º 1 and n.º 2: every transformer at or above 50 ppm falls
in one of them. -/
theorem inclusive_reading_covers (ppm : Nat) (h : 50 ≤ ppm) :
    mustDecontaminate ppm = true ∨ bandInclusive ppm = true := by
  unfold mustDecontaminate bandInclusive
  by_cases h' : ppm ≤ 500
  · right; simp [h, h']
  · left; simp; omega

/-- With the exclusive reading, 500 ppm exactly is in neither art. 6 n.º 1 nor n.º 2. -/
theorem exclusive_reading_gap_at_500 :
    mustDecontaminate 500 = false ∧ bandExclusive 500 = false := by decide

/-- The art. 6 n.º 2 derogation removes the 2010 deadline only for transformers. -/
theorem derogation_bites :
    disposalDeadline ⟨.transformer, [6000], 300⟩ = none ∧
    disposalDeadline ⟨.other, [6000], 300⟩ = some ⟨2010, 12, 31⟩ := by decide

/-- A transformer decontaminated only to the minimum target (below 500 ppm, at or above 50) lands in the
derogation band, so it may then stay in service until the end of its useful life. -/
theorem minimum_target_lands_in_band (v : List Nat) (after : Nat) (h1 : after < 500) (h2 : 50 ≤ after)
    (hv : subjectToInventory v = true) :
    disposalDeadline ⟨.transformer, v, after⟩ = none := by
  have hb : bandInclusive after = true := by
    simp [bandInclusive]
    omega
  unfold disposalDeadline
  simp [hv, hb]

/-! ## DL 311/1999 — wage compensation fund for fishers -/

inductive Ground
  /-- a) adverse sea/bar conditions: longest run of consecutive days, interpolated days within 30 days. -/
  | adverse (attested : Bool) (consecutiveDays interpolatedIn30 : Nat)
  /-- b) fishing ban for resource, health or environment reasons. -/
  | ban (consecutiveDays : Nat)
  /-- c) migratory species, within the EU-law limits. -/
  | migratory (withinEuLimits : Bool)

/-- Source: DL 311/1999 [corpo] art. 4 n.º 1 (vigor 2017-05-27). Grounds: a) attested unsafety for more than
three consecutive days or seven interpolated days in 30; b) ban of at least eight consecutive days; c) migratory
species within EU limits. Days are calendar days (n.º 4). -/
def groundQualifies : Ground → Bool
  | .adverse att c i => att && (c > 3 || i ≥ 7)
  | .ban c => c ≥ 8
  | .migratory ok => ok

/-- Source: DL 311/1999 [corpo] art. 4 n.º 1 (vigor 2017-05-27). Total immobilisation of the vessel, impossibility
of working and absence of pay, due to a qualifying ground. -/
def compensationEligible (immobilised cannotWork noPay : Bool) (g : Ground) : Bool :=
  immobilised && cannotWork && noPay && groundQualifies g

inductive Claimant | shipowner | foot_fisher | gatherer | fisher | otherWorker
  deriving DecidableEq, Repr

inductive ProofIssuer | docapescaNoSales | employerDeclaration
  deriving DecidableEq, Repr

/-- Source: DL 311/1999 [corpo] art. 4 n.º 2 (vigor 2017-05-27). Proof of no pay: Docapesca declaration of no
sales for shipowners, foot fishers and gatherers; employer declaration for fishers and other workers. -/
def proofIssuer : Claimant → ProofIssuer
  | .shipowner | .foot_fisher | .gatherer => .docapescaNoSales
  | .fisher | .otherWorker => .employerDeclaration

/-- Source: DL 311/1999 [corpo] art. 4 n.º 3 (vigor 2017-05-27). Application within at most 12
months from the date the impossibility of fishing occurs, the last day passing from a Sunday or
holiday. -/
def applicationTimely (impossibility filed : Date) : Bool :=
  decide (filed ≤ passaFim (addMonths impossibility 12))

/-- Stopped on 3 May 2025, the twelve months end on Sunday, 3 May 2026: Monday is in time. -/
example : applicationTimely ⟨2025, 5, 3⟩ ⟨2026, 5, 4⟩ = true := by
  decide +kernel

/-- Source: DL 311/1999 [corpo] art. 5 n.º 3 (vigor 2014-04-24). Paid only from the 4th day counted
from the immobilisation (or ban decision) date; calendar days (n.º 5). Days are offsets, 0 = that
date, read as the 1st day; under CC art. 279 b) it would not count and the offsets would start at 4.
-/
def paidDays (offsets : List Nat) : Nat := (offsets.filter (fun o => o ≥ 3)).length

/-- Alternative reading for interpolated days: from the 4th day *of immobilisation*. -/
def paidDaysAlt (offsets : List Nat) : Nat := offsets.length - 3

/-- Source: DL 311/1999 [corpo] art. 5 n.º 2 (vigor 2014-04-24). At most 60 days a year, subject to budget.
Source: DL 311/1999 [corpo] art. 5 n.º 4 (vigor 2014-04-24). Up to 90 days by ministerial despacho. -/
def annualCapDays (extended : Bool) : Nat := if extended then 90 else 60

/-- Source: DL 311/1999 [corpo] art. 5 n.º 1 (vigor 2014-04-24). Daily amount 1/30 of the RMMG; total over the
covered days, capped per year (n.º 2, n.º 4); nothing if the fund has no budget. -/
def compensation (rmmg : Cents) (daysThisYear : Nat) (extended budget : Bool) : Cents :=
  if budget then rmmg * (min daysThisYear (annualCapDays extended) : Nat) / 30 else 0

/-- Every consecutive stoppage that qualifies under a) yields at least one paid day, under the
reading of `paidDays`. -/
theorem consecutive_ground_pays (n : Nat) (h : n > 3) :
    paidDays (List.range n) ≥ 1 := by
  unfold paidDays
  have : 3 ∈ (List.range n).filter (fun o => o ≥ 3) := by simp; omega
  exact List.length_pos_of_mem this

/-- A qualifying ban (≥ 8 days) on consecutive days counted from the decision yields at least 5 paid days. -/
theorem ban_ground_pays : ∀ n, n ≥ 8 → paidDays (List.range n) ≥ 5 := by
  intro n h
  obtain ⟨k, rfl⟩ : ∃ k, n = k + 8 := ⟨n - 8, by omega⟩
  unfold paidDays
  rw [show k + 8 = 8 + k by omega, List.range_add, List.filter_append, List.length_append]
  have : (List.filter (fun o => decide (o ≥ 3)) (List.range 8)).length = 5 := by decide
  omega

/-- Seven interpolated days over 13 calendar days: the two readings of "4.º dia" give 5 and 4 paid days. -/
theorem interpolated_readings_differ :
    paidDays [0, 2, 4, 6, 8, 10, 12] = 5 ∧ paidDaysAlt [0, 2, 4, 6, 8, 10, 12] = 4 := by decide

/-- The yearly total never exceeds 3 RMMG (2 RMMG without the extension). -/
theorem compensation_cap (rmmg : Cents) (h : 0 ≤ rmmg) (d : Nat) (b : Bool) :
    compensation rmmg d true b ≤ 3 * rmmg ∧ compensation rmmg d false b ≤ 2 * rmmg := by
  have key : ∀ k cap : Nat, k ≤ cap → rmmg * (k : Int) / 30 ≤ rmmg * (cap : Int) / 30 := by
    intro k cap hk
    exact Int.ediv_le_ediv (by decide) (Int.mul_le_mul_of_nonneg_left (Int.ofNat_le.mpr hk) h)
  have h90 := key (min d 90) 90 (Nat.min_le_right _ _)
  have h60 := key (min d 60) 60 (Nat.min_le_right _ _)
  unfold compensation annualCapDays
  unfold Cents at *
  cases b
  · simp only [Bool.false_eq_true, if_false]; omega
  · simp only [if_true, Bool.false_eq_true, if_false]
    constructor <;> omega

inductive BoardMember | directorGeneral | other
  deriving DecidableEq, Repr

/-- Source: DL 311/1999 [corpo] art. 8 n.º 1 (vigor 1900-01-01). Three-year renewable term. -/
def boardTermYears : Nat := 3

/-- Source: DL 311/1999 [corpo] art. 8 n.º 1 (vigor 1900-01-01). Members may be removed at any time, except the
director-general of DGRM. -/
def removableAtAnyTime : BoardMember → Bool
  | .directorGeneral => false
  | .other => true

/-- Source: DL 311/1999 [corpo] art. 8 n.º 2 (vigor 1900-01-01). Attendance fees for all members except the
director-general (amount by despacho). -/
def attendanceFees : BoardMember → Bool
  | .directorGeneral => false
  | .other => true

/-- Source: DL 311/1999 [corpo] art. 11 n.º 2 (vigor 1900-01-01). Docapesca forwards applications to
DGRM within three days, read as working days (see the header), of receiving the application and all
required documents (the later of the two). -/
def docapescaForwardDue (applicationReceived docsComplete : Date) : Date :=
  fimDiasUteis (maxDate applicationReceived docsComplete) 3

/-- Complete on Thursday, 5 November 2026: the third working day is Tuesday the 10th. -/
example : docapescaForwardDue ⟨2026, 11, 2⟩ ⟨2026, 11, 5⟩ = ⟨2026, 11, 10⟩ := by
  decide +kernel

/-- Source: DL 311/1999 [corpo] art. 12 (vigor 1900-01-01). Fund revenue, exact in 10⁻⁵ cent: 60 % of fines under
the general fishing regime, 100 % of fines under this decree, of annual fishing licence fees, of gifts, state
transfers and balances, and 50 % of recreational fishing licence fees. -/
def fundRevenue (generalFishingFines dl311Fines licenceFees recreationalFees gifts stateTransfers balances : Cents) :
    Int :=
  scaled generalFishingFines 60000 + scaled recreationalFees 50000 +
    scaled (dl311Fines + licenceFees + gifts + stateTransfers + balances) 100000

/-- Source: DL 311/1999 [corpo] art. 12 n.º 2 (vigor 1900-01-01). The revenue only pays support for vessels
registered in mainland ports (the autonomous regions define their own, n.º 3). -/
def revenueUsableFor (registeredOnMainland : Bool) : Bool := registeredOnMainland

/-- Source: DL 311/1999 [corpo] art. 13 n.º 1 (vigor 1900-01-01). Coima from 498 € to 2 494 € for breach of
art. 6 n.º 2. -/
def coima311 (amount : Cents) : Bool := 49800 ≤ amount && amount ≤ 249400

/-- Source: DL 311/1999 [corpo] art. 13 n.º 2 (vigor 1900-01-01). False declarations under art. 4 n.º 2: criminal
law plus repayment of sums unduly received. -/
def falseDeclarationRepayment (unduelyReceived : Cents) (falseDeclaration : Bool) : Cents :=
  if falseDeclaration then unduelyReceived else 0

/-- Source: DL 311/1999 [corpo] art. 16 (vigor 1900-01-01). In force 90 days after publication (DR 1999-08-10). -/
def entryIntoForce311 : Date := Date.addDays ⟨1999, 8, 10⟩ 90

theorem entryIntoForce311_eq : entryIntoForce311 = ⟨1999, 11, 8⟩ := by decide

/-! ## DL 273/2000 — port tariff regulations -/

/-- Source: DL 273/2000 [decreto] art. 2 n.º 1 (vigor 1900-01-01). Port authorities draw up tariff
regulations within 120 days of the decree's entry into force (a parameter), the last day passing
from a Sunday or holiday. -/
def tariffRegulationDue (entryIntoForce : Date) : Date := fimDoPrazo entryIntoForce 120

/-- From 31 January 2026, the 120th day is Sunday, 31 May: it passes to 1 June. -/
example : tariffRegulationDue ⟨2026, 1, 31⟩ = ⟨2026, 6, 1⟩ := by
  decide +kernel

/-- Source: DL 273/2000 [decreto] art. 2 n.º 6 (vigor 1900-01-01). Port authorities: port administrations (public
limited companies) and port institutes (public institutes). -/
inductive PortAuthority | administration | institute
  deriving DecidableEq, Repr

inductive ApprovalRoute | boardDeliberation | ministerialPortaria
  deriving DecidableEq, Repr

/-- Source: DL 273/2000 [decreto] art. 2 n.º 3 (vigor 1900-01-01). Approval by board deliberation for port
administrations, by ministerial portaria otherwise. -/
def approvalRoute : PortAuthority → ApprovalRoute
  | .administration => .boardDeliberation
  | .institute => .ministerialPortaria

/-- Source: DL 273/2000 [decreto] art. 2 n.º 4 (vigor 1900-01-01). CNMP is heard before approval, except for
specific regulations.
Source: DL 273/2000 [decreto] art. 2 n.º 5 (vigor 1900-01-01). After an unfavourable opinion the authority may
seek ministerial homologation. Returns (hearing required, homologation route open). -/
def cnmpStep (specificRegulation opinionUnfavourable : Bool) : Bool × Bool :=
  (!specificRegulation, !specificRegulation && opinionUnfavourable)

/-! ## DL 53/2007 — pharmacy opening hours and night service -/

inductive Quarter | q1 | q2 | q3 | q4
  deriving DecidableEq, Repr

def quarterStart (y : Nat) : Quarter → Date
  | .q1 => ⟨y, 1, 1⟩
  | .q2 => ⟨y, 4, 1⟩
  | .q3 => ⟨y, 7, 1⟩
  | .q4 => ⟨y, 10, 1⟩

/-- Source: DL 53/2007 [corpo] art. 6 n.º 1 (vigor 2025-12-22). Communication to INFARMED of the
schedule for quarter `q` of year `y`: by 15 December of the previous year (Q1), 15 March (Q2), 15
June (Q3), 15 September (Q4), each passing from a Sunday or holiday. -/
def communicationDue (y : Nat) : Quarter → Date
  | .q1 => passaFim ⟨y - 1, 12, 15⟩
  | .q2 => passaFim ⟨y, 3, 15⟩
  | .q3 => passaFim ⟨y, 6, 15⟩
  | .q4 => passaFim ⟨y, 9, 15⟩

/-- For the 2nd quarter of 2026, Sunday, 15 March, passes to Monday the 16th. -/
example : communicationDue 2026 .q2 = ⟨2026, 3, 16⟩ := by
  decide +kernel

/-- Source: DL 53/2007 [corpo] art. 6 n.º 2 (vigor 2025-12-22). Without a timely communication, the schedule in
force carries over to the next quarter. -/
def scheduleNextQuarter {S : Type} (current : S) (communicated : Option S) : S :=
  communicated.getD current

/-- Source: DL 53/2007 [corpo] art. 6 n.º 5 (vigor 2025-12-22). Within a quarter the schedule may only be changed
for duly justified reasons. -/
def midQuarterChangeAllowed (justified : Bool) : Bool := justified

/-- The day numbers repeat every 400 years of the Gregorian calendar. -/
theorem toDays_add_400_years (q r m d : Nat) (hm : 3 ≤ m) :
    Date.toDays ⟨400 * q + r, m, d⟩ = 146097 * q + Date.toDays ⟨r, m, d⟩ := by
  have h : ¬ m ≤ 2 := by omega
  simp only [Date.toDays, if_neg h]
  omega

theorem ofDays_add_400_years (q n : Nat) :
    Date.ofDays (146097 * q + n) =
      ⟨400 * q + (Date.ofDays n).y, (Date.ofDays n).m, (Date.ofDays n).d⟩ := by
  have h1 : (146097 * q + n) / 146097 = q + n / 146097 := by omega
  have h2 : 146097 * q + n - (q + n / 146097) * 146097 = n - n / 146097 * 146097 := by omega
  simp only [Date.ofDays, h1, h2, Date.mk.injEq, and_true]
  omega

/-- `ofDays` undoes `toDays` on the 15th to the 18th of the months of art. 6 n.º 1. -/
theorem ofDays_toDays_mid_month (y m d : Nat) (hm : m ∈ [3, 6, 9, 12])
    (hd : d ∈ [15, 16, 17, 18]) : Date.ofDays (Date.toDays ⟨y, m, d⟩) = ⟨y, m, d⟩ := by
  have table : ∀ r ∈ List.range 400, ∀ m ∈ [3, 6, 9, 12], ∀ d ∈ [15, 16, 17, 18],
      Date.ofDays (Date.toDays ⟨r, m, d⟩) = ⟨r, m, d⟩ := by
    decide +kernel
  have hm3 : 3 ≤ m := by
    simp at hm
    omega
  have hy : 400 * (y / 400) + y % 400 = y := by omega
  have hr : y % 400 ∈ List.range 400 := List.mem_range.mpr (by omega)
  have h := toDays_add_400_years (y / 400) (y % 400) m d hm3
  rw [hy] at h
  rw [h, ofDays_add_400_years, table _ hr m hm d hd]
  simp only [hy]

theorem ofDays_mid_month (y m j : Nat) (hm : m ∈ [3, 6, 9, 12]) (hj : j ≤ 3) :
    Date.ofDays (Date.toDays ⟨y, m, 15⟩ + j) = ⟨y, m, 15 + j⟩ := by
  have h : Date.toDays ⟨y, m, 15 + j⟩ = Date.toDays ⟨y, m, 15⟩ + j := by
    simp only [Date.toDays]
    omega
  rw [← h]
  exact ofDays_toDays_mid_month y m _ hm (by simp; omega)

/-- A day from the 15th to the 18th of those months that is not open is a Sunday or a movable
holiday: no fixed holiday falls on those days. -/
theorem closed_mid_month (y m j : Nat) (hm : m ∈ [3, 6, 9, 12]) (hj : j ≤ 3)
    (hc : ¬ ccOpen calendario (Date.toDays ⟨y, m, 15⟩ + j) = true) :
    (Date.toDays ⟨y, m, 15⟩ + j + 2) % 7 = 6 ∨ Date.toDays ⟨y, m, 15⟩ + j + 2 = easter y ∨
      Date.toDays ⟨y, m, 15⟩ + j = easter y ∨ Date.toDays ⟨y, m, 15⟩ + j = easter y + 60 := by
  have hfix : fixedHoliday m (15 + j) = false := by
    have : j = 0 ∨ j = 1 ∨ j = 2 ∨ j = 3 := by omega
    simp at hm
    rcases hm with rfl | rfl | rfl | rfl <;> rcases this with rfl | rfl | rfl | rfl <;> rfl
  apply Classical.byContradiction
  intro h
  simp only [not_or] at h
  refine hc ?_
  simp [ccOpen, calendario, pt, holiday, isSun, wd, ofDays_mid_month y m j hm hj, hfix, h]

/-- A 15th of March, June, September or December passes at most three days: of four days, at most
one is a Sunday and at most two are movable holidays. -/
theorem passaFim_mid_month (y m : Nat) (hm : m ∈ [3, 6, 9, 12]) :
    ∃ j ≤ 3, passaFim ⟨y, m, 15⟩ = ⟨y, m, 15 + j⟩ := by
  have hopen : ∃ j ≤ 3, ccOpen calendario (Date.toDays ⟨y, m, 15⟩ + j) = true := by
    apply Classical.byContradiction
    intro hc
    have closed := fun j hj => closed_mid_month y m j hm hj fun ho => hc ⟨j, hj, ho⟩
    have := closed 0 (by omega)
    have := closed 1 (by omega)
    have := closed 2 (by omega)
    have := closed 3 (by omega)
    omega
  obtain ⟨j, hj, ho⟩ := hopen
  have lo := roll_ge (ccOpen calendario) (Date.toDays ⟨y, m, 15⟩)
  have hi : roll (ccOpen calendario) (Date.toDays ⟨y, m, 15⟩) ≤ Date.toDays ⟨y, m, 15⟩ + j :=
    firstFrom_le_of _ _ _ _ (by omega) ho
  refine ⟨roll (ccOpen calendario) (Date.toDays ⟨y, m, 15⟩) - Date.toDays ⟨y, m, 15⟩, by omega, ?_⟩
  rw [← ofDays_mid_month y m _ hm (by omega), passaFim]
  congr 1
  omega

/-- Every communication deadline falls before the quarter it concerns. -/
theorem communication_before_quarter (y : Nat) (hy : 1 ≤ y) (q : Quarter) :
    communicationDue y q < quarterStart y q := by
  show (communicationDue y q).key < (quarterStart y q).key
  cases q
  case q1 =>
    obtain ⟨j, hj, h⟩ := passaFim_mid_month (y - 1) 12 (by simp)
    simp only [communicationDue, quarterStart, h, Date.key]
    omega
  case q2 =>
    obtain ⟨j, hj, h⟩ := passaFim_mid_month y 3 (by simp)
    simp only [communicationDue, quarterStart, h, Date.key]
    omega
  case q3 =>
    obtain ⟨j, hj, h⟩ := passaFim_mid_month y 6 (by simp)
    simp only [communicationDue, quarterStart, h, Date.key]
    omega
  case q4 =>
    obtain ⟨j, hj, h⟩ := passaFim_mid_month y 9 (by simp)
    simp only [communicationDue, quarterStart, h, Date.key]
    omega

structure RotaCtx where
  otherSameMunicipalityCovers : Bool
  rotaHas24hSameMunicipality : Bool
  /-- Straight-line distance (m) to a 24h pharmacy of a neighbouring municipality, if any. -/
  distTo24hNeighbourM : Option Nat

/-- Source: DL 53/2007 [corpo] art. 10 n.º 1 (vigor 2025-12-22). Pharmacies must join the night-service rota
unless a) another pharmacy of the municipality covers it, b) the rota includes a 24h pharmacy of the
municipality, or c) it lies within 2 km (straight line) of a 24h pharmacy of a neighbouring municipality. -/
def mustJoinRota (c : RotaCtx) : Bool :=
  !(c.otherSameMunicipalityCovers || c.rotaHas24hSameMunicipality ||
    match c.distTo24hNeighbourM with
    | some d => d ≤ 2000
    | none => false)

inductive ServiceMode | onCall | permanent
  deriving DecidableEq, Repr

/-- Source: DL 53/2007 [corpo] art. 10 n.º 3 (vigor 2025-12-22). On-call service answers urgent requests.
Source: DL 53/2007 [corpo] art. 10 n.º 4 (vigor 2025-12-22). Permanent service attends in person, without
interruption, at the premises. Returns whether the observed conduct complies. -/
def serviceCompliant : ServiceMode → (answersUrgent inPersonUninterrupted : Bool) → Bool
  | .onCall, a, _ => a
  | .permanent, _, p => p

structure Municipality where
  /-- Any service listed in art. 11 n.º 1 c) (SNS basic/medical-surgical/polyvalent urgency, or private/social
  urgency or permanent care). -/
  hasUrgencyService : Bool
  pharmacies : Nat
  inhabitants : Nat

inductive Minimum
  /-- a) one pharmacy until 2 h after the health unit closes, then the nearest one until 9:00. -/
  | eveningThenNearest
  /-- b) one pharmacy from closing time until 9:00. -/
  | oneUntilNine
  /-- c) `n` permanent pharmacies. -/
  | permanent (n : Nat)
  deriving DecidableEq, Repr

/-- Reading A of c): two above 100 000, plus one for each further full 100 000 above 100 000. -/
def permanentCountA (pop : Nat) : Nat :=
  if pop ≤ 100000 then 1 else 2 + (pop - 100000) / 100000

/-- Reading B of c): one per started block of 100 000. -/
def permanentCountB (pop : Nat) : Nat :=
  if pop ≤ 100000 then 1 else (pop + 99999) / 100000

/-- Source: DL 53/2007 [corpo] art. 11 n.º 1 (vigor 2025-12-22). Minimum night service: c) with urgency services,
permanent pharmacies (1; 2 above 100 000 inhabitants plus one per further 100 000, reading A); without urgency,
a) if ≤ 4 pharmacies and capitation < 2 500, else b). Inhabitants from INE (n.º 4). -/
def minimumService (m : Municipality) : Minimum :=
  if m.hasUrgencyService then .permanent (permanentCountA m.inhabitants)
  else if m.pharmacies ≤ 4 && m.inhabitants < 2500 * m.pharmacies then .eveningThenNearest
  else .oneUntilNine

/-- Source: DL 53/2007 [corpo] art. 11 n.º 2 (vigor 2025-12-22). 24h pharmacies count as being on
service for the minimum criteria. `none` outside case c): the number of permanent pharmacies does
not decide whether a) or b) is met. -/
def permanentMinimumMet (m : Municipality) (onPermanentDuty open24h : Nat) : Option Bool :=
  match minimumService m with
  | .permanent n => some (n ≤ onPermanentDuty + open24h)
  | _ => none

/-- Three pharmacies, no urgency service and none on duty: case a) is not reported as met. -/
example : permanentMinimumMet ⟨false, 3, 1000⟩ 0 0 = none ∧
    permanentMinimumMet ⟨true, 3, 1000⟩ 0 0 = some false := by
  decide +kernel

/-- The two readings of c) differ exactly at multiples of 100 000 from 200 000 up. -/
theorem permanent_readings_differ_iff (pop : Nat) :
    permanentCountA pop ≠ permanentCountB pop ↔ (pop ≥ 200000 ∧ pop % 100000 = 0) := by
  unfold permanentCountA permanentCountB
  by_cases h : pop ≤ 100000
  · simp [h]; omega
  · simp [h]; omega

/-- Source: DL 53/2007 [corpo] art. 13 n.º 1 (vigor 2025-12-22). Coima from 1 000 € to 3 740,98 € (including
failure to communicate under art. 6). -/
def coima53 (amount : Cents) : Bool := 100000 ≤ amount && amount ≤ 374098

/-- Source: DL 53/2007 [corpo] art. 13 n.º 2 (vigor 2025-12-22). Accessory sanctions that may be added: closure of
the establishment and suspension of the licence. -/
inductive Accessory53 | closure | licenceSuspension
  deriving DecidableEq, Repr

/-- Source: DL 53/2007 [corpo] art. 16 (vigor 1900-01-01). Art. 4 enters into force 60 days after publication
(DR 2007-03-08). -/
def art4EntryIntoForce : Date := Date.addDays ⟨2007, 3, 8⟩ 60

theorem art4EntryIntoForce_eq : art4EntryIntoForce = ⟨2007, 5, 7⟩ := by decide

/-! ## DL 103/2008 — machinery notified bodies -/

/-- Source: DL 103/2008 [decreto] art. 9 n.º 5 (vigor 1900-01-01). Notification is withdrawn when the body no
longer meets annex XI or seriously fails its responsibilities. -/
def notificationWithdrawn (meetsAnnexXI seriousFailure : Bool) : Bool := !meetsAnnexXI || seriousFailure

/-- Source: DL 103/2008 [decreto] art. 9 n.º 6 (vigor 1900-01-01). When the manufacturer does not meet the
requirements, the body suspends, withdraws or restricts the certificate, unless corrective measures ensure
compliance. -/
def certificateActionRequired (manufacturerNonCompliant corrected : Bool) : Bool :=
  manufacturerNonCompliant && !corrected

/-- Source: DL 103/2008 [decreto] art. 9 n.º 8 (vigor 1900-01-01). The manufacturer may appeal to DGAE within 10
working days of receiving the decision. -/
def appealDue (hol : Date → Bool) (received : Date) : Date := addBusinessDays hol received 10

def appealTimely (hol : Date → Bool) (received filed : Date) : Bool := decide (filed ≤ appealDue hol received)

/-! ## DL 74/2014 — digital public services -/

/-- Source: DL 74/2014 [corpo] art. 10 (vigor 1900-01-01). Within 120 days of entry into force (a
parameter), central services must submit the legislative proposals (a), list non-digital services
(b) and comply with art. 7 n.º 2 (c). The last day passes from a Sunday or holiday. -/
def adaptationCompliant (entryIntoForce : Date) (done : Date) (a b c : Bool) : Bool :=
  a && b && c && decide (done ≤ fimDoPrazo entryIntoForce 120)

/-- From 31 January 2026, work done on Monday, 1 June, is in time. -/
example : adaptationCompliant ⟨2026, 1, 31⟩ ⟨2026, 6, 1⟩ true true true = true := by
  decide +kernel

/-! ## Lei 31/2014 — land-use framework law -/

/-- Source: Lei 31/2014 [corpo] art. 18 n.º 1 (vigor 2024-03-04). A reservation of private land
lapses when the acquisition deadline fixed in the plan expires without acquisition, unless the delay
is due to the owner. Source: Lei 31/2014 [corpo] art. 18 n.º 2 (vigor 2024-03-04). Without a fixed
deadline, after five years from the plan's entry into force. The owner-delay exception is read as
covering both. -/
def reservationLapsed (planEntry : Date) (planDeadline : Option Date) (acquired delayDueToOwner : Bool)
    (t : Date) : Bool :=
  let limit := planDeadline.getD (addMonths planEntry 60)
  !acquired && !delayDueToOwner && decide (limit < t)

/-- Source: Lei 31/2014 [corpo] art. 18 n.º 3 (vigor 2024-03-04). Municipalities must declare the lapse and
redefine the land use, unless the plan already sets a fallback regime. -/
def mustRedefineUse (lapsed planHasFallback : Bool) : Bool := lapsed && !planHasFallback

/-- Source: Lei 31/2014 [corpo] art. 78 n.º 1 (vigor 2021-01-08). Special plans transposed by 13 July 2021.
Source: Lei 31/2014 [corpo] art. 78 n.º 4 (vigor 2021-01-08). After that date they stay in force but no longer
bind private parties directly. -/
def specialPlanBindsPrivate (t : Date) : Bool := decide (t ≤ ⟨2021, 7, 13⟩)

/-- Source: Lei 31/2014 [corpo] art. 78 n.º 2 (vigor 2021-01-08). CCDR identification of directly
binding rules within one year of the law's entry into force (a parameter), the last day passing from
a Sunday or holiday. -/
def ccdrIdentificationDue (entryIntoForce : Date) : Date := passaFim (addMonths entryIntoForce 12)

/-- Source: Lei 31/2014 [corpo] art. 78 n.º 6 (vigor 2021-01-08). A special plan may not be altered after the
transposition procedure, nor in a way that makes integration harder. -/
def specialPlanAlterationAllowed (stillInForce transpositionDone hindersIntegration : Bool) : Bool :=
  stillInForce && !transpositionDone && !hindersIntegration

/-- Source: Lei 31/2014 [corpo] art. 81 (vigor 1900-01-01). Complementary legislation within six
months of entry into force (a parameter), the last day passing from a Sunday or holiday. -/
def complementaryLegislationDue (entryIntoForce : Date) : Date :=
  passaFim (addMonths entryIntoForce 6)

/-- The year from 31 May 2025 ends on Sunday, 31 May 2026; the six months from 7 December 2025 on
Sunday, 7 June 2026. Each passes to the Monday. -/
example : ccdrIdentificationDue ⟨2025, 5, 31⟩ = ⟨2026, 6, 1⟩ ∧
    complementaryLegislationDue ⟨2025, 12, 7⟩ = ⟨2026, 6, 8⟩ := by
  decide +kernel

end Law.Acts.Varios.P1816
