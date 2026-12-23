import Law.Common
import Law.Prazos.Counting

/-!
# DL 280/2007 (regime do património imobiliário público), batch 002

Ctx `corpo`, text as consolidated in the DRE snapshot. Unqualified "art." is of DL 280/2007.

## Formalized
* art. 110 n.os 2 to 4 (silence of the sectoral State bodies after 10 days; purpose-dependent valuation basis; the
  three-expert committee);
* art. 113 n.os 2 and 6 (four-year programme, communication to the Tribunal de Contas);
* art. 113-A (annual 30 March deadlines, semester reports, the three consequences of violation);
* art. 115 (report to the Assembleia da República: content and the 30-day deadline);
* art. 126 n.os 2 and 3 (early denunciation by a local authority: indemnity of up to 12 rents, 120 days to vacate);
* art. 127 (functional housing without title: notice of at most two years, eviction,
  regularisation);
* art. 129 (entry into force 30 days after publication).

## Modelling choices and readings
* Money in cents. The last day of a period is a day number (`Date.toDays`), and "no prazo" is `≤`
  that day.
* Counting of periods. The law has no rule of its own.
  - The information of art. 110 n.º 2 is a step of the procedure of valuation: working days,
    `cpaEnd C false`, by CPA (DL 4/2015) art. 87 b), c) and f).
  - The report of art. 115 n.º 3 and the duties of the occupant (arts. 126 n.º 3 and 127 n.º 1) are
    outside a procedure: continuous days, or date to date, and an end on a Sunday or a holiday
    moves (`ccEnd`, `ccOpen`, CC arts. 279 b), c) and e) and 296).
  - 30 March and the ends of the semesters (art. 113-A n.os 1 and 2) are the last days to deliver to
    a service: on a day when it is closed, the end passes to the next working day (`roll C.opn`, CPA
    art. 87 f), CC arts. 279 e) and 296).
  - Two ends do not move: that of the 30 days of art. 129, which are the interval before the entry
    into force, and that of the four years of art. 113 n.º 2, which are the duration of the
    programme.
* Vigência. The powers of the DGTF over public real estate went to ESTAMO, S. A.: «São conferidos
  à ESTAMO, S. A., todos os poderes e competências anteriormente cometidos à DGTF em matéria de
  gestão integrada do património imobiliário do Estado e dos institutos públicos» (DL 60/2023 art.
  2 n.º 1). References to the DGTF and to its director-general (arts. 110 and 113-A and the field
  `designatedByDG`) are read as made to ESTAMO and to the president of its board (art. 19 n.º 1).
  The names below are those of the text of DL 280/2007.
* Art. 110 n.º 2: an answer that arrives late is read as not preventing the deemed absence of encumbrances ("sem o
  que se entende ..."); the text does not say what happens to a late answer, and the deemed rule is the only
  consequence it states.
* Art. 110 n.º 4 has two limbs. Only the second refers to n.º 3 («o resultado da avaliação efectuada
  nos termos do número anterior»), so it is about inventory valuations. The first («imóveis
  classificados ou [...] outros que não se integrem no mercado imobiliário») is read as covering any
  valuation: a property outside the market has no market value to find (`valuationMethod`). The
  other reading keeps both limbs in the inventory valuations (`valuationMethodInventoryOnly`).
  Whether the CIMI valuation is "justificadamente" inconclusive is a `Bool` input.
* Art. 113-A n.º 6: "implica" is read as all three consequences following together from any violation of n.os 1 to 5.
  The consequence b) concerns the property assigned to the defaulting body, c) the proceeds of operations.
* Art. 113-A n.º 1 c): "no final de cada semestre" is read as 30 June and 31 December of the calendar year.
* Art. 126 n.º 2: the months of anticipation, from the end of the lease to the contractual term or
  renewal, are an input. They are the complete months: a fraction gives no rent. The other reading
  of «uma renda por cada mês de antecipação» also counts the month begun. The improvements
  compensation amount is not fixed by the text, so the unamortised amount is an input and the three
  legal conditions (authorised beforehand, not amortised, raised rental value) are Bools.
