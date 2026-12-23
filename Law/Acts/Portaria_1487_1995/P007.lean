import Law.Common
import Law.Prazos.Counting

/-!
# Portaria 1487/1995 — fisheries restructuring aid (batch 007)

## Articles formalized (text from `data/dre.sqlite3`)
* [decreto] art. 5 (access conditions, chapter II, sectoral restructuring) — `Art5Applicant`,
  `Art5Project`, `art5LowLandings`, `art5Eligible`.
* [decreto] art. 10, 16, 30 (75 % of eligible expenses, non-repayable) — `aid75`.
* [decreto] art. 11 (chapter III scope, ≥ 50 % of jobs to fisheries professionals) — `art11Scope`.
* [decreto] art. 12 (chapter III access conditions; financial-autonomy ratios 20 % / 25 %; six-month
  start window from the oldest invoice; one-year window for land / studies / technical assistance;
  fixed investment < 100 000 contos) — `art12Promoter`, `art12Timing`, `art12Eligible`.
* [decreto] art. 14 (support = investment component + employment component; rate 60 % or 40–60 %;
  unit subsidy 12 × minimum wage) — `art14RateOk`, `art14Support`.
* [decreto] art. 15 (eligible expenses; land ≤ 10 % of investment cost; used equipment) — `art15Eligible`.
* [anexo] art. 32 (contract within 40 dias úteis; loss of the right; payment conditional on
  contributive regularity) — `art32Entity`, `art32Deadline`, `art32LosesRight`, `art32CanPay`.
* [decreto] art. 33 n.º 1 a) (start of execution within 180 days) — `art33StartDeadline`.
* [decreto] art. 34 (rescission grounds and entity; repayment within 40 dias úteis plus interest) —
  `art34Rescindable`, `art34Entity`, `art34Repayment`.
* [decreto] art. 37 n.ºs 1–4 (appraisal deadlines; 10 dias úteis for clarifications, exclusion) —
  `art37AnalysisDays`, `art37Excluded`.

## Modelling choices
* Money is kept in the statute's own unit: escudos (`Nat`); 1 conto = 1 000 escudos. Rates are
  `Law.Rate` milli-percent. Products `amount × rate` are in units of 10⁻⁵ escudo; no rounding is
  applied because the statute gives none. Art. 15's 10 % land cap uses floor division in escudos.
* *Dias úteis* are counted with `Law.Prazos.addC C.biz` over an arbitrary calendar `C`; days are
  `Date.toDays` numbers, start day excluded. The 180 days of art. 33 are read as continuous days
  (start day excluded); the act says nothing more.
* "seis meses" / "um ano" in art. 12 n.º 2 c) are calendar months via `Law.Prazos.addMonths`;
  "há mais de seis meses" = the six-month anniversary is strictly before the reception date.
* Judgment calls are `Bool` inputs (justification of low landings, exceptional used equipment,
  imputability, falsity of information, …). The comparison average for "baixa descarga" (art. 5
  n.º 2 b), weighted by national average and fishing time) is an input `refAvg`.

## Findings
* `art14_art16_agree_iff`, `art14_art16_disagree_if_formulas`, `art14_never_75_without_jobs`
  (depends on the reading): two articles of chapter III fix the amount of the same «mobilidade
  profissional» aid. Art. 14 n.º 2: «O apoio a conceder é igual à soma das seguintes componentes»,
  rate × investment (rate ≤ 60 %) and 12 × minimum wage per job. Art. 16 n.º 1: «O montante dos
  apoios a conceder no âmbito da mobilidade profissional será de 75% das despesas elegíveis». First
  reading: both are formulas for the amount. Then they conflict, because they agree only when jobs ×
  12 × SMN = (75 % − rate) × investment. Second reading: art. 14 is the calculation and art. 16 a
  ceiling on it (`art16CapReading`). Then there is one formula and no conflict; the ceiling limits
  the support to 75 % of the investment (`art16_cap_limits_support_to_75`). The words «será de 75%»
  do not say «até», and no provision found in the act says which of the two articles prevails.

## Notes (not findings)
* Art. 5 n.º 2 c) (chapter II) allows a cost «não ser superior» to 100 000 contos (≤), art. 12 n.º 2 d)
  (chapter III) a fixed investment «inferior» to 100 000 contos (<): different measures and bases,
  so the boundary difference is a drafting choice (`art5_art12_boundary`).
* Art. 12 n.º 1 a) asks for ≥ 50 % of the jobs to fisheries workers while n.º 2 a) asks for permanent
  jobs «a serem ocupados por trabalhadores provenientes do sector da pesca»; read together, n.º 2 a)
  is taken as "the jobs for fisheries workers must be permanent, open-ended", and the 50 % share is
  the operative threshold (same as art. 11 n.º 2).
