import Law.Common
import Law.Prazos.Counting

/-!
# Varios batch 1819: DLR 7/2008/A, DL 317/94, DL 183/2006, DL 55/2009, DL 248/2009

## Articles formalized
* DLR 7/2008/A art. 39 (special management regime: exceptional and justified, Council resolution, fixed term of at
  most two years; automatic end of the sitting boards), art. 40 (budget proposal due 31 October of the previous
  year; express joint approval), art. 45 (significant influence: > 10 % of capital or special rights; extension of
  the regime by the statutes, except chapter III; private SIEG concessionaires).
* DL 317/94 art. 10 (RIC data kept five years after the decision becomes final), art. 12 (certificates: valid
  three months, void with alterations; register of certificates of the last three months), art. 13 n.º 1 g)
  (operation log kept four years).
* DL 183/2006 art. 9 (conselho de patronos: two ordinary meetings, extraordinary by the president or a majority,
  majority of votes cast, homologation suspends execution, three-year mandates except the president), art. 10
  (direction: director, subdirector, one subdirector per pole; four-year commission; pole management; pay
  equivalences), art. 12 (pedagogical council at most 17 members; pole councils from the 2nd cycle; the
  subdirector of a pre-school/1st-cycle pole attends at least every two months and is not counted), art. 15
  (minimum two-year stay; repayment of the installation support and loss of return supports unless excused),
  art. 16-A (origin place kept up to four years; yearly trip support, at most three times for teachers; permanence
  bonus after four continuous years), art. 16-B (insurance premium 35 % / 65 %, worker share capped).
* DL 55/2009 art. 5 (nine compulsory years; no exemption for SEN pupils; what may and may not be charged),
  art. 16 (free daily milk for pre-school and 1st cycle; 5 % vegetable-drink quota; non-profit sale otherwise),
  art. 27 (school residences: displaced pupils without adequate transport; fee fixed yearly by despacho),
  art. 36 (merit scholarships: 9th year ≥ 4, 10th/11th year ≥ 14, all subjects passed).
* DL 248/2009 art. 7 (nursing categories; specialists ≤ 25 % save exceptional safety needs; manager posts need a
  unit of at least 10 nurses; accumulation of small units), art. 12 (admission: definitive cédula; specialist after
  four years; manager after three years in the specialty), art. 17 (35-hour week), art. 18 (direction: managers
  with three years in the category; three-year renewable commission; renewal documents 60 days before the term,
  appraisal within 30 days; grounds for cessation), art. 18-A (10 working-day publicity; three-year programme;
  jury of three).

## Modelling choices and readings
* Year periods keep day and month (`addYears`); month periods clamp the day to the end of the target month
  (`addMonths`); the statutes do not say how month ends roll. Day periods use `Date.addDays` / `subDays`.
* Working days (DL 248/2009 art. 18-A n.º 1) skip Saturdays, Sundays and a `holiday` predicate given as input;
  the 10 days are counted from the day after publication.
* Judgment facts («circunstâncias excepcionais devidamente justificadas», «motivo de força maior», «situações
  excecionais» of care safety, «possa pôr em causa o interesse público») are `Bool` inputs.
* DLR 7/2008/A art. 45 n.º 2 «mais de 10 % do capital social» is checked exactly as `10 * held > total`.
* DL 183/2006 art. 9 n.º 5 «maioria dos votos expressos»: votes in favour more than half of the votes cast.
* DL 183/2006 art. 16-B n.º 2: the worker pays 35 % (rounded down to the cent) but never more than the RGSS
  equivalent; the school is read as bearing the rest (the text does not say who pays the excess over the cap).
* DL 183/2006 art. 16-A n.º 4 d): one trip per civil year strictly between the start and the end year.
* DL 55/2009 art. 36: averages in tenths of a point (9th year on the 1-5 scale, 10th/11th on 0-20).
* A window of some months before a date is counted back from that date (`Law.Prazos.mesesAntes`): it
  starts on the corresponding day, or at the end of a shorter month.

## Notes (not findings)
* DL 183/2006 art. 10 n.º 5: a) covers poles with «apenas» pre-school and 1st cycle, b) poles that also teach «os
  2.º e 3.º ciclos do ensino básico e o ensino secundário». A pole with, e.g., pre-school to 2nd cycle only falls
  in neither (`pole_management_gap`), yet art. 12 n.º 5 gives it its own pedagogical council. Every pole still has
  a subdirector under art. 10 n.º 1; only whether an adjunct is appointed is unanswered, so this is a note.
