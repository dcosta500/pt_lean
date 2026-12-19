import Law.Common

/-!
# DL 247/2015 — Statute of the forest-guard career (carreira de guarda-florestal), batch 007

## Articles formalized (all, [decreto])
15 (right to hold and carry weapons: active / retired, five-yearly medical certificate, automatic suspension),
17 n.º 3 (holiday map by 15 April, posted until year end), 18 (merit leave ≤ 5 days, 12-month window, interruption),
25-A (entry: 180-day probation, course with success, ranking, cessation, dispensa), 25-B (admission conditions,
age 18–26 on 31 December of the notice year), 26 (promotion: ≥ 3 years in category and evaluation ≥ adequado),
28 (placement modes, ban on posto territorial for oferecimento / excecional, 1 July, order of category and seniority),
29 (two years between placements by oferecimento), 32 (relocated centre: same location, else unit within 60 km),
34 (exceptional placement: grounds, 3 to 12 months, ends with its grounds), 35 (installation leave: > 50 km and
real change of residence, ≤ 5 consecutive days immediately before presentation), 40 (five-day week, every day is a
normal working day, monthly Saturday+Sunday rest), 47 (time of service not counted), 50 n.º 1-2 (repositioning,
28 € minimum-increase bump).

## Modelling choices and readings
* Dates use `Law.Date`; "anos" / "meses" are counted as calendar anniversaries (same day and month), with the
  end day included; the statute gives no boundary convention, and a 29 February start is not normalised.
* Art. 15 n.º 2-3 "a cada cinco anos", counted from the publication of the change of situation or from the
  acquisition of the weapon: the anchor date is an input (the text does not say which applies when both exist).
  Two readings of when the first certificate is due: (B, main) at the end of each completed five-year cycle,
  (A) at the start of the retired situation and then every five years. `cert_readings_differ` gives the exact
  cases where they part (number of certificates = completed cycles).
* Art. 15: weapon classes other than B, B1, C, D are lumped as `other`; the arms regime (Lei 5/2006) is not
  modelled; the "manifesto" duty of an owner is a separate obligation, not a condition of the right.
* Art. 18 n.º 2 "cinco dias em cada ano": read as days granted per calendar year of the despacho (input).
* Art. 25-A n.º 6: the 180 days are calendar days counted from the first day; n.º 5 requires both conditions
  ("não preencha os requisitos … e o seu comportamento se revele incompatível"). Ties in n.º 3 ranking: not stated.
* Art. 25-B c): the age on 31 December is `year − birth year` (the birthday has always passed by then).
* Art. 34 n.º 1 "descendentes e ascendentes a cargo": "a cargo" read as applying to both.
* Art. 40 n.º 4: the monthly weekend is a Saturday in that month followed by the Sunday after it, both rest days.
* Art. 50: the remuneration positions of the career are an ascending input list of base pays (the table is not in
  the article); n.º 1 = first position strictly above the current pay.
* Judgment calls ("sempre que possível", "imperiosa necessidade", "excecional zelo", aptitude) are Bool inputs.

## Notes (not findings)
* Art. 15 n.º 4 suspends the n.º 1 right on "reforma ou aposentação por invalidez decorrente de incapacidade
  psíquica", but n.º 1 covers only guards "na situação de ativo"; any retirement already moves the guard to n.º 2,
  whose n.º 5 does not list that ground (`psychic_invalidity_irrelevant_when_retired`). The n.º 2 medical
  certificate (psychic faculties) covers the case, so this is a redundancy, not a loophole.
* Art. 50 n.º 2 moves the guard one further position when the increase is below 28 €, but does not guarantee a
  28 € increase (`bump_does_not_guarantee_28`), and is silent when there is no further position (we return
  `none`). Art. 50 is a one-off transitional rule applied at entry into force.
* Art. 28 n.º 4 and art. 34 n.º 1 agree (exceptional placement never to a posto territorial).

## Findings
None.

