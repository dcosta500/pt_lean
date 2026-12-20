import Law.Common
import Law.Estrada.Codigo

/-!
# DL 113/2026 — tests of automated-driving (SAC) and connectivity systems on public roads, batch 007

## Articles formalized (all, [corpo])
7 (6-year licence, clean 5-year record), 9 (alcohol limits 0,2 / 0,5 g/l, 10 days to name a new driver),
10 (3-hour periods, 1-hour rest), 17 n.º 3 (CPA extension up to one year, with the applicant's consent),
19 n.ºs 3–4 (road manager: 10 working days; IMT recognition: 45 days), 20 (speed limits −20 km/h with a
20 km/h floor and dispensation; reporting regime; data retention), 21 (connectivity tests: prior
communication, ≥ 15 days notice, report within 30 days, vehicle/crew requirements), 22 (stop after an
accident, report within 24 hours, report contents), 23 (provisional suspension: grounds, durations
15 days / 15–30 days, IMT decision within 10 days, no circulation while suspended or while revocation is
pending), 24 (revocation grounds; one-year bar), 26 (coima frames by paragraph and infractor;
grave/leve), 31 (split of coimas 20/20/20/40), 36 (entry into force 30 days after publication).
Arts. 17 n.ºs 1–2, 19 n.ºs 1–2, 5–6, 20 n.ºs 1–2 are procedural/organisational and are covered only as
named inputs (they appear in the `Source:` lines of the definitions that carry them).

## Modelling choices and readings
* Units: TAS in mg/l of blood (0,2 g/l = `200`), as in `Law.Estrada.Codigo`; speeds in km/h; money in
  cents; durations in minutes (art. 10), hours (art. 22) or day numbers (`Nat`) unless a `Date` is needed.
* Art. 7 n.º 2 "averbado … a prática de qualquer crime ou contraordenação, nos últimos cinco anos": it is
  not clear whether the five years run on the date of the practice or of the averbamento; each record
  carries the date the caller chooses. A record exactly five years old is treated as outside the window.
  Which category "mais se aproxima" (n.º 1) is a judgment: the caller supplies that licence's date.
* Art. 9 n.º 2 reduces the CE art. 81 n.º 6 edges exactly as CE art. 81 n.º 7 does for its listed
  drivers: `sacBand_eq_especial` proves the SAC band equals `Codigo.alcCoimaBand .especial`.
* Art. 9 n.º 3 / 19 / 20 n.º 6 / 21 / 23: the articles do not say how days are counted (calendar vs
  working days) except where they say "úteis" (art. 19 n.º 3); days are plain day counts, and art. 19 n.º 3
  uses a working-day calendar given as input.
* Art. 10: no total daily cap, despite the heading "Limites diários": a valid schedule has
  4·work ≤ 3·span + 3 h (`work_bound`), so up to 18 h of work fit in one day (`eighteen_hours_valid`).
  Headings are not normative: note, not finding.
* Art. 17 n.º 3 "por períodos sucessivos até ao limite de um ano": read as the total of the extensions
  ≤ 12 months.
* Art. 20 n.º 4 "não pode importar um limite máximo … inferior a 20 km/h": main reading = the floor caps
  the reduction (a limit already ≤ 20 km/h is left unchanged); the literal max(L − 20, 20) would *raise*
  such limits to 20. `speed_readings_differ`: the readings part exactly when L < 20. Note.
* Art. 20 n.º 6: for tests longer than a month the reports are monthly; whether a final report within
  10 days is still due is not said (`ReportRegime.monthly` leaves it open). "Um mês" = calendar month.
* Art. 22 n.º 2: the 24 hours are counted from the occurrence (the text gives no other trigger).
* Art. 23 n.º 4 a): the suspension lasts until compliance; the 15 days are the compliance deadline
  (late compliance opens art. 24 n.º 1 b)). Art. 24 n.º 1 b) "no termo do prazo máximo da suspensão" for
  grounds b)/c): the period fixed by IMT or the statutory 30 days; both are encoded
  (`revocationFrom`), they part whenever IMT fixed fewer than 30 days.
