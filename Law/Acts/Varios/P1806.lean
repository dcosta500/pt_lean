import Law.Common

/-!
# Varios batch 1806: DL 42-A/2016, Lei 30/2021, DL 43/1976, DL 381/1998, DL 237/2000, DL 42/2005

## Validity
DL 171/2015 [corpo] art. 38 a) revoked DL 381/1998 from 2015-08-30, the 5th day after the
publication of 2015-08-25 (Lei 74/1998 art. 2 n.º 2; the act fixes no day). Only arts. 33 and 38
were kept for a time, and neither is formalized here. Lei 37/2015 art. 46 n.º 2 had kept DL
381/1998 in force «até à publicação da regulamentação», which gives the earlier date of 2015-08-25.
This module takes 2015-08-30: art. 38 a) itself revokes the act, except for two articles, and has
no effect before DL 171/2015 is in force. For arts. 3, 32 and 36 this module formalizes the text
before the revocation.

## Articles formalized
* DL 42-A/2016 art. 13: fiscal único must be a registered ROC or SROC; five-year mandate renewable once only.
* Lei 30/2021 art. 17 (prior control at or above the art. 48 Lei 98/97 threshold for simplified concursos;
  concomitant remittance within 10 days below it; illegality branches a)/b); remittance as condition of
  effectiveness), art. 18 (3 + 1 + 1 members, president among the AR three, three-year term ending earlier on mission
  completion, incompatibilities), art. 20 (CCP arts. 456-458 coima bounds doubled), art. 25-A (automatic suspensive
  effect, 10 working days, 48-hour summary decision, 5/7/7/7-day incident, balance of harms), art. 25-C (simplified
  prior consultation for Campus XXI with at least five invitees below the CCP art. 474 thresholds; 10-day remittance,
  effectiveness and retroactive effects), art. 28 (entry into force 30 days after publication on 2021-05-21).
* DL 43/1976 art. 2 (30 % minimum incapacity for DFA status), art. 4 (compulsory referral to the technical board,
  deduction of up to one third of the pension on proven refusal), art. 6 (revision windows: per semester in the
  first two years, per year in the next eight, every four years afterwards), art. 11 (supplement for >= 90 %:
  percentage x minimum monthly wage, suspended during State-paid hospitalisation, review every three years),
  art. 14 (75 % rail and 50 % TAP reductions, 15 January lists, free treatment for related illness, refund of
  non-covered health costs), art. 15 (>= 60 % extensions), art. 16 (blood-price pension on death of a DFA >= 60 %).
* DL 381/1998 art. 3 (certificate validity three months, purpose-bound, invalid with emendas), art. 32 (free
  re-issue; 30-day complaint period), art. 36 (destruction after certificate validity, one year for ordinary
  documents, historical samples excepted).
* DL 237/2000 art. 7-A (annual registration, automatic renewal on cumulative conditions, effects of cancellation,
  30-day communication), art. 8 (producer duties, pest communication, 12-month records), art. 21 (very serious and
  serious economic offences).
* DL 42/2005 art. 3 l) (part of a course: at most one academic year full time), art. 5 (60 credits per year,
  1500-1680 hours, 36-40 weeks, proportional credits, half-credit multiples), art. 6 (60 credits per year of
  dissertation work).

## Modelling choices and readings
* Day periods are calendar days (`Date.addDays`); "N meses/anos" use `addMonths` (same day number, clamped).
  Periods are read as ending on the corresponding day (inclusive). Lei 30/2021 art. 25-A counts the 10-day periods in
  working days: the number of working days elapsed is an input; the 5- and 7-day periods have no qualifier and are
  plain day counts here.
* External values are parameters: the art. 48 Lei 98/97 threshold, the CCP coima bounds and art. 474 thresholds,
  the minimum monthly wage, the pension amount, fares.
* Judgment-laden conditions (reconhecido mérito, risco agravado equiparável, necessidade de acompanhante, igualdade
  de condições, ponderação de interesses) are `Bool`/`Nat` inputs.
* Percentages of incapacity are whole percents (`Nat`). Money is `Cents`; percentage reductions are kept exact in
  units of 10⁻⁵ cent (as `Law.scaled`).
* DL 43/1976 art. 6 n.º 3: the condition "quando a sua capacidade geral de ganho sofra agravamento" is printed only
  after b). Main reading (`revisionAllowed`): it governs every revision (the purpose clause "a fim de serem
  reclassificados" covers both letters). Alternative (`revisionAllowedLiteral`): it governs b) only. They differ
  exactly in the first two years without aggravation (`revision_readings_differ`).
* DL 42/2005: credits are counted in half-credits (art. 5 g)), periods as a fraction `num/den` of a curricular year.

## Findings
None.

## Notes
* Lei 30/2021 art. 17: contracts at or above the threshold from section I procedures other than the two simplified
  concursos are covered by neither n.º 1 nor n.º 2; n.º 1 itself says "nos termos gerais", so the general Lei 98/97
  regime governs them (`Regime17.general`). Not a finding.
