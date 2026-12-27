import Law.Common
import Law.Profissoes.Ordens
import Law.Prazos.Counting

/-!
# Lei 140/2015 (Estatuto da Ordem dos Revisores Oficiais de Contas), batch 020

## Articles formalized
* 72: cooling-off before a former auditor joins the audited entity (1 year; 2 years for EIP; 1 year for staff).
* 75 n.ºs 3, 11: substitution of the sócio principal (voluntary audits only); 60-day closing of the audit file.
* 76: five-year retention from the end of the closing period, extended while proceedings are pending.
* 77 n.ºs 6, 7, 15: 15 % fee-dependence reporting duty (three consecutive years); CMVM waiver for ≤ 2 exercises.
* 86 n.º 2-3: sealing of documents and the 5 + 5 day deadlines of the reclamação.
* 87 n.ºs 5-9: insurance communication deadlines (15 / 30 days), coverage and eligibility for the list.
* 89: specific incompatibilities (kinship degrees, shareholdings, three-year look-back), scope for SROC partners,
  caducity.
* 91: exclusivity: impediments of non-exclusive ROCs (no EIP, > 10 entities, 5x two of the CSC 262 limits),
  2 / 4 / 3-year impediments, minimum sanction (not below multa) and nullity.
* 98, 102: disciplinary deadlines (15 / 20 / 20 days) and payment of fines (30 days).
* 118, 130: requirements of SROCs (majority of votes and of managers), 60-day regularization before
  compulsory cancellation; default membership of all partners in management; suspended partners excluded.
* 122, 124, 125, 126: approval in 30 days with suspension; inscription and deposit within 60 days of
  constitution (else dissolution); change of partners (60 + 30 days; death 30 + 60 days unless motivo atendível).
* 129: minimum capital (5 000 / 50 000 €), minimum and divisibility of parts, paying up (in kind fully; cash ≥ half,
  rest within one year after inscription), withdrawals from the blocked account.
* 131, 132: accounts approval 90 days + 60 days to the Ordem; amortization after 24 months of unjustified
  impossibility.
* 139: mandatory and optional exclusion of partners, 180-day suspension, three sanctions in five years, 180-day
  caducity, the n.º 4 bars, 8-day communication.
* 141, 142, 143, 144: registration of transformation (30 days), dissolution grounds and the sole-partner
  timeline (180 + 30 + 30 days), liquidation communications (30 days), appointment of liquidators.

## Modelling choices and readings
* Periods in years are kept in months (132 n.º 3 is below), periods in days in days (day numbers
  as `Nat`); calendar rules for counting are out of scope.
  Judgment facts ("motivo atendível", "ponham em causa a sua independência") are `Bool`.
* 132 n.º 3 "exceder 24 meses": the impediment is counted from the day it began to the day it ended,
  or to today if it goes on, from date to date (DL 47344/1966 [anexo] art. 279 c)): from the day
  after the one on which the 24 months end.
* 91 n.º 2 b): "i) Em mais de 10 ...; e ii) ..." is read as two separate prohibitions (reading `separate`) or as a
  single prohibition requiring both (reading `joint`); `art91_readings_differ` gives the exact cases.
  The limits of CSC art. 262 are parameters.
* 89 n.º 4 lists only n.ºs 1 and 3; whether a partner's n.º 2 situation taints the firm is a flag.
* 76: "cinco anos" is added to the calendar year of the closing deadline; a 29 February closing date would give
  an invalid date, which the statute does not resolve (left as is).
* 142 n.º 2 a) vs 118 n.ºs 3-4: modelled as two outcome functions (see Findings).

## Findings
* `art142_vs_art118`: depends on the reading. By art. 142 n.º 2 a) the dissolution «produz-se» «Se
  deixarem de estar cumpridos os requisitos previstos no artigo 118.º». By art. 118 n.ºs 3 and 4 the
  registration of that firm is suspended, and is cancelled only if the situation is not regularized
  «no prazo de 60 dias a contar da notificação da suspensão».
  - art. 142 n.º 2 a) takes effect as soon as a requirement fails: the firm is dissolved on a day on
    which art. 118 still lets it regularize;
  - art. 118 n.ºs 3 and 4 are the special rule that says when the failure becomes final: the firm is
    dissolved only after the 60 days. No defect.