* Art. 12 n.º 2 f) is a counting rule for c), not a requirement; it is encoded in `art12Timing`.
* Art. 14 n.º 3 b): the value inside 40–60 % follows the art. 13 priorities, a judgment left as input.

## Left out
Art. 37 n.ºs 5–6 (gestor's selection and ministerial approval: organisational); art. 32
n.ºs 2 and 4, art. 33 n.ºs 2–3, art. 34 n.º 3 (references to Portarias 576/94 and 745-A/96 and the
homologation of the contract model); art. 33 n.º 1 b)–c) (contractual duties without a decidable
condition); the interest rate of art. 34 n.º 2 is a parameter.
-/

namespace Law.Acts.Portaria_1487_1995.P007

open Law Law.Prazos

/-! ## Chapter II — sectoral restructuring -/

/-- Source: Portaria 1487/1995 [decreto] art. 5 n.º 1 (vigor 1997-07-05). Applicant conditions a)–d). -/
structure Art5Applicant where
  legallyConstitutedAtApplication : Bool
  hasLegallyRequiredAccounting : Bool
  contributiveSituationRegular : Bool
  hasActivityLicence : Bool
  licenceRequested : Bool

/-- Source: Portaria 1487/1995 [decreto] art. 5 n.º 1 (vigor 1997-07-05). All of a)–d); d) is licence
held or proof of having applied for it. -/
def art5ApplicantOk (a : Art5Applicant) : Bool :=
  a.legallyConstitutedAtApplication && a.hasLegallyRequiredAccounting &&
  a.contributiveSituationRegular && (a.hasActivityLicence || a.licenceRequested)

/-- Source: Portaria 1487/1995 [decreto] art. 5 n.º 2 b) (vigor 1997-07-05). «Há baixa descarga quando a
respectiva média se situa abaixo da média» of comparable vessels in the previous year (`refAvg`). -/
def art5LowLandings (avgLandings refAvg : Nat) : Bool := decide (avgLandings < refAvg)

/-- Source: Portaria 1487/1995 [decreto] art. 5 n.º 2 (vigor 1997-07-05). Project requirements a)–d). -/
structure Art5Project where
  startedAtApplication : Bool
  isVesselModernisation : Bool
  activityProvenByLandingRecords : Bool
  avgLandings : Nat
  refAvg : Nat
  lowOrNoLandingsJustified : Bool
  costEscudos : Nat
  feasibilityStudyCompliant : Bool

/-- 100 000 contos in escudos.
Source: Portaria 1487/1995 [decreto] art. 5 n.º 2 c) (vigor 1997-07-05). Cost ceiling of chapter II. -/
def art5CostCeiling : Nat := 100000 * 1000

/-- Source: Portaria 1487/1995 [decreto] art. 5 n.º 2 a)–d) (vigor 1997-07-05). Not started; for vessel
modernisation, activity proven by landing records and no / low landings justified; cost
≤ 100 000 contos; compliant feasibility study. -/
def art5ProjectOk (p : Art5Project) : Bool :=
  !p.startedAtApplication &&
  (!p.isVesselModernisation ||
    (p.activityProvenByLandingRecords &&
      ((p.avgLandings ≠ 0 && !art5LowLandings p.avgLandings p.refAvg) || p.lowOrNoLandingsJustified))) &&
  decide (p.costEscudos ≤ art5CostCeiling) && p.feasibilityStudyCompliant

/-- Source: Portaria 1487/1995 [decreto] art. 5 (vigor 1997-07-05). Access to chapter II aid. -/
def art5Eligible (a : Art5Applicant) (p : Art5Project) : Bool := art5ApplicantOk a && art5ProjectOk p

/-- 75 % in milli-percent.
Source: Portaria 1487/1995 [decreto] art. 10 n.º 1 (vigor 1900-01-01). Restructuring aid = 75 % of eligible
expenses, as a non-repayable subsidy (n.º 2).
Source: Portaria 1487/1995 [decreto] art. 16 n.º 1 (vigor 1900-01-01). Same 75 % for professional mobility.
Source: Portaria 1487/1995 [decreto] art. 30 (vigor 1900-01-01). Same 75 % for access to financing. -/
def aidRate : Rate := 75000

/-- Aid amount in 10⁻⁵ escudo (arts. 10, 16, 30). -/
def aid75 (eligibleEscudos : Nat) : Int := (eligibleEscudos : Int) * aidRate