* Lei 30/2021 art. 25-C n.º 5 gives retroactive effects on remittance; art. 17 n.º 4 has the same effectiveness
  condition but no retroactivity clause. Whether a remittance after the 10-day period still counts as "a remessa
  prevista" is open: both readings are modelled (`campus_late_remittance_readings_differ`).
* Lei 30/2021 art. 25-A: an action filed exactly on the 10th working day suspends, and a lifting request is possible
  from the 10th working day elapsed, so the two windows meet without a gap (`suspension_and_lifting_windows_meet`).
  On the balance of harms (n.º 8), equal harms keep the suspension (`equal_harms_keep_suspension`).
* DL 43/1976 thresholds are nested: 90 % supplement implies 60 % extensions implies DFA status (`threshold_chain`).
  Art. 15 n.º 3 covers "automóveis ligeiros de passageiros" while n.º 4 covers "veículos utilitários ligeiros": kept
  as separate vehicle classes. Art. 15 n.º 2 is revoked.
* DL 381/1998 art. 36 d) only allows destroying a certificate's base documents after its validity ends
  (`base_docs_kept_while_valid`).
* DL 237/2000 art. 21 n.º 2 is defined from the same 30-day and 12-month periods of arts. 7-A n.º 5 and 8 n.º 3, so
  they cannot diverge. Art. 8 n.º 1 duties carry no offence in art. 21; their breach only blocks renewal (art. 7-A
  n.º 2 a)).
* DL 42/2005 art. 5: 1500-1680 hours over 60 credits is exactly 25-28 hours per credit (`hours_per_credit_bounds`).
  Art. 3 is in force from 2027-01-05 per the DB (future wording); only l) carries a decidable condition.

## Left out
Purely qualitative duties and definitions (DL 42-A/2016 art. 13 n.º 3-4; Lei 30/2021 art. 18 n.º 4-9 beyond flags;
DL 43/1976 art. 4 n.º 1-2, 4-7, 9-10, art. 14 n.º 2 a)-c), 3, 6, 8, 9; DL 381/1998 art. 3 n.º 1-4, 7; DL 237/2000 art. 7-A
n.º 6; DL 42/2005 art. 3 a)-k), m)-o)). DL 42/2005 art. 12 is triaged (organisational).
-/

namespace Law.Acts.Varios.P1806

open Law

/-! ## Date helpers -/

/-- Add `k` calendar months, keeping the day number and clamping to the end of the target month. -/
def addMonths (t : Date) (k : Nat) : Date :=
  let m0 := t.m - 1 + k
  let y := t.y + m0 / 12
  let m := m0 % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-! ## DL 42-A/2016 art. 13: fiscal único -/

/-- Kind of auditor that may be designated. -/
inductive AuditorKind | roc | sroc | other
  deriving DecidableEq, Repr

/-- Source: DL 42-A/2016 [decreto] art. 13 n.º 1 (vigor 1900-01-01). The fiscal único must be a ROC or a SROC
registered in the list of the Ordem dos Revisores Oficiais de Contas. -/
def fiscalEligible (k : AuditorKind) (registered : Bool) : Bool :=
  (k == .roc || k == .sroc) && registered

/-- Mandate length in years. -/
def fiscalMandateYears : Nat := 5

/-- Source: DL 42-A/2016 [decreto] art. 13 n.º 2 (vigor 1900-01-01). Five-year mandate renewable once only: a
renewal is possible only if none happened before; end of the `k`-th mandate (k = 0 first). -/
def fiscalCanRenew (renewalsSoFar : Nat) : Bool := renewalsSoFar == 0

def fiscalMandateEnd (start : Date) (renewals : Nat) : Date :=
  addMonths start (12 * fiscalMandateYears * (renewals + 1))

/-- Total tenure never exceeds two mandates (10 years). -/
theorem fiscal_max_tenure (r : Nat) (h : r = 0 ∨ fiscalCanRenew (r - 1) = true) :
    fiscalMandateYears * (r + 1) ≤ 10 := by
  unfold fiscalCanRenew at h
  rcases h with h | h
  · subst h; decide
  · have : r - 1 = 0 := by simpa using h
    have : r ≤ 1 := by omega
    unfold fiscalMandateYears; omega

/-! ## Lei 30/2021 art. 17: Tribunal de Contas -/

/-- Procedure adopted under section I of chapter II. -/
inductive Proc17 | concursoPublicoSimpl | concursoLimitadoSimpl | other
  deriving DecidableEq, Repr

/-- Control regime of a contract. -/
inductive Regime17 | priorControl | concomitant | general
  deriving DecidableEq, Repr

/-- Source: Lei 30/2021 [decreto] art. 17 n.º 1-2 (vigor 1900-01-01). `threshold` is the value fixed in art. 48 of
Lei 98/97 (parameter). Simplified concursos at or above it: prior control "nos termos gerais"; any section I procedure
below it: electronic remittance for concomitant control; otherwise the article is silent (general regime). -/
def regime17 (p : Proc17) (value threshold : Cents) : Regime17 :=
  if value < threshold then .concomitant
  else if p == .concursoPublicoSimpl || p == .concursoLimitadoSimpl then .priorControl
  else .general

