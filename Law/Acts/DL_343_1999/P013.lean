import Law.Common
import Law.Prazos.Counting

/-!
# Decreto-Lei n.º 343/99 (Estatuto dos Funcionários de Justiça), batch 013

## Articles formalized
Art. 13 (transfer: two-year wait, ex officio exemption, one-year reduction, ranking), art. 15 (permuta: category,
three years from minimum retirement age, two-year reuse bar), art. 17 (five-day vacancy notice), art. 19 (electronic
application, one request per category, preferred category, April window, 10 business-day extraordinary window,
liminary rejection, requirements by the end of the window), art. 40 (preferences), art. 52 (supranumerários),
art. 54 (comissão de serviço), art. 55 (requisição/destacamento), art. 56 (exceptional destacamento), art. 57
(mobility restrictions, five-day return), art. 59 (vacation, preferred periods, dispensas), art. 59-A (approval of
the vacation map before Palm Sunday), art. 60 (free transit, card return), art. 61 (removal expenses), art. 62
(holiday passages from the Autonomous Regions), art. 67 (incompatibilities), art. 71 (three-yearly classification),
art. 74 (10 business days to respond), art. 78 (30 business-day reclamation, barred grounds), art. 81 (progression),
art. 84 (pay of secretários de justiça in secretarias-gerais), art. 91 and 92 (effects of suspension and inactivity),
art. 96 (preventive suspension).

## Modelling choices and readings
* Dates are `Law.Date`; years are counted with `Law.Prazos.addMonths` (day clamped). "Dias" without qualifier
  (art. 17, 57 n.º 2, 60 n.º 4) are read as calendar days after the trigger (the CPA business-day reading would only
  lengthen them). "Dias úteis" (art. 19 n.º 4 b), 74, 78) are counted with `Law.Prazos.addC` over a calendar's
  business days (`Cal.biz`), the trigger day excluded; the calendar is a parameter (`Law.Prazos.pt` for the national one).
* "Um ano de serviço efectivo" (art. 57 n.º 1, 62 n.º 1) is an input count of effective-service days compared with 365.
* Art. 13 n.º 2 («não é aplicável» to ex officio appointees) is read as exempting them from the two-year wait
  (`art13MayRequest`), consistent with art. 52 n.º 4, which frees supranumerários appointed ex officio from «os prazos
  previstos nos artigos 13.º e 14.º». The other reading (no right to transfer at all) is `art13MayRequestNoRight`;
  `art13_readings_differ` gives the exact cases.
* Art. 13 n.º 4 ranks by classification (art. 68 n.º 1 scale) then seniority; a full tie is left unresolved by the text.
* Art. 40 a): an officer with no classification in the category is not «com classificação inferior a Bom», so keeps
  preference a). Tier 0 (absolute preference) comes from art. 52 n.º 3 and art. 51 n.º 4 (read in this session).
* Art. 55 n.º 3 / 56 n.º 2 «prorrogável por uma vez»: the extension is read as a second period with the same cap.
  Art. 54 n.º 4: the renewal is read as one more term of the same length; a) and b) have no renewal cap.
* Art. 59 n.º 6: dispensas are given as a list sorted by start; «não acumuláveis» means no two dispensas, and no
  dispensa and a vacation/rest day, on consecutive calendar days.
* Art. 59 n.º 2: with the judicial holidays of Lei 62/2013 art. 28 (16 July to 31 August, read in this session via
  `Law.Prazos.ferias`), the extra window «entre 15 e 31 de Julho» adds only 15 July (`art59_july_window_adds_only_15`,
  checked 2025-2074). Redundancy, not a finding.
* Art. 59-A n.º 3: the deadline is Palm Sunday (Easter − 7) minus 30 days, always a Friday in February or March
  (`art59A_deadline_friday_feb_mar`, checked 2000-2199).
* Art. 84 n.º 1 b): «índice superior mais aproximado» read strictly (first STS index above current pay); the weak
  reading (first index ≥ current pay) differs exactly when current pay equals an STS index (`art84_readings_differ`).
  If the officer's pay is above every STS index, b) gives no escalão (`none`); whether this can happen depends on the
  pay tables, not in this batch.
* Art. 92: the two-year bar is read as applying whatever the length of inactivity (the «superior a 120 dias» condition of
  art. 91 c) is not carried over).

## Findings
* `art91_bar_spent_before_decision`: depends on the reading. Art. 91 c) bars the promotion «durante
  um ano, contado do termo da prática da infracção» (two years under art. 92). Under art. 93, while
  the proceedings are pending the officer is promoted only on an interim basis, «até decisão final»,
  and returns to the former post if the penalty bars the promotion.
  - the bar must have effect after the decision: one taken a year (two years) or more after the
    infraction imposes a bar that has already expired;
  - the bar is about the promotions of the year that follows the infraction, which art. 93 keeps on
    an interim basis until the decision: it has effect there. No defect.

## Left out
Art. 19 n.º 1 (electronic form: procedural), art. 59 n.os 4-5, art. 59-A n.os 1-2, 4 (organisation of the map),
art. 60 n.º 3 (portaria), art. 96 n.º 2 (manner of execution), art. 54 n.º 2 and art. 96 n.º 3 time-counting are encoded
only as the service-time flags below.
-/

