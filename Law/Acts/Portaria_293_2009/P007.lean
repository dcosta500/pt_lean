import Law.Common
import Law.Prazos.Auxiliares

/-!
# Portaria 293/2009 — Regulamento de Gestão do Fundo de Reabilitação e Conservação Patrimonial (anexo)

Articles formalized (anexo): arts. 2, 3, 4, 6, 8, 9, 10, 12, 13.

Modelling choices and readings
* Money in cents, rates in milli-percent (`Law.Common`). The 80 % cap (art. 9 n.º 1) and the 25 % initial
  disbursement (art. 12 n.º 2) are checked exactly by cross-multiplication, no rounding.
* Judgment calls are `Bool` inputs: "obras urgentes ou prioritárias face à gravidade extrema …" (art. 4 n.º 2 e),
  art. 7 n.º 2 a)), "apenas para a modernização", "devidamente instruídas", the committee's discretion to resume
  payments (art. 13 n.º 2) or to grant more than 80 % (art. 9 n.º 2).
* Calendar-day periods (arts. 6, 8, 13) use `Date.addDays`, counting from the trigger date (day 0 = trigger).
  Working-day periods (art. 10) count weekdays that are not holidays after the trigger; the holiday calendar is
  a parameter.
* "não tenham decorrido mais de seis meses" (art. 9 n.º 4): the reappraisal date must be no later than the same
  calendar day six months after presentation, clamped to the month's last day.
* Art. 2 n.º 1 c) and art. 3 n.º 3: the report on year `y` is due 31 March of `y+1`; ESTAMO's statements are due
  31 January "de cada ano", read as the statements on the previous year (they feed the art. 2 report).
* The urgent-works exception in art. 9 n.º 2 refers to "alínea a) do n.º 2 do artigo 7.º", read from the DB:
  «Obras urgentes ou prioritárias face à gravidade extrema das deficiências de solidez, segurança e salubridade
  do imóvel ou à sua especial localização» — the same words as the exception in art. 4 n.º 2 e). One `urgent`
  flag is therefore used for both.

Notes (not findings)
* Art. 9 n.º 2 gives the power to exceed 80 % to the «comissão executiva»; no such body exists in the
  Regulamento (every other article, incl. art. 2, speaks of the «comissão directiva»). Read as a drafting slip.
* Art. 9 n.º 2 sets no upper bound on the higher percentage (`urgent_cap_unbounded`); together with the art. 4
  n.º 2 e) exception, urgent works below 100 000 € may be financed above 80 % (`urgent_small_over80_possible`).
* Art. 10 n.º 3 attaches no consequence to missing the 20-working-day document deadline; the caducity of
  n.º 4 runs only from the presentation of the documents (`no_caducity_without_documents`). Left to general
  administrative law.
* Art. 4 n.º 1 names the serviços utilizadores as the ones who «apresentem a respectiva candidatura», while
  art. 5 n.º 1 and art. 6 n.º 2 have the unidades de gestão patrimonial presenting them; modelled as written.
* Combining art. 9 n.º 1 and art. 12 n.º 2: an upfront disbursement never exceeds 20 % of the estimated cost
  outside the urgent case (`upfront_le_20pct_of_cost`).

Left out: arts. 2 n.º 1 a), b), d), e), n.º 3 and 3 n.º 1–2 (competences, no decidable condition), the list of
report contents (art. 2 n.º 1 c) i–vii), art. 13 n.º 3 (resolution "nos termos gerais de direito").

Findings: none.
-/

namespace Law.Acts.Portaria_293_2009.P007

open Law
open Law.Prazos (dentroDeDiasUteis semFeriados)

/-! ## Arts. 2 and 3 — annual report and financial statements -/

/-- Source: Portaria 293/2009 [anexo] art. 2 n.º 1 c) (vigor 2023-12-23). The management report and accounts on
year `y` are due by 31 March of the following year. -/
def reportDeadline (y : Nat) : Date := ⟨y + 1, 3, 31⟩

/-- Source: Portaria 293/2009 [anexo] art. 2 n.º 2 (vigor 2023-12-23). The report is approved by the Finance
minister, and only after the Inspecção-Geral de Finanças has given its opinion. -/
def reportApprovalValid (byFinanceMinister igfOpinionGiven : Bool) : Bool :=
  byFinanceMinister && igfOpinionGiven