* DL 183/2006 art. 16-A: the origin place is kept «até quatro anos» (n.º 3) and the permanence bonus is earned
  exactly on completing four continuous years (n.º 6): on the day the bonus is earned the guarantee has run out
  (`bonus_day_ends_origin_place`).
* DL 183/2006 art. 16-A n.º 5 caps the yearly trip support (d)) at three for teachers only; direction members and
  adjuncts have no cap (`trip_cap_teachers_only`).
* DL 317/94 art. 12: the register of certificates (last three months, n.º 3) covers the whole validity period of
  a certificate (n.º 6) (`valid_certificate_is_registered`). The DB shows n.º 4 as a second «2 - (Revogado)», and
  art. 13 repeats its chapeau (old and new wording); art. 10 ends with a stray «»»: DB artefacts.
* DL 248/2009 art. 7 n.º 6: accumulation is allowed only when every accumulated unit has fewer than 10 nurses, so a
  manager of a unit with 10 or more cannot, read literally, add a small unit (`no_accumulation_with_large_unit`).
  The text sets no combined minimum for the accumulated units.

## Findings
None.

## Left out / triaged
DLR 7/2008/A art. 44 (adaptation of statutes by the end of 2008: spent) and DL 183/2006 art. 43 (transitional
hiring until the end of 2009-2010: spent) are triaged `superseded`; DL 55/2009 art. 11 (IAS as reference) is
`reference-only`. Left out within formalized articles: DLR 7/2008/A art. 40 n.º 1 (content), art. 45 n.º 3;
DL 317/94 art. 13 n.º 1 a)-f), h), n.º 2; DL 183/2006 art. 12 n.º 1-2 principles, art. 15 n.º 1-2, art. 16-A n.º 1, 2,
4 a)-c), e), f) amounts and n.º 7, art. 16-B n.º 1; DL 248/2009 art. 7 n.º 2, 4, art. 18-A n.º 3, 5, 6.
-/

namespace Law.Acts.Varios.P1819

open Law
open Law.Prazos (mesesAntes)

/-- Same day and month `k` years later (no normalisation of 29 February). -/
def addYears (t : Date) (k : Nat) : Date := ⟨t.y + k, t.m, t.d⟩

/-- Same day `k` months later, clamped to the last day of the target month. -/
def addMonths (t : Date) (k : Nat) : Date :=
  let n := (t.m - 1) + k
  let y := t.y + n / 12
  let m := n % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-- `k` days before `t`. -/
def subDays (t : Date) (k : Nat) : Date := Date.ofDays (t.toDays - k)

/-- Walk forward day by day with `fuel` steps, counting `k` working days. -/
def workingDaysAux (holiday : Date → Bool) : Nat → Date → Nat → Date
  | 0, t, _ => t
  | _ + 1, t, 0 => t
  | fuel + 1, t, k + 1 =>
    let next := t.addDays 1
    if decide (next.weekday ≥ 5) || holiday next then workingDaysAux holiday fuel next (k + 1)
    else workingDaysAux holiday fuel next k

/-- `k` working days after `t`, skipping Saturdays, Sundays and `holiday` days. -/
def addWorkingDays (holiday : Date → Bool) (t : Date) (k : Nat) : Date :=
  workingDaysAux holiday (2 * k + 366) t k

/-! ## DLR 7/2008/A -/

/-- Source: DLR 7/2008/A [corpo] art. 39 n.º 1 (vigor 1900-01-01). Maximum term (months) of the special
management regime of a regional public business entity. -/
def specialRegimeMaxMonths : Nat := 24

/-- Source: DLR 7/2008/A [corpo] art. 39 n.º 1 (vigor 1900-01-01). The special regime needs duly justified
exceptional circumstances, a Council of the Regional Government resolution and a fixed term (`none` = no fixed
term) not exceeding two years. -/
def specialRegimeLawful (exceptionalJustified councilResolution : Bool) (termMonths : Option Nat) : Bool :=
  exceptionalJustified && councilResolution &&
    match termMonths with
    | some n => decide (n ≤ specialRegimeMaxMonths)
    | none => false

/-- Source: DLR 7/2008/A [corpo] art. 39 n.º 2 (vigor 1900-01-01). The resolution automatically ends the functions
of the sitting members of the management bodies. -/
def boardStaysInOffice (specialRegimeResolution : Bool) : Bool := !specialRegimeResolution

