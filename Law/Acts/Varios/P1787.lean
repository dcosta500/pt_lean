import Law.Common
import Law.Penal.Frames

/-!
# Varios batch 1787: Lei 35/1994 art. 3 (content of the legislative authorisation for the
# revision of the Código Penal)

Lei 35/1994 art. 3 is one very long article: the "elenco de soluções" the Government is authorised
to enact, item by item (A: general part, items 1)–85); B: special part, items 86)–192), the latter
mostly transcribing whole new crime articles). It is formalized as the content of the authorisation:
what each computable item allows or requires.

## Articles formalized
Lei 35/1994 [corpo] art. 3, items:
* A 3) prison absolute maximum 25 years; A 5) substitution of prison ≤ 6 months; A 6)–7) prison by
  free days (≤ 3 months, ≤ 18 weekend periods of 36–48 hours, each worth 5 days); A 8)–9) fine
  10–360 days "em regra", daily rate ≤ 100 000$00; A 11)–14) subsidiary prison (2/3 of the fine
  days, art. 41 minimum disapplied, payment, suspension 1–3 years, work-day failures).
* A 18) probation regime "em regra" (prison > 1 year, under 25 at the time of the crime); A 20)
  prorogation within the 5-year maximum; A 21) revocation of the suspension; A 24) admoestação;
  A 25) new arts. 58–59 (community work: prison ≤ 1 year, 36–380 hours, acceptance, 18 months,
  revocation, early extinction at 2/3 for ≥ 72 hours, inability → fine ≤ 120 days or suspension
  1–3 years).
* A 26)–27) liberdade condicional (1/2, 2/3, special regime > 5 years for crimes against persons /
  common danger, 5/6 above 6 years, duration ≤ 5 years, successive penalties).
* A 31) prohibition of office (crime > 3 years, 2–5 years); A 34) driving ban (1 month – 1 year).
* A 39) special attenuation; A 40) dispensa de pena; A 41)–42) recidivism; A 43) concurso;
  A 46) discount of detention; A 51) relatively indeterminate penalty for agents under 25;
  A 55) liberdade condicional para prova; A 56)–57) internment of inimputáveis (3-year minimum,
  cap, 2-year prorogations); A 58) liberdade para prova (2–5 years); A 60) re-examination after
  2 years; A 63) new art. 99 n.ºs 2–4; A 64) interdição de actividades (1–5 years, +3, re-exam after
  2 years); A 66)–67) interdição da concessão de licença (2-year minimum, new request after 1 year);
  A 72) holder of the right of complaint (offended under 16); A 77) suspension of prescription ≤ 3
  years; A 80) prescription of security measures (15 / 10 / 5 years).
* B 87) fine as alternative to prison up to 3 years (1 y ↔ 120 d, 2 y ↔ 240 d, 3 y ↔ 360 d) and a
  sample of the alternative frames of the special part (B 116, 118, 119, 146, 184);
  B 88) homicídio qualificado 12–25 years; B 119) new arts. 202 (valor elevado > 50 UC,
  consideravelmente elevado > 200 UC, diminuto ≤ 1 UC), 203–205 (furto, furto qualificado, abuso de
  confiança) and 210 (roubo).

## Modelling choices and readings
* Durations in days with `Law.Penal.Frames.month` = 30 and `year` = 360 (the convention of
  `Law.Penal.Frames`); fractions (2/3, 1/5, 5/6) are compared by cross-multiplication.
* Matters left to the court ("adequada e suficiente", "fundadamente de esperar", "compatível com a
  defesa da ordem jurídica", "grosseira", "censurar") are `Bool` inputs.
* A 7): the number of free-day periods for a prison of `d` days is read as ⌈d / 5⌉ (the statute
  gives only the equivalence 1 period = 5 days).
* A 26): every modality is "coloca"/"será colocado", i.e. mandatory once its conditions hold; consent
  is required in all of them ("depende sempre"). The 5/6 rule needs neither a) nor b).
* A 42): the amount by which recidivism raises the minimum is not in this text (parameter
  `raisedLo`); only the cap "não pode exceder a medida da pena mais grave aplicada nas condenações
  anteriores" and the unchanged maximum are encoded.
* A 40): the prison limb of the dispensa de pena is not restated in this item (only the fine limb
  "não superior a 120 dias"); it is an input.
* A 58) n.º 2: "entre um mínimo de dois anos e um máximo de cinco, não podendo ultrapassar,
  todavia, o tempo que faltar": «todavia» makes the remaining time prevail over the minimum
  (`probationPeriodOk`); the plain conjunction would leave no admissible period when less than 2
  years remain (`probation_conjunction_empty`).
* A 57) n.ºs 2–3: the prorogation of n.º 3 is read as an exception to the cap of n.º 2; subordinated
  to the cap it would never extend anything (`prorogation_inert_under_cap`).
* B 87): the correspondence is stated only at 1, 2 and 3 years. Two readings: brackets (any maximum
  up to 1 year ↔ 120 days, etc.) and linear (120 days per year of prison). They agree at the anchors
  and differ below 1 year and between anchors (`readings_differ_below_one_year`).
* B 119) art. 204 n.º 3 (only the strongest qualifying circumstance sets the frame) and n.º 4 (no
  qualification for diminuto value) are encoded; art. 210 n.º 2 b) applies n.º 4 correspondingly.
  Values are `Cents`, the UC is a parameter.

## Findings
None.

