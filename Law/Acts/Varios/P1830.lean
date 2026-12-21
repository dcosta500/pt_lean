import Law.Common

/-!
# Varios batch 1830: Portaria 403-B/2015 (contrastaria fees), Portaria 218/2020 (transitional rules for the
# 82-C/2020 measures), DLR 9/2012/A (Azores: access to natural resources for science, CCIR), DL 309/2002
# (licensing of entertainment venues) and DL 163/2006 (accessibility)

## Articles formalized
* Portaria 403-B/2015 [corpo] art. 16 (import / export assay fees; 70 % for export with simple certificate),
  art. 18 (return of articles: 50 % intact, 60 % destroyed, floor of art. 17), art. 19 (delivery terms, refusal of
  urgency, urgency surcharge 30 / 60 / 90 %), art. 21-A (annual CPI update, first in 2021).
* Portaria 218/2020 [decreto] art. 5 (extensions of 1, 2 or 3 months up to 2020-12-31; six-month cap of the
  extraordinary regime; 20 working days not applied to projects concluded before Portaria 162/2020 took effect).
* DLR 9/2012/A [decreto] art. 7 (CCIR required; binding favourable opinion; licence when required; 10-year
  validity), art. 7-A (renewal request 30 days before expiry, tacit renewal after 10 working days, clarifications,
  reversion to the RAA, preference right 20 + 20 days, late-request exception), art. 11 (sampling only with CCIR;
  report within 30 days; deposit on notification), art. 14-A (registration of collections: requirements a) to e);
  10 working days to notify changes), art. 20-D (control: records kept five years).
* DL 309/2002 [corpo] art. 11 (inspection within 30 days; 8 days' notice; 5-day opinion of an absent member, silence
  = agreement; unfavourable report blocks the alvará; notification within 15 days), art. 12 (alvará within 15 days;
  tacit approval), art. 13 (alvará contents; 30 days to communicate changes), art. 14 (inspection request 30 days
  before three years from the previous request), art. 20 (police report sent within 48 hours), art. 21 (coima
  frames; attempt halves both limits), art. 22 (accessory sanctions; two-year cap except cassação).
* DL 163/2006 [decreto] art. 2 (scope), art. 9 (adaptation deadlines 10 / 5 years; exemption), art. 18 (coimas,
  negligence maxima, 50 / 50 allocation), art. 19 (accessory sanctions, two-year cap), art. 22 (annual report by
  30 March), art. 23 (gradual application to dwellings: 12,5 % a year, minimum one dwelling, all from year 8).

## Triaged
DLR 9/2012/A art. 24 (reference-only: procedure and coima measure under DL 433/82).

## Modelling choices and readings
* Money in cents, rates in milli-percent (`Law.Common`); fee percentages are kept exact (`Cents × Rate`, units of
  10⁻⁵ cent); the portaria says nothing about rounding.
* "N dias" are calendar days counted from the day after the trigger (`Date.addDays`); "N dias úteis" use
  `addWorkingDays`, which skips Saturdays, Sundays and the holidays given as a parameter. "N anos" / "N meses" use
  `addMonths` (day clamped to the end of a shorter month). "até N dias anteriores a X" is the date X minus N days.
* Where a working-day count is decisive between two parties (DLR 9/2012/A art. 7-A), the number of working days
  elapsed is an input, so the holiday calendar does not have to be modelled.
* DL 163/2006 entry into force (art. 26, read from the DB): six months after publication on 2006-08-08, i.e.
  2007-02-08. Art. 23 "N.º ano subsequente" is the N-th year counted from that date.
* DL 163/2006 art. 2 n.º 2 q), r) "ultrapasse 150 m2" is strict; n.º 3 "pelo menos 50 %" is inclusive.
* DL 163/2006 art. 23 "pelo menos" 12,5 % · k of the dwellings is rounded up, with the minimum of one dwelling.
* DL 309/2002 art. 21 n.º 2: negligence is punishable with the same frame (no reduction is stated; only the attempt
  is halved by n.º 3).
* Portaria 218/2020 art. 5: entry into force of Portaria 218/2020 (its art. 8: day after publication on 2020-09-16)
  and of Portaria 162/2020 (its art. 7: 2020-07-01) were read from the DB.

## Findings
* Portaria 403-B/2015 art. 18 n.º 3: «não pode ser inferior ao montante da taxa mínima por lote
  fixada no artigo 17.º». Art. 17 set 7,50 € until Portaria 173/2020 art. 2 revoked it (in force
  2020-07-18); art. 18 did not change, so only since that date does the reference point to a revoked
  article. The act does not say what follows: no floor, or the 7,50 € by static reference. The two
  give different fees for every small lot (`floor_readings_differ`,
  `floor_dead_under_dynamic_reading`). Portaria 173/2020 is not in the DB, so it was not possible to
  see if it has a transitional rule.
* DL 163/2006 art. 9 n.ºs 1-2: «anterior a 22 de Agosto de 1997» / «posterior a 22 de Agosto de
  1997». A building whose construction started on 22 August 1997 itself falls under neither number,
  so it has no adaptation deadline and art. 9 n.º 4 never sanctions it
  (`adaptation_gap_on_1997_08_22`). Both "anterior" and "posterior" exclude the day itself; n.º 3
  only closes the gap if the building conforms to DL 123/97 (not in the DB).

## Notes (not findings)
* Portaria 403-B/2015 art. 19 n.º 5 still lists art. 17 in "artigos ... 10.º a 17.º"; the revoked article simply
  contributes no service. Art. 9 (special-interest goldsmith work) is not in that list, so it bears no urgency
  surcharge; art. 16 n.º 2 likewise excludes art. 9 from the 70 % export rate. Both are choices, modelled as such.