/-- Source: DLR 7/2008/A [corpo] art. 40 n.º 2 (vigor 1900-01-01). The budget proposal for `budgetYear` is sent
for approval by 31 October of the previous year. -/
def budgetProposalDeadline (budgetYear : Nat) : Date := ⟨budgetYear - 1, 10, 31⟩

/-- Source: DLR 7/2008/A [corpo] art. 40 n.º 2 (vigor 1900-01-01). Proposal sent in time to both the finance and
the sector member of the Government. -/
def budgetProposalInTime (budgetYear : Nat) (sentOn : Date) (toFinance toSector : Bool) : Bool :=
  toFinance && toSector && decide (sentOn ≤ budgetProposalDeadline budgetYear)

/-- Source: DLR 7/2008/A [corpo] art. 40 n.º 3 (vigor 1900-01-01). Activities and costs are authorised only by
express approval in a joint despacho of the finance and the sector members (no tacit approval). -/
def budgetAuthorised (expressApproval financeSigns sectorSigns : Bool) : Bool :=
  expressApproval && financeSigns && sectorSigns

/-- Source: DLR 7/2008/A [corpo] art. 45 n.º 2 (vigor 1900-01-01). Significant influence: shares above 10 % of the
share capital, or special shareholder rights. Such companies report to the DROT. -/
def significantInfluence (heldCapital totalCapital : Nat) (specialRights : Bool) : Bool :=
  decide (10 * heldCapital > totalCapital) || specialRights

/-- Source: DLR 7/2008/A [corpo] art. 45 n.º 1 (vigor 1900-01-01). Who exercises the shareholder rights in
companies without dominant influence: the DROT for the Region, otherwise the holder's management bodies. -/
inductive RightsHolder | drot | holderManagement
  deriving DecidableEq, Repr

/-- Source: DLR 7/2008/A [corpo] art. 45 n.º 1 (vigor 1900-01-01). Rights holder by owner. -/
def rightsExercisedBy (ownerIsRegion : Bool) : RightsHolder :=
  if ownerIsRegion then .drot else .holderManagement

/-- Source: DLR 7/2008/A [corpo] art. 45 n.º 4, 5 (vigor 1900-01-01). Whether chapter `ch` (or article `art` of
the diploma, `ch = 0`) applies: private SIEG concessionaires get arts. 11, 14, 15 and chapter II; companies with
public special rights get the regime if their statutes so provide, never chapter III. -/
def extendedRegimeApplies (siegConcessionaire publicSpecialRights statutesProvide : Bool) (ch art : Nat) : Bool :=
  (siegConcessionaire && (ch == 2 || (ch == 0 && (art == 11 || art == 14 || art == 15)))) ||
  (publicSpecialRights && statutesProvide && ch != 3)

theorem ten_percent_is_not_significant (total : Nat) :
    significantInfluence total (10 * total) false = false := by
  simp [significantInfluence]

theorem chapter_iii_never_extended_by_statutes (p : Bool) :
    extendedRegimeApplies false p true 3 0 = false := by
  cases p <;> rfl

/-! ## DL 317/94 -/

/-- Source: DL 317/1994 [corpo] art. 10 (vigor 2006-06-12). RIC data are kept for five years after the decision
becomes final (or the judgment res judicata) and deleted at once afterwards. -/
def ricDeletionDate (finalOn : Date) : Date := addYears finalOn 5

/-- Source: DL 317/1994 [corpo] art. 10 (vigor 2006-06-12). Data may still be held on `today`. -/
def ricDataHeld (finalOn today : Date) : Bool := decide (today < ricDeletionDate finalOn)

/-- Source: DL 317/1994 [corpo] art. 12 n.º 5, 6 (vigor 2016-12-28). A certificate is valid if authenticated,
without emendas, rasuras or entrelinhas, and within three months of its issue. -/
def certificateValid (issued today : Date) (authenticated hasAlterations : Bool) : Bool :=
  authenticated && !hasAlterations && decide (issued ≤ today) && decide (today ≤ addMonths issued 3)

/-- Source: DL 317/1994 [corpo] art. 12 n.º 3 (vigor 2016-12-28); DL 47344/1966 [anexo] art. 279
c) (vigor 1900-01-01), counted back. The issuing service keeps the register of every certificate
issued in the three months immediately before `today`. -/
def certificateMustBeRegistered (issued today : Date) : Bool :=
  decide (mesesAntes today 3 ≤ issued) && decide (issued ≤ today)