## Notes (not findings)
* Sentences up to 6 months can never lead to liberdade condicional before the end
  (`lc_unreachable_short_sentence`): the 6-month minimum of A 26) absorbs them.
* A 26): the 5-year cap on the duration of liberdade condicional bites for long sentences
  (`lc_duration_cap_bites`: at half of 25 years, 12.5 years remain, the LC lasts 5).
* A 39) special attenuation agrees with `Law.Penal.Frames.attHi15` / `attLo15`
  (`att_agrees_with_frames`); the minimum jumps from 1 month to 7 months 6 days at 3 years
  (`att_min_cliff`).
* A 56)–57): the 3-year minimum of internment never exceeds the cap (`internment_min_le_cap`).
* A 7): the 18-period cap exactly covers the 3-month threshold (`free_days_periods_fit`).
* B 87): many special-part frames depart from the correspondence. Upward departures fit the stated
  exception («elevação destes limites»); B 184) art. 368 n.º 1 (denegação de justiça) «prisão até 2
  anos ou multa até 120 dias» is below both readings (`denegacao_below_both_readings`) and outside the
  stated exceptions; the specific text governs, so it is recorded here only.
* B 119) art. 204 n.º 4: a theft of diminuto value is simple theft even with a weapon or break-in
  (`diminuto_blocks_qualification`); the same holds for roubo n.º 2 b).
* Lei 35/1994 is a spent authorisation (180 days, art. 7, see P1788); formalized as stated.

## Left out
Items with no computable content (purposes of penalties, wording changes, eliminations, definitions
of crimes without numbers, the long list of rules of conduct), the effects of prohibitions (A 32–33),
loss of instruments and advantages (A 69–71), most special-part frames beyond the sample above.
-/

namespace Law.Acts.Varios.P1787

open Law
open Law.Penal.Frames (month year)

/-! ## A — general part: prison, substitution, fine -/

/-- Source: Lei 35/1994 [corpo] art. 3 A 3) (vigor 1994-12-13). Prison maximum of 25 years "em casos previstos na lei", never exceeded. -/
def prisonAbsMax : Nat := 25 * year

/-- Source: Lei 35/1994 [corpo] art. 3 A 3) (vigor 1994-12-13). A prison term respects the absolute limit. -/
def prisonWithinLimit (days : Nat) : Bool := decide (days ≤ prisonAbsMax)

/-- Source: Lei 35/1994 [corpo] art. 3 A 11) (vigor 1994-12-13). Legal minimum of prison (art. 41 n.º 1: 1 month), as quoted in item 11. -/
def prisonLegalMin : Nat := 1 * month

/-- Source: Lei 35/1994 [corpo] art. 3 A 5) (vigor 1994-12-13). Prison not above 6 months is replaced by a fine or other non-custodial penalty unless needed to prevent new crimes. -/
def shortPrisonSubstituted (prisonDays : Nat) (preventionRequiresPrison : Bool) : Bool :=
  decide (prisonDays ≤ 6 * month) && !preventionRequiresPrison

/-- Source: Lei 35/1994 [corpo] art. 3 A 6) (vigor 1994-12-13). Prison not above 3 months, not substituted, is served by free days when that is adequate and sufficient. -/
def freeDaysApply (prisonDays : Nat) (substituted adequate : Bool) : Bool :=
  decide (prisonDays ≤ 3 * month) && !substituted && adequate

/-- Source: Lei 35/1994 [corpo] art. 3 A 7) (vigor 1994-12-13). Each weekend period lasts 36 to 48 hours. -/
def freeDayPeriodHoursOk (hours : Nat) : Bool := decide (36 ≤ hours) && decide (hours ≤ 48)

/-- Source: Lei 35/1994 [corpo] art. 3 A 7) (vigor 1994-12-13). Periods needed for `d` days of prison, each period worth 5 days (rounded up). -/
def freeDayPeriods (prisonDays : Nat) : Nat := (prisonDays + 4) / 5

/-- Source: Lei 35/1994 [corpo] art. 3 A 7) (vigor 1994-12-13). At most 18 periods. -/
def freeDayPeriodsOk (periods : Nat) : Bool := decide (periods ≤ 18)

theorem free_days_periods_fit (d : Nat) (h : freeDaysApply d false true = true) :
    freeDayPeriodsOk (freeDayPeriods d) = true := by
  simp [freeDaysApply, freeDayPeriodsOk, freeDayPeriods, month] at *
  omega

/-- Source: Lei 35/1994 [corpo] art. 3 A 8) (vigor 1994-12-13). Fine in days: 10 to 360 days "em regra". -/
def fineDaysRegraOk (days : Nat) : Bool := decide (10 ≤ days) && decide (days ≤ 360)

/-- Source: Lei 35/1994 [corpo] art. 3 A 9) (vigor 1994-12-13). Maximum daily rate 100 000$00 (escudos). -/
def dailyRateMaxEscudos : Nat := 100000

/-- Source: Lei 35/1994 [corpo] art. 3 A 11) (vigor 1994-12-13). Subsidiary prison, ×3: two thirds of the unpaid fine days (paid days deducted, A 12); applies whether or not the crime carried prison, and without the 1-month minimum. -/
def subsidiaryPrison3 (fineDays paidDays : Nat) (substitutedByWork : Bool) : Nat :=
  if substitutedByWork then 0 else 2 * (fineDays - paidDays)