/-! ## Chapter III — professional mobility -/

/-- Source: Portaria 1487/1995 [decreto] art. 11 n.º 2 (vigor 1997-07-05). New or existing firm, and the
jobs created are filled at least 50 % by professionals from the fishing sector. -/
def art11Scope (secondaryOrTertiary : Bool) (jobsCreated fromFisheries : Nat) : Bool :=
  secondaryOrTertiary && decide (fromFisheries ≤ jobsCreated) && decide (jobsCreated ≤ 2 * fromFisheries)

/-- Source: Portaria 1487/1995 [decreto] art. 12 n.º 1 (vigor 1999-08-04). Promoter conditions a)–e). -/
structure Art12Promoter where
  privateSecondaryTertiaryOrLocalAuthority : Bool
  jobsCreated : Nat
  fromFisheries : Nat
  contributiveSituationRegular : Bool
  pocAccountsOrCommitment : Bool
  registrationRequiredByLaw : Bool
  registrationRequestedOrCommittedIn30Days : Bool
  /-- financial autonomy ratio before / after the project, milli-percent -/
  autonomyPre : Rate
  autonomyPost : Rate

/-- Source: Portaria 1487/1995 [decreto] art. 12 n.º 1 e) (vigor 1999-08-04). Minimum autonomy ratios. -/
def art12MinPre : Rate := 20000
def art12MinPost : Rate := 25000

/-- Source: Portaria 1487/1995 [decreto] art. 12 n.º 1 a)–e) (vigor 1999-08-04). -/
def art12PromoterOk (p : Art12Promoter) : Bool :=
  p.privateSecondaryTertiaryOrLocalAuthority &&
  decide (p.fromFisheries ≤ p.jobsCreated) && decide (p.jobsCreated ≤ 2 * p.fromFisheries) &&
  p.contributiveSituationRegular && p.pocAccountsOrCommitment &&
  (!p.registrationRequiredByLaw || p.registrationRequestedOrCommittedIn30Days) &&
  decide (art12MinPre ≤ p.autonomyPre) && decide (art12MinPost ≤ p.autonomyPost)

/-- Source: Portaria 1487/1995 [decreto] art. 12 n.º 2 (vigor 1999-08-04). Project data. -/
structure Art12Project where
  permanentOpenEndedJobsForFishers : Bool
  concludedAtApplication : Bool
  /-- oldest invoice of the non-exempt expenses (n.º 2 f)); `none` = not started -/
  oldestInvoice : Option Date
  /-- earliest conclusion date of exempt items (land, technical assistance, studies) -/
  exemptConcluded : Option Date
  reception : Date
  fixedInvestmentEscudos : Nat
  feasibilityStudyWithAuthorisations : Bool

/-- Source: Portaria 1487/1995 [decreto] art. 12 n.º 2 c), f) (vigor 1999-08-04). Not started more than six
months before reception, counted from the oldest invoice; land / technical assistance / studies are
exempt if not concluded more than one year before reception. -/
def art12Timing (p : Art12Project) : Bool :=
  (match p.oldestInvoice with
   | none => true
   | some t => !decide (addMonths t 6 < p.reception)) &&
  (match p.exemptConcluded with
   | none => true
   | some t => !decide (addMonths t 12 < p.reception))

/-- 100 000 contos in escudos.
Source: Portaria 1487/1995 [decreto] art. 12 n.º 2 d) (vigor 1999-08-04). Fixed investment must be below it. -/
def art12InvestmentCeiling : Nat := 100000 * 1000

/-- Source: Portaria 1487/1995 [decreto] art. 12 n.º 2 a)–f) (vigor 1999-08-04). -/
def art12ProjectOk (p : Art12Project) : Bool :=
  p.permanentOpenEndedJobsForFishers && !p.concludedAtApplication && art12Timing p &&
  decide (p.fixedInvestmentEscudos < art12InvestmentCeiling) && p.feasibilityStudyWithAuthorisations

/-- Source: Portaria 1487/1995 [decreto] art. 12 (vigor 1999-08-04). Access to chapter III aid. -/
def art12Eligible (a : Art12Promoter) (p : Art12Project) : Bool := art12PromoterOk a && art12ProjectOk p

/-- Source: Portaria 1487/1995 [decreto] art. 14 n.º 3 (vigor 1900-01-01). Rate is 60 % if the share capital
is held mainly by ex-fishery workers, otherwise between 40 % and 60 % (set by the art. 13 priorities). -/
def art14RateOk (exFishersMajority : Bool) (rate : Rate) : Bool :=
  if exFishersMajority then rate == 60000 else decide (40000 ≤ rate) && decide (rate ≤ 60000)

