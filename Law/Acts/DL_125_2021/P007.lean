import Law.Common

/-!
# DL 125/2021 (pagamento em prestações de dívidas de imposto), batch 007

Text from `data/dre.sqlite3`, act key `DL 125/2021`, ctx `corpo`.

## Articles formalized
* art. 3 — up to 36 monthly instalments; the monthly instalment may not fall below ¼ UC, measured on the principal
  without juros de mora.
* art. 5 — electronic request within 15 days after the end of the voluntary payment period, with three mandatory
  items; the alternative request for immediate execution once that period has ended.
* art. 6 — guarantee (hipoteca or autonomous first-demand guarantee): amount = debt + interest to the plan's end,
  coverage = plan period + 3 months, 15-day deadline (hipoteca up to 30), lapse of the authorisation, the three
  dispensations of n.º 5.
* art. 8 — due dates (end of the month following authorisation, then month by month), interest per instalment,
  default (acceleration and certidão unless paid before it is issued), late-but-cured payment, guarantor call.
* art. 9 — automatic plans: cumulative conditions (voluntary phase, €5 000 / €10 000, no request).
* art. 10 — automatic plan created after the request window, with the maximum admissible count (≤ 36, ≥ ¼ UC).
* arts. 16, 16-A, 16-B — the 2022 deferral regimes (3 or 6 instalments; months remaining to end-2022; Nov/Dec 2022
  IVA plus the half third payment on account of IRC), kept to compare with the permanent art. 16-C.
* art. 16-C — IVA (CIVA art. 27 n.º 1): up to three instalments ≥ €25, capped in the second semester by the months
  remaining to year end; no guarantee; regularised status; request by the periodic-return deadline.

## Modelling choices and readings
* Money in cents. The UC is a parameter `uc`. Instalments are equal (art. 7 n.º 2, read from the DB), so "prestação
  mensal não inferior a ¼ UC" is `uc * n ≤ 4 * principal` (exact, no rounding) and "≥ €25" is `2500 * n ≤ amount`.
* `admissibleCount` (art. 10) is the largest admissible count, `min 36 ⌊4·principal/uc⌋`; `autoCount_max` and
  `autoCount_admissible` show it is exactly the maximum of art. 3. A principal below ¼ UC admits no plan
  (`no_plan_below_quarter_uc`): harmless (the debt is tiny), noted, not a finding.
* Art. 8 n.º 4 says "até à sua emissão", n.º 5 "antes da extração": payment on the very day of the certidão is
  read as curing (`≤`); the same-day case is the only point where the two wordings could diverge.
* "Número de meses restantes até ao final do ano" (16-A, 16-C) has two readings: counting the current month or not
  (`inclusive`). `remaining_readings_differ` shows they differ for every month, and under the exclusive reading a
  December IVA obligation can get no plan under art. 16-C (`dec_exclusive_no_plan`). Noted as an ambiguity.
* Art. 6 n.º 5 c) (automatic plans) is redundant for dispensation: every art. 9-eligible debt already meets n.º 5 a)
  because the thresholds coincide (`auto_plan_meets_threshold_dispensation`). Noted, not a finding.
* Art. 16 n.º 3 restricts only "o regime previsto no n.º 1"; the n.º 2 regime (CIVA art. 27 n.º 1 b)) has no
  eligibility test (`art16_n2_no_eligibility`). Read as intended (n.ºs 4-6 are revoked), noted.
* Art. 16-B n.º 3 says "sem juros" without "ou penalidades" (unlike 16, 16-A, 16-C): not modelled.
* Art. 16-C caps the count at 3 (half the 6 of the 2022 art. 16) and in the second semester never exceeds the
  count of art. 16-A for the same month (`art16C_vs_16`, `art16C_le_16A`).
* Art. 9 is shown with vigor 2026-08-05; its amendment note says "com efeitos a partir de 2027-01-01".