/-- On 31 May, a certificate of 28 February is still in the register, and one of the 27th is not. -/
example :
    certificateMustBeRegistered ⟨2026, 2, 28⟩ ⟨2026, 5, 31⟩ = true ∧
    certificateMustBeRegistered ⟨2026, 2, 27⟩ ⟨2026, 5, 31⟩ = false := by decide

/-- Source: DL 317/1994 [corpo] art. 13 n.º 1 g) (vigor 2009-06-06). The record of each introduction,
consultation, change or deletion of personal data is kept for four years. -/
def operationLogKept (operation today : Date) : Bool := decide (today < addYears operation 4)

theorem daysInMonth_le (y m : Nat) : Date.daysInMonth y m ≤ 31 := by
  unfold Date.daysInMonth
  split <;> (try split) <;> omega

/-- A day within `k` months after `i`, counted forward, is one whose `k` months back reach `i`.
The bound on `k` keeps the count from going before year 0. -/
theorem mesesAntes_le_of_le_addMonths (i t : Date) (k : Nat) (hi : i.valid = true)
    (ht : t.valid = true) (hk : k ≤ t.y * 12) (h : t ≤ addMonths i k) : mesesAntes t k ≤ i := by
  have fimPrazo := daysInMonth_le (i.y + (i.m - 1 + k) / 12) ((i.m - 1 + k) % 12 + 1)
  have fimJanela := daysInMonth_le ((t.y * 12 + (t.m - 1) - k) / 12)
    ((t.y * 12 + (t.m - 1) - k) % 12 + 1)
  simp only [Date.valid, Bool.and_eq_true, decide_eq_true_eq] at hi ht
  change t.key ≤ (addMonths i k).key at h
  change (mesesAntes t k).key ≤ i.key
  simp only [addMonths, mesesAntes, Date.key] at h ⊢
  omega

theorem valid_certificate_is_registered (i t : Date) (a h : Bool) (hi : i.valid = true)
    (ht : t.valid = true) (hy : 1 ≤ t.y) :
    certificateValid i t a h = true → certificateMustBeRegistered i t = true := by
  simp only [certificateValid, certificateMustBeRegistered, Bool.and_eq_true, decide_eq_true_eq]
  intro valida
  exact ⟨mesesAntes_le_of_le_addMonths i t 3 hi ht (by omega) valida.2, valida.1.2⟩

/-! ## DL 183/2006 -/

/-- Source: DL 183/2006 [corpo] art. 9 n.º 2 a) (vigor 2023-10-24). Ordinary meetings of the conselho de patronos
per year. -/
def patronsOrdinaryMeetings : Nat := 2

/-- Source: DL 183/2006 [corpo] art. 9 n.º 2 b) (vigor 2023-10-24). Extraordinary meeting: president's initiative
or a majority of the members. -/
def patronsExtraordinaryMeeting (presidentInitiative : Bool) (requesters members : Nat) : Bool :=
  presidentInitiative || decide (2 * requesters > members)

/-- Source: DL 183/2006 [corpo] art. 9 n.º 5 (vigor 2023-10-24). Majority of the votes cast by members present. -/
def patronsResolutionPasses (votesFor votesCast : Nat) : Bool := decide (2 * votesFor > votesCast)

/-- Source: DL 183/2006 [corpo] art. 9 n.º 3 (vigor 2023-10-24). A resolution the president deems a risk to the
public interest is suspended until homologated by the responsible member of the Government. -/
def patronsResolutionExecutable (passes presidentDeemsRisk homologated : Bool) : Bool :=
  passes && (!presidentDeemsRisk || homologated)

/-- Source: DL 183/2006 [corpo] art. 9 n.º 1, 6 (vigor 2023-10-24). Three-year renewable mandate for every member
except the president (no term); the vice-president is elected every three years. -/
def patronMandateEnd (start : Date) (isPresident : Bool) : Option Date :=
  if isPresident then none else some (addYears start 3)

/-- Levels a pole may offer beyond pre-school and the 1st cycle. -/
structure PoleOffer where
  cycle2 : Bool
  cycle3 : Bool
  secondary : Bool
  deriving DecidableEq, Repr

