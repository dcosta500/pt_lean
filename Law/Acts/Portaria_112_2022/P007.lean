import Law.Common
import Law.Prazos.Counting

/-!
# Portaria 112/2022 (Estatuto do Cliente Eletrointensivo): eligibility, contract, obligations, support measures

## Articles formalized
2 (eligibility: 1 GWh, 40 % off-peak share, electro-intensity ≥ 1 kWh/€ of VAB, two of the last three years; the GE
formula with its SNC accounts; apportionment without history; conditional adhesion), 3 (routing of requests to the GGS
or the ORD, 5-day return of the minuta, 10-day communication, 60-day approval of the minuta), 4 (four-year / three-year
terms, conversion, renewal window and rejection, consequences of non-compliance, 30 April proofs, prior compliance with
arts. 8 and 8-A), 5 (one-month duty to report changes; new contract or cessation), 6 (causes of cessation; repayment of
CIEG and its 1 July deadline), 7 (metering equipment: GGS terms, 90 % availability), 8 (energy-management system within
three years), 8-A (audit duty, deadlines, the three alternative actions, final report), 9 (CIEG reduction per DL 15/2022
art. 195 n.º 2 a); 15 September list), 11 (bilateral contracts: five years, 10 %), 12 (guarantee ≤ 80 %), 13 (payout
limited to the actual loss, counter-guarantee ≤ 80 %, 10 M€ cap), 18 (annual report by 31 March, after consulting ERSE).

## Modelling choices and readings
* Energy in kWh (`Nat`); money in cents (`Law.Cents`); shares in milli-percent (`Law.Rate`). 1 GWh = 1 000 000 kWh.
* Art. 2 n.º 1 b) / n.º 2: GE ≥ 1 kWh/€ is `VAB · 1 ≤ 100 · Ec` (VAB in cents), and only when `VAB = VBP − CI > 0`: for a
  VAB ≤ 0 the quotient is undefined or negative, so the requirement is not met (modelling choice).
* Art. 2 n.º 1 a): the 40 % base is `Ec − (autoconsumo + serviços de sistema)`; the 1 GWh test uses the gross `Ec`.
* "em, pelo menos, dois dos últimos três anos": reading R1 (used) requires a) and b) in the same year; R2 lets each
  requirement be met in its own two years. They differ (`sameYear_vs_separate`).
* Day periods (art. 3 n.os 2–4) are counted by a parameter `End : Nat → Nat → Nat` (start day, n ↦ last day, in
  `Date.toDays` numbers); the natural instance is `Law.Prazos.cpaEnd C false` (CPA art. 87), but the portaria does not
  say. Month periods (art. 5, art. 8) use `Law.Prazos.addMonths` (CC art. 279 c)).
* Art. 4 n.º 1: "a contar do início do ano civil subsequente" is read as subsequent to the year the contract is signed.
  The renewal / conversion request is read as due in the DL 15/2022 art. 193 n.º 1 window (15 June) of the last contract
  year.
* DL 15/2022 art. 195 n.º 4 ("pode ser aumentada até 85 %") is an upper bound: `maxIntensity`; the floor of
  0,5 EUR/MWh can never raise the charge above the unreduced one (`paidCIEG` uses `min cieg floor`).
* Facts left to judgment or to other acts (GGS technical terms, recognised technicians, "reduções substanciais", SGCIE
  coverage, falsity of declarations) are `Bool` inputs.

## Notes (not findings)
* DL 15/2022 art. 194 n.º 1 a) speaks of thresholds on the "consumo médio anual"; art. 2 n.º 1 a) tests the annual
  consumption in two of three years. The two tests differ both ways (`twoOfThree_vs_average`); the DL says
  "designadamente", so the portaria's choice is within its mandate.
* Art. 2 n.º 3: when GE is computed by apportionment, the installation's GE equals the operator's GE, whatever the
  installation's own consumption (`rateio_ge_is_operator_ge`).
* Art. 2 n.º 1 b): GE is antitone in VAB; a lower value added makes it easier to qualify (`reqB_antitone_vab`).
* Art. 9 n.º 3 sends the list of beneficiaries "da isenção prevista no número anterior", but n.º 2 is revoked in the DB
  text; the evident referent is the reduction in n.º 1. Drafting slip after the amendment.