## Findings
* Art. 6 n.º 4: when the guarantee is not presented in time the authorisation lapses, "aplicando-se o disposto no
  n.º 3 do artigo seguinte". Art. 7 n.º 3 (current text, rewritten by DL 49/2025 art. 13) only says the approved plan
  "pode ser consultado pelo devedor" on the Portal; the notification and extraction of the certidão de dívida is in
  art. 7 n.º 4. Read literally, the cross-reference attaches no consequence to the lapse
  (`art6n4_reference_yields_no_certidao`). Depends on reading the reference as importing the consequence of the
  cited paragraph; the DB does not show the pre-2025 text of art. 7, so the cause (renumbering) is not verified.

## Left out
* Art. 6 n.º 6, art. 8 n.º 1, art. 10 n.º 2 (competence, where the payment documents are obtained).
* Art. 15 (COVID regime for executions instituted in 2022, request by 31 January 2022): triaged `superseded`.
* Art. 16-B n.º 2 / art. 16 n.º 3 a): the SME tests of DL 372/2007 are `Bool` inputs.
-/

namespace Law.Acts.DL_125_2021.P007

open Law

/-! ## Art. 3 — instalment count and floor -/

/-- Source: DL 125/2021 [corpo] art. 3 n.º 1 (vigor 1900-01-01). At most 36 monthly instalments. -/
def maxInstalments : Nat := 36

/-- Source: DL 125/2021 [corpo] art. 3 n.º 2 (vigor 1900-01-01). Count `n` is admissible iff `1 ≤ n ≤ 36` and the
equal monthly instalment `principal / n` is at least ¼ UC; per n.º 3 `principal` excludes juros de mora. -/
def admissible (uc principal : Cents) (n : Nat) : Bool :=
  1 ≤ n && n ≤ maxInstalments && decide (uc * (n : Int) ≤ 4 * principal)

/-- Fewer instalments stay admissible. -/
theorem admissible_down (uc p : Cents) (n m : Nat) (huc : 0 ≤ uc) (hm : 1 ≤ m) (hmn : m ≤ n)
    (h : admissible uc p n = true) : admissible uc p m = true := by
  unfold Cents at *
  simp only [admissible, maxInstalments, Bool.and_eq_true, decide_eq_true_eq] at *
  obtain ⟨⟨_, h2⟩, h3⟩ := h
  refine ⟨⟨hm, by omega⟩, ?_⟩
  have : uc * (m : Int) ≤ uc * (n : Int) := Int.mul_le_mul_of_nonneg_left (by omega) huc
  exact Int.le_trans this h3

/-- A principal below ¼ UC admits no instalment plan at all. -/
theorem no_plan_below_quarter_uc (uc p : Cents) (hp : 0 ≤ p) (h : 4 * p < uc) (n : Nat) : admissible uc p n = false := by
  unfold Cents at *
  cases n with
  | zero => simp [admissible]
  | succ k =>
    simp only [admissible, Bool.and_eq_false_iff, decide_eq_false_iff_not]
    right
    have : uc ≤ uc * ((k + 1 : Nat) : Int) := by
      have : (1 : Int) ≤ ((k + 1 : Nat) : Int) := by omega
      have h0 : 0 ≤ uc := by omega
      calc uc = uc * 1 := by omega
        _ ≤ _ := Int.mul_le_mul_of_nonneg_left this h0
    exact Int.not_le.mpr (Int.lt_of_lt_of_le h this)

/-! ## Art. 5 — the request -/

/-- Source: DL 125/2021 [corpo] art. 5 n.º 1 (vigor 1900-01-01). A request is valid if filed electronically no later
than 15 days after the end of the voluntary payment period and stating the applicant, the nature of the debt and the
number of instalments wanted. -/
def requestValid (voluntaryEnd filed : Date) (electronic hasId hasNature hasCount : Bool) : Bool :=
  electronic && hasId && hasNature && hasCount && decide (filed ≤ voluntaryEnd.addDays 15)

/-- Source: DL 125/2021 [corpo] art. 5 n.º 2 (vigor 1900-01-01). Instead, the debtor may ask for immediate
execution once the voluntary payment period has ended. -/
def mayRequestImmediateExecution (voluntaryEnd today : Date) : Bool := decide (voluntaryEnd < today)

/-! ## Art. 6 — guarantee -/

inductive Person | singular | colectiva
  deriving DecidableEq, Repr

