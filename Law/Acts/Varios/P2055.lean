import Law.Common
import Law.Prazos.Counting

/-!
# Varios 2055: agricultural and forestry aid regulations (Portarias 1109-A/2000, 1093/2000, 94/2010),
# Maritime Police course, Army promotion boards, teachers' accumulation of functions, electronic criminal
# record certificate, IASFA health cover abroad, bivalve-catch interdiction aid, road-concession uniforms

## Articles formalized
* Portaria 1109-A/2000 [anexo] art. 9 (aid = 100 % of the eligible expense for registration in herdbooks of
  autochthonous breeds, 70 % for the other actions; expense capped by the annual despacho) and art. 10 (annual
  contract within 30 days of notification of approval; payment under the contract).
* Portaria 1093/2000 [anexo] art. 10 (65 % non-refundable, +10 % increase, 125 000 EUR ceiling per beneficiary except
  action g) of art. 4), art. 13 (decision by 30 November, cut-off 60 days earlier, refusals, priority order by domain
  then by proponent), art. 14 (contract within 30 days of approval; optional guarantee), art. 16 (start within six
  months of the contract, conclusion within the contract term, extension by IFADAP).
* Portaria 442/2002 art. 4 (CPSPM at most six months), art. 6 (interruption at one tenth of the working days;
  readmission to the next course), art. 11 (failure thresholds 10 / 8 / 10 valores).
* Portaria 1246/2002 [anexo] art. 20 n.º 1 d) (CASE bonus of at most 0,5 valores, once).
* Portaria 1518/2004 art. 6 (course starts in 2004-2005, one curricular year per lective year).
* Portaria 814/2005 art. 3 (cumulative conditions a)-e); 10 h/week and 6 consecutive; 150 h/year training option;
  4 h/week at IEFP centres).
* Portaria 170/2007 art. 7 (electronic negative certificate valid three months, only for its procedure).
* Portaria 1395/2007 art. 3 (100 % / 80 % health care; prior authorization and ADM caps; recognition for
  non-military hospitals; n.º 4 upgrade) and art. 4 (medicines 100 % / 80 % with prescription and label).
* Portaria 1143/2008 [anexo] art. 3 (eligibility), art. 4 (30 eligible days per calendar year from the interdiction
  start), art. 6 (25-day application window from day 30; transitional 45-day window; 10-day reply or archive;
  closure 31-12-2013), art. 7 (decision within 25 days, suspended during requests; notification within 10 days;
  two regional groups), art. 8 (payment within 20 days of the contract).
* Portaria 541/2010 art. 4 (submission of uniforms and vehicles within 30 days of entry into force).
* Portaria 94/2010 [anexo] art. 10 (non-refundable; FEADER at most 75 %) and art. 13 (IFAP sends the contract within
  10 business days; 20 business days to return it, else the right lapses).

## Modelling choices and readings
* Day counts are absolute day numbers (`Nat`, as `Date.toDays`); "dias úteis" use `Law.Prazos.addC` over a
  business-day predicate `biz`. Month periods use `addMonths` (day clamped to the target month's length).
* Rates in milli-percent (`Rate`), money in cents; `Cents × Rate` kept exact (units of 10⁻⁵ cent).
* Portaria 1093/2000 art. 10 n.º 2 "majoradas em 10 %": percentage points (75 %) or relative (71,5 %); both encoded,
  `majoracao_readings_differ`. The despacho fixes the conditions, so this is a note, not a finding.
* Portaria 1093/2000 art. 13 n.º 2: "até 60 dias antes do termo do período de decisão" read as submitted on or
  before 30 November minus 60 days (1 October, `cutoff_2001`); later ones fall to the next period.
* Portaria 442/2002 art. 6 n.º 1 "durante um décimo dos dias úteis" read as a threshold: absences reaching at least
  one tenth of the course's working days. Grades in tenths of a valor.
* Portaria 1246/2002 art. 20: bonus in hundredths of a valor, non-negative ("adicionar"); at most one bonus.
* Portaria 814/2005 art. 3 n.º 2: whether the a) and b) 10-hour limits are separate or a single combined limit is
  not said (`combined` flag; `separate_caps_allow_more`). Note: the b) category ("ensino não superior") contains
  the a) category, so the split is redundant on the combined reading.
