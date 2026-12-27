import Law.Common
import Law.Prazos.Suspensos

/-!
# Varios batch 2072: SSAP socio-economic support, Julgado de Paz hours, CSI health benefits financing,
# GNR medal, consortium bodies, IG «Alentejano» wines, CPV remuneration, IRS e-filing, LNG terminal,
# qualification certificates, cogeneration reference tariff

## Articles formalized
* Portaria 1488/2008 art. 5 (non-reimbursable support: income insufficiency via capitação vs RSI, purposes, cap
  5 × IAS), art. 6 (reimbursable support: not insufficient and repayment does not make the beneficiary insufficient,
  purposes, cap 6,5 × IAS), art. 11 (60-day proof of use).
* Portaria 1417-A/2008 anexo art. 2 (functioning and attendance hours of the Julgado de Paz, per county).
* Portaria 1391/2009 art. 1, 2 (50 % split between social security and ACSS), art. 3 (communication by day 15 of
  the following month, transfer by the penultimate business day), art. 3-A (CSI medicines: communication by day 15,
  transfer by the penultimate day of the same month).
* Portaria 1179/2009 anexo art. 12 (loss of the right to wear the medal).
* Portaria 1371/2009 art. 7 (conselho de curadores), art. 10 (conselho diretivo, unanimity), art. 12 (fiscal único).
* Portaria 276/2010 art. 7 (minimum natural alcohol of musts), art. 8 (minimum acquired alcohol of wines).
* Portaria 1057/2010 art. 1 (coefficient Z = 43 for concentrated PV ≤ 1 MW within 11 MW national cap; VRD for 12 years).
* Portaria 1303/2010 art. 2 (mandatory electronic filing of IRS Modelo 3), art. 3 (30-day correction period).
* Portaria 157/2011 art. 4 (new members appointed within 30 days).
* Portaria 137/2011 art. 1-A (LNG reloading: priority, costs, 90/10 revenue splits, semester energy balance).
* Portaria 199/2011 art. 2 (n.º 5 final-exam mention, n.º 6 capitalisation, n.º 7 90-day migration, n.º 8-9 issuer).
* Portaria 284/2011 art. 1 (annual reduction of the reference tariff, 2012 tariffs).

## Modelling choices and readings
* 1488/2008 art. 5 n.º 2-3: "rendimento per capita inferior ao RSI" is compared exactly, without division:
  `net - expenses < rsi * persons` (persons > 0). Income, expenses and RSI are in the same period unit (caller's).
  Art. 6 n.º 1: "as condições de reembolso o não coloquem nessa situação" is read as: the capitação recomputed with
  the repayment instalment added to the expenses is still not below the RSI.
* 1488/2008 art. 11: the 60 days run from the payment of the support (parameter); day of payment not counted.
* 1417-A/2008: times in minutes after midnight; intervals half-open `[open, close)`; Monday–Friday is
  `weekday < 5` (0 = Monday).
* 1391/2009 art. 3: business days exclude Saturdays, Sundays and a caller-supplied holiday predicate.
  50 % shares are exact (`scaled`, units of 10⁻⁵ cent).
* 1391/2009 arts. 3 and 3-A: the fixed dates for an act (day 15, penultimate day) pass from a Sunday
  or holiday to the next working day (`passaFim`; DL 47344/1966 [anexo] arts. 279 e) and 296); a
  Saturday does not move them. The other reading, that the named day is the last one even then, is
  not followed. Municipal holidays are not in the calendar, and the periods in days of the other
  diplomas are not moved.
* 1179/2009 art. 12: n.º 1 grounds are computed; n.º 3 makes the loss effective only on the comandante-geral's
  decision, which is a `Bool` input (n.º 1 is read as the list of grounds, n.º 3 as the constitutive act).
* 1371/2009 art. 7 n.º 3: at most three of the six curators may be renewed, and only once (max 10 years).
* 1057/2010 art. 1: power in kW; "até um limite ... de 11 MW" is read as cumulative installed power including the
  new plant ≤ 11 000 kW. The 12 years end on the same calendar day 12 years after the licence date (exclusive).
* 1303/2010 art. 2 n.º 2: the € 10 000 threshold is read as applying both to accounting-based and simplified-regime
  income (`eFilingMandatory`); the other reading (threshold only for the simplified regime) differs exactly for
  accounting-based income ≤ € 10 000 (`threshold_readings_differ`).
* 157/2011 art. 4: "30 dias sucessivos, contados a partir da data da entrada em vigor": day of entry not counted.
* 199/2011 art. 2 n.º 7: the 90 days run from the publication date 2011-05-19 (DB header).