/-- Source: Lei 30/2021 [decreto] art. 17 n.º 2 (vigor 1900-01-01). Remittance due within 10 days after celebration,
with the administrative file. -/
def remittanceDeadline17 (celebrated : Date) : Date := celebrated.addDays 10

def remittanceTimely17 (celebrated sent : Date) (withFile : Bool) : Bool :=
  withFile && decide (sent ≤ remittanceDeadline17 celebrated)

/-- Consequence of an illegality found in concomitant control. -/
inductive Illegality17 | notifyForPriorControl | reportToMP
  deriving DecidableEq, Repr

/-- Source: Lei 30/2021 [decreto] art. 17 n.º 3 (vigor 1900-01-01). a) before execution starts: notify the entity to
submit the contract to prior control and not execute it before the visa; b) once execution started (even if complete):
audit report to the Ministério Público. -/
def illegality17 (executionStarted : Bool) : Illegality17 :=
  if executionStarted then .reportToMP else .notifyForPriorControl

/-- Source: Lei 30/2021 [decreto] art. 17 n.º 4 (vigor 1900-01-01). The remittance of n.º 2 is a condition of
effectiveness (in particular for payments), written or not. -/
def effective17 (p : Proc17) (value threshold : Cents) (remitted : Bool) : Bool :=
  regime17 p value threshold != .concomitant || remitted

/-- Below the threshold no section I contract goes to prior control under art. 17. -/
theorem below_threshold_never_prior (p : Proc17) (v t : Cents) (h : v < t) :
    regime17 p v t = .concomitant := by
  simp [regime17, h]

/-! ## Lei 30/2021 art. 18: independent commission -/

/-- Composition of the commission. -/
structure Commission where
  byAR : Nat
  byCPC : Nat
  byIMPIC : Nat
  presidentAmongAR : Bool

/-- Source: Lei 30/2021 [decreto] art. 18 n.º 1 (vigor 1900-01-01). Three members designated by the Assembleia da
República (one is president), one by the Conselho de Prevenção da Corrupção, one by IMPIC: five in all. -/
def commissionValid (c : Commission) : Bool :=
  c.byAR == 3 && c.byCPC == 1 && c.byIMPIC == 1 && c.presidentAmongAR

theorem commission_has_five (c : Commission) (h : commissionValid c = true) :
    c.byAR + c.byCPC + c.byIMPIC = 5 := by
  simp [commissionValid] at h; omega

/-- Source: Lei 30/2021 [decreto] art. 18 n.º 2 (vigor 1900-01-01). Three-year term, ceasing in any case when the
mission of art. 19 n.º 1 is accomplished (if that happens first). -/
def commissionTermEnd (start : Date) (missionDone : Option Date) : Date :=
  let e := addMonths start 36
  match missionDone with
  | some d => if d < e then d else e
  | none => e

/-- Source: Lei 30/2021 [decreto] art. 18 n.º 1 a) and n.º 3 (vigor 1900-01-01). AR designees need recognised merit,
probity and independence; nobody may hold a political or high public office (Lei 52/2019 arts. 2-3, input) or a
management or supervisory post in a party, workers' or employers' organisation. -/
def memberEligible (fromAR meritProbity politicalOrHighOffice orgPost : Bool) : Bool :=
  (!fromAR || meritProbity) && !politicalOrHighOffice && !orgPost

/-! ## Lei 30/2021 art. 20: coimas doubled -/

/-- Source: Lei 30/2021 [decreto] art. 20 (vigor 1900-01-01). The minimum and maximum of the CCP arts. 456-458 coimas
(parameters) are doubled for offences in procedures under the special measures of this law. -/
def coimaFrame20 (lo hi : Cents) (specialMeasures : Bool) : Cents × Cents :=
  if specialMeasures then (2 * lo, 2 * hi) else (lo, hi)

/-! ## Lei 30/2021 art. 25-A: urgent pre-contractual litigation -/

/-- Working-day period of n.º 1-3. -/
def wdPeriod25A : Nat := 10

/-- Source: Lei 30/2021 [decreto] art. 25-A n.º 1 (vigor 2024-12-16). An action challenging an award in a procedure
for an EU-(co)funded project, filed within 10 working days of notification of the award to all bidders, automatically
suspends the act. `wdAtFiling` = working days elapsed since that notification. -/
def autoSuspension (euFunded challengesAward : Bool) (wdAtFiling : Nat) : Bool :=
  euFunded && challengesAward && decide (wdAtFiling ≤ wdPeriod25A)

/-- Source: Lei 30/2021 [decreto] art. 25-A n.º 2 (vigor 2024-12-16). After the 10 working days have run the defendant
may ask for provisional lifting, without hearing the other side, with summary documentary evidence. -/
def canRequestLifting (wdNow : Nat) (documentaryProof : Bool) : Bool :=
  decide (wdPeriod25A ≤ wdNow) && documentaryProof