* Art. 24 n.º 1 a) names only "incidente grave" (not "acidente", unlike art. 23 n.º 1 b)); an accident
  still leads to revocation through suspension and 24 n.º 1 b). Note.
* Art. 26: e) gives one frame (250–1250 €) whoever the infractor, so a company failing the art. 21 n.º 5
  connectivity report risks far less than one failing the art. 20 n.º 6 SAC report (4000–20 000 €)
  (`conn_report_cheaper`); a policy choice, note. All frames are max = 5 × min (`frames_ratio_five`).
* Art. 36: 30 days counted from the day after publication (2026-06-08), giving 2026-07-08. The DB
  "vigor 1900-01-01" of every article is a DB artefact.

## Findings
* `sac_band_class_mismatch`: depends on the reading. Art. 9 n.º 2 lowers to 0,2 g/l and 0,5 g/l, for
  the SAC test driver and the operator, «Os limites de 0,5 g/l e 0,8 g/l de taxa de álcool no sangue
  estabelecidos no n.º 6 do artigo 81.º do Código da Estrada […], sendo a violação destes limites
  punida nos termos do Código da Estrada e legislação complementar». CE arts. 145 n.º 1 l) and 146
  j), which classify the offence, do not name them.
  - only the edges of the coima change: whoever is in no CE art. 81 n.º 3 category is fined at
    0,2–0,5 g/l under 81 n.º 6 a) (250–1250 €), but the offence is neither grave nor muito grave,
    hence leve by CE 136 n.º 2 (no inibição de conduzir, no points); at 0,5–0,8 g/l the coima is
    that of 81 n.º 6 b) (500–2500 €) but the classification only grave, while for every driver that
    the CE lists band b) is muito grave (`Codigo.alc_coima_matches_class`);
  - «punida nos termos do Código da Estrada» brings the classification too, which follows the
    reduced limits as it does for the drivers that the CE lists. No defect.

## Left out
None. The procedural paragraphs covered only as named inputs are listed under the articles
formalized.
-/

namespace Law.Acts.DL_113_2026.P007

open Law
open Law.Estrada

/-! ## Calendar helpers -/

/-- Same day and month, `k` years later (no 29 February normalisation; only used for comparisons). -/
def addYears (t : Date) (k : Nat) : Date := { t with y := t.y + k }

/-- Same day and month, `k` years earlier. -/
def subYears (t : Date) (k : Nat) : Date := { t with y := t.y - k }

/-- Same day, `k` months later. -/
def addMonths (t : Date) (k : Nat) : Date :=
  let m0 := t.m - 1 + k
  { t with y := t.y + m0 / 12, m := m0 % 12 + 1 }

/-! ## Art. 7 — driver and operator qualifications -/

/-- A driver or operator as seen by art. 7. -/
structure Person where
  /-- Date since which the person holds a licence for the class/type/category of the test vehicle (or,
  for an unhomologated vehicle, of the closest one — a judgment supplied by the caller); `none` = none. -/
  licenceSince : Option Date
  /-- Dates of the crimes / contraordenações recorded in the RIC (date of practice or of averbamento,
  as the caller reads n.º 2). -/
  records : List Date

/-- Source: DL 113/2026 [corpo] art. 7 n.º 1 (vigor 1900-01-01). "há pelo menos seis anos". -/
def licenceYears : Nat := 6
/-- Source: DL 113/2026 [corpo] art. 7 n.º 2 (vigor 1900-01-01). "nos últimos cinco anos". -/
def cleanYears : Nat := 5

/-- Source: DL 113/2026 [corpo] art. 7 n.ºs 1–2 (vigor 1900-01-01). Licence held ≥ 6 years and no crime or
contraordenação recorded in the last 5 years. -/
def qualifies (p : Person) (today : Date) : Bool :=
  (match p.licenceSince with
   | some s => (addYears s licenceYears).key ≤ today.key
   | none => false) &&
  p.records.all (fun r => r.key ≤ (subYears today cleanYears).key)

/-- Source: DL 113/2026 [corpo] art. 7 (vigor 1900-01-01). Both "o condutor e o operador" must qualify. -/
def crewQualifies (driver operator : Person) (today : Date) : Bool :=
  qualifies driver today && qualifies operator today