/-- The disapplication of the 1-month minimum in A 11) matters exactly for fines under 45 days. -/
theorem subsidiary_below_minimum_iff (f : Nat) :
    subsidiaryPrison3 f 0 false < 3 * prisonLegalMin ↔ f < 45 := by
  simp [subsidiaryPrison3, prisonLegalMin, month]; omega

/-- Source: Lei 35/1994 [corpo] art. 3 A 13) (vigor 1994-12-13). Subsidiary prison may be suspended for 1 to 3 years if non-payment is not imputable, with duties of non-economic content. -/
def subsidiarySuspensionOk (nonPaymentNotImputable dutiesNonEconomic : Bool) (period : Nat) : Bool :=
  nonPaymentNotImputable && dutiesNonEconomic && decide (1 * year ≤ period) && decide (period ≤ 3 * year)

/-- Consequence of failing the work days that replaced a fine. -/
inductive WorkFailureRegime
  | subsidiaryPrisonAsUnpaidFine
  | suspensionAsNonImputable
  deriving DecidableEq, Repr

/-- Source: Lei 35/1994 [corpo] art. 3 A 14) (vigor 1994-12-13). Culpable failure to work: items 11–12 apply; non-imputable failure: item 13 applies. -/
def workFailure (culpable : Bool) : WorkFailureRegime :=
  if culpable then .subsidiaryPrisonAsUnpaidFine else .suspensionAsNonImputable

/-! ## A — suspension, admonition, community work -/

/-- Source: Lei 35/1994 [corpo] art. 3 A 18) (vigor 1994-12-13). The probation regime is ordered "em regra" when the suspended prison exceeds 1 year and the convict was under 25 at the time of the crime. -/
def probationRegimeAsRule (prisonDays ageAtCrime : Nat) : Bool :=
  decide (1 * year < prisonDays) && decide (ageAtCrime < 25)

/-- Source: Lei 35/1994 [corpo] art. 3 A 20) (vigor 1994-12-13). A prorogation of the suspension period may not exceed the 5-year maximum. -/
def prorogationOk (currentPeriod extension : Nat) : Bool :=
  decide (currentPeriod + extension ≤ 5 * year)

/-- Source: Lei 35/1994 [corpo] art. 3 A 21) (vigor 1994-12-13). Revocation of the suspension: gross and repeated breach, or a new conviction showing the purposes failed. -/
def suspensionRevoked (grossRepeatedBreach newConviction purposesFailed : Bool) : Bool :=
  grossRepeatedBreach || (newConviction && purposesFailed)

/-- Source: Lei 35/1994 [corpo] art. 3 A 24) (vigor 1994-12-13). Admoestação: fine not above 120 days, damage repaired, adequate; "em regra" not if convicted of any penalty in the 3 years before the fact. -/
def admonitionAvailable (fineDays : Nat) (damageRepaired adequate convictedInPrevious3Years : Bool) : Bool :=
  decide (fineDays ≤ 120) && damageRepaired && adequate && !convictedInPrevious3Years

/-- Source: Lei 35/1994 [corpo] art. 3 A 25) (vigor 1994-12-13). New art. 58 n.ºs 1, 5: prison not above 1 year is replaced by community work if adequate and accepted by the convict. -/
def communityWorkAvailable (prisonDays : Nat) (adequate accepted : Bool) : Bool :=
  decide (prisonDays ≤ 1 * year) && adequate && accepted

/-- Source: Lei 35/1994 [corpo] art. 3 A 25) (vigor 1994-12-13). New art. 58 n.º 3: 36 to 380 hours. -/
def communityWorkHoursOk (hours : Nat) : Bool := decide (36 ≤ hours) && decide (hours ≤ 380)

/-- Source: Lei 35/1994 [corpo] art. 3 A 25) (vigor 1994-12-13). New art. 59 n.º 1: with provisional suspensions, execution may not exceed 18 months. -/
def communityWorkExecutionOk (elapsedDays : Nat) : Bool := decide (elapsedDays ≤ 18 * month)

/-- Source: Lei 35/1994 [corpo] art. 3 A 25) (vigor 1994-12-13). New art. 59 n.º 2: revocation of community work. -/
def communityWorkRevoked (madeHimselfUnable refusedOrGrossBreach newConviction purposesFailed : Bool) : Bool :=
  madeHimselfUnable || refusedOrGrossBreach || (newConviction && purposesFailed)

/-- Source: Lei 35/1994 [corpo] art. 3 A 25) (vigor 1994-12-13). New art. 59 n.º 5: early extinction of a penalty of at least 72 hours once 2/3 are served, if satisfactory. -/
def communityWorkEarlyExtinction (hoursImposed hoursDone : Nat) (satisfactory : Bool) : Bool :=
  satisfactory && decide (72 ≤ hoursImposed) && decide (2 * hoursImposed ≤ 3 * hoursDone)

/-- Outcome when the convict cannot work for a non-imputable cause. -/
inductive InabilityOutcome
  | fine (days : Nat)
  | suspension (periodDays : Nat)
  deriving DecidableEq, Repr

/-- Source: Lei 35/1994 [corpo] art. 3 A 25) (vigor 1994-12-13). New art. 59 n.º 6: replacement by a fine up to 120 days, or suspension for 1 to 3 years. -/
def inabilityOutcomeOk : InabilityOutcome → Bool
  | .fine d => decide (d ≤ 120)
  | .suspension p => decide (1 * year ≤ p) && decide (p ≤ 3 * year)

/-! ## A 26)–27) — liberdade condicional -/