/-- Source: DL 125/2021 [corpo] art. 6 n.º 5 a) (vigor 1900-01-01). Dispensation threshold: €5 000 (singular),
€10 000 (colectiva). -/
def dispensationThreshold : Person → Cents
  | .singular => 500000
  | .colectiva => 1000000

/-- Source: DL 125/2021 [corpo] art. 6 n.º 5 (vigor 1900-01-01). Guarantee dispensed if a) debt ≤ threshold, or
b) ≤ 12 instalments wanted, or c) the plan is created automatically (art. 9). -/
def guaranteeDispensed (p : Person) (debt : Cents) (n : Nat) (automatic : Bool) : Bool :=
  decide (debt ≤ dispensationThreshold p) || decide (n ≤ 12) || automatic

/-- Source: DL 125/2021 [corpo] art. 6 n.º 2 (vigor 1900-01-01). Guarantee amount: debt plus juros de mora up to
the end of the plan. -/
def guaranteeAmount (debt interestToPlanEnd : Cents) : Cents := debt + interestToPlanEnd

/-- Source: DL 125/2021 [corpo] art. 6 n.º 3 (vigor 1900-01-01). Coverage in months: the plan period plus three. -/
def guaranteeCoverMonths (planMonths : Nat) : Nat := planMonths + 3

inductive GuaranteeKind | hipoteca | autonomous
  deriving DecidableEq, Repr

/-- Source: DL 125/2021 [corpo] art. 6 n.º 3 (vigor 1900-01-01). Days from notification of the plan to present the
guarantee: 15, which for a hipoteca may be extended up to 30. -/
def guaranteeDeadlineDays (k : GuaranteeKind) (extended : Bool) : Nat :=
  if k = .hipoteca ∧ extended = true then 30 else 15

/-- Source: DL 125/2021 [corpo] art. 6 n.º 4 (vigor 1900-01-01). The authorisation lapses when a required
guarantee is not presented by the deadline counted from notification. -/
def authorisationLapses (dispensed : Bool) (notified : Date) (presented : Option Date) (k : GuaranteeKind)
    (extended : Bool) : Bool :=
  !dispensed &&
    match presented with
    | none => true
    | some d => decide (notified.addDays (guaranteeDeadlineDays k extended) < d)

/-- Effects of the paragraphs of art. 7 (current text), as needed to read the cross-reference of art. 6 n.º 4. -/
inductive Art7Effect | autoApproval | equalInstalments | planConsultable | notifyAndCertidao | none
  deriving DecidableEq, Repr

/-- Source: DL 125/2021 [corpo] art. 7 n.º 3 (vigor 2025-07-01). Effect of each paragraph of art. 7: n.º 1 automatic
approval, n.º 2 equal instalments, n.º 3 plan consultable on the Portal, n.º 4 notification and certidão de dívida. -/
def art7Effect : Nat → Art7Effect
  | 1 => .autoApproval
  | 2 => .equalInstalments
  | 3 => .planConsultable
  | 4 => .notifyAndCertidao
  | _ => .none

/-- Source: DL 125/2021 [corpo] art. 6 n.º 4 (vigor 1900-01-01). The paragraph of the following article applied
on lapse: "n.º 3 do artigo seguinte". -/
def art6n4Reference : Nat := 3

/-- Finding: literally, the lapse imports the plan-consultation clause, not the certidão de dívida of art. 7 n.º 4. -/
theorem art6n4_reference_yields_no_certidao :
    art7Effect art6n4Reference = .planConsultable ∧ art7Effect art6n4Reference ≠ .notifyAndCertidao ∧
    art7Effect 4 = .notifyAndCertidao := by decide

/-- A plan of at most 12 instalments never needs a guarantee, whatever the amount. -/
theorem short_plan_no_guarantee (p : Person) (debt : Cents) (n : Nat) (a : Bool) (h : n ≤ 12) :
    guaranteeDispensed p debt n a = true := by
  simp [guaranteeDispensed, h]