namespace Law.Acts.DL_343_1999.P013

open Law

/-! ## Shared helpers -/

/-- Add `k` years (day clamped to the month's length). -/
def addYears (t : Date) (k : Nat) : Date := Law.Prazos.addMonths t (12 * k)

/-- `t` is on or after `start + k` years. -/
def yearsElapsed (start t : Date) (k : Nat) : Bool := decide ((addYears start k).toDays ≤ t.toDays)

/-- `act` is within `n` calendar days after `event`. -/
def withinDays (event act : Date) (n : Nat) : Bool := decide (act.toDays ≤ event.toDays + n)

/-- Source: DL 343/1999 [anexo] art. 68 n.º 1 (vigor 1900-01-01). Merit classifications, worst to best. -/
inductive Classif | mediocre | suficiente | bom | bomDistincao | muitoBom
  deriving DecidableEq, Repr

/-- Rank on the art. 68 n.º 1 scale (Medíocre = 0 … Muito bom = 4). -/
def Classif.rank : Classif → Nat
  | .mediocre => 0 | .suficiente => 1 | .bom => 2 | .bomDistincao => 3 | .muitoBom => 4

/-! ## Art. 13 — Transferência -/

structure TransferCase where
  /-- início de funções, posse ou aceitação do lugar -/
  start : Date
  request : Date
  /-- nomeado oficiosamente nos termos do art. 46 -/
  oficioso : Bool
  /-- nomeado definitivamente -/
  definitivo : Bool
  /-- requested in the movement after one that left the post unfilled for lack of candidates -/
  afterUnfilledMovement : Bool
  deriving Repr

/-- Source: DL 343/1999 [anexo] art. 13 n.os 1, 3 (vigor 1900-01-01). Years in the post required: two, reduced to one
for definitive appointees after a movement that left the post unfilled for lack of candidates. -/
def art13MinYears (c : TransferCase) : Nat := if c.definitivo && c.afterUnfilledMovement then 1 else 2

/-- Source: DL 343/1999 [anexo] art. 13 n.os 1-3 (vigor 1900-01-01). May request a transfer (n.º 2 read as an exemption
from the waiting period). -/
def art13MayRequest (c : TransferCase) : Bool :=
  c.oficioso || yearsElapsed c.start c.request (art13MinYears c)

/-- Alternative reading of art. 13 n.º 2: ex officio appointees have no right to request under n.º 1. -/
def art13MayRequestNoRight (c : TransferCase) : Bool :=
  !c.oficioso && yearsElapsed c.start c.request (art13MinYears c)

/-- The two readings of n.º 2 differ exactly on the ex officio appointees. -/
theorem art13_readings_differ (c : TransferCase) :
    art13MayRequest c ≠ art13MayRequestNoRight c ↔ c.oficioso = true := by
  cases h : c.oficioso <;> simp [art13MayRequest, art13MayRequestNoRight, h]

/-- The one-year reduction is only for definitive appointees. -/
theorem art13_reduction_only_definitive (c : TransferCase) (h : c.definitivo = false) :
    art13MinYears c = 2 := by simp [art13MinYears, h]

structure TransferCandidate where
  classif : Classif
  /-- antiguidade na categoria, in days -/
  seniorityDays : Nat
  deriving Repr

/-- Source: DL 343/1999 [anexo] art. 13 n.º 4 (vigor 1900-01-01). `a` ranks before `b`: better classification, or equal
classification and greater seniority in the category. -/
def art13RanksBefore (a b : TransferCandidate) : Bool :=
  decide (a.classif.rank > b.classif.rank) ||
    (a.classif.rank == b.classif.rank && decide (a.seniorityDays > b.seniorityDays))

/-- Classification dominates: no seniority advantage overcomes a lower classification. -/
theorem art13_classif_dominates (a b : TransferCandidate) (h : a.classif.rank < b.classif.rank) :
    art13RanksBefore a b = false := by
  simp [art13RanksBefore]; omega

/-! ## Art. 15 — Permuta -/

structure PermutaCase where
  birth : Date
  /-- limite mínimo de idade para a aposentação (parameter, years) -/
  minRetirementAge : Nat
  request : Date
  /-- same category or one the officer may transit to -/
  sameOrTransitableCategory : Bool
  /-- acceptance date of the place obtained by a previous permuta -/
  lastPermutaAcceptance : Option Date
  deriving Repr

/-- Source: DL 343/1999 [anexo] art. 15 n.os 1-2 (vigor 1900-01-01). Permuta allowed: eligible category, more than three
years before the minimum retirement age, and two years since accepting the place of any previous permuta. -/
def art15MayPermute (c : PermutaCase) : Bool :=
  c.sameOrTransitableCategory &&
  decide ((addYears c.request 3).toDays < (addYears c.birth c.minRetirementAge).toDays) &&
  match c.lastPermutaAcceptance with
  | none => true
  | some a => yearsElapsed a c.request 2

/-! ## Art. 17 — Comunicação das vagas -/

/-- Source: DL 343/1999 [anexo] art. 17 (vigor 1900-01-01). Last day (day number) for the secretary to communicate a
vacancy to the DGSJ: five days after it occurs; no duty for vacancies the services know officially. -/
def art17Deadline (vacancy : Date) (knownOfficially : Bool) : Option Nat :=
  if knownOfficially then none else some (vacancy.toDays + 5)

/-! ## Art. 19 — Requerimentos -/

inductive Movement | annual | extraordinary
  deriving DecidableEq, Repr

/-- Source: DL 343/1999 [anexo] art. 19 n.º 4 (vigor 2016-12-01). Application window as (first, last) day numbers:
1 to 30 April for the annual movement; from publication of the notice to the 10th business day after it. -/
def art19Window (C : Law.Prazos.Cal) (mv : Movement) (year : Nat) (notice : Date) : Nat × Nat :=
  match mv with
  | .annual => ((⟨year, 4, 1⟩ : Date).toDays, (⟨year, 4, 30⟩ : Date).toDays)
  | .extraordinary => (notice.toDays, Law.Prazos.addC C.biz notice.toDays 10)

structure Application where
  movement : Movement
  year : Nat
  /-- publication of the notice (extraordinary movements) -/
  notice : Date
  /-- submission date registered by the application (n.º 5) -/
  submitted : Date
  /-- date on which the admission requirements were all met -/
  requirementsMet : Date
  /-- one request submitted for this category (n.º 2) -/
  requestForCategory : Bool
  deriving Repr

/-- Source: DL 343/1999 [anexo] art. 19 n.os 2, 4, 5, 6 (vigor 2016-12-01). The application for a category is
considered: a request for that category, submitted inside the window (otherwise liminarly rejected), with the
requirements met by the end of the window. -/
def art19Considered (C : Law.Prazos.Cal) (a : Application) : Bool :=
  let w := art19Window C a.movement a.year a.notice
  a.requestForCategory && decide (w.1 ≤ a.submitted.toDays) && decide (a.submitted.toDays ≤ w.2) &&
    decide (a.requirementsMet.toDays ≤ w.2)

/-- Source: DL 343/1999 [anexo] art. 19 n.º 3 (vigor 2016-12-01). Preferred category when applying to several: the one
indicated, or else the one designated by the DGSJ. -/
def art19PreferredCategory {α : Type} (indicated : Option α) (dgsjDesignation : α) : α :=
  indicated.getD dgsjDesignation

/-- Whatever the holiday calendar, the extraordinary window lasts at least 12 calendar days after publication. -/
theorem art19_extraordinary_at_least_12_days (C : Law.Prazos.Cal) (y : Nat) (notice : Date) :
    notice.toDays + 12 ≤ (art19Window C .extraordinary y notice).2 := by
  have h1 := (Law.Prazos.bizW_bounds notice.toDays 10 (by decide)).1
  have h2 := Law.Prazos.addC_sub C.biz Law.Prazos.bizW (Law.Prazos.biz_sub_bizW C) notice.toDays 10
  simp [art19Window]; omega

/-! ## Art. 40 — Preferências -/

inductive RequestKind | transferOrTransition | promotion | other
  deriving DecidableEq, Repr

structure PrefCase where
  /-- disponível or supranumerário who requested the post (art. 51 n.º 4, 52 n.º 3) -/
  disponivelOrSupranumerarioRequesting : Bool
  kind : RequestKind
  /-- classification in the category, if any -/
  classif : Option Classif
  peripheralComarca : Bool
  /-- commitment in the art. 19 n.º 1 request to stay three years in a peripheral comarca -/
  threeYearCommitment : Bool
  deriving Repr

/-- Source: DL 343/1999 [anexo] art. 40 a)-b) (vigor 2026-09-14); art. 52 n.º 3 (vigor 1900-01-01); art. 51 n.º 4
(vigor 2026-09-14). Preference tier (lower is better): 0 absolute preference, 1 transfer/transition unless classified
below Bom, 2 promotion to a peripheral comarca with the three-year commitment, 3 no preference. -/
def art40Tier (c : PrefCase) : Nat :=
  if c.disponivelOrSupranumerarioRequesting then 0 else
  match c.kind with
  | .transferOrTransition =>
    match c.classif with
    | some k => if k.rank < Classif.bom.rank then 3 else 1
    | none => 1
  | .promotion => if c.peripheralComarca && c.threeYearCommitment then 2 else 3
  | .other => 3

