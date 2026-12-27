import Law.Common
import Law.Prazos.Counting
import Law.Prazos.Auxiliares
import Law.Coimas.Frames

/-!
# DLR 28/2008/A (Azores): regional common land (baldios), leases of pastures, grazing services (batch 007)

## Articles formalized
* 3: allocation of pastures to farmers "a título principal" (≥ 50 % income and ≥ 50 % working time from farming);
  the closed list of purposes for which land unfit for cultivation may be leased.
* 4: candidacy deadline (last day of November), one-year validity of candidacies, the renewal communication with at
  least one year's notice before the term.
* 6: annual lease plan: approval by the end of December; tacit approval after 10 working days without appraisal.
* 8: 10-year term, successive 5-year renewals; possible end years.
* 11: denúncia by the tenant (six months before the end of the agricultural year) and by the administration
  (written, until the end of the agricultural year, only on a ground of rescission).
* 13: transmission of the lease: the three cases of n.º 1, transmission on death to the spouse / cohabitant of at
  least two years (n.º 2), the three-month request window and conditions of n.º 3, with the 5 ha cap of art. 7 n.º 1.
* 18: parties (residence on the island), monthly grazing periods up to the exit date, payment by the 8th day.
* 22: exclusion notice (10 working days, before the start), SNIRA registration, proportional rateio, first payment
  within 10 working days of the publication, impossibility of contracting on failure.
* 24: unauthorised animals: daily charge, forfeiture after five days.
* 27: termination at the exit date with 10 working days' notice; reduction for sick animals; proportional removal.
* 28: leases of land unfit for cultivation: at most 50 years, 10-year renewals on request, at most 10 ha.
* 32: coima of 50 € to 2 500 €, compared with the RGCO frame (DL 433/1982 art. 17 and 27, from `Law.Coimas`).
* 33: accessory ban of one to three years.
* 34: rents split 50 % Region / 50 % juntas de freguesia.
* 40: entry into force 30 days after publication (2008-07-24), i.e. 2008-08-23.

## Modelling choices and readings
* Areas in square metres (1 ha = 10 000 m²); shares in milli-percent (`Rate`, 50 % = 50000); money in cents.
* Art. 3 n.º 1 "obtendo … 50 % … e dedicando … 50 %" read as minima (≥ 50 %).
* The agricultural year end (art. 8 n.º 2, "fixado para a Região") is an input date.
* Working days skip Saturdays, Sundays and a caller-supplied holiday predicate. The minimum notice
  of art. 27 n.º 1 is counted back: at least 10 from the day of the notification, which counts, to
  the eve of the removal.
* Month arithmetic clamps the day to the end of the target month.
* Art. 4 n.º 5 "antecedência mínima de um ano, a contar da notificação do termo do contrato": read as a
  communication made after the administration's notification and at least one year before the term.
* Art. 24 n.º 4 "Findo o prazo de cinco dias": the start of the five days is not stated; both anchors (notification
  date, removal date fixed in the notification) are modelled and compared. The five days belong to
  an administrative procedure: working days (Código do Procedimento Administrativo, art. 87). Other
  reading: calendar days, the end passed from a Sunday or holiday.
* Art. 13 n.º 3: the three months end in an act, and pass from a Sunday or holiday to the next
  working day (Código Civil, art. 279 e), `passaFim`). Other reading: the request is presented to
  the regional services, and the end also passes from a day on which they are not open, Saturdays
  included (CPA, art. 87 f)).
* Judgments ("tecnicamente não seja aconselhável", "causas não imputáveis", rescission grounds of art. 12, superior
  public interest) are `Bool` inputs.
* A notice due some months or years before an act is counted back from the act
  (`Law.Prazos.mesesAntes`): the last day is the corresponding one, or the end of that month.
* Arts. 4 n.º 1, 6 n.º 2 and 18 n.º 3: a last day on a Sunday or holiday passes to the next
  working day (Código Civil, art. 279 e), `passaFim`). Only the national holidays count, not those
  of the Region.