/-- Source: Portaria 1487/1995 [decreto] art. 14 n.º 2 (vigor 1900-01-01), n.º 4. Support (10⁻⁵ escudo) =
rate × eligible investment + jobs × 12 × minimum wage at the application date. -/
def art14Support (rate : Rate) (eligibleInv jobs smn : Nat) : Int :=
  (eligibleInv : Int) * rate + (jobs : Int) * 12 * smn * 100000

/-- Source: Portaria 1487/1995 [decreto] art. 15 n.º 1 a)–b), n.º 2 (vigor 1900-01-01). Eligible expenses:
tangible fixed assets with land up to 10 % of the investment cost; intangible limited to studies and
technical assistance; used equipment only in justified exceptional conditions. -/
def art15Eligible (tangibleNonLand land studiesTA usedEquip investmentCost : Nat)
    (usedExceptionalJustified : Bool) : Nat :=
  tangibleNonLand + min land (investmentCost / 10) + studiesTA +
  (if usedExceptionalJustified then usedEquip else 0)

/-- Art. 16 read as a ceiling on the art. 14 amount (alternative reading). -/
def art16CapReading (rate : Rate) (eligibleInv jobs smn : Nat) : Int :=
  min (art14Support rate eligibleInv jobs smn) (aid75 eligibleInv)

/-! ## Chapter VI — contract, obligations, rescission, appraisal -/

inductive Measure | restructuring | mobility | qualification | financing
  deriving DecidableEq, Repr

inductive Entity | DGP | IFADAP | viaPortaria745A
  deriving DecidableEq, Repr

/-- Source: Portaria 1487/1995 [anexo] art. 32 n.º 1 (vigor 1997-07-05), n.º 2. Contracting entity: DGP for
chapter III, IFADAP for chapters II and V; qualification follows Portaria 745-A/96. -/
def art32Entity : Measure → Entity
  | .mobility => .DGP
  | .restructuring | .financing => .IFADAP
  | .qualification => .viaPortaria745A

/-- Source: Portaria 1487/1995 [anexo] art. 32 n.º 3 (vigor 1997-07-05). Last day to sign: 40 dias úteis after
the communication of the grant. -/
def art32Deadline (C : Cal) (communication : Nat) : Nat := addC C.biz communication 40

/-- Source: Portaria 1487/1995 [anexo] art. 32 n.º 5 (vigor 1997-07-05). Right to the aid is lost if the
contract is not signed by the deadline for a cause imputable to the promoter. -/
def art32LosesRight (C : Cal) (communication : Nat) (signed : Option Nat) (imputable : Bool) : Bool :=
  imputable && match signed with
    | none => true
    | some d => decide (art32Deadline C communication < d)

/-- Source: Portaria 1487/1995 [anexo] art. 32 n.º 6 (vigor 1997-07-05). Payment only once social-security
and tax situation is verified regular. -/
def art32CanPay (ssRegular taxRegular : Bool) : Bool := ssRegular && taxRegular

/-- Source: Portaria 1487/1995 [decreto] art. 33 n.º 1 a) (vigor 1997-07-05). Execution must start within
180 days of the notification to start. -/
def art33StartDeadline (notification : Date) : Date := Date.addDays notification 180

/-- Source: Portaria 1487/1995 [decreto] art. 34 n.º 1 (vigor 1997-07-05). Rescission grounds (non-exhaustive,
«nomeadamente»): a) objectives/obligations missed by fact imputable to the promoter; b) false information. -/
def art34Rescindable (missedImputable falseInfo otherGround : Bool) : Bool :=
  missedImputable || falseInfo || otherGround

/-- Source: Portaria 1487/1995 [decreto] art. 34 n.º 1 (vigor 1997-07-05), n.º 3. Rescinding entity. -/
def art34Entity : Measure → Entity
  | .mobility => .DGP
  | .restructuring | .financing => .IFADAP
  | .qualification => .viaPortaria745A

/-- Source: Portaria 1487/1995 [decreto] art. 34 n.º 2 (vigor 1997-07-05). Repay received amounts plus interest
(rate of comparable lending operations, an input) within 40 dias úteis of the notification:
returns (deadline day, amount). -/
def art34Repayment (C : Cal) (notification received interest : Nat) : Nat × Nat :=
  (addC C.biz notification 40, received + interest)

/-- Source: Portaria 1487/1995 [decreto] art. 37 n.ºs 1, 3 (vigor 1997-07-05). Maximum analysis period in dias
úteis: 45 for chapters II and V, 30 for III and IV. -/
def art37AnalysisDays : Measure → Nat
  | .restructuring | .financing => 45
  | .mobility | .qualification => 30

