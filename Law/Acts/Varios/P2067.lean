import Law.Common

/-!
# Varios batch 2067 — DRR 16/2021/A, Despacho 10375/2024 (SASUP), DN 61-D/95 (IMIT), DN 56/98,
# Diretiva ERSE 20/2024

## Articles formalized (text read from `data/dre.sqlite3`)
* `DRR 16/2021/A [decreto] art. 6` n.º 2: transfer of archives, software and databases within 90 days
  of the decree's entry into force (`archivesTransferDeadline`, `archivesOnTime`).
* `DRR 16/2021/A [anexo] art. 31`: one IRACA municipal delegate per concelho except the IRACA seat
  (`delegateCount`); monthly report "nos primeiros cinco dias de cada mês" (`monthlyReportOnTime`);
  licensing competence only "mediante delegação" (`delegateMayLicense`).
* `Despacho 10375/2024 [decreto] art. 4`: Conselho de Ação Social composition (4 members) and the
  convocation notice (5 working days, reducible to 2 for justified urgency) (`casNoticeOk`).
* `Despacho 10375/2024 [decreto] art. 6`: Conselho Executivo (Diretor + 2 vogais): quorum, Diretor /
  Subdiretor presence, simple majority with the Diretor's casting vote, proposal by majority of vogais.
* `DN 61-D/1995 [corpo] art. 3, 4, 6, 7, 8, 9` (IMIT regime): promoter pre/post-project conditions,
  project conditions and exceptions, relevant applications, the 50 % incentive with its 60 000 contos
  and 2/3 caps, the majoração, and the 40 working-day appraisal period.
* `DN 56/1998 [decreto] art. 5`: in force from the day after publication (DR of 1998-08-18, DB header)
  until 1999-12-31 (`dn56InForce`).
* `Diretiva 20/2024 [corpo] art. 2, 3`: transitional imbalance-settlement period (60 → 15 minutes) and
  the reference price max(up, down) for the secondary-band adjustment.

## Modelling choices
* Money of the 1995/98 regime is kept in **contos** (as in the text), not converted to cents.
* Percentages in DN 61-D are kept as integer percentage points and compared by cross-multiplication
  (exact, no rounding: the text gives none).
* Working-day periods are counts of working days (`Nat`) supplied by the caller; the calendar of
  working days is not part of these articles.
* DRR 16/2021/A entry-into-force date is a parameter: its entry-into-force article was not read here.
* Judgment clauses ("adequado", "significativo", "alegada urgência, devidamente fundamentada",
  "condições de viabilização auto-sustentável") are named `Bool` inputs.
* DN 61-D art. 8 "majorado até ao limite máximo de 10%": two readings, percentage points added to
  the 50 % rate (`ratePP`) or a relative uplift of the incentive (`rateRelX10000`). Under the first the
  art. 7 n.º 3 two-thirds cap can bind (`twoThirds_binds_pp`); under the second it never does
  (`twoThirds_never_binds_rel`). The base 50 % alone never reaches it (`base_below_twoThirds`).
* Art. 8 n.º 2 (+15 % for affected concelhos) is read as outside the n.º 1 10 % ceiling (separate
  número, separate criterion).
* Despacho 10375/2024 art. 6 n.º 5: the Subdirector is not one of the Council's members (n.º 1: Diretor
  + two vogais), so he does not count towards "maioria dos seus membros"; his presence only replaces
  the Diretor's for the second condition. He has no vote in this model.

## Theorems
* `exec_quorum_without_director`: without the Diretor, a valid meeting needs both vogais and the
  Subdirector; `exec_tie_without_director_fails`: then a 1–1 split cannot pass (casting vote is the
  Diretor's only); `vogalProposal_needs_both`.
* `casNotice_min`: notice can never go below 2 working days; `casNotice_urgency_needs_justification`.
* `incentive_le_cap`, `base_below_twoThirds`, `twoThirds_binds_pp`, `twoThirds_never_binds_rel`,
  `majoracao_n1_le_10`.
* `settlement_60_through_start_month`: the 15-minute settlement period can never start in the month
  in which the first 15-minute market starts; `settlement_antitone`.
* `refPrice_ge`: the reference price dominates both directional prices.

## Notes (not findings)
* DN 61-D art. 8 n.º 1 c) ("colecções ou marcas próprias") states no percentage, unlike a), b), d);
  it is modelled as an input rate bounded only by the overall 10 % ceiling of n.º 1.