## Findings
* Art. 13 n.º 3 (depends on the reading) subjects «A transmissão dos direitos de arrendamento
  conferidos no presente artigo» to a request «durante os três meses seguintes ao falecimento do
  rendeiro». If «presente artigo» is all of art. 13 (`transferOkLiteral`), the inter vivos
  transmissions of n.º 1 (cession by a retiring tenant, young farmers, land restructuring), which
  n.º 1 declares to operate «sem dependência de qualquer formalidade», can never be exercised while
  the tenant is alive (`art13_literal_blocks_inter_vivos`). If n.º 3 governs only the death case of
  n.º 2, as its period counted from the death suggests (`transferOkNarrow`), n.º 1 keeps its effect
  and the defect disappears. The two readings differ in every n.º 1 case within the area cap while
  the tenant is alive (`art13_readings_differ`).

## Notes (not findings)
* Art. 6: the 10 working days of tacit approval (n.º 3) can end after the end-of-December deadline of n.º 2 when the
  plan is submitted late in December (`art6_tacit_can_pass_december`).
* Art. 4 n.º 5: no deadline binds the administration's notification of the term; a notification less than a year
  before the term makes the renewal communication impossible (`art4_late_notification_blocks_renewal`).
* Art. 24 n.º 4: with the notification anchor, animals can be forfeited before the removal date the owner was given
  (`art24_anchors_differ`).
* Art. 32: the frame is inside the RGCO default frame for natural persons; it does not distinguish dolo from
  negligence, so negligence is capped at 1 250 € (RGCO art. 17 n.º 4). Prescription (RGCO art. 27) is three years
  if b) is read on the maximum, one year if read on the minimum (`art32_prescription_readings`).
* Art. 34: with odd cents the split is not exactly representable; the Region's half is floored here.

## Left out
Art. 4 n.º 2-3 and 6 (documents and verification), art. 6 n.º 1 (procedure), art. 22 n.º 5 (publication of lists),
art. 27 n.º 2 a) and n.º 3 (written form, as Bool), art. 28 n.º 1, 4, 5 (planning instruments, decision and rents by
despacho), art. 32 n.º 3 (competence).
-/

namespace Law.Acts.DLR_28_2008_A.P007

open Law
open Law.Prazos (mesesAntes passaFim)

/-! ## Calendar helpers -/

/-- `t` plus `k` months, day clamped to the length of the target month. -/
def addMonths (t : Date) (k : Nat) : Date :=
  let idx := t.m - 1 + k
  let y := t.y + idx / 12
  let m := idx % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

def isWorkingDay (hol : Date → Bool) (d : Date) : Bool := Date.weekday d < 5 && !hol d

/-- Next working day strictly after `d` (bounded search). -/
def nextWorkingDay (hol : Date → Bool) (d : Date) : Nat → Date
  | 0 => d
  | fuel + 1 => let e := d.addDays 1; if isWorkingDay hol e then e else nextWorkingDay hol e fuel

/-- The `n`-th working day after `d`. -/
def addWorkingDays (hol : Date → Bool) (d : Date) : Nat → Date
  | 0 => d
  | n + 1 => nextWorkingDay hol (addWorkingDays hol d n) 60

def noHolidays : Date → Bool := fun _ => false

/-- One hectare in square metres. -/
def ha : Nat := 10000

/-! ## Art. 3 — allocation -/

/-- Source: DLR 28/2008/A [decreto] art. 3 n.º 1 (vigor 1900-01-01). Farmer "a título principal": at least 50 %
of income from farming and at least 50 % of total working time devoted to it. -/
def tituloPrincipal (incomeShare timeShare : Rate) : Bool := 50000 ≤ incomeShare && 50000 ≤ timeShare

/-- Purposes for leasing land unfit for cultivation. -/
inductive Purpose | comercial | industrial | turistico | complementarAgropecuaria | other
  deriving DecidableEq, Repr

/-- Source: DLR 28/2008/A [decreto] art. 3 n.º 2 (vigor 1900-01-01). Land unfit for any cultivation may be leased
only for commercial, industrial, tourist or agro-livestock-complementary purposes. -/
def unfitLeasePurposeOk : Purpose → Bool
  | .other => false
  | _ => true

/-- Source: DLR 28/2008/A [decreto] art. 3 n.º 1 (vigor 1900-01-01). A pasture may be allocated to an exploitation
(natural or legal person) held by a farmer a título principal. -/
def pastureEligible (incomeShare timeShare : Rate) : Bool := tituloPrincipal incomeShare timeShare