* Portaria 1395/2007 art. 3 n.º 2 "comparticipadas em 80 %, até aos limites máximos": the ADM table limit is read as
  a ceiling on the reimbursement. n.º 3 applies to any non-military hospital, including the host country's state
  hospital named in n.º 1 (`stateHospital_needs_recognition`): read as an added condition, not a contradiction.
* Portaria 1143/2008 art. 6 n.º 1: day 30 of the interdiction is the first of the 25 days (window
  `[s+29, s+53]`); the year of "15 de Julho" is read as 2008, the year of the Portaria; the entry into force is a
  parameter (not given in the article).

## Findings
* `literal_never_defers`, `n4_needs_deferral` (depends on the reading): by Portaria 1093/2000
  art. 13 n.º 3, «São recusadas as candidaturas que não reúnam as condições estabelecidas neste
  Regulamento e as que não tenham cobertura orçamental assegurada»; by n.º 4, those «que não sejam
  aprovadas por insuficiência orçamental em três períodos de decisão consecutivos». If «cobertura
  orçamental» and «insuficiência orçamental» are the same shortfall, n.º 3 refuses at once every
  candidature without funds, none is carried over, and n.º 4 can never apply. If n.º 4 is the
  special rule, so that a lack of funds defers the candidature and only the third period refuses it,
  and n.º 3 is for those definitively without cover, the defect disappears (`outcomeHarmonized`). No
  paragraph says which. This is an old aid regime, read in the wording of Portaria 866/2001, whose
  own text is not in the DB.

## Notes (not findings)
* Portaria 1143/2008 art. 6 n.º 1 transitional window (45 days after entry into force) displaces the general one and
  ends earlier for interdictions that started in the last days before entry into force (`exception_can_end_earlier`).
  Spent rule (2008), so a note only.
* Portaria 541/2010 art. 4 and Portaria 1143/2008 art. 6 n.º 3 are one-off / dated obligations; formalized anyway.

## Left out
Competences (Ministro, IFADAP, IFAP, Gestor, conselho pedagógico, CEME), the CASE tasks other than the bonus
(art. 20 n.º 1 a)-c), e), f), n.os 2-3: organisational / judgment), the content of contracts, and the amounts fixed
by despacho (parameters).
-/

namespace Law.Acts.Varios.P2055

open Law Law.Prazos

/-! ## Helpers -/

/-- Add `k` calendar months; the day is clamped to the length of the target month. -/
def addMonths (t : Date) (k : Nat) : Date :=
  let m0 := t.m - 1 + k
  let y := t.y + m0 / 12
  let m := m0 % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-- 100 % in milli-percent. -/
def full : Rate := 100000

/-! ## Portaria 1109-A/2000 -/

/-- Actions of the 1109-A/2000 regulation, for the aid rate. -/
inductive Action1109 | herdbookAutochthonous | other
  deriving DecidableEq, Repr

/-- Source: Portaria 1109-A/2000 [anexo] art. 9 n.º 2 (vigor 2000-12-02). 100 % for herdbook / zootechnical
registration of autochthonous breeds, 70 % for the other actions. -/
def rate1109 : Action1109 → Rate
  | .herdbookAutochthonous => 100000
  | .other => 70000

/-- Source: Portaria 1109-A/2000 [anexo] art. 9 n.º 1-3 (vigor 2000-12-02). Reimbursement of the eligible cost,
the eligible expense being capped by the annual despacho maximum `cap`; result in 10⁻⁵ cent. -/
def aid1109 (a : Action1109) (expense cap : Cents) : Int :=
  scaled (min expense cap) (rate1109 a)