* Art. 127 n.º 1: «no prazo máximo de dois anos» is read as the limit of the period that the notice
  gives to return the house, counted from the notification; the notice sets the last day. The other
  reading takes the two years as the time the authority has to notify. Eviction "nos termos do
  artigo 76.º" is the consequence once the period has run without restitution.
* Art. 129: "30 dias após a data da sua publicação" is read as the 30th day after the publication day.

## Findings
None.

## Left out
* Art. 110 n.º 1 (purpose of the valuation, criteria defined elsewhere; only its consequence for the
  method is used).
* Art. 113 n.os 1, 3, 4, 5, 7, 8 (content, competence and powers of the programme, no decidable
  condition).
* Art. 113-A n.º 1, scope (bodies «que não tenham a natureza, a forma e a designação de empresa,
  fundação ou associação pública») and d) (information for the inventory); n.os 3 and 4 (maximum
  occupancy ratios, fixed by portaria, without which a process may not be submitted for approval);
  n.º 5 (counted in objectives of another act).
* Art. 126 n.os 1 and 4 (references to civil law and to the previous article).
-/

namespace Law.Acts.DL_280_2007.P002

open Law
open Law.Prazos (Cal addMonths ccEnd ccOpen cpaEnd pt roll)

/-! ## Art. 110 -/

/-- Source: DL 280/2007 [corpo] art. 110 n.º 2 (vigor 1900-01-01); DL 4/2015 [anexo] art. 87 b), c)
and f) (vigor 1900-01-01). Last day of the 10 working days that the sector body has to answer from
the notification by the DGTF. -/
def ultimoDiaInformacao (C : Cal) (notificado : Date) : Nat := cpaEnd C false notificado.toDays 10

/-- Source: DL 280/2007 [corpo] art. 110 n.º 2 (vigor 1900-01-01). The sector body's answer on
encumbrances arrived in time (no answer: `none`). -/
def answeredInTime (C : Cal) (notificado : Date) (resposta : Option Date) : Bool :=
  resposta.any fun d => decide (d.toDays ≤ ultimoDiaInformacao C notificado)

/-- Source: DL 280/2007 [corpo] art. 110 n.º 2 (vigor 1900-01-01). Encumbrances are deemed
non-existent (now and in the future) on day `hoje` when the period has passed and the sector body
did not give its binding information in time. -/
def encumbrancesDeemedAbsent (C : Cal) (notificado : Date) (resposta : Option Date) (hoje : Date) :
    Bool :=
  decide (ultimoDiaInformacao C notificado < hoje.toDays) && !answeredInTime C notificado resposta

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

/-- Source: DL 280/2007 [corpo] art. 110 n.os 1, 3 and 4 (vigor 1900-01-01). Valuation method: a
committee if the property is classified or outside the real-estate market. For the others, market
value by the uniform criteria in real-estate operations; for the inventory, the CIMI criteria, or
the committee if they justifiably cannot fix the value. -/
def valuationMethod (p : Purpose) (classified nonMarket cimiInconclusive : Bool) : Method :=
  if classified || nonMarket then .threeExpertCommittee
  else match p with
    | .realEstateOperation => .marketValueByPortariaCriteria
    | .inventory => if cimiInconclusive then .threeExpertCommittee else .cimiCriteria

/-- Source: DL 280/2007 [corpo] art. 110 n.os 3 and 4 (vigor 1900-01-01). The other reading of
n.º 4: the committee exists only in the inventory valuations of n.º 3. -/
def valuationMethodInventoryOnly (p : Purpose) (classified nonMarket cimiInconclusive : Bool) :
    Method :=
  match p with
  | .realEstateOperation => .marketValueByPortariaCriteria
  | .inventory => valuationMethod .inventory classified nonMarket cimiInconclusive