## Notes (not findings)
* `art72_dominated_by_art91n4`, `months_barred_only_by_art91n4`: for audits of entities that are not
  EIP, art. 72 n.º 1 b) bars the ROC or the sócio principal from the administration of the audited
  entity for «um prazo mínimo de um ano», and art. 91 n.º 4 bars those «que nos últimos dois anos
  tenham exercido funções de revisão legal das contas». They are two compatible minimums: whoever
  waits two years meets both. The one year still counts in alíneas a) and c) of art. 72 n.º 1 and in
  its n.º 2.

## Left out
Record-keeping contents (75 n.ºs 1-2, 4-10, 12; 77 n.ºs 12-14), the CMVM's supervisory powers, the procedural
steps of 86 n.ºs 1, 4 and 98 n.ºs 1-2, 5, the statutes' optional clauses (118 n.º 5-6), 143 n.º 4 (truncated in the
DB), insurance minimum conditions (portaria).
-/

namespace Law.Acts.Lei_140_2015.P020

open Law
open Law.Profissoes.Ordens

/-! ## Article 72 -/

/-- Who is subject to the cooling-off: the ROC / sócio principal who signed (n.º 1) or other staff (n.º 2). -/
inductive Role72 | principal | staff
  deriving DecidableEq, Repr

/-- Source: Lei 140/2015 [anexo] art. 72 n.ºs 1 e 2 (vigor 1900-01-01). Cooling-off in months before taking a
management, administration or supervisory position in the audited entity: principal 12 (24 for EIP); staff 12, only
if registered as ROC (`none` = no bar). -/
def cooling72 (r : Role72) (eip registeredROC : Bool) : Option Nat :=
  match r with
  | .principal => some (if eip then 24 else 12)
  | .staff => if registeredROC then some 12 else none

/-- Source: Lei 140/2015 [anexo] art. 72 n.ºs 1 e 2 (vigor 1900-01-01). Barred `m` months after ceasing (n.º 1)
or after the last direct involvement (n.º 2). -/
def barred72 (r : Role72) (eip registeredROC : Bool) (m : Nat) : Bool :=
  match cooling72 r eip registeredROC with
  | some c => decide (m < c)
  | none => false

/-- Source: Lei 140/2015 [anexo] art. 91 n.º 4 (vigor 2022-01-30). A ROC (or the SROC partner representing it)
who performed the statutory audit of an entity in the last two years cannot sit on its administration or
management, nor on that of a company participating in it or in which it participates. -/
def barred91n4 (monthsSinceAudit : Nat) : Bool := decide (monthsSinceAudit < 24)

/-- Art. 91 n.º 4 covers every month in which art. 72 bars a principal from the administration. The
two minimums are compatible: the longer one meets both. -/
theorem art72_dominated_by_art91n4 (eip : Bool) (m : Nat) :
    barred72 .principal eip true m = true → barred91n4 m = true := by
  cases eip <;> simp [barred72, cooling72, barred91n4] <;> omega

/-- After a non-EIP audit, months 12 to 23 are barred by art. 91 n.º 4 only: the year of art. 72 is
over, and the two years are not. -/
theorem months_barred_only_by_art91n4 (m : Nat) :
    (barred72 .principal false true m = false ∧ barred91n4 m = true) ↔ (12 ≤ m ∧ m < 24) := by
  simp [barred72, cooling72, barred91n4]

/-! ## Articles 75 and 76 -/

/-- Source: Lei 140/2015 [anexo] art. 75 n.º 3 (vigor 2022-01-30). The sócio principal may be replaced by a ROC
working for the SROC under art. 49 n.º 1 c) only in voluntary audits. -/
def mayReplacePrincipal (voluntary worksUnder49c : Bool) : Bool := voluntary && worksUnder49c

/-- Source: Lei 140/2015 [anexo] art. 75 n.º 11 (vigor 2022-01-30). The audit file closes within 60 days of the
certification, audit report or other document. -/
def closingDeadline (issued : Date) : Date := issued.addDays 60

