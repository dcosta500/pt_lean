import Law.Common

/-!
# Varios batch 2000 — Mar 2020 control support (Portaria 112/2016), ESPAP fee (Portaria 40/2017),
CAVI funding caps (Portaria 342/2017), dockworkers' civil requisition (Portaria 73-A/2020),
COVID social-response support (Portarias 85-A/2020, 178/2020), aquaculture COVID compensation
(Portaria 162-B/2020)

## Articles formalized (text read from `data/dre.sqlite3`)
* Portaria 112/2016 [anexo] (Mar 2020, control and enforcement):
  art. 8 eligible expenses, incl. the f) "pelo menos 60 %" usage condition and n.º 2 catch-all
  (`p112EligibleExpense`); art. 9 support rate 100 %, FEAMP 90 % or 70 % (`p112FeampRate`,
  `p112NationalShare`); art. 13 competence (≥ 2 500 000 € → minister) and the 40 / 60 / 5 / 5
  business-day deadlines, rejection for missing documents (`p112Decider`, `p112*Ok`);
  art. 14 30-business-day acceptance or caducidade (`p112ApprovalSurvives`); art. 16 advances
  ≤ 50 % after acceptance, within availability, advances + reimbursements ≤ aid (`p112AdvanceOk`);
  art. 17 start within 90 days of acceptance, extension (`p112StartOk`, `p112ObligationsOk`).
* Portaria 40/2017 [corpo] art. 2: ESPAP level-1 fee (0 % / 0,5 % / 1 % on semester invoicing
  bands 125 000 € / 250 000 €), level-2 fee (0 % / 1,5 % above 125 000 €), 2,5 % cap, semi-annual
  assessment in March and September (`p40Level1`, `p40Level2`, `p40Total`, `p40AssessmentMonth`).
* Portaria 342/2017 [decreto] art. 4: CAVI caps — 2 300 000 € per project, 175 000 € functioning,
  1 200 / 1 100 / 900 € per month per person for staff (mandatory employer charges on top),
  16 000 € training (`p342*`).
* Portaria 73-A/2020 [corpo] arts. 1–3: strike windows (`p73StrikeWindows`), who is requisitioned
  on each day and the 48 h / 24 h communication chain (`p73Requisitioned`, `p73*`), sick-leave
  proof and unjustified absence (`p73AbsenceUnjustified`), duration until 2020-03-30 or end of
  strike if earlier (`p73EndDate`).
* Portaria 85-A/2020 [corpo] art. 4 (comparticipação frozen at Feb 2020 for three months, and
  not below the last processed month — `p85PaymentOk`) and art. 5 (day-centre support moved to
  home: increase by the SAD/day-centre difference, at most 100 % of services, floor at the day-centre
  value — `p85DomiciledAmount`).
* Portaria 178/2020 [corpo] art. 4 (investment ≤ 10 000 €), art. 5 (expenses dated
  2020-03-19 … 2020-12-31, needs ≤ 6 months, listed categories), art. 8 (decision in 10 business
  days, caducidade at 30 days, 80 % non-repayable grant, 9 M€ reinforcement), art. 9 (50 %
  automatic advance, final claim within 60 business days, regularised tax/contributory status).
* Portaria 162-B/2020 [anexo] art. 4 (loss > 25 % in 2020-03-01…06-30 or 2020-10-01…12-31 vs
  2019), art. 5 (eligible firms), art. 6 (support = monthly loss, ×2 above 40 %; rate 100 %, 75 %
  FEAMP; rateio), art. 7 (deadlines 2020-07-31 / 2021-02-15, one application per beneficiary),
  art. 8 (20 / 30 business days from the closing date), art. 9 (30 business-day acceptance),
  art. 11 (keep the establishment 5 years, 3 for SMEs, from payment).

## Modelling choices
* Money in cents, rates in milli-percent (`Law.Common`). Business-day deadlines are counts of
  business days elapsed since the stated trigger (`Nat`); the calendar of business days is not
  modelled. Calendar-day periods ("90 dias", "30 dias") likewise are counts of days.
* Judgment inputs ("motivo justificado", "imprescindíveis", "motivo atendível", "força maior")
  are named `Bool` inputs.
* Portaria 40/2017: the formula "(VFS ≤ 125 000 × 0 %) + (VFS > 125 000 ≤ 250 000 × 0,5 %) +
  (VFS > 250 000 × 1 %)" with "VFS – valor da faturação semestral por intervalos" is read as a
  marginal (tranche) schedule (`p40Level1`); the alternative whole-amount reading is
  `p40Level1Whole`. The interval table itself is "(ver documento original)". The level-2 percentage
  is a parameter ("percentagens a aplicar consoante índice de complexidade"; the formula in the text
  shows 1,5 %). The n.º 5 cap "valor percentual ... não poderá ... ser superior a 2,5 %" is applied
  to the combined effective rate.