* Art. 6 n.º 3 orders repayment only for causes a) and d)–h): cessation of activity (b) and supervening ineligibility (c)
  end the contract without repayment (`no_repayment_ineligibility`). The routes of art. 4 n.º 4 b) and art. 5 n.º 2 b)
  are cause c). A policy choice.
* Art. 4 n.º 7 / art. 8: for a contract signed after 15 June, the conversion window of the conditional contract closes
  before the three-year deadline for the energy-management system (`conversion_window_before_sge`): "prévio
  cumprimento" of art. 8 then either means "not in breach" or shortens the three years. The SGE deadline always falls
  inside the contract term and before the final report of art. 8-A n.º 6 (`sge_within_term`).
* Art. 8-A n.º 7: "até ao final do segundo ano civil a partir do ano civil onde se verificou a sua entrada em
  exploração" reads as entry year + 1 or + 2 (`auditN7A`, `auditN7B`).
* Art. 12 + art. 13 n.º 2: the public counter-guarantee covers at most 64 % of the guaranteed exposure
  (`fcgm_share_le_64`).
* Art. 3 n.º 5 (minuta within 60 days of 2022-03-15, art. 19 n.º 1) is spent but encoded.

## Findings
* Art. 6 n.º 3 (`repayment_deadline_precedes_cause`; depends on the reading): repayment is due «até
  1 de julho do ano da verificação das causas de incumprimento», «nos termos a regulamentar pela
  ERSE». If the «verificação» is the moment when the cause occurs, for any cause after 1 July the
  deadline precedes the cause itself. If it is the moment when the DGEG establishes the cause, and
  the calendar that the ERSE sets always puts that moment before 1 July, the deadline never precedes
  it and the defect disappears. No definition encodes that second reading, and the regulation of the
  ERSE is not in the DB.

## Left out
Art. 3 n.º 1 and art. 4 n.º 3 (contents of the annex), art. 6 n.º 2 (criminal referral), art. 9 n.º 1 operationalisation
by ERSE, art. 11 n.º 3 and art. 13 n.º 3 b) (State-aid rules, remuneration of the BPF), art. 8-A n.º 4 (means of proof)
beyond the share test.
-/

namespace Law.Acts.Portaria_112_2022.P007

open Law Law.Prazos

/-! ## Art. 2 — eligibility -/

/-- SNC accounts of the installation in year n.
Source: Portaria 112/2022 [decreto] art. 2 n.º 2 (vigor 2025-04-25). VBP = SNC 71+72+781+74+75(−A130/A5002)+73; CI = 61+62+688. -/
structure Accounts where
  vendas : Cents          -- SNC 71
  servicos : Cents        -- SNC 72
  rendSupl : Cents        -- SNC 781
  trabPropria : Cents     -- SNC 74
  subsidios : Cents       -- SNC 75 − A130/A5002 IES
  varInventarios : Cents  -- SNC 73
  cmvmc : Cents           -- SNC 61
  fse : Cents             -- SNC 62
  outrosGastos : Cents    -- SNC 688
  deriving Repr

def Accounts.vbp (a : Accounts) : Cents :=
  a.vendas + a.servicos + a.rendSupl + a.trabPropria + a.subsidios + a.varInventarios
def Accounts.ci (a : Accounts) : Cents := a.cmvmc + a.fse + a.outrosGastos
def Accounts.vab (a : Accounts) : Cents := a.vbp - a.ci

/-- One civil year of an installation (single CPE). -/
structure YearData where
  ec : Nat         -- kWh, including autoconsumo and serviços de sistema
  selfServ : Nat   -- kWh from autoconsumo and serviços de sistema (part of `ec`)
  offpeak : Nat    -- kWh in vazio normal and supervazio
  acc : Accounts

def minConsumoKWh : Nat := 1000000
def minOffpeakShare : Rate := 40000
def minGE : Int := 1   -- kWh per euro