* DN 61-D art. 3 n.º 2 d) (support ≤ 60 000 contos cumulatively) and art. 7 n.º 2 (60 000 contos
  cumulative ceiling per promoter) say the same thing; whether the majoração may exceed that ceiling
  is not stated; here the ceiling applies to the whole incentive.
* DN 61-D art. 3 n.º 1 b) is "(Eliminada;)" in the DB text.
* Despacho 10375/2024 art. 6: if the Diretor is absent and the two vogais split 1–1 the motion fails;
  the text gives the casting vote only to the Diretor. Not claimed as a finding (no deadlock: the
  motion simply does not pass).
* DN 56/1998 expired on 1999-12-31 by its own art. 5; formalized as a date window.

## Left out
* Organisational articles (competences, structure, mission) of DRR 8/2021/A, 16/2021/A, 9/2022/A,
  1/2025/A: triaged in `results/triage/Varios_2067.jsonl`.
* Despacho 10375/2024 art. 4 n.º 3–4 and art. 6 n.º 7–9 (minutes procedure), DRR 16/2021/A art. 6
  n.º 1 (automatic transfer without formalities): nothing to compute.

## Findings
None.
-/

namespace Law.Acts.Varios.P2067

open Law

/-! ## DRR 16/2021/A -/

/-- Source: DRR 16/2021/A [decreto] art. 6 n.º 2 (vigor 1900-01-01). Archives, software and databases are
transferred "no prazo de 90 dias a partir da entrada em vigor"; the entry-into-force date is a parameter. -/
def archivesTransferDeadline (entryIntoForce : Date) : Date := entryIntoForce.addDays 90

/-- Source: DRR 16/2021/A [decreto] art. 6 n.º 2 (vigor 1900-01-01). The transfer is on time iff it is
done no later than the 90th day after entry into force. -/
def archivesOnTime (entryIntoForce done : Date) : Bool :=
  decide (done ≤ archivesTransferDeadline entryIntoForce)

/-- Source: DRR 16/2021/A [anexo] art. 31 n.º 1 (vigor 1900-01-01). One delegate "por cada autarquia",
in every concelho of the Region "à exceção daquele em que se situa a sede da IRACA". -/
def delegateCount (concelhos : Nat) : Nat := concelhos - 1

/-- Source: DRR 16/2021/A [anexo] art. 31 n.º 1 d) (vigor 1900-01-01). The report on month `(y, m)` must be
sent "nos primeiros cinco dias de cada mês", i.e. on days 1–5 of the following month. -/
def monthlyReportOnTime (y m : Nat) (sent : Date) : Bool :=
  let (ny, nm) := if m = 12 then (y + 1, 1) else (y, m + 1)
  sent.y == ny && sent.m == nm && 1 ≤ sent.d && sent.d ≤ 5

/-- Source: DRR 16/2021/A [anexo] art. 31 n.º 1 b) (vigor 1900-01-01). The delegate may register promoters
and grant performance licences only "mediante delegação do inspetor regional" and only in his municipality. -/
def delegateMayLicense (delegated inOwnMunicipality : Bool) : Bool := delegated && inOwnMunicipality

/-- A report sent on the 6th is late, whatever the month. -/
theorem report_day6_late (y m : Nat) (s : Date) (h : s.d = 6) : monthlyReportOnTime y m s = false := by
  simp [monthlyReportOnTime, h]

/-! ## Despacho 10375/2024 (SASUP) -/

/-- Source: Despacho 10375/2024 [decreto] art. 4 n.º 1 (vigor 1900-01-01). Conselho de Ação Social:
Reitor, Diretor and two student-association representatives. -/
def casMembers : Nat := 1 + 1 + 2

/-- Source: Despacho 10375/2024 [decreto] art. 4 n.º 2 (vigor 1900-01-01). Convocation at least 5 working
days ahead, reducible "até dois dias úteis" for "alegada urgência, devidamente fundamentada". -/
def casMinNotice (urgencyAlleged justified : Bool) : Nat :=
  if urgencyAlleged && justified then 2 else 5