/-- Source: Lei 30/2021 [decreto] art. 25-A n.º 4 (vigor 2024-12-16). Risk of losing funding is presumed when the
contract is connected to an EU-funded project and the funding decision is documented. -/
def fundingRisk (connected decisionDocumented provenOtherwise : Bool) : Bool :=
  (connected && decisionDocumented) || provenOtherwise

/-- Source: Lei 30/2021 [decreto] art. 25-A n.º 3 (vigor 2024-12-16). Provisional lifting when, cumulatively, a) the
10 working days have run and b) there is a risk of losing funding; summary decision within 48 hours of the request. -/
def provisionalLifting (wdNow : Nat) (risk : Bool) : Bool :=
  decide (wdPeriod25A ≤ wdNow) && risk

def liftingDecisionDueHour (requestHour : Nat) : Nat := requestHour + 48

/-- Source: Lei 30/2021 [decreto] art. 25-A n.º 5-7 (vigor 2024-12-16). Incident deadlines: author 5 days from
notification of the provisional lifting to ask for maintenance; defendant 7 days to extend its grounds; author 7 days
to answer; decision at most 7 days after the indispensable evidence. -/
def maintenanceRequestDue (notified : Date) : Date := notified.addDays 5
def extendGroundsDue (notified : Date) : Date := notified.addDays 7
def authorReplyDue (notified : Date) : Date := notified.addDays 7
def incidentDecisionDue (evidenceDone : Date) : Date := evidenceDone.addDays 7

/-- Source: Lei 30/2021 [decreto] art. 25-A n.º 8 (vigor 2024-12-16). Final decision: the suspension is lifted when the
harm of maintaining it exceeds the harm that may result from lifting it (weighed harms are inputs). -/
def finalLifting (harmMaintain harmLift : Nat) : Bool := decide (harmLift < harmMaintain)

theorem equal_harms_keep_suspension (h : Nat) : finalLifting h h = false := by
  simp [finalLifting]

/-- Filing on the last working day still suspends, and lifting may be requested from that same point. -/
theorem suspension_and_lifting_windows_meet :
    autoSuspension true true wdPeriod25A = true ∧ canRequestLifting wdPeriod25A true = true := by
  decide

/-! ## Lei 30/2021 art. 25-C: Campus XXI -/

/-- Contract types listed in n.º 1. -/
inductive CampusContract | leaseOrPurchaseMovables | services | publicWorks | other
  deriving DecidableEq, Repr

/-- Source: Lei 30/2021 [decreto] art. 25-C n.º 1-2 (vigor 2024-12-16). Simplified prior consultation for contracts of
the listed types serving the concentration of services in Campus XXI (DL 43-B/2024), inviting at least five entities,
with a value below the applicable threshold of CCP art. 474 n.º 2, 3 or 4 (parameter); CCP art. 32 n.º 1 limits and
the reasoning duties of arts. 36 n.º 3 and 46-A n.º 2 do not apply. -/
def campusEligible (k : CampusContract) (forCampusXXI : Bool) (invited : Nat) (value threshold474 : Cents) : Bool :=
  k != .other && forCampusXXI && decide (5 ≤ invited) && decide (value < threshold474)

/-- Source: Lei 30/2021 [decreto] art. 25-C n.º 3 (vigor 2024-12-16). Exempt from prior control; remitted for
concomitant control within 10 days after celebration with the administrative file. -/
def campusRemittanceDeadline (celebrated : Date) : Date := celebrated.addDays 10

/-- Source: Lei 30/2021 [decreto] art. 25-C n.º 4-5 (vigor 2024-12-16). Remittance is a condition of effectiveness
and gives effects to acts under the contract from its celebration. `strict = true`: only a remittance within the
n.º 3 period counts; `strict = false`: any remittance counts. Returns the date from which effects run. -/
def campusEffectsFrom (strict : Bool) (celebrated : Date) (sent : Option Date) : Option Date :=
  match sent with
  | none => none
  | some s =>
    if !strict || decide (s ≤ campusRemittanceDeadline celebrated) then some celebrated else none

/-- The two readings of "a remessa prevista no n.º 3" differ exactly on late remittance. -/
theorem campus_late_remittance_readings_differ (c s : Date) (late : campusRemittanceDeadline c < s) :
    campusEffectsFrom false c (some s) = some c ∧ campusEffectsFrom true c (some s) = none := by
  constructor
  · simp [campusEffectsFrom]
  · have : ¬ (s ≤ campusRemittanceDeadline c) := by
      intro h
      have h1 : s.key ≤ (campusRemittanceDeadline c).key := h
      have h2 : (campusRemittanceDeadline c).key < s.key := late
      omega
    simp [campusEffectsFrom, this]

/-! ## Lei 30/2021 art. 28: entry into force -/

/-- Publication date of Lei 30/2021 (DR n.º 99/2021, Série I de 2021-05-21, from the DB header). -/
def pubLei30_2021 : Date := ⟨2021, 5, 21⟩