/-- Source: DL 183/2006 [corpo] art. 10 n.º 1 (vigor 2023-10-24). Members of the direction: director, subdirector
and one subdirector per pole. -/
def directionSize (poles : Nat) : Nat := 2 + poles

/-- Source: DL 183/2006 [corpo] art. 10 n.º 3 (vigor 2023-10-24). Four-year commission of service. -/
def directionCommissionEnd (start : Date) : Date := addYears start 4

/-- Source: DL 183/2006 [corpo] art. 10 n.º 5 (vigor 2023-10-24). Pole management team size: a) one subdirector
if only pre-school and 1st cycle; b) subdirector plus adjunct if it also teaches 2nd and 3rd cycles and secondary;
`none` when neither alínea fits. -/
def poleManagementSize (o : PoleOffer) : Option Nat :=
  if !o.cycle2 && !o.cycle3 && !o.secondary then some 1
  else if o.cycle2 && o.cycle3 && o.secondary then some 2
  else none

/-- Pay equivalences. -/
inductive PayGrade | superior1 | superior2 | intermediate2
  deriving DecidableEq, Repr

inductive DirectionRole | director | subdirector | adjunct
  deriving DecidableEq, Repr

/-- Source: DL 183/2006 [corpo] art. 10 n.º 4, 6 (vigor 2023-10-24). Director ~ senior management 1st grade,
subdirectors ~ 2nd grade, adjunct ~ intermediate management 2nd grade. -/
def payEquivalent : DirectionRole → PayGrade
  | .director => .superior1
  | .subdirector => .superior2
  | .adjunct => .intermediate2

/-- Source: DL 183/2006 [corpo] art. 12 n.º 2, 6 (vigor 2023-10-24). The pedagogical council has at most 17
members; the subdirector of a pre-school/1st-cycle pole who attends is not counted. -/
def pedagogicalCouncilSizeOk (members : Nat) (includesPrimaryPoleSubdirector : Bool) : Bool :=
  decide (members - (if includesPrimaryPoleSubdirector then 1 else 0) ≤ 17)

/-- Source: DL 183/2006 [corpo] art. 12 n.º 5 (vigor 2023-10-24). A pole has its own pedagogical council when it
offers levels from the 2nd cycle on. -/
def poleHasOwnCouncil (o : PoleOffer) : Bool := o.cycle2 || o.cycle3 || o.secondary

/-- Source: DL 183/2006 [corpo] art. 12 n.º 6 (vigor 2023-10-24). The subdirector of a pre-school/1st-cycle pole
attends at least once in every two-month period (`attended` lists each period). -/
def primaryPoleAttendanceOk (attended : List Bool) : Bool := attended.all id

theorem pole_management_gap :
    poleManagementSize ⟨true, false, false⟩ = none ∧ poleHasOwnCouncil ⟨true, false, false⟩ = true := by
  decide

/-- Source: DL 183/2006 [corpo] art. 15 n.º 7 (vigor 2025-05-13). Minimum stay (years) after accepting a
placement, from the start of functions. -/
def minimumStayYears : Nat := 2

/-- Reasons for leaving early. -/
inductive ExitReason
  | workAccident | occupationalDisease | hospitalisation | incapacitatingIllness | politicalInstability
  | otherForceMajeure | notImputable | imputable
  deriving DecidableEq, Repr

/-- Source: DL 183/2006 [corpo] art. 15 n.º 8, 9 (vigor 2025-05-13). Force majeure or facts not imputable to the
teacher (n.º 9 lists examples, «designadamente»; `politicalInstability` must be recognised by the State). -/
def exitExcused : ExitReason → Bool
  | .imputable => false
  | _ => true

/-- Source: DL 183/2006 [corpo] art. 15 n.º 7, 8 (vigor 2025-05-13). Leaving before two years without excuse. -/
def earlyExitPenalised (start left : Date) (reason : ExitReason) : Bool :=
  decide (left < addYears start minimumStayYears) && !exitExcused reason

/-- Source: DL 183/2006 [corpo] art. 15 n.º 8 (vigor 2025-05-13). Indemnity owed to the School: the installation
support paid. -/
def earlyExitIndemnity (start left : Date) (reason : ExitReason) (installationPaid : Cents) : Cents :=
  if earlyExitPenalised start left reason then installationPaid else 0