* Portaria 85-A/2020 art. 5: the increase is the SAD–day-centre difference scaled by the share of
  services actually provided, capped at 100 % (reading of "até ao limite máximo de serviços
  prestados a 100 %").
* Portaria 162-B/2020 art. 6: the monthly loss is `H - P` (2019 homologous monthly average minus the
  period's monthly average, art. 4 n.º 2); the ratio thresholds are compared exactly
  (`(H-P)·100 % > 25 %·H`).
* Portaria 73-A/2020: time in hours (`Nat`) for the 48 h / 24 h chain.

## Theorems
* `p112_national_share`: national counterpart 10 % normally, 30 % for art. 4 e) operations.
* `p112_parecer_before_decision`, `p112_last_communication`: the 40-day opinion leaves 20 business
  days before the 60-day decision deadline; the applicant learns of the decision at the latest
  on business day 65.
* `p112_advances_bounded`: allowed advances never exceed 50 % of the aid.
* `p40_marginal_continuous`, `p40_whole_cliff125`, `p40_whole_cliff250`: the two readings of the
  fee schedule differ — the whole-amount reading jumps by 625 € at 125 000 € and by 1 250 € at
  250 000 €; the marginal one grows by at most 1 % per cent invoiced. `p40_readings_differ`.
* `p40_cap_never_binds`: with the 1,5 % level-2 rate shown in the text, level 1 + level 2 never
  reach the 2,5 % cap (it can only bite if ESPAP fixes a higher complexity percentage,
  `p40_cap_binds_above`).
* `p73_no_overlap`: when the company communicates on time (≥ 48 h before), the union's 24 h window
  closes no later than the start of the 24 h window in which the company may requisition.
* `p73_end_not_after_notice`: the requisition never outlasts 2020-03-30.
* `p85_domiciled_between`: the art. 5 amount lies between the day-centre and SAD values.
* `p178_max_incentive`, `p178_max_advance`: at most 8 000 € of incentive and a 4 000 € advance.
* `p162_support_mono`, `p162_cliff40`: support is nondecreasing in the loss but jumps (doubles) just
  above 40 %; `p162_support_le_twice_history`.
* `p162_one_application`: read literally, art. 7 n.º 4 admits one application per beneficiary under
  the regime, so a firm that applied for the 1st period cannot apply for the 2nd.

## Notes (not findings)
* Portaria 162-B/2020 art. 7 n.º 4 ("apenas é admitida uma candidatura por beneficiário") sits
  beside two application windows (one per period). Read literally it limits each firm to one of
  the two periods (`p162_one_application`); whether that is intended (single support per firm) or a
  leftover from before the 2nd period was added is not decidable from the text. Flagged for the
  reviewer, not claimed as a finding.
* Portaria 40/2017 art. 2 n.º 5 (2,5 % cap) is redundant with the percentages printed in n.ºs 3–4
  (`p40_cap_never_binds`) unless the missing level-2 table holds higher percentages.
* Portaria 85-A/2020 art. 4: n.º 1 fixes the amount at the February 2020 value; n.º 2 requires
  "igual ou superior ao processado no último mês" of communicated attendance. Both can hold only
  if that last processed month does not exceed February's value (`p85_consistent_iff`); that is a
  factual matter, not shown to fail.
* Portaria 162-B/2020 art. 4 leaves July–September 2020 uncovered; intentional periods, no claim.
* Cross-references to DL 159/2014 (arts. 11, 13, 15, 20, 21, 24), Reg. (UE) 1303/2013, Despacho
  9/2020, CT art. 254 and Portaria 112/2016 art. 4 e) were not read; they are inputs only.
* Portaria 73-A/2020 is a spent measure (effects until 2020-03-30 at the latest, art. 3); it is
  formalized as text, not as current law.

## Findings
None.
-/

namespace Law.Acts.Varios.P2000

open Law