/-- Source: Lei 140/2015 [anexo] art. 76 n.ºs 1 e 2 (vigor 2022-01-30). Minimum retention: five years from the end of
the closing period of art. 75 n.º 11, extended to the end of any pending judicial, contraordenacional or supervisory
proceedings; cessation or replacement of the ROC does not shorten it (n.º 2 b)). Comparison by `Date.key`. -/
def retentionEnd (issued : Date) (procEnd : Option Date) : Date :=
  let c := closingDeadline issued
  let base : Date := ⟨c.y + 5, c.m, c.d⟩
  match procEnd with
  | some p => if base.key < p.key then p else base
  | none => base

theorem retention_extends (issued p : Date) :
    (retentionEnd issued none).key ≤ (retentionEnd issued (some p)).key := by
  simp only [retentionEnd]
  split <;> omega

/-! ## Article 77 -/

/-- Source: Lei 140/2015 [anexo] art. 77 n.ºs 6 e 7 (vigor 2022-01-30). Duty to inform the CMVM: in each of the last
three consecutive financial years, fees from the EIP exceed 15 % of total fees. `(fromEIP, total)` per year; the
network fees of n.º 7 are added by the caller when the CMVM requires it. -/
def mustReportDependence (y1 y2 y3 : Nat × Nat) : Bool :=
  let over (p : Nat × Nat) := decide (100 * p.1 > 15 * p.2)
  over y1 && over y2 && over y3

/-- One year at or below 15 % switches the duty off, however high the other two years. -/
theorem dependence_needs_all_three (y1 y2 : Nat × Nat) (f t : Nat) (h : 100 * f ≤ 15 * t) :
    mustReportDependence y1 y2 (f, t) = false := by
  simp [mustReportDependence]; intro _ _; omega

/-- Source: Lei 140/2015 [anexo] art. 77 n.º 15 (vigor 2022-01-30). The CMVM's exceptional authorization to exceed
the EU non-audit fee caps, on reasoned request, for a period not exceeding two exercises. -/
def waiverOk (reasonedRequest : Bool) (exercises : Nat) : Bool := reasonedRequest && decide (exercises ≤ 2)

/-! ## Article 86 -/

/-- Source: Lei 140/2015 [anexo] art. 86 n.º 2 (vigor 1900-01-01). If the reclamação is to protect professional
secrecy, the judge stops the diligence for the contested documents and seals them unread. -/
def mustSeal (reclamationFiled forSecrecy : Bool) : Bool := reclamationFiled && forSecrecy

/-- Source: Lei 140/2015 [anexo] art. 86 n.º 3 (vigor 1900-01-01). Grounds within 5 days of the reclamação; the
judge forwards them to the president of the Relação "em igual prazo" (5 days from delivery). -/
def reclamationDeadlines (filed delivered : Nat) : Nat × Nat := (filed + 5, delivered + 5)

theorem reclamation_max_span (filed delivered : Nat) (h : delivered ≤ (reclamationDeadlines filed delivered).1) :
    (reclamationDeadlines filed delivered).2 ≤ filed + 10 := by
  simp [reclamationDeadlines] at *; omega

/-! ## Article 87 -/

/-- Source: Lei 140/2015 [anexo] art. 87 n.ºs 5 e 6 (vigor 2024-03-01). Deadlines (days) to tell the Ordem: 15 days
from the contract if insured without the Ordem's intervention; 30 days from the effective date of any change. -/
def insuranceCommDeadline (contract : Nat) : Nat := contract + 15
def insuranceChangeDeadline (effect : Nat) : Nat := effect + 30

/-- Source: Lei 140/2015 [anexo] art. 87 n.ºs 8 e 9 (vigor 2024-03-01). Coverage counts if the contract was made via
the Ordem or communicated under n.º 5; uncovered ROCs cannot be or remain on the list unless suspended. -/
def covered87 (viaOrdem communicated : Bool) : Bool := viaOrdem || communicated
def mayBeListed87 (insured viaOrdem communicated suspended : Bool) : Bool :=
  suspended || (insured && covered87 viaOrdem communicated)

/-- Source: Lei 140/2015 [anexo] art. 87 n.º 7 (vigor 2024-03-01). Late or missing communication under n.ºs 5-6 is a
ground for disciplinary proceedings. -/
def disciplinaryGround87 (viaOrdem : Bool) (contract : Nat) (commDay : Option Nat) : Bool :=
  !viaOrdem && match commDay with
    | some d => decide (d > insuranceCommDeadline contract)
    | none => true