/-- A licence that is one day short of six years does not qualify, whatever the record. -/
example : qualifies ⟨some ⟨2020, 7, 9⟩, []⟩ ⟨2026, 7, 8⟩ = false ∧
    qualifies ⟨some ⟨2020, 7, 8⟩, []⟩ ⟨2026, 7, 8⟩ = true := by decide

/-! ## Art. 9 — alcohol -/

/-- Unreduced CE coima edges 0,5 g/l and 0,8 g/l and the upper edge 1,2 g/l (mg/l).
Source: Lei 72/2013 [anexo] art. 81 n.º 6 a), b) (vigor 2021-01-08) "igual ou superior a 0,5 g/l e inferior
a 0,8 g/l"; "igual ou superior a 0,8 g/l e inferior a 1,2 g/l". -/
def ceLowA : Nat := 500
def ceLowB : Nat := 800
def ceHi : Nat := 1200

/-- Reduced edges for the SAC test driver / supervising operator.
Source: DL 113/2026 [corpo] art. 9 n.º 2 (vigor 1900-01-01) "Os limites de 0,5 g/l e 0,8 g/l … são reduzidos,
respetivamente, para 0,2 g/l e 0,5 g/l para o condutor de veículo em testes ou para o operador". -/
def sacLowA : Nat := 200
def sacLowB : Nat := 500

/-- Source: DL 113/2026 [corpo] art. 9 n.ºs 1–2 (vigor 1900-01-01). CE art. 81 n.º 6 band for an SAC
driver/operator with TAS `t` (0 none, 1 = a), 2 = b), 3 = beyond 81 n.º 6). -/
def sacBand (t : Nat) : Nat :=
  if ceHi ≤ t then 3 else if sacLowB ≤ t then 2 else if sacLowA ≤ t then 1 else 0

/-- The SAC band is exactly the CE art. 81 n.º 7 band of the CE-listed drivers. -/
theorem sacBand_eq_especial (t : Nat) : sacBand t = Codigo.alcCoimaBand .especial t := by
  unfold sacBand Codigo.alcCoimaBand
  simp only [ceHi, sacLowA, sacLowB, Codigo.crimeT, Codigo.coimaLowA, Codigo.coimaLowB]

/-- Finding that depends on the reading: if art. 9 n.º 2 changes only the edges of the coima, then
for an SAC driver not otherwise in a CE-listed category (`Codigo.Driver.comum` in CE 145 l) / 146
j)) the coima and the classification come apart: 0,2–0,5 g/l is fined but unclassified (leve), and
0,5–0,8 g/l gets the band-b) coima but only a grave classification. No defect if the referral to the
CE brings the classification with the reduced limits. -/
theorem sac_band_class_mismatch :
    (∀ t, 200 ≤ t → t < 500 → sacBand t = 1 ∧ Codigo.alcClass .comum t = 0) ∧
    (∀ t, 500 ≤ t → t < 800 → sacBand t = 2 ∧ Codigo.alcClass .comum t = 2) := by
  refine ⟨fun t h1 h2 => ?_, fun t h1 h2 => ?_⟩ <;>
  · unfold sacBand Codigo.alcClass
    simp only [ceHi, sacLowA, sacLowB, Codigo.crimeT, Codigo.mgLo, Codigo.graveLo]
    constructor <;> split <;> (try omega) <;> split <;> (try omega) <;> (try split) <;> omega

/-- Source: DL 113/2026 [corpo] art. 9 n.º 3 (vigor 1900-01-01). After a violation of the n.º 2 limits, IMT
notifies the licensed entity, which has 10 days from the notification to name a new driver/operator. -/
def newDriverDays : Nat := 10

/-- Source: DL 113/2026 [corpo] art. 9 n.º 3 (vigor 1900-01-01). `some due` when the TAS triggered n.º 3. -/
def newDriverDue (t notified : Nat) : Option Nat :=
  if sacLowA ≤ t then some (notified + newDriverDays) else none

/-! ## Art. 10 — working periods -/

/-- A working period, in minutes. -/
structure Period where
  start : Nat
  stop : Nat