/-- Source: Portaria 112/2022 [decreto] art. 2 n.º 1 a) (vigor 2025-04-25). Annual consumption ≥ 1 GWh (gross) and off-peak ≥ 40 % of consumption net of autoconsumo and serviços de sistema. -/
def reqA (d : YearData) : Bool :=
  decide (minConsumoKWh ≤ d.ec) &&
  decide (minOffpeakShare * ((d.ec - d.selfServ : Nat) : Int) ≤ (d.offpeak : Int) * 100000)

/-- GE = Ec / VAB ≥ 1 kWh/€, with VAB in cents; requires VAB > 0.
Source: Portaria 112/2022 [decreto] art. 2 n.º 1 b) (vigor 2025-04-25). GE_n = Ec_n / (VBP_n − CI_n) ≥ 1 kWh/€. -/
def geMet (ec : Nat) (vab : Cents) : Bool := decide (0 < vab) && decide (vab * minGE ≤ 100 * (ec : Int))

def reqB (d : YearData) : Bool := geMet d.ec d.acc.vab

def meets (d : YearData) : Bool := reqA d && reqB d

def twoOfThree (a b c : Bool) : Bool := (a && b) || (a && c) || (b && c)

/-- Reading R1: a) and b) in the same year, in at least two of the last three years.
Source: Portaria 112/2022 [decreto] art. 2 n.º 1 (vigor 2025-04-25). Two of the last three years. -/
def eligibleN1 (y1 y2 y3 : YearData) : Bool := twoOfThree (meets y1) (meets y2) (meets y3)

/-- Reading R2: each requirement in its own two years. -/
def eligibleN1Sep (y1 y2 y3 : YearData) : Bool :=
  twoOfThree (reqA y1) (reqA y2) (reqA y3) && twoOfThree (reqB y1) (reqB y2) (reqB y3)

theorem R1_implies_R2 (y1 y2 y3 : YearData) : eligibleN1 y1 y2 y3 = true → eligibleN1Sep y1 y2 y3 = true := by
  unfold eligibleN1 eligibleN1Sep twoOfThree meets
  cases reqA y1 <;> cases reqA y2 <;> cases reqA y3 <;> cases reqB y1 <;> cases reqB y2 <;> cases reqB y3 <;> simp

/-- The two readings differ: a) met in years 1–2 and b) in years 2–3 qualifies only under R2. -/
theorem sameYear_vs_separate :
    ∃ y1 y2 y3 : YearData, eligibleN1Sep y1 y2 y3 = true ∧ eligibleN1 y1 y2 y3 = false := by
  let good : Accounts := ⟨100000, 0, 0, 0, 0, 0, 0, 0, 0⟩      -- VAB 1000 €
  let bad : Accounts := ⟨1000000000, 0, 0, 0, 0, 0, 0, 0, 0⟩   -- VAB 10 M€
  exact ⟨⟨2000000, 0, 1000000, bad⟩, ⟨2000000, 0, 1000000, good⟩, ⟨2000000, 0, 0, good⟩, by decide, by decide⟩

/-- GE is antitone in VAB: lowering the value added never loses b). -/
theorem reqB_antitone_vab (ec : Nat) (v w : Int) (hw : 0 < w) (hwv : w ≤ v) :
    geMet ec v = true → geMet ec w = true := by
  simp only [geMet, minGE, Int.mul_one, Bool.and_eq_true, decide_eq_true_eq]
  intro ⟨_, h2⟩; exact ⟨hw, Int.le_trans hwv h2⟩

/-- A VAB ≤ 0 never meets b) (modelling choice for an undefined or negative GE). -/
theorem vab_nonpos_fails (ec : Nat) (v : Int) (h : v ≤ 0) : geMet ec v = false := by
  have : ¬ (0 < v) := by omega
  simp [geMet, this]

/-- DL 15/2022 art. 194 n.º 1 a) refers to the average annual consumption.
Source: DL 15/2022 [decreto] art. 194 n.º 1 a) (vigor 2024-12-18). Threshold on the "consumo médio anual". -/
def averageTest (e1 e2 e3 : Nat) : Bool := decide (3 * minConsumoKWh ≤ e1 + e2 + e3)

def twoOfThreeConsumo (e1 e2 e3 : Nat) : Bool :=
  twoOfThree (decide (minConsumoKWh ≤ e1)) (decide (minConsumoKWh ≤ e2)) (decide (minConsumoKWh ≤ e3))