## Left out
Art. 17 n.º 1, 2, 4 (LTFP / Código do Trabalho holiday entitlement; rotation "sempre que possível"),
art. 25-A n.º 1, 7 and 25-B d) contents (LTFP procedure, course regulation), art. 26 n.º 3,
art. 40 n.º 1, 5, 6 (LTFP references), art. 50 n.º 3-4 (identity card model, non-application of DL 111/98).
-/

namespace Law.Acts.DL_247_2015.P007

open Law

/-! ### Date helpers -/

/-- Same day and month, `k` years later (no 29 February normalisation). -/
def addYears (t : Date) (k : Nat) : Date := ⟨t.y + k, t.m, t.d⟩

/-- Whole years completed from `a` to `t` (anniversary reached). -/
def yearsCompleted (a t : Date) : Nat :=
  if a.m * 100 + a.d ≤ t.m * 100 + t.d then t.y - a.y else t.y - a.y - 1

/-! ### Art. 15 — weapons -/

inductive WeaponClass | B | B1 | C | D | other
  deriving DecidableEq, Repr

/-- Source: DL 247/2015 [decreto] art. 15 n.º 1-2 (vigor 2018-12-19). Classes covered by the licence-free right. -/
def coveredClass : WeaponClass → Bool
  | .B | .B1 | .C | .D => true
  | .other => false

structure GuardStatus where
  active : Bool                    -- situação de ativo (false = reforma ou aposentação)
  dismissed : Bool                 -- demissão
  suspended : Bool                 -- suspensão
  preventiveSuspension : Bool      -- suspensão preventiva de serviço
  psychicInvalidityRetirement : Bool
  judicialDisarmament : Bool       -- medida judicial de desarmamento / interdição do uso de armas
  certificateTimely : Bool         -- n.º 2 certificate presented on time
  deriving DecidableEq, Repr

/-- Source: DL 247/2015 [decreto] art. 15 n.º 1, 4 (vigor 2018-12-19). Active guard's right, with automatic suspension grounds. -/
def activeRight (s : GuardStatus) : Bool :=
  s.active && !(s.dismissed || s.suspended || s.preventiveSuspension || s.psychicInvalidityRetirement
    || s.judicialDisarmament)

/-- Source: DL 247/2015 [decreto] art. 15 n.º 2, 5 (vigor 2018-12-19). Retired guard's right: timely certificate, no judicial measure. -/
def retiredRight (s : GuardStatus) : Bool :=
  !s.active && !s.judicialDisarmament && s.certificateTimely

/-- Source: DL 247/2015 [decreto] art. 15 n.º 1-2, 4-5 (vigor 2018-12-19). Licence-free right to hold, use and carry a weapon of class `c`. -/
def weaponRight (s : GuardStatus) (c : WeaponClass) : Bool :=
  coveredClass c && (activeRight s || retiredRight s)

/-- Source: DL 247/2015 [decreto] art. 15 n.º 3 (vigor 2018-12-19). Completed five-year cycles since the anchor (publication of the change of situation, or acquisition of the weapon). -/
def certCycles (anchor t : Date) : Nat := yearsCompleted anchor t / 5

/-- Source: DL 247/2015 [decreto] art. 15 n.º 2-3, 5 (vigor 2018-12-19). Reading B (main): one certificate due at the end of each completed five-year cycle. -/
def certTimelyB (anchor t : Date) (certs : Nat) : Bool := certCycles anchor t ≤ certs

/-- Source: DL 247/2015 [decreto] art. 15 n.º 2-3, 5 (vigor 2018-12-19). Reading A: a certificate at the start, then one per cycle. -/
def certTimelyA (anchor t : Date) (certs : Nat) : Bool := certCycles anchor t + 1 ≤ certs

theorem active_never_uses_retired (s : GuardStatus) (h : s.active = true) : retiredRight s = false := by
  simp [retiredRight, h]