/-! ## Art. 4 — candidacy and renewal -/

/-- Source: DLR 28/2008/A [decreto] art. 4 n.º 1 (vigor 1900-01-01). Candidacy for year `y` submitted by the last
day of November. -/
def candidacyTimely (y : Nat) (submitted : Date) : Bool :=
  submitted.y == y && decide (submitted ≤ passaFim ⟨y, 11, 30⟩)

/-- 30 November 2008 is a Sunday, and 1 December a holiday. -/
example : [⟨2008, 12, 2⟩, ⟨2008, 12, 3⟩].map (candidacyTimely 2008) = [true, false] := by
  decide +kernel

/-- Source: DLR 28/2008/A [decreto] art. 4 n.º 4 (vigor 1900-01-01). Candidacies and documents are valid only for
the year in which they are submitted. -/
def candidacyValidFor (submitted : Date) (year : Nat) : Bool := submitted.y == year

/-- Source: DLR 28/2008/A [decreto] art. 4 n.º 5 (vigor 1900-01-01); DL 47344/1966 [anexo] art. 279
c) (vigor 1900-01-01), counted back. The lease ends at its term unless the tenant communicates in
writing, after the notification of the term and at least one year before the term, the intention to
keep the lease. -/
def renewalCommunicationOk (notified communicated term : Date) (written : Bool) : Bool :=
  written && decide (notified ≤ communicated) && decide (communicated ≤ mesesAntes term 12)

theorem art4_late_notification_blocks_renewal (notified term : Date)
    (h : mesesAntes term 12 < notified) :
    ∀ c w, renewalCommunicationOk notified c term w = false := by
  intro c w
  unfold renewalCommunicationOk
  by_cases hc : notified ≤ c
  · have : ¬ c ≤ mesesAntes term 12 := Nat.not_le.mpr (Nat.lt_of_lt_of_le h hc)
    simp [this]
  · simp [hc]

/-! ## Art. 6 — lease plan -/

/-- Source: DLR 28/2008/A [decreto] art. 6 n.º 2 (vigor 1900-01-01). The plan must be appraised and approved by the
end of December of each year. -/
def planDeadline (y : Nat) : Date := passaFim ⟨y, 12, 31⟩

/-- 31 December 2023 is a Sunday. -/
example : planDeadline 2023 = ⟨2024, 1, 2⟩ := by decide +kernel

/-- Source: DLR 28/2008/A [decreto] art. 6 n.º 3 (vigor 1900-01-01). Without appraisal within 10 working days of
submission, the plan is tacitly approved at the end of that period; returns the approval date, if any. -/
def planApproval (hol : Date → Bool) (submitted : Date) (expressApproval : Option Date) : Option Date :=
  let tacit := addWorkingDays hol submitted 10
  match expressApproval with
  | some d => if d ≤ tacit then some d else some tacit
  | none => some tacit

theorem art6_tacit_can_pass_december :
    planApproval noHolidays ⟨2008, 12, 22⟩ none = some ⟨2009, 1, 5⟩ ∧
    planDeadline 2008 < ⟨2009, 1, 5⟩ := by decide +kernel

/-! ## Art. 8 — duration -/

/-- Source: DLR 28/2008/A [decreto] art. 8 n.º 1-2 (vigor 1900-01-01). Agricultural year in which the lease ends,
after `renewals` 5-year renewals of the initial 10-year term (ends aligned with the agricultural year). -/
def leaseEndYear (startAgYear renewals : Nat) : Nat := startAgYear + 10 + 5 * renewals

theorem art8_end_years (s y : Nat) :
    (∃ k, leaseEndYear s k = y) ↔ (s + 10 ≤ y ∧ (y - s - 10) % 5 = 0) := by
  unfold leaseEndYear
  constructor
  · rintro ⟨k, rfl⟩; omega
  · intro h; exact ⟨(y - s - 10) / 5, by omega⟩

/-! ## Art. 11 — denúncia -/

/-- Source: DLR 28/2008/A [decreto] art. 11 a) (vigor 1900-01-01); DL 47344/1966 [anexo] art. 279 c)
(vigor 1900-01-01), counted back. The tenant may terminate by notice given six months before the end
of the current agricultural year, whatever the contract term. -/
def tenantDenunciaOk (notice agYearEnd : Date) : Bool := decide (notice ≤ mesesAntes agYearEnd 6)