* Portaria 403-B/2015 art. 21-A uses the CPI variation as is: a negative variation lowers the fees
  (`negative_inflation_lowers_fee`); the text sets no floor.
* DLR 9/2012/A art. 7-A n.º 11 speaks of requests «não apresentados no prazo a que se refere o n.º 2», but the filing
  deadline is in n.º 1 (n.º 2 is the authority's 10-day silence period). Read as n.º 1; the exception's conditions
  (justified case, no deposit) are unaffected.
* DL 309/2002 art. 11 n.º 5 with art. 12 n.º 2: an unfavourable inspection that is not notified within 15 days ends in
  tacit approval (`unnotified_unfavourable_is_tacitly_approved`); the text says so expressly.
* DL 309/2002 art. 21 n.º 4 and DL 163/2006 art. 18 n.º 2 (negligence maximum 22 445,91 € = half of 44 891,81 €
  rounded up) are consistent (`negligence_max_is_half_rounded_up`).
* Portaria 218/2020 art. 5 is a spent transitional rule (effects end 2020-12-31); formalized as stated.

## Left out
The base fee tables of Portaria 403-B/2015 arts. 6-10 (the fee functions take the base fee as input); the content
of the CCIR and of the technical accessibility norms; the procedure of DL 433/82.
-/

namespace Law.Acts.Varios.P1830

open Law

/-! ## Calendar helpers -/

/-- Add `k` calendar months, clamping the day to the last day of the target month. -/
def addMonths (t : Date) (k : Nat) : Date :=
  let idx := t.m - 1 + k
  let y := t.y + idx / 12
  let m := idx % 12 + 1
  ⟨y, m, Nat.min t.d (Date.daysInMonth y m)⟩

/-- `k` calendar days before `t`. -/
def subDays (t : Date) (k : Nat) : Date := Date.ofDays (t.toDays - k)

/-- Saturday (5) and Sunday (6) are not working days; `hol` lists further holidays. -/
def isWorkingDay (hol : Date → Bool) (t : Date) : Bool := t.weekday < 5 && !hol t

/-- First working day on or after `t` (searching at most `fuel` days). -/
def skipToWorking (hol : Date → Bool) (t : Date) : Nat → Date
  | 0 => t
  | f + 1 => if isWorkingDay hol t then t else skipToWorking hol (t.addDays 1) f

/-- Last day of a period of `k` working days counted from the day after `t`. -/
def addWorkingDays (hol : Date → Bool) (t : Date) : Nat → Date
  | 0 => t
  | k + 1 => addWorkingDays hol (skipToWorking hol (t.addDays 1) 31) k

/-- No holidays. -/
def noHolidays : Date → Bool := fun _ => false

/-- An act is timely when it is not after the last day of the period. -/
def timely (last act : Date) : Bool := decide (act ≤ last)

-- 2026-12-16 is a Wednesday: 10 working days end on Wednesday 2026-12-30 (no holidays).
example : addWorkingDays noHolidays ⟨2026, 12, 16⟩ 10 = ⟨2026, 12, 30⟩ := by decide +kernel

/-! ## Portaria 403-B/2015: contrastaria fees -/

/-- Base fee articles of the portaria (their tables are not modelled: the base fee is an input). -/
inductive FeeArticle | art6 | art7 | art8 | art9 | art10
  deriving Repr, DecidableEq

/-- Source: Portaria 403-B/2015 [corpo] art. 16 n.º 1-2 (vigor 1900-01-01). Rate (milli-percent) applied to the
base fee for imported articles and articles for export: 100 %, except 70 % for export with fineness guaranteed by a
simple certificate of the contrastaria, which n.º 2 grants only for the fees of arts. 6, 7, 8 and 10. -/
def importExportRate (art : FeeArticle) (exportBySimpleCertificate : Bool) : Rate :=
  if exportBySimpleCertificate && art != .art9 then 70000 else 100000

/-- Source: Portaria 403-B/2015 [corpo] art. 16 n.º 1-2 (vigor 1900-01-01). Fee (exact, 10⁻⁵ cent). -/
def importExportFee (art : FeeArticle) (exportBySimpleCertificate : Bool) (base : Cents) : Int :=
  scaled base (importExportRate art exportBySimpleCertificate)

/-- Source: Portaria 403-B/2015 [corpo] art. 17 (vigor 2020-07-18). Minimum fee per lot, 7,50 €, in the text revoked
by Portaria 173/2020 art. 2 (in force 2020-07-18); kept only for the static-reference reading of art. 18 n.º 3. -/
def revokedMinimumPerLot : Cents := 750

/-- Source: Portaria 403-B/2015 [corpo] art. 18 n.º 1-2 (vigor 1900-01-01). Return cases. -/
inductive ReturnCase
  | intact        -- n.º 1 a): returned intact (RJOC arts. 73, 74, 81-84, 86)
  | destroyed     -- n.º 1 b): returned destroyed
  | intactArt78   -- n.º 2: returned intact for failing the art. 78 RJOC requirements
  deriving Repr, DecidableEq

/-- Source: Portaria 403-B/2015 [corpo] art. 18 n.º 1-2 (vigor 1900-01-01). Share of the applicable art. 6-10 fee. -/
def returnRate : ReturnCase → Rate
  | .intact => 50000
  | .destroyed => 60000
  | .intactArt78 => 50000