/-- Source: Despacho 10375/2024 [decreto] art. 4 n.º 2 (vigor 1900-01-01). Validity of the convocation
given its notice in working days. -/
def casNoticeOk (workingDays : Nat) (urgencyAlleged justified : Bool) : Bool :=
  casMinNotice urgencyAlleged justified ≤ workingDays

theorem casNotice_min (w : Nat) (u j : Bool) (h : casNoticeOk w u j = true) : 2 ≤ w := by
  cases u <;> cases j <;> simp [casNoticeOk, casMinNotice] at h <;> omega

theorem casNotice_urgency_needs_justification (w : Nat) (h : w < 5) :
    casNoticeOk w true false = false := by
  simp [casNoticeOk, casMinNotice]; omega

/-- A Conselho Executivo meeting. -/
structure ExecMeeting where
  directorPresent : Bool
  subdirectorPresent : Bool
  vogaisPresent : Nat      -- 0..2
  deriving Repr

/-- Source: Despacho 10375/2024 [decreto] art. 6 n.º 1 (vigor 1900-01-01). Diretor + two vogais. -/
def execMembers : Nat := 3

def membersPresent (m : ExecMeeting) : Nat := (if m.directorPresent then 1 else 0) + m.vogaisPresent

/-- Source: Despacho 10375/2024 [decreto] art. 6 n.º 5 (vigor 1900-01-01). No deliberation "sem a presença
na reunião da maioria dos seus membros e sem o Diretor ou, na sua ausência, sem o Subdiretor". -/
def execQuorum (m : ExecMeeting) : Bool :=
  m.vogaisPresent ≤ 2 && 2 * membersPresent m > execMembers &&
  (m.directorPresent || m.subdirectorPresent)

/-- Source: Despacho 10375/2024 [decreto] art. 6 n.º 6 (vigor 1900-01-01). Simple majority of members
present, with the Diretor's casting vote on a tie. -/
def execPasses (m : ExecMeeting) (yes no : Nat) (directorVotesYes : Bool) : Bool :=
  execQuorum m && (no < yes || (yes == no && m.directorPresent && directorVotesYes))

/-- Source: Despacho 10375/2024 [decreto] art. 6 n.º 4 (vigor 1900-01-01). "a maioria dos Vogais" (of two)
may propose a meeting. -/
def vogalProposal (proposing : Nat) : Bool := 2 * proposing > 2

theorem vogalProposal_needs_both (k : Nat) (h : vogalProposal k = true) : 2 ≤ k := by
  unfold vogalProposal at h
  have := of_decide_eq_true h
  omega

theorem exec_quorum_without_director (m : ExecMeeting) (hd : m.directorPresent = false)
    (h : execQuorum m = true) : m.vogaisPresent = 2 ∧ m.subdirectorPresent = true := by
  obtain ⟨dp, sp, v⟩ := m
  simp only at hd; subst hd
  cases sp <;> simp [execQuorum, membersPresent, execMembers] at h ⊢ <;> omega

theorem exec_tie_without_director_fails (m : ExecMeeting) (hd : m.directorPresent = false) (b : Bool) :
    execPasses m 1 1 b = false := by
  simp [execPasses, hd]

/-! ## DN 61-D/1995 (IMIT) — promoter -/

/-- Promoter data (amounts in contos). -/
structure Promoter where
  legallyConstituted : Bool
  equity : Int
  shareholderLoans : Int
  netAssets : Int
  organisedAccounts : Bool
  controlSystems : Bool
  contributionsRegular : Bool
  industrialRegistered : Bool
  commitsToRegisterIn20WD : Bool
  unitsLicensed : Bool
  commitsToLicense : Bool
  -- post-project
  selfSustainable : Bool
  postEquity : Int
  postNetAssets : Int
  investmentEquityFinanced : Int
  investment : Int
  adequateWorkingCapital : Bool
  adequateStructure : Bool
  priorSupport : Int
  -- art. 3 n.º 3
  workingDaysSinceConstitution : Nat
  registrationRequested : Bool

/-- Source: DN 61-D/1995 [corpo] art. 3 n.º 1 (vigor 1999-11-28). Pre-project conditions; c) cover of net
assets by equity plus shareholder loans "superior a 20%" (strict). -/
def preProject (p : Promoter) : Bool :=
  p.legallyConstituted && 100 * (p.equity + p.shareholderLoans) > 20 * p.netAssets &&
  p.organisedAccounts && p.controlSystems && p.contributionsRegular &&
  (p.industrialRegistered || p.commitsToRegisterIn20WD) && (p.unitsLicensed || p.commitsToLicense)