/-- Notice on 31 August for 28 February: the last day was 28 August. -/
example : tenantDenunciaOk ⟨2025, 8, 31⟩ ⟨2026, 2, 28⟩ = false := by decide

/-- Source: DLR 28/2008/A [decreto] art. 11 b) (vigor 1900-01-01). The administration may terminate by written
communication until the end of the current agricultural year, only if a ground of rescission (art. 12) occurs. -/
def adminDenunciaOk (communicated agYearEnd : Date) (written rescissionGround : Bool) : Bool :=
  written && rescissionGround && decide (communicated ≤ agYearEnd)

/-! ## Art. 13 — transmission -/

/-- Source: DLR 28/2008/A [decreto] art. 7 n.º 1 (vigor 1900-01-01). Maximum pasture area per farmer: 5 ha. -/
def maxPastureArea : Nat := 5 * ha

/-- Grounds of transmission. -/
inductive TransferCase
  | cessionarioReformaAntecipada  -- n.º 1 a)
  | jovemAgricultor               -- n.º 1 b)
  | reestruturacaoPredialConfinante -- n.º 1 c)
  | morte                         -- n.º 2
  deriving DecidableEq, Repr

structure TransferRequest where
  case : TransferCase
  /-- area (m²) after transmission, for the art. 7 n.º 1 cap -/
  area : Nat
  /-- for n.º 2: surviving spouse not judicially separated -/
  spouseNotSeparated : Bool
  /-- for n.º 2: months of cohabitation in a situation analogous to spouses -/
  cohabitationMonths : Nat
  deathDate : Option Date
  requestDate : Date
  requesterTituloPrincipal : Bool

/-- Source: DLR 28/2008/A [decreto] art. 13 n.º 2 (vigor 1900-01-01). Successor on death: surviving spouse not
separated, or cohabitant for at least two years. -/
def deathSuccessorOk (r : TransferRequest) : Bool := r.spouseNotSeparated || 24 ≤ r.cohabitationMonths

/-- Source: DLR 28/2008/A [decreto] art. 13 n.º 3 (vigor 1900-01-01). Request within the three months after the
tenant's death, requester farmer a título principal, art. 7 n.º 1 cap observed. -/
def n3Conditions (r : TransferRequest) : Bool :=
  match r.deathDate with
  | none => false
  | some d => decide (d ≤ r.requestDate) && decide (r.requestDate ≤ passaFim (addMonths d 3)) &&
      r.requesterTituloPrincipal && decide (r.area ≤ maxPastureArea)

/-- Three months from 15 August 2026 end on Sunday, 15 November. -/
example : [⟨2026, 11, 16⟩, ⟨2026, 11, 17⟩].map (fun d => n3Conditions
    { case := .morte, spouseNotSeparated := true, cohabitationMonths := 0,
      deathDate := some ⟨2026, 8, 15⟩, requestDate := d, requesterTituloPrincipal := true,
      area := maxPastureArea }) = [true, false] := by
  decide +kernel

