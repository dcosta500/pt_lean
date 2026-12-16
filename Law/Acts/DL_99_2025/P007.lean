import Law.Common

/-!
# DL 99/2025 — Agência para a Gestão do Sistema Educativo, I. P. (AGSE), batch 007

## Articles formalized
* [decreto] art. 17 n.º 2 — nominative list notified and published within 40 days of entry into force.
* [decreto] art. 22 — 24-month window for negotiated IT procurement (n.º 1); extinction of the merged entities
  and creation of AGSE as a supervening circumstance for IT procurement procedures (n.º 2).
* [decreto] art. 23 — performance incentives for AGSE técnicos superiores from 2026-01-01; regulating diploma
  due by 2025-12-31.
* [decreto] art. 24 — transition processes concluded by 2026-12-31.
* [anexo] art. 5 — board composition (1 + 1 + 3), degree requirement, 5-year mandate renewable once.
* [anexo] art. 9 — strategic coordination council: who presides, ordinary meetings in odd months,
  mandatory extraordinary meeting on request of at least one third of the members.
* [anexo] art. 10 — council of directors of Portuguese schools abroad: one ordinary meeting per semester,
  extraordinary meeting on the president's initiative or on request of one third.
* [anexo] art. 12 — intermediate-management base pay and representation expenses as 80 % / 65 % of a vogal's.

## Modelling choices and readings
* Entry into force: [decreto] art. 27 (read from the DB) — "primeiro dia do mês seguinte ao da sua publicação";
  publication date 2025-08-28 (DR n.º 165/2025, header of the DB row), hence 2025-09-01 (`entryIntoForce`).
* Art. 17 n.º 2: the 40 days are counted as calendar days from entry into force (start day excluded);
  the text does not say working days. Deadline 2025-10-11.
* Art. 22 n.º 1: "durante o período de 24 meses a contar da data da entrada em vigor" — the window is
  [2025-09-01, 2027-09-01], ending on the corresponding day of the 24th month. Whether the procurement respects
  the Directive 2014/24/UE thresholds ("sem prejuízo dos limiares") is an input.
* Judgment criteria (idoneidade, mérito, competências, experiência, sentido de interesse público) in anexo
  art. 5 n.º 1 are one `Bool` input.
* Anexo art. 12: pay kept exact with `Law.scaled` (10⁻⁵ cent); the article does not round.
* "Um terço" is read as "at least one third": `3 * requesters ≥ members`.

## Notes (not findings)
* Anexo art. 5 n.º 8: "O direito previsto no número anterior cessa…" — n.º 7 only declares DL 490/99 applicable
  and states no right; the referent is unclear (drafting slip), and nothing in the board's rules changes.
* Anexo art. 10 n.º 5 omits the "obrigatoriamente" and "pelo menos" of art. 9 n.º 6: on a literal reading a
  one-third request does not compel the president to convene the council of directors. Modelled as a permitted
  basis only (`art10_extraordinaryPermitted`); flagged for reading, not as a finding.
* The art. 23 n.º 2 diploma deadline (2025-12-31) is the day before the art. 23 n.º 1 start (2026-01-01).
* Art. 22 n.º 1 window outlasts the art. 24 transition deadline (`art22_window_outlasts_transition`); they
  govern different matters, so this is no conflict.

## Left out
Art. 17 n.º 1 (approval procedure), anexo art. 5 n.º 2, 4–7, anexo art. 9 n.º 1, 4, 5, 7–11 and anexo art. 10
n.º 1, 3, 4, 6–9 (competences, consultation, administrative support, no extra pay): organisational.
-/

namespace Law.Acts.DL_99_2025.P007

open Law

/-! ## Entry into force -/

/-- Publication date of the decree (DR n.º 165/2025, 2025-08-28), the start of the periods counted from entry into force. -/
def publication : Date := ⟨2025, 8, 28⟩

/-- First day of the month after `t`. Entry-into-force rule of DL 99/2025 [decreto] art. 27, read from the DB. -/
def firstOfNextMonth (t : Date) : Date :=
  if t.m ≥ 12 then ⟨t.y + 1, 1, 1⟩ else ⟨t.y, t.m + 1, 1⟩

/-- Entry into force of DL 99/2025 ([decreto] art. 27: first day of the month after publication). -/
def entryIntoForce : Date := firstOfNextMonth publication

theorem entryIntoForce_eq : entryIntoForce = ⟨2025, 9, 1⟩ := by decide

/-! ## Art. 17 — nominative list -/

/-- Source: DL 99/2025 [decreto] art. 17 n.º 2 (vigor 1900-01-01). Last day to notify and publish the nominative list: 40 days after entry into force. -/
def art17_deadline : Date := entryIntoForce.addDays 40