/-- Source: Lei 30/2021 [decreto] art. 28 (vigor 1900-01-01). Entry into force 30 days after publication. -/
def vigorLei30_2021 : Date := pubLei30_2021.addDays 30

example : vigorLei30_2021 = ⟨2021, 6, 20⟩ := by decide +kernel

/-! ## DL 43/1976: deficientes das forças armadas (DFA) -/

/-- Source: DL 43/1976 [corpo] art. 2 n.º 1 b) (vigor 1900-01-01). Minimum general incapacity for DFA status: 30 %. -/
def minIncapacityDFA : Nat := 30

/-- Source: DL 43/1976 [corpo] art. 2 (vigor 1900-01-01). DFA status needs incapacity (assessed by the health boards
under n.º 1 a)) of at least 30 % and a qualifying cause: campaign service (n.º 2), circumstances directly related to
it (n.º 3), or a case of equivalent aggravated risk qualified by the Minister of Defence after a PGR opinion (n.º 4). -/
def isDFA (incapacity : Nat) (campaign relatedCircumstances : Bool)
    (aggravatedRisk ministerQualified pgrOpinion : Bool) : Bool :=
  decide (minIncapacityDFA ≤ incapacity) &&
  (campaign || relatedCircumstances || (aggravatedRisk && ministerQualified && pgrOpinion))

/-- Source: DL 43/1976 [corpo] art. 4 n.º 3 (vigor 1900-01-01). After medical rehabilitation the DFA must be presented
to a technical rehabilitation board of the CPR. -/
def mustPresentToTechnicalBoard (medicalRehabDone : Bool) : Bool := medicalRehabDone

/-- Source: DL 43/1976 [corpo] art. 4 n.º 8 (vigor 1900-01-01). On refusal to collaborate in job placement, through
negligence or culpability proven in an inquiry, up to one third of the total pension may be deducted. -/
def deductionAllowed (pension deduction : Cents) (refused provenInInquiry : Bool) : Bool :=
  if refused && provenInInquiry then decide (0 ≤ deduction ∧ 3 * deduction ≤ pension) else deduction == 0

/-- Source: DL 43/1976 [corpo] art. 6 n.º 3 (vigor 1990-07-15). Revision window after pension fixation, by months
elapsed `m`: one per semester in the first two years, one per year in the next eight, one per four years after. -/
def revisionWindow (m : Nat) : Nat :=
  if m < 24 then m / 6 else if m < 120 then 4 + (m - 24) / 12 else 12 + (m - 120) / 48

/-- Source: DL 43/1976 [corpo] art. 6 n.º 3 (vigor 1990-07-15). Main reading: a revision may be requested at month `m`
if no earlier request fell in the same window and the earning capacity worsened for a cause other than those of
art. 1 n.º 3. -/
def revisionAllowed (prev : List Nat) (m : Nat) (aggravated excludedCause : Bool) : Bool :=
  prev.all (fun p => revisionWindow p != revisionWindow m) && aggravated && !excludedCause

/-- Literal alternative: the aggravation condition only attaches to b) (after the first two years). -/
def revisionAllowedLiteral (prev : List Nat) (m : Nat) (aggravated excludedCause : Bool) : Bool :=
  prev.all (fun p => revisionWindow p != revisionWindow m) &&
  (decide (m < 24) || (aggravated && !excludedCause))

/-- At most twelve revisions in the first ten years (4 semesters-windows + 8 yearly windows). -/
theorem revision_windows_first_ten_years (m : Nat) (h : m < 120) : revisionWindow m < 12 := by
  unfold revisionWindow
  split <;> (try split) <;> omega

theorem revision_window_mono (a b : Nat) (h : a ≤ b) : revisionWindow a ≤ revisionWindow b := by
  unfold revisionWindow
  split <;> split <;> (try split) <;> (try split) <;> omega

theorem revision_readings_differ (prev : List Nat) (m : Nat) (agg exc : Bool) :
    revisionAllowed prev m agg exc ≠ revisionAllowedLiteral prev m agg exc ↔
      (prev.all (fun p => revisionWindow p != revisionWindow m) = true ∧ m < 24 ∧ (agg && !exc) = false) := by
  unfold revisionAllowed revisionAllowedLiteral
  cases hp : prev.all (fun p => revisionWindow p != revisionWindow m) <;>
    cases agg <;> cases exc <;> by_cases hm : m < 24 <;> simp [hm]

/-- Source: DL 43/1976 [corpo] art. 11 n.º 1, 3-4 (vigor 1900-01-01). Supplement for a DFA with incapacity >= 90 %
whose deep lesions or movement limits deprive him of freedom of action, when the need for a carer is recognised by the
health board (reviewed every three years); not paid while hospitalised or interned at State expense. -/
def supplementDue (incapacity : Nat) (deepLesions needRecognised hospitalisedByState : Bool) : Bool :=
  decide (90 ≤ incapacity) && deepLesions && needRecognised && !hospitalisedByState

def carerNeedReviewDue (decided : Date) : Date := addMonths decided 36