/-- A late communication keeps the ROC on the list (n.º 9 asks only that it was made) but is a disciplinary
ground (n.º 7). -/
theorem late_comm_listed_but_disciplinary (c d : Nat) (h : d > c + 15) :
    mayBeListed87 true false true false = true ∧ disciplinaryGround87 false c (some d) = true := by
  simp [mayBeListed87, covered87, disciplinaryGround87, insuranceCommDeadline]; omega

/-! ## Article 89 -/

/-- Family relation of the ROC to a person. -/
inductive Kin
  | spouse | unionFacto
  | blood (lineal : Bool) (degree : Nat)
  | affine (lineal : Bool) (degree : Nat)
  deriving DecidableEq, Repr

/-- Source: Lei 140/2015 [anexo] art. 89 n.º 3 a) (vigor 1900-01-01). Relatives whose shareholding disqualifies:
spouse, unmarried partner, blood relatives in the direct line. -/
def kinShares (k : Kin) : Bool :=
  match k with
  | .spouse | .unionFacto => true
  | .blood l _ => l
  | .affine _ _ => false

/-- Source: Lei 140/2015 [anexo] art. 89 n.º 3 b) (vigor 1900-01-01). Relatives whose management office
disqualifies: spouse, unmarried partner, any blood or affine relative in the direct line or up to the 3rd degree in
the collateral line. -/
def kinOffice (k : Kin) : Bool :=
  match k with
  | .spouse | .unionFacto => true
  | .blood l d | .affine l d => l || decide (d ≤ 3)

/-- A sibling's shareholding does not disqualify; a sibling as director does. -/
theorem sibling_asymmetry : kinShares (.blood false 2) = false ∧ kinOffice (.blood false 2) = true := by decide

/-- Facts relevant to art. 89. -/
structure Facts89 where
  publicSupervisor : Bool          -- n.º 1: public employee supervising the entity
  managesEntityOrGroup : Bool      -- n.º 2
  ownShares : Bool                 -- n.º 3 a)
  relativesWithShares : List Kin   -- n.º 3 a)
  relativesInOffice : List Kin     -- n.º 3 b)
  paidServicesThreatIndep : Bool   -- n.º 3 c), judgment
  worksForCompetitor : Bool        -- n.º 3 d) other than chapter III functions
  competitorsConsent : Bool        -- n.º 3 d)
  monthsSinceBoard : Option Nat    -- n.º 3 e): admin (or fiscal body for EIP) of it or group, if ever
  deriving Repr

/-- Source: Lei 140/2015 [anexo] art. 89 n.ºs 1 a 3 (vigor 1900-01-01). The ROC cannot audit the entity. In n.º 3 e)
the fiscal-body office counts only for EIP; the caller passes that office in `monthsSinceBoard` only then. -/
def incompatible89 (f : Facts89) : Bool :=
  f.publicSupervisor || f.managesEntityOrGroup ||
  f.ownShares || f.relativesWithShares.any kinShares ||
  f.relativesInOffice.any kinOffice ||
  f.paidServicesThreatIndep ||
  (f.worksForCompetitor && !f.competitorsConsent) ||
  (match f.monthsSinceBoard with | some m => decide (m < 36) | none => false)

/-- Which number of art. 89 the circumstance comes from. -/
inductive Src89 | n1 | n2 | n3
  deriving DecidableEq, Repr

/-- Source: Lei 140/2015 [anexo] art. 89 n.ºs 4 e 6 (vigor 1900-01-01). A partner's n.º 1 or n.º 3 situation is an
incompatibility of that partner only; n.º 4 is silent on n.º 2 (`n2TaintsFirm` reading flag); designation as
suplente never taints the firm. -/
def taintsFirm (s : Src89) (asSuplente n2TaintsFirm : Bool) : Bool :=
  !asSuplente && match s with
    | .n2 => n2TaintsFirm
    | _ => false

/-- Source: Lei 140/2015 [anexo] art. 89 n.º 5 (vigor 1900-01-01). A supervening ground of n.ºs 1-3 ends the
designation (caducidade). -/
def designationLapses (f : Facts89) : Bool := incompatible89 f

/-! ## Article 91 -/

/-- Aggregate indicators of the entities audited (balance-sheet total, net turnover, average employees). -/
structure Ind where
  balance : Nat
  turnover : Nat
  employees : Nat
  deriving Repr

