import Law.Common

/-!
# DL 175/1991 (exames de condução por associações; centros de exame) — batch 007

Articles: 6, 6-A, 20, 21, 22, 23, 25, 25-A, 28, 31, 33, 34, 35, 37, 42 formalized; art. 40 triaged
(`organisational`: procedure by reference to the Código da Estrada, competence of the director-geral, destination of
the coimas by reference to DL 138/89).

* art. 6: a centre may operate only after authorization (n.º 3); decision within 30 days of receipt of the request and
  the document within the following 7 working days (n.º 4).
* art. 6-A: revocation of the association's authorization (4 sanctions within 5 years) and of a centre's authorization
  (3 sanctions for arts. 8 n.º 1 a)/c) or 9 within 3 years, for that centre).
* arts. 20, 21, 22: first test scheduled within 15 days of receipt; at most 15 days between consecutive tests; candidate
  list sent at least 7 working days before the tests.
* art. 23: exam report within 2 working days; learner licence validated as substitute while the licence cannot be
  delivered immediately.
* art. 25: files kept 5 years from conclusion, then may be destroyed.
* art. 25-A: 8 % of the licence issue value per practical exam to the fund; proof of payment within 15 days.
* art. 28: complaints forwarded within 5 working days.
* arts. 31, 33, 34, 35, 37: the coima frames (escudos, as written), who is liable, the accessory closure (2 months –
  2 years) and its waiver by remedy within 30 working days (not for art. 15), the accessory interdiction (3 – 12 months).
* art. 42: entry into force 30 days after publication (1991-05-11) = 1991-06-10.

Modelling choices and readings:
* Working days ("dias úteis") are not computed from a calendar (holidays are not in the DB): the number of working days
  elapsed / of advance notice is an input. Calendar-day periods use `Date.addDays`.
* Year windows (art. 6-A, art. 25) run from a date to the same day-month `k` years later; art. 6-A windows are
  half-open `[s, s+k)`, art. 25 allows destruction from the anniversary on.
* Art. 25-A n.º 1 "nos primeiros 15 dias a que se refere o montante a pagar" is garbled; read as: within the first 15
  days of the period following the one the amount refers to (the start of that period is an input).
* Arts. 33 and 35 give a minimum only for natural persons ("ou até ... no caso de pessoas colectivas"); the legal-person
  minimum is a parameter (`minColectiva`); the usual reading takes the same minimum.
* Amounts in escudos as written; the text gives no euro conversion.

Notes (not findings):
* Art. 37 allows interdiction of a centre's responsible punished for art. 8 n.º 1 (whole), but under art. 31 the
  responsible is liable only for art. 8 n.º 1 b); a) and c) are association-only (n.º 2). The a)/c) part of the
  reference is dead (`art37_art8_only_alinea_b`), harmless.
* Art. 31 n.º 2 and n.º 4 refer to the whole art. 25-A, whose n.º 2 is a duty of the DGV; only n.º 1 can be infringed
  by an association. Harmless.
* Art. 6 n.º 4 sets no consequence for DGV silence (no tacit approval); with n.º 3, a centre without a decision may not
  operate (`art6_no_tacit_authorization`).
* The three lists of art. 31 n.ºs 1–3 are pairwise disjoint (`art31_lists_disjoint`), and every provision carrying the
  accessory closure of n.º 4 carries an association coima (`closure_implies_association_coima`).

Findings: none.
-/

namespace Law.Acts.DL_175_1991.P007

open Law

/-! ## Art. 6 — opening of exam centres -/

/-- Source: DL 175/1991 [corpo] art. 6 n.º 4 (vigor 1900-01-01). DGV decision due within 30 days of receipt of the
request; the document within the following 7 working days (`wdAfterDecision` is an input). -/
def art6Compliant (receipt decision : Date) (wdAfterDecision : Nat) : Prop :=
  decision ≤ receipt.addDays 30 ∧ wdAfterDecision ≤ 7

/-- Source: DL 175/1991 [corpo] art. 6 n.º 3 (vigor 1900-01-01). A centre may start activity only after authorization
by the director-geral de Viação. -/
def art6MayOperate (authorized : Bool) : Bool := authorized

/-- No tacit approval: without an authorization the centre cannot operate, whatever the delay of the DGV. -/
theorem art6_no_tacit_authorization : art6MayOperate false = false := rfl

/-! ## Art. 6-A — revocation of authorizations -/

/-- Anniversary `k` years after `d`. -/
def plusYears (d : Date) (k : Nat) : Date := ⟨d.y + k, d.m, d.d⟩