/-- Source: DL 113/2026 [corpo] art. 10 (vigor 1900-01-01). Periods ≤ 3 h, rests between them ≥ 1 h. -/
def maxPeriod : Nat := 180
def minRest : Nat := 60

/-- Source: DL 113/2026 [corpo] art. 10 (vigor 1900-01-01) "períodos com duração superior a três horas …
intervalo de descanso … não inferior a uma hora". Schedule in chronological order. -/
def validSchedule : List Period → Bool
  | [] => true
  | [p] => p.start ≤ p.stop && p.stop - p.start ≤ maxPeriod
  | p :: q :: rest =>
      p.start ≤ p.stop && p.stop - p.start ≤ maxPeriod && p.stop + minRest ≤ q.start &&
        validSchedule (q :: rest)

def work : List Period → Nat
  | [] => 0
  | p :: rest => (p.stop - p.start) + work rest

def lastStop : Period → List Period → Nat
  | p, [] => p.stop
  | _, q :: rest => lastStop q rest

theorem lastStop_ge (p : Period) (ps : List Period) (h : validSchedule (p :: ps) = true) :
    p.start ≤ p.stop ∧ p.stop ≤ lastStop p ps := by
  induction ps generalizing p with
  | nil => simp only [validSchedule, Bool.and_eq_true, decide_eq_true_eq] at h; simp [lastStop]; omega
  | cons q rest ih =>
    simp only [validSchedule, Bool.and_eq_true, decide_eq_true_eq] at h
    have := ih q h.2
    simp only [lastStop]; omega

/-- Any valid schedule: 4 · work ≤ 3 · (span) + 180 min. The only cap is the 3 h / 1 h rhythm. -/
theorem work_bound (p : Period) (ps : List Period) (h : validSchedule (p :: ps) = true) :
    4 * work (p :: ps) ≤ 3 * (lastStop p ps - p.start) + 180 := by
  induction ps generalizing p with
  | nil =>
    simp only [validSchedule, Bool.and_eq_true, decide_eq_true_eq, maxPeriod] at h
    simp only [work, lastStop]; omega
  | cons q rest ih =>
    have h' := h
    simp only [validSchedule, Bool.and_eq_true, decide_eq_true_eq, maxPeriod, minRest] at h
    have ih' := ih q h.2
    have hq := lastStop_ge q rest h.2
    simp only [work, lastStop] at *
    omega

/-- Six 3-hour periods with 1-hour rests: 18 hours of work inside one 24-hour day are lawful. -/
theorem eighteen_hours_valid :
    let s := [⟨0, 180⟩, ⟨240, 420⟩, ⟨480, 660⟩, ⟨720, 900⟩, ⟨960, 1140⟩, ⟨1200, 1380⟩]
    validSchedule s = true ∧ work s = 1080 ∧ lastStop ⟨0, 180⟩ s.tail ≤ 1440 := by decide

/-! ## Art. 17 n.º 3 — extension of the conference deadline -/

/-- Source: DL 113/2026 [corpo] art. 17 n.º 3 (vigor 1900-01-01). Extensions (months) of the CPA art. 81 n.º 1
period: only with the applicant's agreement, successive, total ≤ one year. -/
def extensionsOk (applicantAgrees : Bool) (exts : List Nat) : Bool :=
  exts.isEmpty || (applicantAgrees && exts.foldl (· + ·) 0 ≤ 12)

/-! ## Art. 19 — recognition of foreign licences -/

/-- Day reached after `k` working days counted from day `d` (exclusive), searching at most `fuel` days. -/
def addWorkdays (isWork : Nat → Bool) (d k : Nat) : (fuel : Nat) → Nat
  | 0 => d
  | f + 1 => if k = 0 then d else
      if isWork (d + 1) then addWorkdays isWork (d + 1) (k - 1) f else addWorkdays isWork (d + 1) k f

/-- Monday–Friday calendar without holidays, day 0 = Monday (for the example theorem only). -/
def monFri (d : Nat) : Bool := d % 7 < 5

