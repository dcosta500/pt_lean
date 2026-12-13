import Law.Common

/-!
# DL 280/2007 (regime do património imobiliário público), batch 002

Ctx `corpo`, text as consolidated in the DRE snapshot. Unqualified "art." is of DL 280/2007.

## Formalized
* art. 110 n.os 2 to 4 (silence of the sectoral State bodies after 10 days; purpose-dependent valuation basis; the
  three-expert committee);
* art. 113 n.os 2 and 6 (four-year programme, communication to the Tribunal de Contas);
* art. 113-A (annual 30 March deadlines, semester reports, occupancy ratios gate, the three consequences of violation);
* art. 115 (report to the Assembleia da República: content and the 30-day deadline);
* art. 126 n.os 2 and 3 (early denunciation by a local authority: indemnity of up to 12 rents, 120 days to vacate);
* art. 127 (functional housing without title: notice of at most two years, eviction, regularisation);
* art. 129 (entry into force 30 days after publication).

## Modelling choices and readings
* Money in cents. "Dias" are calendar days. Periods "a contar de" start the day after the trigger; the n.º 2 period of
  art. 110 is modelled by the number of days elapsed since the notification (0 = same day), the answer being in time
  iff elapsed ≤ 10.
* Art. 110 n.º 2: an answer that arrives late is read as not preventing the deemed absence of encumbrances ("sem o
  que se entende ..."); the text does not say what happens to a late answer, and the deemed rule is the only
  consequence it states.
* Art. 110 n.º 4 follows n.º 3 (inventory valuations); both of its limbs (classified or non-market property; CIMI
  valuation justifiably inconclusive) are read as applying to inventory valuations. Whether the CIMI valuation is
  "justificadamente" inconclusive is a `Bool` input. The method for transaction valuations (n.º 1) is market value by
  the criteria of the portaria (the criteria are not in the text).
* Art. 113-A n.º 6: "implica" is read as all three consequences following together from any violation of n.os 1 to 5.
  The consequence b) concerns the property assigned to the defaulting body, c) the proceeds of operations.
* Art. 113-A n.º 1 c): "no final de cada semestre" is read as 30 June and 31 December of the calendar year.
* Art. 126 n.º 2: months of anticipation are an input (whole months from the end of the lease to the contractual term
  or renewal); the improvements compensation amount is not fixed by the text, so the unamortised amount is an input and
  the three legal conditions (authorised beforehand, not amortised, raised rental value) are Bools.
* Art. 127 n.º 1: the notice sets a period of at most two years (24 months), counted from the notification;
  eviction "nos termos do artigo 76.º" is the consequence once the period has run without restitution.
* Art. 129: "30 dias após a data da sua publicação" is read as the 30th day after the publication day.

## Findings
None.

## Left out
Art. 110 n.º 1 (purpose of the valuation, criteria defined elsewhere; only its consequence for the method is used),
art. 113 n.os 1, 3, 4, 5, 7, 8 (content, competence and powers of the programme, no decidable condition), art. 113-A
n.os 3 (ratios fixed by portaria, the ratio value is an input only through the n.º 4 gate) and 5 (counted in
objectives of another act), art. 126 n.os 1 and 4 (references to civil law and to the previous article).
-/

namespace Law.Acts.DL_280_2007.P002

open Law

/-- Add `k` months, clamping the day to the length of the target month. -/
def addMonths (d : Date) (k : Nat) : Date :=
  let t := d.y * 12 + (d.m - 1) + k
  let y := t / 12
  let m := t % 12 + 1
  ⟨y, m, min d.d (Date.daysInMonth y m)⟩

def addYears (d : Date) (k : Nat) : Date := addMonths d (12 * k)

/-! ## Art. 110 -/

/-- The sector bodies' answer on encumbrances arrived `elapsed` days after the notification (none: `none`). -/
def answeredInTime (elapsed : Option Nat) : Bool :=
  match elapsed with
  | some e => decide (e ≤ 10)
  | none => false

/-- Source: DL 280/2007 [corpo] art. 110 n.º 2 (vigor 1900-01-01). Encumbrances are deemed non-existent (now and in
the future) when the sector body did not give its binding information within 10 days of notification by the DGTF. -/
def encumbrancesDeemedAbsent (elapsed : Option Nat) : Bool := !answeredInTime elapsed

/-- Purpose of a valuation by the Direcção-Geral do Tesouro e Finanças. -/
inductive Purpose where
  | realEstateOperation  -- art. 110 n.º 1
  | inventory            -- art. 110 n.º 3
  deriving DecidableEq, Repr