/-- Above the threshold, a guarantee is required only from 13 instalments on (for requested plans). -/
theorem guarantee_needed_iff (p : Person) (debt : Cents) (n : Nat) (h : dispensationThreshold p < debt) :
    guaranteeDispensed p debt n false = false ↔ 13 ≤ n := by
  unfold Cents at *
  simp only [guaranteeDispensed, Bool.or_false, Bool.or_eq_false_iff, decide_eq_false_iff_not]
  have : ¬ debt ≤ dispensationThreshold p := Int.not_le.mpr h
  constructor
  · intro ⟨_, h2⟩; omega
  · intro h2; exact ⟨this, by omega⟩

/-! ## Art. 8 — payment -/

/-- Last day of month `m` of year `y`. -/
def endOfMonth (y m : Nat) : Date := ⟨y, m, Date.daysInMonth y m⟩

/-- Year and month `k` months after `(y, m)`, `1 ≤ m ≤ 12`. -/
def monthShift (y m k : Nat) : Nat × Nat := (y + (m - 1 + k) / 12, (m - 1 + k) % 12 + 1)

/-- Source: DL 125/2021 [corpo] art. 8 n.º 2 (vigor 1900-01-01). Instalment `i` (1-based) is due by the end of the
`i`-th month after the month of authorisation of the plan. -/
def dueDate (authorised : Date) (i : Nat) : Date :=
  let ym := monthShift authorised.y authorised.m i
  endOfMonth ym.1 ym.2

/-- Source: DL 125/2021 [corpo] art. 8 n.º 3 (vigor 1900-01-01). Amount payable for an instalment: the instalment plus
juros de mora on it from the end of the voluntary period to the month of payment (interest is a parameter). -/
def instalmentPayable (instalment interest : Cents) : Cents := instalment + interest

inductive PaymentOutcome | onTime | curedLate | acceleratedCertidao
  deriving DecidableEq, Repr

/-- Source: DL 125/2021 [corpo] art. 8 n.º 4 (vigor 1900-01-01). Missing a due date accelerates the remaining
instalments and leads to a certidão de dívida unless payment is made up to its issue; per n.º 5 such late payment
carries juros de mora to the payment date, added to the last instalment. -/
def paymentOutcome (due : Date) (paid : Option Date) (certidao : Option Date) : PaymentOutcome :=
  match paid with
  | some p =>
    if p ≤ due then .onTime
    else match certidao with
      | none => .curedLate
      | some c => if p ≤ c then .curedLate else .acceleratedCertidao
  | none => .acceleratedCertidao

/-- Source: DL 125/2021 [corpo] art. 8 n.º 5 (vigor 1900-01-01). Last instalment after a cured late payment: the
extra juros de mora to the payment date are added to it. -/
def lastInstalmentAfterCure (last extraInterest : Cents) : Cents := last + extraInterest

/-- Source: DL 125/2021 [corpo] art. 8 n.º 6 (vigor 1900-01-01). The guarantor, notified before the certidão, must
pay within 15 days the remaining debt up to the guaranteed amount; otherwise it is jointly liable for that amount. -/
def guarantorCall (remaining guaranteed : Cents) : Cents := min remaining guaranteed

/-- Source: DL 125/2021 [corpo] art. 8 n.º 6 (vigor 1900-01-01). The guarantor's 15-day payment deadline. -/
def guarantorDeadline (notified : Date) : Date := notified.addDays 15

theorem guarantor_bounded (r g : Cents) : guarantorCall r g ≤ g ∧ guarantorCall r g ≤ r := by
  unfold Cents at *
  simp only [guarantorCall]; omega

/-! ## Arts. 9 and 10 — automatic plans -/

/-- Source: DL 125/2021 [corpo] art. 9 n.º 1 (vigor 2026-08-05). Automatic plan, without request or guarantee, when
cumulatively: a) the debt is in voluntary collection, b) it is ≤ €5 000 / €10 000, c) no request was filed. -/
def autoPlanEligible (voluntaryPhase : Bool) (p : Person) (debt : Cents) (requested : Bool) : Bool :=
  voluntaryPhase && decide (debt ≤ dispensationThreshold p) && !requested

/-- Art. 6 n.º 5 c) adds nothing: every art. 9 debt is already dispensed under n.º 5 a). -/
theorem auto_plan_meets_threshold_dispensation (v : Bool) (p : Person) (debt : Cents) (r : Bool) (n : Nat)
    (h : autoPlanEligible v p debt r = true) : guaranteeDispensed p debt n false = true := by
  simp only [autoPlanEligible, Bool.and_eq_true, decide_eq_true_eq] at h
  simp [guaranteeDispensed, h.1.2]