theorem aid1109_le_expense (a : Action1109) (e cap : Cents) (he : 0 ≤ e) (hc : 0 ≤ cap) :
    aid1109 a e cap ≤ e * full := by
  unfold Cents at *
  unfold aid1109 scaled full
  have h1 : min e cap ≤ e := Int.min_le_left _ _
  have h0 : 0 ≤ min e cap := by omega
  cases a <;> simp only [rate1109] <;> omega

/-- Source: Portaria 1109-A/2000 [anexo] art. 10 n.º 1-2 (vigor 1900-01-01). The annual contract with IFADAP must
be concluded within 30 days of the notification of approval; payment then follows the contract clauses. -/
def contractInTime1109 (notifiedApproval contractDay : Nat) : Bool :=
  notifiedApproval ≤ contractDay && contractDay ≤ notifiedApproval + 30

/-! ## Portaria 1093/2000 -/

/-- Readings of "majoradas em 10 %". -/
inductive Majoracao | none | points | relative
  deriving DecidableEq, Repr

/-- Source: Portaria 1093/2000 [anexo] art. 10 n.º 1-2 (vigor 2003-09-11). 65 % base rate; the 10 % increase read
as 10 percentage points or as 10 % of the rate. -/
def rate1093 : Majoracao → Rate
  | .none => 65000
  | .points => 75000
  | .relative => 65000 * 110 / 100

/-- Source: Portaria 1093/2000 [anexo] art. 10 n.º 3 (vigor 2003-09-11). Ceiling of 125 000 EUR per beneficiary. -/
def cap1093 : Cents := 12500000

/-- Source: Portaria 1093/2000 [anexo] art. 10 n.º 1-3 (vigor 2003-09-11). Aid (10⁻⁵ cent): rate × eligible expense,
capped at 125 000 EUR unless the project is the action of art. 4 g). -/
def aid1093 (m : Majoracao) (expense : Cents) (actionG : Bool) : Int :=
  let raw := scaled expense (rate1093 m)
  if actionG then raw else min raw (cap1093 * full)

theorem majoracao_readings_differ (e : Cents) (h : 0 < e) :
    aid1093 .relative e true < aid1093 .points e true := by
  unfold Cents at *; simp only [aid1093, scaled, rate1093, if_true]; omega

/-- The ceiling binds from 192 307,70 EUR of eligible expense (base rate). -/
theorem cap1093_binds (e : Cents) (h : 19230770 ≤ e) : aid1093 .none e false = cap1093 * full := by
  unfold Cents at *; simp only [aid1093, scaled, rate1093, cap1093, full]; simp; omega

/-- Source: Portaria 1093/2000 [anexo] art. 13 n.º 2 (vigor 2001-08-01). Decision deadline of year `y`: 30 November. -/
def decisionDay (y : Nat) : Nat := (Date.toDays ⟨y, 11, 30⟩)

/-- Source: Portaria 1093/2000 [anexo] art. 13 n.º 2 (vigor 2001-08-01). A candidature is decided in year `y`'s
period iff submitted at least 60 days before 30 November. -/
def decidedInPeriod (y submitted : Nat) : Bool := submitted + 60 ≤ decisionDay y

theorem cutoff_2001 : decidedInPeriod 2001 (Date.toDays ⟨2001, 10, 1⟩) = true ∧
    decidedInPeriod 2001 (Date.toDays ⟨2001, 10, 2⟩) = false := by decide

/-- Inputs for one decision period. -/
structure Cand1093 where
  meetsConditions : Bool
  budgetCovered : Bool
  /-- consecutive previous periods in which it was not approved for budget insufficiency -/
  priorBudgetFailures : Nat

inductive Outcome | approved | refused | deferred
  deriving DecidableEq, Repr

