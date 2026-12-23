import Law.Common
import Law.Trabalho.Contraordenacoes

/-!
# Lei 146/2015 (maritime labour on board Portuguese-flagged ships, MLC 2006), batch 007

## Articles formalized (text read from `data/dre.sqlite3`)
* [decreto] art. 4 (minimum age 16), 9 (normal working period 8 h / 48 h), 10 (alternative hours-of-work /
  hours-of-rest regimes: 14 h / 72 h vs 10 h / 77 h, split of the daily rest, 14-hour gap, who chooses),
  11 (compensatory rest for interrupted rest), 12 (records kept five years, monthly copy),
  13 (uninterrupted port watch: minimum 4 h / 8 h, rest equal to twice the hours, where it may be taken),
  14 (night work of minors: default 22–7 window, collective window of 9 h covering 0–5, the two exceptions,
  compensatory rest within three weeks), 17 (2,5 days of leave per month, travel time), 19 (pay periods,
  more favourable conversion rate), 20 (repatriation grounds, 11 months and 15 days, 10-day notice,
  30 kg of baggage, reimbursement), 20-A (abandonment guarantee: 30-day notice of cessation),
  20-B (abandonment: two months of unpaid wages; assistance up to four months; deduction),
  21 (sickness and accident: pay during on-board phase, 16-week fallback at half pay, exclusions),
  21-A (liability guarantee: 30-day notice), 26 (on-board complaint procedure: 5 + 5(+3) + 5 + 5(+3) + 15 days),
  33 (who must hold the maritime labour certificate: GT ≥ 500, international voyages),
  35 (five-year validity, intermediate inspection), 36 (renewal date rule, five-month extension, lapse and
  revocation grounds), 37 (six-month provisional certificate), 43 (competent authority, DGRM coima frames,
  distribution of the proceeds).
* The severity of each contra-ordenação is encoded per paragraph (`artNGrav : Nat → Option Grav`), reusing
  `Law.Trabalho.Contraordenacoes.Grav`.

## Modelling choices and readings
* Times of day are whole hours 0–23; working/rest time is whole hours; procedural periods ("prazo contínuo",
  "dias de calendário") are day numbers, counted by plain addition (no transfer of the end to a working day).
* Certificate dates (arts. 35–37) are **month indices** (whole months): "cinco anos" = 60, "três meses" = 3,
  "cinco meses" = 5, "seis meses" = 6. Day-level precision is dropped; this is stated, not hidden.
* art. 35 n.º 2 "entre o segundo e o terceiro aniversário": read as months 24–36 after the start of validity
  (anniversaries share day and month with the expiry date, n.º 4, so with whole months they coincide).
* art. 10 n.º 6: "convenção coletiva ou contrato de trabalho ou, na sua falta, pelo armador" — no priority between
  CCT and contract is stated; `regimeChosen` takes the CCT first. n.º 7 (CCT derogation of n.ºs 2–5) is a flag.
* art. 17 n.º 5 "salvo se ... utilizar meio de transporte mais demorado": whether then the whole journey or only the
  excess over the indicated journey counts as leave is a flag (`travelChargedToLeave`, `travel_readings_differ`).
* art. 19 n.º 6: rates are units of the payment currency per unit of the agreed currency; "mais favorável" = higher.
* art. 21 n.º 7 b): "metade da retribuição" is computed with integer division of cents (truncates at most ½ cent).
* Judgment inputs ("quando possível", "na medida do possível", "razoável", "complexidade da matéria",
  "condições de trabalho" vs "demais infrações") are `Bool` parameters.

## Notes (not findings)
* art. 10: the rest regime admits up to 91 h of work in seven days (168 − 77), the hours regime 72 h
  (`rest_regime_admits_more_weekly_work`); this is the MLC's own alternative, not a defect.
* art. 13: in the home port the 8-hour minimum watch is exactly the largest watch whose double rest still fits in
  the same 24 hours (`home_port_watch_fits_day`).
* art. 21 n.º 8 excludes non-work accidents from the pay rule of n.º 7, while natural illness stays covered; n.º 1
  still covers treatment of non-work accidents. Read as a deliberate choice.
* 20-A n.º 5 (30-day notice) is a grave contra-ordenação while the identical 21-A n.º 8 carries no coima (only
  inopposability); 21-A n.º 10 makes "n.º 3" (the portaria fixing the minimum capital) punishable. Drafting
  asymmetries, harmless.
* art. 43 n.º 7 "coimas referidas no número anterior": n.º 6 refers to the same set of contra-ordenações
  (al. b) of n.º 3) as n.º 5, so nothing changes. The DGRM frames overlap (`dgrm_frames_overlap`).
* art. 36 n.º 2 a): a renewal inspection in the last three months gives a certificate lasting up to 63 months,
  more than the five years of art. 35 n.º 1; one month earlier, four months are lost (`renewal_cliff`).