/-- Source: DLR 28/2008/A [decreto] art. 13 n.º 1-3 (vigor 1900-01-01). Literal reading: n.º 3 ("conferidos no
presente artigo") applies to every transmission of art. 13. -/
def transferOkLiteral (r : TransferRequest) : Bool :=
  match r.case with
  | .morte => deathSuccessorOk r && n3Conditions r
  | _ => decide (r.area ≤ maxPastureArea) && n3Conditions r

/-- Source: DLR 28/2008/A [decreto] art. 13 n.º 1-3 (vigor 1900-01-01). Narrow reading: n.º 1 transmissions need no
formality beyond the art. 7 n.º 1 cap; n.º 3 governs the death case of n.º 2. -/
def transferOkNarrow (r : TransferRequest) : Bool :=
  match r.case with
  | .morte => deathSuccessorOk r && n3Conditions r
  | _ => decide (r.area ≤ maxPastureArea)

/-- Finding (depends on the reading): if art. 13 n.º 3 covers the whole article, no n.º 1
transmission can happen while the tenant is alive. -/
theorem art13_literal_blocks_inter_vivos (r : TransferRequest) (h : r.deathDate = none) :
    transferOkLiteral r = false := by
  unfold transferOkLiteral n3Conditions
  rw [h]; cases r.case <;> simp

/-- If art. 13 n.º 3 governs only the death case of n.º 2, the same n.º 1 transmission is allowed
and the defect disappears. -/
theorem art13_readings_differ (r : TransferRequest) (hc : r.case ≠ .morte) (h : r.deathDate = none)
    (ha : r.area ≤ maxPastureArea) : transferOkNarrow r = true ∧ transferOkLiteral r = false := by
  refine ⟨?_, art13_literal_blocks_inter_vivos r h⟩
  unfold transferOkNarrow
  cases hcase : r.case <;> simp_all

/-! ## Art. 18 — grazing service contract -/

/-- Source: DLR 28/2008/A [decreto] art. 18 n.º 1 (vigor 1900-01-01). Parties must reside or be seated on the island
where the baldio lies. -/
def partyOk (residentOnIsland : Bool) : Bool := residentOnIsland

/-- Source: DLR 28/2008/A [decreto] art. 18 n.º 2 (vigor 1900-01-01). The service runs in one-month periods renewable
up to the exit date fixed under art. 19 n.º 1 b): the end of the `k`-th period is capped by the exit date. -/
def periodEnd (entry exit : Date) (k : Nat) : Date :=
  let e := addMonths entry k
  if e ≤ exit then e else exit

/-- Source: DLR 28/2008/A [decreto] art. 18 n.º 3 (vigor 1900-01-01). Monthly payment due by the 8th day of each
month (the first payment follows art. 22 n.º 6 instead). -/
def monthlyPaymentTimely (isFirst : Bool) (dueYear dueMonth : Nat) (paid firstDeadline : Date) :
    Bool :=
  if isFirst then decide (paid ≤ firstDeadline)
  else decide (paid ≤ passaFim ⟨dueYear, dueMonth, 8⟩)

/-- 8 December 2024 is a Sunday and a holiday. -/
example : [⟨2024, 12, 9⟩, ⟨2024, 12, 10⟩].map
    (monthlyPaymentTimely false 2024 12 · ⟨2024, 1, 1⟩) = [true, false] := by
  decide +kernel

/-! ## Art. 22 — selection and rateio -/

/-- Source: DLR 28/2008/A [decreto] art. 22 n.º 1-2 (vigor 1900-01-01). A candidacy is admitted only if duly filled
in and the animals are registered in SNIRA in the candidate's name. -/
def admitted (dulyFilled snira : Bool) : Bool := dulyFilled && snira

/-- Source: DLR 28/2008/A [decreto] art. 22 n.º 3 (vigor 1900-01-01). Exclusion notified within 10 working days
after the end of the candidacy period and before the start of the service. -/
def exclusionNoticeOk (hol : Date → Bool) (periodEnd start notified : Date) : Bool :=
  decide (notified ≤ addWorkingDays hol periodEnd 10) && decide (notified < start)

/-- Source: DLR 28/2008/A [decreto] art. 22 n.º 4 (vigor 1900-01-01). Proportional rateio when the heads applied for
(`total`) exceed the limit of art. 19 n.º 1 a); floored to whole heads. -/
def rateio (limit total heads : Nat) : Nat := if limit < total then heads * limit / total else heads

theorem art22_rateio_le_request (limit total heads : Nat) : rateio limit total heads ≤ heads := by
  unfold rateio
  split
  · rename_i h
    apply Nat.div_le_of_le_mul
    rw [Nat.mul_comm total heads]
    exact Nat.mul_le_mul_left heads (Nat.le_of_lt h)
  · exact Nat.le_refl _

theorem div_add_div_le (x y z : Nat) : x / z + y / z ≤ (x + y) / z := by
  rcases Nat.eq_zero_or_pos z with h | h
  · subst h; simp
  · rw [Nat.le_div_iff_mul_le h, Nat.add_mul]
    have := Nat.div_mul_le_self x z
    have := Nat.div_mul_le_self y z
    omega

def sumL : List Nat → Nat
  | [] => 0
  | x :: xs => x + sumL xs