/-- A transfer requester classified Suficiente has no preference, while an unclassified one keeps preference a). -/
theorem art40_suficiente_loses_unclassified_keeps (c : PrefCase)
    (h0 : c.disponivelOrSupranumerarioRequesting = false) (hk : c.kind = .transferOrTransition) :
    art40Tier { c with classif := some .suficiente } = 3 ∧ art40Tier { c with classif := none } = 1 := by
  simp [art40Tier, h0, hk, Classif.rank]

/-! ## Art. 52 — Supranumerários -/

/-- Source: DL 343/1999 [anexo] art. 52 n.º 2 (vigor 1900-01-01). Automatic appointment to a vacancy of the category
when the commute by regular public transport does not exceed ninety minutes. -/
def art52AutoAppointment (vacancyInCategory : Bool) (commuteMinutes : Nat) : Bool :=
  vacancyInCategory && decide (commuteMinutes ≤ 90)

/-- Source: DL 343/1999 [anexo] art. 52 n.º 5 (vigor 1900-01-01); art. 51 n.º 6 (vigor 2026-09-14). The supranumerário
may be assigned to compatible services within the ninety-minute limit. -/
def art52Assignable (compatibleService : Bool) (commuteMinutes : Nat) : Bool :=
  compatibleService && decide (commuteMinutes ≤ 90)