/-- Facts for liberdade condicional (days). -/
structure LCCase where
  sentence : Nat
  served : Nat
  consent : Bool
  /-- a) "fundadamente de esperar" a socially responsible life. -/
  goodPrognosis : Bool
  /-- b) compatible with the defence of the legal order and social peace. -/
  compatibleWithOrder : Bool
  /-- crime against persons or of common danger. -/
  personsOrCommonDanger : Bool
  deriving DecidableEq, Repr

/-- Source: Lei 35/1994 [corpo] art. 3 A 26) (vigor 1994-12-13). Special regime: prison above 5 years for a crime against persons or of common danger. -/
def lcSpecial (c : LCCase) : Bool := decide (5 * year < c.sentence) && c.personsOrCommonDanger

/-- Source: Lei 35/1994 [corpo] art. 3 A 26) (vigor 1994-12-13). The convict is placed on liberdade condicional (always with consent): at 1/2 and 6 months with a) and b); at 2/3 and 6 months with a); in the special regime only at 2/3 with a) and b); above 6 years, at 5/6. -/
def lcGranted (c : LCCase) : Bool :=
  let half := decide (c.sentence ≤ 2 * c.served)
  let twoThirds := decide (2 * c.sentence ≤ 3 * c.served)
  let min6 := decide (6 * month ≤ c.served)
  c.consent &&
    ((!lcSpecial c && half && min6 && c.goodPrognosis && c.compatibleWithOrder) ||
     (!lcSpecial c && twoThirds && min6 && c.goodPrognosis) ||
     (lcSpecial c && twoThirds && c.goodPrognosis && c.compatibleWithOrder) ||
     (decide (6 * year < c.sentence) && decide (5 * c.sentence ≤ 6 * c.served)))

/-- Source: Lei 35/1994 [corpo] art. 3 A 26) (vigor 1994-12-13). Duration: the prison still to serve, never above 5 years. -/
def lcDuration (c : LCCase) : Nat := min (c.sentence - c.served) (5 * year)

theorem lc_unreachable_short_sentence (c : LCCase) (h : c.sentence ≤ 6 * month)
    (hg : lcGranted c = true) : c.sentence ≤ c.served := by
  simp only [lcGranted, lcSpecial, month, year] at *
  revert hg
  cases c.consent <;> cases c.goodPrognosis <;> cases c.compatibleWithOrder <;>
    cases c.personsOrCommonDanger <;> simp <;> omega

theorem lc_special_excludes_half :
    lcGranted ⟨6 * year, 3 * year, true, true, true, false⟩ = true ∧
    lcGranted ⟨6 * year, 3 * year, true, true, true, true⟩ = false := by decide

theorem lc_five_sixths_unconditional (s v : Nat) (p o q : Bool) (h1 : 6 * year < s)
    (h2 : 5 * s ≤ 6 * v) : lcGranted ⟨s, v, true, p, o, q⟩ = true := by
  simp only [lcGranted, Bool.true_and]
  have : decide (6 * year < s) = true := decide_eq_true h1
  have h' : decide (5 * s ≤ 6 * v) = true := decide_eq_true h2
  simp [this, h']

theorem lc_duration_cap_bites :
    lcDuration ⟨25 * year, 25 * year / 2, true, true, true, false⟩ = 5 * year ∧
    5 * year < 25 * year - 25 * year / 2 := by decide

/-- Source: Lei 35/1994 [corpo] art. 3 A 27) (vigor 1994-12-13). Successive penalties whose sum exceeds 6 years: liberdade condicional at 5/6 of the sum, unless already enjoyed, and not when the execution results from revoked LC. -/
def successiveFiveSixths (sumDays served : Nat) (consent alreadyEnjoyed fromRevocation : Bool) : Bool :=
  consent && !alreadyEnjoyed && !fromRevocation &&
    decide (6 * year < sumDays) && decide (5 * sumDays ≤ 6 * served)

/-! ## A — accessory penalties -/

/-- Source: Lei 35/1994 [corpo] art. 3 A 31) (vigor 1994-12-13). Prohibition of office: holder or official committing in office a crime punished with prison above 3 years, with gross abuse, indignity or loss of confidence. -/
def officeProhibitionApplies (holderInOffice : Bool) (prisonDays : Nat) (grossAbuse indignity lossOfConfidence : Bool) : Bool :=
  holderInOffice && decide (3 * year < prisonDays) && (grossAbuse || indignity || lossOfConfidence)

/-- Source: Lei 35/1994 [corpo] art. 3 A 31) (vigor 1994-12-13). Period of 2 to 5 years. -/
def officeProhibitionPeriodOk (p : Nat) : Bool := decide (2 * year ≤ p) && decide (p ≤ 5 * year)

/-- Source: Lei 35/1994 [corpo] art. 3 A 34) (vigor 1994-12-13). Driving ban of 1 month to 1 year, for a driving crime with grave breach of traffic rules or a crime relevantly facilitated by the vehicle; not if cassação or interdição is applied for the same fact. -/
def drivingBanOk (graveTrafficBreach vehicleFacilitated securityMeasureApplied : Bool) (p : Nat) : Bool :=
  (graveTrafficBreach || vehicleFacilitated) && !securityMeasureApplied &&
    decide (1 * month ≤ p) && decide (p ≤ 1 * year)

/-! ## A 39)–46) — determination of the penalty -/

/-- Source: Lei 35/1994 [corpo] art. 3 A 39) (vigor 1994-12-13). Special attenuation: maximum reduced by one third (×15). -/
def attMax15 (hi : Nat) : Nat := 15 * hi - 5 * hi