/-- Source: Portaria 1093/2000 [anexo] art. 13 n.º 3 (vigor 2001-08-01). Literal reading: refused if conditions
are not met or there is no budget cover. -/
def outcomeLiteral (c : Cand1093) : Outcome :=
  if !c.meetsConditions || !c.budgetCovered then .refused else .approved

/-- Source: Portaria 1093/2000 [anexo] art. 13 n.º 3-4 (vigor 2001-08-01). Harmonized reading: lack of budget
cover defers the candidature to the next period, and refusal comes at the third consecutive such period. -/
def outcomeHarmonized (c : Cand1093) : Outcome :=
  if !c.meetsConditions then .refused
  else if c.budgetCovered then .approved
  else if c.priorBudgetFailures + 1 ≥ 3 then .refused
  else .deferred

/-- Finding (depends on the reading): if n.º 3 covers every budget shortfall, no candidature is ever
deferred. There is no defect if n.º 4 is the special rule for the lack of funds. -/
theorem literal_never_defers (c : Cand1093) : outcomeLiteral c ≠ .deferred := by
  unfold outcomeLiteral; split <;> simp

/-- Finding (depends on the reading, as the previous one): n.º 4 has effect only through deferrals.
A first-period shortfall is refused under n.º 3 alone and deferred if n.º 4 is the special rule. -/
theorem n4_needs_deferral :
    outcomeLiteral ⟨true, false, 0⟩ = .refused ∧ outcomeHarmonized ⟨true, false, 0⟩ = .deferred := by decide

/-- Source: Portaria 1093/2000 [anexo] art. 13 n.º 5 (vigor 2001-08-01). Domains in decreasing priority a)-d). -/
inductive Domain | promotion | origin | marketing | awareness
  deriving DecidableEq, Repr

/-- Source: Portaria 1093/2000 [anexo] art. 13 n.º 6 (vigor 2001-08-01). Proponents in decreasing priority a)-d). -/
inductive Proponent | producerOrg | interprofessional | techCentre | other
  deriving DecidableEq, Repr

def Domain.rank : Domain → Nat
  | .promotion => 0 | .origin => 1 | .marketing => 2 | .awareness => 3

def Proponent.rank : Proponent → Nat
  | .producerOrg => 0 | .interprofessional => 1 | .techCentre => 2 | .other => 3

/-- Source: Portaria 1093/2000 [anexo] art. 13 n.º 5-6 (vigor 2001-08-01). Project `p` has priority over `q`:
domain first, proponent within the same domain. -/
def prior (p q : Domain × Proponent) : Bool :=
  p.1.rank < q.1.rank || (p.1.rank == q.1.rank && p.2.rank < q.2.rank)

theorem domain_dominates : prior (.promotion, .other) (.origin, .producerOrg) = true := by decide

/-- Source: Portaria 1093/2000 [anexo] art. 14 n.º 1-2 (vigor 1900-01-01). Contract with IFADAP within 30 days of
the approval decision; a guarantee may be demanded (`guaranteeDemanded`) and must then be given. -/
def contractOk1093 (approval contractDay : Nat) (guaranteeDemanded guaranteeGiven : Bool) : Bool :=
  approval ≤ contractDay && contractDay ≤ approval + 30 && (!guaranteeDemanded || guaranteeGiven)

/-- Source: Portaria 1093/2000 [anexo] art. 16 n.º 1-2 (vigor 1900-01-01). Material execution starts within six
months of the contract and ends by the contract term; IFADAP may extend either in exceptional justified cases
(the extended dates replace the original ones). -/
def executionOk (contract start finish contractTerm : Date) (startExt finishExt : Option Date) : Bool :=
  decide (start ≤ (startExt.getD (addMonths contract 6))) &&
  decide (finish ≤ (finishExt.getD contractTerm))

/-! ## Portaria 442/2002 (CPSPM) -/

/-- Source: Portaria 442/2002 [decreto] art. 4 (vigor 2022-01-21). The course may not exceed six months. -/
def durationOk (start finish : Date) : Bool := decide (finish ≤ addMonths start 6)