/-- Number of sanctions in the half-open window `[s, s + k years)`. -/
def countInWindow (sanctions : List Date) (s : Date) (k : Nat) : Nat :=
  (sanctions.filter (fun t => decide (s ≤ t) && decide (t < plusYears s k))).length

/-- Some window of `k` years starting at a sanction contains at least `n` sanctions. -/
def thresholdReached (sanctions : List Date) (k n : Nat) : Bool :=
  sanctions.any (fun s => decide (n ≤ countInWindow sanctions s k))

/-- Source: DL 175/1991 [corpo] art. 6-A n.º 1 (vigor 1997-12-06). The association's authorization is revoked when it is
sanctioned four times within five years for contra-ordenações of this act. -/
def art6A_revokeAssociation (sanctions : List Date) : Bool := thresholdReached sanctions 5 4

/-- Source: DL 175/1991 [corpo] art. 6-A n.º 2 (vigor 1997-12-06). A centre's authorization is revoked when, within
three years, the owner association is sanctioned three times for arts. 8 n.º 1 a)/c) or 9 relating to that centre
(`sanctions` lists only those sanctions). -/
def art6A_revokeCentre (sanctions : List Date) : Bool := thresholdReached sanctions 3 3

theorem countInWindow_le (l : List Date) (s : Date) (k : Nat) : countInWindow l s k ≤ l.length :=
  List.length_filter_le _ _

/-- Fewer than four sanctions never revoke the association's authorization. -/
theorem art6A_needs_four (l : List Date) (h : l.length < 4) : art6A_revokeAssociation l = false := by
  unfold art6A_revokeAssociation thresholdReached
  rw [List.any_eq_false]
  intro s _
  have := countInWindow_le l s 5
  simp only [decide_eq_true_eq]
  omega

/-- Example: four sanctions over 4 years revoke; the same four spread over 6 years do not. -/
example : art6A_revokeAssociation [⟨2000,1,1⟩, ⟨2001,1,1⟩, ⟨2002,1,1⟩, ⟨2003,12,31⟩] = true := by decide
example : art6A_revokeAssociation [⟨2000,1,1⟩, ⟨2002,1,1⟩, ⟨2004,1,1⟩, ⟨2006,1,1⟩] = false := by decide

/-! ## Arts. 20–23, 25, 28 — scheduling, lists, reports, archives, complaints -/

/-- Source: DL 175/1991 [corpo] art. 20 (vigor 1900-01-01). The centre fixes the date of the first test within at most
15 days of receiving the exam file (the date is fixed — `markedOn` — not necessarily held). -/
def art20Compliant (receipt markedOn : Date) : Prop := markedOn ≤ receipt.addDays 15

/-- Source: DL 175/1991 [corpo] art. 21 (vigor 1900-01-01). No more than 15 days between each test and the next one
(list of test dates in order). -/
def art21Compliant : List Date → Prop
  | a :: b :: rest => b ≤ a.addDays 15 ∧ art21Compliant (b :: rest)
  | _ => True

/-- Source: DL 175/1991 [corpo] art. 22 (vigor 1900-01-01). The candidate list is sent to the DGV at least 7 working days
before the tests (`wdBefore` is an input). -/
def art22Compliant (wdBefore : Nat) : Prop := 7 ≤ wdBefore

/-- Source: DL 175/1991 [corpo] art. 23 n.º 1 (vigor 1900-01-01). After a pass, the exam report goes to the regional
service within 2 working days. -/
def art23Compliant (wdElapsed : Nat) : Prop := wdElapsed ≤ 2

/-- Source: DL 175/1991 [corpo] art. 23 n.º 2 (vigor 1900-01-01). The learner licence serves as substitute guide when the
service cannot deliver the licence immediately, until it is delivered. -/
def art23SubstituteValid (deliveredImmediately licenceDelivered : Bool) : Bool :=
  !deliveredImmediately && !licenceDelivered

/-- Source: DL 175/1991 [corpo] art. 25 (vigor 1900-01-01). Exam files are kept five years from conclusion; afterwards
they may be destroyed. -/
def art25MayDestroy (conclusion today : Date) : Bool := decide (plusYears conclusion 5 ≤ today)

/-- Source: DL 175/1991 [corpo] art. 28 (vigor 1900-01-01). Complaints lodged at the centre are forwarded, with report
or answer, to the regional service within 5 working days. -/
def art28Compliant (wdElapsed : Nat) (withReport : Bool) : Prop := wdElapsed ≤ 5 ∧ withReport = true

/-! ## Art. 25-A — contribution to the fund -/

/-- Source: DL 175/1991 [corpo] art. 25-A n.º 1 (vigor 1999-04-26). Contribution rate: 8 % of the licence issue value. -/
def art25A_rate : Rate := 8000