/-- Source: Lei 140/2015 [anexo] art. 91 n.º 2 b) ii) (vigor 2022-01-30). Aggregate exceeds five times two of the
three limits of CSC art. 262 (`lim`, a parameter). -/
def exceeds5x (lim agg : Ind) : Bool :=
  let a := decide (agg.balance > 5 * lim.balance)
  let b := decide (agg.turnover > 5 * lim.turnover)
  let c := decide (agg.employees > 5 * lim.employees)
  (a && b) || (a && c) || (b && c)

/-- Reading of the "e" between i) and ii). -/
inductive Reading91 | separate | joint
  deriving DecidableEq, Repr

/-- Source: Lei 140/2015 [anexo] art. 91 n.ºs 1 e 2 (vigor 2022-01-30). A non-exclusive ROC may not audit EIP (a)
nor hold continuing audit mandates in more than 10 entities or in entities whose aggregate exceeds 5x two of the CSC
262 limits (b). Returns `true` if the portfolio is forbidden. -/
def forbidden91 (r : Reading91) (lim : Ind) (exclusive anyEIP : Bool) (count : Nat) (agg : Ind) : Bool :=
  !exclusive && (anyEIP ||
    match r with
    | .separate => decide (count > 10) || exceeds5x lim agg
    | .joint => decide (count > 10) && exceeds5x lim agg)

/-- The readings differ exactly when one of i) and ii) holds without the other. -/
theorem art91_readings_differ (lim agg : Ind) (count : Nat) :
    forbidden91 .separate lim false false count agg ≠ forbidden91 .joint lim false false count agg ↔
      (decide (count > 10) != exceeds5x lim agg) = true := by
  cases h : exceeds5x lim agg <;> by_cases hc : count > 10 <;> simp [forbidden91, h, hc]

/-- An exclusive ROC is never caught by n.º 2. -/
theorem exclusive_free (r : Reading91) (lim agg : Ind) (e : Bool) (n : Nat) :
    forbidden91 r lim true e n agg = false := by simp [forbidden91]

/-- Source: Lei 140/2015 [anexo] art. 91 n.ºs 5 e 6 (vigor 2022-01-30). EIP: no ROC who was an administrator or
senior officer influencing the accounts in the last four years (48 months) may be assigned; no employment contract
with the EIP during the mandate and three years (36 months) after. -/
def assignmentBarred91n5 (influentialOfficer : Bool) (monthsSince : Nat) : Bool :=
  influentialOfficer && decide (monthsSince < 48)
def employmentBarred91n6 (duringMandate : Bool) (monthsAfter : Nat) : Bool :=
  duringMandate || decide (monthsAfter < 36)

/-- Source: Lei 140/2015 [anexo] art. 91 n.ºs 7 e 8 (vigor 2022-01-30). Breach of n.º 4 voids the election or
designation (saving third parties in good faith) and, like breaches of n.ºs 2, 5, 6, carries a sanction not lower
than multa (rank on the art. 93 ladder of `Ordens`). -/
def sanctionOk91 (s : OrocSanction) : Prop := 2 ≤ s.rank
def voidElection91 (breachN4 : Bool) : Bool := breachN4

theorem sanction91_excludes_warnings : ¬ sanctionOk91 .adv ∧ ¬ sanctionOk91 .advReg := by
  simp [sanctionOk91, OrocSanction.rank]

/-! ## Articles 98 and 102 -/

/-- Source: Lei 140/2015 [anexo] art. 98 n.ºs 3, 4 e 6 (vigor 1900-01-01). Accusation within 15 days of the end of
instruction (if sufficient evidence); defence within 20 days of notification; deliberation within 20 days
(read as from the report). Day numbers. -/
def accusationDeadline (instructionEnd : Nat) : Nat := instructionEnd + 15
def defenceDeadline (notified : Nat) : Nat := notified + 20
def deliberationDeadline (report : Nat) : Nat := report + 20

/-- Source: Lei 140/2015 [anexo] art. 102 n.ºs 1 e 2 (vigor 2024-03-01). Fines go to the Ordem and are paid within 30
days of notification of the final (transitada em julgado) decision. -/
def finePaymentDeadline (notifiedFinal : Nat) : Nat := notifiedFinal + 30

/-! ## Articles 118 and 130 -/