/-- Source: Portaria 442/2002 [decreto] art. 6 n.º 1 (vigor 1900-01-01). Interruption: qualifying absences
(illness, accident in service, other relevant situation) reaching one tenth of the course's working days, and the
pedagogical council concluding that they impede normal progress. -/
def mayInterrupt (qualifyingCause councilImpeding : Bool) (absenceDays courseWorkdays : Nat) : Bool :=
  qualifyingCause && councilImpeding && decide (courseWorkdays ≤ 10 * absenceDays)

/-- Source: Portaria 442/2002 [decreto] art. 6 n.º 2 (vigor 1900-01-01). Admission to the next course without
tests or exams (except the medical inspection) for those who interrupted or did not attend for the same reasons. -/
def readmitted (interruptedOrAbsentSameReasons meetsAdmission favourableOpinion passesMedical : Bool) : Bool :=
  interruptedOrAbsentSameReasons && meetsAdmission && favourableOpinion && passesMedical

/-- A training area: its average (tenths of a valor) and the grades of its disciplines. -/
structure Area where
  avg : Nat
  disciplines : List Nat

/-- Source: Portaria 442/2002 [decreto] art. 11 (vigor 2022-01-21). Pass iff every area average ≥ 10, every
discipline ≥ 8 and the written individual work ≥ 10 (grades in tenths). -/
def passes (areas : List Area) (written : Nat) : Bool :=
  areas.all (fun a => decide (100 ≤ a.avg) && a.disciplines.all (fun g => decide (80 ≤ g))) &&
  decide (100 ≤ written)

theorem one_low_discipline_fails : passes [⟨180, [200, 200, 79]⟩] 200 = false := by decide

/-! ## Portaria 1246/2002 -/

/-- Source: Portaria 1246/2002 [anexo] art. 20 n.º 1 d) (vigor 1900-01-01). The CASE may add, once, at most
0,5 valores (50 hundredths) to the FAMME result. -/
def caseBonusOk (bonuses : List Nat) : Bool := bonuses.length ≤ 1 && bonuses.all (· ≤ 50)

def finalScore (famme : Nat) (bonuses : List Nat) : Nat := famme + bonuses.foldl (· + ·) 0

/-- A lead of more than 0,5 valores in the FAMME cannot be overturned by the CASE. -/
theorem lead_preserved (fa fb : Nat) (ba bb : List Nat) (_ha : caseBonusOk ba = true)
    (hb : caseBonusOk bb = true) (h : fb + 50 < fa) : finalScore fb bb < finalScore fa ba := by
  unfold caseBonusOk at *
  simp only [Bool.and_eq_true, decide_eq_true_eq, List.all_eq_true] at hb
  unfold finalScore
  match bb, hb with
  | [], _ => simp; omega
  | [x], ⟨_, h2⟩ =>
    have := h2 x (by simp)
    simp only [List.foldl]; simp at this; omega
  | _ :: _ :: _, ⟨h1, _⟩ => simp at h1

/-! ## Portaria 1518/2004 -/

/-- Source: Portaria 1518/2004 [decreto] art. 6 (vigor 1900-01-01). Curricular year `k ≥ 1` first runs in the
lective year beginning in `2004 + (k - 1)` (2004-2005 for the first year). -/
def firstLectiveYearStart (k : Nat) : Nat := 2004 + (k - 1)

/-! ## Portaria 814/2005 -/

/-- Source: Portaria 814/2005 [corpo] art. 3 n.º 1 a)-e) (vigor 2024-08-17). Cumulative conditions. -/
structure Cond814 where
  notIncompatible : Bool
  scheduleNotOverlapping : Bool
  noImpartialityRisk : Bool
  noPublicInterestHarm : Bool
  notAimedAtOwnSchoolPupils : Bool