/-- Source: DL 43/1976 [corpo] art. 11 n.º 2 (vigor 1900-01-01). Amount = incapacity percentage x minimum monthly wage
(parameter), independent of rank. Exact value in hundredths of a cent. -/
def supplementAmount100 (incapacity : Nat) (rmmg : Cents) : Int := (incapacity : Int) * rmmg

theorem supplement_bounds (inc : Nat) (rmmg : Cents) (h0 : 0 ≤ rmmg) (h1 : 90 ≤ inc) (h2 : inc ≤ 100) :
    90 * rmmg ≤ supplementAmount100 inc rmmg ∧ supplementAmount100 inc rmmg ≤ 100 * rmmg := by
  unfold supplementAmount100
  have a : (90 : Int) ≤ inc := by omega
  have b : (inc : Int) ≤ 100 := by omega
  exact ⟨Int.mul_le_mul_of_nonneg_right a h0, Int.mul_le_mul_of_nonneg_right b h0⟩

/-- Fare paid after a reduction `r` (milli-percent), exact in units of 10⁻⁵ cent. -/
def reducedFare (fare : Cents) (r : Rate) : Int := scaled fare (100000 - r)

/-- Source: DL 43/1976 [corpo] art. 14 n.º 4 (vigor 2010-04-29). On showing the DFA card: 75 % off general rail fares
(a), 50 % off TAP domestic (cabotagem) tickets (b). -/
def railFare (fare : Cents) : Int := reducedFare fare 75000
def tapFare (fare : Cents) : Int := reducedFare fare 50000

/-- Source: DL 43/1976 [corpo] art. 14 n.º 2 d) (vigor 2010-04-29). The personnel services of each branch send the
updated DFA lists to the Ministry of Defence by 15 January each year. -/
def dfaListsDue (year : Nat) : Date := ⟨year, 1, 15⟩

/-- Source: DL 43/1976 [corpo] art. 14 n.º 5 and n.º 10 (vigor 2010-04-29). Free treatment in State hospitals when
the illness is directly related to the injury; otherwise full refund by the military health subsystem of the part not
covered, when care is given by military/SNS/convention providers (a) or is medication (b). -/
inductive HealthCover | freeInStateHospital | fullRefund | none
  deriving DecidableEq, Repr

def healthCover (relatedToInjury stateHospital conventionProvider medication : Bool) : HealthCover :=
  if relatedToInjury && stateHospital then .freeInStateHospital
  else if !relatedToInjury && (conventionProvider || medication) then .fullRefund
  else .none

/-- Source: DL 43/1976 [corpo] art. 14 n.º 7 a) (vigor 2010-04-29). Preference of a DFA in public appointments only
in equal conditions with other candidates. -/
def dfaPreferred (equalConditions otherIsDFA : Bool) : Bool := equalConditions && !otherIsDFA

/-- Threshold of the extended benefits. -/
def extendedThreshold : Nat := 60

/-- Source: DL 43/1976 [corpo] art. 15 n.º 1, 3-5 (vigor 1993-07-27). For DFA with incapacity >= 60 %: State-paid
adaptation of private light passenger cars (n.º 3); vehicle-tax exemption of light utility vehicles solely owned by the
DFA (n.º 4); admission to State care homes at his express wish (n.º 5). -/
def carAdaptation (incapacity : Nat) (lightPassengerCar privateUse : Bool) : Bool :=
  decide (extendedThreshold ≤ incapacity) && lightPassengerCar && privateUse

def vehicleTaxExempt (incapacity : Nat) (lightUtility soleOwner : Bool) : Bool :=
  decide (extendedThreshold ≤ incapacity) && lightUtility && soleOwner

def careHomeAdmission (incapacity : Nat) (expressWish : Bool) : Bool :=
  decide (extendedThreshold ≤ incapacity) && expressWish

/-- Source: DL 43/1976 [corpo] art. 16 n.º 1 (vigor 1900-01-01). Blood-price pension always granted on the death of a
DFA with incapacity >= 60 %, even if death did not result from the disabling cause; below that, only as the general
legislation provides (input). -/
def bloodPricePension (incapacity : Nat) (generalLawGrants : Bool) : Bool :=
  decide (extendedThreshold ≤ incapacity) || generalLawGrants

/-- The incapacity thresholds of arts. 11, 15 and 2 are nested. -/
theorem threshold_chain (inc : Nat) (d h : Bool) (h1 : supplementDue inc d true h = true) :
    carAdaptation inc true true = true ∧ decide (minIncapacityDFA ≤ inc) = true := by
  simp [supplementDue] at h1
  simp [carAdaptation, extendedThreshold, minIncapacityDFA]; omega

/-! ## DL 381/1998: criminal record certificates -/

/-- Source: DL 381/1998 [corpo] art. 3 n.º 5-6 (vigor 2009-12-23). A certificate is valid for three months from issue,
only for the purpose stated in the request, and never if it shows emendas, rasuras or entrelinhas. -/
def certValidUntil (issued : Date) : Date := addMonths issued 3