## Findings
* `art3A_communication_named_day_precedes_payments`,
  `art3A_transfer_named_day_precedes_last_day_payments` (depends on the reading): by Portaria
  1391/2009 art. 3-A b), ACSS «comunica até ao dia 15 de cada mês ao IGFSS, I. P., o valor dos
  pagamentos efetuados no próprio mês»; by a), IGFSS «transfere, até ao penúltimo dia de cada mês»,
  50 % of the benefits «pagos nesse mesmo mês pelo orçamento da saúde». If these are all the
  payments of the month, those made after day 15 cannot be in the communication, nor those of the
  last day in the transfer. If they are payments of the health budget already processed for that
  month by those dates, the value is known in time and the defect disappears. No paragraph says
  which. Art. 3, for the other regime, uses «o valor dos pagamentos efectuados no mês anterior». The
  theorems are about the days the article names. When one is a Sunday or holiday the act may still
  be done on the next working day, which in that month shortens the gap, and closes it for the
  transfer when that day is the last of the month (August 2026); in September 2026 both named days
  stand.

## Notes (not findings)
* 1488/2008: the two kinds of support are mutually exclusive (`support_kinds_exclusive`). A beneficiary who is not
  insufficient but whom repayment would make insufficient gets neither (`support_gap_by_repayment`); and an
  insufficient beneficiary facing funeral, unemployment or housing costs has no purpose under art. 5 and is excluded
  from art. 6 (`insufficient_funeral_no_support`). These are the regulation's design, recorded here.
* 1179/2009 art. 12: n.º 1 «Perde» (automatic) sits alongside n.º 3 «No caso do comandante-geral decidir pela perda»
  (discretionary); read as grounds + constitutive decision.
* 276/2010 art. 7 sets no natural-alcohol minimum for rosé musts, while art. 8 sets one for rosé wines
  (`rose_must_has_no_minimum`). Licoroso and espumante wines have higher minima than their musts (fortification /
  second fermentation), so these are not inconsistencies.
* 284/2011: the 2012 tariffs imply pre-reduction values of 380 and 220 €/MWh (`implied_previous_tariffs`).

## Left out
1488/2008 art. 15 and 1375/2009 art. 2 (organisational), 29/2011 art. 1 (expired 2011-12-31): see triage.
1303/2010 art. 2 n.º 1, 3 and art. 3 n.º 1 (forms, passwords, upload steps), 199/2011 art. 2 n.º 1-4, 10 (which
annex model each course uses), 137/2011 art. 1-A n.º 1, 3-5, 10 (soft-law guidance, communications to ERSE, audits).
-/

namespace Law.Acts.Varios.P2072

open Law

/-! ## Portaria 1488/2008 — SSAP socio-economic support -/

/-- Household data for the capitação of art. 5 n.º 3. -/
structure Household where
  netIncome : Cents
  expenses : Cents
  persons : Nat
  deriving Repr

/-- Source: Portaria 1488/2008 [corpo] art. 5 n.º 2-3 (vigor 1900-01-01). Insufficiency: (net income − expenses)/persons < RSI, compared exactly as net − expenses < RSI × persons. -/
def insufficient (h : Household) (rsi : Cents) : Bool :=
  decide (0 < h.persons) && decide (h.netIncome - h.expenses < rsi * (h.persons : Int))

/-- Emergency situations named in arts. 5 n.º 1 and 6 n.º 2. -/
inductive Purpose
  | illness | works | domesticEquipment | childrenAtRisk | housing | funeral | unemployment
  deriving DecidableEq, Repr

/-- Source: Portaria 1488/2008 [corpo] art. 5 n.º 1 (vigor 1900-01-01). Purposes for non-reimbursable support: illness, works, domestic equipment, children at risk. -/
def nonReimbursablePurpose : Purpose → Bool
  | .illness | .works | .domesticEquipment | .childrenAtRisk => true
  | _ => false

/-- Source: Portaria 1488/2008 [corpo] art. 6 n.º 2 (vigor 1900-01-01). Purposes for reimbursable support: house purchase/rent, illness, funeral, unemployment, works, domestic equipment. -/
def reimbursablePurpose : Purpose → Bool
  | .housing | .illness | .funeral | .unemployment | .works | .domesticEquipment => true
  | .childrenAtRisk => false