inductive SupraStatus
  | supranumerario
  /-- appointed ex officio on the given date -/
  | appointedExOfficio (on : Date)
  | other
  deriving Repr

/-- Source: DL 343/1999 [anexo] art. 52 n.os 3-4 (vigor 1900-01-01). Absolute preference on request: while
supranumerário, and for two years after an ex officio appointment. -/
def art52AbsolutePreference (s : SupraStatus) (requested : Bool) (now : Date) : Bool :=
  requested &&
  match s with
  | .supranumerario => true
  | .appointedExOfficio d => !yearsElapsed d now 2
  | .other => false

/-- Source: DL 343/1999 [anexo] art. 52 n.º 4 (vigor 1900-01-01); art. 13 n.os 1, 3 (vigor 1900-01-01). Transfer request
allowed: a supranumerário appointed ex officio is not subject to the art. 13 waiting period. -/
def art52MayRequestTransfer (s : SupraStatus) (c : TransferCase) : Bool :=
  match s with
  | .appointedExOfficio _ => true
  | _ => art13MayRequest c

/-- An ex officio appointed supranumerário may request a transfer the day after appointment, when art. 13 alone would
refuse it. -/
theorem art52_overrides_art13_wait :
    let d : Date := ⟨2026, 1, 5⟩
    let c : TransferCase := ⟨d, ⟨2026, 1, 6⟩, false, true, false⟩
    art52MayRequestTransfer (.appointedExOfficio d) c = true ∧ art13MayRequest c = false := by decide

/-! ## Art. 54 — Comissão de serviço -/

inductive ComissaoDest
  /-- a) CSM and PGR -/
  | csmPgr
  /-- b) services of the Ministry of Justice other than court secretariats -/
  | mjServices
  /-- court secretariats (excluded by b)) -/
  | courtSecretariat
  /-- c) other State departments -/
  | otherState
  deriving DecidableEq, Repr

/-- Source: DL 343/1999 [anexo] art. 54 n.º 1 (vigor 1900-01-01). Comissão de serviço allowed when special service
reasons justify it, for the listed destinations (not court secretariats). -/
def art54Eligible (specialReasons : Bool) : ComissaoDest → Bool
  | .courtSecretariat => false
  | _ => specialReasons

/-- Source: DL 343/1999 [anexo] art. 54 n.º 3 (vigor 1900-01-01). Term in years: three unless a special rule says
otherwise (it may be ended at any time). -/
def art54TermYears (special : Option Nat) : Nat := special.getD 3

/-- Source: DL 343/1999 [anexo] art. 54 n.os 3-4 (vigor 1900-01-01). Maximum total years, `none` if unbounded: c) may be
renewed only once. -/
def art54MaxTotalYears (dest : ComissaoDest) (special : Option Nat) : Option Nat :=
  match dest with
  | .otherState => some (2 * art54TermYears special)
  | _ => none

/-- Source: DL 343/1999 [anexo] art. 54 n.º 2 (vigor 1900-01-01). Time in comissão counts as effective service in the
category or post of origin. -/
def art54EffectiveServiceDays (originDays comissaoDays : Nat) : Nat := originDays + comissaoDays

theorem art54_otherState_six_years : art54MaxTotalYears .otherState none = some 6 := rfl

/-! ## Art. 55-57 — Requisição, destacamento, restrições -/

/-- Source: DL 343/1999 [anexo] art. 57 n.º 1 (vigor 1900-01-01). May be requisitioned, seconded, appointed in comissão
or interim: at least one year of effective service in the post and not appointed provisionally. -/
def art57MayMove (effectiveServiceDaysInPost : Nat) (provisional : Bool) : Bool :=
  decide (365 ≤ effectiveServiceDaysInPost) && !provisional

/-- Source: DL 343/1999 [anexo] art. 57 n.º 2 (vigor 1900-01-01). Last day to return to the post of origin: five days
after the situation ends. -/
def art57ReturnDeadline (ended : Date) : Nat := ended.toDays + 5

/-- Source: DL 343/1999 [anexo] art. 55 n.os 1, 3 (vigor 1900-01-01); art. 57 n.º 1 (vigor 1900-01-01). Destacamento
valid: special reasons, art. 57 restrictions met, at most two periods (initial + one extension) of up to 12 months. -/
def art55DestacamentoValid (specialReasons : Bool) (serviceDays : Nat) (provisional : Bool)
    (periodsMonths : List Nat) : Bool :=
  specialReasons && art57MayMove serviceDays provisional && decide (periodsMonths.length ≤ 2) &&
    periodsMonths.all (· ≤ 12)