/-- Source: DL 183/2006 [corpo] art. 15 n.º 8 (vigor 2025-05-13). Return supports (art. 16-A n.º 4 a) and c))
are kept unless the early exit is penalised. -/
def keepsReturnSupports (start left : Date) (reason : ExitReason) : Bool :=
  !earlyExitPenalised start left reason

/-- Source: DL 183/2006 [corpo] art. 16-A n.º 3 (vigor 2025-05-13). A career teacher keeps the origin place for up
to four years of functions in the School. -/
def keepsOriginPlace (careerTeacher : Bool) (start today : Date) : Bool :=
  careerTeacher && decide (today < addYears start 4)

/-- Source: DL 183/2006 [corpo] art. 16-A n.º 4 d), 5 (vigor 2025-05-13). Yearly trip supports: one per civil year
other than the start and end years; teachers at most three times. -/
def yearlyTripSupports (isTeacher : Bool) (startYear endYear : Nat) : Nat :=
  let n := endYear - startYear - 1
  if isTeacher then min 3 n else n

/-- Source: DL 183/2006 [corpo] art. 16-A n.º 6 (vigor 2025-05-13). Permanence bonus: one monthly base pay, once,
for a teacher completing four continuous years. -/
def permanenceBonus (start continuousUntil : Date) (baseMonthly : Cents) : Cents :=
  if addYears start 4 ≤ continuousUntil then baseMonthly else 0

/-- Source: DL 183/2006 [corpo] art. 16-A n.º 6 (vigor 2025-05-13). The bonus is paid in the month after the four
years are completed: (year, month). -/
def permanenceBonusMonth (start : Date) : Nat × Nat :=
  let c := addYears start 4
  if c.m = 12 then (c.y + 1, 1) else (c.y, c.m + 1)

theorem trip_cap_teachers_only (s e : Nat) :
    yearlyTripSupports true s e ≤ 3 ∧ yearlyTripSupports false s e = e - s - 1 :=
  ⟨by simp only [yearlyTripSupports, if_true]; exact Nat.min_le_left _ _, rfl⟩

theorem bonus_day_ends_origin_place (start : Date) (pay : Cents) :
    permanenceBonus start (addYears start 4) pay = pay ∧
      keepsOriginPlace true start (addYears start 4) = false := by
  refine ⟨?_, ?_⟩
  · unfold permanenceBonus
    exact if_pos (Nat.le_refl (addYears start 4).key)
  · unfold keepsOriginPlace
    simp only [Bool.true_and, decide_eq_false_iff_not]
    exact Nat.lt_irrefl (addYears start 4).key

/-- Source: DL 183/2006 [corpo] art. 16-B n.º 2 (vigor 1900-01-01). Worker share of the complementary insurance
premium: 35 %, capped at what the worker would pay in the Portuguese general social security scheme. -/
def insuranceWorkerShare (premium rgssEquivalent : Cents) : Cents :=
  min (premium * 35 / 100) rgssEquivalent

/-- Source: DL 183/2006 [corpo] art. 16-B n.º 2 (vigor 1900-01-01). School share: the rest (65 % or more). -/
def insuranceSchoolShare (premium rgssEquivalent : Cents) : Cents :=
  premium - insuranceWorkerShare premium rgssEquivalent

theorem school_pays_at_least_65 (p r : Cents) :
    p * 65 / 100 ≤ insuranceSchoolShare p r := by
  unfold insuranceSchoolShare insuranceWorkerShare Cents at *
  omega

/-! ## DL 55/2009 -/

/-- Source: DL 55/2009 [corpo] art. 5 n.º 2 (vigor 1900-01-01). Duration (years) of compulsory basic education. -/
def basicEducationYears : Nat := 9

/-- Source: DL 55/2009 [corpo] art. 5 n.º 3 (vigor 1900-01-01). Pupils with permanent special educational needs
may not be exempted from compulsory schooling. -/
def mayBeExemptedForSEN (_permanentSEN : Bool) : Bool := false

/-- Kinds of charge. -/
inductive Charge
  | enrolment | attendance | certification | schoolInsurance | extracurricular | extraordinaryActivity
  deriving DecidableEq, Repr

/-- Source: DL 55/2009 [corpo] art. 5 n.º 4, 5 (vigor 1900-01-01). In compulsory schooling no fees for enrolment,
attendance, certification or school insurance; extracurricular or extraordinary activities may be charged. -/
def mayCharge (compulsory : Bool) : Charge → Bool
  | .extracurricular | .extraordinaryActivity => true
  | _ => !compulsory