/-- The psychic-invalidity ground of n.º 4 has no effect once the guard is retired (only n.º 2 / n.º 5 apply). -/
theorem psychic_invalidity_irrelevant_when_retired (s : GuardStatus) (h : s.active = false) (c : WeaponClass) :
    weaponRight { s with psychicInvalidityRetirement := true } c
      = weaponRight { s with psychicInvalidityRetirement := false } c := by
  simp [weaponRight, activeRight, retiredRight, h]

theorem judicial_measure_always_suspends (s : GuardStatus) (h : s.judicialDisarmament = true) (c : WeaponClass) :
    weaponRight s c = false := by
  cases s; simp_all [weaponRight, activeRight, retiredRight]

theorem cert_readings_differ (a t : Date) (n : Nat) :
    (certTimelyB a t n = true ∧ certTimelyA a t n = false) ↔ n = certCycles a t := by
  simp [certTimelyB, certTimelyA]; omega

/-- In the first five years after retirement reading B demands no certificate at all. -/
example : certTimelyB ⟨2020, 6, 1⟩ ⟨2025, 5, 31⟩ 0 = true ∧ certTimelyB ⟨2020, 6, 1⟩ ⟨2025, 6, 1⟩ 0 = false := by
  decide

/-! ### Art. 17 — holiday map -/

/-- Source: DL 247/2015 [decreto] art. 17 n.º 3 (vigor 1900-01-01). The holiday map of year `y` is due by 15 April of `y`. -/
def holidayMapOnTime (y : Nat) (made : Date) : Bool := made.y == y && decide (made ≤ ⟨y, 4, 15⟩)

/-- Source: DL 247/2015 [decreto] art. 17 n.º 3 (vigor 1900-01-01). The map must be posted from 15 April to 31 December of `y`. -/
def holidayMapMustBePosted (y : Nat) (d : Date) : Bool := decide ((⟨y, 4, 15⟩ : Date) ≤ d) && decide (d ≤ ⟨y, 12, 31⟩)

/-! ### Art. 18 — merit leave -/

/-- Source: DL 247/2015 [decreto] art. 18 n.º 2 (vigor 1900-01-01). Annual ceiling of merit leave, in days. -/
def meritLeaveMaxDays : Nat := 5

/-- Source: DL 247/2015 [decreto] art. 18 n.º 1-2 (vigor 1900-01-01). A grant is lawful if the merit ground holds, the grantor is competent (minister or delegate) and the year's total stays ≤ 5 days. -/
def meritGrantOk (meritGround competent : Bool) (alreadyThisYear requested : Nat) : Bool :=
  meritGround && competent && decide (alreadyThisYear + requested ≤ meritLeaveMaxDays)

/-- Source: DL 247/2015 [decreto] art. 18 n.º 2 (vigor 1900-01-01). A merit-leave day must fall within 12 months of the despacho. -/
def meritDayInWindow (despacho d : Date) : Bool := decide (despacho ≤ d) && decide (d ≤ addYears despacho 1)

/-- Source: DL 247/2015 [decreto] art. 18 n.º 3 (vigor 1900-01-01). Interruption only by the granting entity on imperative service need. -/
def meritInterruptionOk (byGrantor imperativeNeed : Bool) : Bool := byGrantor && imperativeNeed

/-- Source: DL 247/2015 [decreto] art. 18 n.º 2 (vigor 1900-01-01). Merit leave causes no loss of pay or service time: pay during leave = normal pay. -/
def payDuringMeritLeave (normalPay : Cents) : Cents := normalPay

theorem merit_cap (g c : Bool) (a r : Nat) (h : meritGrantOk g c a r = true) : a + r ≤ 5 := by
  simp [meritGrantOk, meritLeaveMaxDays] at h; omega

/-! ### Art. 25-A — entry and probation -/

/-- Source: DL 247/2015 [decreto] art. 25-A n.º 6 (vigor 2018-12-19). Length of the probation period in days. -/
def probationDays : Nat := 180

