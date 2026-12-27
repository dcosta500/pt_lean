import Law.Common
import Law.Prazos.Suspensos

/-!
# DL 31-C/2026 (storm «Kristin» support measures), batch 007

## Articles formalized (all `[corpo]`)
3, 4, 8, 10, 13, 14, 15, 18, 22, 22-A, 24, 25, 28, 29, 30, 32, 33,
34, 36, 39. Nothing triaged.

Local facts from outside the batch (read from the DB this session):
* art. 41: entry into force on the day after publication; the DB header gives publication in
  DR n.º 25/2026, Suplemento, of 2026-02-05, so entry into force is 2026-02-06; effects from 2026-01-28.
* art. 31 n.º 1 a)/b) and n.º 3 (dismissal ban, employment-level duty, restoration by the end of the
  second month after the drop): needed for the finding on art. 34.

## Modelling choices
* Money in cents, rates in milli-percent (`Law.Common`). IAS and RMMG are parameters.
* Working days ("dias úteis"): Monday–Friday minus a holiday predicate `hol` supplied by the caller
  (the holiday calendar is not in the batch). Other day periods ("30 dias", "60 dias", "7 dias") are
  read as calendar days; art. 34 n.º 5 says "consecutivos" explicitly.
* The fixed date of art. 33 n.º 1 b) (day 15) passes from a Sunday or holiday of the national
  calendar to the next working day (`passaFim`; DL 47344/1966 [anexo] arts. 279 e) and 296); a
  Saturday does not move it. The other reading, that day 15 is the last one even then, is not
  followed. Municipal holidays are not in that calendar.
* Periods of months (exemption, incentive) are counted in whole months, as month indices.
* Judgement facts ("diretamente afetada", "situações excecionais", "motivo atendível",
  "necessidade do apoio") are `Bool` inputs.
* Art. 3 n.º 3 «O limite previsto no número anterior» is ambiguous: n.º 2 has two limits (1 IAS per
  member, 2 IAS per household). Reading A raises only the per-member limit (household cap stays);
  reading B replaces the cap with 2 IAS per member. Under reading A the exceptional raise is inert for
  every household of 2 or more (`art3_readingA_exceptional_inert`); the readings differ exactly there
  (`art3_readings_differ`). Recorded as a note, not a finding.
* Art. 22 n.º 4 says the compensation is «paga pelo empregador», art. 22-A splits it 80/20 then 70/30
  with social security. Read as: the employer disburses, the funding is split (as in CT art. 305);
  so no conflict.
* Art. 34 n.º 5 «juros de mora … a partir daquela data»: the nearest antecedent is the notification,
  so interest runs even on payment inside the 60-day voluntary period (`InterestReading.fromNotification`);
  the alternative reading (from the end of the 60 days) is also encoded; `art34_interest_readings_differ`.

## Notes (not findings)
* Art. 4 n.º 4 and art. 15 n.º 4: «considera-se diferido» is read as «deferido» (tacit approval).
* Off-by-one cross-references in Chapter IV: art. 24 n.º 3 cites art. 23 for «crise empresarial»
  (defined in art. 22); art. 32 n.º 9 cites n.º 5 (supplementary documents) for the independent
  workers' extension request (n.º 7 is meant); art. 33 n.º 5 cites «n.º 7 do artigo 30.º» (art. 30
  has no numbers; art. 29 n.º 7 is meant); art. 33 n.º 6 cites art. 32 for duties (art. 31).
  These are self-describing and change nothing; the one of art. 34 is in Findings.
* Art. 33 n.º 3 pays an extension in three equal instalments although art. 30 allows an extension
  of «prazo máximo de três meses» (could be shorter).
* Art. 29 n.º 5 pays an independent worker 1/12 of 2025 income (cap 2 RMMG) regardless of the income
  still earned; with the art. 28 n.º 3 threshold at 50 %, a qualifying worker can end up with up to
  150 % of the reference income (`art29_independent_overcompensation`). Policy choice, not a finding.

## Findings
* Art. 34 n.ºs 2 and 3 a) (wrong reference): they cite the «alínea b) do n.º 1 do artigo 32.º», the
  «alínea a) do n.º 1 do artigo 32.º» and the period «no n.º 3 do mesmo artigo». Art. 32 is about
  the request: its n.º 1 has no alíneas and its n.º 3 lists documents. The two duties and the
  period are in art. 31 n.º 1 a) and b) and n.º 3. It does not follow that there is no period or
  that the total restitution has no object: art. 34 names each duty («dever de manutenção do nível
  de emprego», «proibição de cessação dos contratos de trabalho»), only art. 31 has them, and its
  n.º 3 applies by itself («deve ser reposto até final do segundo mês seguinte»).
  `art34_literal_vs_corrected_restoration` and `art34_literal_vs_corrected_dismissal` only show
  what the reference, taken to the letter, would give.
* Art. 28 n.º 7 (depends on the reading): on an insurance indemnity with the same purpose, the
  beneficiary must return «a diferença de valor entre o montante do apoio e a indemnização
  recebida». Read as support − indemnity, whoever receives a tiny indemnity returns almost all the
  support and keeps twice the indemnity, far less than one who receives none
  (`art28_n7_literal_cliff`, `art28_n7_literal_total`). Read as the overlap of both (the smaller of
  the two), the beneficiary keeps the larger, and the defect disappears (`art28_n7_overlap_total`).
  N.º 8 supports this second reading: when the insurance covers part of the period, the support is
  for the «período remanescente».

## Left out
* Art. 4 n.º 1–3, art. 8 n.º 2 (form of documents), art. 32 n.º 2–3 and 8 (channels and
  attachments), art. 36 n.º 1 and 3, art. 39 n.º 1, 3, 6, 7, 9 (organisational content).