/-- Source: Lei 35/1994 [corpo] art. 3 A 39) (vigor 1994-12-13). Special attenuation: minimum reduced to one fifth if ≥ 3 years, otherwise to the legal minimum (×15). -/
def attMin15 (lo : Nat) : Nat := if 3 * year ≤ lo then 3 * lo else 15 * prisonLegalMin

/-- Source: Lei 35/1994 [corpo] art. 3 A 39) (vigor 1994-12-13). Fine: maximum reduced by one third (×3), minimum to the legal minimum (10 days, A 8). -/
def attFineMax3 (fhi : Nat) : Nat := 2 * fhi

/-- Source: Lei 35/1994 [corpo] art. 3 A 39) (vigor 1994-12-13). Prison with maximum not above 3 years may be replaced by a fine within the general limits. -/
def attReplaceableByFine (hi : Nat) : Bool := decide (hi ≤ 3 * year)

theorem att_agrees_with_frames (lo hi : Nat) (hlo : 0 < lo) :
    attMax15 hi = Law.Penal.Frames.attHi15 hi ∧ attMin15 lo = Law.Penal.Frames.attLo15 lo := by
  have he : Law.Penal.Frames.effLo lo = lo := by
    simp [Law.Penal.Frames.effLo]; omega
  refine ⟨?_, ?_⟩
  · simp [attMax15, Law.Penal.Frames.attHi15]; omega
  · simp [attMin15, Law.Penal.Frames.attLo15, he, prisonLegalMin, Law.Penal.Frames.prisonMin]

theorem att_min_cliff : attMin15 (3 * year - 1) = 15 * 30 ∧ attMin15 (3 * year) = 15 * 216 := by decide

/-- Source: Lei 35/1994 [corpo] art. 3 A 40) (vigor 1994-12-13). Dispensa de pena: penalty within the limb (fine not above 120 days, or the prison limb given as input), diminished illicitness and guilt, damage repaired, no prevention objection. -/
def dispensaAvailable (prisonLimbOk : Bool) (fineDays : Option Nat)
    (diminished damageRepaired noPreventionObjection : Bool) : Bool :=
  (prisonLimbOk || (match fineDays with | some f => decide (f ≤ 120) | none => false)) &&
    diminished && damageRepaired && noPreventionObjection

/-- Source: Lei 35/1994 [corpo] art. 3 A 40) (vigor 1994-12-13). The judgment may be postponed for re-examination within one year. -/
def dispensaPostponementOk (days : Nat) : Bool := decide (days ≤ 1 * year)

/-- Source: Lei 35/1994 [corpo] art. 3 A 41) (vigor 1994-12-13). Recidivism: intentional crime to be punished with effective prison above 6 months, after a final conviction to effective prison above 6 months for another intentional crime, and censurable. -/
def recidivist (presentIntentional : Bool) (presentPrison : Nat) (prevIntentional : Bool)
    (prevPrison : Nat) (prevFinal censurable : Bool) : Bool :=
  presentIntentional && decide (6 * month < presentPrison) && prevIntentional &&
    decide (6 * month < prevPrison) && prevFinal && censurable

/-- Source: Lei 35/1994 [corpo] art. 3 A 42) (vigor 1994-12-13). Recidivist frame: maximum unchanged; the raise of the minimum (amount `raisedLo` set elsewhere) capped by the heaviest previous penalty. -/
def recidivistFrame (lo hi raisedLo heaviestPrevious : Nat) : Nat × Nat :=
  (lo + min (raisedLo - lo) heaviestPrevious, hi)

/-- Source: Lei 35/1994 [corpo] art. 3 A 43) (vigor 1994-12-13). Concurso: single frame from the highest concrete penalty to their sum, capped at 25 years (prison) or 900 days (fine). -/
def concursoFrame (penalties : List Nat) (isPrison : Bool) : Nat × Nat :=
  (penalties.foldr max 0, min penalties.sum (if isPrison then 25 * year else 900))

theorem concurso_nonempty (ps : List Nat) (b : Bool)
    (h : ∀ p ∈ ps, p ≤ (if b then 25 * year else 900)) :
    (concursoFrame ps b).1 ≤ (concursoFrame ps b).2 := by
  simp only [concursoFrame]
  induction ps with
  | nil => simp
  | cons p ps ih =>
    have hp := h p (by simp)
    have ih' := ih (fun q hq => h q (by simp [hq]))
    simp only [List.foldr_cons, List.sum_cons] at *
    omega

/-- Source: Lei 35/1994 [corpo] art. 3 A 46) (vigor 1994-12-13). Detention is discounted in full on prison, and on a fine at the rate of at least one fine day per day of deprivation (`ratio` ≥ 1). -/
def discountedPenalty (penalty deprivedDays ratio : Nat) (isPrison : Bool) : Nat :=
  if isPrison then penalty - deprivedDays else penalty - deprivedDays * max ratio 1

/-! ## A 51)–67) — indeterminate penalties and security measures -/

/-- Source: Lei 35/1994 [corpo] art. 3 A 51) (vigor 1994-12-13). For crimes before 25 years of age, arts. 83–84 apply only after at least 1 year of prison served. -/
def youngIndeterminateApplies (ageAtCrimes priorPrisonServed : Nat) : Bool :=
  decide (25 ≤ ageAtCrimes) || decide (1 * year ≤ priorPrisonServed)