/-- Source: DL 247/2015 [decreto] art. 25-A n.º 6 (vigor 2018-12-19). Day `d` is within the probation started on `start` (start day counted). -/
def inProbation (start d : Date) : Bool := decide (start ≤ d) && decide (d.toDays < start.toDays + probationDays)

inductive ProbationOutcome
  | confirmed      -- course with success
  | ceases         -- n.º 4: no compensation, return to prior legal situation
  | dispensed      -- n.º 5: despacho of the comandante-geral
  deriving DecidableEq, Repr

/-- Source: DL 247/2015 [decreto] art. 25-A n.º 2, 4-5 (vigor 2018-12-19). Outcome of probation; dispensa needs both unmet requirements and incompatible conduct (arts. 3 and 11), plus a reasoned proposal. -/
def probationOutcome (courseSuccess requirementsUnmet conductIncompatible proposal : Bool) : ProbationOutcome :=
  if requirementsUnmet && conductIncompatible && proposal then .dispensed
  else if courseSuccess then .confirmed else .ceases

/-- Source: DL 247/2015 [decreto] art. 25-A n.º 4 (vigor 2018-12-19). Compensation on unsuccessful probation: none. -/
def compensationOnFailure : Cents := 0

/-- Source: DL 247/2015 [decreto] art. 25-A n.º 3 (vigor 2018-12-19). Ranking by final course classification (higher first; ties not regulated). -/
def rankedBefore (scoreA scoreB : Nat) : Bool := scoreB < scoreA

theorem dispensa_needs_both (c p : Bool) :
    probationOutcome c true false p ≠ .dispensed ∧ probationOutcome c false true p ≠ .dispensed := by
  cases c <;> cases p <;> decide

/-! ### Art. 25-B — admission conditions -/

/-- Source: DL 247/2015 [decreto] art. 25-B c) (vigor 2018-12-19). Age on 31 December of the notice year. -/
def ageOnDec31 (birth : Date) (noticeYear : Nat) : Int := (noticeYear : Int) - birth.y

/-- Source: DL 247/2015 [decreto] art. 25-B c) (vigor 2018-12-19). Not under 18 and not yet 27 on 31 December of the year the notice is published. -/
def ageOk (birth : Date) (noticeYear : Nat) : Bool :=
  decide (18 ≤ ageOnDec31 birth noticeYear) && decide (ageOnDec31 birth noticeYear < 27)

structure Candidate where
  portuguese : Bool
  nationalityDispensed : Bool     -- by the Constitution, convention or special law
  notBarredFromPublicFunctions : Bool
  birth : Date
  fitAndVaccinated : Bool         -- d)
  year12OrEquivalent : Bool       -- e)
  conscientiousObjector : Bool    -- f)
  deriving Repr

/-- Source: DL 247/2015 [decreto] art. 25-B (vigor 2018-12-19). All admission conditions a) to f). -/
def admissible (c : Candidate) (noticeYear : Nat) : Bool :=
  (c.portuguese || c.nationalityDispensed) && c.notBarredFromPublicFunctions && ageOk c.birth noticeYear
    && c.fitAndVaccinated && c.year12OrEquivalent && !c.conscientiousObjector

/-- Only the birth year matters: the window is birth years `Y − 26 … Y − 18`. -/
theorem age_window (b : Date) (y : Nat) : ageOk b y = true ↔ b.y + 18 ≤ y ∧ y < b.y + 27 := by
  simp [ageOk, ageOnDec31]; omega

/-! ### Art. 26 — promotion -/

inductive Category | guardaFlorestal | mestreFlorestal | mestreFlorestalPrincipal
  deriving DecidableEq, Repr

/-- Source: DL 247/2015 [decreto] art. 26 n.º 1-2 (vigor 1900-01-01). Category from which one is recruited to `target`. -/
def feederCategory : Category → Option Category
  | .mestreFlorestalPrincipal => some .mestreFlorestal
  | .mestreFlorestal => some .guardaFlorestal
  | .guardaFlorestal => none