-/

namespace Law.Acts.DL_31_C_2026.P007

open Law

/-! ## Dates and working days -/

/-- Source: DL 31-C/2026 [corpo] art. 41 (vigor 1900-01-01). Publication date (DR n.º 25/2026, Suplemento, 2026-02-05). -/
def publicacao : Date := ⟨2026, 2, 5⟩

/-- Source: DL 31-C/2026 [corpo] art. 41 (vigor 1900-01-01). Entry into force: the day after publication. -/
def entradaEmVigor : Date := publicacao.addDays 1

/-- Source: DL 31-C/2026 [corpo] art. 41 (vigor 1900-01-01). Retroactive effects from 28 January 2026. -/
def producaoEfeitos : Date := ⟨2026, 1, 28⟩

theorem entradaEmVigor_eq : entradaEmVigor = ⟨2026, 2, 6⟩ := by decide +kernel

theorem effects_precede_entry : producaoEfeitos < entradaEmVigor := by decide +kernel

/-- A working day: Monday–Friday and not a holiday (`hol` supplied by the caller). -/
def isWorkingDay (hol : Date → Bool) (d : Date) : Bool := d.weekday < 5 && !hol d

/-- The next working day strictly after `d` (searches at most `fuel` days). -/
def nextWorkingDay (hol : Date → Bool) (d : Date) : Date :=
  go 31 (d.addDays 1)
where
  go : Nat → Date → Date
    | 0, e => e
    | k + 1, e => if isWorkingDay hol e then e else go k (e.addDays 1)

/-- `n` working days after `d`. -/
def addWorkingDays (hol : Date → Bool) : Date → Nat → Date
  | d, 0 => d
  | d, n + 1 => addWorkingDays hol (nextWorkingDay hol d) n

def noHolidays : Date → Bool := fun _ => false

/-! ## Art. 3 — family subsidy -/

/-- Reading of art. 3 n.º 3: which limit the exceptional authorisation raises. -/
inductive Art3Reading
  | perMemberOnly   -- A: only the 1 IAS/member limit becomes 2 IAS/member; household cap 2 IAS stays
  | replacesCap     -- B: the ceiling becomes 2 IAS per member
  deriving DecidableEq, Repr

/-- Source: DL 31-C/2026 [corpo] art. 3 n.º 2 (vigor 1900-01-01). Ceiling: 1 IAS per household member, at most 2 IAS per household.
    Source: DL 31-C/2026 [corpo] art. 3 n.º 3 (vigor 1900-01-01). Exceptional authorisation raises the limit up to 2 IAS per member. -/
def art3Cap (r : Art3Reading) (ias : Cents) (members : Nat) (exceptional : Bool) : Cents :=
  if exceptional then
    match r with
    | .perMemberOnly => min (2 * ias * members) (2 * ias)
    | .replacesCap => 2 * ias * members
  else min (ias * members) (2 * ias)

/-- Source: DL 31-C/2026 [corpo] art. 3 n.º 1 (vigor 1900-01-01). Variable amount fixed by the services' assessment, clipped to the ceiling. -/
def art3Amount (r : Art3Reading) (ias : Cents) (members : Nat) (exceptional : Bool)
    (assessed : Cents) : Cents :=
  max 0 (min assessed (art3Cap r ias members exceptional))

/-- Source: DL 31-C/2026 [corpo] art. 3 n.º 4 (vigor 1900-01-01). Single or maintenance subsidy; maintenance at most 12 monthly instalments of the n.º 2 value. -/
def art3MaintenanceOk (cap : Cents) (instalments : List Cents) : Bool :=
  instalments.length ≤ 12 && instalments.all (fun x => decide (0 ≤ x ∧ x ≤ cap))

/-- Under reading A the exceptional authorisation changes nothing for households of 2 or more. -/
theorem art3_readingA_exceptional_inert (ias : Int) (n : Nat) (h : 0 ≤ ias) (hn : 2 ≤ n) :
    art3Cap .perMemberOnly ias n true = art3Cap .perMemberOnly ias n false := by
  simp only [art3Cap]
  have h1 : 2 * ias ≤ 2 * ias * (n : Int) := by
    have : (2 : Int) ≤ n := by omega
    have := Int.mul_le_mul_of_nonneg_left this (by omega : (0:Int) ≤ 2 * ias)
    omega
  have h2 : 2 * ias ≤ ias * (n : Int) := by
    have : (2 : Int) ≤ n := by omega
    have := Int.mul_le_mul_of_nonneg_left this h
    rw [Int.mul_comm ias 2] at this
    exact this
  rw [Int.min_eq_right h1, Int.min_eq_right h2]
  simp

/-- The two readings of n.º 3 differ for every household of 2 or more (IAS > 0). -/
theorem art3_readings_differ (ias : Int) (n : Nat) (h : 0 < ias) (hn : 2 ≤ n) :
    art3Cap .perMemberOnly ias n true < art3Cap .replacesCap ias n true := by
  show min (2 * ias * n) (2 * ias) < 2 * ias * n
  have : 2 * ias < 2 * ias * (n : Int) := by
    have : (1 : Int) < n := by omega
    have := Int.mul_lt_mul_of_pos_left this (by omega : (0:Int) < 2 * ias)
    omega
  have := Int.min_le_right (2 * ias * n) (2 * ias)
  omega