theorem twoOfThree_vs_average :
    (twoOfThreeConsumo 1000000 1000000 0 = true ∧ averageTest 1000000 1000000 0 = false) ∧
    (twoOfThreeConsumo 5000000 0 0 = false ∧ averageTest 5000000 0 0 = true) := by decide

/-- Without history, the installation's VBP and CI are the operator's apportioned by consumption: VAB_i = VAB_op·Ec_i/Ec_op.
GE ≥ 1 kWh/€ is then `VAB_op·Ec_i ≤ 100·Ec_i·Ec_op` (both sides multiplied by Ec_op > 0).
Source: Portaria 112/2022 [decreto] art. 2 n.º 3 (vigor 2025-04-25). Rateio proporcional ao consumo anual. -/
def geMetRateio (ecI ecOp : Nat) (vabOp : Int) : Bool :=
  decide (0 < vabOp * (ecI : Int)) && decide (vabOp * minGE * (ecI : Int) ≤ (100 * (ecOp : Int)) * (ecI : Int))

theorem rateio_ge_is_operator_ge (ecI ecOp : Nat) (vabOp : Int) (h : 0 < ecI) :
    geMetRateio ecI ecOp vabOp = geMet ecOp vabOp := by
  have hc : (0 : Int) < (ecI : Int) := by omega
  have h1 : (0 < vabOp * (ecI : Int)) ↔ 0 < vabOp := by
    have := (Int.mul_le_mul_right hc : vabOp * (ecI : Int) ≤ 0 * (ecI : Int) ↔ vabOp ≤ 0)
    rw [Int.zero_mul] at this
    omega
  have h2 : (vabOp * minGE * (ecI : Int) ≤ (100 * (ecOp : Int)) * (ecI : Int)) ↔ vabOp * minGE ≤ 100 * (ecOp : Int) :=
    Int.mul_le_mul_right hc
  unfold geMetRateio geMet
  simp only [h1, h2]

/-- Source: Portaria 112/2022 [decreto] art. 2 n.º 4 (vigor 2025-04-25). Conditional adhesion: activity under three years (months) in the civil year before the request. -/
def condAdmissible (activityMonthsPrevYear : Nat) : Bool := decide (activityMonthsPrevYear < 36)

/-- Source: Portaria 112/2022 [decreto] art. 2 n.º 5 (vigor 2025-04-25). Conditional adherents must meet n.º 1 in two of the three years after the request (real or estimated data). -/
def condObligationMet (y1 y2 y3 : YearData) : Bool := eligibleN1 y1 y2 y3

/-! ## Art. 3 — adhesion contract -/

inductive Network | mat | other
  deriving DecidableEq, Repr
inductive Entity | ggs | ord
  deriving DecidableEq, Repr

/-- Counting of day periods: `End s n` is the last day of an `n`-day period starting at day `s`. -/
abbrev Counter := Nat → Nat → Nat

/-- Source: DL 15/2022 [decreto] art. 193 n.º 2 (vigor 1900-01-01). DGEG may ask for further elements within 10 days. -/
def dgegExtraElementsDays : Nat := 10

/-- Source: Portaria 112/2022 [decreto] art. 3 n.º 2 (vigor 2025-04-25). Requests go to the GGS (MAT clients) or the ORD, before the end of the 10-day period of DL 15/2022 art. 193 n.º 2. -/
def recipient : Network → Entity
  | .mat => .ggs
  | .other => .ord

def forwardOk (End : Counter) (received forwarded : Date) : Bool :=
  decide (forwarded.toDays ≤ End received.toDays dgegExtraElementsDays)

/-- Source: Portaria 112/2022 [decreto] art. 3 n.º 3 (vigor 2025-04-25). Operator returns the filled minuta within five days of its receipt. -/
def minutaReturnOk (End : Counter) (receipt returned : Date) : Bool :=
  decide (returned.toDays ≤ End receipt.toDays 5)

/-- Source: Portaria 112/2022 [decreto] art. 3 n.º 4 (vigor 2025-04-25). DGEG tells the GGS or ORD within 10 days of the contract. -/
def communicationOk (End : Counter) (contract communicated : Date) : Bool :=
  decide (communicated.toDays ≤ End contract.toDays 10)