/-- The sale of a classified property outside the market: a committee, or, in the other reading, the
market value of a property that has no market. -/
theorem art110_readings_differ :
    valuationMethod .realEstateOperation true true false = .threeExpertCommittee ∧
    valuationMethodInventoryOnly .realEstateOperation true true false =
      .marketValueByPortariaCriteria := by decide

/-- Source: DL 280/2007 [corpo] art. 110 n.º 4 (vigor 1900-01-01). The committee is made up of three valuers
designated by the director-general (`designatedByDG`), and its report must justify the result at length. -/
def committeeValid (members : Nat) (designatedByDG reportFullyReasoned : Bool) : Bool :=
  members == 3 && designatedByDG && reportFullyReasoned

/-- Notified on Monday 2026-03-02, the body may answer until 16 March; an answer of the 17th is too
late. Without an answer, the encumbrances are deemed absent from the 17th on and not on the 16th. -/
theorem art110_answer_last_day :
    let absent := encumbrancesDeemedAbsent pt ⟨2026, 3, 2⟩
    answeredInTime pt ⟨2026, 3, 2⟩ (some ⟨2026, 3, 16⟩) = true ∧
    absent (some ⟨2026, 3, 16⟩) ⟨2026, 3, 18⟩ = false ∧
    absent (some ⟨2026, 3, 17⟩) ⟨2026, 3, 18⟩ = true ∧
    absent none ⟨2026, 3, 16⟩ = false ∧ absent none ⟨2026, 3, 17⟩ = true := by decide +kernel

/-- Once the period has passed, a timely answer is the only way to keep encumbrances alive. -/
theorem art110_deemed_absent_iff (C : Cal) (n : Date) (resposta : Option Date) (hoje : Date) :
    encumbrancesDeemedAbsent C n resposta hoje = true ↔
      ultimoDiaInformacao C n < hoje.toDays ∧
        ∀ d, resposta = some d → ultimoDiaInformacao C n < d.toDays := by
  cases resposta <;> simp [encumbrancesDeemedAbsent, answeredInTime]

/-- An operation on a property that is not classified and is in the market uses its market value. -/
theorem art110_operation_market (cimiInconclusive : Bool) :
    valuationMethod .realEstateOperation false false cimiInconclusive =
      .marketValueByPortariaCriteria := rfl

theorem art110_inventory_default_cimi :
    valuationMethod .inventory false false false = .cimiCriteria := rfl

/-! ## Art. 113 -/

/-- Source: DL 280/2007 [corpo] art. 113 n.º 2 (vigor 1900-01-01). End of the programme started on
`start`: the first day on which it is no longer in force. -/
def programmeEnd (start : Date) : Date := addMonths start 48

/-- Source: DL 280/2007 [corpo] art. 113 n.º 2 (vigor 1900-01-01). The (State) property-management programme is
multi-annual and lasts four years from its start. -/
def programmeInForce (start t : Date) : Bool := decide (start ≤ t) && decide (t < programmeEnd start)

/-- Source: DL 280/2007 [corpo] art. 113 n.º 6 (vigor 1900-01-01). Non-compliance with the programme, and breach of the
duty to give information (n.º 5), are communicated to the Tribunal de Contas. -/
def mustCommunicateToTribunalContas (programmeNotComplied infoDutyBreached : Bool) : Bool :=
  programmeNotComplied || infoDutyBreached

/-- A programme and its successor starting at its end leave no gap in the eight years. -/
theorem art113_no_gap (s t : Date) (hs : s ≤ t) (ht : t < programmeEnd (programmeEnd s)) :
    programmeInForce s t = true ∨ programmeInForce (programmeEnd s) t = true := by
  simp only [programmeInForce, Bool.and_eq_true, decide_eq_true_eq]
  by_cases h : t < programmeEnd s
  · exact Or.inl ⟨hs, h⟩
  · exact Or.inr ⟨Nat.le_of_not_lt h, ht⟩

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

/-- Source: DL 280/2007 [corpo] art. 113-A n.º 1 a), b) and n.º 2 (vigor 2011-01-01); DL 4/2015
[anexo] art. 87 f) (vigor 1900-01-01); DL 47344/1966 [anexo] arts. 279 e) and 296 (vigor
1900-01-01).