/-- A valid maintenance plan never pays more than 12 times the ceiling. -/
theorem art3_maintenance_total (cap : Int) (hcap : 0 ≤ cap) (xs : List Int)
    (h : art3MaintenanceOk cap xs = true) : xs.foldr (· + ·) 0 ≤ 12 * cap := by
  simp only [art3MaintenanceOk, Bool.and_eq_true, decide_eq_true_eq, List.all_eq_true] at h
  obtain ⟨hl, hx⟩ := h
  have key : ∀ ys : List Int, (∀ x ∈ ys, 0 ≤ x ∧ x ≤ cap) →
      ys.foldr (· + ·) 0 ≤ ys.length * cap := by
    intro ys
    induction ys with
    | nil => intro _; simp
    | cons y ys ih =>
      intro hy
      have hy0 := hy y (by simp)
      have ih' := ih (fun x hx => hy x (by simp [hx]))
      simp only [List.foldr_cons, List.length_cons, Int.natCast_add, Int.add_mul,
        Int.natCast_one, Int.one_mul]
      omega
  have h1 := key xs hx
  have : (xs.length : Int) * cap ≤ 12 * cap :=
    Int.mul_le_mul_of_nonneg_right (by omega) hcap
  omega

/-! ## Art. 4 — decision on the family-support request -/

/-- Outcome of an administrative request with tacit approval. -/
inductive Decision
  | express (granted : Bool)
  | tacitApproval
  | pending
  deriving DecidableEq, Repr

/-- Source: DL 31-C/2026 [corpo] art. 4 n.º 4 (vigor 1900-01-01). Decision within 5 working days of filing, otherwise considered granted («diferido» read as «deferido»). -/
def art4Deadline (hol : Date → Bool) (filed : Date) : Date := addWorkingDays hol filed 5

/-- Status at date `today` given the date of an express decision, if any. -/
def tacitStatus (deadline today : Date) (decided : Option (Date × Bool)) : Decision :=
  match decided with
  | some (d, g) => if d ≤ deadline then .express g else
      if deadline < today then .tacitApproval else .pending
  | none => if deadline < today then .tacitApproval else .pending

/-- Source: DL 31-C/2026 [corpo] art. 4 n.º 4 (vigor 1900-01-01). Status of the family-support request. -/
def art4Status (hol : Date → Bool) (filed today : Date) (decided : Option (Date × Bool)) : Decision :=
  tacitStatus (art4Deadline hol filed) today decided

/-! ## Art. 8 — accounts -/

/-- Source: DL 31-C/2026 [corpo] art. 8 n.º 1 (vigor 1900-01-01). Accounts for the eventual subsidies are due at most 60 days after payment. -/
def art8AccountsDeadline (paid : Date) : Date := paid.addDays 60

def art8OnTime (paid rendered : Date) : Bool := decide (rendered ≤ art8AccountsDeadline paid)

/-! ## Art. 10 — contribution exemption -/

inductive Exemption | total | parcial
  deriving DecidableEq, Repr

/-- Source: DL 31-C/2026 [corpo] art. 10 a) (vigor 1900-01-01). Total exemption up to 6 months, extendable by an equal period, for employers/independents directly affected.
    Source: DL 31-C/2026 [corpo] art. 10 b) (vigor 1900-01-01). Partial exemption of 50 % of the employer rate for one year, for hiring unemployed workers. -/
def art10MaxMonths (e : Exemption) (extended : Bool) : Nat :=
  match e with
  | .total => if extended then 12 else 6
  | .parcial => 12

/-- Source: DL 31-C/2026 [corpo] art. 10 (vigor 1900-01-01). Employer rate after exemption (milli-percent); not cumulable with other measures with the same aim. -/
def art10EmployerRate (e : Exemption) (rate : Rate) : Rate :=
  match e with
  | .total => 0
  | .parcial => rate / 2

/-- Source: DL 31-C/2026 [corpo] art. 10 (vigor 1900-01-01). Eligibility: private/cooperative/social employer (or independent for a)), directly affected or hiring unemployed, no cumulation. -/
def art10Eligible (e : Exemption) (privateCoopSocialOrIndependent isEmployer directlyAffected
    hiresUnemployed otherMeasureSameAim : Bool) : Bool :=
  !otherMeasureSameAim &&
  match e with
  | .total => privateCoopSocialOrIndependent && directlyAffected
  | .parcial => privateCoopSocialOrIndependent && isEmployer && hiresUnemployed

/-! ## Art. 13 — hires covered by the partial exemption -/

/-- Source: DL 31-C/2026 [corpo] art. 13 n.º 2 (vigor 1900-01-01). Hires count if made within one year from the decree's entry into force, or from the entry into force of RCM 15-B/2026 (date: parameter `rcmVigor`). -/
def art13HireWindowEnd : Date := ⟨2027, 2, 6⟩   -- one year from 2026-02-06, exclusive

theorem art13_window_end : art13HireWindowEnd = ⟨entradaEmVigor.y + 1, entradaEmVigor.m, entradaEmVigor.d⟩ := by
  decide +kernel

/-- Source: DL 31-C/2026 [corpo] art. 13 n.º 1 (vigor 1900-01-01). Worker unemployed by reason directly caused by the calamity, hired inside the window. -/
def art13Covered (rcmVigor hire : Date) (unemployedByCalamity : Bool) : Bool :=
  unemployedByCalamity && decide (rcmVigor ≤ hire) && decide (hire < art13HireWindowEnd)

/-! ## Art. 14 — access conditions for the partial exemption -/

/-- Source: DL 31-C/2026 [corpo] art. 14 n.º 1 (vigor 1900-01-01). Cumulative: regularised tax/SS, no wage arrears, headcount strictly above the average of the 12 previous months. -/
def art14Eligible (regularised noWageArrears : Bool) (headcount : Nat) (last12 : List Nat) : Bool :=
  regularised && noWageArrears && last12.length == 12 &&
    decide (12 * headcount > last12.foldr (· + ·) 0)