theorem sum_rateio_le (limit total : Nat) :
    ∀ hs : List Nat, sumL (hs.map (fun h => h * limit / total)) ≤ sumL hs * limit / total
  | [] => by simp [sumL]
  | x :: xs => by
    simp only [List.map, sumL]
    have ih := sum_rateio_le limit total xs
    have : x * limit / total + sumL xs * limit / total ≤ (x * limit + sumL xs * limit) / total :=
      div_add_div_le _ _ _
    rw [Nat.add_mul]; omega

/-- The rateio never allocates more heads than the limit. -/
theorem art22_rateio_within_limit (limit : Nat) (hs : List Nat) (h : limit < sumL hs) :
    sumL (hs.map (rateio limit (sumL hs))) ≤ limit := by
  have e : hs.map (rateio limit (sumL hs)) = hs.map (fun x => x * limit / sumL hs) := by
    apply List.map_congr_left; intro x _; simp [rateio, h]
  rw [e]
  refine Nat.le_trans (sum_rateio_le limit (sumL hs) hs) ?_
  rw [Nat.mul_div_cancel_left limit (by omega)]
  exact Nat.le_refl _

/-- Source: DLR 28/2008/A [decreto] art. 22 n.º 6-7 (vigor 1900-01-01). The first month must be paid within 10
working days of the publication of the list; otherwise the contract cannot be made. -/
def contractPossible (hol : Date → Bool) (published : Date) (paid : Option Date) : Bool :=
  match paid with
  | some p => decide (p ≤ addWorkingDays hol published 10)
  | none => false

/-! ## Art. 24 — unauthorised animals -/

/-- Source: DLR 28/2008/A [decreto] art. 24 n.º 3 (vigor 1900-01-01). Daily charge (rate fixed by portaria) for each
day of undue presence. -/
def undueCharge (dailyRate : Cents) (days : Nat) : Cents := dailyRate * days

/-- Source: DLR 28/2008/A [decreto] art. 24 n.º 4 (vigor 1900-01-01). After five working days the
animals still on the pasture are forfeited to the Region; `anchor` is the start of the five days
(not stated in the text). -/
def forfeited (hol : Date → Bool) (anchor today : Date) (stillPresent : Bool) : Bool :=
  stillPresent && decide (addWorkingDays hol anchor 5 < today)

theorem art24_anchors_differ :
    forfeited noHolidays ⟨2009, 5, 1⟩ ⟨2009, 5, 11⟩ true = true ∧
    forfeited noHolidays ⟨2009, 5, 15⟩ ⟨2009, 5, 11⟩ true = false := by decide +kernel

/-- From Friday, 1 May 2009, five calendar days would have passed on the 7th. -/
example : [⟨2009, 5, 8⟩, ⟨2009, 5, 9⟩].map (forfeited noHolidays ⟨2009, 5, 1⟩ · true) =
    [false, true] := by
  decide +kernel

/-! ## Art. 27 — termination and modification -/

/-- The administration notifies the removal date at least 10 working days in advance, counted back
from it.

Source: DLR 28/2008/A [decreto] art. 27 n.º 1 (vigor 1900-01-01); DL 4/2015 [anexo] art. 87 b), c)
(vigor 1900-01-01), counted back. -/
def removalNoticeOk (hol : Date → Bool) (notified removal : Date) : Bool :=
  decide (addWorkingDays hol (Date.ofDays (notified.toDays - 1)) 10 < removal)

/-- For a removal on Friday 27 March 2026, Sunday the 15th is too late and Friday the 13th is in
time. -/
example :
    let notifiedOn := fun notified : Date => removalNoticeOk noHolidays notified ⟨2026, 3, 27⟩
    notifiedOn ⟨2026, 3, 15⟩ = false ∧ notifiedOn ⟨2026, 3, 13⟩ = true := by decide +kernel

/-- Source: DLR 28/2008/A [decreto] art. 27 n.º 2 a)-b), d) (vigor 1900-01-01). Heads remaining under contract
after disease (all or part) or withdrawal of all animals by the user. -/
def headsAfterDisease (contracted sick : Nat) (userWithdrewAll : Bool) : Nat :=
  if userWithdrewAll then 0 else contracted - sick