/-- Source: Portaria 403-B/2015 [corpo] art. 18 n.º 3 (vigor 1900-01-01). Readings of the floor «taxa mínima por lote
fixada no artigo 17.º» after art. 17 was revoked. -/
inductive FloorReading
  | dynamic   -- the reference follows art. 17, which no longer fixes any amount: no floor
  | static    -- the reference keeps the 7,50 € of the revoked text
  deriving Repr, DecidableEq

/-- Source: Portaria 403-B/2015 [corpo] art. 18 n.º 3 (vigor 1900-01-01). Floor in 10⁻⁵ cent under each reading. -/
def returnFloor : FloorReading → Int
  | .dynamic => 0
  | .static => scaled revokedMinimumPerLot 100000

/-- Source: Portaria 403-B/2015 [corpo] art. 18 n.º 1-3 (vigor 1900-01-01). Fee for a returned lot (exact, 10⁻⁵ cent):
the case share of the base fee, never below the floor. -/
def returnFee (rd : FloorReading) (c : ReturnCase) (base : Cents) : Int :=
  max (scaled base (returnRate c)) (returnFloor rd)

/-- Finding: for every lot whose base fee is below 12,50 €, the two readings of art. 18 n.º 3 in the
text in force since 2020-07-18 give different fees. -/
theorem floor_readings_differ (c : ReturnCase) (base : Cents) (h0 : 0 ≤ base) (h : base < 1250) :
    returnFee .dynamic c base < returnFee .static c base := by
  unfold Cents at *
  cases c <;> simp only [returnFee, returnFloor, returnRate, scaled, revokedMinimumPerLot, Int.max_def] <;>
    split <;> omega

/-- Under the dynamic reading, n.º 3 no longer changes the fee since the revocation of art. 17. -/
theorem floor_dead_under_dynamic_reading (c : ReturnCase) (base : Cents) (h0 : 0 ≤ base) :
    returnFee .dynamic c base = scaled base (returnRate c) := by
  unfold Cents at *
  cases c <;> simp only [returnFee, returnFloor, returnRate, scaled, Int.max_def] <;> split <;> omega

/-- Returning a destroyed lot never costs less than returning it intact. -/
theorem destroyed_not_cheaper (rd : FloorReading) (base : Cents) (h0 : 0 ≤ base) :
    returnFee rd .intact base ≤ returnFee rd .destroyed base := by
  unfold Cents at *
  cases rd <;> simp only [returnFee, returnFloor, returnRate, scaled, revokedMinimumPerLot, Int.max_def] <;>
    split <;> split <;> omega

/-- Source: Portaria 403-B/2015 [corpo] art. 19 n.º 1 (vigor 1900-01-01). Delivery regimes. -/
inductive Delivery | normal | urgent | veryUrgent | express
  deriving Repr, DecidableEq

/-- Source: Portaria 403-B/2015 [corpo] art. 19 n.º 1 (vigor 1900-01-01). Maximum delivery term in working days. -/
def deliveryWorkingDays : Delivery → Nat
  | .normal => 10
  | .urgent => 3
  | .veryUrgent => 2
  | .express => 1

/-- Source: Portaria 403-B/2015 [corpo] art. 19 n.º 1, n.º 3-4 (vigor 1900-01-01). Last delivery day: working days
from the delivery of the articles, excluding days spent on additional services (packing, unpacking); an urgency term
may be redefined (`redefinedDays`) when complementary analyses of the lot's homogeneity are needed. -/
def deliveryDeadline (hol : Date → Bool) (handedIn : Date) (r : Delivery) (extraServiceDays : Nat)
    (complementaryAnalyses : Bool) (redefinedDays : Nat) : Date :=
  let base := if complementaryAnalyses && r != .normal then redefinedDays else deliveryWorkingDays r
  addWorkingDays hol handedIn (base + extraServiceDays)

/-- Source: Portaria 403-B/2015 [corpo] art. 19 n.º 2 (vigor 1900-01-01). The contrastaria may refuse an urgency
regime (never the normal one) when, given the workload at hand-in and / or the quantity, it cannot meet the term. -/
def mayRefuse (r : Delivery) (lacksCapacity : Bool) : Bool := r != .normal && lacksCapacity

/-- Source: Portaria 403-B/2015 [corpo] art. 19 n.º 5 (vigor 1900-01-01). Urgency surcharge rate on the fees of arts.
6-8 and 10-17 (art. 9 is not listed). -/
def urgencyRate (r : Delivery) (art9 : Bool) : Rate :=
  if art9 then 0 else
  match r with
  | .normal => 0
  | .urgent => 30000
  | .veryUrgent => 60000
  | .express => 90000

/-- Source: Portaria 403-B/2015 [corpo] art. 19 n.º 5 (vigor 1900-01-01). Fee plus urgency surcharge (10⁻⁵ cent). -/
def feeWithUrgency (r : Delivery) (art9 : Bool) (base : Cents) : Int :=
  scaled base 100000 + scaled base (urgencyRate r art9)

/-- Faster service never costs less, and the surcharge is below the base fee. -/
theorem urgency_monotone (base : Cents) (h0 : 0 ≤ base) :
    feeWithUrgency .normal false base ≤ feeWithUrgency .urgent false base ∧
    feeWithUrgency .urgent false base ≤ feeWithUrgency .veryUrgent false base ∧
    feeWithUrgency .veryUrgent false base ≤ feeWithUrgency .express false base ∧
    feeWithUrgency .express false base < 2 * scaled base 100000 + 1 := by
  unfold Cents at *
  simp only [feeWithUrgency, urgencyRate, scaled, Bool.false_eq_true, if_false]; omega