/-- Shape of an SROC. -/
structure Firm where
  votesQualified : Nat   -- votes of ROCs, SROCs, EU auditors with active inscription
  votesTotal : Nat
  mgrsQualified : Nat
  mgrsTotal : Nat
  idoneo : Bool
  deriving Repr

/-- Source: Lei 140/2015 [anexo] art. 118 n.º 1 (vigor 2024-03-01); art. 130 n.º 1 (vigor 2022-01-30). Majority of
votes and majority of managers qualified, and idoneidade. -/
def meets118 (f : Firm) : Bool :=
  decide (2 * f.votesQualified > f.votesTotal) && decide (2 * f.mgrsQualified > f.mgrsTotal) && f.idoneo

/-- Outcome for a registered firm not meeting art. 118. -/
inductive Status | ok | suspended | cancelled | dissolved
  deriving DecidableEq, Repr

/-- Source: Lei 140/2015 [anexo] art. 118 n.ºs 3 e 4 (vigor 2024-03-01). From the notification of the preventive
suspension (day `notified`), the inscription is compulsorily cancelled if not regularized within 60 days. -/
def status118 (meets : Bool) (notified today : Nat) (regularizedBy : Option Nat) : Status :=
  if meets then .ok
  else match regularizedBy with
    | some r => if r ≤ notified + 60 ∧ r ≤ today then .ok
                else if today ≤ notified + 60 then .suspended else .cancelled
    | none => if today ≤ notified + 60 then .suspended else .cancelled

/-- Source: Lei 140/2015 [anexo] art. 130 n.ºs 2 e 3 (vigor 2022-01-30). Unless the statutes say otherwise, every
partner is a manager; a ROC partner compulsorily suspended or cancelled is excluded for the suspension period or while
he cannot request reinscription. -/
def isManager130 (statutesOtherwise designated barredBySanction : Bool) : Bool :=
  !barredBySanction && (if statutesOtherwise then designated else true)

/-- With the default rule (all partners manage, one vote per partner not assumed), a firm whose ROC partners hold 90 %
of the votes but are one of three partners fails art. 118 n.º 1 b). -/
theorem default_management_bites :
    meets118 ⟨90, 100, 1, 3, true⟩ = false := by decide

/-! ## Articles 122 to 126 -/

/-- Source: Lei 140/2015 [anexo] art. 122 n.ºs 2 e 3 (vigor 2022-01-30). The comissão de inscrição decides within 30
days of the complete request; the period is suspended for `incompleteDays` while elements are missing. -/
def approvalDeadline (received incompleteDays : Nat) : Nat := received + 30 + incompleteDays

/-- Source: Lei 140/2015 [anexo] art. 124 n.ºs 1 e 4 (vigor 1900-01-01). Inscription must be requested within 60 days
of constitution; otherwise the firm is deemed in dissolution. -/
def inDissolution124 (constituted : Nat) (requested : Option Nat) : Bool :=
  match requested with
  | some r => decide (r > constituted + 60)
  | none => true

/-- Source: Lei 140/2015 [anexo] art. 125 n.ºs 1 e 3 (vigor 1900-01-01). Deposit of the commercial-registry
certificate and statutes within 60 days of constitution (or of the amendment). -/
def depositDeadline125 (constituted : Nat) : Nat := constituted + 60

/-- Source: Lei 140/2015 [anexo] art. 126 n.ºs 2 e 3 (vigor 1900-01-01). Change of partners: amendment within 60 days,
confirmation requested within 30 days of the amendment. Death: tell the comissão within 30 days of knowledge and start
the amendment within the next 60 days, unless delay results from a motivo atendível. -/
def partnerChangeDeadlines (change amendment : Nat) : Nat × Nat := (change + 60, amendment + 30)
def deathDeadlines (known : Nat) : Nat × Nat := (known + 30, known + 30 + 60)
def deathAmendmentLate (known started : Nat) (motivoAtendivel : Bool) : Bool :=
  !motivoAtendivel && decide (started > (deathDeadlines known).2)

/-! ## Article 129 -/