/-- Source: Portaria 1487/1995 [decreto] art. 37 n.ºs 1, 2 (vigor 1997-07-05). DGP technical opinion and
IFADAP opinion to the gestor: 20 dias úteis each. -/
def art37DGPDays : Nat := 20
def art37IFADAPDays : Nat := 20

/-- Source: Portaria 1487/1995 [decreto] art. 37 n.º 4 (vigor 1997-07-05). Clarifications due within 10 dias
úteis of the request; no answer by then excludes the application unless not imputable to the promoter. -/
def art37Excluded (C : Cal) (request : Nat) (answered : Option Nat) (notImputable : Bool) : Bool :=
  !notImputable && match answered with
    | none => true
    | some d => decide (addC C.biz request 10 < d)

/-! ## Theorems -/

/-- Finding, reading both articles as formulas. They give the same amount exactly when the
employment component equals the gap between 75 % and the investment rate. -/
theorem art14_art16_agree_iff (rate : Rate) (inv jobs smn : Nat) :
    art14Support rate inv jobs smn = aid75 inv ↔
      (jobs : Int) * 12 * smn * 100000 = (inv : Int) * (75000 - rate) := by
  unfold art14Support aid75 aidRate
  constructor <;> intro h
  · rw [Int.mul_sub]; omega
  · rw [Int.mul_sub] at h; omega

/-- Finding, reading both articles as formulas. Without an employment component, no admissible art.
14 rate reaches art. 16's 75 %. -/
theorem art14_never_75_without_jobs (m : Bool) (rate : Rate) (inv smn : Nat) (hinv : 0 < inv)
    (hr : art14RateOk m rate = true) : art14Support rate inv 0 smn < aid75 inv := by
  have : rate ≤ 60000 := by
    unfold art14RateOk at hr; split at hr <;> simp_all
  unfold art14Support aid75 aidRate
  have : (inv : Int) * rate ≤ (inv : Int) * 60000 := Int.mul_le_mul_of_nonneg_left this (by omega)
  omega

/-- Witness for the same reading: rate 60 %, one job. The two articles disagree in
both directions depending on investment size. -/
theorem art14_art16_disagree_if_formulas :
    art14Support 60000 1000000 1 50000 > aid75 1000000 ∧
    art14Support 60000 100000000 1 50000 < aid75 100000000 := by decide

/-- Under the ceiling reading, at the 60 % rate the support is limited to 75 % of the investment
whenever the employment component exceeds 15 % of it. -/
theorem art16_cap_limits_support_to_75 (inv jobs smn : Nat)
    (h : (inv : Int) * 15000 < (jobs : Int) * 12 * smn * 100000) :
    art16CapReading 60000 inv jobs smn = aid75 inv := by
  unfold art16CapReading art14Support aid75 aidRate
  omega

/-- Art. 5 (≤) and art. 12 (<) treat exactly 100 000 contos differently. -/
theorem art5_art12_boundary :
    decide (art5CostCeiling ≤ art5CostCeiling) = true ∧
    decide (art12InvestmentCeiling < art12InvestmentCeiling) = false := by decide

/-- Art. 12 n.º 2 c): exempt items (studies) concluded 11 months before reception keep the project
admissible, while an ordinary invoice of the same date excludes it. -/
theorem art12_exempt_window :
    art12Timing ⟨true, false, none, some ⟨1998, 1, 15⟩, ⟨1998, 12, 15⟩, 0, true⟩ = true ∧
    art12Timing ⟨true, false, some ⟨1998, 1, 15⟩, none, ⟨1998, 12, 15⟩, 0, true⟩ = false := by decide

/-- Art. 15: the land cap means eligible expenses never exceed the uncapped sum. -/
theorem art15_le_sum (t l s u c : Nat) (b : Bool) : art15Eligible t l s u c b ≤ t + l + s + u := by
  unfold art15Eligible; cases b <;> simp <;> omega

/-- Art. 32 n.º 5: a promoter who signs on the last counted day never loses the right. -/
theorem art32_last_day_ok (C : Cal) (c : Nat) (imp : Bool) :
    art32LosesRight C c (some (art32Deadline C c)) imp = false := by
  simp [art32LosesRight]

/-- Art. 37 n.º 4: a failure not imputable to the promoter never excludes. -/
theorem art37_not_imputable (C : Cal) (r : Nat) (a : Option Nat) : art37Excluded C r a true = false := by
  simp [art37Excluded]

end Law.Acts.Portaria_1487_1995.P007