/-- How the value is determined. -/
inductive Method where
  | marketValueByPortariaCriteria
  | cimiCriteria
  | threeExpertCommittee
  deriving DecidableEq, Repr

/-- Source: DL 280/2007 [corpo] art. 110 n.os 1, 3 and 4 (vigor 1900-01-01). Valuation method: market value by the
uniform criteria for real-estate operations; for inventory the CIMI criteria, unless the property is classified or
outside the real-estate market, or the CIMI valuation justifiably cannot fix the value, in which case a committee. -/
def valuationMethod (p : Purpose) (classified nonMarket cimiInconclusive : Bool) : Method :=
  match p with
  | .realEstateOperation => .marketValueByPortariaCriteria
  | .inventory =>
      if classified || nonMarket || cimiInconclusive then .threeExpertCommittee else .cimiCriteria

/-- Source: DL 280/2007 [corpo] art. 110 n.º 4 (vigor 1900-01-01). The committee is made up of three valuers
designated by the director-general (`designatedByDG`), and its report must justify the result at length. -/
def committeeValid (members : Nat) (designatedByDG reportFullyReasoned : Bool) : Bool :=
  members == 3 && designatedByDG && reportFullyReasoned

theorem art110_answer_day10_counts : answeredInTime (some 10) = true := by decide
theorem art110_answer_day11_late : encumbrancesDeemedAbsent (some 11) = true := by decide
theorem art110_no_answer_deemed_absent : encumbrancesDeemedAbsent none = true := by decide

/-- A timely answer is the only way to keep encumbrances alive. -/
theorem art110_deemed_absent_iff (e : Option Nat) :
    encumbrancesDeemedAbsent e = true ↔ ∀ k, e = some k → 10 < k := by
  cases e <;> simp [encumbrancesDeemedAbsent, answeredInTime]

/-- Only inventory valuations can use the CIMI criteria or a committee; operations always use market value. -/
theorem art110_operation_always_market (a b c : Bool) :
    valuationMethod .realEstateOperation a b c = .marketValueByPortariaCriteria := rfl

theorem art110_inventory_default_cimi :
    valuationMethod .inventory false false false = .cimiCriteria := rfl

/-! ## Art. 113 -/

/-- The programme in force on `t`: it starts on `start` and lasts four years. -/
def programmeEnd (start : Date) : Date := addYears start 4

/-- Source: DL 280/2007 [corpo] art. 113 n.º 2 (vigor 1900-01-01). The (State) property-management programme is
multi-annual and lasts four years from its start. -/
def programmeInForce (start t : Date) : Bool := decide (start ≤ t) && decide (t < programmeEnd start)

/-- Source: DL 280/2007 [corpo] art. 113 n.º 6 (vigor 1900-01-01). Non-compliance with the programme, and breach of the
duty to give information (n.º 5), are communicated to the Tribunal de Contas. -/
def mustCommunicateToTribunalContas (programmeNotComplied infoDutyBreached : Bool) : Bool :=
  programmeNotComplied || infoDutyBreached

/-- A programme and its successor starting at its end never overlap (and leave no gap). -/
theorem art113_successive_programmes_partition (s t : Date) :
    (programmeInForce s t || programmeInForce (programmeEnd s) t) = true ↔
      (programmeInForce s t = true ∨ programmeInForce (programmeEnd s) t = true) := by
  simp

theorem art113_no_overlap (s t : Date) :
    ¬ (programmeInForce s t = true ∧ programmeInForce (programmeEnd s) t = true) := by
  intro ⟨h1, h2⟩
  simp only [programmeInForce, Bool.and_eq_true, decide_eq_true_eq] at h1 h2
  have a : t.key < (programmeEnd s).key := h1.2
  have b : (programmeEnd s).key ≤ t.key := h2.1
  omega

theorem art113_example : programmeEnd ⟨2020, 1, 1⟩ = ⟨2024, 1, 1⟩ := by decide

/-! ## Art. 113-A -/

/-- 30 March of year `y`. -/
def march30 (y : Nat) : Date := ⟨y, 3, 30⟩

/-- Source: DL 280/2007 [corpo] art. 113-A n.º 1 a), b) and n.º 2 (vigor 2011-01-01). The annual submission (valuation
programme, data for registry regularisation, space-occupancy and conservation plans) is on time iff made by 30 March of
that year. -/
def annualSubmissionOnTime (year : Nat) (submitted : Date) : Bool := decide (submitted ≤ march30 year)

/-- Last day of the semester ending in `semester` (1 or 2) of year `y`: 30 June or 31 December. -/
def semesterEnd (y : Nat) (semester : Nat) : Date := if semester == 1 then ⟨y, 6, 30⟩ else ⟨y, 12, 31⟩