def Cond814.ok (c : Cond814) : Bool :=
  c.notIncompatible && c.scheduleNotOverlapping && c.noImpartialityRisk && c.noPublicInterestHarm &&
  c.notAimedAtOwnSchoolPupils

/-- Teaching hours requested under n.º 2 a) and b), with the longest consecutive stretch. -/
structure Teaching814 where
  hoursA : Nat
  hoursB : Nat
  maxConsecutive : Nat

/-- Source: Portaria 814/2005 [corpo] art. 3 n.º 2 (vigor 2024-08-17). At most 10 weekly teaching hours and 6
consecutive; `combined` = one limit for a) and b) together, otherwise a separate limit for each. -/
def teachingOk (combined : Bool) (t : Teaching814) : Bool :=
  decide (t.maxConsecutive ≤ 6) &&
  (if combined then decide (t.hoursA + t.hoursB ≤ 10) else decide (t.hoursA ≤ 10) && decide (t.hoursB ≤ 10))

theorem separate_caps_allow_more :
    teachingOk false ⟨10, 10, 6⟩ = true ∧ teachingOk true ⟨10, 10, 6⟩ = false := by decide

/-- Source: Portaria 814/2005 [corpo] art. 3 n.º 1, n.º 3, n.º 5 (vigor 2024-08-17). Authorization: the n.º 1
conditions plus the applicable limit; training (only after express option) at most 150 hours a year; IEFP
centres at most 4 hours a week. -/
inductive Request814
  | teaching (t : Teaching814)
  | training (optedExpressly : Bool) (annualHours : Nat)
  | iefp (weeklyHours : Nat)

def authorizable (combined : Bool) (c : Cond814) : Request814 → Bool
  | .teaching t => c.ok && teachingOk combined t
  | .training opt h => c.ok && opt && decide (h ≤ 150)
  | .iefp h => c.ok && decide (h ≤ 4)

/-! ## Portaria 170/2007 -/

/-- Source: Portaria 170/2007 [corpo] art. 7 (vigor 1900-01-01). An immediately issued electronic negative
certificate is valid for three months, and only for the procedure that originated it. -/
def certValid (issued use : Date) (originProcedure useProcedure : Nat) : Bool :=
  decide (issued ≤ use) && decide (use ≤ addMonths issued 3) && originProcedure == useProcedure

/-! ## Portaria 1395/2007 -/

inductive Benef | titular | familiar
  deriving DecidableEq, Repr

/-- Source: Portaria 1395/2007 [corpo] art. 3 n.º 1 (vigor 1900-01-01). 100 % for titulares, 80 % for family. -/
def rateN1 : Benef → Rate
  | .titular => 100000
  | .familiar => 80000

/-- Facts of a health-care episode abroad. -/
structure Care where
  militaryOrStateHospital : Bool
  urgencyElsewhere : Bool
  nonMilitary : Bool
  impossibilityRecognized : Bool
  priorAuthorization : Bool
  n4Authorized : Bool

/-- Source: Portaria 1395/2007 [corpo] art. 3 n.º 1-4 (vigor 1900-01-01). Reimbursement (10⁻⁵ cent) of `expense`;
`admCap` is the ADM table ceiling for n.º 2 cases. -/
def careReimb (b : Benef) (c : Care) (expense admCap : Cents) : Int :=
  if c.militaryOrStateHospital || c.urgencyElsewhere then
    if c.nonMilitary && !c.impossibilityRecognized then 0 else scaled expense (rateN1 b)
  else if c.priorAuthorization then
    if c.n4Authorized then scaled expense (rateN1 b)
    else min (scaled expense 80000) (admCap * full)
  else 0

/-- n.º 3 reaches the host country's state hospital named in n.º 1: without recognition nothing is reimbursed. -/
theorem stateHospital_needs_recognition (b : Benef) (e cap : Cents) :
    careReimb b ⟨true, false, true, false, false, false⟩ e cap = 0 := by
  simp [careReimb]