## Findings
* Art. 37 n.º 4 (outdated reference): «É aplicável ao certificado provisório o disposto nas
  alíneas c), d) e e) do n.º 3 e no n.º 4 do artigo anterior», but art. 36 n.º 3, in the wording
  of DL 101-F/2020 (vigor 2020-12-08), has no alíneas (`art36_n3_has_no_alineas`). The grounds of
  lapse are now in n.º 5, among them «d) Se o navio deixar de ser de bandeira portuguesa; e) Se o
  armador cessar a exploração do navio», and n.º 4 is about the extension granted at a renewal.
  Only the reference is claimed. It does not follow that the provisional certificate survives a
  change of flag: n.º 5 says that «O certificado de trabalho marítimo caduca», without setting the
  provisional one apart. Nor does it follow that the extension applies to it, since art. 37 n.º 1
  makes it «não renovável». `art37_n4_literal_reaches_no_lapse_ground` and `art37_readings_differ`
  only show what the reference, taken to the letter, would give. DL 101-F/2020 and the earlier
  wording of art. 36 are not in the DB, so it was not checked which of today's alíneas correspond
  to the ones cited.

## Left out
* art. 4 n.º 2, art. 21 n.º 6, art. 43 n.ºs 1–2 (referrals to other regimes); art. 12 n.º 2 language and model;
  art. 19 n.º 3 contents of the pay slip; art. 21-A n.º 2 choice of form (only its scope flag is kept);
  art. 36 n.º 8 transmission of copies. The ACT coima frames (Código do Trabalho arts. 548–566) are not restated.
-/

namespace Law.Acts.Lei_146_2015.P007

open Law.Trabalho.Contraordenacoes (Grav)

/-- `some g` iff there is a breach. -/
def offenceIf (breach : Bool) (g : Grav) : Option Grav := if breach then some g else none

/-! ## Art. 4 — minimum age -/

/-- Source: Lei 146/2015 [decreto] art. 4 n.º 1 (vigor 1900-01-01). Work on board is forbidden under 16. -/
def minAgeOnBoard : Nat := 16

/-- Source: Lei 146/2015 [decreto] art. 4 n.º 1 e n.º 3 (vigor 1900-01-01). Working on board under 16 is a grave offence. -/
def art4Offence (age : Nat) (worksOnBoard : Bool) : Option Grav :=
  offenceIf (worksOnBoard && decide (age < minAgeOnBoard)) .grave

/-! ## Art. 9 — normal working period -/

/-- Source: Lei 146/2015 [decreto] art. 9 n.º 1 e n.º 2 (vigor 1900-01-01). Normal period ≤ 8 h/day and ≤ 48 h/week; breach grave. -/
def art9Offence (hoursDay hoursWeek : Nat) : Option Grav :=
  offenceIf (!(decide (hoursDay ≤ 8) && decide (hoursWeek ≤ 48))) .grave

/-! ## Art. 10 — hours of work or hours of rest -/

inductive Regime | hoursOfWork | hoursOfRest
  deriving DecidableEq, Repr

/-- Source: Lei 146/2015 [decreto] art. 10 n.º 6 (vigor 1900-01-01). Chosen by CCT or contract, failing which by the owner. -/
def regimeChosen (cct contract : Option Regime) (owner : Regime) : Regime :=
  match cct, contract with
  | some r, _ => r
  | none, some r => r
  | none, none => owner

/-- Observed pattern: work and rest hours in a 24 h window and a 7-day window, the durations of the daily rest
periods, and the longest interval between two rest periods. -/
structure Pattern where
  work24 : Nat
  work7 : Nat
  rest24 : Nat
  rest7 : Nat
  restPeriods : List Nat
  maxGap : Nat

/-- Source: Lei 146/2015 [decreto] art. 10 n.º 2 (vigor 1900-01-01). Work incl. overtime ≤ 14 h per 24 h and ≤ 72 h per 7 days. -/
def workLimitsOk (p : Pattern) : Bool := decide (p.work24 ≤ 14) && decide (p.work7 ≤ 72)

/-- Source: Lei 146/2015 [decreto] art. 10 n.ºs 3 a 5 (vigor 1900-01-01). Rest ≥ 10 h / 24 h and ≥ 77 h / 7 days,
at most two periods with one of at least 6 h, gap between rest periods ≤ 14 h. -/
def restLimitsOk (p : Pattern) : Bool :=
  decide (p.rest24 ≥ 10) && decide (p.rest7 ≥ 77) && decide (p.restPeriods.length ≤ 2) &&
  p.restPeriods.any (fun d => decide (d ≥ 6)) && decide (p.maxGap ≤ 14)

/-- Source: Lei 146/2015 [decreto] art. 10 n.ºs 1, 7 e 8 (vigor 1900-01-01). Compliance under the applicable
regime (unless a CCT derogates n.ºs 2–5); a breach is grave. -/
def art10Offence (r : Regime) (cctDerogates : Bool) (p : Pattern) : Option Grav :=
  if cctDerogates then none else
  match r with
  | .hoursOfWork => offenceIf (!workLimitsOk p) .grave
  | .hoursOfRest => offenceIf (!restLimitsOk p) .grave