/-- Source: DL 247/2015 [decreto] art. 26 n.º 1-2 (vigor 1900-01-01). Eligibility for the promotion competition: feeder category, ≥ 3 years in it, evaluation adequado or higher. -/
def promotionEligible (target current : Category) (yearsInCategory : Nat) (evalAdequateOrBetter : Bool) : Bool :=
  feederCategory target == some current && decide (3 ≤ yearsInCategory) && evalAdequateOrBetter

theorem no_skipping (y : Nat) (e : Bool) :
    promotionEligible .mestreFlorestalPrincipal .guardaFlorestal y e = false := by
  simp [promotionEligible, feederCategory]

/-! ### Arts. 28, 29, 34 — placements -/

inductive PlacementMode | oferecimento | nomeacaoSuperior | convite | alteracaoCentro | excecional
  deriving DecidableEq, Repr

/-- Source: DL 247/2015 [decreto] art. 28 n.º 4 (vigor 1900-01-01). Oferecimento and exceptional placements may not go to a centre coinciding with a posto territorial. -/
def destinationAllowed (m : PlacementMode) (coincidesWithPosto : Bool) : Bool :=
  !((m == .oferecimento || m == .excecional) && coincidesWithPosto)

/-- Source: DL 247/2015 [decreto] art. 28 n.º 3, 5 (vigor 1900-01-01). Effective date: 1 July for oferecimento and promotion placements, otherwise the habilitating despacho decides (none). -/
def fixedEffectiveDate (m : PlacementMode) (y : Nat) : Option Date :=
  match m with
  | .oferecimento | .nomeacaoSuperior => some ⟨y, 7, 1⟩
  | _ => none

def categoryRank : Category → Nat
  | .guardaFlorestal => 0
  | .mestreFlorestal => 1
  | .mestreFlorestalPrincipal => 2

/-- Source: DL 247/2015 [decreto] art. 28 n.º 5 (vigor 1900-01-01). Order of 1 July placements: descending category, then descending seniority. -/
def placedBefore (catA : Category) (senA : Nat) (catB : Category) (senB : Nat) : Bool :=
  decide (categoryRank catB < categoryRank catA) || (categoryRank catA == categoryRank catB && decide (senB < senA))

/-- Source: DL 247/2015 [decreto] art. 29 n.º 1-2 (vigor 1900-01-01). A new placement by oferecimento needs an express request and two years since the previous one. -/
def oferecimentoAllowed (expressRequest : Bool) (previous : Option Date) (d : Date) : Bool :=
  expressRequest && match previous with
    | none => true
    | some p => decide (addYears p 2 ≤ d)

inductive ExceptionalGround
  | ownHealth | spouseOrPartnerHealth | descendantHealth | ascendantHealth | familyReunion
  deriving DecidableEq, Repr

/-- Source: DL 247/2015 [decreto] art. 34 n.º 1 (vigor 1900-01-01). Ground check: dependants must be "a cargo"; family reunion needs both spouses in the career. -/
def groundOk (g : ExceptionalGround) (dependent bothInCareer : Bool) : Bool :=
  match g with
  | .ownHealth | .spouseOrPartnerHealth => true
  | .descendantHealth | .ascendantHealth => dependent
  | .familyReunion => bothInCareer

/-- Source: DL 247/2015 [decreto] art. 34 n.º 1-2 (vigor 1900-01-01). Exceptional placement: valid ground, same category, centre not a posto territorial, 3 to 12 months (extensions likewise), and only while the grounds persist. -/
def exceptionalPlacementOk (g : ExceptionalGround) (dependent bothInCareer sameCategory coincidesWithPosto
    groundsPersist : Bool) (months : Nat) : Bool :=
  groundOk g dependent bothInCareer && sameCategory && !coincidesWithPosto && groundsPersist
    && decide (3 ≤ months) && decide (months ≤ 12)