/-- Source: DL 113/2026 [corpo] art. 19 n.º 3 (vigor 1900-01-01). The road manager answers within 10 working
days of receipt of the request; working days per the `isWork` calendar (holidays are an input). -/
def managerDue (isWork : Nat → Bool) (receipt : Nat) : Nat := addWorkdays isWork receipt 10 400

/-- Source: DL 113/2026 [corpo] art. 19 n.ºs 2, 4–6 (vigor 1900-01-01). IMT recognises within 45 days of
receipt of the electronic request; the decision must mention the mutual agreement when one applies. -/
def recognitionDue (receipt : Nat) : Nat := receipt + 45

/-- With a Mon–Fri calendar the manager's answer is due within 14 days, well inside IMT's 45 (the
calendar is 7-periodic, so one week of start days covers every case). -/
theorem manager_before_imt : ∀ s, s < 7 → managerDue monFri s ≤ s + 14 ∧ s + 14 < recognitionDue s := by
  decide

/-! ## Art. 20 — SAC tests -/

/-- Source: DL 113/2026 [corpo] art. 20 n.ºs 3–5 (vigor 1900-01-01). Speed limit `L` (CE art. 27 n.º 1 or a
sign under CE art. 28 n.º 1 b)) for a vehicle under test: −20 km/h, never below 20 km/h (main reading: a
limit already ≤ 20 is kept), unless the licence dispenses the reduction. -/
def reducedLimit (L : Nat) (dispensed : Bool) : Nat :=
  if dispensed then L else if L ≤ 20 then L else max (L - 20) 20

/-- Literal alternative of n.º 4: the floor raises any lower result to 20 km/h. -/
def reducedLimitLit (L : Nat) (dispensed : Bool) : Nat :=
  if dispensed then L else max (L - 20) 20

theorem reduced_le (L : Nat) (d : Bool) : reducedLimit L d ≤ L := by
  unfold reducedLimit; cases d <;> simp <;> (try split) <;> omega

theorem reduced_floor (L : Nat) (d : Bool) : min L 20 ≤ reducedLimit L d := by
  unfold reducedLimit; cases d <;> simp <;> (try split) <;> omega

theorem reduced_full (L : Nat) (h : 40 ≤ L) : reducedLimit L false = L - 20 := by
  simp only [reducedLimit, Bool.false_eq_true, ite_false]
  rw [if_neg (by omega)]; omega

theorem speed_readings_differ (L : Nat) :
    reducedLimit L false ≠ reducedLimitLit L false ↔ L < 20 := by
  simp only [reducedLimit, reducedLimitLit, Bool.false_eq_true, ite_false]
  by_cases h : L ≤ 20 <;> simp only [h, ite_true, ite_false] <;> omega

/-- Excess over the reduced limit (fed to the CE art. 27 n.º 2 bands, `Codigo.band`). -/
def sacExcess (v L : Nat) (dispensed : Bool) : Nat := v - reducedLimit L dispensed

theorem sac_excess_ge (v L : Nat) (d : Bool) :
    v - L ≤ sacExcess v L d := by
  have := reduced_le L d; unfold sacExcess; omega

/-- Reporting regime of art. 20 n.º 6. -/
inductive ReportRegime
  | single (due : Date)
  | monthly
  deriving DecidableEq, Repr

/-- Source: DL 113/2026 [corpo] art. 20 n.º 6 (vigor 1900-01-01). Report on accidents, unplanned interventions
and complaints: within 10 days of the end of the test period, or monthly if the period exceeds a month. -/
def reportRegime (start stop : Date) : ReportRegime :=
  if (addMonths start 1).key < stop.key then .monthly else .single (stop.addDays 10)

/-- Source: DL 113/2026 [corpo] art. 20 n.º 7 a) (vigor 1900-01-01). Data kept until the prescription of the
contraordenação procedures, or, after an accident / serious incident with criminal liability, until the end
of that process (`none` while it is pending). -/
def retainUntil (prescription : Date) (criminal : Bool) (processEnd : Option Date) : Option Date :=
  if criminal then processEnd else some prescription