/-- Source: DL 175/1991 [corpo] art. 25-A n.º 1 (vigor 1999-04-26). Amount owed (units of 10⁻⁵ cent): 8 % of the
licence issue value (parameter) for each practical exam held. -/
def art25A_contribution (issueValue : Cents) (practicalExams : Nat) : Int :=
  scaled issueValue art25A_rate * practicalExams

/-- Source: DL 175/1991 [corpo] art. 25-A n.º 1 (vigor 1999-04-26). Proof of payment sent within the first 15 days of
the following period (`periodStart`, reading in the header). -/
def art25A_proofOnTime (periodStart sent : Date) : Prop :=
  periodStart ≤ sent ∧ sent ≤ periodStart.addDays 14

theorem art25A_linear (v : Cents) (n m : Nat) :
    art25A_contribution v (n + m) = art25A_contribution v n + art25A_contribution v m := by
  unfold art25A_contribution; push_cast; rw [Int.mul_add]

/-! ## Arts. 31, 33–35, 37 — contra-ordenações -/

/-- Provisions whose infringement is sanctioned by art. 31. -/
inductive Prov
  | a6n3 | a7n2 | a8n1a | a8n1b | a8n1c | a9 | a10n1 | a10An1 | a10An3 | a10An4 | a15 | a16 | a18n1
  | a20 | a21 | a22 | a23n1 | a24 | a25 | a25A | a27n1 | a28 | a29
  deriving DecidableEq, Repr

open Prov

/-- Source: DL 175/1991 [corpo] art. 31 n.º 1 (vigor 1998-07-20). Infringements imputed to both the association and the
centre's responsible. -/
def art31_list1 : List Prov := [a6n3, a7n2, a8n1b, a10An1, a10An3, a10An4, a15, a22, a27n1, a29]

/-- Source: DL 175/1991 [corpo] art. 31 n.º 2 (vigor 1998-07-20). Infringements sanctioned on the association only. -/
def art31_list2 : List Prov := [a8n1a, a8n1c, a9, a18n1, a25A]

/-- Source: DL 175/1991 [corpo] art. 31 n.º 3 (vigor 1998-07-20). Infringements sanctioned on the responsible only. -/
def art31_list3 : List Prov := [a10n1, a16, a20, a21, a23n1, a24, a25, a28]

/-- A coima frame `(min, max)` in escudos. -/
abbrev Frame := Int × Int

/-- Source: DL 175/1991 [corpo] art. 31 n.º 1 a) (vigor 1998-07-20). Association frame: 300 000$00–3 000 000$00, or
100 000$00–1 000 000$00 for arts. 7 n.º 2 and 29; n.º 2 gives 300 000$00–3 000 000$00. -/
def associationFrame (p : Prov) : Option Frame :=
  if p ∈ art31_list1 then
    (if p = a7n2 ∨ p = a29 then some (100000, 1000000) else some (300000, 3000000))
  else if p ∈ art31_list2 then some (300000, 3000000)
  else none

/-- Source: DL 175/1991 [corpo] art. 31 n.º 1 b) (vigor 1998-07-20). Responsible's frame 50 000$00–500 000$00 under
n.º 1 b) and n.º 3. -/
def responsibleFrame (p : Prov) : Option Frame :=
  if p ∈ art31_list1 ∨ p ∈ art31_list3 then some (50000, 500000) else none

/-- Source: DL 175/1991 [corpo] art. 31 n.º 4 (vigor 1998-07-20). Provisions carrying the accessory closure of the centre
(2 months – 2 years): arts. 8 n.º 1 a)/c), 9, 10-A, 15, 25-A. -/
def closureEligible (p : Prov) : Bool :=
  p ∈ [a8n1a, a8n1c, a9, a10An1, a10An3, a10An4, a15, a25A]

/-- Source: DL 175/1991 [corpo] art. 31 n.º 4 (vigor 1998-07-20). Closure period, in months: 2 to 24. -/
def closurePeriodValid (months : Nat) : Prop := 2 ≤ months ∧ months ≤ 24

/-- Source: DL 175/1991 [corpo] art. 31 n.º 5 (vigor 1998-07-20). The closure does not apply if the fault is remedied
within 30 working days of the notification of CE art. 155 n.º 1 — except for art. 15. -/
def closureApplies (p : Prov) (remediedWdAfterNotice : Option Nat) : Bool :=
  closureEligible p &&
    (p == a15 || match remediedWdAfterNotice with
      | some wd => !(decide (wd ≤ 30))
      | none => true)