/-- Source: DL 99/2025 [decreto] art. 17 n.º 2 (vigor 1900-01-01). The list is compliant when it is notified to each worker and made public, both within the 40-day period. -/
def art17_compliant (notifiedEach : Bool) (notifiedOn publishedOn : Date) : Bool :=
  notifiedEach && decide (notifiedOn ≤ art17_deadline) && decide (publishedOn ≤ art17_deadline)

theorem art17_deadline_eq : art17_deadline = ⟨2025, 10, 11⟩ := by decide +kernel

/-! ## Art. 22 — transitional procurement -/

/-- Source: DL 99/2025 [decreto] art. 22 n.º 1 (vigor 1900-01-01). End of the 24-month window from entry into force. -/
def art22_windowEnd : Date := ⟨entryIntoForce.y + 2, entryIntoForce.m, entryIntoForce.d⟩

/-- Source: DL 99/2025 [decreto] art. 22 n.º 1 (vigor 1900-01-01). Negotiated procedures are allowed for IT systems / technology infrastructure acquisitions for AGSE, inside the 24-month window, without prejudice to the Directive 2014/24/UE thresholds. -/
def art22_negotiationAllowed (itDomain forAGSE respectsEUThresholds : Bool) (d : Date) : Bool :=
  itDomain && forAGSE && respectsEUThresholds &&
    decide (entryIntoForce ≤ d) && decide (d ≤ art22_windowEnd)

/-- Source: DL 99/2025 [decreto] art. 22 n.º 2 (vigor 1900-01-01). The extinction of the art. 1 b) entities or the creation of AGSE is a relevant supervening circumstance (CCP art. 79 n.º 1 d) and art. 87.º-A n.º 1) for IT procurement procedures, allowing non-award or lapse of the award. -/
def art22_supervening (itDomain extinctionOrCreation : Bool) : Bool :=
  itDomain && extinctionOrCreation

theorem art22_window_closed_after (it ag th : Bool) :
    art22_negotiationAllowed it ag th ⟨2027, 9, 2⟩ = false := by
  cases it <;> cases ag <;> cases th <;> decide

/-! ## Art. 23 — performance incentives -/

/-- Source: DL 99/2025 [decreto] art. 23 n.º 1 (vigor 1900-01-01). Start date of the incentive system. -/
def art23_start : Date := ⟨2026, 1, 1⟩

/-- Source: DL 99/2025 [decreto] art. 23 n.º 2 (vigor 1900-01-01). Deadline for the regulating diploma (after collective bargaining). -/
def art23_diplomaDeadline : Date := ⟨2025, 12, 31⟩

/-- Source: DL 99/2025 [decreto] art. 23 n.º 1 (vigor 1900-01-01). A worker benefits when in the general técnico superior career, on AGSE's staff map, from 2026-01-01. -/
def art23_eligible (tecnicoSuperior inAGSEMap : Bool) (d : Date) : Bool :=
  tecnicoSuperior && inAGSEMap && decide (art23_start ≤ d)

theorem art23_diploma_day_before_start : art23_diplomaDeadline.addDays 1 = art23_start := by
  decide +kernel

/-! ## Art. 24 — transition deadline -/

/-- Source: DL 99/2025 [decreto] art. 24 (vigor 1900-01-01). Every transition process to or from AGSE must be concluded by 2026-12-31. -/
def art24_deadline : Date := ⟨2026, 12, 31⟩

/-- Source: DL 99/2025 [decreto] art. 24 (vigor 1900-01-01). A transition process concluded on `d` meets the deadline. -/
def art24_onTime (d : Date) : Bool := decide (d ≤ art24_deadline)

theorem art17_before_art24 : art17_deadline < art24_deadline := by decide +kernel

theorem art22_window_outlasts_transition : art24_deadline < art22_windowEnd := by decide

/-! ## Anexo art. 5 — board -/

/-- Academic degrees, ordered. -/
inductive Degree | none | bacharelato | licenciatura | mestrado | doutoramento
  deriving DecidableEq, Repr

def Degree.rank : Degree → Nat
  | .none => 0 | .bacharelato => 1 | .licenciatura => 2 | .mestrado => 3 | .doutoramento => 4

/-- Source: DL 99/2025 [anexo] art. 5 n.º 1 (vigor 1900-01-01). Board size: president, vice-president and three vogais. -/
def boardSize : Nat := 1 + 1 + 3

/-- Source: DL 99/2025 [anexo] art. 5 n.º 1 (vigor 1900-01-01). Eligibility of a board member: the judgment criteria plus licenciatura or higher. -/
def boardEligible (meritCriteria : Bool) (deg : Degree) : Bool :=
  meritCriteria && decide (Degree.licenciatura.rank ≤ deg.rank)

/-- Source: DL 99/2025 [anexo] art. 5 n.º 3 (vigor 1900-01-01). Mandate length in years. -/
def mandateYears : Nat := 5

/-- Source: DL 99/2025 [anexo] art. 5 n.º 3 (vigor 1900-01-01). A mandate may be taken if the member has served fewer than two (original + one renewal). -/
def mayStartMandate (mandatesServed : Nat) : Bool := mandatesServed < 2