/-- Headcount equal to the average does not qualify (strict «superior»). -/
theorem art14_equal_average_fails (r w : Bool) (k : Nat) :
    art14Eligible r w k (List.replicate 12 k) = false := by
  simp only [art14Eligible]
  have : (List.replicate 12 k).foldr (· + ·) 0 = 12 * k := by
    simp [List.replicate, List.foldr]; omega
  rw [this]; simp

/-- Source: DL 31-C/2026 [corpo] art. 14 n.º 2 (vigor 1900-01-01). After a refusal for non-compliance, grant from the month after regularisation for the remainder of the legal period (months indexed from the original start). -/
def art14LateGrant (legalStart regularisedMonth : Nat) (period : Nat := 12) : Nat × Nat :=
  let from_ := max legalStart (regularisedMonth + 1)
  (from_, period - (from_ - legalStart))

/-! ## Art. 15 — application deadlines -/

/-- Source: DL 31-C/2026 [corpo] art. 15 n.º 1 (vigor 1900-01-01). a) total: 30 days after entry into force; b) partial: 15 days after the contract starts, or after entry into force for earlier hires. -/
def art15Deadline (e : Exemption) (contractStart : Date) : Date :=
  match e with
  | .total => entradaEmVigor.addDays 30
  | .parcial =>
      if contractStart < entradaEmVigor then entradaEmVigor.addDays 15 else contractStart.addDays 15

/-- Month index (year*12 + month) of a date. -/
def monthIdx (d : Date) : Nat := d.y * 12 + (d.m - 1)

/-- Source: DL 31-C/2026 [corpo] art. 15 n.º 2 (vigor 1900-01-01). Late filing: effects from the month after filing, for the remaining period. Returns (first month, months granted). -/
def art15Effects (e : Exemption) (contractStart filed : Date) (periodStart : Nat) (period : Nat) :
    Nat × Nat :=
  if filed ≤ art15Deadline e contractStart then (periodStart, period)
  else
    let s := max periodStart (monthIdx filed + 1)
    (s, period - (s - periodStart))

/-- Filing late never yields more months than filing on time. -/
theorem art15_late_not_better (e : Exemption) (c f : Date) (ps p : Nat) :
    (art15Effects e c f ps p).2 ≤ p := by
  unfold art15Effects; split <;> simp <;> omega

/-- Source: DL 31-C/2026 [corpo] art. 15 n.º 4 (vigor 1900-01-01). ISS decides within 7 days of the complete file, otherwise considered granted. -/
def art15Status (completeFile today : Date) (decided : Option (Date × Bool)) : Decision :=
  tacitStatus (completeFile.addDays 7) today decided

/-! ## Art. 18 — late-payment interest after refusal -/

/-- Source: DL 31-C/2026 [corpo] art. 18 (vigor 1900-01-01). No late interest on contributions unpaid between filing and refusal if regularised within 30 days of notification. -/
def art18InterestWaived (notified paid : Date) : Bool := decide (paid ≤ notified.addDays 30)

/-! ## Art. 22 and 22-A — simplified lay-off -/

/-- Source: DL 31-C/2026 [corpo] art. 22 n.º 4 (vigor 1900-01-01). Compensation = 100 % of normal gross pay, capped at 3 × RMMG. -/
def art22Compensation (rmmg normalPay : Cents) : Cents := max 0 (min normalPay (3 * rmmg))

/-- Source: DL 31-C/2026 [corpo] art. 22 n.º 1 (vigor 1900-01-01). Access: proven business crisis (verified by the online request, n.º 2); CT arts. 299–300 waived. -/
def art22Access (crisisRequestFiled requestHasAllElements : Bool) : Bool :=
  crisisRequestFiled && requestHasAllElements

/-- Source: DL 31-C/2026 [corpo] art. 22-A n.º 1 (vigor 1900-01-01). Social-security share: 80 % in the first 60 days.
    Source: DL 31-C/2026 [corpo] art. 22-A n.º 2 (vigor 1900-01-01). 70 % afterwards; the employer pays the rest. -/
def art22ASSRate (day : Nat) : Rate := if day ≤ 60 then 80000 else 70000

/-- Split in units of 10⁻⁵ cent: (social security, employer). -/
def art22ASplit (rmmg normalPay : Cents) (day : Nat) : Int × Int :=
  let c := art22Compensation rmmg normalPay
  (scaled c (art22ASSRate day), scaled c (100000 - art22ASSRate day))

theorem art22A_split_sums (rmmg pay : Int) (day : Nat) :
    (art22ASplit rmmg pay day).1 + (art22ASplit rmmg pay day).2
      = art22Compensation rmmg pay * 100000 := by
  simp only [art22ASplit, scaled]; rw [← Int.mul_add]; omega

/-- The social-security share never exceeds 80 % of 3 RMMG = 2.4 RMMG. -/
theorem art22A_ss_le (rmmg pay : Int) (day : Nat) (h : 0 ≤ rmmg) :
    (art22ASplit rmmg pay day).1 ≤ 3 * rmmg * 80000 := by
  simp only [art22ASplit, scaled, art22Compensation, art22ASSRate]
  have hc0 : 0 ≤ max 0 (min pay (3 * rmmg)) := Int.le_max_left _ _
  have hc : max 0 (min pay (3 * rmmg)) ≤ 3 * rmmg := by
    apply Int.max_le.mpr; constructor
    · omega
    · exact Int.min_le_right _ _
  split
  · exact Int.mul_le_mul_of_nonneg_right hc (by omega)
  · have := Int.mul_le_mul_of_nonneg_right hc (by omega : (0:Int) ≤ 70000)
    have : 3 * rmmg * 70000 ≤ 3 * rmmg * 80000 :=
      Int.mul_le_mul_of_nonneg_left (by omega) (by omega)
    omega