/-- Source: Portaria 293/2009 [anexo] art. 3 n.º 3 (vigor 2023-12-23). ESTAMO's financial statements of the Fund
(on year `y`) are due by 31 January of `y+1`, for integration in the art. 2 n.º 1 c) report. -/
def statementsDeadline (y : Nat) : Date := ⟨y + 1, 1, 31⟩

/-- ESTAMO's statements are always due two months before the report that integrates them. -/
theorem statements_before_report (y : Nat) : statementsDeadline y < reportDeadline y := by
  show (y + 1) * 10000 + 1 * 100 + 31 < (y + 1) * 10000 + 3 * 100 + 31
  omega

/-! ## Art. 4 — scope of financing -/

/-- Source: Portaria 293/2009 [anexo] art. 4 n.º 2 e) (vigor 1900-01-01). Minimum estimated global budget:
100 000 €. -/
def minBudget : Cents := 10000000

/-- An intervention operation as submitted. -/
structure Operation where
  /-- the property is a classified State property not used by public services (n.º 2 a)) -/
  classifiedNotInUse : Bool
  /-- used by an entity entitled to the full proceeds of alienation of State property (n.º 2 b)) -/
  userKeepsProceeds : Bool
  /-- works serve only to modernise the installations (n.º 2 c)) -/
  onlyModernisation : Bool
  /-- property available for alienation (n.º 2 d)) -/
  availableForSale : Bool
  /-- estimated global budget, cents -/
  budget : Cents
  /-- urgent or priority works (art. 4 n.º 2 e) exception = art. 7 n.º 2 a)) -/
  urgent : Bool
  /-- estimated cost of the operation (art. 5 n.º 2 b)), cents -/
  cost : Cents

/-- Source: Portaria 293/2009 [anexo] art. 4 n.º 2 (vigor 1900-01-01). The operation falls within the Fund's
financing: none of exclusions a)–d) applies and the budget is at least 100 000 €, unless urgent/priority. -/
def covered (o : Operation) : Bool :=
  !o.classifiedNotInUse && !o.userKeepsProceeds && !o.onlyModernisation && !o.availableForSale &&
  (decide (minBudget ≤ o.budget) || o.urgent)

/-- Source: Portaria 293/2009 [anexo] art. 4 n.º 3 (vigor 1900-01-01). A Fund contribution may not be cumulated
with EU-programme funding of the same property. -/
def cumulationAllowed (alsoEuFunded : Bool) : Bool := !alsoEuFunded

/-- Cliff at 100 000 €: one cent less excludes a non-urgent operation, whatever else holds. -/
theorem budget_cliff (o : Operation) (h : o.urgent = false) (hb : o.budget < minBudget) :
    covered o = false := by
  unfold covered
  have : decide (minBudget ≤ o.budget) = false := by
    simp only [decide_eq_false_iff_not]; unfold Cents at *; omega
  simp [this, h]

/-- The urgent exception lifts only the budget floor, never exclusions a)–d). -/
theorem urgent_does_not_lift_ad (o : Operation) (h : o.availableForSale = true) : covered o = false := by
  simp [covered, h]

/-! ## Art. 6 — admission -/

/-- Source: Portaria 293/2009 [anexo] art. 6 n.º 1 (vigor 1900-01-01). Admitted iff covered by art. 4 and duly
instructed under art. 5. -/
def admitted (o : Operation) (dulyInstructed : Bool) : Bool := covered o && dulyInstructed

/-- Source: Portaria 293/2009 [anexo] art. 6 n.º 2 (vigor 1900-01-01). Non-admission must be notified within 10
days of presentation. -/
def nonAdmissionNoticeDeadline (presented : Date) : Date := presented.addDays 10

/-! ## Art. 8 — appraisal period -/

/-- Source: Portaria 293/2009 [anexo] art. 8 n.º 1 e n.º 2 (vigor 1900-01-01). Appraisal within 60 days of
presentation; the period is suspended while additional elements requested by the committee are awaited
(`suspendedDays`). -/
def appraisalDeadline (presented : Date) (suspendedDays : Nat) : Date :=
  presented.addDays (60 + suspendedDays)

/-! ## Art. 9 — approval and amount -/

/-- Source: Portaria 293/2009 [anexo] art. 9 n.º 1 (vigor 1900-01-01). Ordinary cap: 80 % of estimated cost. -/
def ordinaryCapRate : Rate := 80000