/-- Source: DL 280/2007 [corpo] art. 113-A n.º 1 c) (vigor 2011-01-01). The report to the DGTF on properties still to
regularise and those regularised is due at the end of each calendar semester: on time iff made by that date. -/
def semesterReportOnTime (y semester : Nat) (reported : Date) : Bool :=
  decide (reported ≤ semesterEnd y semester)

/-- Source: DL 280/2007 [corpo] art. 113-A n.º 4 (vigor 2011-01-01). An acquisition, assignment, lease or financial
lease process may be submitted for approval only if observance of the maximum occupancy ratios (fixed by portaria) is
assured. -/
def mayBeSubmittedForApproval (occupancyRatiosGuaranteed : Bool) : Bool := occupancyRatiosGuaranteed

/-- Consequences of a violation. -/
structure Violation113A where
  disciplinaryPenalties : Bool        -- a)
  noFundingForAssignedProperty : Bool -- b) Fundo de Reabilitação e Conservação Patrimonial
  noAllocationOfProceeds : Bool       -- c)
  deriving DecidableEq, Repr

/-- Source: DL 280/2007 [corpo] art. 113-A n.º 6 (vigor 2011-01-01). A violation of n.os 1 to 5 implies all three
consequences: disciplinary penalties, no admission of FRCP funding applications for the property of the defaulting
bodies, and no allocation of the proceeds of sale or encumbrance as otherwise provided. -/
def consequences (violated : Bool) : Violation113A :=
  { disciplinaryPenalties := violated, noFundingForAssignedProperty := violated, noAllocationOfProceeds := violated }

theorem art113A_consequences_cumulative (v : Bool) :
    (consequences v).disciplinaryPenalties = v ∧ (consequences v).noFundingForAssignedProperty = v ∧
      (consequences v).noAllocationOfProceeds = v := ⟨rfl, rfl, rfl⟩

theorem art113A_no_violation_none : consequences false = ⟨false, false, false⟩ := rfl

/-- 30 March and the semester ends are never in conflict: a submission on 30 March is in time, 31 March is not. -/
theorem art113A_cliff : annualSubmissionOnTime 2024 ⟨2024, 3, 30⟩ = true ∧
    annualSubmissionOnTime 2024 ⟨2024, 3, 31⟩ = false := by decide

/-! ## Art. 115 -/

/-- One property in the report to the Assembleia da República (n.º 2). -/
structure ReportEntry where
  identificationAndLocation : Bool  -- a)
  appraisalValue : Bool             -- b)
  transactionValue : Bool           -- c)
  contractingParties : Bool         -- d)

/-- Source: DL 280/2007 [corpo] art. 115 n.º 2 (vigor 1900-01-01). Each entry of the report must contain the four items
a) to d). -/
def entryComplete (e : ReportEntry) : Bool :=
  e.identificationAndLocation && e.appraisalValue && e.transactionValue && e.contractingParties

/-- Source: DL 280/2007 [corpo] art. 115 n.º 1 and 2 (vigor 1900-01-01). The report on acquisition, encumbrance and
disposal of State and public-institute private-domain property is complete iff every entry is. -/
def reportComplete (es : List ReportEntry) : Bool := es.all entryComplete

/-- Source: DL 280/2007 [corpo] art. 115 n.º 3 (vigor 1900-01-01). The report on civil year `y` is due within the 30 days
following the end of the year: the last day is 30 January of `y + 1`. -/
def reportDeadline (y : Nat) : Date := Date.addDays ⟨y, 12, 31⟩ 30

def reportOnTime (y : Nat) (presented : Date) : Bool := decide (⟨y, 12, 31⟩ < presented) && decide (presented ≤ reportDeadline y)

theorem art115_deadline_2024 : reportDeadline 2024 = ⟨2025, 1, 30⟩ := by decide
theorem art115_deadline_2023 : reportDeadline 2023 = ⟨2024, 1, 30⟩ := by decide

theorem art115_empty_report_complete : reportComplete [] = true := rfl

/-! ## Art. 126 -/

/-- Source: DL 280/2007 [corpo] art. 126 n.º 2 (vigor 1900-01-01). Indemnity of the tenant for early denunciation: one
monthly rent per month of anticipation, capped at 12 rents. -/
def denunciationIndemnity (monthlyRent : Cents) (monthsEarly : Nat) : Cents :=
  monthlyRent * ((min monthsEarly 12 : Nat) : Int)