/-- Source: Portaria 403-B/2015 [corpo] art. 21-A n.º 1 (vigor 2020-07-18). Annual update by the national CPI
variation without housing (milli-percent, may be negative), exact in 10⁻⁵ cent. -/
def updatedFee (fee : Cents) (cpi : Rate) : Int := scaled fee 100000 + scaled fee cpi

/-- Source: Portaria 403-B/2015 [corpo] art. 21-A n.º 2 (vigor 2020-07-18). First update in 2021 on the 2020 index;
an update in year `y` uses the index of `y - 1`. -/
def updateApplies (y : Nat) : Bool := decide (2021 ≤ y)

/-- Source: Portaria 403-B/2015 [corpo] art. 21-A n.º 2 (vigor 2020-07-18). Index year for the update of year `y`. -/
def indexYear (y : Nat) : Nat := y - 1

theorem negative_inflation_lowers_fee (fee : Cents) (cpi : Rate) (hf : 0 < fee) (hc : cpi < 0) :
    updatedFee fee cpi < scaled fee 100000 := by
  unfold Cents Rate at *
  unfold updatedFee scaled
  have : fee * cpi < 0 := Int.mul_neg_of_pos_of_neg hf hc
  omega

/-! ## Portaria 218/2020 [decreto] art. 5 -/

/-- Source: Portaria 218/2020 [decreto] art. 8 (vigor 1900-01-01). Enters into force the day after publication
(2020-09-16). -/
def p218_entry : Date := ⟨2020, 9, 17⟩

/-- Source: Portaria 162/2020 [decreto] art. 7 (vigor 1900-01-01). Enters into force on 1 July 2020. -/
def p162_entry : Date := ⟨2020, 7, 1⟩

/-- Source: Portaria 218/2020 [decreto] art. 5 n.º 1-2 (vigor 1900-01-01). End of effects of the transitional rules. -/
def p218_limit : Date := ⟨2020, 12, 31⟩

/-- Source: Portaria 218/2020 [decreto] art. 5 n.º 1 (vigor 1900-01-01). Extension of a project of the art. 1 n.º 1
measure of Portaria 82-C/2020 started before the entry into force: by 1, 2 or 3 months, on request to the IEFP, with
effects at most to 2020-12-31. Returns the new end date, or `none` if the extension is not available. -/
def p218_extension (started currentEnd : Date) (months : Nat) (requestedToIEFP : Bool) : Option Date :=
  if requestedToIEFP && started < p218_entry && 1 ≤ months && months ≤ 3 then
    let e := addMonths currentEnd months
    some (if e ≤ p218_limit then e else p218_limit)
  else none

/-- Source: Portaria 218/2020 [decreto] art. 5 n.º 2 (vigor 1900-01-01). End of the extraordinary regime of art. 1
n.º 2 of Portaria 82-C/2020: six months at most, never after 2020-12-31; for CEI / CEI+ projects started before
2020-07-01 the project duration under Portaria 128/2009 (`ceiEnd`, an input) prevails. -/
def p218_extraordinaryEnd (start : Date) (ceiProject : Bool) (ceiEnd : Date) : Date :=
  if ceiProject && start < ⟨2020, 7, 1⟩ then ceiEnd
  else
    let e := addMonths start 6
    if e ≤ p218_limit then e else p218_limit

/-- Source: Portaria 218/2020 [decreto] art. 5 n.º 3 (vigor 1900-01-01). The 20 working days of art. 5-A n.º 1 of
Portaria 82-C/2020 apply unless the project was concluded before Portaria 162/2020 entered into force. -/
def p218_twentyDayTermApplies (concluded : Date) : Bool := !(decide (concluded < p162_entry))

theorem p218_extension_capped (s e : Date) (k : Nat) (r : Bool) (d : Date)
    (h : p218_extension s e k r = some d) : d ≤ p218_limit := by
  unfold p218_extension at h
  split at h
  · simp only [Option.some.injEq] at h
    subst h
    split
    · assumption
    · show p218_limit.key ≤ p218_limit.key; omega
  · cases h

/-! ## DLR 9/2012/A: CCIR (Azores) -/

/-- Source: DLR 9/2012/A [decreto] art. 7 n.º 1, 4, 5 (vigor 2020-07-16). The CCIR may be issued only with the
mandatory, binding and favourable prior opinion of the competent regional department, and with the licence or
authorisation when specific legislation requires one. -/
def ccirIssuable (favourableOpinion licenceRequired licenceGranted : Bool) : Bool :=
  favourableOpinion && (!licenceRequired || licenceGranted)

/-- Source: DLR 9/2012/A [decreto] art. 7 n.º 1 (vigor 2020-07-16). Access, keeping or transfer of natural resources
for scientific / technological ends needs a CCIR. -/
def accessLawful (holdsCcir : Bool) : Bool := holdsCcir

/-- Source: DLR 9/2012/A [decreto] art. 7 n.º 8 (vigor 2020-07-16). Validity: 10 years (`addMonths` of 120). -/
def ccirExpiry (issued : Date) : Date := addMonths issued 120

/-- Source: DLR 9/2012/A [decreto] art. 7 n.º 8-9 (vigor 2020-07-16). A CCIR is valid on `d` when not expired and
in conformity with the applicable rules. -/
def ccirValid (issued d : Date) (conforms : Bool) : Bool := decide (d < ccirExpiry issued) && conforms

/-- Source: DLR 9/2012/A [decreto] art. 7-A n.º 1 (vigor 2020-07-16). Last day to request renewal: 30 days before
expiry. -/
def renewalRequestDeadline (expiry : Date) : Date := subDays expiry 30