/-- Source: Portaria 1488/2008 [corpo] art. 5 n.º 1-2 (vigor 1900-01-01). Non-reimbursable support is due when the beneficiary is insufficient and the emergency is one of n.º 1. -/
def nonReimbursableEligible (h : Household) (rsi : Cents) (p : Purpose) : Bool :=
  insufficient h rsi && nonReimbursablePurpose p

/-- Source: Portaria 1488/2008 [corpo] art. 5 n.º 4 (vigor 1900-01-01). Amount within the cap of 5 × IAS. -/
def nonReimbursableWithinCap (amount ias : Cents) : Bool := decide (amount ≤ 5 * ias)

/-- Source: Portaria 1488/2008 [corpo] art. 6 n.º 1-2 (vigor 1900-01-01). Reimbursable support: not insufficient, still not insufficient once the repayment instalment is counted as an expense, and a purpose of n.º 2. -/
def reimbursableEligible (h : Household) (rsi instalment : Cents) (p : Purpose) : Bool :=
  !insufficient h rsi && !insufficient { h with expenses := h.expenses + instalment } rsi &&
    reimbursablePurpose p

/-- Source: Portaria 1488/2008 [corpo] art. 6 n.º 3 (vigor 1900-01-01). Amount within the cap of 6,5 × IAS (2 × amount ≤ 13 × IAS). -/
def reimbursableWithinCap (amount ias : Cents) : Bool := decide (2 * amount ≤ 13 * ias)

/-- Source: Portaria 1488/2008 [corpo] art. 11 (vigor 1900-01-01). Last day to prove the use of the support: 60 days after payment. -/
def proofDeadline (paid : Date) : Date := paid.addDays 60

/-- Source: Portaria 1488/2008 [corpo] art. 11 (vigor 1900-01-01). Proof presented on `d` is in time. -/
def proofInTime (paid d : Date) : Bool := decide (d ≤ proofDeadline paid)

theorem support_kinds_exclusive (h : Household) (rsi i : Cents) (p q : Purpose) :
    ¬ (nonReimbursableEligible h rsi p = true ∧ reimbursableEligible h rsi i q = true) := by
  unfold nonReimbursableEligible reimbursableEligible
  cases insufficient h rsi <;> simp

/-- Not insufficient, but the instalment would make the household insufficient: no support of either kind. -/
theorem support_gap_by_repayment :
    let h : Household := ⟨100000, 0, 2⟩
    insufficient h 40000 = false ∧ (∀ p, nonReimbursableEligible h 40000 p = false) ∧
      (∀ p, reimbursableEligible h 40000 30000 p = false) := by
  refine ⟨by decide, ?_, ?_⟩ <;> intro p <;> cases p <;> decide

theorem insufficient_funeral_no_support (h : Household) (rsi i : Cents)
    (hi : insufficient h rsi = true) :
    nonReimbursableEligible h rsi .funeral = false ∧ reimbursableEligible h rsi i .funeral = false := by
  simp [nonReimbursableEligible, reimbursableEligible, nonReimbursablePurpose, hi]

theorem reimbursable_cap_higher (ias : Cents) (h0 : 0 ≤ ias) (a : Cents) :
    nonReimbursableWithinCap a ias = true → reimbursableWithinCap a ias = true := by
  simp [nonReimbursableWithinCap, reimbursableWithinCap]; unfold Cents at *; omega

/-! ## Portaria 1417-A/2008 — Julgado de Paz hours -/

/-- A time of day in minutes after midnight. -/
abbrev Minute := Nat

def hm (h m : Nat) : Minute := h * 60 + m

inductive County | castroVerde | aljustrel
  deriving DecidableEq, Repr

/-- Open intervals [a, b) in minutes. -/
def inIntervals (ivs : List (Minute × Minute)) (t : Minute) : Bool :=
  ivs.any fun iv => decide (iv.1 ≤ t ∧ t < iv.2)

/-- Source: Portaria 1417-A/2008 [anexo] art. 2 n.º 1 (vigor 2010-07-16). Functioning hours per county. -/
def functioningHours : County → List (Minute × Minute)
  | .castroVerde => [(hm 9 0, hm 12 30), (hm 13 30, hm 17 30)]
  | .aljustrel => [(hm 9 0, hm 12 30), (hm 14 0, hm 17 30)]

/-- Source: Portaria 1417-A/2008 [anexo] art. 2 n.º 2 (vigor 2010-07-16). Attendance hours per county. -/
def attendanceHours : County → List (Minute × Minute)
  | .castroVerde => [(hm 9 30, hm 12 30), (hm 13 30, hm 17 0)]
  | .aljustrel => [(hm 9 0, hm 12 30), (hm 14 0, hm 17 30)]