/-- Source: Portaria 112/2022 [decreto] art. 19 n.º 1 (vigor 2025-04-25). In force the day after publication (2022-03-14). -/
def portariaVigor : Date := ⟨2022, 3, 15⟩

/-- Source: Portaria 112/2022 [decreto] art. 3 n.º 5 (vigor 2025-04-25). Minuta approved within 60 days of entry into force. -/
def minutaApprovalOk (End : Counter) (approved : Date) : Bool :=
  decide (approved.toDays ≤ End portariaVigor.toDays 60)

/-! ## Art. 4 — term, renewal, conversion -/

inductive Kind | standard | conditional
  deriving DecidableEq, Repr

/-- Source: Portaria 112/2022 [decreto] art. 4 n.º 1 (vigor 2025-04-25). Four years (n.º 1 adherents) or three years (n.º 4), from 1 January of the following year. -/
def termYears : Kind → Nat
  | .standard => 4
  | .conditional => 3

def contractStart (signed : Date) : Date := ⟨signed.y + 1, 1, 1⟩
def contractEnd (k : Kind) (signed : Date) : Date := ⟨signed.y + termYears k, 12, 31⟩

/-- Conversion of a conditional contract: a new four-year term, the conditional years not counted.
Source: Portaria 112/2022 [decreto] art. 4 n.º 1 b) (vigor 2025-04-25). Conversion "sem acumulação do período de tempo". -/
def convertedEnd (signed : Date) : Date := ⟨signed.y + 3 + termYears .standard, 12, 31⟩

/-- Source: DL 15/2022 [decreto] art. 193 n.º 1 (vigor 1900-01-01). Requests until 15 June of each year. -/
def inRequestWindow (d : Date) : Bool := decide (d.m < 6 ∨ (d.m = 6 ∧ d.d ≤ 15))

/-- Renewal or conversion: on time (else rejected), eligibility verified, and prior compliance with arts. 8 and 8-A.
Source: Portaria 112/2022 [decreto] art. 4 n.os 2, 3, 7 (vigor 2025-04-25). -/
def renewalGranted (submitted : Date) (eligible art8ok art8Aok : Bool) : Bool :=
  inRequestWindow submitted && eligible && art8ok && art8Aok

/-- A new request after a refused renewal is also conditioned on arts. 8 and 8-A.
Source: Portaria 112/2022 [decreto] art. 4 n.º 8 (vigor 2025-04-25). -/
def newRequestAfterRefusalAdmissible (art8ok art8Aok : Bool) : Bool := art8ok && art8Aok

/-- Consequences of non-compliance in year `y`: refusal of renewal/conversion in `y + 1`, and cessation (art. 6).
Source: Portaria 112/2022 [decreto] art. 4 n.º 4 (vigor 2025-04-25). -/
structure Breach where
  refusalYear : Nat
  cessation : Bool
def onBreach (y : Nat) : Breach := ⟨y + 1, true⟩

/-- Proofs of maintained eligibility due by 30 April of each contract year and of the year after the term.
Source: Portaria 112/2022 [decreto] art. 4 n.º 6 (vigor 2025-04-25). -/
def proofDue (k : Kind) (signed : Date) (yr : Nat) : Bool :=
  decide (signed.y + 1 ≤ yr ∧ yr ≤ signed.y + termYears k + 1)
def proofDeadline (yr : Nat) : Date := ⟨yr, 4, 30⟩

/-! ## Art. 5 — changes -/

/-- Source: Portaria 112/2022 [decreto] art. 5 n.º 1 (vigor 2025-04-25). Changes reported within one month of their occurrence. -/
def changeNoticeOk (occurred notified : Date) : Bool := decide (notified ≤ addMonths occurred 1)

inductive ChangeOutcome | newContract | cessation
  deriving DecidableEq, Repr

/-- Source: Portaria 112/2022 [decreto] art. 5 n.º 2 (vigor 2025-04-25). A change is formalised by a new contract, unless it breaks eligibility, which ends the contract. -/
def changeOutcome (stillEligible : Bool) : ChangeOutcome :=
  if stillEligible then .newContract else .cessation