/-- Source: DLR 9/2012/A [decreto] art. 7-A n.º 2-4, 11 (vigor 2020-07-16). State of a renewal request.
`wdSilent` counts the working days from filing without any reaction of the department. -/
inductive RenewalOutcome
  | tacitlyRenewed      -- n.º 2: 10 working days of silence, renewed for 10 years
  | pending             -- within the 10 working days, or awaiting clarifications / decision
  | decidedLate         -- n.º 4: decision after clarifications beyond 10 working days
  | notAdmitted         -- request after the n.º 1 deadline, n.º 11 exception not granted
  deriving Repr, DecidableEq

/-- Source: DLR 9/2012/A [decreto] art. 7-A n.º 1-4, 11 (vigor 2020-07-16). Outcome of a request filed on `filed`
for a CCIR expiring on `expiry`. `clarificationAskedWithin10` is the n.º 3 request (within 10 working days of
filing); `wdSinceClarifications` counts working days since the clarifications were given. The n.º 11 exception
(justified case, no samples deposited, accepted by the issuer) admits a late request. -/
def renewalOutcome (filed expiry : Date) (wdSilent : Nat) (clarificationAskedWithin10 : Bool)
    (wdSinceClarifications : Option Nat) (justified noDeposit issuerAccepts : Bool) : RenewalOutcome :=
  if !(timely (renewalRequestDeadline expiry) filed) && !(justified && noDeposit && issuerAccepts) then
    .notAdmitted
  else if clarificationAskedWithin10 then
    match wdSinceClarifications with
    | some w => if w > 10 then .decidedLate else .pending
    | none => .pending
  else if wdSilent ≥ 10 then .tacitlyRenewed else .pending

/-- Source: DLR 9/2012/A [decreto] art. 7-A n.º 2 (vigor 2020-07-16). A tacit renewal runs for a new 10-year period. -/
def tacitRenewalExpiry (oldExpiry : Date) : Date := addMonths oldExpiry 120

/-- Source: DLR 9/2012/A [decreto] art. 7-A n.º 5 (vigor 2020-07-16). Without a renewal request the CCIR reverts to
the RAA. -/
def revertsToRAA (renewalRequested : Bool) : Bool := !renewalRequested

/-- Source: DLR 9/2012/A [decreto] art. 7-A n.º 6-9 (vigor 2020-07-16). The RAA may transfer an expired,
non-renewed CCIR to third parties only when a sample was deposited and the head of department decided so, after
notifying the former holder (within 20 days of identifying the interest) and once 20 days pass without exercise of
the preference right. -/
def raaMayTransfer (expiredNotRenewed sampleDeposited headDecided : Bool)
    (interestIdentified notified transferDate : Date) (preferenceExercised : Bool) : Bool :=
  expiredNotRenewed && sampleDeposited && headDecided &&
  timely (interestIdentified.addDays 20) notified &&
  !preferenceExercised && decide (notified.addDays 20 < transferDate)

/-- A timely request with no reaction for 10 working days is always renewed tacitly. -/
theorem silence_renews (f e : Date) (w : Nat) (o : Option Nat) (j n i : Bool)
    (ht : timely (renewalRequestDeadline e) f = true) (hw : 10 ≤ w) :
    renewalOutcome f e w false o j n i = .tacitlyRenewed := by
  simp [renewalOutcome, ht]; omega

/-- Source: DLR 9/2012/A [decreto] art. 11 n.º 1 (vigor 2020-07-16). Sampling only by a CCIR holder, on its terms. -/
def samplingAllowed (holdsCcir withinCcirTerms : Bool) : Bool := holdsCcir && withinCcirTerms

/-- Source: DLR 9/2012/A [decreto] art. 11 n.º 2 (vigor 2020-07-16). A sampling report is due when requested or
required by applicable law, at most 30 days after the sampling. -/
def samplingReportDue (requested requiredByLaw : Bool) : Bool := requested || requiredByLaw

/-- Source: DLR 9/2012/A [decreto] art. 11 n.º 2 (vigor 2020-07-16). Last day for the report. -/
def samplingReportDeadline (sampled : Date) : Date := sampled.addDays 30

/-- Source: DLR 9/2012/A [decreto] art. 11 n.º 5 (vigor 2020-07-16). Deposit of a sample is owed once the department
notifies the holder (when the RAA is interested). -/
def depositOwed (raaInterested notified : Bool) : Bool := raaInterested && notified

/-- Source: DLR 9/2012/A [decreto] art. 14-A n.º 2 (vigor 2020-07-16). Requirements for registering a collection. -/
structure CollectionPractice where
  standardExchangeProcedures : Bool   -- a)
  suppliesOnlyWithDocumentation : Bool -- b)
  keepsSupplyRecords : Bool           -- c)
  uniqueIdentifiers : Bool            -- d) "sempre que possível"
  identifiersPossible : Bool
  trackingTools : Bool                -- e)
  deriving Repr, DecidableEq

/-- Source: DLR 9/2012/A [decreto] art. 14-A n.º 2-3, 7 (vigor 2020-07-16). All requirements are cumulative (unique
identifiers only where possible); a registered collection that fails them gets corrective measures. -/
def collectionRegistrable (p : CollectionPractice) : Bool :=
  p.standardExchangeProcedures && p.suppliesOnlyWithDocumentation && p.keepsSupplyRecords &&
  (p.uniqueIdentifiers || !p.identifiersPossible) && p.trackingTools