/-- Source: DN 61-D/1995 [corpo] art. 3 n.º 2 (vigor 1999-11-28). Post-project conditions: equity cover
> 30 % or equity financing of the investment > 35 %, adequate working capital, structure, and cumulative
support not "em mais de 60000 contos". -/
def postProject (p : Promoter) : Bool :=
  p.selfSustainable &&
  (100 * p.postEquity > 30 * p.postNetAssets || 100 * p.investmentEquityFinanced > 35 * p.investment) &&
  p.adequateWorkingCapital && p.adequateStructure && p.priorSupport ≤ 60000

/-- Source: DN 61-D/1995 [corpo] art. 3 n.º 3 (vigor 1999-11-28). Companies constituted in the 60 working
days before the application need only n.º 2 a) and proof that registration was requested (other conditions
proved later). -/
def promoterEligibleNow (p : Promoter) : Bool :=
  if p.workingDaysSinceConstitution ≤ 60 then p.selfSustainable && p.registrationRequested
  else preProject p && postProject p

/-! ## DN 61-D/1995 — project -/

structure Project where
  startedBeforeApplication : Bool
  exceptionRegulationN19N20 : Bool   -- art. 4 n.º 2 a)
  hasDiagnosis : Bool
  fitsObjectives : Bool
  fundingSecured : Bool
  fixedCapital : Int                 -- contos

/-- An advance paid on one piece of equipment before the application. -/
structure Advance where
  equipmentCost : Int
  advance : Int
  workingDaysBeforeApplication : Nat

/-- Source: DN 61-D/1995 [corpo] art. 4 n.º 2 c) (vigor 1900-01-01). Advances "para 50% do custo de cada
equipamento", in total ≤ 25 % of the global equipment cost, documented in the 60 working days before. -/
def advancesExcepted (globalEquipmentCost : Int) (as : List Advance) : Bool :=
  as.all (fun a => 100 * a.advance ≤ 50 * a.equipmentCost && a.workingDaysBeforeApplication ≤ 60) &&
  100 * (as.map (·.advance)).foldl (· + ·) 0 ≤ 25 * globalEquipmentCost

/-- Source: DN 61-D/1995 [corpo] art. 4 n.º 2 b) (vigor 1900-01-01). Studies concluded "há menos de 60
dias" before the application do not count as an early start. -/
def studyExcepted (daysBeforeApplication : Nat) : Bool := daysBeforeApplication < 60

/-- Source: DN 61-D/1995 [corpo] art. 4 n.º 1 (vigor 1900-01-01). Project conditions; e) minimum fixed
capital investment of 10 000 contos. `startedOnlyByExceptions` says every pre-application act is one of
the n.º 2 exceptions. -/
def projectEligible (p : Project) (startedOnlyByExceptions : Bool) : Bool :=
  (!p.startedBeforeApplication || startedOnlyByExceptions || p.exceptionRegulationN19N20) &&
  p.hasDiagnosis && p.fitsObjectives && p.fundingSecured && 10000 ≤ p.fixedCapital

/-! ## DN 61-D/1995 — relevant applications and incentive -/

inductive Item where
  | studies (cost : Int)
  | software (cost : Int)
  | automation (cost : Int) (equipmentAgeMonths : Nat)
  | innovativeEquipment (cost : Int)
  | quality (cost : Int)
  | energyEnvironment (cost : Int)
  | adaptation (cost : Int) (increasesCoveredArea : Bool)
  | handling (cost : Int)

/-- Source: DN 61-D/1995 [corpo] art. 6 n.º 1 e n.º 3 (vigor 1900-01-01). Non-study eligible cost of an
item: automation only of equipment held "há mais de dois anos"; adaptation only without increase of
covered area. -/
def itemOther : Item → Int
  | .studies _ => 0
  | .software c | .innovativeEquipment c | .quality c | .energyEnvironment c | .handling c => c
  | .automation c age => if 24 < age then c else 0
  | .adaptation c inc => if inc then 0 else c