/-- Source: Portaria 1417-A/2008 [anexo] art. 2 n.º 1-2 (vigor 2010-07-16). Open, Monday to Friday only. -/
def isOpen (c : County) (d : Date) (t : Minute) : Bool :=
  decide (d.weekday < 5) && inIntervals (functioningHours c) t

/-- Source: Portaria 1417-A/2008 [anexo] art. 2 n.º 2 (vigor 2010-07-16). Attending the public, Monday to Friday only. -/
def isAttending (c : County) (d : Date) (t : Minute) : Bool :=
  decide (d.weekday < 5) && inIntervals (attendanceHours c) t

theorem attendance_within_functioning (c : County) (t : Minute) (h : t < 24 * 60) :
    inIntervals (attendanceHours c) t = true → inIntervals (functioningHours c) t = true := by
  cases c <;> simp [inIntervals, attendanceHours, functioningHours, hm]
  all_goals (unfold Minute at *; omega)

theorem castroVerde_open_not_attending :
    inIntervals (functioningHours .castroVerde) (hm 9 0) = true ∧
      inIntervals (attendanceHours .castroVerde) (hm 9 0) = false := by decide

/-! ## Portaria 1391/2009 — financing of additional health benefits -/

/-- Source: Portaria 1391/2009 [corpo] art. 1 (vigor 1900-01-01). ACSS share of the total expense: 50 % (exact, 10⁻⁵ cent). -/
def acssShare (total : Cents) : Int := scaled total 50000

/-- Source: Portaria 1391/2009 [corpo] art. 1 (vigor 1900-01-01). Social security share of the total expense: 50 % (exact, 10⁻⁵ cent). -/
def ssShare (total : Cents) : Int := scaled total 50000

/-- Source: Portaria 1391/2009 [corpo] art. 2 (vigor 1900-01-01). Monthly transfer ACSS → IGFSS: 50 % of the benefits paid by the social security budget. -/
def monthlyTransfer (paidBySS : Cents) : Int := scaled paidBySS 50000

theorem shares_cover_total (t : Cents) : acssShare t + ssShare t = scaled t 100000 := by
  simp [acssShare, ssShare, scaled]; unfold Cents at *; omega

/-- Business day: Monday–Friday and not a holiday. -/
def businessDay (holiday : Date → Bool) (d : Date) : Bool := decide (d.weekday < 5) && !holiday d

/-- Penultimate business day of month `m` of year `y`, if any. -/
def penultimateBusinessDay (holiday : Date → Bool) (y m : Nat) : Option Date :=
  let days := (List.range (Date.daysInMonth y m)).map (fun i => (⟨y, m, i + 1⟩ : Date))
  (days.filter (businessDay holiday)).reverse[1]?

def nextMonth (y m : Nat) : Nat × Nat := if m = 12 then (y + 1, 1) else (y, m + 1)

/-- Source: Portaria 1391/2009 [corpo] art. 3 (vigor 1900-01-01). IGFSS communicates the payments of month (y, m) by day 15 of the following month. -/
def art3CommunicationDeadline (y m : Nat) : Date :=
  let n := nextMonth y m; Law.Prazos.passaFim ⟨n.1, n.2, 15⟩

/-- Source: Portaria 1391/2009 [corpo] art. 3 (vigor 1900-01-01). ACSS transfers by the penultimate business day of that following month. -/
def art3TransferDeadline (holiday : Date → Bool) (y m : Nat) : Option Date :=
  let n := nextMonth y m; penultimateBusinessDay holiday n.1 n.2

/-- The day art. 3-A b) names for the communication of month `(y, m)`. -/
def art3ACommunicationNamedDay (y m : Nat) : Date := ⟨y, m, 15⟩

/-- The day art. 3-A a) names for the transfer: the penultimate (calendar) day of the month. -/
def art3ATransferNamedDay (y m : Nat) : Date := ⟨y, m, Date.daysInMonth y m - 1⟩

/-- Source: Portaria 1391/2009 [corpo] art. 3-A b) (vigor 2023-03-07). ACSS communicates by day 15 of each month the payments made in that same month. -/
def art3ACommunicationDeadline (y m : Nat) : Date :=
  Law.Prazos.passaFim (art3ACommunicationNamedDay y m)