/-- Source: DL 113/2026 [corpo] art. 20 n.ºs 1–2, 7 b)–c) (vigor 1900-01-01). Duties of the licensed entity
during tests (inputs: observing the licence, authenticated copy carried and shown, data supplied on request
and sent in open machine-readable formats). -/
def testDutiesOk (followsLicence copyCarried dataOnRequest openFormats : Bool) : Bool :=
  followsLicence && copyCarried && dataOnRequest && openFormats

/-! ## Art. 21 — connectivity tests -/

structure ConnTest where
  priorCommunication : Bool
  homologated : Bool
  registered : Bool
  hasDriver : Bool
  hasCommsOperator : Bool
  infoDay : Nat
  startDay : Nat
  endDay : Nat
  reportDay : Nat

/-- Source: DL 113/2026 [corpo] art. 21 n.º 4 (vigor 1900-01-01). Notice ≥ 15 days to IMT and police. -/
def connNoticeDays : Nat := 15
/-- Source: DL 113/2026 [corpo] art. 21 n.º 5 (vigor 1900-01-01). Report to ANSR and IMT within 30 days. -/
def connReportDays : Nat := 30

/-- Source: DL 113/2026 [corpo] art. 21 n.ºs 1–5 (vigor 1900-01-01). All requirements of a connectivity test. -/
def connOk (c : ConnTest) : Bool :=
  c.priorCommunication && c.homologated && c.registered && c.hasDriver && c.hasCommsOperator &&
  c.infoDay + connNoticeDays ≤ c.startDay && c.reportDay ≤ c.endDay + connReportDays

/-! ## Art. 22 — accident or serious incident -/

/-- Source: DL 113/2026 [corpo] art. 22 n.º 1 (vigor 1900-01-01). After an accident the vehicle may move only
to comply with CE art. 87 n.º 1 (input); the police must be called at once. -/
def mayProceed (accident art87Purpose : Bool) : Bool := !accident || art87Purpose

/-- Source: DL 113/2026 [corpo] art. 22 n.º 2 (vigor 1900-01-01). Report to IMT and road manager within
24 hours (hour count from the occurrence). -/
def accidentReportDueHour (occurrence : Nat) : Nat := occurrence + 24

/-- Source: DL 113/2026 [corpo] art. 22 n.º 2 a)–g) (vigor 1900-01-01). The report must contain all seven items. -/
def reportComplete (dateTimePlace dynControl trafficRoad performance sensors v2x identity : Bool) : Bool :=
  dateTimePlace && dynControl && trafficRoad && performance && sensors && v2x && identity

/-! ## Art. 23 — provisional suspension -/

inductive Ground
  | noCopyShown  -- n.º 1 a)
  | accident     -- n.º 1 b)
  | notSafe      -- n.º 1 c)
  deriving DecidableEq, Repr

/-- Source: DL 113/2026 [corpo] art. 23 n.º 4 a)–b) (vigor 1900-01-01). a): compliance due within 15 days;
b)/c): IMT fixes 15 to 30 days from the communication. -/
def complianceDays : Nat := 15
def fixedMin : Nat := 15
def fixedMax : Nat := 30

def fixedOk (g : Ground) (fixed : Nat) : Bool :=
  match g with
  | .noCopyShown => true
  | _ => fixedMin ≤ fixed && fixed ≤ fixedMax

/-- Source: DL 113/2026 [corpo] art. 23 n.ºs 4, 7, 8 (vigor 1900-01-01). Is the licence (or recognition)
suspended on `day`? `comm` = day of communication; `complied` = day the missing copy was shown;
`fixed` = days fixed by IMT; `revPending` = revocation procedure pending (n.º 7). -/
def suspended (g : Ground) (comm : Nat) (complied : Option Nat) (fixed : Nat) (revPending : Bool)
    (day : Nat) : Bool :=
  comm ≤ day &&
    (revPending ||
      match g with
      | .noCopyShown => match complied with | some c => day < c | none => true
      | _ => day < comm + fixed)

/-- Source: DL 113/2026 [corpo] art. 23 n.º 6 (vigor 1900-01-01). No circulation while suspended. -/
def mayCirculate (g : Ground) (comm : Nat) (complied : Option Nat) (fixed : Nat) (revPending : Bool)
    (day : Nat) : Bool :=
  !suspended g comm complied fixed revPending day