/-! ## Art. 24, 25, 29, 30 — extraordinary incentive -/

/-- Source: DL 31-C/2026 [corpo] art. 29 n.º 2 (vigor 1900-01-01). Per worker: normal gross pay minus SS contribution, capped at 2 × RMMG.
    Source: DL 31-C/2026 [corpo] art. 24 n.º 2 (vigor 1900-01-01). Same cap, plus food and transport support. -/
def art29WorkerSupport (rmmg gross ssContribution : Cents) : Cents :=
  max 0 (min (gross - ssContribution) (2 * rmmg))

/-- Source: DL 31-C/2026 [corpo] art. 24 n.º 2 (vigor 1900-01-01). Monthly incentive per worker including food and transport support. -/
def art24WorkerIncentive (rmmg gross ssContribution food transport : Cents) : Cents :=
  art29WorkerSupport rmmg gross ssContribution + food + transport

/-- Source: DL 31-C/2026 [corpo] art. 24 n.º 3 (vigor 1900-01-01). The incentive does not suspend the contract, except in business crisis. -/
def art24ContractSuspended (businessCrisis : Bool) : Bool := businessCrisis

theorem art29_worker_support_le (rmmg g s : Int) (h : 0 ≤ rmmg) :
    art29WorkerSupport rmmg g s ≤ 2 * rmmg := by
  simp only [art29WorkerSupport]
  apply Int.max_le.mpr; exact ⟨by omega, Int.min_le_right _ _⟩

/-- The incentive cap (2 RMMG, net of SS) is below the lay-off cap (3 RMMG, gross) for pay above 2 RMMG. -/
theorem art29_below_layoff (rmmg g s : Int) (h : 0 < rmmg) (hg : 2 * rmmg < g) :
    art29WorkerSupport rmmg g s < art22Compensation rmmg g := by
  show max 0 (min (g - s) (2 * rmmg)) < max 0 (min g (3 * rmmg))
  have h1 : max 0 (min (g - s) (2 * rmmg)) ≤ 2 * rmmg :=
    Int.max_le.mpr ⟨by omega, Int.min_le_right _ _⟩
  have h2 : 2 * rmmg < max 0 (min g (3 * rmmg)) := by
    apply Int.lt_of_lt_of_le _ (Int.le_max_right _ _)
    apply Int.lt_min.mpr; constructor <;> omega
  exact Int.lt_of_le_of_lt h1 h2

/-- Source: DL 31-C/2026 [corpo] art. 29 n.º 3 (vigor 1900-01-01). Christmas-bonus support per worker, capped at 2 × RMMG.
    Source: DL 31-C/2026 [corpo] art. 29 n.º 4 (vigor 1900-01-01). a) 100 % if paid in full and the support covers November or December; b) the twelfth if paid in twelfths. -/
def art29ChristmasSupport (rmmg bonus : Cents) (paidInTwelfths coversNovOrDec : Bool) : Cents :=
  let base := max 0 (min bonus (2 * rmmg))
  if paidInTwelfths then base / 12 else if coversNovOrDec then base else 0

/-- Reference monthly income of an independent worker (art. 28 n.º 3, art. 29 n.º 5–6), as a fraction num/den. -/
structure RefIncome where
  num : Cents
  den : Nat

/-- Source: DL 31-C/2026 [corpo] art. 29 n.º 5 (vigor 1900-01-01). 1/12 of 2025 annual taxable income.
    Source: DL 31-C/2026 [corpo] art. 29 n.º 6 (vigor 1900-01-01). Less than 12 months in 2025 or started in 2026: income up to the month before the storm / months of activity. -/
def refIncome (fullYear2025 : Bool) (annual2025 incomeToDate : Cents) (monthsActive : Nat) : RefIncome :=
  if fullYear2025 then ⟨annual2025, 12⟩ else ⟨incomeToDate, monthsActive⟩

/-- Source: DL 31-C/2026 [corpo] art. 29 n.º 5 (vigor 1900-01-01). Monthly support for an independent worker: reference income capped at 2 × RMMG (rounded down to the cent). -/
def art29IndependentSupport (rmmg : Cents) (r : RefIncome) : Cents :=
  if r.den = 0 then 0 else max 0 (min (r.num / r.den) (2 * rmmg))

/-- Source: DL 31-C/2026 [corpo] art. 28 n.º 3 (vigor 1900-01-01). Sharp income loss: average of the storm month and the next two (or of the next three months) ≤ 50 % of the reference. -/
def art28SharpLoss (r : RefIncome) (window1 window2 : Cents × Cents × Cents) : Bool :=
  let ok := fun (w : Cents × Cents × Cents) =>
    decide (2 * (r.den : Int) * (w.1 + w.2.1 + w.2.2) ≤ 3 * r.num)
  r.den ≠ 0 && (ok window1 || ok window2)

/-- An independent worker keeping exactly 50 % of a 1 200 € reference (RMMG parameter set to an arbitrary 2 000 €, cap not binding) qualifies and
    ends the month with 150 % of the reference. -/
theorem art29_independent_overcompensation :
    let r : RefIncome := ⟨1440000, 12⟩         -- 14 400 €/year → 1 200 €/month
    art28SharpLoss r (60000, 60000, 60000) (60000, 60000, 60000) = true ∧
    60000 + art29IndependentSupport 200000 r = 180000 := by decide