def certValid (issued t : Date) (samePurpose authenticated alterations : Bool) : Bool :=
  decide (issued ≤ t) && decide (t ≤ certValidUntil issued) && samePurpose && authenticated && !alterations

/-- Grounds for free issue. -/
inductive FreeGround | serviceError | lostRequest | lostCertificate
  deriving DecidableEq, Repr

/-- Source: DL 381/1998 [corpo] art. 32 (vigor 1900-01-01). Free certificate when a complaint on a service error in a
previous issue is upheld (a), or a received request or an issued undelivered certificate is lost (b). Complaints are
due within 30 days from receipt of the request or issue of the certificate, as the case may be. -/
def complaintStart (g : FreeGround) (received issued : Date) : Date :=
  match g with
  | .lostRequest => received
  | _ => issued

def complaintDeadline (g : FreeGround) (received issued : Date) : Date :=
  (complaintStart g received issued).addDays 30

def freeIssue (g : FreeGround) (received issued complaintFiled : Date) (upheldOrVerified : Bool) : Bool :=
  match g with
  | .serviceError => upheldOrVerified && decide (complaintFiled ≤ complaintDeadline g received issued)
  | _ => upheldOrVerified

/-- Destruction categories of art. 36 n.º 1. -/
inductive DocCat | microfilmed | expiredCriminalInfo | certBase | ordinary
  deriving DecidableEq, Repr

/-- Source: DL 381/1998 [corpo] art. 36 (vigor 1900-01-01). Earliest destruction date: base documents of a certificate
strictly after its validity ends (d), other non-permanent documents one year after their date (e); a)-c) as soon as their condition
holds (microfilmed / no longer keepable under Lei 57/98 art. 24, input). Historical samples are excepted (n.º 2). -/
def destructionFrom (c : DocCat) (docDate : Date) : Date :=
  match c with
  | .ordinary => addMonths docDate 12
  | _ => docDate

def mustDestroy (c : DocCat) (docDate certIssued t : Date) (condition permanentDecision historicalSample : Bool) :
    Bool :=
  !historicalSample &&
  match c with
  | .microfilmed | .expiredCriminalInfo => condition
  | .certBase => decide (certValidUntil certIssued < t)
  | .ordinary => !permanentDecision && decide (destructionFrom c docDate ≤ t)

/-- Art. 36 d) never destroys the base documents while the certificate is still valid (art. 3 n.º 6). -/
theorem base_docs_kept_while_valid (d i t : Date) (sp au al : Bool)
    (hv : certValid i t sp au al = true) (cond pd hs : Bool) :
    mustDestroy .certBase d i t cond pd hs = false := by
  simp only [certValid, Bool.and_eq_true, decide_eq_true_eq] at hv
  have h2 := hv.1.1.1.2
  have key : ¬ (certValidUntil i < t) := by
    intro h
    have a : t.key ≤ (certValidUntil i).key := h2
    have b : (certValidUntil i).key < t.key := h
    omega
  simp [mustDestroy, key]

/-! ## DL 237/2000: ornamental plant propagating material -/

/-- Source: DL 237/2000 [decreto] art. 7-A n.º 1-2 (vigor 2020-09-30). Registration is valid until 31 December of the
year of attribution and renewed for each following year on prior cumulative compliance with art. 8 n.º 1 and the
declarations (a) and payment of the art. 20 fees (b). `ok y` = conditions met for renewal into year y + 1. -/
def registeredInYear (attrYear y : Nat) (ok : Nat → Bool) : Bool :=
  decide (attrYear ≤ y) && (List.range (y - attrYear)).all (fun i => ok (attrYear + i))

def registrationExpiry (year : Nat) : Date := ⟨year, 12, 31⟩

/-- One failed renewal ends the registration for all later years. -/
theorem failed_renewal_ends (a j : Nat) (ok : Nat → Bool) (h : ok a = false) :
    registeredInYear a (a + 1 + j) ok = false := by
  simp only [registeredInYear]
  have : (List.range (a + 1 + j - a)).all (fun i => ok (a + i)) = false := by
    rw [List.all_eq_false]
    exact ⟨0, by simp [List.mem_range]; omega, by simp [h]⟩
  simp [this]

/-- Source: DL 237/2000 [decreto] art. 7-A n.º 3-4 (vigor 2020-09-30). After cancellation for a), material produced
before the cancellation may still be sold if it meets all requirements; after cancellation for b), a new registration
request is admissible only once the fees owed are paid. -/
def mayMarketAfterCancel (cancelledForA : Bool) (produced cancelled : Date) (meetsRequirements : Bool) : Bool :=
  cancelledForA && decide (produced < cancelled) && meetsRequirements

def newRequestAdmissible (cancelledForB feesPaid : Bool) : Bool := !cancelledForB || feesPaid

/-- Source: DL 237/2000 [decreto] art. 7-A n.º 5 (vigor 2020-09-30). Cessation or changes of activity or registered
data are communicated to the DRAP or DGAV within 30 days of occurrence. -/
def changeCommunicationDue (occurred : Date) : Date := occurred.addDays 30