/-- Source: DL 343/1999 [anexo] art. 56 n.os 1-2 (vigor 1900-01-01); art. 57 n.º 1 (vigor 1900-01-01). Exceptional
destacamento to court secretariats: exceptional volume, ordinary means inadequate, officer's consent, art. 57 met, at
most two periods of up to six months. -/
def art56DestacamentoValid (exceptionalVolume ordinaryInadequate consent : Bool) (serviceDays : Nat)
    (provisional : Bool) (periodsMonths : List Nat) : Bool :=
  exceptionalVolume && ordinaryInadequate && consent && art57MayMove serviceDays provisional &&
    decide (periodsMonths.length ≤ 2) && periodsMonths.all (· ≤ 6)

/-- Source: DL 343/1999 [anexo] art. 56 n.º 1 (vigor 1900-01-01). The exceptional destacamento carries ajudas de custo
under the general law (art. 12 of DL 106/98 excluded). -/
def art56AjudasDeCusto : Bool := true

private theorem sum_le_of_all (b : Nat) : ∀ l : List Nat, l.all (· ≤ b) = true → l.sum ≤ b * l.length
  | [] , _ => by simp
  | x :: xs, h => by
    simp only [List.all_cons, Bool.and_eq_true, decide_eq_true_eq] at h
    have := sum_le_of_all b xs h.2
    simp [List.sum_cons, List.length_cons, Nat.mul_succ]; omega

/-- Totals: an ordinary destacamento lasts at most 24 months, an exceptional one at most 12. -/
theorem art55_56_max_totals (r s c v : Bool) (n : Nat) (p : Bool) (ps : List Nat) :
    (art55DestacamentoValid r n p ps = true → ps.sum ≤ 24) ∧
    (art56DestacamentoValid s c v n p ps = true → ps.sum ≤ 12) := by
  constructor
  · intro h
    simp only [art55DestacamentoValid, Bool.and_eq_true, decide_eq_true_eq] at h
    have := sum_le_of_all 12 ps h.2; omega
  · intro h
    simp only [art56DestacamentoValid, Bool.and_eq_true, decide_eq_true_eq] at h
    have := sum_le_of_all 6 ps h.2; omega

/-! ## Art. 59 — Férias, dias de descanso e dispensas -/

/-- Source: DL 343/1999 [anexo] art. 59 n.º 1 (vigor 2005-12-31). Annual vacation: the general public-service period
(parameter) plus one rest day per holiday shift worked in the previous year. -/
def art59VacationDays (generalLawDays holidayShiftsPrevYear : Nat) : Nat :=
  generalLawDays + holidayShiftsPrevYear

/-- Source: DL 343/1999 [anexo] art. 59 n.os 2-3 (vigor 2005-12-31). A vacation/rest day may be taken on `d`: during
judicial holidays, between 15 and 31 July, or otherwise if authorised for a justified or legal reason. -/
def art59DayAllowed (C : Law.Prazos.Cal) (d : Date) (justified authorised : Bool) : Bool :=
  C.fer d.toDays || (d.m == 7 && 15 ≤ d.d && d.d ≤ 31) || (justified && authorised)

/-- With the national judicial holidays, 16-31 July are already judicial holidays and 15 July is not, so the July
window of n.º 2 adds only 15 July (checked 2025-2074). -/
theorem art59_july_window_adds_only_15 : (List.range 50).all (fun i =>
    let y := 2025 + i
    !Law.Prazos.ferias (Date.toDays ⟨y, 7, 15⟩) &&
    (List.range 16).all (fun j => Law.Prazos.ferias (Date.toDays ⟨y, 7, 16 + j⟩))) := by decide +kernel

/-- A dispensa: first day number and number of consecutive days. -/
structure Dispensa where
  start : Nat
  len : Nat
  deriving Repr

/-- Consecutive dispensas (sorted by start) are separated by at least one day. -/
def separated : List Dispensa → Bool
  | a :: b :: t => decide (a.start + a.len < b.start) && separated (b :: t)
  | _ => true

/-- Source: DL 343/1999 [anexo] art. 59 n.º 6 (vigor 2005-12-31). Dispensas granted in one year are lawful: no
inconvenience for the service, at most six days, each of one or two consecutive days, not joined to each other nor to
vacation or rest days (`blocked`). -/
def art59DispensasValid (noInconvenience : Bool) (blocked : Nat → Bool) (ds : List Dispensa) : Bool :=
  noInconvenience && decide ((ds.map (·.len)).sum ≤ 6) &&
    ds.all (fun d => decide (1 ≤ d.len) && decide (d.len ≤ 2) && !blocked (d.start - 1) && !blocked (d.start + d.len))
    && separated ds