/-- Source: Portaria 1391/2009 [corpo] art. 3-A a) (vigor 2023-03-07). IGFSS transfers to ACSS, by the penultimate (calendar) day of the month, 50 % of the benefits paid that month by the health budget. -/
def art3ATransferDeadline (y m : Nat) : Date :=
  Law.Prazos.passaFim (art3ATransferNamedDay y m)

/-- Source: Portaria 1391/2009 [corpo] art. 3-A a) (vigor 2023-03-07). Amount of the art. 3-A transfer: 50 % (exact, 10⁻⁵ cent). -/
def art3ATransfer (paidByHealth : Cents) : Int := scaled paidByHealth 50000

/-- Finding (depends on the reading): in every month, some day of the month (day 16) falls after the
day art. 3-A names for the communication. There is no defect if the payments of the month are
already processed by day 15. -/
theorem art3A_communication_named_day_precedes_payments (y m : Nat) (hm : 1 ≤ m ∧ m ≤ 12) :
    let d : Date := ⟨y, m, 16⟩
    d.valid = true ∧ art3ACommunicationNamedDay y m < d := by
  obtain ⟨h1, h2⟩ := hm
  refine ⟨?_, ?_⟩
  · simp only [Date.valid, Date.daysInMonth]
    split <;> (try split) <;> simp <;> omega
  · show (art3ACommunicationNamedDay y m).key < (⟨y, m, 16⟩ : Date).key
    simp [art3ACommunicationNamedDay, Date.key]

/-- Finding (depends on the reading, as the previous one): the last day of every month falls after
the day art. 3-A names for the transfer. There is no defect if no payment of the month is left for
that day. -/
theorem art3A_transfer_named_day_precedes_last_day_payments (y m : Nat) :
    art3ATransferNamedDay y m < ⟨y, m, Date.daysInMonth y m⟩ := by
  show (art3ATransferNamedDay y m).key < (⟨y, m, Date.daysInMonth y m⟩ : Date).key
  have : 28 ≤ Date.daysInMonth y m := by
    unfold Date.daysInMonth; split <;> (try split) <;> omega
  simp [art3ATransferNamedDay, Date.key]; omega

/-- September 2026: both named days are working days, and payments of the 16th and of the 30th come
after them. -/
example : art3ACommunicationDeadline 2026 9 = ⟨2026, 9, 15⟩ ∧
    art3ATransferDeadline 2026 9 = ⟨2026, 9, 29⟩ := by
  decide +kernel

/-- 15 November 2026 and 30 August 2026 are Sundays; the transfer then reaches the last day. -/
example : art3CommunicationDeadline 2026 10 = ⟨2026, 11, 16⟩ ∧
    art3ACommunicationDeadline 2026 11 = ⟨2026, 11, 16⟩ ∧
    art3ATransferDeadline 2026 8 = ⟨2026, 8, 31⟩ := by
  decide +kernel

/-- Art. 3 example: payments of November 2026, transfer by Wednesday 2026-12-30 (no holidays assumed). -/
example : art3TransferDeadline (fun _ => false) 2026 11 = some ⟨2026, 12, 30⟩ := by decide

/-! ## Portaria 1179/2009 — loss of the right to wear the GNR medal -/

structure MedalFacts where
  finalJudgment : Bool               -- "após trânsito em julgado"
  lostLinkDisciplinary : Bool
  lostLinkStatutory : Bool
  incompatibleWithSoldadoDaLei : Bool
  prisonSentence : Bool
  veryGraveInfraction : Bool
  deriving Repr

/-- Source: Portaria 1179/2009 [anexo] art. 12 n.º 1 (vigor 1900-01-01). Grounds for loss of the medal after final judgment: a) loss of the link (disciplinary, or statutory with incompatible behaviour); b) prison sentence or very grave infraction. -/
def medalLossGrounds (f : MedalFacts) : Bool :=
  f.finalJudgment &&
    ((f.lostLinkDisciplinary || (f.lostLinkStatutory && f.incompatibleWithSoldadoDaLei)) ||
      (f.prisonSentence || f.veryGraveInfraction))

/-- Source: Portaria 1179/2009 [anexo] art. 12 n.º 2-3 (vigor 1900-01-01). The loss takes effect on the comandante-geral's decision (after the Conselho de Ética is heard) on a case with grounds. -/
def medalLost (f : MedalFacts) (councilHeard decision : Bool) : Bool :=
  medalLossGrounds f && councilHeard && decision

theorem statutory_loss_needs_incompatibility (f : MedalFacts)
    (h1 : f.lostLinkDisciplinary = false) (h2 : f.prisonSentence = false)
    (h3 : f.veryGraveInfraction = false) (h4 : f.incompatibleWithSoldadoDaLei = false) :
    medalLossGrounds f = false := by
  simp [medalLossGrounds, h1, h2, h3, h4]