/-- Source: Lei 35/1994 [corpo] art. 3 A 51) (vigor 1994-12-13). For such agents the maximum is the concrete prison plus 4 years (art. 83) or 2 years (art. 84). -/
def youngIndeterminateMax (concretePrison : Nat) (art83 : Bool) : Nat :=
  concretePrison + (if art83 then 4 else 2) * year

/-- Source: Lei 35/1994 [corpo] art. 3 A 55) (vigor 1994-12-13). New art. 90 n.ºs 1–2: the prison administration reports at least 2 months before the minimum; the LC lasts the time to the maximum, never above 5 years. -/
def indeterminateLC (minDay maxDay releaseDay : Nat) : Nat × Nat :=
  (minDay - 2 * month, min (maxDay - releaseDay) (5 * year))

/-- Source: Lei 35/1994 [corpo] art. 3 A 56) (vigor 1994-12-13). New art. 91 n.º 2: minimum internment of 3 years for a crime against persons or of common danger punishable above 5 years, unless release is compatible with the legal order. -/
def internmentMin (personsOrCommonDanger : Bool) (maxPenalty : Nat) (releaseCompatible : Bool) : Nat :=
  if personsOrCommonDanger && decide (5 * year < maxPenalty) && !releaseCompatible then 3 * year else 0

/-- Source: Lei 35/1994 [corpo] art. 3 A 57) (vigor 1994-12-13). New art. 92 n.ºs 2–3: internment capped at the maximum of the penalty, prorogable by periods of 2 years if the crime is punishable above 8 years and the danger is grave. -/
def internmentLimit (maxPenalty prorogations : Nat) (graveDanger : Bool) : Nat :=
  maxPenalty + (if decide (8 * year < maxPenalty) && graveDanger then 2 * year * prorogations else 0)

theorem internment_min_le_cap (p : Bool) (m : Nat) (r : Bool) (k : Nat) (g : Bool) :
    internmentMin p m r ≤ internmentLimit m k g := by
  simp only [internmentMin, internmentLimit]
  split <;> rename_i h
  · simp at h; split <;> omega
  · split <;> omega

/-- Read subordinate to the n.º 2 cap, the prorogation never extends the internment. -/
theorem prorogation_inert_under_cap (m k : Nat) (g : Bool) :
    min (internmentLimit m k g) m = m := by
  simp only [internmentLimit]; split <;> omega

/-- Source: Lei 35/1994 [corpo] art. 3 A 58) (vigor 1994-12-13). New art. 94 n.º 2: liberdade para prova between 2 and 5 years, "todavia" never beyond the time left to the internment maximum. -/
def probationPeriodOk (p remaining : Nat) : Bool :=
  decide (min (2 * year) remaining ≤ p) && decide (p ≤ min (5 * year) remaining)

theorem probation_conjunction_empty (p r : Nat) (hr : r < 2 * year) :
    ¬ (2 * year ≤ p ∧ p ≤ 5 * year ∧ p ≤ r) := by omega

/-- Source: Lei 35/1994 [corpo] art. 3 A 60) (vigor 1994-12-13). New art. 96: execution of internment may not start 2 years or more after the decision without re-examination. -/
def reexaminationRequired (daysSinceDecision : Nat) : Bool := decide (2 * year ≤ daysSinceDecision)

/-- Source: Lei 35/1994 [corpo] art. 3 A 63) (vigor 1994-12-13). New art. 99 n.ºs 2–4: when internment ends, LC at half of the penalty if compatible; community work may cover up to 1 year of the gap to half (on request, if compatible); LC at 2/3 in any case. -/
def afterInternmentLC (penalty timeCounted communityWorkDays : Nat) (compatible requested : Bool) : Bool :=
  (decide (penalty ≤ 2 * timeCounted) && compatible) ||
  (requested && compatible && decide (communityWorkDays ≤ 1 * year) &&
    decide (penalty ≤ 2 * (timeCounted + communityWorkDays))) ||
  decide (2 * penalty ≤ 3 * timeCounted)

/-- Source: Lei 35/1994 [corpo] art. 3 A 64) (vigor 1994-12-13). New art. 100 n.ºs 2, 4: interdiction of 1 to 5 years, prorogable once by 3 years; total available. -/
def activityInterdictionMax (prorogued : Bool) : Nat := 5 * year + (if prorogued then 3 * year else 0)

/-- Source: Lei 35/1994 [corpo] art. 3 A 64) (vigor 1994-12-13). New art. 100 n.º 4: re-examination when the suspension of the period (deprivation of liberty) lasts 2 years or more. -/
def interdictionReexam (suspendedDays : Nat) : Bool := decide (2 * year ≤ suspendedDays)

/-- Source: Lei 35/1994 [corpo] art. 3 A 66) (vigor 1994-12-13). New art. 102: interdiction of licence, minimum 2 years if another was decreed in the 5 years before the fact, otherwise the art. 100 n.º 2 frame (1–5 years). -/
def licenceInterdictionOk (priorWithin5Years : Bool) (p : Nat) : Bool :=
  decide ((if priorWithin5Years then 2 * year else 1 * year) ≤ p) && decide (p ≤ 5 * year)

/-- Source: Lei 35/1994 [corpo] art. 3 A 67) (vigor 1994-12-13). New art. 103: after a refused request for extinction, a new request only after one year. -/
def newExtinctionRequestAllowed (daysSinceRefusal : Nat) : Bool := decide (1 * year ≤ daysSinceRefusal)

/-! ## A 72)–80) — complaint and prescription -/