/-- Using the full six days needs at least three separate dispensas. -/
theorem art59_six_days_three_periods (ni : Bool) (bl : Nat → Bool) (ds : List Dispensa)
    (h : art59DispensasValid ni bl ds = true) (h6 : (ds.map (·.len)).sum = 6) : 3 ≤ ds.length := by
  simp only [art59DispensasValid, Bool.and_eq_true, decide_eq_true_eq] at h
  have hall : (ds.map (·.len)).all (· ≤ 2) = true := by
    have := h.1.2
    simp only [List.all_eq_true, Bool.and_eq_true, decide_eq_true_eq] at this
    simp only [List.all_eq_true, List.mem_map, decide_eq_true_eq]
    rintro _ ⟨d, hd, rfl⟩; exact (this d hd).1.1.2
  have := sum_le_of_all 2 _ hall
  simp at this; omega

/-! ## Art. 59-A — Mapas de férias -/

/-- Source: DL 343/1999 [anexo] art. 59-A n.º 3 (vigor 2005-12-31). Last day (day number) to approve the vacation map:
the 30th day before Palm Sunday (Easter − 7). -/
def art59AApprovalDeadline (y : Nat) : Nat := Law.Prazos.easter y - 7 - 30

/-- The deadline is always a Friday in February or March (checked 2000-2199). -/
theorem art59A_deadline_friday_feb_mar : (List.range 200).all (fun i =>
    let t := Date.ofDays (art59AApprovalDeadline (2000 + i))
    t.weekday == 4 && (t.m == 2 || t.m == 3)) := by decide +kernel

/-! ## Art. 60 — Livre trânsito -/

/-- Source: DL 343/1999 [anexo] art. 60 n.os 1-2 (vigor 1900-01-01). Free use of collective land/river transport on
showing the card, when in service (commuting counts); members of the COJ, inspectors and their secretaries, and the
inspection secretaries of the CSM/CSMP serve in the whole territory. -/
def art60FreeTransport (collectiveLandOrRiver showsCard inService commuting nationalRole withinArea : Bool) : Bool :=
  collectiveLandOrRiver && showsCard && (inService || commuting) && (nationalRole || withinArea)

/-- Source: DL 343/1999 [anexo] art. 60 n.º 4 (vigor 1900-01-01). Last day to return the card to the DGSJ: five days
after ceasing functions. -/
def art60CardReturnDeadline (cessation : Date) : Nat := cessation.toDays + 5

/-! ## Art. 61 — Despesas de deslocação -/

inductive MoveReason | promotion | transfer | placement | permuta | firstAppointment
  deriving DecidableEq, Repr

/-- Source: DL 343/1999 [anexo] art. 61 n.os 1-3 (vigor 1900-01-01). Right to travel/removal expenses: promotion,
transfer or placement in a court secretariat for non-disciplinary reasons; first appointment once in functions; never
for a permuta. -/
def art61Entitled (r : MoveReason) (disciplinary toCourtSecretariat inFunctions : Bool) : Bool :=
  match r with
  | .permuta => false
  | .firstAppointment => inFunctions
  | _ => !disciplinary && toCourtSecretariat

/-- Source: DL 343/1999 [anexo] art. 61 n.º 1 (vigor 1900-01-01). Amount: travel of officer and household in full,
goods within the cap of the joint despacho (parameter). -/
def art61Amount (travel goods goodsCap : Cents) : Cents := travel + min goods goodsCap

/-- Source: DL 343/1999 [anexo] art. 61 n.º 4 (vigor 1900-01-01). Reimbursement requested within three months of the
expense. -/
def art61RequestInTime (expense request : Date) : Bool :=
  decide (request.toDays ≤ (Law.Prazos.addMonths expense 3).toDays)

/-- Source: DL 343/1999 [anexo] art. 61 n.º 1 (vigor 1900-01-01). Advance payment is an option only under n.º 1, not
for first appointments (n.º 2: reimbursement). -/
def art61AdvanceAvailable (r : MoveReason) : Bool := r != .firstAppointment && r != .permuta

/-! ## Art. 62 — Passagens para férias -/

/-- Source: DL 343/1999 [anexo] art. 62 n.os 1-2 (vigor 1900-01-01). Paid passages to the mainland for vacation (officer
and household) after one year of effective service in an Autonomous Region. -/
def art62PaidPassage (inAutonomousRegion : Bool) (effectiveServiceDaysThere : Nat) : Bool :=
  inAutonomousRegion && decide (365 ≤ effectiveServiceDaysThere)

/-! ## Art. 67 — Incompatibilidades -/

inductive Kin
  | spouse
  | uniaoDeFacto
  /-- parentesco or afinidade in the direct line, degree ≥ 1 -/
  | lineal (affinity : Bool) (degree : Nat)
  /-- parentesco or afinidade in the collateral line (degree ≥ 2) -/
  | collateral (affinity : Bool) (degree : Nat)
  deriving Repr

/-- Source: DL 343/1999 [anexo] art. 67 a) (vigor 1900-01-01). A tie to a magistrate serving in the court that bars the
officer from serving there: marriage, união de facto, any degree of the direct line, collateral up to the 2nd degree. -/
def art67Bars : Kin → Bool
  | .spouse | .uniaoDeFacto => true
  | .lineal _ _ => true
  | .collateral _ d => decide (d ≤ 2)