/-! ## Portaria 1371/2009 — consortium bodies -/

/-- Source: Portaria 1371/2009 [corpo] art. 7 n.º 1, 3 (vigor 2025-02-19). Six curators; mandates of 5 years; at most three may be renewed, once. `renewed i` = curator i is in a second mandate; `prior i` = mandates already served. -/
def curatorRenewalsValid (renewed : Fin 6 → Bool) (prior : Fin 6 → Nat) : Bool :=
  decide ((List.finRange 6).countP (fun i => renewed i) ≤ 3) &&
    (List.finRange 6).all (fun i => !renewed i || prior i == 1)

/-- Source: Portaria 1371/2009 [corpo] art. 7 n.º 3 (vigor 2025-02-19). Maximum years a curator may serve: 10 if renewed, else 5. -/
def curatorMaxYears (renewed : Bool) : Nat := if renewed then 10 else 5

/-- Source: Portaria 1371/2009 [corpo] art. 7 n.º 4 (vigor 2025-02-19). Four ordinary meetings a year. -/
def curatorsOrdinaryMeetings : Nat := 4

/-- Source: Portaria 1371/2009 [corpo] art. 10 n.º 1, 4 (vigor 2025-02-19). The four-member conselho diretivo decides by unanimity. -/
def directorateDecides (votes : Fin 4 → Bool) : Bool := votes 0 && votes 1 && votes 2 && votes 3

/-- Source: Portaria 1371/2009 [corpo] art. 10 n.º 2-3 (vigor 2025-02-19). Mandate 3 years; ordinary meetings monthly (12 per year). -/
def directorateMandateYears : Nat := 3

/-- Source: Portaria 1371/2009 [corpo] art. 12 n.º 3 (vigor 1900-01-01). Fiscal único: 3-year mandate, renewable once; a new mandate is allowed after `served` mandates iff served < 2. -/
def fiscalMandateAllowed (served : Nat) : Bool := decide (served < 2)

theorem fiscal_max_six_years (n : Nat) (h : fiscalMandateAllowed n = true) : 3 * (n + 1) ≤ 6 := by
  simp [fiscalMandateAllowed] at h; omega

theorem single_veto (votes : Fin 4 → Bool) (i : Fin 4) (h : votes i = false) :
    directorateDecides votes = false := by
  match i, h with
  | 0, h | 1, h | 2, h | 3, h => simp [directorateDecides, h]

theorem all_six_cannot_be_renewed :
    curatorRenewalsValid (fun _ => true) (fun _ => 1) = false := by decide

/-! ## Portaria 276/2010 — IG «Alentejano» alcohol minima (tenths of % vol.) -/

inductive WineType | red | rose | white | sparkling | liqueur
  deriving DecidableEq, Repr

/-- Source: Portaria 276/2010 [decreto] art. 7 (vigor 1900-01-01). Minimum natural alcohol of the musts (tenths of % vol.); rosé is not listed. -/
def mustMinNatural : WineType → Option Nat
  | .red => some 110 | .white => some 110 | .sparkling => some 95 | .liqueur => some 120
  | .rose => none

/-- Source: Portaria 276/2010 [decreto] art. 8 n.º 1 (vigor 1900-01-01). Minimum acquired alcohol of the wines (tenths of % vol.). -/
def wineMinAcquired : WineType → Nat
  | .red => 110 | .rose => 110 | .white => 110 | .sparkling => 110 | .liqueur => 175

/-- Source: Portaria 276/2010 [decreto] art. 7 (vigor 1900-01-01). A must meets its minimum (no minimum stated for rosé). -/
def mustCompliant (t : WineType) (natural : Nat) : Bool :=
  match mustMinNatural t with
  | some m => decide (m ≤ natural)
  | none => true

/-- Source: Portaria 276/2010 [decreto] art. 8 n.º 1 (vigor 1900-01-01). A wine meets its acquired-alcohol minimum. -/
def wineCompliant (t : WineType) (acquired : Nat) : Bool := decide (wineMinAcquired t ≤ acquired)

theorem rose_must_has_no_minimum : ∀ n, mustCompliant .rose n = true := fun _ => rfl

theorem wine_min_ge_must_min (t : WineType) (m : Nat) (h : mustMinNatural t = some m) :
    m ≤ wineMinAcquired t := by
  cases t <;> simp [mustMinNatural, wineMinAcquired] at h ⊢ <;> omega