/-- Source: Lei 140/2015 [anexo] art. 129 n.ºs 1 e 2 (vigor 1900-01-01). Capital (cents) at least 5 000 €, or 50 000 €
if represented by shares; each quota ≥ 100 € and each share ≥ 1 €, divisible by those amounts. -/
def capitalOk129 (byShares : Bool) (parts : List Cents) : Bool :=
  let unit : Cents := if byShares then 100 else 10000
  let minCap : Cents := if byShares then 5000000 else 500000
  decide (parts.foldl (· + ·) 0 ≥ minCap) && parts.all (fun p => decide (p ≥ unit) && decide (p % unit = 0))

/-- Source: Lei 140/2015 [anexo] art. 129 n.º 3 (vigor 1900-01-01). Paying up: contributions in kind fully at
constitution; cash at least half at subscription, the rest by the statutory / management date and never later than one
year (`yearDays`) after inscription in the list. -/
def payingUpOk (inKind : Bool) (amount paidAtStart : Cents) (fullyPaidDay inscription yearDays : Nat) : Bool :=
  if inKind then decide (paidAtStart = amount)
  else decide (2 * paidAtStart ≥ amount) && decide (fullyPaidDay ≤ inscription + yearDays)

/-- Source: Lei 140/2015 [anexo] art. 129 n.º 5 (vigor 1900-01-01). Withdrawals from the blocked account only after
registration with the Ordem, after the contract if the partners authorize managers for set purposes, or to liquidate a
firm that failed to register. -/
def withdrawalOk (registeredOrdem contractSigned authorizedPurpose liquidationNoInscription : Bool) : Bool :=
  registeredOrdem || (contractSigned && authorizedPurpose) || liquidationNoInscription

/-- With shares, the 50 000 € minimum binds before any part rule: three blocks of shares totalling 49 998 € fail. -/
theorem share_capital_floor : capitalOk129 true (List.replicate 3 1666600) = false := by decide

/-! ## Articles 131 and 132 -/

/-- Source: Lei 140/2015 [anexo] art. 131 n.º 1 (vigor 1900-01-01). Accounts approved within 90 days of the year-end;
copy to the Ordem within 60 days of approval. -/
def accountsDeadlines (yearEnd approval : Nat) : Nat × Nat := (yearEnd + 90, approval + 60)

/-- Source: Lei 140/2015 [anexo] art. 132 n.ºs 1 a 3 (vigor 1900-01-01). The temporarily impeded partner keeps
profits and losses; if the impossibility is unjustified and exceeds 24 months the firm may amortize
his part. `today` is the day the impediment ended, if it has. -/
def mayAmortize (justified : Bool) (impededSince today : Date) : Bool :=
  !justified && decide (Law.Prazos.addMonths impededSince 24 < today)

/-- Impeded since 10 January 2024: amortization from 11 January 2026 on. -/
example : [10, 11].map (fun d => mayAmortize false ⟨2024, 1, 10⟩ ⟨2026, 1, d⟩) =
    [false, true] := by decide

/-! ## Article 139 -/

/-- Source: Lei 140/2015 [anexo] art. 139 n.º 1 (vigor 1900-01-01). Mandatory exclusion. -/
def mustExclude (rocLostHabilitationDefinitively incompatCancelling breach119n1or133or134 : Bool) : Bool :=
  rocLostHabilitationDefinitively || incompatCancelling || breach119n1or133or134

/-- Optional grounds of n.º 2. -/
inductive Ground139
  | suspension (days : Nat)
  | criminalInhibition
  | sanctions (decisionDays : List Nat) -- day numbers of definitive disciplinary sanctions, most recent last
  deriving Repr

/-- Source: Lei 140/2015 [anexo] art. 139 n.º 2 (vigor 1900-01-01). Suspension over 180 days, temporary criminal
inhibition, or three sanctions within five years (`fiveYears` in days, counted back from the last). -/
def groundHolds (fiveYears : Nat) : Ground139 → Bool
  | .suspension d => decide (d > 180)
  | .criminalInhibition => true
  | .sanctions ds =>
    match ds.reverse with
    | last :: _ => decide ((ds.filter (fun d => d + fiveYears ≥ last)).length ≥ 3)
    | [] => false

/-- Source: Lei 140/2015 [anexo] art. 139 n.ºs 2 a 4 (vigor 1900-01-01). The firm's right to exclude lapses 180 days
after it learns of the start of suspension / the definitive decision / the last sanction; on the suspension ground it
is barred if the partner was reinscribed or had the firm's minuted consent to a voluntary suspension. -/
def mayExcludeOptional (fiveYears : Nat) (g : Ground139) (knownDay today : Nat)
    (reinscribed consentMinuted : Bool) : Bool :=
  groundHolds fiveYears g && decide (today ≤ knownDay + 180) &&
    match g with
    | .suspension _ => !(reinscribed || consentMinuted)
    | _ => true