/-- School levels. -/
inductive Level | preschool | cycle1 | cycle2 | cycle3 | secondary
  deriving DecidableEq, Repr

/-- Source: DL 55/2009 [corpo] art. 16 n.º 1 (vigor 2018-01-01). Free daily school milk all school year. -/
def freeDailyMilk : Level → Bool
  | .preschool | .cycle1 => true
  | _ => false

/-- Source: DL 55/2009 [corpo] art. 16 n.º 3 (vigor 2018-01-01). Milk and dairy sold without profit. -/
def milkSoldNonProfit : Level → Bool
  | .cycle2 | .cycle3 | .secondary => true
  | _ => false

/-- Source: DL 55/2009 [corpo] art. 16 n.º 2 (vigor 2018-01-01). Vegetable-drink quota in the public network: 5 % of
the milk units (rounded down); lactose-free milk is also offered. -/
def vegetableDrinkQuota (milkUnits : Nat) : Nat := milkUnits * 5 / 100

/-- Source: DL 55/2009 [corpo] art. 27 n.º 1 (vigor 1900-01-01). Residence places go to pupils displaced from their
household when school transport cannot be adequately ensured. -/
def residenceEligible (displaced adequateTransport : Bool) : Bool := displaced && !adequateTransport

/-- Source: DL 55/2009 [corpo] art. 27 n.º 2, 3 (vigor 1900-01-01). The monthly fee is the value fixed for the year
by despacho (by reference to the IAS); a parameter here. -/
def residenceMonthlyFee (despachoValue : Cents) : Cents := despachoValue

/-- Previous school year of a merit candidate. -/
inductive PrevYear | ninth | tenth | eleventh
  deriving DecidableEq, Repr

/-- Source: DL 55/2009 [corpo] art. 36 n.º 2 (vigor 1900-01-01). Minimum yearly average (tenths): 9th year 4
(scale 1-5), 10th/11th year 14 (scale 0-20). -/
def meritThresholdTenths : PrevYear → Nat
  | .ninth => 40
  | _ => 140

/-- Source: DL 55/2009 [corpo] art. 36 n.º 1, 2 (vigor 1900-01-01). Eligible: enrolled in secondary at a public or
association-contract school, passed all subjects of the previous year with the minimum average. -/
def meritEligible (eligibleSchool passedAll : Bool) (prev : PrevYear) (avgTenths : Nat) : Bool :=
  eligibleSchool && passedAll && decide (meritThresholdTenths prev ≤ avgTenths)

/-- Source: DL 55/2009 [corpo] art. 36 n.º 4, 6 (vigor 1900-01-01). The scholarship exempts that year's fees for
diplomas and certificates, and is cumulable with economic aid for needy pupils. -/
def meritFeeExemption (awarded : Bool) : Bool := awarded

/-! ## DL 248/2009 -/

inductive NurseCategory | nurse | specialist | manager
  deriving DecidableEq, Repr

/-- Source: DL 248/2009 [corpo] art. 7 n.º 3 (vigor 2019-06-01). Specialist posts at most 25 % of the nurses the
service needs, save exceptional care-safety situations. -/
def specialistPostsOk (specialistPosts nursesNeeded : Nat) (exceptionalSafety : Bool) : Bool :=
  exceptionalSafety || decide (4 * specialistPosts ≤ nursesNeeded)

/-- Source: DL 248/2009 [corpo] art. 7 n.º 5 (vigor 2019-06-01). A manager post needs a unit or service of at
least 10 nurses to manage. -/
def managerPostAllowed (unitNurses : Nat) : Bool := decide (10 ≤ unitNurses)

/-- Source: DL 248/2009 [corpo] art. 7 n.º 6 (vigor 2019-06-01). A manager may accumulate two or more units when
each of them has fewer than 10 nurses. -/
def mayAccumulateUnits (units : List Nat) : Bool :=
  decide (2 ≤ units.length) && units.all (fun n => decide (n < 10))

theorem no_accumulation_with_large_unit (units : List Nat) (n : Nat) (h : n ∈ units) (hn : 10 ≤ n) :
    mayAccumulateUnits units = false := by
  simp only [mayAccumulateUnits, Bool.and_eq_false_iff]
  right
  rw [List.all_eq_false]
  exact ⟨n, h, by simp; omega⟩