/-- Source: DLR 9/2012/A [decreto] art. 14-A n.º 5 (vigor 2020-07-16). Changes to submitted information are notified
within 10 working days. -/
def collectionChangeDeadline (hol : Date → Bool) (changed : Date) : Date := addWorkingDays hol changed 10

/-- Source: DLR 9/2012/A [decreto] art. 20-D n.º 4 (vigor 2020-07-16). Control records are kept five years; the
authority may discard a record on `d` only after that period. -/
def controlRecordMayBeDiscarded (recorded d : Date) : Bool := decide (addMonths recorded 60 < d)

/-- Source: DLR 9/2012/A [decreto] art. 20-D n.º 1-2 (vigor 2020-07-16). Corrective measures are notified when the
control detects deficiencies. -/
def correctiveNotificationDue (deficienciesFound : Bool) : Bool := deficienciesFound

/-! ## DL 309/2002: licensing of entertainment venues -/

/-- Source: DL 309/2002 [corpo] art. 11 n.º 1 (vigor 2012-08-30). The inspection is held within 30 days of the
request of art. 10 n.º 5. -/
def inspectionDeadline (request : Date) : Date := request.addDays 30

/-- Source: DL 309/2002 [corpo] art. 11 n.º 2 b)-c) (vigor 2012-08-30). Firefighters' (and health authority's)
representatives are convened at least eight days ahead. -/
def convocationTimely (convened inspection : Date) : Bool := decide (convened.addDays 8 ≤ inspection)

/-- Source: DL 309/2002 [corpo] art. 11 n.º 3 (vigor 2012-08-30). An absent member's opinion is due within five
days; silence counts as agreement. `opinion` is `none` when nothing arrived in time. -/
def absentMemberAgrees (opinion : Option Bool) : Bool := opinion.getD true

/-- Source: DL 309/2002 [corpo] art. 11 n.º 3 (vigor 2012-08-30). Last day for the absent member's opinion. -/
def absentOpinionDeadline (inspection : Date) : Date := inspection.addDays 5

/-- Source: DL 309/2002 [corpo] art. 11 n.º 5 (vigor 2012-08-30). The alvará may be issued only when the report and
every reasoned vote are favourable, or the causes were removed. -/
def alvaraIssuable (reportFavourable anyUnfavourableVote causesRemoved : Bool) : Bool :=
  (reportFavourable && !anyUnfavourableVote) || causesRemoved

/-- Source: DL 309/2002 [corpo] art. 11 n.º 5 (vigor 2012-08-30). The unfavourable result is notified within 15 days
of the inspection. -/
def unfavourableNoticeDeadline (inspection : Date) : Date := inspection.addDays 15

/-- Source: DL 309/2002 [corpo] art. 12 n.º 1 (vigor 2012-08-30). The alvará is issued within 15 days of the
inspection, or of the end of the period for holding it when none was held. -/
def alvaraDeadline (request : Date) (inspection : Option Date) : Date :=
  match inspection with
  | some i => i.addDays 15
  | none => (inspectionDeadline request).addDays 15

/-- Source: DL 309/2002 [corpo] art. 11 n.º 5, art. 12 n.º 2 (vigor 2012-08-30). Tacit approval on `today`: the alvará
was not issued in time, or an unfavourable result was not notified within 15 days. -/
def tacitApproval (request today : Date) (inspection : Option Date) (unfavourable : Bool)
    (alvaraIssued noticeSent : Option Date) : Bool :=
  let lateAlvara := alvaraIssued.isNone && decide (alvaraDeadline request inspection < today)
  let missingNotice := match inspection with
    | some i => unfavourable && noticeSent.isNone && decide (unfavourableNoticeDeadline i < today)
    | none => false
  if unfavourable then missingNotice else lateAlvara

/-- If nothing at all happens, the request is tacitly approved 15 days after the end of the 30-day inspection
period (45 days after the request). -/
theorem tacit_after_45_days (r t : Date) (h : (inspectionDeadline r).addDays 15 < t) :
    tacitApproval r t none false none none = true := by
  simp [tacitApproval, alvaraDeadline]; exact h

/-- An unfavourable inspection that is not notified within 15 days ends in tacit approval, although art. 11 n.º 5
forbids issuing the alvará. -/
theorem unnotified_unfavourable_is_tacitly_approved (r i t : Date) (h : unfavourableNoticeDeadline i < t) :
    tacitApproval r t (some i) true none none = true ∧ alvaraIssuable false true false = false := by
  constructor
  · simp [tacitApproval]; exact h
  · rfl

/-- Source: DL 309/2002 [corpo] art. 13 n.º 1 (vigor 1900-01-01). Contents of the alvará. -/
structure AlvaraContents where
  venueAndOperator : Bool
  ownerAndSafetyResponsible : Bool
  activities : Bool
  capacityPerActivity : Bool
  maxGamingEquipment : Bool
  deriving Repr, DecidableEq

/-- Source: DL 309/2002 [corpo] art. 13 n.º 1 (vigor 1900-01-01). Complete when all items are stated; the maximum
number of gaming / amusement equipment is needed only for gaming rooms. -/
def alvaraComplete (gamingRoom : Bool) (c : AlvaraContents) : Bool :=
  c.venueAndOperator && c.ownerAndSafetyResponsible && c.activities && c.capacityPerActivity &&
  (!gamingRoom || c.maxGamingEquipment)

/-- Source: DL 309/2002 [corpo] art. 13 n.º 2 (vigor 1900-01-01). Changes are communicated within 30 days. -/
def changeCommunicationDeadline (changed : Date) : Date := changed.addDays 30