/-- Who holds the right of complaint. -/
inductive ComplaintHolder | offended | legalRepresentative
  deriving DecidableEq, Repr

/-- Source: Lei 35/1994 [corpo] art. 3 A 72) (vigor 1994-12-13). New art. 113 n.º 3: offended under 16 or without discernment → legal representative. -/
def complaintHolder (age : Nat) (discernment : Bool) : ComplaintHolder :=
  if age < 16 || !discernment then .legalRepresentative else .offended

/-- Source: Lei 35/1994 [corpo] art. 3 A 77) (vigor 1994-12-13). New art. 120 n.º 2: the suspension of prescription while proceedings are pending (b) may not exceed 3 years. -/
def pendingSuspensionCounted (pendingDays : Nat) : Nat := min pendingDays (3 * year)

/-- Security measure kinds for prescription. -/
inductive MeasureKind | custodial | nonCustodial | licenceCassation
  deriving DecidableEq, Repr

/-- Source: Lei 35/1994 [corpo] art. 3 A 80) (vigor 1994-12-13). New art. 124: security measures prescribe in 15 (custodial) or 10 (non-custodial) years; cassação of licence in 5 years. -/
def measurePrescription : MeasureKind → Nat
  | .custodial => 15 * year
  | .nonCustodial => 10 * year
  | .licenceCassation => 5 * year

/-! ## B — special part -/

/-- Source: Lei 35/1994 [corpo] art. 3 B 87) (vigor 1994-12-13). Alternative fine for prison up to 3 years, bracket reading: up to 1 y ↔ 120 d, up to 2 y ↔ 240 d, up to 3 y ↔ 360 d. -/
def altFineBracket (prisonMax : Nat) : Option Nat :=
  if prisonMax ≤ 1 * year then some 120
  else if prisonMax ≤ 2 * year then some 240
  else if prisonMax ≤ 3 * year then some 360
  else none

/-- Source: Lei 35/1994 [corpo] art. 3 B 87) (vigor 1994-12-13). Linear reading: 120 fine days per year of prison (prison in days / 3), up to 3 years. -/
def altFineLinear (prisonMax : Nat) : Option Nat :=
  if prisonMax ≤ 3 * year then some (prisonMax / 3) else none

theorem readings_agree_at_anchors :
    ∀ k ∈ [1, 2, 3], altFineBracket (k * year) = altFineLinear (k * year) := by decide

theorem readings_differ_below_one_year :
    altFineBracket (6 * month) = some 120 ∧ altFineLinear (6 * month) = some 60 := by decide

/-- A special-part frame with an alternative fine (prison maximum in days, fine maximum in days). -/
structure AltFrame where
  label : String
  prisonMax : Nat
  fineMax : Nat
  deriving Repr

/-- Source: Lei 35/1994 [corpo] art. 3 B 116) (vigor 1994-12-13). Sample frames: new art. 181 n.º 1 (injúria, 3 months / 120 days), art. 185 n.º 1 (6 months / 240 days). -/
def framesHonour : List AltFrame :=
  [⟨"181.1 injuria", 3 * month, 120⟩, ⟨"185.1 memoria de pessoa falecida", 6 * month, 240⟩]

/-- Source: Lei 35/1994 [corpo] art. 3 B 118) (vigor 1994-12-13). Sample frame: new art. 190 n.º 1 (violação de domicílio, 1 year / 240 days). -/
def framesPrivacy : List AltFrame := [⟨"190.1 violacao de domicilio", 1 * year, 240⟩]

/-- Source: Lei 35/1994 [corpo] art. 3 B 119) (vigor 1994-12-13). Sample frames: new arts. 204 n.º 1 (5 years / 600 days), 208 n.º 1 (2 years / 240 days), 209 n.º 1 (1 year / 120 days), 216 n.º 1 (6 months / 60 days). -/
def framesProperty : List AltFrame :=
  [⟨"204.1 furto qualificado", 5 * year, 600⟩, ⟨"208.1 furto de uso", 2 * year, 240⟩,
   ⟨"209.1 coisa achada", 1 * year, 120⟩, ⟨"216.1 alteracao de marcos", 6 * month, 60⟩]

/-- Source: Lei 35/1994 [corpo] art. 3 B 146) (vigor 1994-12-13). Sample frames: new arts. 278 n.º 1 (3 years / 600 days), 281 n.º 2 (1 year / 240 days), 281 n.º 3 (6 months / 120 days). -/
def framesCommonDanger : List AltFrame :=
  [⟨"278.1 danos contra a natureza", 3 * year, 600⟩, ⟨"281.2", 1 * year, 240⟩, ⟨"281.3", 6 * month, 120⟩]

/-- Source: Lei 35/1994 [corpo] art. 3 B 184) (vigor 1994-12-13). New art. 368 n.º 1 (denegação de justiça): prison up to 2 years or fine up to 120 days. -/
def frameDenegacao : AltFrame := ⟨"368.1 denegacao de justica", 2 * year, 120⟩

/-- The fine is at least what one of the B 87 readings gives (raised limits are allowed by the exception). -/
def meetsSomeReading (f : AltFrame) : Bool :=
  f.prisonMax > 3 * year ||
    (match altFineBracket f.prisonMax with | some n => decide (n ≤ f.fineMax) | none => false) ||
    (match altFineLinear f.prisonMax with | some n => decide (n ≤ f.fineMax) | none => false)