/-! ## Portaria 1057/2010 — concentrated PV remuneration -/

/-- Source: Portaria 1057/2010 [corpo] art. 1 n.º 1 (vigor 2011-06-29). Coefficient Z = 43 for concentrated PV plants ≤ 1 MW while national installed power (including the plant) stays ≤ 11 MW; none otherwise. Powers in kW. -/
def coefficientZ (concentratedPV : Bool) (plantKW nationalAfterKW : Nat) : Option Nat :=
  if concentratedPV && decide (plantKW ≤ 1000) && decide (nationalAfterKW ≤ 11000) then some 43 else none

/-- Source: Portaria 1057/2010 [corpo] art. 1 n.º 2 (vigor 2011-06-29). The VRD remuneration applies during the first 12 years from the definitive operating licence date. -/
def vrdApplies (licence d : Date) : Bool :=
  decide (licence ≤ d) && decide (d < ⟨licence.y + 12, licence.m, licence.d⟩)

theorem at_most_eleven_full_plants (n : Nat) (h : coefficientZ true 1000 (1000 * n) = some 43) : n ≤ 11 := by
  simp [coefficientZ] at h; omega

/-! ## Portaria 1303/2010 — IRS Modelo 3 electronic filing -/

inductive BusinessRegime | none | accounting | simplified
  deriving DecidableEq, Repr

structure FilerFacts where
  regime : BusinessRegime
  grossBusinessIncome : Cents
  isolatedAct : Bool
  nonHabitualWithAnnexL : Bool
  deriving Repr

/-- Source: Portaria 1303/2010 [decreto] art. 2 n.º 2 (vigor 1900-01-01). Electronic filing mandatory: business/professional income (accounting or simplified regime) above € 10 000 and not from an isolated act, or non-habitual resident filing annex L. -/
def eFilingMandatory (f : FilerFacts) : Bool :=
  (f.regime != .none && decide (f.grossBusinessIncome > 1000000) && !f.isolatedAct) ||
    f.nonHabitualWithAnnexL

/-- Alternative reading of art. 2 n.º 2: the threshold and isolated-act proviso apply only to the simplified regime. -/
def eFilingMandatoryAlt (f : FilerFacts) : Bool :=
  f.regime == .accounting ||
    (f.regime == .simplified && decide (f.grossBusinessIncome > 1000000) && !f.isolatedAct) ||
    f.nonHabitualWithAnnexL

/-- Source: Portaria 1303/2010 [decreto] art. 2 n.º 4 (vigor 1900-01-01). Others may opt for electronic filing; paper is allowed iff not mandatory. -/
def paperAllowed (f : FilerFacts) : Bool := !eFilingMandatory f

theorem threshold_readings_differ :
    let f : FilerFacts := ⟨.accounting, 500000, false, false⟩
    eFilingMandatory f = false ∧ eFilingMandatoryAlt f = true := by decide

/-- Source: Portaria 1303/2010 [decreto] art. 3 n.º 2-3 (vigor 1900-01-01). An e-filed return is filed on submission; if errors are detected and not corrected within 30 days it has no effect. -/
def eFilingEffective (submitted : Date) (errors : Bool) (correctedOn : Option Date) : Bool :=
  !errors || match correctedOn with
    | some c => decide (c ≤ submitted.addDays 30)
    | none => false

/-! ## Portaria 157/2011 — new members -/

/-- Source: Portaria 157/2011 [decreto] art. 4 (vigor 1900-01-01). New members must be appointed within 30 consecutive days from entry into force (day of entry not counted). -/
def appointmentDeadline (entry : Date) : Date := entry.addDays 30

/-! ## Portaria 137/2011 — LNG reloading at the terminal -/

/-- Source: Portaria 137/2011 [corpo] art. 1-A n.º 2 (vigor 1900-01-01). Reloading activities admitted only if SNGN supply has priority and the operator's obligations are not compromised. -/
def reloadingAdmitted (sngnPriority obligationsUnaffected : Bool) : Bool :=
  sngnPriority && obligationsUnaffected

/-- Source: Portaria 137/2011 [corpo] art. 1-A n.º 8 (vigor 1900-01-01). Discharge and storage revenue (net of taxes): 90 % reduces the access tariff, the rest is the operator's own revenue. Returns (tariff reduction, operator), exact in 10⁻⁵ cent. -/
def dischargeStorageSplit (net : Cents) : Int × Int := (scaled net 90000, scaled net 10000)