/-! ## Art. 6 — cessation -/

inductive Cause
  | renuncia | cessacaoAtividade | inelegibilidade | faltaComunicacao
  | equipamentos | sistemaGestao | falsasDeclaracoes | auditorias
  deriving DecidableEq, Repr

/-- All eight causes end the contract; repayment of unpaid CIEG only for a) and d)–h).
Source: Portaria 112/2022 [decreto] art. 6 n.os 1, 3 (vigor 2025-04-25). -/
def repaymentDue : Cause → Bool
  | .cessacaoAtividade => false
  | .inelegibilidade => false
  | _ => true

/-- Source: Portaria 112/2022 [decreto] art. 6 n.º 3 (vigor 2025-04-25). Repayment until 1 July of the year the cause is verified. -/
def repaymentDeadline (verified : Date) : Date := ⟨verified.y, 7, 1⟩

theorem no_repayment_ineligibility : repaymentDue .inelegibilidade = false ∧
    changeOutcome false = .cessation := ⟨rfl, rfl⟩

/-- Finding (depends on the reading): if the «verificação» is the moment when the cause occurs, for
any cause after 1 July the repayment deadline precedes the cause. If it is the moment when the DGEG
establishes it, and that is always before 1 July, there is no defect. -/
theorem repayment_deadline_precedes_cause (v : Date) (h : 7 < v.m ∨ (v.m = 7 ∧ 1 < v.d)) :
    repaymentDeadline v < v := by
  show (repaymentDeadline v).key < v.key
  simp only [repaymentDeadline, Date.key]; omega

/-! ## Arts. 7, 8 — obligations -/

/-- Source: Portaria 112/2022 [decreto] art. 7 n.º 1 (vigor 2025-04-25). GGS technical terms and availability ≥ 90 % in each year. -/
def meteringOk (ggsTerms : Bool) (availHours totalHours : Nat) : Bool :=
  ggsTerms && decide (90 * totalHours ≤ 100 * availHours)

/-- Source: Portaria 112/2022 [decreto] art. 8 (vigor 1900-01-01). Energy-management system within three years of adhesion. -/
def sgeDeadline (adhesion : Date) : Date := addMonths adhesion 36

/-- Source: Portaria 112/2022 [decreto] art. 8-A n.º 6 (vigor 2025-04-25). Final report by 30 April of the year after the term. -/
def finalReportDeadline (k : Kind) (signed : Date) : Date := ⟨(contractEnd k signed).y + 1, 4, 30⟩

/-- The SGE deadline falls inside the contract term (both kinds) and before the final report that must prove it. -/
theorem sge_within_term (k : Kind) (s : Date) (hm : 1 ≤ s.m ∧ s.m ≤ 12) (hd : s.d ≤ 31) :
    sgeDeadline s ≤ contractEnd k s ∧ sgeDeadline s < finalReportDeadline k s := by
  have hmin : min s.d (Date.daysInMonth (s.y + (s.m - 1 + 36) / 12) ((s.m - 1 + 36) % 12 + 1)) ≤ 31 :=
    Nat.le_trans (Nat.min_le_left _ _) hd
  have ht : 3 ≤ termYears k := by cases k <;> decide
  constructor
  · show (sgeDeadline s).key ≤ (contractEnd k s).key
    simp only [sgeDeadline, addMonths, contractEnd, Date.key] at *; omega
  · show (sgeDeadline s).key < (finalReportDeadline k s).key
    simp only [sgeDeadline, addMonths, finalReportDeadline, contractEnd, Date.key] at *; omega

/-- For a contract signed after 15 June (day ≤ 28, no clamping), the conversion window of the conditional contract
(15 June of its last year) closes before the art. 8 deadline. -/
theorem conversion_window_before_sge (s : Date) (hm : s.m ≤ 12) (hd : s.d ≤ 28)
    (h : 6 < s.m ∨ (s.m = 6 ∧ 15 < s.d)) :
    (⟨(contractEnd .conditional s).y, 6, 15⟩ : Date) < sgeDeadline s := by
  have hdim : ∀ y m, 28 ≤ Date.daysInMonth y m := by
    intro y m; unfold Date.daysInMonth; split <;> (try split) <;> omega
  have hmin : min s.d (Date.daysInMonth (s.y + (s.m - 1 + 36) / 12) ((s.m - 1 + 36) % 12 + 1)) = s.d :=
    Nat.min_eq_left (Nat.le_trans hd (hdim _ _))
  show Date.key _ < (sgeDeadline s).key
  simp only [sgeDeadline, addMonths, contractEnd, termYears, Date.key, hmin]; omega