/-- In the rest regime the weekly work cannot exceed 168 − 77 = 91 hours. -/
theorem rest_regime_week_cap (p : Pattern) (h : restLimitsOk p = true) (hw : p.work7 + p.rest7 ≤ 168) :
    p.work7 ≤ 91 := by
  simp [restLimitsOk] at h
  omega

/-- The two regimes are not equivalent: a pattern legal under the rest regime breaks the hours regime. -/
theorem rest_regime_admits_more_weekly_work :
    ∃ p : Pattern, p.work7 + p.rest7 = 168 ∧ restLimitsOk p = true ∧ workLimitsOk p = false :=
  ⟨⟨13, 91, 11, 77, [6, 5], 13⟩, by decide, by decide, by decide⟩

/-! ## Art. 11 — rest days and compensatory rest -/

/-- Source: Lei 146/2015 [decreto] art. 11 n.ºs 4 e 5 (vigor 1900-01-01). Paid compensatory rest owed when the daily
rest is interrupted on standby: the missing hours, plus any more favourable CCT extra. -/
def compensatoryRestOwed (missingHours cctExtra : Nat) : Nat := missingHours + cctExtra

/-- Source: Lei 146/2015 [decreto] art. 11 n.º 6 (vigor 1900-01-01). n.ºs 2, 3 and 4 grave. -/
def art11Grav : Nat → Option Grav
  | 2 | 3 | 4 => some .grave
  | _ => none

/-! ## Art. 12 — records -/

/-- Source: Lei 146/2015 [decreto] art. 12 n.º 1 (vigor 1900-01-01). Records kept for five years: may be discarded only
from the year five years after the year they relate to. -/
def recordMayBeDiscarded (recordYear currentYear : Nat) : Bool := decide (recordYear + 5 ≤ currentYear)

/-- Source: Lei 146/2015 [decreto] art. 12 n.º 5 (vigor 1900-01-01). n.ºs 1, 2 grave; n.ºs 3, 4 leve. -/
def art12Grav : Nat → Option Grav
  | 1 | 2 => some .grave
  | 3 | 4 => some .leve
  | _ => none

/-! ## Art. 13 — uninterrupted watch in port -/

inductive Port | callPort | homePort
  deriving DecidableEq, Repr

/-- Source: Lei 146/2015 [decreto] art. 13 n.º 1 (vigor 1900-01-01). Watch not under 4 h/day in a port of call, 8 h/day in the home port. -/
def minWatchHours : Port → Nat
  | .callPort => 4
  | .homePort => 8

/-- Source: Lei 146/2015 [decreto] art. 13 n.º 2 (vigor 1900-01-01). Rest equal to twice the hours worked. -/
def portRestOwed (hoursWorked : Nat) : Nat := 2 * hoursWorked

inductive RestWhen | afterWork | homePortEndOfVoyage | addedToLeave | paidInCash | anyNationalPort
  deriving DecidableEq, Repr

/-- Source: Lei 146/2015 [decreto] art. 13 n.ºs 3 e 4 (vigor 1900-01-01). Rest after the work; the deferred forms only if
that is unworkable for imperative needs of the ship; any national port only in coastal craft by agreement. -/
def restWhenAllowed (imperativeNeeds coastal agreement : Bool) : RestWhen → Bool
  | .afterWork => true
  | .homePortEndOfVoyage | .addedToLeave | .paidInCash => imperativeNeeds
  | .anyNationalPort => coastal && agreement

/-- Source: Lei 146/2015 [decreto] art. 13 n.º 6 (vigor 1900-01-01). n.ºs 1 to 4 grave. -/
def art13Grav : Nat → Option Grav
  | 1 | 2 | 3 | 4 => some .grave
  | _ => none

/-- Watch plus double rest fit in one day exactly up to 8 hours, the home-port minimum. -/
theorem home_port_watch_fits_day (h : Nat) :
    h + portRestOwed h ≤ 24 ↔ h ≤ minWatchHours .homePort := by
  simp [portRestOwed, minWatchHours]; omega

/-! ## Art. 14 — night work of minors -/

/-- Hour `h` lies in the window of `len` consecutive hours starting at `s` (mod 24). -/
def inWindow (s len h : Nat) : Bool := decide ((h + 24 - s) % 24 < len)

/-- Source: Lei 146/2015 [decreto] art. 14 n.º 1 (vigor 1900-01-01). A collective window must last at least nine
consecutive hours and cover the interval from 0 to 5 h. -/
def validCollectiveWindow (s len : Nat) : Bool :=
  decide (s < 24) && decide (9 ≤ len) && decide (len ≤ 24) &&
  inWindow s len 0 && inWindow s len 1 && inWindow s len 2 && inWindow s len 3 && inWindow s len 4