/-- Source: Portaria 293/2009 [anexo] art. 9 n.º 1 e n.º 2 (vigor 1900-01-01). The approved maximum contribution
is lawful if it is ≤ 80 % of estimated cost, or, for urgent/priority works (art. 7 n.º 2 a)), if the committee
decided to grant a higher percentage (no upper bound in the text). -/
def contributionLawful (o : Operation) (amount : Cents) (higherGranted : Bool) : Bool :=
  decide (0 ≤ amount) &&
  (decide (amount * 100000 ≤ scaled o.cost ordinaryCapRate) || (o.urgent && higherGranted))

/-- Source: Portaria 293/2009 [anexo] art. 9 n.º 3 (vigor 1900-01-01). The contribution is only attributed once
the financing contract (art. 10) is concluded. -/
def contributionAttributed (approved contractConcluded : Bool) : Bool := approved && contractConcluded

/-- Add `k` months, clamping the day to the target month's length. -/
def addMonths (t : Date) (k : Nat) : Date :=
  let m0 := t.m - 1 + k
  let y := t.y + m0 / 12
  let m := m0 % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-- Source: Portaria 293/2009 [anexo] art. 9 n.º 4 (vigor 1900-01-01). An application refused for lack of funds is
reappraised once funding is assured, provided no more than six months have passed since presentation. -/
def reappraisalDue (refusedForLackOfFunds fundingAssured : Bool) (presented today : Date) : Bool :=
  refusedForLackOfFunds && fundingAssured && decide (today ≤ addMonths presented 6)

/-- Outside the urgent case, no contribution above 80 % is lawful. -/
theorem cap_binding (o : Operation) (a : Cents) (g : Bool) (hu : o.urgent = false)
    (hl : contributionLawful o a g = true) : a * 100000 ≤ o.cost * 80000 := by
  simp [contributionLawful, hu, scaled, ordinaryCapRate] at hl
  exact hl.2

/-- Art. 9 n.º 2 sets no ceiling: for urgent works with the higher percentage granted, any non-negative amount
(even above the estimated cost) passes the regulation's own test. -/
theorem urgent_cap_unbounded (o : Operation) (hu : o.urgent = true) (a : Cents) (ha : 0 ≤ a) :
    contributionLawful o a true = true := by
  simp [contributionLawful, hu, ha]

/-- Urgent works below the 100 000 € floor are covered (art. 4 n.º 2 e) exception) and may be financed above
80 % (art. 9 n.º 2). -/
theorem urgent_small_over80_possible :
    ∃ o : Operation, ∃ a : Cents, covered o = true ∧ o.budget < minBudget ∧
      contributionLawful o a true = true ∧ o.cost * 80000 < a * 100000 :=
  ⟨⟨false, false, false, false, 5000000, true, 5000000⟩, 5000000, by decide⟩

/-- Reappraisal window: exactly six months; a day later it is closed. -/
example : reappraisalDue true true ⟨2024, 8, 31⟩ ⟨2025, 2, 28⟩ = true := by decide
example : reappraisalDue true true ⟨2024, 8, 31⟩ ⟨2025, 3, 1⟩ = false := by decide

/-! ## Art. 10 — financing contract -/

/-- Source: Portaria 293/2009 [anexo] art. 10 n.º 3 (vigor 1900-01-01). Execution project, non-EU-funding
declaration and proof of budget cover for the non-financed share must be presented within 20 working days of
notification of approval. -/
def documentsOnTime (holiday : Date → Bool) (notified presented : Date)
    (project euDeclaration budgetProof : Bool) : Bool :=
  project && euDeclaration && budgetProof && decide (notified ≤ presented) &&
  dentroDeDiasUteis (semFeriados holiday) notified 20 presented

/-- Source: Portaria 293/2009 [anexo] art. 10 n.º 4 (vigor 1900-01-01). The approval lapses if the contract is not
concluded within 10 working days of presentation of the documents. `docsPresented = none`: not yet presented. -/
def approvalLapsed (holiday : Date → Bool) (docsPresented : Option Date) (contractSigned : Option Date)
    (today : Date) : Bool :=
  match docsPresented with
  | none => false
  | some p =>
    match contractSigned with
    | some s => !dentroDeDiasUteis (semFeriados holiday) p 10 s
    | none => !dentroDeDiasUteis (semFeriados holiday) p 10 today