/-- Source: DL 280/2007 [corpo] art. 126 n.º 2 (vigor 1900-01-01). The tenant is also compensated for improvements
authorised beforehand, not yet amortised, that raised the rental value; the amount `unamortised` is an input. -/
def improvementsCompensation (authorisedBeforehand raisedRentalValue : Bool) (unamortised : Cents) : Cents :=
  if authorisedBeforehand && raisedRentalValue then unamortised else 0

/-- Source: DL 280/2007 [corpo] art. 126 n.º 2 (vigor 1900-01-01). A local authority may denounce, without court action,
a lease (before its term or renewal) only when the property houses its services; the tenant is owed the two amounts. -/
def mayDenounceEarly (housesLocalAuthorityServices : Bool) : Bool := housesLocalAuthorityServices

def totalOwedToTenant (monthlyRent : Cents) (monthsEarly : Nat) (authorised raised : Bool) (unamortised : Cents) : Cents :=
  denunciationIndemnity monthlyRent monthsEarly + improvementsCompensation authorised raised unamortised

/-- Source: DL 280/2007 [corpo] art. 126 n.º 3 (vigor 1900-01-01). The tenant must vacate within 120 days of the
landlord's notification of the denunciation: last day to vacate. -/
def vacateDeadline (notified : Date) : Date := Date.addDays notified 120

/-- Source: DL 280/2007 [corpo] art. 126 n.º 3 (vigor 1900-01-01). If the property is still occupied after the 120 days,
immediate eviction, without court action, may be ordered by the competent municipal body. -/
def immediateEvictionAllowed (notified today : Date) (stillOccupied : Bool) : Bool :=
  stillOccupied && decide (vacateDeadline notified < today)

/-- The indemnity never exceeds twelve rents. -/
theorem art126_indemnity_cap (rent : Cents) (h : 0 ≤ rent) (m : Nat) :
    denunciationIndemnity rent m ≤ 12 * rent := by
  unfold denunciationIndemnity
  have : ((min m 12 : Nat) : Int) ≤ 12 := by omega
  have h2 := Int.mul_le_mul_of_nonneg_left this h
  rw [Int.mul_comm 12 rent]
  exact h2

/-- The indemnity does not increase beyond 12 months of anticipation. -/
theorem art126_indemnity_flat_after_12 (rent : Cents) (m : Nat) (h : 12 ≤ m) :
    denunciationIndemnity rent m = 12 * rent := by
  unfold denunciationIndemnity
  have : min m 12 = 12 := by omega
  rw [this]; simp [Int.mul_comm]

theorem art126_indemnity_monotone (rent : Cents) (h : 0 ≤ rent) (m n : Nat) (hmn : m ≤ n) :
    denunciationIndemnity rent m ≤ denunciationIndemnity rent n := by
  unfold denunciationIndemnity
  have : ((min m 12 : Nat) : Int) ≤ ((min n 12 : Nat) : Int) := by omega
  exact Int.mul_le_mul_of_nonneg_left this h

theorem art126_vacate_example : vacateDeadline ⟨2024, 1, 1⟩ = ⟨2024, 4, 30⟩ := by decide

/-! ## Art. 127 -/

/-- Source: DL 280/2007 [corpo] art. 127 n.º 1 (vigor 1900-01-01). The notice to return the functional housing may give
at most two years (24 months). -/
def noticePeriodValid (months : Nat) : Bool := decide (months ≤ 24)

/-- Source: DL 280/2007 [corpo] art. 127 n.º 1 and 2 (vigor 1900-01-01). Eviction under art. 76 of a title-less occupant
is available once the notified period (counted from the notification) has run without restitution, unless the occupation
was regularised under the general rules (n.º 2). -/
def evictionAvailable (notified today : Date) (months : Nat) (returned regularised : Bool) : Bool :=
  noticePeriodValid months && !returned && !regularised && decide (addMonths notified months < today)

theorem art127_regularised_no_eviction (n t : Date) (m : Nat) (r : Bool) :
    evictionAvailable n t m r true = false := by
  simp [evictionAvailable]

theorem art127_overlong_notice_invalid (n t : Date) (m : Nat) (h : 24 < m) (r g : Bool) :
    evictionAvailable n t m r g = false := by
  have : noticePeriodValid m = false := by simp [noticePeriodValid]; omega
  simp [evictionAvailable, this]

/-! ## Art. 129 -/

/-- Source: DL 280/2007 [corpo] art. 129 (vigor 1900-01-01). The decree-law enters into force 30 days after its
publication. -/
def entryIntoForce (published : Date) : Date := Date.addDays published 30

theorem art129_example : entryIntoForce ⟨2007, 8, 7⟩ = ⟨2007, 9, 6⟩ := by decide

end Law.Acts.DL_280_2007.P002