/-- Source: Lei 140/2015 [anexo] art. 139 n.º 5 (vigor 1900-01-01). Communication within 8 days of dispatch of the
registered letter. -/
def exclusionCommDeadline (dispatch : Nat) : Nat := dispatch + 8

/-- Exactly 180 days of suspension is not enough; 181 is. -/
theorem suspension_cliff (fy : Nat) :
    groundHolds fy (.suspension 180) = false ∧ groundHolds fy (.suspension 181) = true := by
  simp [groundHolds]

/-! ## Articles 141 to 144 -/

/-- Source: Lei 140/2015 [anexo] art. 141 n.º 1 (vigor 1900-01-01). Transformation, merger or demerger contract
filed with the conselho diretivo within 30 days. -/
def restructuringFilingDeadline (contract : Nat) : Nat := contract + 30

/-- Source: Lei 140/2015 [anexo] art. 142 n.º 2 (vigor 1900-01-01). Dissolution occurs if the art. 118 requirements
cease, the inscription is cancelled, or all partners die (literal reading: immediately). -/
def dissolved142 (meets118 cancelled allDead : Bool) : Bool := !meets118 || cancelled || allDead

/-- Source: Lei 140/2015 [anexo] art. 142 n.ºs 3 a 5 (vigor 1900-01-01). Sole remaining ROC partner reduced on day
`d`: admit partners within 180 days; else he requests dissolution within 30 days after, notifying the Ordem;
failing notification the Ordem requests it in the next 30 days. -/
def soleROCDeadlines (d : Nat) : Nat × Nat × Nat := (d + 180, d + 210, d + 240)

/-- Finding that depends on the reading: if art. 142 n.º 2 a) takes effect at once, a firm that
stops meeting art. 118 is dissolved, while art. 118 n.ºs 3-4 keep it merely suspended up to 60 days
after notification. No defect if the dissolution waits for the end of those 60 days. -/
theorem art142_vs_art118 (notified t : Nat) (h : t ≤ notified + 60) :
    dissolved142 false false false = true ∧ status118 false notified t none = .suspended := by
  simp [dissolved142, status118, h]

/-- Source: Lei 140/2015 [anexo] art. 143 n.ºs 1 a 3 (vigor 1900-01-01). Liquidation from dissolution or final
nullity judgment; communication within 30 days; partners continuing as ROC perform the contracts unless released by
the client within 30 days of receiving it. -/
def liquidationDeadlines (start received : Nat) : Nat × Nat := (start + 30, received + 30)

/-- Who appoints the liquidator. -/
inductive Appointer | statutes | partners | court | conselhoDiretivo | solePartner
  deriving DecidableEq, Repr

/-- Cause of dissolution for art. 144. -/
inductive Cause144 | termOrResolution | judicial | art142n2 | soleROCLapse
  deriving DecidableEq, Repr

/-- Source: Lei 140/2015 [anexo] art. 144 n.ºs 1 a 4 (vigor 1900-01-01). Liquidator: by statutes, else by partners
(name to the Ordem within 30 days), else by the court; in the judicial decision; by the conselho diretivo for the
cases of 142 n.º 2; the sole partner in the second part of 142 n.º 3. -/
def appointer144 (c : Cause144) (inStatutes partnersResolved : Bool) : Appointer :=
  match c with
  | .termOrResolution => if inStatutes then .statutes else if partnersResolved then .partners else .court
  | .judicial => .court
  | .art142n2 => .conselhoDiretivo
  | .soleROCLapse => .solePartner

/-- Source: Lei 140/2015 [anexo] art. 144 n.ºs 1 a) e 5 (vigor 1900-01-01). Partners' choice reported within 30 days
of dissolution; excluded partners cannot be liquidators. -/
def liquidatorNameDeadline (dissolution : Nat) : Nat := dissolution + 30
def eligibleLiquidator (excludedPartner : Bool) : Bool := !excludedPartner

end Law.Acts.Lei_140_2015.P020