/-! ## Art. 8-A — audits and actions -/

/-- Source: Portaria 112/2022 [decreto] art. 8-A n.os 1, 2 (vigor 2025-04-25). Audit required unless covered by the SGCIE; by recognised technicians, by the end of the first contract year. -/
def auditRequired (inSGCIE : Bool) : Bool := !inSGCIE
def auditOk (recognisedTech : Bool) (signed done : Date) : Bool :=
  recognisedTech && decide (done ≤ (⟨signed.y + 1, 12, 31⟩ : Date))

/-- Source: Portaria 112/2022 [decreto] art. 8-A n.º 7 (vigor 2025-04-25). Conditional adherents: audit by the end of the second civil year from the entry year (reading A: entry year counts as first). -/
def auditN7A (entryYear : Nat) : Date := ⟨entryYear + 1, 12, 31⟩
/-- Reading B: the second civil year after the entry year. -/
def auditN7B (entryYear : Nat) : Date := ⟨entryYear + 2, 12, 31⟩

structure Measure where
  paybackMonths : Nat
  implemented : Bool

/-- Source: Portaria 112/2022 [decreto] art. 8-A n.º 3 (vigor 2025-04-25). At least one of: a) all audit measures with payback ≤ 3 years implemented; b) ≥ 50 % of the support invested in substantial GHG reductions; c) ≥ 30 % renewable electricity. -/
def actionA (ms : List Measure) : Bool := ms.all (fun m => !decide (m.paybackMonths ≤ 36) || m.implemented)
def actionB (substantialReduction : Bool) (invested support : Cents) : Bool :=
  substantialReduction && decide (50000 * support ≤ invested * 100000)
def actionC (renewableKWh totalKWh : Nat) : Bool := decide (30000 * totalKWh ≤ renewableKWh * 100000)
def actionsOk (ms : List Measure) (subst : Bool) (inv sup : Cents) (ren tot : Nat) : Bool :=
  actionA ms || actionB subst inv sup || actionC ren tot

/-- Source: Portaria 112/2022 [decreto] art. 8-A n.º 5 (vigor 2025-04-25). Final report must contain the audit, the action proofs, the metering proof and the SGE proof. -/
def finalReportComplete (audit actions metering sge : Bool) : Bool := audit && actions && metering && sge

/-! ## Art. 9 — CIEG reduction (DL 15/2022 art. 195) -/

inductive Risk | significant | atRisk
  deriving DecidableEq, Repr

/-- Source: DL 15/2022 [decreto] art. 195 n.os 3, 4 (vigor 2026-08-28). 85 % (significant risk) / 75 % (at risk), up to 85 % if ≥ 50 % renewable and ≥ 10 % forward/bilateral or ≥ 5 % renewable self-consumption. -/
def maxIntensity (r : Risk) (renewShare fwdShare selfShare : Rate) : Rate :=
  match r with
  | .significant => 85000
  | .atRisk => if 50000 ≤ renewShare ∧ (10000 ≤ fwdShare ∨ 5000 ≤ selfShare) then 85000 else 75000

/-- Source: DL 15/2022 [decreto] art. 195 n.º 2 a) (vigor 2026-08-28). Payment never below 0,5 EUR/MWh. In cents/MWh. -/
def floorCentsPerMWh : Int := 50

/-- Charge paid after the reduction, in 10⁻⁵ cent/MWh, for a CIEG charge `cieg` (cents/MWh) and intensity `i`.
Source: Portaria 112/2022 [decreto] art. 9 n.º 1 (vigor 2025-04-25). Partial reduction of the CIEG under DL 15/2022 art. 195 n.º 2 a). -/
def paidCIEG (cieg : Int) (i : Rate) : Int :=
  max (cieg * (100000 - i)) (min cieg floorCentsPerMWh * 100000)