/-- Source: DL 113/2026 [corpo] art. 23 n.º 5 (vigor 1900-01-01). IMT fixes the period and opens revocation
if applicable within 10 days of the notification. -/
def imtDecisionDue (notified : Nat) : Nat := notified + 10

/-- With grounds b)/c) and a lawful period, the vehicle is off the road for at least 15 days and at most
30 (absent a pending revocation). -/
theorem suspension_bounds (g : Ground) (hg : g ≠ .noCopyShown) (comm fixed : Nat)
    (hf : fixedOk g fixed = true) :
    (∀ k, k < 15 → mayCirculate g comm none fixed false (comm + k) = false) ∧
    mayCirculate g comm none fixed false (comm + 30) = true := by
  cases g with
  | noCopyShown => exact absurd rfl hg
  | accident | notSafe =>
    simp only [fixedOk, fixedMin, fixedMax, Bool.and_eq_true, decide_eq_true_eq] at hf
    refine ⟨fun k hk => ?_, ?_⟩ <;> simp [mayCirculate, suspended] <;> omega

/-! ## Art. 24 — revocation -/

/-- Readings of "termo do prazo máximo da suspensão" for grounds b)/c). -/
inductive MaxReading | fixedTerm | statutory30
  deriving DecidableEq, Repr

/-- Source: DL 113/2026 [corpo] art. 24 n.º 1 b) (vigor 1900-01-01), with art. 23 n.º 4. First day on which
revocation under 24 n.º 1 b) is possible, if the reasons persist. -/
def revocationFrom (g : Ground) (comm fixed : Nat) (r : MaxReading) : Nat :=
  match g, r with
  | .noCopyShown, _ => comm + complianceDays
  | _, .fixedTerm => comm + fixed
  | _, .statutory30 => comm + fixedMax

theorem revocation_readings_differ (g : Ground) (hg : g ≠ .noCopyShown) (comm fixed : Nat) :
    revocationFrom g comm fixed .fixedTerm ≠ revocationFrom g comm fixed .statutory30 ↔ fixed ≠ 30 := by
  cases g with
  | noCopyShown => exact absurd rfl hg
  | accident | notSafe => simp [revocationFrom, fixedMax]

/-- Source: DL 113/2026 [corpo] art. 24 n.º 1 (vigor 1900-01-01). IMT may revoke: a) breach that contributed or
may contribute to a serious incident; b) at the end of the maximum suspension if its reasons persist. -/
def mayRevoke (breachContributing : Bool) (day maxEnd : Nat) (reasonsPersist : Bool) : Bool :=
  breachContributing || (maxEnd ≤ day && reasonsPersist)

/-- Source: DL 113/2026 [corpo] art. 24 n.º 2 (vigor 1900-01-01). After revocation of a licence or of a
recognition, no new licence for the same entity within one year. -/
def mayIssueNew (lastRevocation : Option Date) (today : Date) : Bool :=
  match lastRevocation with
  | none => true
  | some r => (addYears r 1).key ≤ today.key

/-! ## Art. 26 — contraordenações -/

inductive Infractor | singular | coletiva
  deriving DecidableEq, Repr

inductive Alinea | a | b | c | d | e
  deriving DecidableEq, Repr

/-- Source: DL 113/2026 [corpo] art. 26 n.º 2 a)–e) (vigor 1900-01-01). Coima frames (min, max) in cents:
a) 600–3000 € / 8000–40 000 €; b) 300–1500 € / 4000–20 000 €; c) 150–750 € / 2000–10 000 €;
d) 600–3000 €; e) 250–1250 € (d) and e) do not distinguish the infractor). -/
def frame : Alinea → Infractor → Cents × Cents
  | .a, .singular => (60000, 300000)
  | .a, .coletiva => (800000, 4000000)
  | .b, .singular => (30000, 150000)
  | .b, .coletiva => (400000, 2000000)
  | .c, .singular => (15000, 75000)
  | .c, .coletiva => (200000, 1000000)
  | .d, _ => (60000, 300000)
  | .e, _ => (25000, 125000)