/-- Source: DLR 28/2008/A [decreto] art. 27 n.º 2 c) (vigor 1900-01-01). Partial delivery reduces the contract only
when the impossibility is proven and not attributable to the beneficiary. -/
def headsAfterPartialDelivery (applied delivered : Nat) (notImputable : Bool) : Option Nat :=
  if notImputable then some (min applied delivered) else none

/-- Source: DLR 28/2008/A [decreto] art. 27 n.º 2 e) (vigor 1900-01-01). Removal for scarcity or bad weather in
proportion to the animals delivered by each beneficiary (floored). -/
def proportionalRemoval (toRemove totalDelivered delivered : Nat) : Nat := delivered * toRemove / totalDelivered

/-! ## Art. 28 — land unfit for cultivation -/

/-- Source: DLR 28/2008/A [decreto] art. 28 n.º 2-3 (vigor 1900-01-01). Lease of unfit land: initial term at most 50
years, renewals of 10 years each on the tenant's request, area at most 10 ha. -/
def unfitLeaseOk (termYears area : Nat) (renewalYears : List Nat) (renewalRequested : Bool) : Bool :=
  decide (termYears ≤ 50) && decide (area ≤ 10 * ha) &&
    (renewalYears.isEmpty || (renewalRequested && renewalYears.all (· == 10)))

/-! ## Art. 32-33 — coimas and accessory sanction -/

/-- Source: DLR 28/2008/A [decreto] art. 32 n.º 2 (vigor 1900-01-01). Coima frame in cents: 50 € to 2 500 €. -/
def coimaMin : Nat := 5000
/-- Source: DLR 28/2008/A [decreto] art. 32 n.º 2 (vigor 1900-01-01). -/
def coimaMax : Nat := 250000

/-- Source: DLR 28/2008/A [decreto] art. 32 n.º 1-2 (vigor 1900-01-01). Admissible coima for an offence of n.º 1;
negligent conduct capped at half the maximum (RGCO art. 17 n.º 4, the act not distinguishing). -/
def coimaOk (negligent : Bool) (c : Nat) : Bool :=
  decide (coimaMin ≤ c) && (if negligent then decide (2 * c ≤ coimaMax) else decide (c ≤ coimaMax))

/-- The negligence branch is exactly RGCO art. 17 n.º 4 applied to the 2 500 € maximum. -/
theorem art32_negligent_is_rgco_n4 (c : Nat) :
    coimaOk true c = true ↔ coimaMin ≤ c ∧ Law.Coimas.n4Allows coimaMax c := by
  simp [coimaOk, Law.Coimas.n4Allows]

theorem art32_inside_rgco : Law.Coimas.rgcoMinNat ≤ coimaMin ∧ coimaMax ≤ Law.Coimas.rgcoMaxNat := by decide

theorem art32_prescription_readings :
    Law.Coimas.presc27 coimaMax = 3 ∧ Law.Coimas.presc27L coimaMin coimaMax = 1 := by decide

/-- Source: DLR 28/2008/A [decreto] art. 33 (vigor 1900-01-01). Users in breach of contractual duties are barred
from contracting for one to three years. -/
def banOk (years : Nat) : Bool := 1 ≤ years && years ≤ 3

/-! ## Art. 34 — rents -/

/-- Source: DLR 28/2008/A [decreto] art. 34 (vigor 1900-01-01). Region's 50 % of the rents (floored to the cent). -/
def regionShare (rents : Nat) : Nat := rents * 50000 / 100000

/-- Source: DLR 28/2008/A [decreto] art. 34 (vigor 1900-01-01). Juntas de freguesia: the other 50 %. -/
def juntasShare (rents : Nat) : Nat := rents - regionShare rents

theorem art34_split (r : Nat) :
    regionShare r + juntasShare r = r ∧ regionShare r ≤ juntasShare r ∧ juntasShare r ≤ regionShare r + 1 := by
  unfold juntasShare regionShare; omega

/-! ## Art. 40 — entry into force -/

/-- Source: DLR 28/2008/A [decreto] art. 40 (vigor 1900-01-01). In force 30 days after publication (DR of
2008-07-24). -/
def entryIntoForce : Date := Date.addDays ⟨2008, 7, 24⟩ 30

example : entryIntoForce = ⟨2008, 8, 23⟩ := by decide

end Law.Acts.DLR_28_2008_A.P007