/-- Source: DL 343/1999 [anexo] art. 67 a)-c) (vigor 1900-01-01). May serve in the court and is not acting as juror or
juiz social (general public-service incompatibilities aside). -/
def art67Compatible (tiesToMagistratesInCourt : List Kin) (actsAsJuror actsAsJuizSocial : Bool) : Bool :=
  !tiesToMagistratesInCourt.any art67Bars && !actsAsJuror && !actsAsJuizSocial

/-- Siblings (and siblings-in-law) are barred; uncles/nephews (3rd degree) and cousins (4th) are not. -/
theorem art67_collateral_cut : ∀ a : Bool,
    art67Bars (.collateral a 2) = true ∧ art67Bars (.collateral a 3) = false ∧
    art67Bars (.collateral a 4) = false := by decide

/-! ## Art. 71, 74, 78 — Classificação e antiguidade -/

/-- Source: DL 343/1999 [anexo] art. 71 n.º 1 (vigor 1900-01-01). A new classification is due (as a rule) three years
after the last one. -/
def art71Due (last now : Date) : Bool := yearsElapsed last now 3

/-- Source: DL 343/1999 [anexo] art. 71 n.º 2 (vigor 1900-01-01). The last classification is valid unless older than
three years and the delay is imputable to the officer. -/
def art71Valid (last now : Date) (delayImputable : Bool) : Bool :=
  !(decide ((addYears last 3).toDays < now.toDays) && delayImputable)

/-- Source: DL 343/1999 [anexo] art. 74 (vigor 1900-01-01). Last day (day number) to comment on the inspection report:
10 business days after notification. -/
def art74Deadline (C : Law.Prazos.Cal) (notified : Date) : Nat := Law.Prazos.addC C.biz notified.toDays 10

/-- Source: DL 343/1999 [anexo] art. 78 n.º 1 (vigor 1900-01-01). Last day (day number) for a reclamation against the
seniority lists: 30 business days after publication of the art. 77 n.º 1 announcement. -/
def art78Deadline (C : Law.Prazos.Cal) (announcement : Date) : Nat :=
  Law.Prazos.addC C.biz announcement.toDays 30

/-- Source: DL 343/1999 [anexo] art. 78 n.os 1-2 (vigor 1900-01-01). Reclamation admissible: in time and not founded
on service time or circumstances already considered in earlier lists. -/
def art78Admissible (C : Law.Prazos.Cal) (announcement filed : Date) (groundInEarlierList : Bool) : Bool :=
  decide (filed.toDays ≤ art78Deadline C announcement) && !groundInEarlierList

/-- The 30 business days are at least 40 calendar days, whatever the holiday calendar. -/
theorem art78_at_least_40_days (C : Law.Prazos.Cal) (a : Date) : a.toDays + 40 ≤ art78Deadline C a := by
  have h1 := (Law.Prazos.bizW_bounds a.toDays 30 (by decide)).1
  have h2 := Law.Prazos.addC_sub C.biz Law.Prazos.bizW (Law.Prazos.biz_sub_bizW C) a.toDays 30
  simp [art78Deadline]; omega

/-! ## Art. 81, 84 — Progressão e remuneração -/

/-- Source: DL 343/1999 [anexo] art. 81 n.º 1 (vigor 1900-01-01). Progression to the next escalão after three years in
the current one. -/
def art81MayProgress (yearsInEscalao : Nat) : Bool := decide (3 ≤ yearsInEscalao)

/-- Source: DL 343/1999 [anexo] art. 81 n.os 2-3 (vigor 1900-01-01). Escalão on returning to the category of origin
after a comissão ends: the one normal progression gives (one step per three years, capped at the top escalão). -/
def art81ReturnEscalao (topEscalao escalaoAtStart yearsSinceLastStep : Nat) : Nat :=
  min topEscalao (escalaoAtStart + yearsSinceLastStep / 3)

/-- Returning never lowers the escalão (if it was within the scale). -/
theorem art81_return_not_lower (top e y : Nat) (h : e ≤ top) : e ≤ art81ReturnEscalao top e y := by
  unfold art81ReturnEscalao; omega

/-- First position (counting from `i`) of an element satisfying `p`. -/
def firstIdx (p : Nat → Bool) : List Nat → Nat → Option Nat
  | [], _ => none
  | x :: xs, i => if p x then some i else firstIdx p xs (i + 1)

/-- Source: DL 343/1999 [anexo] art. 84 n.º 1 (vigor 1900-01-01). Escalão of the STS category paid to a secretário de
justiça in a secretaria-geral: escalão 1 if current pay is below its index, otherwise the escalão with the nearest
index strictly above current pay (`stsIndices` ascending, escalão 1 first). -/
def art84Escalao (stsIndices : List Nat) (current : Nat) : Option Nat :=
  match stsIndices with
  | [] => none
  | e1 :: _ => if current < e1 then some 1 else firstIdx (fun x => decide (current < x)) stsIndices 1

/-- Weak reading of art. 84 n.º 1 b): nearest index equal to or above current pay. -/
def art84EscalaoWeak (stsIndices : List Nat) (current : Nat) : Option Nat :=
  match stsIndices with
  | [] => none
  | e1 :: _ => if current < e1 then some 1 else firstIdx (fun x => decide (current ≤ x)) stsIndices 1