/-- Source: Lei 146/2015 [decreto] art. 14 n.º 1 (vigor 1900-01-01). Night: 22 h to 7 h, or the collective window. -/
def isNight (collective : Option (Nat × Nat)) (h : Nat) : Bool :=
  match collective with
  | some (s, len) => if validCollectiveWindow s len then inWindow s len h else inWindow 22 9 h
  | none => inWindow 22 9 h

/-- Source: Lei 146/2015 [decreto] art. 14 n.ºs 1, 2 e 4 (vigor 1900-01-01). A minor may work at hour `h` unless it is
night; night work only (a) for training outside 0–5 h, or (b) to prevent serious damage to the ship, with no other
seafarer available, for at most five working days. -/
def minorMayWork (collective : Option (Nat × Nat)) (h : Nat) (training emergency noOtherAvailable : Bool)
    (emergencyWorkingDays : Nat) : Bool :=
  !isNight collective h ||
  (training && !(decide (h < 5))) ||
  (emergency && noOtherAvailable && decide (emergencyWorkingDays ≤ 5))

/-- Source: Lei 146/2015 [decreto] art. 14 n.º 3 (vigor 1900-01-01). After exception (b), equivalent compensatory rest within three weeks. -/
def compensatoryRestDeadlineDay (lastEmergencyDay : Nat) : Nat := lastEmergencyDay + 21

/-- The default 22–7 window itself meets the minimum for a collective window. -/
theorem default_window_is_valid : validCollectiveWindow 22 9 = true := by decide

/-- The training exception never reaches 0–5 h, under any window. -/
theorem training_never_reaches_0_to_5 (c : Option (Nat × Nat)) (h : Nat) (hh : h < 5) :
    minorMayWork c h true false false 0 = !isNight c h := by
  simp [minorMayWork, hh]

/-- Every hour 0–4 is night under every admissible window choice. -/
theorem hours_0_to_4_always_night :
    ∀ s < 24, ∀ len < 25, ∀ h < 5, isNight (some (s, len)) h = true := by decide

/-! ## Art. 17 — annual leave -/

/-- Source: Lei 146/2015 [decreto] art. 17 n.º 2 (vigor 1900-01-01). 2,5 days per month of contract, proportional for an
incomplete month (`partNum / partDen` of a month). Result in days × `2 * partDen` (exact). -/
def leaveScaled (fullMonths partNum partDen : Nat) : Nat := 5 * (fullMonths * partDen + partNum)

/-- Twelve full months give exactly 30 days (scale factor 2 with `partDen = 1`). -/
theorem year_gives_30_days : leaveScaled 12 0 1 = 30 * 2 := by decide

/-- Source: Lei 146/2015 [decreto] art. 17 n.º 5 (vigor 1900-01-01). Travel days charged to leave: none, unless the
seafarer picks a slower transport; then the whole journey (`excessOnly = false`) or only the excess. -/
def travelChargedToLeave (actualDays indicatedDays : Nat) (slower excessOnly : Bool) : Nat :=
  if slower then (if excessOnly then actualDays - indicatedDays else actualDays) else 0

theorem travel_readings_differ :
    travelChargedToLeave 4 2 true false ≠ travelChargedToLeave 4 2 true true := by decide

/-- Source: Lei 146/2015 [decreto] art. 17 n.º 6 (vigor 1900-01-01). n.ºs 2 to 4 grave. -/
def art17Grav : Nat → Option Grav
  | 2 | 3 | 4 => some .grave
  | _ => none

/-! ## Art. 19 — pay -/

/-- Source: Lei 146/2015 [decreto] art. 19 n.º 1 (vigor 1900-01-01). Pay periods equal and not over one month (holiday
and Christmas allowances excepted). -/
def payPeriodOk (isAllowance : Bool) (periodMonths : Nat) : Bool := isAllowance || decide (periodMonths ≤ 1)

/-- Source: Lei 146/2015 [decreto] art. 19 n.º 6 (vigor 1900-01-01). Conversion at the market or official rate, whichever
favours the seafarer. -/
def conversionRate (market official : Nat) : Nat := max market official

theorem conversion_never_below (m o : Nat) : m ≤ conversionRate m o ∧ o ≤ conversionRate m o := by
  simp [conversionRate]; omega

/-- Source: Lei 146/2015 [decreto] art. 19 n.º 7 (vigor 1900-01-01). n.ºs 3, 4, 5 leve; n.º 6 grave. -/
def art19Grav : Nat → Option Grav
  | 3 | 4 | 5 => some .leve
  | 6 => some .grave
  | _ => none

/-! ## Art. 20 — repatriation -/

inductive RepatGround
  | termination (resignedBySeafarer : Bool)
  | illnessOrAccident | shipwreck | piracy | suspensionUnpaidWages | suspensionCrisis | refusesWarZone
  | embarkation (months days : Nat)
  deriving DecidableEq, Repr