/-- Source: DL 125/2021 [corpo] art. 10 n.º 1 (vigor 2025-07-01). Count of the automatic plan: the maximum admissible,
at most 36, with monthly instalment ≥ ¼ UC (`uc > 0`). -/
def autoCount (uc principal : Cents) : Nat := min maxInstalments (4 * principal / uc).toNat

/-- Source: DL 125/2021 [corpo] art. 10 n.º 1 (vigor 2025-07-01). The AT creates the plan once the request window of
art. 5 (15 days after the voluntary period) has ended. -/
def autoPlanCreatable (voluntaryEnd today : Date) : Bool := decide (voluntaryEnd.addDays 15 < today)

theorem autoCount_max (uc p : Cents) (huc : 0 < uc) (n : Nat) (h : admissible uc p n = true) :
    n ≤ autoCount uc p := by
  simp only [admissible, maxInstalments, Bool.and_eq_true, decide_eq_true_eq] at h
  obtain ⟨⟨_, h2⟩, h3⟩ := h
  have hd : (n : Int) ≤ 4 * p / uc := by
    rw [Int.le_ediv_iff_mul_le huc]; rw [Int.mul_comm]; exact h3
  simp only [autoCount, maxInstalments]
  omega

theorem autoCount_admissible (uc p : Cents) (huc : 0 < uc) (h1 : 1 ≤ autoCount uc p) :
    admissible uc p (autoCount uc p) = true := by
  simp only [admissible, maxInstalments, Bool.and_eq_true, decide_eq_true_eq]
  have hle : autoCount uc p ≤ 36 := Nat.min_le_left _ _
  refine ⟨⟨h1, hle⟩, ?_⟩
  have hq : ((autoCount uc p : Nat) : Int) ≤ 4 * p / uc := by
    simp only [autoCount, maxInstalments] at h1 ⊢; omega
  have := (Int.le_ediv_iff_mul_le huc).mp hq
  rw [Int.mul_comm]; exact this

/-! ## Arts. 16, 16-A, 16-B, 16-C — deferral regimes -/

/-- Months remaining to the end of the year from month `m`; `inclusive` counts month `m` itself. -/
def remainingMonths (m : Nat) (inclusive : Bool) : Nat := if inclusive then 13 - m else 12 - m

theorem remaining_readings_differ (m : Nat) (h : m ≤ 12) :
    remainingMonths m true = remainingMonths m false + 1 := by
  simp [remainingMonths]; omega

inductive Obligation | irs98 | irc94 | iva27a | iva27b
  deriving DecidableEq, Repr

/-- Source: DL 125/2021 [corpo] art. 16 n.º 3 (vigor 2022-03-26). Eligibility for the n.º 1 regime: 2020 turnover
within SME limits, or main activity in accommodation/restaurants, transport or culture, or start on/after
2021-01-01. -/
def art16Eligible (sme2020 sector startedSince2021 : Bool) : Bool := sme2020 || sector || startedSince2021

/-- Source: DL 125/2021 [corpo] art. 16 n.º 1 (vigor 2022-03-26). First-semester 2022 plan: 3 or 6 monthly instalments
of at least €25 each; n.º 1 obligations need n.º 3 eligibility, the n.º 2 one (CIVA art. 27 n.º 1 b)) does not;
per n.º 7 d) the taxpayer must be regularised and per n.º 7 c) no guarantee is needed. -/
def art16Plan (o : Obligation) (year month : Nat) (eligible regularised : Bool) (amount : Cents) (n : Nat) : Bool :=
  year == 2022 && 1 ≤ month && month ≤ 6 && regularised && (n == 3 || n == 6) &&
    decide (2500 * (n : Int) ≤ amount) && (o == .iva27b || eligible)

theorem art16_n2_no_eligibility (y m : Nat) (r : Bool) (a : Cents) (n : Nat) :
    art16Plan .iva27b y m false r a n = art16Plan .iva27b y m true r a n := by
  simp [art16Plan]