/-- n.º 4 lifts a titular from 80 % to 100 %, and for family members only removes the ADM cap. -/
theorem n4_effect (e cap : Cents) (h : 0 < e) :
    careReimb .titular ⟨false, false, false, false, true, false⟩ e cap <
      careReimb .titular ⟨false, false, false, false, true, true⟩ e cap ∧
    careReimb .familiar ⟨false, false, false, false, true, true⟩ e cap = scaled e 80000 := by
  unfold Cents at *; simp only [careReimb, scaled, rateN1, full]; simp; omega

/-- Source: Portaria 1395/2007 [corpo] art. 4 n.º 1-2 (vigor 1900-01-01). Medicines: medical prescription and the
INN label attached to the prescription; 100 % titulares, 80 % family. -/
def medicineReimb (b : Benef) (prescription labelAttached : Bool) (price : Cents) : Int :=
  if prescription && labelAttached then scaled price (rateN1 b) else 0

/-! ## Portaria 1143/2008 -/

/-- Vessel facts at the interdiction. -/
structure Vessel where
  ganchorraLicensedAtStart : Bool
  ceasedForInterdiction : Bool
  /-- share (milli-percent) of the interdicted species in last month's catches -/
  interdictedShare : Rate
  totalInterdiction : Bool
  daysAtSeaLast12Months : Nat

/-- Source: Portaria 1143/2008 [anexo] art. 3 n.º 1 (vigor 1900-01-01). Specific conditions for the vessel:
interdiction of at least 30 consecutive days, ganchorra licence, cessation, ≥ 50 % share unless the interdiction
covers all bivalves, ≥ 50 days at sea in the last 12 months. -/
def vesselEligible (interdictionDays : Nat) (v : Vessel) : Bool :=
  decide (30 ≤ interdictionDays) && v.ganchorraLicensedAtStart && v.ceasedForInterdiction &&
  (v.totalInterdiction || decide (50000 ≤ v.interdictedShare)) && decide (50 ≤ v.daysAtSeaLast12Months)

/-- Source: Portaria 1143/2008 [anexo] art. 3 n.º 2 (vigor 1900-01-01). Fishermen: on the crew roll at the start
and for at least 30 days after it, registered in social security, no other professional activity. -/
def fishermanEligible (daysOnRollAfterStart : Nat) (onRollAtStart socialSecurity noOtherActivity : Bool) : Bool :=
  onRollAtStart && decide (30 ≤ daysOnRollAfterStart) && socialSecurity && noOtherActivity

/-- Source: Portaria 1143/2008 [anexo] art. 4 n.º 1-2 (vigor 1900-01-01). Eligible days: from the interdiction
start, at most 30 per calendar year (`usedThisYear` already supported). -/
def eligibleDays (interdictionDays usedThisYear : Nat) : Nat := min interdictionDays (30 - usedThisYear)

theorem eligible_first_is_30 (d : Nat) (v : Vessel) (h : vesselEligible d v = true) : eligibleDays d 0 = 30 := by
  unfold vesselEligible at h; simp at h; unfold eligibleDays; omega

/-- Source: Portaria 1143/2008 [anexo] art. 6 n.º 1, n.º 3 (vigor 2013-10-22). Last day to apply for an
interdiction starting on day `s`: 25 days counted from day 30 (`s + 29`), or 45 days after entry into force `e`
for interdictions started from 15 July 2008 until `e`; never after the closure (31-12-2013 unless the Gestor
fixes another date). -/
def applyDeadline (s e : Nat) (closure : Option Nat) : Nat :=
  let base := if Date.toDays ⟨2008, 7, 15⟩ ≤ s ∧ s < e then e + 45 else s + 29 + 24
  min base (closure.getD (Date.toDays ⟨2013, 12, 31⟩))

/-- Source: Portaria 1143/2008 [anexo] art. 6 n.º 1 (vigor 2013-10-22). First day of the ordinary window. -/
def applyOpens (s : Nat) : Nat := s + 29