/-- Source: DL 343/1999 [anexo] art. 84 n.º 2 (vigor 1900-01-01). Progression runs separately in the category held and
in the category by which the officer is paid, each under art. 81 n.º 1. -/
def art84Progress (yearsHeldCat yearsPaidCat : Nat) : Bool × Bool :=
  (art81MayProgress yearsHeldCat, art81MayProgress yearsPaidCat)

/-- At pay equal to the escalão-1 index the readings differ: strict gives escalão 2, weak keeps escalão 1. -/
theorem art84_readings_differ (e1 e2 : Nat) (rest : List Nat) (h : e1 < e2) :
    art84Escalao (e1 :: e2 :: rest) e1 = some 2 ∧ art84EscalaoWeak (e1 :: e2 :: rest) e1 = some 1 := by
  simp [art84Escalao, art84EscalaoWeak, firstIdx, h]

/-- Pay above every STS index leaves b) without an answer. -/
theorem art84_no_escalao_above_top : art84Escalao [100, 200, 300] 300 = none := by decide

/-! ## Art. 91, 92 — Efeitos das penas -/

inductive Penalty
  | suspension (days : Nat)
  | inactivity (days : Nat)
  deriving Repr

structure DisciplinaryCase where
  penalty : Penalty
  factsWhileInterim : Bool
  /-- the decision states that the officer cannot remain without loss of prestige -/
  cannotRemain : Bool
  /-- end of the practice of the infraction -/
  infractionEnd : Date
  deriving Repr

/-- Source: DL 343/1999 [anexo] art. 91 c) (vigor 1900-01-01); art. 92 (vigor 1900-01-01). Years of bar on promotion and
access exams: one for suspension above 120 days, two for inactivity, none otherwise. -/
def barYears : Penalty → Option Nat
  | .suspension d => if 120 < d then some 1 else none
  | .inactivity _ => some 2

/-- Source: DL 343/1999 [anexo] art. 91 a)-b) (vigor 1900-01-01); art. 92 (vigor 1900-01-01). Interim ends if the facts
were committed while interim; transfer when the decision says the officer cannot remain. -/
def art91EndsInterim (c : DisciplinaryCase) : Bool := c.factsWhileInterim
def art91Transfer (c : DisciplinaryCase) : Bool := c.cannotRemain

/-- Source: DL 343/1999 [anexo] art. 91 c) (vigor 1900-01-01); art. 92 (vigor 1900-01-01). Promotion/access barred on
`t`: between the end of the infraction and the end of the bar counted from it. -/
def art91Barred (c : DisciplinaryCase) (t : Date) : Bool :=
  match barYears c.penalty with
  | none => false
  | some k => decide (c.infractionEnd.toDays ≤ t.toDays) && decide (t.toDays < (addYears c.infractionEnd k).toDays)

/-- Cliff: 120 days of suspension carry no bar, 121 days a year's bar. -/
theorem art91_cliff_120 : barYears (.suspension 120) = none ∧ barYears (.suspension 121) = some 1 := by decide

/-- Finding that depends on the reading: if the bar of art. 91 c) must have effect after the
decision, when the decision comes once the bar (counted from the infraction) has run, the officer is
never barred from then on. No defect if it is about the promotions pending under art. 93. -/
theorem art91_bar_spent_before_decision (c : DisciplinaryCase) (decision : Date) (k : Nat)
    (hk : barYears c.penalty = some k) (hd : (addYears c.infractionEnd k).toDays ≤ decision.toDays) :
    ∀ t : Date, decision.toDays ≤ t.toDays → art91Barred c t = false := by
  intro t ht
  simp [art91Barred, hk]; omega

/-- Concrete case: suspension of 180 days for an infraction ending 2025-03-01, decided 2026-04-01: no bar at all after
the decision. -/
example : art91Barred ⟨.suspension 180, false, false, ⟨2025, 3, 1⟩⟩ ⟨2026, 4, 1⟩ = false := by decide

/-! ## Art. 96 — Suspensão preventiva -/

/-- Source: DL 343/1999 [anexo] art. 96 n.os 1, 3 (vigor 1900-01-01). Preventive suspension lawful: strong indications
that at least suspension will be imposed, continued service prejudicial (to the inquiry, the service, or the
function's prestige), and no more than 120 days. -/
def art96Lawful (strongIndicationAtLeastSuspension prejudicial : Bool) (days : Nat) : Bool :=
  strongIndicationAtLeastSuspension && prejudicial && decide (days ≤ 120)

/-- Source: DL 343/1999 [anexo] art. 96 n.os 3-4 (vigor 1900-01-01). Exercise pay lost during the suspension (service
time still counts); after the final decision it is repaid or taken into account by the competent entity. -/
def art96LostExercisePay (dailyExercisePay : Cents) (days : Nat) : Cents := dailyExercisePay * days

/-- Source: DL 343/1999 [anexo] art. 96 n.º 3 (vigor 1900-01-01). Service time is not affected. -/
def art96CountedServiceDays (serviceDays suspensionDays : Nat) : Nat := serviceDays + suspensionDays

end Law.Acts.DL_343_1999.P013