/-- Source: DL 31-C/2026 [corpo] art. 29 n.º 7 a) (vigor 1900-01-01). Transport for trainees: actual public-transport cost, or up to 15 % of IAS per month when public transport is unavailable.
    Source: DL 31-C/2026 [corpo] art. 29 n.º 7 b) (vigor 1900-01-01). Food: public-sector daily allowance on days with ≥ 3 hours of training. -/
def art29TrainingSupport (ias publicTransportCost otherCost dailyFood : Cents)
    (publicTransportUsable : Bool) (trainingHoursPerDay : List Nat) : Cents :=
  let transport := if publicTransportUsable then publicTransportCost
    else max 0 (min otherCost (ias * 15 / 100))
  transport + dailyFood * (trainingHoursPerDay.filter (· ≥ 3)).length

/-- Source: DL 31-C/2026 [corpo] art. 30 (vigor 1900-01-01). At most 3 months, extendable by at most 3 months on a reasoned request and verified continued need.
    Source: DL 31-C/2026 [corpo] art. 25 (vigor 1900-01-01). Independent workers: up to 3 months, extendable, if income directly affected by the calamity. -/
def art30MaxMonths (extensionRequested needVerified : Bool) : Nat :=
  if extensionRequested && needVerified then 6 else 3

/-- Source: DL 31-C/2026 [corpo] art. 25 (vigor 1900-01-01). Eligibility of an independent worker: income directly affected by the calamity (RCM 15-B/2026), subject to IEFP assessment. -/
def art25Eligible (incomeDirectlyAffected iefpAssessmentPositive : Bool) : Bool :=
  incomeDirectlyAffected && iefpAssessmentPositive

/-! ## Art. 28 — conditions -/

/-- Source: DL 31-C/2026 [corpo] art. 28 n.º 1 (vigor 1900-01-01). Cumulative conditions a)–g) (each `Bool` is "met or not applicable").
    Source: DL 31-C/2026 [corpo] art. 28 n.º 2 (vigor 1900-01-01). Independents must also show reduced capacity and sharp income loss.
    Source: DL 31-C/2026 [corpo] art. 28 n.º 4 (vigor 1900-01-01). Required at approval and throughout. -/
structure Art28Conds where
  difficulty : Bool            -- a)
  payObligationsMet : Bool     -- b)
  noDismissals : Bool          -- c)
  claimFiled : Bool            -- d)
  regularised : Bool           -- e)
  noIefpDefault : Bool         -- f)
  accounts : Bool              -- g)

def Art28Conds.all (c : Art28Conds) : Bool :=
  c.difficulty && c.payObligationsMet && c.noDismissals && c.claimFiled && c.regularised &&
    c.noIefpDefault && c.accounts

def art28Eligible (independent : Bool) (c : Art28Conds) (reducedCapacity sharpLoss : Bool) : Bool :=
  c.all && (!independent || (reducedCapacity && sharpLoss))

/-- Source: DL 31-C/2026 [corpo] art. 28 n.º 7 (vigor 1900-01-01). Indemnity must be reported within 5 days of its payment. -/
def art28ReportDeadline (indemnityPaid : Date) : Date := indemnityPaid.addDays 5

/-- Readings of «restituição da diferença de valor entre o montante do apoio e a indemnização». -/
inductive RestitutionReading
  | literalDifference   -- restitute support − indemnity (clipped at 0)
  | overlap             -- restitute min(support, indemnity): no double compensation
  deriving DecidableEq, Repr

/-- Source: DL 31-C/2026 [corpo] art. 28 n.º 7 (vigor 1900-01-01). Amount to restitute when an insurance indemnity with the same purpose is received. -/
def art28Restitution (r : RestitutionReading) (support indemnity : Cents) : Cents :=
  if indemnity ≤ 0 then 0 else
  match r with
  | .literalDifference => max 0 (support - indemnity)
  | .overlap => min support indemnity

/-- Total kept by the beneficiary: support − restitution + indemnity. -/
def art28Kept (r : RestitutionReading) (support indemnity : Cents) : Cents :=
  support - art28Restitution r support indemnity + max 0 indemnity

/-- **Finding, only under the literal reading.** A 1-cent indemnity on a 1 000 € support leaves the
beneficiary with 2 cents, against 1 000 € with no indemnity. -/
theorem art28_n7_literal_cliff :
    art28Kept .literalDifference 100000 0 = 100000 ∧
    art28Kept .literalDifference 100000 1 = 2 := by decide