/-- Source: DL 309/2002 [corpo] art. 14 n.º 4 (vigor 2012-08-30). The next inspection is requested at least 30 days
before three years from the previous request. -/
def nextInspectionRequestDeadline (previousRequest : Date) : Date := subDays (addMonths previousRequest 36) 30

/-- Source: DL 309/2002 [corpo] art. 20 n.º 2 (vigor 1900-01-01). Police / administrative reports reach the câmara
within 48 hours. -/
def reportForwardedInTime (hoursElapsed : Nat) : Bool := decide (hoursElapsed ≤ 48)

/-- Source: DL 309/2002 [corpo] art. 21 n.º 1 (vigor 2012-08-30). Offences. -/
inductive Offence309
  | arts9_10_14n4_17   -- a)
  | noInsurance        -- b)
  deriving Repr, DecidableEq

/-- Source: DL 309/2002 [corpo] art. 21 n.º 1-3 (vigor 2012-08-30). Coima frame (min, max) in cents; negligence uses the
same frame; attempt halves both limits (exact, so in half-cents: values doubled). Returned in half-cents. -/
def frame309 (o : Offence309) (legalPerson attempt : Bool) : Int × Int :=
  let mn : Int := match o with | .arts9_10_14n4_17 => 49880 | .noInsurance => 249399
  let mx : Int := if legalPerson then 4489181 else 374098
  if attempt then (mn, mx) else (2 * mn, 2 * mx)

theorem frame309_ordered (o : Offence309) (lp a : Bool) : (frame309 o lp a).1 ≤ (frame309 o lp a).2 := by
  cases o <;> cases lp <;> cases a <;> decide

/-- Source: DL 309/2002 [corpo] art. 22 n.º 1-2 (vigor 1900-01-01). Accessory sanctions. -/
inductive Sanction309 | interdiction | closure | revocation | equipmentBan | cassation | suspension
  deriving Repr, DecidableEq

/-- Source: DL 309/2002 [corpo] art. 22 n.º 2 (vigor 1900-01-01). Maximum duration in months from the decision:
24 for all but the cassação of the alvará, which has no stated maximum (`none`). -/
def sanction309MaxMonths : Sanction309 → Option Nat
  | .cassation => none
  | _ => some 24

/-- Source: DL 309/2002 [corpo] art. 22 n.º 3 (vigor 1900-01-01). On closure the alvará is seized for the duration of
the closure. -/
def alvaraSeized (s : Sanction309) : Bool := s == .closure

/-! ## DL 163/2006: accessibility -/

/-- Source: DL 163/2006 [decreto] art. 26 (vigor 1900-01-01). Publication on 2006-08-08; in force six months later. -/
def dl163_entry : Date := addMonths ⟨2006, 8, 8⟩ 6

/-- Source: DL 163/2006 [decreto] art. 2 n.º 1-3 (vigor 2019-11-15). Kinds of building / space. -/
inductive Building
  | publicAdministration          -- n.º 1
  | listedPublicUse               -- n.º 2 a)-p), s) (no area condition)
  | shop (publicAreaM2 : Nat)     -- n.º 2 q): ordinary shops
  | largeRetail                   -- n.º 2 q): hypermarkets, supermarkets, malls
  | hotelOrTouristic              -- n.º 2 r): except dispersed tourist houses / apartments
  | dispersedTouristUnit          -- n.º 2 r) exception
  | cafeOrBar (publicAreaM2 : Nat) -- n.º 2 r)
  | residential (housingShareMilli : Nat) -- n.º 3: share of area for housing and complementary uses, per mille
  | other

/-- Source: DL 163/2006 [decreto] art. 2 n.º 1-3 (vigor 2019-11-15). Whether the technical norms apply. -/
def inScope : Building → Bool
  | .publicAdministration => true
  | .listedPublicUse => true
  | .shop a => decide (a > 150)
  | .largeRetail => true
  | .hotelOrTouristic => true
  | .dispersedTouristUnit => false
  | .cafeOrBar a => decide (a > 150)
  | .residential s => decide (s ≥ 500)
  | .other => false

/-- The 150 m² threshold is strict; the 50 % housing share is inclusive. -/
theorem scope_thresholds :
    inScope (.shop 150) = false ∧ inScope (.shop 151) = true ∧
    inScope (.residential 500) = true ∧ inScope (.residential 499) = false := by decide

/-- Source: DL 163/2006 [decreto] art. 9 n.º 1-3 (vigor 1900-01-01). Adaptation deadline for a building of art. 2
n.ºs 1-2: 10 years from entry into force if construction started before 1997-08-22, five years if after; none when
it conforms to DL 123/97 (exempt) or when the start date is neither before nor after. -/
def adaptationDeadline (constructionStart : Date) (conformsDL123_97 : Bool) : Option Date :=
  if conformsDL123_97 then none
  else if constructionStart < ⟨1997, 8, 22⟩ then some (addMonths dl163_entry 120)
  else if ⟨1997, 8, 22⟩ < constructionStart then some (addMonths dl163_entry 60)
  else none

/-- Source: DL 163/2006 [decreto] art. 9 n.º 4 (vigor 1900-01-01). After the deadline, non-conformity is sanctioned
as for new buildings. -/
def adaptationSanctionable (constructionStart today : Date) (conformsDL123_97 conformsNow : Bool) : Bool :=
  match adaptationDeadline constructionStart conformsDL123_97 with
  | some d => decide (d < today) && !conformsNow
  | none => false