theorem art31_lists_disjoint :
    ∀ p : Prov, ¬ (p ∈ art31_list1 ∧ p ∈ art31_list2) ∧ ¬ (p ∈ art31_list1 ∧ p ∈ art31_list3) ∧
      ¬ (p ∈ art31_list2 ∧ p ∈ art31_list3) := by
  intro p; cases p <;> decide

/-- Every provision of art. 31 is sanctioned on someone. -/
theorem art31_total : ∀ p : Prov, associationFrame p ≠ none ∨ responsibleFrame p ≠ none := by
  intro p; cases p <;> decide

theorem closure_implies_association_coima :
    ∀ p : Prov, closureEligible p = true → associationFrame p ≠ none := by
  intro p; cases p <;> decide

/-- Remedy within 30 working days lifts the closure for every eligible provision but art. 15. -/
theorem remedy_lifts_closure (p : Prov) (wd : Nat) (hwd : wd ≤ 30) (h15 : p ≠ a15) :
    closureApplies p (some wd) = false := by
  cases p <;> simp_all [closureApplies, closureEligible] <;> omega

/-- The art. 6-A n.º 2 offences (8 n.º 1 a)/c), 9) are association-only and carry the closure. -/
theorem art6A_offences_association_only :
    ∀ p ∈ [a8n1a, a8n1c, a9], associationFrame p = some (300000, 3000000) ∧
      responsibleFrame p = none ∧ closureEligible p = true := by decide

/-- Source: DL 175/1991 [corpo] art. 37 (vigor 1900-01-01). Accessory interdiction (3 months – 1 year) for a centre's
responsible punished for arts. 6 n.º 3, 8 n.º 1 or 16. -/
def art37Eligible (p : Prov) (responsiblePunished : Bool) : Bool :=
  responsiblePunished && (p ∈ [a6n3, a8n1a, a8n1b, a8n1c, a16])

/-- Source: DL 175/1991 [corpo] art. 37 (vigor 1900-01-01). Interdiction period, in months: 3 to 12. -/
def art37PeriodValid (months : Nat) : Prop := 3 ≤ months ∧ months ≤ 12

/-- Within art. 8 n.º 1, a responsible can only be punished (art. 31) for alínea b): the a)/c) part of art. 37 is
dead. -/
theorem art37_art8_only_alinea_b :
    ∀ p ∈ [a8n1a, a8n1b, a8n1c], responsibleFrame p ≠ none ↔ p = a8n1b := by decide

/-- Source: DL 175/1991 [corpo] art. 33 (vigor 1900-01-01). False declarations in authorization/credential processes:
natural persons 400 000$00–500 000$00; legal persons up to 1 500 000$00 (minimum a parameter). -/
def art33Frame (legalPerson : Bool) (minColectiva : Int) : Frame :=
  if legalPerson then (minColectiva, 1500000) else (400000, 500000)

/-- Source: DL 175/1991 [corpo] art. 34 (vigor 1997-12-06). Infringement of art. 10 n.º 3 (vehicles for exams) and art.
19 (remittance of exam files): 150 000$00–750 000$00. -/
def art34Frame : Frame := (150000, 750000)

/-- Source: DL 175/1991 [corpo] art. 35 (vigor 1900-01-01). Conducting exams without authorization or qualification:
natural persons 450 000$00–500 000$00; legal persons up to 3 000 000$00 (minimum a parameter). -/
def art35Frame (legalPerson : Bool) (minColectiva : Int) : Frame :=
  if legalPerson then (minColectiva, 3000000) else (450000, 500000)

/-- Whether an amount lies within a frame. -/
def inFrame (f : Frame) (x : Int) : Prop := f.1 ≤ x ∧ x ≤ f.2

/-- Under the same-minimum reading, legal persons' frames contain the natural persons' ones (arts. 33 and 35). -/
theorem legal_frame_contains_natural (x : Int) :
    (inFrame (art33Frame false 0) x → inFrame (art33Frame true 400000) x) ∧
    (inFrame (art35Frame false 0) x → inFrame (art35Frame true 450000) x) := by
  simp only [inFrame, art33Frame, art35Frame, Bool.false_eq_true, if_false, if_true]; omega

/-! ## Art. 42 — entry into force -/

/-- Source: DL 175/1991 [corpo] art. 42 (vigor 1900-01-01). In force 30 days after publication (DR of 1991-05-11). -/
def art42_entryIntoForce : Date := Date.addDays ⟨1991, 5, 11⟩ 30

theorem art42_date : art42_entryIntoForce = ⟨1991, 6, 10⟩ := by decide

end Law.Acts.DL_175_1991.P007