/-- Literal reading: for 0 < indemnity ≤ support, the beneficiary keeps exactly twice the indemnity. -/
theorem art28_n7_literal_total (s i : Int) (hi : 0 < i) (hle : i ≤ s) :
    art28Kept .literalDifference s i = 2 * i := by
  have hi' : ¬ (i ≤ 0) := by omega
  simp only [art28Kept, art28Restitution, hi', if_false]
  rw [Int.max_eq_right (show (0:Int) ≤ s - i by omega), Int.max_eq_right (show (0:Int) ≤ i by omega)]
  show (s - (s - i) + i : Int) = 2 * i
  omega

/-- Overlap reading: the beneficiary keeps max(support, indemnity). -/
theorem art28_n7_overlap_total (s i : Int) (hi : 0 < i) :
    art28Kept .overlap s i = max s i := by
  have hi' : ¬ (i ≤ 0) := by omega
  simp only [art28Kept, art28Restitution, hi', if_false]
  rw [Int.max_eq_right (show (0:Int) ≤ i by omega)]
  rcases Int.le_total s i with h | h
  · rw [Int.min_eq_left h, Int.max_eq_right h]; show (s - s + i : Int) = i; omega
  · rw [Int.min_eq_right h, Int.max_eq_left h]; show (s - i + i : Int) = s; omega

/-! ## Art. 32 — procedure -/

/-- Source: DL 31-C/2026 [corpo] art. 32 n.º 4 (vigor 1900-01-01). IEFP decides within 10 working days of filing.
    Source: DL 31-C/2026 [corpo] art. 32 n.º 10 (vigor 1900-01-01). Same for extension requests. -/
def art32DecisionDeadline (hol : Date → Bool) (filed : Date) : Date := addWorkingDays hol filed 10

/-- Source: DL 31-C/2026 [corpo] art. 32 n.º 5 (vigor 1900-01-01). Missing documents: 10 extra working days, else refused. -/
def art32MissingDocsRefused (hol : Date → Bool) (notifiedMissing : Date) (supplied : Option Date) : Bool :=
  match supplied with
  | none => true
  | some d => decide (addWorkingDays hol notifiedMissing 10 < d)

/-- Source: DL 31-C/2026 [corpo] art. 32 n.º 6 (vigor 1900-01-01). Acceptance form returned within 10 working days of approval notice, unless justified reason; otherwise the decision lapses. -/
def art32Lapses (hol : Date → Bool) (notified : Date) (returned : Option Date) (justified : Bool) : Bool :=
  !justified &&
  match returned with
  | none => true
  | some d => decide (addWorkingDays hol notified 10 < d)

inductive AbsenceReason | illness | accident | parentalLeave | adoptionLeave | other
  deriving DecidableEq, Repr

/-- Source: DL 31-C/2026 [corpo] art. 32 n.º 7 (vigor 1900-01-01). Extension cannot add new workers, except those absent (illness, accident, parental or adoption leave) who have returned. -/
def art32MayIncludeInExtension (inOriginal : Bool) (absence : Option AbsenceReason) (returned : Bool) : Bool :=
  inOriginal || (returned && match absence with
    | some .other | none => false
    | some _ => true)

/-- Source: DL 31-C/2026 [corpo] art. 32 n.º 1 (vigor 1900-01-01). Opening date published within 5 working days of the IEFP board deliberation. -/
def art32PublicationDeadline (hol : Date → Bool) (deliberation : Date) : Date :=
  addWorkingDays hol deliberation 5

/-! ## Art. 33 — payment -/

/-- Source: DL 31-C/2026 [corpo] art. 33 n.º 1 a) (vigor 1900-01-01). First instalment (current and past months) within 10 working days of receipt of the acceptance form (or, n.º 3, of its addendum for an extension). -/
def art33FirstPaymentDeadline (hol : Date → Bool) (received : Date) : Date :=
  addWorkingDays hol received 10

/-- Source: DL 31-C/2026 [corpo] art. 33 n.º 1 b) (vigor 1900-01-01). Further instalments by the 15th of the month, if tax/SS situation is regularised. -/
def art33InstalmentDue (y m : Nat) (regularised : Bool) : Option Date :=
  if regularised then some (Law.Prazos.passaFim ⟨y, m, 15⟩) else none

/-- 15 March 2026 is a Sunday. -/
example : art33InstalmentDue 2026 3 true = some ⟨2026, 3, 16⟩ := by decide +kernel

/-- Source: DL 31-C/2026 [corpo] art. 33 n.º 3 (vigor 1900-01-01). Extension paid in three equal instalments. -/
def art33ExtensionInstalments (total : Cents) : List Cents := List.replicate 3 (total / 3)

/-- Source: DL 31-C/2026 [corpo] art. 33 n.º 2 (vigor 1900-01-01). Settlement in the month after the last payment (employers). -/
def art33SettlementMonth (lastPaymentMonth : Nat) : Nat := lastPaymentMonth + 1

/-! ## Art. 34 — breach and restitution -/

inductive Breach
  | employmentLevel (postsCut postsTotal : Nat)   -- n.º 2
  | prohibitedDismissal                           -- n.º 3 a)
  | unlawfulDismissal (reinstated : Bool)         -- n.º 3 b)
  | latePay                                       -- n.º 3 c)
  | profitDistribution                            -- n.º 3 d)
  | trainingPlan                                  -- n.º 3 e)
  | falseStatement                                -- n.º 3 f)
  | partialOther (breachMonths totalMonths : Nat) -- n.º 4
  deriving DecidableEq, Repr

/-- How art. 34 n.º 2 / n.º 3 a) cross-references to «artigo 32.º» are read. -/
inductive XRefReading
  | literal     -- art. 32 n.º 1 has no alíneas, n.º 3 no deadline
  | corrected   -- read as art. 31 n.º 1 a)/b), n.º 3
  deriving DecidableEq, Repr

/-- Source: DL 31-C/2026 [corpo] art. 31 n.º 3 (vigor 1900-01-01). A drop in the employment level must be restored by the end of the second month after the drop. -/
def art31RestorationDeadline (dropMonth : Nat) : Nat := dropMonth + 2

/-- Source: DL 31-C/2026 [corpo] art. 34 n.º 2 (vigor 1900-01-01). Restoration window applicable to an employment-level drop. -/
def art34RestorationWindow (x : XRefReading) (dropMonth : Nat) : Option Nat :=
  match x with
  | .literal => none
  | .corrected => some (art31RestorationDeadline dropMonth)

/-- Source: DL 31-C/2026 [corpo] art. 34 n.º 2 (vigor 1900-01-01). The incentive is lost unless the level is restored within the window. -/
def art34LevelLost (x : XRefReading) (dropMonth : Nat) (restoredIn : Option Nat) : Bool :=
  match art34RestorationWindow x dropMonth, restoredIn with
  | some w, some r => decide (w < r)
  | _, _ => true