The annual submission (valuation programme, data for registry regularisation, space-occupancy and
conservation plans) is on time iff made by 30 March of that year, or by the next working day if the
service is closed on it. -/
def annualSubmissionOnTime (C : Cal) (year : Nat) (submitted : Date) : Bool :=
  decide (submitted.toDays ≤ roll C.opn (march30 year).toDays)

/-- Last day of the semester ending in `semester` (1 or 2) of year `y`: 30 June or 31 December. -/
def semesterEnd (y : Nat) (semester : Nat) : Date := if semester == 1 then ⟨y, 6, 30⟩ else ⟨y, 12, 31⟩

/-- Source: DL 280/2007 [corpo] art. 113-A n.º 1 c) (vigor 2011-01-01); DL 4/2015 [anexo] art. 87
f) (vigor 1900-01-01); DL 47344/1966 [anexo] arts. 279 e) and 296 (vigor 1900-01-01).

The report to the DGTF on properties still to regularise and those regularised is due at the end of
each calendar semester: on time iff made by that date, or by the next working day if the service is
closed on it. -/
def semesterReportOnTime (C : Cal) (y semester : Nat) (reported : Date) : Bool :=
  decide (reported.toDays ≤ roll C.opn (semesterEnd y semester).toDays)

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

/-- 30 March 2026 is a Monday: a submission on that day is in time, and one on the 31st is not. -/
theorem art113A_cliff : annualSubmissionOnTime pt 2026 ⟨2026, 3, 30⟩ = true ∧
    annualSubmissionOnTime pt 2026 ⟨2026, 3, 31⟩ = false := by decide +kernel

/-- 30 March 2025 and 30 June 2024 are Sundays: the end passes to the Monday. -/
example :
    annualSubmissionOnTime pt 2025 ⟨2025, 3, 31⟩ = true ∧
    annualSubmissionOnTime pt 2025 ⟨2025, 4, 1⟩ = false ∧
    semesterReportOnTime pt 2024 1 ⟨2024, 7, 1⟩ = true ∧
    semesterReportOnTime pt 2024 1 ⟨2024, 7, 2⟩ = false := by decide +kernel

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

/-- Source: DL 280/2007 [corpo] art. 115 n.º 3 (vigor 1900-01-01); DL 47344/1966 [anexo] arts. 279
b) and e) and 296 (vigor 1900-01-01). The report on civil year `y` is due within the 30 days
following the end of the year: 30 January of `y + 1`, or the next day that is open. -/
def reportDeadline (C : Cal) (y : Nat) : Nat := ccEnd C (Date.toDays ⟨y, 12, 31⟩) 30

/-- Source: DL 280/2007 [corpo] art. 115 n.º 3 (vigor 1900-01-01). The report on civil year `y` was
presented after the end of the year and within its deadline. -/
def reportOnTime (C : Cal) (y : Nat) (presented : Date) : Bool :=
  decide (⟨y, 12, 31⟩ < presented) && decide (presented.toDays ≤ reportDeadline C y)

theorem art115_deadline_2024 : reportDeadline pt 2024 = Date.toDays ⟨2025, 1, 30⟩ := by
  decide +kernel

/-- 30 January 2028 is a Sunday: the report on 2027 may be presented on Monday the 31st. -/
theorem art115_deadline_2027 :
    reportOnTime pt 2027 ⟨2028, 1, 31⟩ = true ∧ reportOnTime pt 2027 ⟨2028, 2, 1⟩ = false := by
  decide +kernel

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

/-- Source: DL 280/2007 [corpo] art. 126 n.º 3 (vigor 1900-01-01); DL 47344/1966 [anexo] arts. 279
b) and e) and 296 (vigor 1900-01-01). The tenant must vacate within 120 days of the landlord's
notification of the denunciation: last day to vacate. -/
def vacateDeadline (C : Cal) (notified : Date) : Nat := ccEnd C notified.toDays 120