theorem sample_frames_meet_a_reading :
    (framesHonour ++ framesPrivacy ++ framesProperty ++ framesCommonDanger).all meetsSomeReading = true := by
  decide

theorem denegacao_below_both_readings :
    meetsSomeReading frameDenegacao = false ∧
    altFineBracket frameDenegacao.prisonMax = some 240 ∧ altFineLinear frameDenegacao.prisonMax = some 240 := by
  decide

/-- Source: Lei 35/1994 [corpo] art. 3 B 88) (vigor 1994-12-13). Homicídio qualificado (art. 132): prison 12 to 25 years. -/
def qualifiedHomicideFrame : Nat × Nat := (12 * year, 25 * year)

theorem qualified_homicide_within_limit :
    prisonWithinLimit qualifiedHomicideFrame.2 = true := by decide

/-- Value classes of new art. 202. -/
inductive ValueClass | diminuto | ordinary | elevado | consideravel
  deriving DecidableEq, Repr

/-- Source: Lei 35/1994 [corpo] art. 3 B 119) (vigor 1994-12-13). New art. 202 a)–c): valor elevado > 50 UC, consideravelmente elevado > 200 UC, diminuto ≤ 1 UC, UC at the time of the fact. -/
def valueClass (v uc : Cents) : ValueClass :=
  if v ≤ uc then .diminuto
  else if v > 200 * uc then .consideravel
  else if v > 50 * uc then .elevado
  else .ordinary

/-- A prison frame with optional alternative fine (`none` fine = no alternative; `some 0` = general fine). -/
structure Frame where
  lo : Nat
  hi : Nat
  altFine : Option Nat
  deriving DecidableEq, Repr

/-- Source: Lei 35/1994 [corpo] art. 3 B 119) (vigor 1994-12-13). New arts. 203–204: furto up to 3 years or fine; n.º 1 circumstances → up to 5 years or 600 days; n.º 2 → 2 to 8 years; n.º 3 the strongest circumstance sets the frame; n.º 4 no qualification for diminuto value. -/
def theftFrame (v uc : Cents) (otherN1 otherN2 : Bool) : Frame :=
  match valueClass v uc with
  | .diminuto => ⟨0, 3 * year, some 0⟩
  | c =>
    if c == .consideravel || otherN2 then ⟨2 * year, 8 * year, none⟩
    else if c == .elevado || otherN1 then ⟨0, 5 * year, some 600⟩
    else ⟨0, 3 * year, some 0⟩

/-- Source: Lei 35/1994 [corpo] art. 3 B 119) (vigor 1994-12-13). New art. 205 n.ºs 1, 4, 5: abuso de confiança up to 3 years or fine; valor elevado up to 5 years or 600 days; consideravelmente elevado, or legal deposit / tutor / curator / judicial depositary, 1 to 8 years. -/
def breachOfTrustFrame (v uc : Cents) (legalDepositary : Bool) : Frame :=
  if legalDepositary || valueClass v uc == .consideravel then ⟨1 * year, 8 * year, none⟩
  else if valueClass v uc == .elevado then ⟨0, 5 * year, some 600⟩
  else ⟨0, 3 * year, some 0⟩

/-- Source: Lei 35/1994 [corpo] art. 3 B 119) (vigor 1994-12-13). New art. 210: roubo 1 to 8 years; 3 to 15 years with danger to life / grave injury, or any art. 204 circumstance (not for diminuto value); 8 to 16 years if death results. -/
def robberyFrame (v uc : Cents) (dangerOrGraveInjury art204Circumstance death : Bool) : Frame :=
  if death then ⟨8 * year, 16 * year, none⟩
  else if dangerOrGraveInjury ||
      (art204Circumstance && valueClass v uc != .diminuto) then ⟨3 * year, 15 * year, none⟩
  else ⟨1 * year, 8 * year, none⟩

theorem diminuto_blocks_qualification (v uc : Cents) (h : v ≤ uc) (a b : Bool) :
    theftFrame v uc a b = ⟨0, 3 * year, some 0⟩ ∧ robberyFrame v uc false true false = ⟨1 * year, 8 * year, none⟩ := by
  have hc : valueClass v uc = .diminuto := by simp [valueClass, h]
  simp [theftFrame, robberyFrame, hc]

theorem theft_monotone_in_value (uc : Int) (hu : 0 < uc) :
    (theftFrame (51 * uc) uc false false).hi = 5 * year ∧
    (theftFrame (201 * uc) uc false false).lo = 2 * year ∧
    (theftFrame (50 * uc) uc false false).hi = 3 * year := by
  have h1 : valueClass (51 * uc) uc = .elevado := by
    have a : ¬ (51 * uc ≤ uc) := by omega
    have b : ¬ (51 * uc > 200 * uc) := by omega
    have c : 51 * uc > 50 * uc := by omega
    simp only [valueClass, a, b, c, if_false, if_true]
  have h2 : valueClass (201 * uc) uc = .consideravel := by
    have a : ¬ (201 * uc ≤ uc) := by omega
    have b : 201 * uc > 200 * uc := by omega
    simp only [valueClass, a, b, if_false, if_true]
  have h3 : valueClass (50 * uc) uc = .ordinary := by
    have a : ¬ (50 * uc ≤ uc) := by omega
    have b : ¬ (50 * uc > 200 * uc) := by omega
    have c : ¬ (50 * uc > 50 * uc) := by omega
    simp only [valueClass, a, b, c, if_false]
  simp [theftFrame, h1, h2, h3]

end Law.Acts.Varios.P1787