/-- Provisions whose violation art. 26 n.º 2 sanctions. -/
inductive Prov
  | a5n1 | a6n2 | a11n3 | a20n1 | a20n7a | a22n2 | a23n6   -- a)
  | a20n2 | a20n6                                         -- b)
  | a20n7b | a20n7c                                       -- c)
  | a22n1                                                 -- d)
  | a8n1 | a8n2 | a8n3 | a10 | a21n1 | a21n3 | a21n4 | a21n5  -- e)
  deriving DecidableEq, Repr

/-- Source: DL 113/2026 [corpo] art. 26 n.º 2 a)–e) (vigor 1900-01-01). Which alínea sanctions each provision. -/
def alineaOf : Prov → Alinea
  | .a5n1 | .a6n2 | .a11n3 | .a20n1 | .a20n7a | .a22n2 | .a23n6 => .a
  | .a20n2 | .a20n6 => .b
  | .a20n7b | .a20n7c => .c
  | .a22n1 => .d
  | .a8n1 | .a8n2 | .a8n3 | .a10 | .a21n1 | .a21n3 | .a21n4 | .a21n5 => .e

/-- Source: DL 113/2026 [corpo] art. 26 n.ºs 3–4 (vigor 1900-01-01). Grave (with accessory loss of the vehicle):
art. 5 n.º 1 and art. 23 n.º 6; every other one is leve (coima only). -/
def grave : Prov → Bool
  | .a5n1 | .a23n6 => true
  | _ => false

def coimaFrame (p : Prov) (i : Infractor) : Cents × Cents := frame (alineaOf p) i

theorem frames_ratio_five : ∀ al i, (frame al i).2 = 5 * (frame al i).1 := by
  intro al i; cases al <;> cases i <;> decide

theorem coletiva_ge : ∀ al, (frame al .singular).1 ≤ (frame al .coletiva).1 ∧
    (frame al .singular).2 ≤ (frame al .coletiva).2 := by
  intro al; cases al <;> decide

/-- The two grave infractions carry the highest frame. -/
theorem grave_top : ∀ p i, grave p = true → ∀ q, (coimaFrame q i).2 ≤ (coimaFrame p i).2 := by
  intro p i hp q; cases p <;> simp [grave] at hp <;> cases q <;> cases i <;> decide

/-- A company failing the art. 21 n.º 5 connectivity report risks at most 1250 €, against at least
4000 € for failing the art. 20 n.º 6 SAC report. -/
theorem conn_report_cheaper :
    (coimaFrame .a21n5 .coletiva).2 < (coimaFrame .a20n6 .coletiva).1 := by decide

/-! ## Art. 31 — destination of coimas -/

inductive Recipient | ansr | autuante | imt | estado
  deriving DecidableEq, Repr

/-- Source: DL 113/2026 [corpo] art. 31 a)–d) (vigor 1900-01-01). Shares in milli-percent: 20 % ANSR, 20 % the
entity that drew up the auto de notícia, 20 % IMT, 40 % the State. -/
def share : Recipient → Rate
  | .ansr => 20000 | .autuante => 20000 | .imt => 20000 | .estado => 40000

/-- Exact amount (10⁻⁵ cent) for each recipient. -/
def amount (x : Cents) (r : Recipient) : Int := scaled x (share r)

theorem shares_total : share .ansr + share .autuante + share .imt + share .estado = 100000 := by decide

theorem split_exact (x : Cents) :
    amount x .ansr + amount x .autuante + amount x .imt + amount x .estado = scaled x 100000 := by
  simp only [amount, scaled, share]; omega

/-! ## Art. 36 — entry into force -/

/-- Publication: Diário da República n.º 109/2026, Série I de 2026-06-08 (DB header of DL 113/2026). -/
def publication : Date := ⟨2026, 6, 8⟩

/-- Source: DL 113/2026 [corpo] art. 36 (vigor 1900-01-01). "entra em vigor 30 dias após a sua publicação". -/
def entryIntoForce : Date := publication.addDays 30

theorem entryIntoForce_eq : entryIntoForce = ⟨2026, 7, 8⟩ := by decide +kernel

end Law.Acts.DL_113_2026.P007