theorem excecional_consistent_with_28 (g : ExceptionalGround) (a b c p : Bool) (n : Nat)
    (h : exceptionalPlacementOk g a b c true p n = true) : False := by
  simp [exceptionalPlacementOk] at h

/-! ### Art. 32 — relocation of the centre -/

inductive NewCentre
  | sameLocation           -- a)
  | territorialUnitWithin60 -- b) + n.º 3
  | perLTFP                -- b), general LTFP rules
  deriving DecidableEq, Repr

/-- Source: DL 247/2015 [decreto] art. 32 n.º 2-3 (vigor 1900-01-01). New centre when the seat moves: same location if a unit exists there; otherwise the territorial unit if within 60 km of the origin; otherwise LTFP. -/
def newCentre (unitAtSameLocation : Bool) (nearestUnitKm : Option Nat) : NewCentre :=
  if unitAtSameLocation then .sameLocation
  else match nearestUnitKm with
    | some k => if k ≤ 60 then .territorialUnitWithin60 else .perLTFP
    | none => .perLTFP

/-! ### Art. 35 — installation leave -/

/-- Source: DL 247/2015 [decreto] art. 35 n.º 1 (vigor 2018-12-19). Maximum consecutive days of installation leave. -/
def installationMaxDays : Nat := 5

/-- Source: DL 247/2015 [decreto] art. 35 n.º 1 (vigor 2018-12-19). Entitlement: placed under art. 28, new locality more than 50 km from the habitual residence, and effective change of residence. -/
def installationEntitled (placedUnder28 : Bool) (distKm : Nat) (movedResidence : Bool) : Bool :=
  placedUnder28 && decide (50 < distKm) && movedResidence

/-- Source: DL 247/2015 [decreto] art. 35 n.º 1-2 (vigor 2018-12-19). A leave of `days` consecutive days starting `start` must end on the eve of the presentation date. -/
def installationLeaveOk (placedUnder28 : Bool) (distKm : Nat) (moved : Bool) (start : Date) (days : Nat)
    (presentation : Date) : Bool :=
  installationEntitled placedUnder28 distKm moved && decide (1 ≤ days) && decide (days ≤ installationMaxDays)
    && (start.addDays days == presentation)

theorem fifty_km_not_enough (p m : Bool) : installationEntitled p 50 m = false := by
  simp [installationEntitled]

/-! ### Art. 40 — working time -/

/-- Source: DL 247/2015 [decreto] art. 40 n.º 2 (vigor 1900-01-01). Working days per week. -/
def workDaysPerWeek : Nat := 5

/-- Source: DL 247/2015 [decreto] art. 40 n.º 2-4 (vigor 1900-01-01). Rest days per week (weekly + complementary), each indivisible. -/
def restDaysPerWeek : Nat := 7 - workDaysPerWeek

/-- Source: DL 247/2015 [decreto] art. 40 n.º 3 (vigor 1900-01-01). Every day, including Saturdays, Sundays and holidays, is a normal working day. -/
def isNormalWorkingDay (_d : Date) : Bool := true

/-- Source: DL 247/2015 [decreto] art. 40 n.º 4 (vigor 1900-01-01). At least once in month `m` of `y`, the rest days fall on a Saturday and the following Sunday. -/
def monthlyWeekendOk (rests : List Date) (y m : Nat) : Bool :=
  rests.any fun d => d.y == y && d.m == m && d.weekday == 5 && rests.contains (d.addDays 1)

theorem no_saturday_rest_fails (rests : List Date) (y m : Nat) (h : ∀ d ∈ rests, d.weekday ≠ 5) :
    monthlyWeekendOk rests y m = false := by
  simp only [monthlyWeekendOk, List.any_eq_false]
  intro d hd
  simp [h d hd]