/-- Source: DL 125/2021 [corpo] art. 16-A n.º 1 (vigor 2022-06-30). Second-semester 2022 plan: instalments of at least
€25, their number being the months remaining to the end of 2022; regularised status (n.º 2 d)). -/
def art16APlan (year month : Nat) (inclusive regularised : Bool) (amount : Cents) (n : Nat) : Bool :=
  year == 2022 && 7 ≤ month && month ≤ 12 && regularised && n == remainingMonths month inclusive &&
    1 ≤ n && decide (2500 * (n : Int) ≤ amount)

/-- Source: DL 125/2021 [corpo] art. 16-B n.º 1 (vigor 2022-12-22). Part of the third IRC payment on account
(period starting on or after 2022-01-01) that may be dispensed: half, for cooperatives, SMEs or small mid caps; under
n.º 2, for groups only if every member qualifies. -/
def art16BDispensed (thirdPayment : Cents) (qualifies : Bool) (groupMembersQualify : List Bool) : Cents :=
  if qualifies && groupMembersQualify.all id then thirdPayment / 2 else 0

/-- Source: DL 125/2021 [corpo] art. 16-B n.º 3 (vigor 2022-12-22). November/December 2022 IVA plan: 3 or 6 monthly
instalments of at least €25 for the n.º 1 taxpayers, regularised (via 16-A n.º 2 d)). -/
def art16BPlan (year month : Nat) (qualifies regularised : Bool) (amount : Cents) (n : Nat) : Bool :=
  year == 2022 && (month == 11 || month == 12) && qualifies && regularised && (n == 3 || n == 6) &&
    decide (2500 * (n : Int) ≤ amount)

/-- Source: DL 125/2021 [corpo] art. 16-C n.º 1 (vigor 2025-07-01). Maximum count: three in the first semester; in
the second, three but not more than the months remaining to year end. -/
def art16CMax (month : Nat) (inclusive : Bool) : Nat :=
  if month ≤ 6 then 3 else min 3 (remainingMonths month inclusive)

/-- Source: DL 125/2021 [corpo] art. 16-C n.º 2 (vigor 2025-07-01). IVA (CIVA art. 27 n.º 1) plan: `1 ≤ n ≤ max`,
instalments ≥ €25, requested electronically by the periodic-return deadline (b), no guarantee (c), regularised (d). -/
def art16CPlan (month : Nat) (inclusive requestedInTime regularised : Bool) (amount : Cents) (n : Nat) : Bool :=
  1 ≤ month && month ≤ 12 && requestedInTime && regularised && 1 ≤ n && n ≤ art16CMax month inclusive &&
    decide (2500 * (n : Int) ≤ amount)

/-- Under the exclusive reading, a December obligation can get no plan under art. 16-C. -/
theorem dec_exclusive_no_plan (r g : Bool) (a : Cents) (n : Nat) : art16CPlan 12 false r g a n = false := by
  simp [art16CPlan, art16CMax, remainingMonths]; omega

/-- The readings of art. 16-C n.º 1 c) differ exactly in October, November and December. -/
theorem art16C_readings_differ_months :
    ∀ m ∈ List.range 13, (art16CMax m true ≠ art16CMax m false ↔ m = 10 ∨ m = 11 ∨ m = 12) := by decide

/-- 16-C allows at most 3 instalments, half the maximum of the 2022 art. 16. -/
theorem art16C_vs_16 (m : Nat) (i r g : Bool) (a : Cents) (n : Nat) (h : art16CPlan m i r g a n = true) :
    n ≤ 3 ∧ (art16Plan .iva27b 2022 1 false true (2500 * 6) 6 = true) := by
  simp only [art16CPlan, art16CMax, Bool.and_eq_true, decide_eq_true_eq] at h
  refine ⟨?_, by decide⟩
  obtain ⟨⟨_, h5⟩, _⟩ := h
  split at h5 <;> omega

/-- In the second semester 16-C never allows more instalments than 16-A's count for the same month and reading. -/
theorem art16C_le_16A (m : Nat) (i : Bool) (h : 7 ≤ m) : art16CMax m i ≤ remainingMonths m i := by
  simp only [art16CMax]; split <;> omega

end Law.Acts.DL_125_2021.P007