/-- Source: DL 248/2009 [corpo] art. 12 n.º 1, 2 (vigor 2019-06-01). Admission as nurse: definitive cédula
profissional from the Ordem dos Enfermeiros. -/
def admissibleNurse (definitiveCedula : Bool) : Bool := definitiveCedula

/-- Source: DL 248/2009 [corpo] art. 12 n.º 3 (vigor 2019-06-01). Specialist: a nurse with at least four years of
professional practice holding the required specialist title. -/
def admissibleSpecialist (isNurse specialistTitle : Bool) (yearsPractice : Nat) : Bool :=
  isNurse && specialistTitle && decide (4 ≤ yearsPractice)

/-- Source: DL 248/2009 [corpo] art. 12 n.º 4 (vigor 2019-06-01). Manager: a specialist with three years in the
specialty of the unit (management training only a preference). -/
def admissibleManager (isSpecialist : Bool) (yearsInSpecialty : Nat) : Bool :=
  isSpecialist && decide (3 ≤ yearsInSpecialty)

/-- Source: DL 248/2009 [corpo] art. 17 (vigor 1900-01-01). Normal weekly working hours of the nursing career. -/
def nursingWeeklyHours : Nat := 35

/-- Source: DL 248/2009 [corpo] art. 18 n.º 1 (vigor 2019-06-01). Direction functions: managers with at least three
years in that category, after a competition. -/
def eligibleForDirection (category : NurseCategory) (yearsAsManager : Nat) : Bool :=
  category == .manager && decide (3 ≤ yearsAsManager)

/-- Source: DL 248/2009 [corpo] art. 18 n.º 2 (vigor 2019-06-01). Three-year commission, renewable for equal
periods. -/
def directionCommissionTermEnd (start : Date) (renewals : Nat) : Date := addYears start (3 * (renewals + 1))

/-- Source: DL 248/2009 [corpo] art. 18 n.º 3 (vigor 2019-06-01). Renewal needs an action programme and performance
report delivered at least 60 days before the term. -/
def renewalDocsDeadline (termEnd : Date) : Date := subDays termEnd 60

/-- Source: DL 248/2009 [corpo] art. 18 n.º 3 (vigor 2019-06-01). Renewal is possible only with documents in time;
their compulsory appraisal is due within 30 days of delivery. -/
def renewalPossible (termEnd delivered : Date) (docsComplete : Bool) : Bool :=
  docsComplete && decide (delivered ≤ renewalDocsDeadline termEnd)

/-- Source: DL 248/2009 [corpo] art. 18 n.º 3 (vigor 2019-06-01). Appraisal deadline. -/
def renewalAppraisalDue (delivered : Date) : Date := delivered.addDays 30

inductive CessationGround | capacityNotShown | newOrientation
  deriving DecidableEq, Repr

/-- Source: DL 248/2009 [corpo] art. 18 n.º 4 (vigor 2019-06-01). Cessation on the management body's initiative
must be reasoned and rest on one of the two grounds. -/
def cessationValid (reasoned : Bool) (ground : Option CessationGround) : Bool :=
  reasoned && ground.isSome

/-- Source: DL 248/2009 [corpo] art. 18-A n.º 1 (vigor 2019-06-01). End of the publicity period: 10 working days
from the day after publication. -/
def competitionPublicityEnd (holiday : Date → Bool) (published : Date) : Date :=
  addWorkingDays holiday published 10

/-- Source: DL 248/2009 [corpo] art. 18-A n.º 1, 2 (vigor 2019-06-01). The competition must include a final phase of
public interviews and each application a three-year action programme. -/
def competitionValid (publicInterviews : Bool) (programmeYears : Nat) : Bool :=
  publicInterviews && programmeYears == 3

/-- A jury member: in direction functions, from the same service. -/
structure JuryMember where
  inDirection : Bool
  sameService : Bool

/-- Source: DL 248/2009 [corpo] art. 18-A n.º 4 (vigor 2019-06-01). A qualified president (nurse director, nurse
member of the clinical council, or their designee) and two nurses in direction functions, one from the service of
the post and one from another. -/
def juryValid (presidentQualified : Bool) (a b : JuryMember) : Bool :=
  presidentQualified && a.inDirection && b.inDirection && (a.sameService != b.sameService)

example : competitionPublicityEnd (fun _ => false) ⟨2026, 12, 14⟩ = ⟨2026, 12, 28⟩ := by decide +kernel

end Law.Acts.Varios.P1819