/-- Source: DL 280/2007 [corpo] art. 126 n.º 3 (vigor 1900-01-01). If the property is still occupied
after the 120 days, immediate eviction, without court action, may be ordered by the competent
municipal body. -/
def immediateEvictionAllowed (C : Cal) (notified today : Date) (stillOccupied : Bool) : Bool :=
  stillOccupied && decide (vacateDeadline C notified < today.toDays)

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

/-- Notified on 2025-12-26, the 120th day is 25 April, a holiday, and the 26th is a Sunday: the
tenant may vacate until Monday the 27th. -/
theorem art126_vacate_example :
    vacateDeadline pt ⟨2024, 1, 1⟩ = Date.toDays ⟨2024, 4, 30⟩ ∧
    immediateEvictionAllowed pt ⟨2025, 12, 26⟩ ⟨2026, 4, 27⟩ true = false ∧
    immediateEvictionAllowed pt ⟨2025, 12, 26⟩ ⟨2026, 4, 28⟩ true = true := by decide +kernel

/-! ## Art. 127 -/

/-- Source: DL 280/2007 [corpo] art. 127 n.º 1 (vigor 1900-01-01). The notice to return the
functional housing gives at most two years; `fim` is the last day that it sets, never before the
notification. -/
def noticePeriodValid (notified fim : Date) : Bool :=
  decide (notified.toDays ≤ fim.toDays) && decide (fim ≤ addMonths notified 24)

/-- Source: DL 280/2007 [corpo] art. 127 n.ºs 1 and 2 (vigor 1900-01-01); DL 47344/1966 [anexo]
arts. 279 e) and 296 (vigor 1900-01-01). Eviction under art. 76 of a title-less occupant is
available once the notified period has run without restitution, unless the occupation was
regularised under the general rules (n.º 2). -/
def evictionAvailable (C : Cal) (notified fim today : Date) (returned regularised : Bool) : Bool :=
  noticePeriodValid notified fim && !returned && !regularised &&
    decide (roll (ccOpen C) fim.toDays < today.toDays)

/-- A notice that ends on Sunday 2026-03-01: no eviction on Monday the 2nd. -/
example :
    evictionAvailable pt ⟨2025, 12, 1⟩ ⟨2026, 3, 1⟩ ⟨2026, 3, 2⟩ false false = false ∧
    evictionAvailable pt ⟨2025, 12, 1⟩ ⟨2026, 3, 1⟩ ⟨2026, 3, 3⟩ false false = true := by
  decide +kernel

/-- There is no eviction until the day of the notification, whatever last day the notice sets. -/
theorem art127_no_eviction_before_notice (C : Cal) (n fim t : Date) (r g : Bool)
    (h : t.toDays ≤ n.toDays) : evictionAvailable C n fim t r g = false := by
  have passa := Law.Prazos.roll_ge (ccOpen C) fim.toDays
  simp only [evictionAvailable, noticePeriodValid, Bool.and_eq_false_iff, decide_eq_false_iff_not]
  omega

theorem art127_regularised_no_eviction (C : Cal) (n fim t : Date) (r : Bool) :
    evictionAvailable C n fim t r true = false := by
  simp [evictionAvailable]

theorem art127_overlong_notice_invalid (C : Cal) (n fim t : Date) (h : addMonths n 24 < fim)
    (r g : Bool) : evictionAvailable C n fim t r g = false := by
  have late : ¬ fim ≤ addMonths n 24 := Nat.not_le_of_lt h
  have invalid : noticePeriodValid n fim = false := by simp [noticePeriodValid, late]
  simp [evictionAvailable, invalid]

/-! ## Art. 129 -/

/-- Source: DL 280/2007 [corpo] art. 129 (vigor 1900-01-01). The decree-law enters into force 30 days after its
publication. -/
def entryIntoForce (published : Date) : Date := Date.addDays published 30

theorem art129_example : entryIntoForce ⟨2007, 8, 7⟩ = ⟨2007, 9, 6⟩ := by decide

end Law.Acts.DL_280_2007.P002