theorem paidCIEG_bounds (cieg : Int) (i : Int) (hc : 0 ≤ cieg) (hi : 0 ≤ i) :
    paidCIEG cieg i ≤ cieg * 100000 ∧ min cieg floorCentsPerMWh * 100000 ≤ paidCIEG cieg i := by
  have : cieg * (100000 - i) ≤ cieg * 100000 := Int.mul_le_mul_of_nonneg_left (by omega) hc
  simp only [paidCIEG, floorCentsPerMWh] at *; omega

/-- At 85 % the floor binds exactly for charges up to 10/3 €/MWh. -/
theorem floor_binds_85 (cieg : Int) (h : 50 ≤ cieg) :
    paidCIEG cieg 85000 = 50 * 100000 ↔ 3 * cieg ≤ 1000 := by
  simp only [paidCIEG, floorCentsPerMWh]; omega

/-- Source: Portaria 112/2022 [decreto] art. 9 n.º 3 (vigor 2025-04-25). DGEG sends ERSE the list of beneficiaries by 15 September of each year. -/
def ersListOk (y : Nat) (sent : Date) : Bool := decide (sent.y = y ∧ sent ≤ (⟨y, 9, 15⟩ : Date))

/-! ## Arts. 11–13 — risk-cover mechanism -/

/-- Source: Portaria 112/2022 [decreto] art. 11 n.º 2 (vigor 2025-04-25). Bilateral contracts: at least five years and 10 % of annual consumption (minimum requirements). -/
def bilateralQualifies (durationYears : Nat) (coveredKWh annualKWh : Nat) : Bool :=
  decide (5 ≤ durationYears) && decide (10000 * annualKWh ≤ coveredKWh * 100000)

/-- Source: Portaria 112/2022 [decreto] art. 12 (vigor 2025-04-25). Guarantee never above 80 %. -/
def guaranteeOk (pct : Rate) : Bool := decide (0 ≤ pct ∧ pct ≤ 80000)

/-- Source: Portaria 112/2022 [decreto] art. 13 n.º 1 (vigor 2025-04-25). SGM pays the guaranteed amount limited to the actual loss. -/
def sgmPayout (guaranteed loss : Cents) : Cents := min guaranteed loss

/-- Source: Portaria 112/2022 [decreto] art. 13 n.os 2, 3 a) (vigor 2025-04-25). FCGM counter-guarantee ≤ 80 %; Fundo Ambiental transfers for risk cover up to 10 M€. -/
def counterGuaranteeOk (pct : Rate) : Bool := decide (0 ≤ pct ∧ pct ≤ 80000)
def faCap : Cents := 10000000 * 100
def faTransferOk (cumulative : Cents) : Bool := decide (cumulative ≤ faCap)

/-- Public share: exposure × guarantee × counter-guarantee ≤ 64 % of exposure (units 10⁻¹⁰). -/
theorem fcgm_share_le_64 (E g f : Int) (hE : 0 ≤ E) (hg : guaranteeOk g = true) (hf : counterGuaranteeOk f = true) :
    E * g * f ≤ E * (64000 * 100000) := by
  simp [guaranteeOk, counterGuaranteeOk] at hg hf
  have h1 : g * f ≤ 80000 * 80000 := Int.mul_le_mul hg.2 hf.2 hf.1 (by decide)
  have h2 := Int.mul_le_mul_of_nonneg_left h1 hE
  rw [Int.mul_assoc]; omega

theorem sgmPayout_le_loss (g l : Int) : sgmPayout g l ≤ l := Int.min_le_right g l

/-! ## Art. 18 — monitoring report -/

/-- Source: Portaria 112/2022 [decreto] art. 18 (vigor 1900-01-01). Report drawn up by 31 March each year; sent to the Government after consulting ERSE. -/
def reportOk (y : Nat) (drawnUp consulted sent : Date) : Bool :=
  decide (drawnUp ≤ (⟨y, 3, 31⟩ : Date)) && decide (consulted ≤ sent)

end Law.Acts.Portaria_112_2022.P007