/-- Source: Lei 146/2015 [decreto] art. 20 n.º 1 (vigor 2020-12-08). Grounds a) to h): termination unless the seafarer
resigned; embarkation periods totalling 11 months and 15 days (`days` normalised below 31). -/
def repatriationRight : RepatGround → Bool
  | .termination resigned => !resigned
  | .embarkation m d => decide (11 < m) || (decide (m = 11) && decide (15 ≤ d))
  | _ => true

/-- Source: Lei 146/2015 [decreto] art. 20 n.º 2 (vigor 2020-12-08). Exercise by notice in the 10 days after the right arises. -/
def repatNoticeInTime (arises notice : Nat) : Bool := decide (arises ≤ notice) && decide (notice ≤ arises + 10)

/-- Source: Lei 146/2015 [decreto] art. 20 n.º 3 d) (vigor 2020-12-08). Owner carries up to 30 kg of personal baggage. -/
def baggageCoveredKg (weight : Nat) : Nat := min weight 30

/-- Source: Lei 146/2015 [decreto] art. 20 n.º 4 (vigor 2020-12-08). No advance from the seafarer; reimbursement
(and set-off) only when the cause is imputable to him. -/
def repatReimbursable (costs : Nat) (imputableToSeafarer : Bool) : Nat := if imputableToSeafarer then costs else 0

/-- Source: Lei 146/2015 [decreto] art. 20 n.º 6 (vigor 2020-12-08). The nearest Portuguese authority organises it when
the owner (or flag State) fails: a) seafarer on a Portuguese ship; b) Portuguese seafarer, or foreigner to be
repatriated from national territory. -/
def stateMustRepatriate (ownerFails flagStateFails portugueseShip portugueseSeafarer fromNationalTerritory : Bool) : Bool :=
  (ownerFails && portugueseShip) || ((ownerFails || flagStateFails) && (portugueseSeafarer || fromNationalTerritory))

/-- Source: Lei 146/2015 [decreto] art. 20 n.º 10 (vigor 2020-12-08). n.º 3 grave. -/
def art20Grav : Nat → Option Grav
  | 3 => some .grave
  | _ => none

theorem embarkation_threshold :
    repatriationRight (.embarkation 11 14) = false ∧ repatriationRight (.embarkation 11 15) = true := by decide

/-! ## Arts. 20-A and 21-A — financial guarantees -/

/-- Source: Lei 146/2015 [decreto] art. 20-A n.º 5 (vigor 2020-12-08). Early cessation opposable to the seafarer only if the
provider notified DGRM at least 30 days ahead. -/
def abandonGuaranteeCessationOpposable (noticeDay cessationDay : Nat) : Bool := decide (noticeDay + 30 ≤ cessationDay)

/-- Source: Lei 146/2015 [decreto] art. 21-A n.º 8 (vigor 2020-12-08). Same 30-day rule for the liability guarantee. -/
def liabilityGuaranteeCessationOpposable (noticeDay cessationDay : Nat) : Bool := decide (noticeDay + 30 ≤ cessationDay)

theorem guarantees_same_notice : abandonGuaranteeCessationOpposable = liabilityGuaranteeCessationOpposable := rfl

/-- Source: Lei 146/2015 [decreto] art. 20-A n.º 6 (vigor 2020-12-08). n.ºs 1, 2 muito grave; n.ºs 3 to 5 grave. -/
def art20AGrav : Nat → Option Grav
  | 1 | 2 => some .mg
  | 3 | 4 | 5 => some .grave
  | _ => none

/-- Source: Lei 146/2015 [decreto] art. 21-A n.ºs 9 e 10 (vigor 2020-12-08). n.ºs 1, 2: muito grave only if not covered
by the specific legislation; n.ºs 3 to 7 grave. -/
def art21AGrav (coveredBySpecificLaw : Bool) : Nat → Option Grav
  | 1 | 2 => if coveredBySpecificLaw then none else some .mg
  | 3 | 4 | 5 | 6 | 7 => some .grave
  | _ => none

/-! ## Art. 20-B — abandonment -/

/-- Source: Lei 146/2015 [decreto] art. 20-B n.º 1 (vigor 2020-12-08). Abandoned if the owner does not bear repatriation,
leaves him without subsistence, or breaks the relation, e.g. wages unpaid for at least two months. -/
def abandoned (noRepatriation noSubsistence otherRupture : Bool) (monthsUnpaid : Nat) : Bool :=
  noRepatriation || noSubsistence || otherRupture || decide (2 ≤ monthsUnpaid)

/-- Source: Lei 146/2015 [decreto] art. 20-B n.º 4 a) (vigor 2020-12-08). Wage arrears covered up to four months, when not
covered by the Fundo de Garantia Salarial. -/
def wageMonthsCovered (monthsUnpaid : Nat) (coveredByFGS : Bool) : Nat :=
  if coveredByFGS then 0 else min monthsUnpaid 4