def itemStudies : Item → Int
  | .studies c => c
  | _ => 0

def sumInt (l : List Int) : Int := l.foldl (· + ·) 0

/-- Source: DN 61-D/1995 [corpo] art. 6 n.º 1 a) (vigor 1900-01-01). Relevant applications; studies and
technical assistance count "até ao valor de 2000 contos". -/
def relevantApplications (items : List Item) : Int :=
  min (sumInt (items.map itemStudies)) 2000 + sumInt (items.map itemOther)

/-- Source: DN 61-D/1995 [corpo] art. 7 n.º 2 (vigor 1999-11-28). 50 % of relevant applications, up to a
cumulative 60 000 contos per promoter (exact; the 50 % is kept as `relevant / 2` in rationals via `2 * inc`). -/
def incentiveOk (inc relevant prior totalInvestment : Int) : Bool :=
  2 * inc ≤ relevant && prior + inc ≤ 60000 && 3 * inc ≤ 2 * totalInvestment

/-- Source: DN 61-D/1995 [corpo] art. 7 n.º 1-3 (vigor 1999-11-28). Largest whole-conto incentive:
min of 50 % of relevant applications, the remaining cumulative ceiling, and two thirds of total cost. -/
def maxIncentive (relevant prior totalInvestment : Int) : Int :=
  min (min (relevant / 2) (60000 - prior)) ((2 * totalInvestment) / 3)

theorem incentive_le_cap (r prior t : Int) : prior + maxIncentive r prior t ≤ 60000 := by
  unfold maxIncentive; omega

/-- With relevant applications not above the total investment cost, the base 50 % rate never reaches the
two-thirds ceiling of art. 7 n.º 3 (strictly below unless the cost is 0). -/
theorem base_below_twoThirds (r t : Int) (h0 : 0 ≤ r) (h : r ≤ t) : 3 * (r / 2) ≤ 2 * t := by
  omega

/-- Source: DN 61-D/1995 [corpo] art. 8 n.º 1 (vigor 1900-01-01). Majoração in percentage points:
a) IPQ certification 5, b) total quality 5, c) own collections/brands (rate given by the decision), d)
technological assistance up to 10; total "até ao limite máximo de 10%". -/
def majoracaoN1 (certified totalQuality : Bool) (rateC rateD : Nat) : Nat :=
  min 10 ((if certified then 5 else 0) + (if totalQuality then 5 else 0) + rateC + min rateD 10)

/-- Source: DN 61-D/1995 [corpo] art. 8 n.º 1 (vigor 1900-01-01). The incentive attributable to these
components may not exceed 80 % of the corresponding investment expenses. -/
def componentsOk (componentIncentive componentExpenses : Int) : Bool :=
  100 * componentIncentive ≤ 80 * componentExpenses

/-- Source: DN 61-D/1995 [corpo] art. 8 n.º 2 (vigor 1900-01-01). +15 for projects in concelhos
"profundamente afectados por transformações industriais" (list by despacho conjunto: input). -/
def majoracaoN2 (affectedConcelho : Bool) : Nat := if affectedConcelho then 15 else 0

theorem majoracao_n1_le_10 (a b : Bool) (c d : Nat) : majoracaoN1 a b c d ≤ 10 := by
  unfold majoracaoN1; omega

/-- Reading A: majoração in percentage points added to the 50 % rate (art. 7 n.º 2). -/
def ratePP (n1 : Nat) (affected : Bool) : Nat := 50 + n1 + majoracaoN2 affected

/-- Reading B: majoração as relative uplift of the incentive; rate in units of 1/10000 (50 % = 5000). -/
def rateRelX10000 (n1 : Nat) (affected : Bool) : Nat := 50 * (100 + n1) * (100 + majoracaoN2 affected) / 100

/-- Reading A: at the top majoração (10 + 15) the rate is 75 %, above two thirds, so art. 7 n.º 3 binds
when relevant applications equal the total cost. -/
theorem twoThirds_binds_pp : 3 * ratePP 10 true > 2 * 100 := by decide