/-- Source: DL 31-C/2026 [corpo] art. 34 n.º 1 (vigor 1900-01-01). Restitution of the amounts received (`received`), total or proportional.
    Source: DL 31-C/2026 [corpo] art. 34 n.º 3 (vigor 1900-01-01). Total restitution cases a)–f).
    Source: DL 31-C/2026 [corpo] art. 34 n.º 4 (vigor 1900-01-01). Other partial breaches: proportional. -/
def art34Restitution (x : XRefReading) (received : Cents) : Breach → Cents
  | .employmentLevel cut tot => if tot = 0 then 0 else received * cut / tot
  | .prohibitedDismissal =>
      match x with
      | .corrected => received
      | .literal => 0   -- the wrong reference to the letter; the n.º 1/4 regime is not quantified
  | .unlawfulDismissal reinstated => if reinstated then 0 else received
  | .latePay | .profitDistribution | .trainingPlan | .falseStatement => received
  | .partialOther b tot => if tot = 0 then 0 else received * b / tot

/-- **Finding** (n.º 2, wrong reference). The model with the reference to art. 32 taken to the
letter has no restoration period; the one with art. 31 has it. The period of art. 31 n.º 3 applies
by itself, so the first is not what the law gives. -/
theorem art34_literal_vs_corrected_restoration :
    art34LevelLost .corrected 3 (some 5) = false ∧ art34LevelLost .literal 3 (some 5) = true := by
  decide

/-- **Finding** (n.º 3 a), wrong reference). The model with the reference to art. 32 taken to the
letter gives no total restitution; the one with art. 31 does. The norm names the prohibited conduct,
so the first is not what the law gives. -/
theorem art34_literal_vs_corrected_dismissal (received : Int) (h : 0 < received) :
    art34Restitution .literal received .prohibitedDismissal
      < art34Restitution .corrected received .prohibitedDismissal := by
  show (0:Int) < received; exact h

/-- Source: DL 31-C/2026 [corpo] art. 34 n.º 5 (vigor 1900-01-01). Restitution within 60 consecutive days of notification. -/
def art34PaymentDeadline (notified : Date) : Date := notified.addDays 60

inductive InterestReading | fromNotification | fromDeadline
  deriving DecidableEq, Repr

/-- Source: DL 31-C/2026 [corpo] art. 34 n.º 5 (vigor 1900-01-01). Days of late-payment interest at the legal rate. -/
def art34InterestDays (r : InterestReading) (notified paid : Date) : Nat :=
  match r with
  | .fromNotification => paid.toDays - notified.toDays
  | .fromDeadline => paid.toDays - (art34PaymentDeadline notified).toDays

/-- Source: DL 31-C/2026 [corpo] art. 34 n.º 6 (vigor 1900-01-01). Not regularised voluntarily within the deadline: coercive collection. -/
def art34CoerciveCollection (notified : Date) (paid : Option Date) : Bool :=
  match paid with
  | none => true
  | some p => decide (art34PaymentDeadline notified < p)

theorem art34_interest_readings_differ :
    art34InterestDays .fromNotification ⟨2026, 6, 1⟩ ⟨2026, 7, 1⟩ = 30 ∧
    art34InterestDays .fromDeadline ⟨2026, 6, 1⟩ ⟨2026, 7, 1⟩ = 0 ∧
    art34CoerciveCollection ⟨2026, 6, 1⟩ (some ⟨2026, 7, 1⟩) = false := by decide

/-! ## Art. 36 — guide and forms -/

/-- Source: DL 31-C/2026 [corpo] art. 36 n.º 2 (vigor 1900-01-01). IEFP guide and forms within 5 working days of entry into force. -/
def art36GuideDeadline (hol : Date → Bool) : Date := addWorkingDays hol entradaEmVigor 5

/-- With no holidays, 5 working days from Friday 2026-02-06 is Friday 2026-02-13. -/
theorem art36_deadline_no_holidays : art36GuideDeadline noHolidays = ⟨2026, 2, 13⟩ := by
  decide +kernel

/-! ## Art. 39 — training plan -/

/-- Source: DL 31-C/2026 [corpo] art. 39 n.º 2 (vigor 1900-01-01). Modular training; at most 75 % of total hours outside the CNQ catalogue. -/
def art39HoursOk (totalHours extraCatalogueHours : Nat) : Bool :=
  extraCatalogueHours ≤ totalHours && 100 * extraCatalogueHours ≤ 75 * totalHours

/-- Source: DL 31-C/2026 [corpo] art. 39 n.º 4 (vigor 1900-01-01). In affected municipalities, with prior IEFP authorisation, groups of 10 to 30 trainees.
    Source: DL 31-C/2026 [corpo] art. 39 n.º 5 (vigor 1900-01-01). Smaller or larger groups if duly reasoned, pedagogical conditions assured and IEFP authorises. -/
def art39GroupOk (size : Nat) (affectedMunicipality priorAuth reasoned pedagogyOk iefpAuth
    generalRegimeAllows : Bool) : Bool :=
  generalRegimeAllows ||
  (affectedMunicipality && priorAuth && decide (10 ≤ size ∧ size ≤ 30)) ||
  (reasoned && pedagogyOk && iefpAuth)

/-- Source: DL 31-C/2026 [corpo] art. 39 n.º 8 (vigor 1900-01-01). The plan runs within the incentive period (months). -/
def art39WithinIncentive (incStart incMonths planStart planEnd : Nat) : Bool :=
  incStart ≤ planStart && planEnd ≤ incStart + incMonths && planStart ≤ planEnd

end Law.Acts.DL_31_C_2026.P007