/-- Source: DL 237/2000 [decreto] art. 8 (vigor 2020-09-30). Producers: control of critical points, records available,
sampling when necessary, separate identifiable lots (n.º 1); harmful organism under Reg. (UE) 2016/2031: communicate to
DGAV and apply its measures (n.º 2); keep purchase/production/import and sale records for 12 months (n.º 3). -/
def producerCompliant (criticalPoints records sampling separateLots : Bool) : Bool :=
  criticalPoints && records && sampling && separateLots

def pestDutyMet (pestAppeared communicated measuresApplied : Bool) : Bool :=
  !pestAppeared || (communicated && measuresApplied)

def recordsKeptUntil (operation : Date) : Date := addMonths operation 12

/-- Offences of art. 21. -/
inductive Offence21
  | unregisteredActivity | pestNotReported | labelling | lessStringent | importerNotice | phytoMeasures
  | lateChangeCommunication | recordsNotKept
  deriving DecidableEq, Repr

inductive Gravity | muitoGrave | grave
  deriving DecidableEq, Repr

/-- Source: DL 237/2000 [decreto] art. 21 n.º 1-2 (vigor 2023-11-18). Very serious economic offences: n.º 1 a)-f);
serious: n.º 2 a)-b) (RJCE; attempt and negligence punishable, n.º 3). -/
def gravity : Offence21 → Gravity
  | .lateChangeCommunication | .recordsNotKept => .grave
  | _ => .muitoGrave

/-- Source: DL 237/2000 [decreto] art. 21 n.º 2 (vigor 2023-11-18). Breach of art. 7-A n.º 5 (communication after the
30-day period) and of art. 8 n.º 3 (records discarded within 12 months), on the same periods. -/
def lateCommunicationOffence (occurred communicated : Date) : Bool :=
  decide (changeCommunicationDue occurred < communicated)

def recordsOffence (operation discarded : Date) : Bool :=
  decide (discarded < recordsKeptUntil operation)

/-! ## DL 42/2005: ECTS credits -/

/-- Credits per full-time curricular year. -/
def creditsPerYear : Nat := 60

/-- Source: DL 42/2005 [corpo] art. 5 c) (vigor 1900-01-01). A full-time curricular year is 1500 to 1680 hours of
student work over 36 to 40 weeks. -/
def yearWorkloadOk (hours weeks : Nat) : Bool :=
  decide (1500 ≤ hours ∧ hours ≤ 1680 ∧ 36 ≤ weeks ∧ weeks ≤ 40)

/-- Source: DL 42/2005 [corpo] art. 5 d)-g) (vigor 1900-01-01). 60 credits per full-time year; shorter periods and
courses get credits in proportion (`num/den` of a curricular year); in half-credits (g). -/
def periodHalfCredits (num den : Nat) : Nat := 2 * creditsPerYear * num / den

/-- Source: DL 42/2005 [corpo] art. 5 g)-h) (vigor 1900-01-01). UC credits are multiples of half a credit (counted
in half-credits as `Nat`), and a UC shared by several courses of the same institution has the same credits in each. -/
def sharedUCConsistent (halfCreditsPerCourse : List Nat) : Bool :=
  match halfCreditsPerCourse with
  | [] => true
  | c :: cs => cs.all (· == c)

/-- 1500-1680 hours for 60 credits is exactly 25-28 hours per credit. -/
theorem hours_per_credit_bounds (h w : Nat) (ok : yearWorkloadOk h w = true) :
    25 * creditsPerYear ≤ h ∧ h ≤ 28 * creditsPerYear := by
  simp [yearWorkloadOk] at ok; unfold creditsPerYear; omega

example : periodHalfCredits 1 2 = 60 ∧ periodHalfCredits 1 3 = 40 ∧ periodHalfCredits 3 1 = 360 := by decide

/-- Source: DL 42/2005 [corpo] art. 3 l) (vigor 2027-01-05). A "parte de um curso superior" is a set of UCs of a
course whose full-time teaching does not exceed one academic year (`num/den` of a year). -/
def isCoursePart (num den : Nat) : Bool := decide (0 < den ∧ num ≤ den)

/-- A part of a course carries at most 60 credits (art. 3 l) with art. 5 d)-e)). -/
theorem course_part_at_most_60 (num den : Nat) (h : isCoursePart num den = true) :
    periodHalfCredits num den ≤ 2 * creditsPerYear := by
  simp [isCoursePart] at h
  unfold periodHalfCredits
  apply Nat.div_le_of_le_mul
  have := Nat.mul_le_mul_left (2 * creditsPerYear) h.2
  rw [Nat.mul_comm den]; exact this

/-- Source: DL 42/2005 [corpo] art. 6 (vigor 2008-06-26). Credits for a master's dissertation (or other form of the
component of DL 74/2006 art. 20 n.º 1 b)) and similar work: estimated time in academic years or fraction, one year of
work = 60 credits (in half-credits). -/
def dissertationHalfCredits (num den : Nat) : Nat := periodHalfCredits num den

end Law.Acts.Varios.P1806