/-- From Friday, 9 January 2026: the documents are due by Friday, 6 February, and the contract by
Friday the 23rd. On Saturday the documents are late and the approval has lapsed. -/
example :
    let nenhum := fun _ : Date => false
    [⟨2026, 2, 6⟩, ⟨2026, 2, 7⟩].map (documentsOnTime nenhum ⟨2026, 1, 9⟩ · true true true) =
      [true, false] ∧
    [⟨2026, 1, 23⟩, ⟨2026, 1, 24⟩].map (fun s => approvalLapsed nenhum (some ⟨2026, 1, 9⟩) (some s)
      ⟨2026, 3, 1⟩) = [false, true] ∧
    [⟨2026, 1, 23⟩, ⟨2026, 1, 24⟩].map (approvalLapsed nenhum (some ⟨2026, 1, 9⟩) none) =
      [false, true] := by
  decide +kernel

/-- While the documents are never presented, n.º 4 never makes the approval lapse. -/
theorem no_caducity_without_documents (h : Date → Bool) (c : Option Date) (t : Date) :
    approvalLapsed h none c t = false := rfl

/-- Example: approval notified Monday 2024-03-04, no holidays; documents on 2024-04-01 (20 working days) are on
time, on 2024-04-02 they are late. -/
example : documentsOnTime (fun _ => false) ⟨2024, 3, 4⟩ ⟨2024, 4, 1⟩ true true true = true := by decide
example : documentsOnTime (fun _ => false) ⟨2024, 3, 4⟩ ⟨2024, 4, 2⟩ true true true = false := by decide

/-! ## Art. 12 — disbursement -/

/-- Source: Portaria 293/2009 [anexo] art. 12 n.º 2 (vigor 1900-01-01). Upfront disbursement at signature: at most
25 % of the approved contribution. -/
def upfrontRate : Rate := 25000

/-- Source: Portaria 293/2009 [anexo] art. 12 n.º 2 (vigor 1900-01-01). Upfront amount allowed by the contract. -/
def upfrontLawful (approved upfront : Cents) : Bool :=
  decide (0 ≤ upfront) && decide (upfront * 100000 ≤ scaled approved upfrontRate)

/-- Source: Portaria 293/2009 [anexo] art. 12 n.º 3 e n.º 4 (vigor 1900-01-01). A further tranche may be released
only after the phase is executed and confirmed by the unidade de gestão patrimonial; the last tranche also needs
confirmation of completion and prior inspection. -/
def trancheReleasable (isLast phaseExecuted ugpConfirmed completionConfirmed inspected : Bool) : Bool :=
  phaseExecuted && ugpConfirmed && (!isLast || (completionConfirmed && inspected))

/-- Non-urgent case: the upfront disbursement is at most 20 % of the estimated cost. -/
theorem upfront_le_20pct_of_cost (o : Operation) (a u : Cents) (g : Bool) (hu : o.urgent = false)
    (ha : contributionLawful o a g = true) (hup : upfrontLawful a u = true) :
    u * 100000 ≤ o.cost * 20000 := by
  have hc := cap_binding o a g hu ha
  simp [upfrontLawful, scaled, upfrontRate] at hup
  have ha0 : 0 ≤ a := by simp [contributionLawful] at ha; exact ha.1
  unfold Cents at *
  omega

/-! ## Art. 13 — breach and resolution -/

/-- Source: Portaria 293/2009 [anexo] art. 13 n.º 1 e n.º 2 (vigor 1900-01-01). Payments may be suspended only on
breach of contractual obligations; once cured, the committee may (discretion) resume them. -/
def paymentsFlowing (breach cured resumeDecided : Bool) (suspended : Bool) : Bool :=
  if suspended && breach then cured && resumeDecided else true

/-- Source: Portaria 293/2009 [anexo] art. 13 n.º 4 (vigor 1900-01-01). On resolution, the contributions delivered
are repaid in full within 60 days of notification. -/
def restitution (delivered : Cents) (notified : Date) : Cents × Date := (delivered, notified.addDays 60)

/-- Cure alone does not restart payments: the committee's decision is needed. -/
theorem cure_not_enough : paymentsFlowing true true false true = false := rfl

end Law.Acts.Portaria_293_2009.P007