/-- Source: Portaria 137/2011 [corpo] art. 1-A n.º 9 (vigor 1900-01-01). Reinjection revenue (net of taxes): 90 % is the operator's own revenue, the rest reduces the access tariff. Returns (tariff reduction, operator). -/
def reinjectionSplit (net : Cents) : Int × Int := (scaled net 10000, scaled net 90000)

/-- Source: Portaria 137/2011 [corpo] art. 1-A n.º 6 (vigor 1900-01-01). Reinjection investment and operating costs borne entirely by the operator (share charged to tariffs: 0). -/
def reinjectionCostsToTariff (_cost : Cents) : Cents := 0

/-- Source: Portaria 137/2011 [corpo] art. 1-A n.º 7 (vigor 1900-01-01). Energy balance: energy for discharge/storage must equal energy reinjected; settled every 6 months. Returns the settlement amount. -/
def energySettlement (dischargedStored reinjected : Int) : Int := dischargedStored - reinjected

def energySettlementPeriodMonths : Nat := 6

theorem splits_mirror (x : Cents) :
    (dischargeStorageSplit x).1 = (reinjectionSplit x).2 ∧
      (dischargeStorageSplit x).2 = (reinjectionSplit x).1 := ⟨rfl, rfl⟩

theorem splits_conserve (x : Cents) :
    (dischargeStorageSplit x).1 + (dischargeStorageSplit x).2 = scaled x 100000 ∧
      (reinjectionSplit x).1 + (reinjectionSplit x).2 = scaled x 100000 := by
  simp [dischargeStorageSplit, reinjectionSplit, scaled]; unfold Cents at *; constructor <;> omega

/-! ## Portaria 199/2011 — certificates and diplomas -/

inductive CourseKind | efa | modular | other
  deriving DecidableEq, Repr

/-- Source: Portaria 199/2011 [decreto] art. 2 n.º 5 (vigor 1900-01-01). The certificate must mention the final assessment exam for EFA courses or modular training when it is an access requirement to a regulated profession. -/
def examMentionRequired (k : CourseKind) (examIsAccessRequirement : Bool) : Bool :=
  (k == .efa || k == .modular) && examIsAccessRequirement

/-- Source: Portaria 199/2011 [decreto] art. 2 n.º 6 (vigor 1900-01-01). A certified UC/UFCD is automatically credited on entering another pathway that includes it. -/
def unitCapitalised (certified includedInNewPath : Bool) : Bool := certified && includedInNewPath

/-- Source: Portaria 199/2011 [decreto] art. 2 n.º 7 (vigor 1900-01-01). Within 90 days of publication (2011-05-19) the ANQ-hosted models move to SIGO. -/
def sigoMigrationDeadline : Date := (⟨2011, 5, 19⟩ : Date).addDays 90

inductive FormerProvider | school | iefpCentre | dgertCertified
  deriving DecidableEq, Repr

inductive Authority | regionalEducation | iefpRegional | dgert
  deriving DecidableEq, Repr

/-- Source: Portaria 199/2011 [decreto] art. 2 n.º 8-9 (vigor 1900-01-01). Replacement diplomas: issued by the provider where the course ended; if extinct, the body indicating the holder of the file depends on the provider type. -/
def replacementAuthority (providerExtinct : Bool) (p : FormerProvider) : Option Authority :=
  if !providerExtinct then none
  else some (match p with
    | .school => .regionalEducation
    | .iefpCentre => .iefpRegional
    | .dgertCertified => .dgert)

example : sigoMigrationDeadline = ⟨2011, 8, 17⟩ := by decide

/-! ## Portaria 284/2011 — cogeneration reference tariff (€/MWh) -/

/-- Source: Portaria 284/2011 [corpo] art. 1 n.º 1 (vigor 1900-01-01). Annual reduction of the reference tariff: € 54/MWh in the first 8-year period, € 35/MWh in the second, from 2012. -/
def annualReduction (firstPeriod : Bool) : Nat := if firstPeriod then 54 else 35

/-- Source: Portaria 284/2011 [corpo] art. 1 n.º 2 (vigor 1900-01-01). Reference tariff applicable in 2012: € 326/MWh (first period), € 185/MWh (second period). -/
def referenceTariff2012 (firstPeriod : Bool) : Nat := if firstPeriod then 326 else 185

theorem implied_previous_tariffs :
    referenceTariff2012 true + annualReduction true = 380 ∧
      referenceTariff2012 false + annualReduction false = 220 := by decide

end Law.Acts.Varios.P2072