/-- Source: Lei 146/2015 [decreto] art. 20-B n.º 5 (vigor 2020-12-08). Amounts received from other sources for the same
rights are deducted. -/
def assistanceDue (gross otherReceived : Cents) : Cents := max 0 (gross - otherReceived)

/-- Source: Lei 146/2015 [decreto] art. 20-B n.º 6 (vigor 2020-12-08). n.ºs 2 to 5 grave. -/
def art20BGrav : Nat → Option Grav
  | 2 | 3 | 4 | 5 => some .grave
  | _ => none

/-- Wage cover begins to bind at two months and is capped at four. -/
theorem wage_cover_window (m : Nat) : wageMonthsCovered m false ≤ 4 ∧
    (abandoned false false false m = true ↔ 2 ≤ m) := by
  simp [wageMonthsCovered, abandoned]; omega

/-! ## Art. 21 — sickness and accident -/

inductive Cause | naturalIllness | workAccident | occupationalDisease | nonWorkAccident
  deriving DecidableEq, Repr

/-- Source: Lei 146/2015 [decreto] art. 21 n.º 8 (vigor 2020-12-08). n.º 7 does not apply to a non-work accident nor to
an intentional act of the seafarer. -/
def payRuleApplies (c : Cause) (intentional : Bool) : Bool := !intentional && c != .nonWorkAccident

/-- Source: Lei 146/2015 [decreto] art. 21 n.º 7 a) (vigor 2020-12-08). On board or awaiting repatriation: the wage, or the
difference between it and the sickness benefit / temporary-incapacity indemnity. -/
def phaseADaily (wage benefit : Cents) : Cents := max 0 (wage - benefit)

/-- Source: Lei 146/2015 [decreto] art. 21 n.º 7 b) (vigor 2020-12-08). Afterwards, only if no benefit is due: an amount
equal to that benefit or, if not determinable, half the wage, until 16 weeks from onset. -/
def phaseBDaily (benefitDue : Bool) (hypotheticalBenefit : Option Cents) (wage : Cents) : Cents :=
  if benefitDue then 0 else
  match hypotheticalBenefit with
  | some b => b
  | none => wage / 2

/-- Source: Lei 146/2015 [decreto] art. 21 n.º 7 b) (vigor 2020-12-08). Number of phase-B days: from the end of phase A
to 16 weeks after onset. -/
def phaseBDays (onsetDay phaseAEndDay : Nat) : Nat := (onsetDay + 16 * 7) - phaseAEndDay

/-- Source: Lei 146/2015 [decreto] art. 21 n.º 3 (vigor 2020-12-08). Concealed or deliberate illness: benefits are due
but the seafarer compensates their cost. -/
def seafarerCompensates (concealedOrDeliberate : Bool) (cost : Nat) : Nat := if concealedOrDeliberate then cost else 0

/-- Source: Lei 146/2015 [decreto] art. 21 n.º 10 (vigor 2020-12-08). n.ºs 1, 2, 5, 9 grave; n.º 7 muito grave. -/
def art21Grav : Nat → Option Grav
  | 1 | 2 | 5 | 9 => some .grave
  | 7 => some .mg
  | _ => none

/-- A phase A of 16 weeks or more leaves nothing for phase B. -/
theorem phaseB_absorbed (o e : Nat) (h : o + 112 ≤ e) : phaseBDays o e = 0 := by
  simp [phaseBDays]; omega

/-- Natural illness is covered by n.º 7, a non-work accident is not. -/
theorem illness_vs_nonwork_accident :
    payRuleApplies .naturalIllness false = true ∧ payRuleApplies .nonWorkAccident false = false := by decide

/-! ## Art. 26 — on-board complaints -/

/-- Source: Lei 146/2015 [decreto] art. 26 n.º 1 (vigor 1900-01-01). Complaint during the occurrence or within five
continuous days of its end. -/
def complaintInTime (occurrenceEnd lodged : Nat) : Bool := decide (lodged ≤ occurrenceEnd + 5)

/-- Source: Lei 146/2015 [decreto] art. 26 n.ºs 3 e 5 (vigor 1900-01-01). Decision within five days, extendable by three
if the matter is complex and the seafarer is told before the initial term (same for the master). -/
def decisionDeadline (lodged : Nat) (complex : Bool) (informedDay : Option Nat) : Nat :=
  match informedDay with
  | some d => if complex && decide (d < lodged + 5) then lodged + 8 else lodged + 5
  | none => lodged + 5

/-- Source: Lei 146/2015 [decreto] art. 26 n.º 4 (vigor 1900-01-01). Escalation to the master within five days after
the decision term. -/
def masterComplaintDeadline (decisionTerm : Nat) : Nat := decisionTerm + 5