/-- Reading B: even at the top majoração the rate is 63,25 % < 2/3; art. 7 n.º 3 never binds. -/
theorem twoThirds_never_binds_rel (a b : Bool) (c d : Nat) (af : Bool) :
    3 * rateRelX10000 (majoracaoN1 a b c d) af < 2 * 10000 := by
  have h := majoracao_n1_le_10 a b c d
  unfold rateRelX10000 majoracaoN2
  cases af <;> simp
  · have : 50 * (100 + majoracaoN1 a b c d) * 100 ≤ 50 * 110 * 100 := by
      apply Nat.mul_le_mul_right; omega
    have : 50 * (100 + majoracaoN1 a b c d) * 100 / 100 ≤ 5500 := by omega
    omega
  · have : 50 * (100 + majoracaoN1 a b c d) * 115 ≤ 50 * 110 * 115 := by
      apply Nat.mul_le_mul_right; omega
    have : 50 * (100 + majoracaoN1 a b c d) * 115 / 100 ≤ 6325 := by omega
    omega

/-- Source: DN 61-D/1995 [corpo] art. 9 (vigor 1900-01-01). IAPMEI opinion within 40 working days of the
application. -/
def appraisalOnTime (workingDaysElapsed : Nat) : Bool := workingDaysElapsed ≤ 40

/-! ## DN 56/1998 -/

/-- Source: DN 56/1998 [decreto] art. 5 (vigor 1900-01-01). In force "desde o dia imediato ao da sua
publicação" (DR of 1998-08-18) "até 31 de Dezembro de 1999". -/
def dn56InForce (d : Date) : Bool := decide (Date.mk 1998 8 19 ≤ d) && decide (d ≤ Date.mk 1999 12 31)

theorem dn56_expired_at_snapshot : dn56InForce snapshot = false := by decide

/-! ## Diretiva ERSE 20/2024 -/

def earlier (a b : Date) : Date := if a ≤ b then a else b

/-- Last day of the month of the earlier start of 15-minute trading (day-ahead or intraday). -/
def settlementCutoff (dayAheadStart intradayStart : Date) : Date :=
  let s := earlier dayAheadStart intradayStart
  ⟨s.y, s.m, Date.daysInMonth s.y s.m⟩

/-- Source: Diretiva 20/2024 [corpo] art. 2 (vigor 1900-01-01). Imbalance-settlement period in minutes:
60 until the last day of the month of the first start of 15-minute trading ("conforme a condição que se
verifique em primeiro lugar"), 15 afterwards. -/
def settlementPeriod (dayAheadStart intradayStart d : Date) : Nat :=
  if d ≤ settlementCutoff dayAheadStart intradayStart then 60 else 15

/-- Any day in the same month as the first 15-minute market start still has 60-minute settlement. -/
theorem settlement_60_through_start_month (a b d : Date)
    (hy : d.y = (earlier a b).y) (hm : d.m = (earlier a b).m)
    (hd : d.d ≤ Date.daysInMonth d.y d.m) :
    settlementPeriod a b d = 60 := by
  unfold settlementPeriod settlementCutoff
  have : d ≤ (⟨(earlier a b).y, (earlier a b).m, Date.daysInMonth (earlier a b).y (earlier a b).m⟩ : Date) := by
    show d.key ≤ _
    simp only [Date.key]; rw [← hy, ← hm]; omega
  simp [this]

theorem settlement_antitone (a b d e : Date) (h : d ≤ e) :
    settlementPeriod a b e ≤ settlementPeriod a b d := by
  unfold settlementPeriod
  by_cases he : e ≤ settlementCutoff a b
  · have hd : d ≤ settlementCutoff a b := by
      show d.key ≤ (settlementCutoff a b).key
      have h1 : d.key ≤ e.key := h
      have h2 : e.key ≤ (settlementCutoff a b).key := he
      omega
    simp [he, hd]
  · simp only [he, if_false]; split <;> omega

/-- Source: Diretiva 20/2024 [corpo] art. 3 n.º 1 (vigor 1900-01-01). When Spain contracts upward and
downward secondary band separately, the reference price in each 15-minute period is the maximum of the two. -/
def refPrice (separateContracting : Bool) (single up down : Int) : Int :=
  if separateContracting then max up down else single

theorem refPrice_ge (up down s : Int) : up ≤ refPrice true s up down ∧ down ≤ refPrice true s up down := by
  simp only [refPrice, if_true]
  exact ⟨Int.le_max_left _ _, Int.le_max_right _ _⟩

end Law.Acts.Varios.P2067