/-- Maximum consecutive service: the mandates allowed times their length. -/
theorem board_max_service (n : Nat) (h : ∀ k, k < n → mayStartMandate k = true) :
    n * mandateYears ≤ 10 := by
  have : n ≤ 2 := by
    refine Nat.le_of_not_lt fun hc => ?_
    have := h 2 hc
    simp [mayStartMandate] at this
  unfold mandateYears; omega

theorem bacharelato_ineligible (m : Bool) : boardEligible m .bacharelato = false := by
  cases m <;> decide

/-! ## Anexo art. 9 — strategic coordination council -/

inductive Presider | governmentMember | boardPresident | designatedSubstitute
  deriving DecidableEq, Repr

/-- Source: DL 99/2025 [anexo] art. 9 n.º 2 a) (vigor 1900-01-01). Who presides: the government member when attending (n.º 3), otherwise the board president, or the person he designates when absent or impeded. -/
def art9_presider (govAttends presidentAvailable : Bool) : Presider :=
  if govAttends then .governmentMember
  else if presidentAvailable then .boardPresident else .designatedSubstitute

/-- Source: DL 99/2025 [anexo] art. 9 n.º 6 (vigor 1900-01-01). Months of ordinary meetings: January, March, May, July, September, November. -/
def art9_ordinaryMonth (m : Nat) : Bool := m ∈ [1, 3, 5, 7, 9, 11]

/-- Source: DL 99/2025 [anexo] art. 9 n.º 6 (vigor 1900-01-01). The president must convene an extraordinary meeting when at least one third of the members request it. -/
def art9_extraordinaryMandatory (requesters members : Nat) : Bool :=
  decide (members ≤ 3 * requesters)

/-- Source: DL 99/2025 [anexo] art. 9 n.º 6 (vigor 1900-01-01). An extraordinary meeting is held on the president's own initiative or mandatorily on a one-third request. -/
def art9_extraordinaryHeld (presidentInitiative : Bool) (requesters members : Nat) : Bool :=
  presidentInitiative || art9_extraordinaryMandatory requesters members

theorem art9_six_ordinary :
    ((List.range 13).filter (fun m => art9_ordinaryMonth m)).length = 6 := by decide

theorem art9_gov_always_presides (p : Bool) : art9_presider true p = .governmentMember := rfl

/-! ## Anexo art. 10 — council of directors -/

/-- Source: DL 99/2025 [anexo] art. 10 n.º 5 (vigor 1900-01-01). Ordinary meetings: one per semester (semester 1 = Jan–Jun, 2 = Jul–Dec); compliant when each semester has at least one. -/
def art10_ordinaryCompliant (meetingMonths : List Nat) : Bool :=
  meetingMonths.any (fun m => 1 ≤ m && m ≤ 6) && meetingMonths.any (fun m => 7 ≤ m && m ≤ 12)

/-- Source: DL 99/2025 [anexo] art. 10 n.º 5 (vigor 1900-01-01). An extraordinary meeting has a valid basis on the president's initiative or on request of one third of the members (no duty to convene is stated). -/
def art10_extraordinaryPermitted (presidentInitiative : Bool) (requesters members : Nat) : Bool :=
  presidentInitiative || decide (members ≤ 3 * requesters)

/-- Art. 9's odd-month schedule satisfies art. 10's semester rule (both councils can share a calendar). -/
theorem art9_schedule_meets_art10 : art10_ordinaryCompliant [1, 3, 5, 7, 9, 11] = true := by decide

/-! ## Anexo art. 12 — intermediate management -/

/-- Source: DL 99/2025 [anexo] art. 12 n.º 3 (vigor 1900-01-01). Percentage of the vogal's base pay (milli-percent): director 80 %, coordinator 65 %. -/
def art12_rate (firstDegree : Bool) : Rate := if firstDegree then 80000 else 65000

/-- Source: DL 99/2025 [anexo] art. 12 n.º 3 (vigor 1900-01-01). Base pay of an intermediate manager (10⁻⁵ cent, exact) from the vogal's base pay. -/
def art12_basePay (firstDegree : Bool) (vogalPay : Cents) : Int := scaled vogalPay (art12_rate firstDegree)

/-- Source: DL 99/2025 [anexo] art. 12 n.º 4 (vigor 1900-01-01). Representation expenses: same proportions applied to the vogal's representation expenses. -/
def art12_representation (firstDegree : Bool) (vogalRep : Cents) : Int :=
  scaled vogalRep (art12_rate firstDegree)

theorem art12_ordered (v : Cents) (hv : 0 ≤ v) :
    art12_basePay false v ≤ art12_basePay true v ∧ art12_basePay true v ≤ scaled v 100000 := by
  simp only [art12_basePay, art12_rate, scaled, if_true, Bool.false_eq_true, if_false]
  unfold Cents at *; constructor <;> omega

end Law.Acts.DL_99_2025.P007