/-- Source: Lei 146/2015 [decreto] art. 26 n.º 6 (vigor 1900-01-01). The owner decides within 15 calendar days. -/
def ownerDecisionDeadline (submitted : Nat) : Nat := submitted + 15

/-- Source: Lei 146/2015 [decreto] art. 26 n.º 13 (vigor 1900-01-01). n.ºs 2, 9, 12 grave; n.ºs 3, 10, 11 leve (owner). -/
def art26Grav : Nat → Option Grav
  | 2 | 9 | 12 => some .grave
  | 3 | 10 | 11 => some .leve
  | _ => none

/-- Worst case on board: lodged on the 5th day, both decisions extended, master seized on the last day — the
master's decision is due at most 26 days after the occurrence ends. -/
theorem onboard_chain_max (e lodged master : Nat) (c1 c2 : Bool) (i1 i2 : Option Nat)
    (h1 : complaintInTime e lodged = true)
    (h2 : master ≤ masterComplaintDeadline (decisionDeadline lodged c1 i1)) :
    decisionDeadline master c2 i2 ≤ e + 26 := by
  simp [complaintInTime] at h1
  simp only [masterComplaintDeadline] at h2
  have hd : ∀ l c i, decisionDeadline l c i ≤ l + 8 := by
    intro l c i; cases i <;> simp [decisionDeadline] <;> split <;> omega
  have := hd lodged c1 i1; have := hd master c2 i2; omega

/-! ## Art. 33 — who must hold the certificate -/

/-- Source: Lei 146/2015 [decreto] art. 33 n.º 1 (vigor 1900-01-01). Portuguese ship, GT ≥ 500, voyages between ports of
different countries or operating from/between foreign ports. -/
def certificateMandatory (gt : Nat) (portugueseFlag international : Bool) : Bool :=
  portugueseFlag && decide (500 ≤ gt) && international

/-- Source: Lei 146/2015 [decreto] art. 33 n.º 2 (vigor 1900-01-01). Any other Portuguese ship may ask for one. -/
def certificateOptional (gt : Nat) (portugueseFlag international : Bool) : Bool :=
  portugueseFlag && !certificateMandatory gt portugueseFlag international

/-! ## Arts. 35–37 — certificate validity (month indices) -/

/-- Source: Lei 146/2015 [decreto] art. 35 n.ºs 1 e 2 (vigor 1900-01-01). Five years, subject to a favourable
intermediate inspection between the 2nd and 3rd anniversary. -/
def certValidAt (start now : Nat) (intermediate : Option Nat) (endorsed : Bool) : Bool :=
  decide (now < start + 60) &&
  (decide (now ≤ start + 36) ||
   match intermediate with
   | some i => decide (start + 24 ≤ i) && decide (i ≤ start + 36) && endorsed
   | none => false)

/-- Source: Lei 146/2015 [decreto] art. 36 n.º 2 (vigor 2020-12-08). New certificate ends five years after the old expiry
if inspected in its last three months, else five years after the inspection. -/
def renewalExpiry (oldExpiry inspection : Nat) : Nat :=
  if oldExpiry ≤ inspection + 3 then oldExpiry + 60 else inspection + 60

/-- Source: Lei 146/2015 [decreto] art. 36 n.ºs 3 e 4 (vigor 2020-12-08). Extension of at most five months from expiry,
endorsed; the new certificate still runs from the old expiry without extension (n.º 4 b)). -/
def extensionOk (months : Nat) (endorsed : Bool) : Bool := decide (months ≤ 5) && endorsed

/-- Source: Lei 146/2015 [decreto] art. 36 n.º 5 (vigor 2020-12-08). Lapse grounds a) to f). -/
inductive LapseGround | noIntermediate | notEndorsed | extensionNotEndorsed | flagChange | ownerCeases | majorAlterations
  deriving DecidableEq, Repr

/-- Source: Lei 146/2015 [decreto] art. 36 n.º 6 (vigor 2020-12-08). After d), e), f) a new certificate needs an
in-depth inspection. -/
def needsInDepthInspection : LapseGround → Bool
  | .flagChange | .ownerCeases | .majorAlterations => true
  | _ => false

/-- Source: Lei 146/2015 [decreto] art. 36 n.º 7 (vigor 2020-12-08). Revocation: serious and repeated breach without
corrective action, or loss of validity of the guarantees of arts. 20-A / 21-A. -/
def mustRevoke (seriousRepeatedBreach correctiveAction guaranteeLost : Bool) : Bool :=
  (seriousRepeatedBreach && !correctiveAction) || guaranteeLost

/-- The alíneas of each paragraph of art. 36 (vigor 2020-12-08), as in the DB text. -/
def art36Alineas : Nat → List Char
  | 2 => ['a', 'b']
  | 4 => ['a', 'b']
  | 5 => ['a', 'b', 'c', 'd', 'e', 'f']
  | 7 => ['a', 'b']
  | _ => []