/-- The transitional window ends earlier than the general one for an interdiction started the day before entry
into force. -/
theorem exception_can_end_earlier (e : Nat) (h : Date.toDays ⟨2008, 7, 16⟩ ≤ e)
    (hc : e + 60 ≤ Date.toDays ⟨2013, 12, 31⟩) :
    applyDeadline (e - 1) e none < (e - 1) + 29 + 24 := by
  have h0 : Date.toDays ⟨2008, 7, 15⟩ + 1 = Date.toDays ⟨2008, 7, 16⟩ := by decide
  unfold applyDeadline
  rw [if_pos (by omega)]; simp; omega

/-- Source: Portaria 1143/2008 [anexo] art. 6 n.º 2 (vigor 2013-10-22). Reply to a DRAP request within 10 days
unless another period is fixed; with no reply by then the file is archived. -/
def archived (requestDay : Nat) (fixedPeriod : Option Nat) (replyDay : Option Nat) (today : Nat) : Bool :=
  let dl := requestDay + fixedPeriod.getD 10
  match replyDay with
  | some r => decide (dl < r) && decide (dl < today)
  | none => decide (dl < today)

/-- Source: Portaria 1143/2008 [anexo] art. 7 n.º 2-3 (vigor 1900-01-01). Decision due 25 days after a complete
submission, the period being suspended for `suspended` days of requests; ranking in two groups (Lisbon / rest). -/
def decisionDue (submitted suspended : Nat) : Nat := submitted + 25 + suspended

inductive Group | lisboa | restoContinente
  deriving DecidableEq, Repr

def group (portInLisbonRegion : Bool) : Group := if portInLisbonRegion then .lisboa else .restoContinente

/-- Source: Portaria 1143/2008 [anexo] art. 7 n.º 4 (vigor 1900-01-01). IFAP notifies within 10 days of learning
of the final decision. -/
def notifyDue (learned : Nat) : Nat := learned + 10

/-- Source: Portaria 1143/2008 [anexo] art. 8 (vigor 1900-01-01). Payment by bank transfer within 20 days of the
contract. -/
def paymentDue (contract : Nat) : Nat := contract + 20

/-! ## Portaria 541/2010 -/

/-- Source: Portaria 541/2010 [decreto] art. 4 (vigor 1900-01-01). Concessionaires and subconcessionaires submit
the uniforms and vehicles already in use to the Minister within 30 days of entry into force `e`. -/
def uniformsSubmittedInTime (e submitted : Nat) : Bool := submitted ≤ e + 30

/-! ## Portaria 94/2010 -/

/-- Source: Portaria 94/2010 [anexo] art. 10 n.º 1-2 (vigor 1900-01-01). Non-refundable subsidy; the FEADER share
of an approved operation is at most 75 % of the public support base `base` (10⁻⁵ cent comparison). -/
def feaderOk (feader base : Cents) : Bool := decide (feader * full ≤ scaled base 75000)

/-- Source: Portaria 94/2010 [anexo] art. 13 n.º 2 (vigor 1900-01-01). IFAP sends the contract within 10 business
days of receiving the decision; the beneficiary returns it signed within 20 business days, else the right to
the contract lapses. -/
def sendDue (biz : Nat → Bool) (received : Nat) : Nat := addC biz received 10

def contractLapsed (biz : Nat → Bool) (sent returned : Nat) : Bool := decide (addC biz sent 20 < returned)

/-- If IFAP sends on time, the return deadline is at most 30 business days after receipt of the decision. -/
theorem return_within_30 (biz : Nat → Bool) (r s : Nat) (hs : s ≤ sendDue biz r) :
    addC biz s 20 ≤ addC biz r 30 := by
  have := addC_mono_s biz hs 20
  rw [show (30 : Nat) = 10 + 20 from rfl, addC_add]; exact this

end Law.Acts.Varios.P2055