/-- January 2027: resting Saturday 9 and Sunday 10 satisfies the rule. -/
example : monthlyWeekendOk [⟨2027, 1, 9⟩, ⟨2027, 1, 10⟩] 2027 1 = true := by decide

/-! ### Art. 47 — time of service -/

/-- Source: DL 247/2015 [decreto] art. 47 n.º 1-2 (vigor 2018-12-19). Counted service days: days in guard functions, minus unpaid days, minus custodial coercive-measure days discounted from a definitive prison/suspension sentence. -/
def countedServiceDays (serviceDays unpaidDays coercionDaysDiscounted : Nat) (definitivelyConvicted : Bool) : Nat :=
  serviceDays - unpaidDays - (if definitivelyConvicted then coercionDaysDiscounted else 0)

theorem acquittal_keeps_coercion_time (s u c : Nat) :
    countedServiceDays s u c false = s - u := by simp [countedServiceDays]

/-! ### Art. 50 — repositioning -/

/-- Source: DL 247/2015 [decreto] art. 50 n.º 2 (vigor 1900-01-01). Minimum pay increase from repositioning: 28 €. -/
def minIncrease : Cents := 2800

/-- First position strictly above `s`, with the pay of the position after it (if any). -/
def firstAbove : List Cents → Cents → Option (Cents × Option Cents)
  | [], _ => none
  | p :: rest, s => if s < p then some (p, rest.head?) else firstAbove rest s

/-- Source: DL 247/2015 [decreto] art. 50 n.º 1-2 (vigor 1900-01-01). New base pay: next position above the current pay, or the one after it if the increase is under 28 €; `none` where the text is silent (no such position). -/
def reposition (positions : List Cents) (s : Cents) : Option Cents :=
  match firstAbove positions s with
  | none => none
  | some (p, nxt) => if p - s < minIncrease then nxt else some p

def Ascending : List Cents → Prop
  | [] => True
  | [_] => True
  | a :: b :: r => a < b ∧ Ascending (b :: r)

theorem firstAbove_gt : ∀ (ps : List Cents) (s p : Cents) (n : Option Cents),
    firstAbove ps s = some (p, n) → s < p
  | [], _, _, _, h => by simp [firstAbove] at h
  | q :: rest, s, p, n, h => by
    simp only [firstAbove] at h
    split at h
    · simp at h; obtain ⟨rfl, _⟩ := h; assumption
    · exact firstAbove_gt rest s p n h

theorem firstAbove_next : ∀ (ps : List Cents) (s p q : Cents),
    Ascending ps → firstAbove ps s = some (p, some q) → p < q
  | [], _, _, _, _, h => by simp [firstAbove] at h
  | [a], s, p, q, _, h => by
    simp only [firstAbove] at h
    split at h
    · simp at h
    · exact absurd h (by simp)
  | a :: b :: r, s, p, q, hA, h => by
    simp only [firstAbove] at h
    split at h
    · simp at h; obtain ⟨h1, h2⟩ := h; subst h1; subst h2; exact hA.1
    · exact firstAbove_next (b :: r) s p q hA.2 h

/-- Repositioning never lowers pay and always raises it (for an ascending table). -/
theorem reposition_raises (ps : List Cents) (s r : Cents) (hA : Ascending ps) (h : reposition ps s = some r) :
    s < r := by
  unfold reposition at h
  split at h
  · simp at h
  · rename_i p n hf
    have h1 := firstAbove_gt ps s p n hf
    split at h
    · cases n with
      | none => simp at h
      | some q =>
        simp at h; subst h
        have := firstAbove_next ps s p q hA hf
        unfold Cents at *; omega
    · simp at h; subst h; exact h1

/-- The bump of n.º 2 does not guarantee a 28 € increase (positions 10 € apart). -/
theorem bump_does_not_guarantee_28 :
    reposition [100000, 101000, 102000] 100500 = some 102000 ∧ 102000 - 100500 < minIncrease := by decide

end Law.Acts.DL_247_2015.P007