def LapseGround.letter : LapseGround → Char
  | .noIntermediate => 'a' | .notEndorsed => 'b' | .extensionNotEndorsed => 'c'
  | .flagChange => 'd' | .ownerCeases => 'e' | .majorAlterations => 'f'

/-- Source: Lei 146/2015 [decreto] art. 37 n.ºs 1 e 4 (vigor 1900-01-01). Provisional certificate
(cases of n.º 1): six months, not renewable; lapse on "alíneas c), d) e e) do n.º `para`" of art.
36. `para = 3` is the reference as written; `para = 5` is the paragraph that lists the grounds
today, with the same letters (that these are the alíneas meant was not checked: see the header). -/
def provisionalLapses (para : Nat) (g : LapseGround) : Bool :=
  [ 'c', 'd', 'e' ].contains g.letter && (art36Alineas para).contains g.letter

/-- Source: Lei 146/2015 [decreto] art. 37 n.º 1 (vigor 1900-01-01). Six months, not renewable. The
three cases in which it may be issued are not encoded: a) delivery of a new ship to the owner, b)
change to the Portuguese flag, c) an owner that takes on the operation of a ship for the first
time. -/
def provisionalValidAt (issued now : Nat) : Bool := decide (now < issued + 6)

/-- Lapse of the full certificate on any n.º 5 ground. -/
def fullLapses (g : LapseGround) : Bool := (art36Alineas 5).contains g.letter

/-- The paragraph that art. 37 n.º 4 cites by its alíneas has none. -/
theorem art36_n3_has_no_alineas : art36Alineas 3 = [] := rfl

/-- To the letter, art. 37 n.º 4 brings no ground of lapse to the provisional certificate, while
n.º 5 lapses the full one on a change of flag or when the owner ceases operation. It shows that
the reference is outdated, not that the provisional certificate survives. -/
theorem art37_n4_literal_reaches_no_lapse_ground :
    (∀ g, provisionalLapses 3 g = false) ∧ fullLapses .flagChange = true ∧ fullLapses .ownerCeases = true := by
  refine ⟨?_, by decide, by decide⟩; intro g; cases g <;> decide

theorem art37_readings_differ :
    provisionalLapses 3 .flagChange = false ∧ provisionalLapses 5 .flagChange = true := by decide

/-- Inspecting in the last three months gives up to 63 months of validity. -/
theorem renewal_max_duration (e i : Nat) (h : i ≤ e) : renewalExpiry e i ≤ i + 63 := by
  simp [renewalExpiry]; split <;> omega

/-- One month before the window, four months of validity are lost. -/
theorem renewal_cliff (e : Nat) (h : 4 ≤ e) :
    renewalExpiry e (e - 3) = e + 60 ∧ renewalExpiry e (e - 4) + 4 = e + 60 := by
  unfold renewalExpiry
  constructor
  · rw [if_pos (by omega)]
  · rw [if_neg (by omega)]; omega

/-! ## Art. 43 — coimas -/

inductive Authority | ACT | DGRM
  deriving DecidableEq, Repr

/-- Source: Lei 146/2015 [decreto] art. 43 n.º 3 (vigor 2020-12-08). ACT for working conditions, DGRM for the rest. -/
def competentAuthority (workingConditions : Bool) : Authority := if workingConditions then .ACT else .DGRM

/-- Source: Lei 146/2015 [decreto] art. 43 n.º 5 (vigor 2020-12-08). DGRM frames in cents: leve 150–5 000 €,
grave 250–25 000 €, muito grave 600–37 500 €. ACT cases follow the Código do Trabalho (not restated). -/
def dgrmFrame : Grav → Cents × Cents
  | .leve => (15000, 500000)
  | .grave => (25000, 2500000)
  | .mg => (60000, 3750000)

def coimaFrame (a : Authority) (g : Grav) : Option (Cents × Cents) :=
  match a with
  | .DGRM => some (dgrmFrame g)
  | .ACT => none

/-- Source: Lei 146/2015 [decreto] art. 43 n.º 7 (vigor 2020-12-08). Shares (milli-percent): State 50 %, issuing entity
10 %, instructing entity 30 %, Fundo Azul 10 %. -/
def proceedsShares : List Rate := [50000, 10000, 30000, 10000]

theorem shares_sum_100 : proceedsShares.foldl (· + ·) 0 = 100000 := by decide

theorem dgrm_frames_monotone : ∀ g : Grav,
    (dgrmFrame g).1 ≤ (dgrmFrame g).2 ∧ (dgrmFrame .leve).1 < (dgrmFrame .grave).1 ∧
    (dgrmFrame .grave).2 < (dgrmFrame .mg).2 := by
  intro g; cases g <;> decide

/-- A leve maximum exceeds the muito grave minimum. -/
theorem dgrm_frames_overlap : (dgrmFrame .mg).1 < (dgrmFrame .leve).2 := by decide

end Law.Acts.Lei_146_2015.P007