/-- `omega` after exposing `Cents`/`Rate` as `Int`. -/
macro "lomega" : tactic => `(tactic| ((try unfold Cents at *) <;> (try unfold Rate at *) <;> (try unfold full at *) <;> omega))

/-- 100 % in milli-percent. -/
def full : Rate := 100000

/-! ## Portaria 112/2016 -/

/-- Expense categories of art. 8 n.º 1 a)–n). -/
inductive P112Cat
  | a | b | c | d | e | f | g | h | i | j | k | l | m | n
  deriving DecidableEq, Repr

/-- Source: Portaria 112/2016 [anexo] art. 8 (vigor 2019-12-03). An expense is eligible if it is
in a listed category (for f), equipment used for fisheries control "em pelo menos 60 %" of yearly
use time), or under n.º 2 if indispensable to the operation's objectives and approved by the
manager. `useShare` is in milli-percent. -/
def p112EligibleExpense (cat : Option P112Cat) (useShare : Rate)
    (indispensable approvedByManager : Bool) : Bool :=
  match cat with
  | some .f => decide (60000 ≤ useShare)
  | some _ => true
  | none => indispensable && approvedByManager

/-- Source: Portaria 112/2016 [anexo] art. 9 (vigor 1900-01-01). Public support rate 100 % of
eligible expenses, of which FEAMP 90 %, or 70 % for operations under art. 4 e). -/
def p112PublicRate : Rate := full

/-- Source: Portaria 112/2016 [anexo] art. 9 (vigor 1900-01-01). FEAMP co-financing share. -/
def p112FeampRate (art4e : Bool) : Rate := if art4e then 70000 else 90000

/-- National counterpart = public rate − FEAMP rate. -/
def p112NationalShare (art4e : Bool) : Rate := p112PublicRate - p112FeampRate art4e

theorem p112_national_share :
    p112NationalShare false = 10000 ∧ p112NationalShare true = 30000 := by decide

/-- Who decides an application under art. 13. -/
inductive Decider | gestor | ministroMar
  deriving DecidableEq, Repr

/-- Source: Portaria 112/2016 [anexo] art. 13 n.º 6 (vigor 1900-01-01). Operations with eligible
investment "igual ou superior a 2.500.000,00" € are decided by the minister for the sea;
otherwise by the manager (n.º 4). -/
def p112Decider (eligibleInvestment : Cents) : Decider :=
  if 250000000 ≤ eligibleInvestment then .ministroMar else .gestor

/-- Source: Portaria 112/2016 [anexo] art. 13 n.º 3 (vigor 1900-01-01). DGRM's opinion reaches the
managing authority within 40 business days of the application. -/
def p112ParecerDeadline : Nat := 40

/-- Source: Portaria 112/2016 [anexo] art. 13 n.º 8 (vigor 1900-01-01). Decision within 60
business days of the application; communicated within 5 business days of its issue (n.º 8),
and approvals to IFAP within 5 business days (n.º 9). -/
def p112DecisionDeadline : Nat := 60
def p112CommDeadline : Nat := 5

/-- Source: Portaria 112/2016 [anexo] art. 13 (vigor 1900-01-01). Timeliness of the procedure:
`parecerDay`, `decisionDay` in business days from the application; `commDay`, `ifapDay` from the
decision. -/
def p112ProcedureOk (parecerDay decisionDay commDay ifapDay : Nat) (approved : Bool) : Bool :=
  parecerDay ≤ p112ParecerDeadline && decisionDay ≤ p112DecisionDeadline &&
    commDay ≤ p112CommDeadline && (!approved || ifapDay ≤ p112CommDeadline)

/-- Source: Portaria 112/2016 [anexo] art. 13 n.º 2 (vigor 1900-01-01). Failure to deliver
requested documents, or no reply within the set period, is a ground for rejection. -/
def p112RejectionGround (requested delivered : Bool) (replyDay limit : Nat) : Bool :=
  requested && (!delivered || limit < replyDay)

theorem p112_parecer_before_decision : p112ParecerDeadline + 20 = p112DecisionDeadline := rfl

/-- The applicant learns of a timely decision at the latest on business day 65. -/
theorem p112_last_communication (d c : Nat) (h : p112ProcedureOk 0 d c 0 false = true) :
    d + c ≤ 65 := by
  simp [p112ProcedureOk, p112ParecerDeadline, p112DecisionDeadline, p112CommDeadline] at h
  lomega

/-- Acceptance rule shared by Portaria 112/2016 art. 14 and Portaria 162-B/2020 art. 9: 30
business days, else caducidade, unless a justified motive not attributable to the beneficiary is
accepted by the manager. `submittedDay = none` means never submitted. -/
def acceptanceSurvives (submittedDay : Option Nat) (justifiedAccepted : Bool) : Bool :=
  match submittedDay with
  | some d => decide (d ≤ 30) || justifiedAccepted
  | none => justifiedAccepted

/-- Source: Portaria 112/2016 [anexo] art. 14 n.º 2 (vigor 1900-01-01). The approval survives iff
the acceptance term is submitted within 30 business days, or a justified non-attributable motive
is accepted by the manager. -/
def p112ApprovalSurvives (submittedDay : Option Nat) (justifiedAccepted : Bool) : Bool :=
  acceptanceSurvives submittedDay justifiedAccepted

/-- Source: Portaria 112/2016 [anexo] art. 16 (vigor 1900-01-01). Advances: only after the
acceptance term (n.º 1), totalling at most 50 % of the aid (n.º 1) and the Mar 2020 availability
(n.º 2), and advances + reimbursement payments not exceeding the total public aid (n.º 3). -/
def p112AdvanceOk (accepted : Bool) (aid totalAdvances available reimbursements : Cents) : Bool :=
  accepted && decide (totalAdvances * 2 ≤ aid) && decide (totalAdvances ≤ available) &&
    decide (totalAdvances + reimbursements ≤ aid)

theorem p112_advances_bounded (acc : Bool) (aid a av r : Cents)
    (h : p112AdvanceOk acc aid a av r = true) : a * 2 ≤ aid := by
  simp [p112AdvanceOk] at h; lomega

/-- Source: Portaria 112/2016 [anexo] art. 17 n.º 1 a) e n.º 2 (vigor 1900-01-01). Execution must
start within 90 days of the acceptance term's submission; exceptionally the manager may extend it
when the need is justified and not attributable to the beneficiary (`extension` days granted). -/
def p112StartOk (startDay : Nat) (justifiedNotImputable : Bool) (extension : Nat) : Bool :=
  decide (startDay ≤ 90) || (justifiedNotImputable && decide (startDay ≤ 90 + extension))

/-- Source: Portaria 112/2016 [anexo] art. 17 n.º 1 (vigor 1900-01-01). All beneficiary
obligations a)–d): timely start, full application of the aid, punctual third-party obligations,
no change of the operation without the manager's prior authorisation. -/
def p112ObligationsOk (startOk aidFullyApplied thirdPartyOk changed authorised : Bool) : Bool :=
  startOk && aidFullyApplied && thirdPartyOk && (!changed || authorised)

/-! ## Portaria 40/2017 art. 2 -/

/-- Portion of `v` lying in the band `(lo, hi]`. -/
def band (v lo hi : Cents) : Cents := max 0 (min v hi - lo)

/-- Source: Portaria 40/2017 [corpo] art. 2 n.º 3 (vigor 2018-04-05). Level-1 fee on semester
invoicing `v` (cents, without VAT), marginal reading: 0 % up to 125 000 €, 0,5 % on 125 000–250 000 €,
1 % above 250 000 €. Result in cents × milli-percent. -/
def p40Level1 (v : Cents) : Int :=
  band v 12500000 25000000 * 500 + max 0 (v - 25000000) * 1000

/-- Source: Portaria 40/2017 [corpo] art. 2 n.º 3 (vigor 2018-04-05). Alternative whole-amount
reading: the bracket's percentage applied to the whole invoicing. -/
def p40Level1Whole (v : Cents) : Int :=
  if v ≤ 12500000 then 0 else if v ≤ 25000000 then v * 500 else v * 1000

/-- Source: Portaria 40/2017 [corpo] art. 2 n.º 4 (vigor 2018-04-05). Level-2 fee (contracts of
higher complexity, criteria set by ESPAP): 0 % up to 125 000 €, `p2` above (1,5 % in the text). -/
def p40Level2 (p2 : Rate) (v : Cents) : Int := max 0 (v - 12500000) * p2

/-- Source: Portaria 40/2017 [corpo] art. 2 n.º 5 (vigor 2018-04-05). Total fee, with the
percentage capped at 2,5 %. -/
def p40Total (level2 : Bool) (p2 : Rate) (v : Cents) : Int :=
  min (p40Level1 v + (if level2 then p40Level2 p2 v else 0)) (v * 2500)

/-- Source: Portaria 40/2017 [corpo] art. 2 n.º 6 (vigor 2018-04-05). Assessment is semi-annual,
in March and September. -/
def p40AssessmentMonth (m : Nat) : Bool := m == 3 || m == 9

theorem p40_marginal_continuous (v : Cents) (h : 0 ≤ v) :
    p40Level1 v ≤ p40Level1 (v + 1) ∧ p40Level1 (v + 1) ≤ p40Level1 v + 1000 := by
  unfold p40Level1 band; lomega

theorem p40_whole_cliff125 :
    p40Level1Whole 12500000 = 0 ∧ p40Level1Whole 12500001 = 6250000500 := by decide

theorem p40_whole_cliff250 :
    p40Level1Whole 25000000 = 12500000000 ∧ p40Level1Whole 25000001 = 25000001000 := by decide

theorem p40_readings_differ : p40Level1 20000000 = 3750000000 ∧
    p40Level1Whole 20000000 = 10000000000 := by decide

theorem p40_cap_never_binds (v : Cents) (h : 0 ≤ v) :
    p40Total true 1500 v = p40Level1 v + p40Level2 1500 v := by
  unfold p40Total p40Level1 p40Level2 band; simp only [if_true]; lomega

theorem p40_cap_binds_above : p40Total true 2000 100000000 < p40Level1 100000000 +
    p40Level2 2000 100000000 := by decide

/-! ## Portaria 342/2017 art. 4 -/

/-- Source: Portaria 342/2017 [decreto] art. 4 n.º 1 (vigor 2022-01-28). Each project supported
up to 2 300 000 €. -/
def p342ProjectSupport (requested : Cents) : Cents := min requested 230000000

/-- Source: Portaria 342/2017 [decreto] art. 4 n.º 2 a) (vigor 2022-01-28). CAVI functioning
costs (excluding training), up to 175 000 € per application over the whole period. -/
def p342Functioning (costs : Cents) : Cents := min costs 17500000

inductive P342Role | direcaoTecnica | tecnico | assistentePessoal
  deriving DecidableEq, Repr

/-- Source: Portaria 342/2017 [decreto] art. 4 n.º 2 b) (vigor 2022-01-28). Monthly cap per
person: 1 200 € technical director, 1 100 € technical staff, 900 € personal assistant (40 h/week). -/
def p342StaffCap : P342Role → Cents
  | .direcaoTecnica => 120000
  | .tecnico => 110000
  | .assistentePessoal => 90000

/-- Source: Portaria 342/2017 [decreto] art. 4 n.º 2 b) (vigor 2022-01-28). Eligible monthly staff
cost: remuneration up to the cap, plus mandatory employer charges and documented regular
payments (not capped). -/
def p342StaffEligible (r : P342Role) (remuneration employerCharges : Cents) : Cents :=
  min remuneration (p342StaffCap r) + employerCharges

/-- Source: Portaria 342/2017 [decreto] art. 4 n.º 2 c) (vigor 2022-01-28). Training costs, at
most 16 000 € per application over the whole period. -/
def p342Training (costs : Cents) : Cents := min costs 1600000

theorem p342_staff_cap_order :
    p342StaffCap .assistentePessoal < p342StaffCap .tecnico ∧
      p342StaffCap .tecnico < p342StaffCap .direcaoTecnica := by decide

/-! ## Portaria 73-A/2020 -/

/-- An instant: date and hour. -/
structure Instant where
  date : Date
  hour : Nat
  deriving DecidableEq, Repr

def Instant.key (t : Instant) : Nat := t.date.key * 100 + t.hour

/-- Source: Portaria 73-A/2020 [corpo] art. 1 n.º 2 (vigor 1900-01-01). Strike notices: from 8 h
on 2020-03-09 and from 8 h on 2020-03-16, both to 8 h on 2020-03-30. -/
def p73StrikeWindows : List (Instant × Instant) :=
  [(⟨⟨2020, 3, 9⟩, 8⟩, ⟨⟨2020, 3, 30⟩, 8⟩), (⟨⟨2020, 3, 16⟩, 8⟩, ⟨⟨2020, 3, 30⟩, 8⟩)]

/-- Source: Portaria 73-A/2020 [corpo] art. 1 n.º 1 (vigor 1900-01-01). Scope: dock and port
workers of companies where non-compliance with the minimum services of Despacho 9/2020 is proven. -/
def p73InScope (dockOrPortWorker companyNonCompliant : Bool) : Bool :=
  dockOrPortWorker && companyNonCompliant

/-- Source of the worker pool on a given day. -/
inductive Pool | designatedMinServices | roster | unionDesignated | volunteers
  deriving DecidableEq, Repr

/-- Source: Portaria 73-A/2020 [corpo] art. 2 n.ºs 2, 4–6 (vigor 1900-01-01). Pool requisitioned on a
day of March 2020: on 18–20 March those who should have been designated for minimum services, else
the roster; from 21 March those designated by the union, failing that (company requisitions)
volunteers, else the service roster. -/
def p73Requisitioned (day : Nat) (designatedExists unionDesignated volunteersEnough : Bool) :
    Option Pool :=
  if 18 ≤ day ∧ day ≤ 20 then some (if designatedExists then .designatedMinServices else .roster)
  else if 21 ≤ day then
    some (if unionDesignated then .unionDesignated else if volunteersEnough then .volunteers
      else .roster)
  else none

/-- Source: Portaria 73-A/2020 [corpo] art. 2 n.º 3 (vigor 1900-01-01). The company's
communication (hour `c`) is at least 48 h before the strike day starting at hour `s`. -/
def p73CommTimely (c s : Nat) : Bool := c + 48 ≤ s

/-- Source: Portaria 73-A/2020 [corpo] art. 2 n.º 4 (vigor 1900-01-01). The union designates within
24 h of the communication. -/
def p73UnionWindowEnd (c : Nat) : Nat := c + 24

/-- Source: Portaria 73-A/2020 [corpo] art. 2 n.º 5 (vigor 1900-01-01). Failing designation, the
company requisitions in the 24 h preceding the strike day. -/
def p73CompanyWindow (s : Nat) : Nat × Nat := (s - 24, s)

theorem p73_no_overlap (c s : Nat) (h : p73CommTimely c s = true) :
    p73UnionWindowEnd c ≤ (p73CompanyWindow s).1 := by
  simp [p73CommTimely, p73UnionWindowEnd, p73CompanyWindow] at *; lomega

/-- Source: Portaria 73-A/2020 [corpo] art. 2 n.ºs 9–11 (vigor 1900-01-01). A sickness absence
is unjustified if no SNS temporary-incapacity certificate is delivered, or if the worker opposes
the medical check without an acceptable reason ("sem motivo atendível"). -/
def p73AbsenceUnjustified (certificateDelivered opposedCheck motivoAtendivel : Bool) : Bool :=
  !certificateDelivered || (opposedCheck && !motivoAtendivel)

/-- Source: Portaria 73-A/2020 [corpo] art. 3 (vigor 1900-01-01). The requisition lasts until
2020-03-30 or the end of the strike, if earlier. -/
def p73EndDate (strikeEnd : Date) : Date :=
  if strikeEnd ≤ ⟨2020, 3, 30⟩ then strikeEnd else ⟨2020, 3, 30⟩

theorem p73_end_not_after_notice (e : Date) : p73EndDate e ≤ ⟨2020, 3, 30⟩ := by
  unfold p73EndDate; split
  · assumption
  · show (Date.key ⟨2020, 3, 30⟩) ≤ Date.key ⟨2020, 3, 30⟩; exact Nat.le_refl _

/-! ## Portaria 85-A/2020 -/

/-- Source: Portaria 85-A/2020 [corpo] art. 4 n.ºs 1–2 (vigor 1900-01-01). For suspended social
responses, during the three months (`monthIndex` 1..3) the payment equals the February 2020 value
(n.º 1) and is not below the amount processed in the last month of communicated attendance (n.º 2). -/
def p85PaymentOk (monthIndex : Nat) (payment febValue lastProcessed : Cents) : Bool :=
  !(1 ≤ monthIndex && monthIndex ≤ 3) || (payment == febValue && decide (lastProcessed ≤ payment))

theorem p85_consistent_iff (m : Nat) (hm : 1 ≤ m ∧ m ≤ 3) (feb last : Cents) :
    (∃ p, p85PaymentOk m p feb last = true) ↔ last ≤ feb := by
  constructor
  · rintro ⟨p, hp⟩
    have h1 : (1 ≤ m && m ≤ 3) = true := by simp; lomega
    simp [p85PaymentOk, h1] at hp; lomega
  · intro h; exact ⟨feb, by
      have h1 : (1 ≤ m && m ≤ 3) = true := by simp; lomega
      simp [p85PaymentOk, h1]; exact h⟩

/-- Source: Portaria 85-A/2020 [corpo] art. 5 n.ºs 1 e 4 (vigor 1900-01-01). Day-centre support
delivered at home: day-centre comparticipation `cd` increased by the difference to the home-support
value `sad`, scaled by the share of services provided (milli-percent, capped at 100 %); never below
`cd`. Result in cents × milli-percent. -/
def p85DomiciledAmount (cd sad : Cents) (servicesShare : Rate) : Int :=
  cd * full + max 0 (sad - cd) * max 0 (min servicesShare full)

theorem p85_domiciled_between (cd sad : Cents) (s : Rate) (h : cd ≤ sad) :
    cd * full ≤ p85DomiciledAmount cd sad s ∧ p85DomiciledAmount cd sad s ≤ sad * full := by
  unfold p85DomiciledAmount full
  have h0 : 0 ≤ max 0 (min s 100000) := Int.le_max_left _ _
  have h1 : max 0 (min s 100000) ≤ 100000 := by lomega
  have hd : max 0 (sad - cd) = sad - cd := by lomega
  rw [hd]
  constructor
  · have := Int.mul_nonneg (show 0 ≤ sad - cd by lomega) h0; lomega
  · have := Int.mul_le_mul_of_nonneg_left h1 (show 0 ≤ sad - cd by lomega)
    have e : (sad - cd) * 100000 = sad * 100000 - cd * 100000 := Int.sub_mul _ _ _
    lomega

/-! ## Portaria 178/2020 -/

/-- Source: Portaria 178/2020 [corpo] art. 4 (vigor 1900-01-01). Project eligibility: eligible
investment not above 10 000 €, for COVID-19 adaptation, in conformity with the applicable rules. -/
def p178ProjectEligible (investment : Cents) (covidAdaptation conforms : Bool) : Bool :=
  decide (investment ≤ 1000000) && covidAdaptation && conforms

/-- Source: Portaria 178/2020 [corpo] art. 5 (vigor 1900-01-01). An expense is eligible if in a
listed category a)–i), made on or after 2020-03-19, executed by 2020-12-31, covering needs of at
most six months. -/
def p178ExpenseEligible (listed : Bool) (made executedBy : Date) (monthsCovered : Nat) : Bool :=
  listed && decide ((⟨2020, 3, 19⟩ : Date) ≤ made) && decide (executedBy ≤ (⟨2020, 12, 31⟩ : Date))
    && decide (monthsCovered ≤ 6)

/-- Source: Portaria 178/2020 [corpo] art. 8 n.º 8 (vigor 2020-11-20). Non-repayable grant of 80 %
of eligible expenses incurred. Result in cents × milli-percent. -/
def p178Incentive (eligibleSpent : Cents) : Int := eligibleSpent * 80000

/-- Source: Portaria 178/2020 [corpo] art. 8 n.ºs 3 e 6 (vigor 2020-11-20). ISS decides within 10
business days of the application; the approval lapses if the acceptance term is not signed within
30 days of the decision. -/
def p178DecisionTimely (businessDays : Nat) : Bool := businessDays ≤ 10
def p178ApprovalSurvives (signedDay : Option Nat) : Bool :=
  match signedDay with
  | some d => d ≤ 30
  | none => false

/-- Source: Portaria 178/2020 [corpo] art. 8 n.º 7 (vigor 2020-11-20). Reinforcement of the
Adaptar Social + allocation: 9 million euros. -/
def p178Reinforcement : Cents := 900000000

/-- Source: Portaria 178/2020 [corpo] art. 9 n.º 2 a) (vigor 1900-01-01). Automatic initial advance
of 50 % of the approved incentive, after validation of the acceptance term. Units of `approved`. -/
def p178Advance (acceptanceValidated : Bool) (approved : Int) : Int :=
  if acceptanceValidated then approved / 2 else 0

/-- Source: Portaria 178/2020 [corpo] art. 9 n.ºs 2 b) e 3 (vigor 1900-01-01). The final payment
claim is due within 60 business days of project completion, certified by a certified accountant
or ROC; any payment requires regularised tax and social-security status. -/
def p178FinalPaymentOk (businessDaysAfterEnd : Nat) (certified taxOk ssOk : Bool) : Bool :=
  decide (businessDaysAfterEnd ≤ 60) && certified && taxOk && ssOk

theorem p178_max_incentive (inv : Cents) (h0 : 0 ≤ inv) (cov c : Bool)
    (h : p178ProjectEligible inv cov c = true) : p178Incentive inv ≤ 800000 * 100000 := by
  simp [p178ProjectEligible] at h; unfold p178Incentive; lomega

theorem p178_max_advance (inv : Cents) (h0 : 0 ≤ inv) (h : inv ≤ 1000000) :
    p178Advance true (p178Incentive inv) ≤ 400000 * 100000 := by
  unfold p178Advance p178Incentive; simp only [if_true]; lomega

/-! ## Portaria 162-B/2020 -/

/-- Source: Portaria 162-B/2020 [anexo] art. 4 n.º 1 (vigor 2021-01-08). The two loss periods:
2020-03-01 … 2020-06-30 and 2020-10-01 … 2020-12-31. -/
def p162Period (t : Date) : Option Nat :=
  if (⟨2020, 3, 1⟩ : Date) ≤ t ∧ t ≤ (⟨2020, 6, 30⟩ : Date) then some 1
  else if (⟨2020, 10, 1⟩ : Date) ≤ t ∧ t ≤ (⟨2020, 12, 31⟩ : Date) then some 2
  else none

/-- Source: Portaria 162-B/2020 [anexo] art. 4 (vigor 2021-01-08). The operation qualifies when the
monthly average invoicing of the period `p` falls by more than 25 % against the 2019 homologous
monthly average `h` (n.º 2). -/
def p162LossEligible (h p : Cents) : Bool := decide ((h - p) * 100000 > 25000 * h)

/-- Source: Portaria 162-B/2020 [anexo] art. 5 (vigor 1900-01-01). Eligible firms: ≥ 12 months of
activity at application, valid licence/TAA, 2019 production surveys delivered, regularised tax and
contributory status (checkable up to the payment request). -/
def p162FirmEligible (monthsActive : Nat) (licence surveys2019 taxSsRegular : Bool) : Bool :=
  decide (12 ≤ monthsActive) && licence && surveys2019 && taxSsRegular

/-- Source: Portaria 162-B/2020 [anexo] art. 6 n.º 3 (vigor 1900-01-01). Support: the monthly average
loss `h - p` if the loss is above 25 % and at most 40 % of `h`; twice it above 40 %; else none. -/
def p162Support (h p : Cents) : Cents :=
  let l := h - p
  if l * 100000 > 40000 * h then 2 * l
  else if l * 100000 > 25000 * h then l
  else 0

/-- Source: Portaria 162-B/2020 [anexo] art. 6 n.ºs 1, 2 e 4 (vigor 1900-01-01). Non-repayable
grant; public rate at most 100 % (of which 75 % FEAMP), reduced pro rata (`rate`) when demand
exceeds the allocation. Result in cents × milli-percent. -/
def p162PublicSupport (rate : Rate) (h p : Cents) : Int :=
  p162Support h p * max 0 (min rate full)

def p162FeampRate : Rate := 75000

theorem p162_support_mono (h p1 p2 : Cents) (hh : 0 ≤ h) (hp : p2 ≤ p1) :
    p162Support h p1 ≤ p162Support h p2 := by
  unfold p162Support; simp only; split <;> split <;> (try split) <;> (try split) <;> lomega

theorem p162_cliff40 : p162Support 100000 60000 = 40000 ∧ p162Support 100000 59999 = 80002 := by
  decide

theorem p162_support_le_twice_history (h p : Cents) (hh : 0 ≤ h) (hp : 0 ≤ p) : p162Support h p ≤ 2 * h := by
  unfold p162Support; simp only; split <;> (try split) <;> lomega

/-- Source: Portaria 162-B/2020 [anexo] art. 7 (vigor 2021-01-08). Application deadlines:
2020-07-31 (1st period) and 2021-02-15 (2nd period); one application per beneficiary (n.º 4). -/
def p162Deadline : Nat → Option Date
  | 1 => some ⟨2020, 7, 31⟩
  | 2 => some ⟨2021, 2, 15⟩
  | _ => none

def p162ApplicationAdmissible (period : Nat) (submitted : Date) (priorApplications : Nat) : Bool :=
  match p162Deadline period with
  | some d => decide (submitted ≤ d) && priorApplications == 0
  | none => false

theorem p162_one_application (t : Date) :
    p162ApplicationAdmissible 2 t 1 = false := by
  unfold p162ApplicationAdmissible; simp [p162Deadline]

/-- Source: Portaria 162-B/2020 [anexo] art. 8 n.ºs 2 e 6 (vigor 1900-01-01). DRAP opinion within
20 business days and manager's decision within 30 business days, both counted from the closing
date for applications; communication on the day of issue (n.ºs 6–7). -/
def p162ProcedureOk (parecerDay decisionDay : Nat) : Bool := parecerDay ≤ 20 && decisionDay ≤ 30

/-- Source: Portaria 162-B/2020 [anexo] art. 9 n.º 2 (vigor 1900-01-01). Same acceptance rule as
Portaria 112/2016 art. 14: 30 business days, else caducidade, save accepted justified motive. -/
def p162ApprovalSurvives (submittedDay : Option Nat) (justifiedAccepted : Bool) : Bool :=
  acceptanceSurvives submittedDay justifiedAccepted

/-- Source: Portaria 162-B/2020 [anexo] art. 11 (vigor 1900-01-01). Keep the establishment active
5 years (3 for SMEs) from payment; breach if it stops earlier, save force majeure or causes not
attributable to the beneficiary; and report changes to the DRAP. -/
def p162KeepYears (sme : Bool) : Nat := if sme then 3 else 5

def p162ObligationBreached (sme : Bool) (yearsActiveAfterPayment : Nat)
    (forceMajeureOrNotImputable changeUnreported : Bool) : Bool :=
  (decide (yearsActiveAfterPayment < p162KeepYears sme) && !forceMajeureOrNotImputable)
    || changeUnreported

/-- Portaria 112/2016 finances FEAMP at 90 % (or 70 %), Portaria 162-B/2020 at 75 %. -/
theorem feamp_compare : p112FeampRate true < p162FeampRate ∧ p162FeampRate < p112FeampRate false := by
  decide

end Law.Acts.Varios.P2000