theorem adaptation_deadlines :
    adaptationDeadline ⟨1990, 1, 1⟩ false = some ⟨2017, 2, 8⟩ ∧
    adaptationDeadline ⟨2000, 1, 1⟩ false = some ⟨2012, 2, 8⟩ := by decide

/-- Finding: a building started on 22 August 1997 has no adaptation deadline and is never sanctioned under n.º 4. -/
theorem adaptation_gap_on_1997_08_22 (today : Date) (conformsNow : Bool) :
    adaptationDeadline ⟨1997, 8, 22⟩ false = none ∧
    adaptationSanctionable ⟨1997, 8, 22⟩ today false conformsNow = false := by
  have hlt : ¬ ((⟨1997, 8, 22⟩ : Date) < ⟨1997, 8, 22⟩) := by decide
  simp [adaptationSanctionable, adaptationDeadline, hlt]

/-- Source: DL 163/2006 [decreto] art. 18 n.º 1-2 (vigor 1900-01-01). Coima frame in cents (min, max). -/
def frame163 (legalPerson negligent : Bool) : Int × Int :=
  match legalPerson, negligent with
  | false, false => (25000, 374098)
  | false, true => (25000, 187049)
  | true, false => (50000, 4489181)
  | true, true => (50000, 2244591)

/-- The negligence maxima are half of the intentional maxima, rounded up to the cent; every frame is ordered. -/
theorem negligence_max_is_half_rounded_up (lp : Bool) :
    (frame163 lp true).2 = ((frame163 lp false).2 + 1) / 2 ∧
    (frame163 lp true).1 ≤ (frame163 lp true).2 := by
  cases lp <;> decide

/-- Source: DL 163/2006 [decreto] art. 18 n.º 4 (vigor 1900-01-01). Allocation of the coima proceeds: 50 % to the
disability-policy body (research), the rest to the body that brought the case. -/
def coimaAllocation (amount : Cents) : Cents × Cents := (amount / 2, amount - amount / 2)

theorem coimaAllocation_total (a : Cents) : (coimaAllocation a).1 + (coimaAllocation a).2 = a := by
  unfold Cents at *
  simp only [coimaAllocation]; omega

/-- Source: DL 163/2006 [decreto] art. 19 n.º 1, 3 (vigor 1900-01-01). Accessory sanctions for art. 16 offences, only
when the gravity justifies them; at most two years from the final decision. -/
def accessorySanctionEnd (finalDecision : Date) (gravityJustifies : Bool) : Option Date :=
  if gravityJustifies then some (addMonths finalDecision 24) else none

/-- Source: DL 163/2006 [decreto] art. 22 n.º 2 (vigor 1900-01-01). Municipal / IGF report due by 30 March of each year. -/
def annualReportDeadline (y : Nat) : Date := ⟨y, 3, 30⟩

/-- Source: DL 163/2006 [decreto] art. 23 n.º 1-2 (vigor 1900-01-01). Year index of a project submitted on `d`:
1 for the first year after entry into force, 2 for the second, …; 0 before entry into force. -/
def projectYear (d : Date) : Nat :=
  if d < dl163_entry then 0
  else
    let beforeAnniversary := d.m < dl163_entry.m || (d.m == dl163_entry.m && d.d < dl163_entry.d)
    let full := if beforeAnniversary then d.y - dl163_entry.y - 1 else d.y - dl163_entry.y
    full + 1

-- Year boundaries fall on the anniversary of the entry into force (2007-02-08).
example : dl163_entry = ⟨2007, 2, 8⟩ ∧ projectYear ⟨2007, 2, 8⟩ = 1 ∧ projectYear ⟨2008, 2, 7⟩ = 1 ∧
    projectYear ⟨2008, 2, 8⟩ = 2 ∧ projectYear ⟨2007, 2, 7⟩ = 0 := by decide

/-- Source: DL 163/2006 [decreto] art. 23 n.º 1-2 (vigor 1900-01-01). Minimum number of dwellings whose private areas
follow the norms, for a building of `n` dwellings submitted in year `k` (k ≥ 1): 12,5 % · k rounded up, all from
year 8 on, never fewer than one. -/
def minAccessibleDwellings (n k : Nat) : Nat :=
  if n = 0 then 0
  else if k ≥ 8 then n
  else max 1 ((n * k + 7) / 8)

/-- The requirement never decreases from one year to the next. -/
theorem minAccessible_monotone (n k : Nat) :
    minAccessibleDwellings n k ≤ minAccessibleDwellings n (k + 1) := by
  unfold minAccessibleDwellings
  split
  · omega
  · split
    · split <;> omega
    · split
      · have : (n * k + 7) / 8 ≤ n := by
          have : n * k ≤ n * 7 := Nat.mul_le_mul_left n (by omega)
          omega
        omega
      · have : n * k ≤ n * (k + 1) := Nat.mul_le_mul_left n (by omega)
        have : (n * k + 7) / 8 ≤ (n * (k + 1) + 7) / 8 := Nat.div_le_div_right (by omega)
        omega

/-- Year 8 continues the 12,5 % progression: 8 × 12,5 % is already every dwelling, so n.º 2 adds no cliff. -/
theorem year8_continues_progression (n : Nat) : (n * 8 + 7) / 8 = n := by omega

/-- The requirement never exceeds the dwellings in the building. -/
theorem minAccessible_le (n k : Nat) : minAccessibleDwellings n k ≤ n := by
  unfold minAccessibleDwellings
  split
  · omega
  · split
    · omega
    · have : n * k ≤ n * 7 := Nat.mul_le_mul_left n (by omega)
      omega

end Law.Acts.Varios.P1830
