import Law.Common

/-!
# Varios batch 2019: a Madeira board (DLR 5/2013/M), Madeira fisheries/agriculture inspectors (DLR 17/2017/M),
# complementary groupings of companies (DL 430/1973), military night-service supplements (DL 329-G/1975),
# deficient servicemen qualification (DL 319/1984), drivers' meal allowance (DL 473/1985), economic offences
# (DL 357/1989, DL 214/1995), tobacco revenue earmark (DL 231/1991), PDM opinion procedure (DL 281/1993),
# pension floor (DL 170/1994), agricultural credit moratorium (DL 238/1995)

## Articles formalized
* DLR 5/2013/M anexo art. 8 (weekly meetings, extraordinary on the president's initiative or a majority request;
  majority deliberation with casting vote; minutes signed by those present).
* DLR 17/2017/M art. 5 (one-year probation; "período experimental de função" for holders of an indefinite public
  employment relationship), art. 7 (≥ 70 h yearly training; duty to attend nominated actions), art. 12-A
  (hours exemption; 11-hour daily rest may be prejudiced only in the art. 118 n.º 5 LTFP situations; no
  supplement), art. 16 (compensatory rest = 20 % of days embarked).
* DL 430/1973 art. 2 (3/4 majority of members for contract changes), art. 8 (annual accounts; supervisors
  designated by the general meeting only absent a legal/contractual rule, for ≤ 3 years, renewable), art. 12
  (exoneration grounds; effect 20 days after notice), art. 13 (exclusion grounds; mora after a notice with a
  deadline of at least 30 days).
* DL 329-G/1975 art. 2 (food supplement for ≥ 4 h of service between 20h and 8h; 0,03 l brandy ration for night
  services of ≥ 4 h in the cold season, November–March).
* DL 319/1984 art. 2 (3-month request deadlines; revision within 10 years, once per semester in the first two
  years and once per year afterwards).
* DL 473/1985 art. 1 (meal allowance = 25 % of the daily ajuda de custo, under two alternative conditions).
* DL 357/1989 art. 4 (light economic offence; attempt and negligence punishable), art. 6 (entry into force 90 days
  after publication). DL 214/1995 art. 7 (serious economic offence; seizure of a dangerous machine), art. 8
  (entry into force 30 days after publication).
* DL 231/1991 art. 3 (1 % of tobacco tax revenue to the Ministry of Health).
* DL 281/1993 art. 3 (meeting within 15 business days; 5 business days' notice; silence = favourable opinion),
  art. 4 (representation; 10 business days for the final opinion), art. 7 (sunset 1993-12-31 and suspension).
* DL 170/1994 art. 1 n.º 3 (pension floor until age 70).
* DL 238/1995 art. 1 (one-year extension of the repayment plan for the listed measures), art. 3 (start of the
  moratorium: first interest maturity on or after 30 days before publication).

## Modelling choices and readings
* Months are added on the calendar with the day clamped (`addMonths`); "um ano" = 12 months, "10 anos" = 120.
  Day periods use `Date.addDays` (start day not counted). Business-day periods (DL 281/1993) are given as counts
  of business days, an input: the calendar of holidays is outside the text.
* DLR 5/2013/M art. 8 n.º 2 «maioria dos votos dos seus membros»: two readings are encoded, absolute majority of
  the members (`passesAbsolute`) and majority of votes cast (`passesCast`); the casting vote decides a tie in both.
  They differ when members abstain or are absent (`board_readings_differ`). Not a finding: a drafting ambiguity.
* DLR 17/2017/M art. 16: no rounding is stated, the extra rest is kept exact in hundredths of a day.
* DL 430/1973 art. 2 «maioria não inferior a três quartos do número de agrupados» is `4·favour ≥ 3·members`
  (members, not votes cast). Art. 12 «decorrido pelo menos dez anos» is inclusive (`admission + 120 months ≤ t`).
* DL 329-G/1975 art. 2: the hours of service inside the 20h–8h window and the night-service nature are inputs; the
  capitations of table IX are not in the article and are not modelled. N.º 2 «para além do suplemento» is read as
  cumulative, not as a further condition.
* DL 319/1984 art. 2 n.º 5: the revision windows are indexed by full months elapsed since the pension was fixed;
  windows 0–3 are semesters (first 24 months), windows 4–11 are years (months 24–119): at most 12 revisions
  (`revision_windows_lt_12`). The entry-into-force date is a parameter (the DB vigor of the fragment is not
  necessarily it).
* DL 357/1989 art. 4 / DL 214/1995 art. 7: the coima amounts of the RJCE (DL 9/2021 anexo) are not in the DB text;
  only the classification and the accessory seizure rule are encoded. Bounds would be parameters.
* DL 238/1995 art. 3: maturities are a chronological list; «a partir de 30 dias antes» is inclusive.
* DL 281/1993 arts. 3 and 4 are gated by art. 7 n.º 1 (only until 1993-12-31); they are spent rules but are
  encoded with that gate rather than triaged.

## Findings
None.

## Notes (not findings)
* DLR 17/2017/M art. 16: fewer than 5 days embarked never yields a whole extra day (`rest_whole_iff`).
* DL 170/1994 art. 1 n.º 3: the floor stops at 70, so the pension may drop on the 70th birthday (by design,
  «até perfazer os 70 anos»; `pension_floor_cliff`).
* DL 430/1973 art. 13 c): a payment notice with a deadline under 30 days can never ground exclusion
  (`short_notice_no_exclusion`).

## Left out
DL 430/1973 art. 6 (organisational, triaged; n.º 3 refers to art. 156 of the Código Comercial, not read).
The portarias on training and probation (DLR 17/2017/M art. 5 n.ºs 1, 3), the technical rules of DL 231/1991
art. 3 n.º 2, table IX of DL 329-G/1975 and the RJCE coima frames.
-/

namespace Law.Acts.Varios.P2019

open Law

/-! ## Shared helpers -/

/-- Add `k` calendar months, clamping the day to the target month's length. -/
def addMonths (t : Date) (k : Nat) : Date :=
  let m0 := t.m - 1 + k
  let y := t.y + m0 / 12
  let m := m0 % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-- `k` days before `t`. -/
def subDays (t : Date) (k : Nat) : Date := Date.ofDays (t.toDays - k)

/-! ## DLR 5/2013/M — board of directors -/

/-- A vote of the conselho diretivo. Members present split into `favour`, `against`, and the rest abstain. -/
structure BoardVote where
  members : Nat
  favour : Nat
  against : Nat
  presidentFavour : Bool
  deriving Repr

/-- Source: DLR 5/2013/M [anexo] art. 8 n.º 2 (vigor 1900-01-01). Reading: absolute majority of the members, casting vote on a tie. -/
def passesAbsolute (v : BoardVote) : Bool :=
  decide (2 * v.favour > v.members) || (decide (2 * v.favour = v.members) && decide (v.favour = v.against) && v.presidentFavour)

/-- Source: DLR 5/2013/M [anexo] art. 8 n.º 2 (vigor 1900-01-01). Reading: majority of votes cast, casting vote on a tie. -/
def passesCast (v : BoardVote) : Bool :=
  decide (v.favour > v.against) || (decide (v.favour = v.against) && decide (0 < v.favour) && v.presidentFavour)

/-- Source: DLR 5/2013/M [anexo] art. 8 n.º 1 (vigor 1900-01-01). Weekly ordinary meeting; an extraordinary one is held when the president convenes it, on his initiative or at the request of a majority of the members. -/
def extraordinaryMeetingDue (members requesters : Nat) (presidentInitiative : Bool) : Bool :=
  presidentInitiative || decide (2 * requesters > members)

/-- Source: DLR 5/2013/M [anexo] art. 8 n.º 3 (vigor 1900-01-01). Minutes are valid when approved and signed by every member present. -/
def minutesValid (present signed : List Nat) (approved : Bool) : Bool :=
  approved && present.all (fun p => signed.contains p)

/-- The two readings differ: 5 members, 2 for, 1 against, 2 abstaining. -/
theorem board_readings_differ :
    passesCast ⟨5, 2, 1, false⟩ = true ∧ passesAbsolute ⟨5, 2, 1, false⟩ = false := by decide

/-- An absolute majority is always a majority of votes cast (when no member votes twice). -/
theorem absolute_implies_cast (v : BoardVote) (h : v.favour + v.against ≤ v.members) (hm : 0 < v.members)
    (hp : passesAbsolute v = true) : passesCast v = true := by
  simp only [passesAbsolute, passesCast, Bool.or_eq_true, Bool.and_eq_true, decide_eq_true_eq] at hp ⊢
  rcases hp with hp | ⟨⟨h1, h2⟩, h3⟩
  · left; omega
  · right; exact ⟨⟨h2, by omega⟩, h3⟩

/-! ## DLR 17/2017/M — fisheries and agriculture inspectors -/

/-- Kind of probation. -/
inductive ProbationKind | experimental | experimentalDeFuncao
  deriving DecidableEq, Repr

/-- Source: DLR 17/2017/M [corpo] art. 5 n.º 2 (vigor 1900-01-01). Holders of a prior indefinite public employment relationship serve a "período experimental de função". -/
def probationKind (priorIndefinitePublicEmployment : Bool) : ProbationKind :=
  if priorIndefinitePublicEmployment then .experimentalDeFuncao else .experimental

/-- Source: DLR 17/2017/M [corpo] art. 5 n.º 1 (vigor 1900-01-01). The probation (with the training course) lasts one year from appointment. -/
def probationEnd (appointment : Date) : Date := addMonths appointment 12

/-- Source: DLR 17/2017/M [corpo] art. 7 (vigor 1900-01-01). Yearly duty: at least 70 hours of training, and attendance of every action the inspector was nominated to. -/
def trainingCompliant (hoursInYear : Nat) (nominated attended : List Nat) : Bool :=
  decide (70 ≤ hoursInYear) && nominated.all (fun a => attended.contains a)

/-- Source: DLR 17/2017/M [corpo] art. 12-A (vigor 2025-12-31). Minimum daily rest in hours under the hours exemption: 11 consecutive hours unless in the situations of the final part of art. 118 n.º 5 LTFP, where only a recovery rest (judgment, `recoveryRestObserved`) is required. Returns whether the rest given is lawful. -/
def dailyRestLawful (art118n5Situation : Bool) (restHours : Nat) (recoveryRestObserved : Bool) : Bool :=
  if art118n5Situation then recoveryRestObserved else decide (11 ≤ restHours)

/-- Source: DLR 17/2017/M [corpo] art. 12-A n.º 3 (vigor 2025-12-31). No remuneration supplement is due for the exemption (cents). -/
def exemptionSupplement : Cents := 0

/-- Source: DLR 17/2017/M [corpo] art. 16 (vigor 1900-01-01). Extra compensatory rest = 20 % of the days effectively embarked, exact, in hundredths of a day, on top of weekly rest and holidays. -/
def extraRestHundredths (daysEmbarked : Nat) : Nat := 20 * daysEmbarked

/-- The extra rest is a whole number of days exactly when the days embarked are a multiple of 5. -/
theorem rest_whole_iff (d : Nat) : extraRestHundredths d % 100 = 0 ↔ d % 5 = 0 := by
  unfold extraRestHundredths; omega

/-! ## DL 430/1973 — agrupamentos complementares de empresas -/

/-- Source: DL 430/1973 [corpo] art. 2 n.º 2 (vigor 1900-01-01). A contract change needs at least three quarters of the number of members, and the form and publicity of the constitution. -/
def modificationApproved (members favour : Nat) (formAndPublicity : Bool) : Bool :=
  decide (3 * members ≤ 4 * favour) && formAndPublicity

/-- Source: DL 430/1973 [corpo] art. 8 n.º 2 (vigor 1900-01-01). The general meeting may designate supervisors only if neither law nor contract regulates supervision, for at most three years (renewable). -/
def supervisorDesignationValid (lawProvision contractProvision : Bool) (termYears : Nat) : Bool :=
  !lawProvision && !contractProvision && decide (1 ≤ termYears ∧ termYears ≤ 3)

/-- Source: DL 430/1973 [corpo] art. 12 n.º 1 (vigor 1900-01-01). A member may leave if the contract allows it, if he opposed a contract change, or after at least ten years since admission with his obligations fulfilled. -/
def exonerationAllowed (contractAllows opposedChange obligationsMet : Bool) (admission t : Date) : Bool :=
  contractAllows || opposedChange || (decide (addMonths admission 120 ≤ t) && obligationsMet)

/-- Source: DL 430/1973 [corpo] art. 12 n.º 2 (vigor 1900-01-01). Exoneration takes effect 20 days after notice to the administration by registered letter with acknowledgment. -/
def exonerationEffective (notice : Date) : Date := notice.addDays 20

/-- Grounds for exclusion. -/
inductive ExclusionGround
  | ceasedActivity
  | bankrupt
  /-- in mora after a registered notice fixing `deadlineDays`; `deadlineExpired` and still unpaid -/
  | mora (deadlineDays : Nat) (deadlineExpired stillUnpaid : Bool)
  deriving Repr

/-- Source: DL 430/1973 [corpo] art. 13 (vigor 1900-01-01). Exclusion (decided by the general meeting) is possible on a listed ground; for mora, only after a notice whose deadline is never under thirty days has expired unpaid. -/
def exclusionPossible (gmDecision : Bool) : ExclusionGround → Bool
  | .ceasedActivity => gmDecision
  | .bankrupt => gmDecision
  | .mora dl expired unpaid => gmDecision && decide (30 ≤ dl) && expired && unpaid

theorem short_notice_no_exclusion (gm e u : Bool) (dl : Nat) (h : dl < 30) :
    exclusionPossible gm (.mora dl e u) = false := by
  simp [exclusionPossible]; intros; omega

/-! ## DL 329-G/1975 — military supplements -/

/-- Source: DL 329-G/1975 [corpo] art. 2 n.º 1 (vigor 1900-01-01). Food supplement in kind for at least four hours of service between 20h and 8h the next day (minutes inside that window). -/
def nightFoodSupplement (minutesIn20to8 : Nat) : Bool := decide (240 ≤ minutesIn20to8)

/-- Source: DL 329-G/1975 [corpo] art. 2 n.º 3 (vigor 1900-01-01). The cold season runs from November to March inclusive. -/
def coldSeason (month : Nat) : Bool := decide (11 ≤ month ∧ month ≤ 12) || decide (1 ≤ month ∧ month ≤ 3)

/-- Source: DL 329-G/1975 [corpo] art. 2 n.º 2 (vigor 1900-01-01). Brandy ration in millilitres (0,03 l) for night guard/round/patrol-type services lasting at least four hours in the cold season, in addition to the n.º 1 supplement. -/
def brandyRationMl (nightServiceKind : Bool) (month serviceMinutes : Nat) : Nat :=
  if nightServiceKind && coldSeason month && decide (240 ≤ serviceMinutes) then 30 else 0

theorem no_ration_in_summer (k : Bool) (min : Nat) : brandyRationMl k 7 min = 0 := by
  simp [brandyRationMl, coldSeason]

/-! ## DL 319/1984 — qualification as deficient serviceman -/

/-- Source: DL 319/1984 [corpo] art. 2 n.ºs 3–4 (vigor 1984-12-31). Deadline to request qualification: 3 months after entry into force, or, for those with nationality proceedings pending at that date, 3 months after recognition/obtaining of nationality. -/
def qualificationDeadline (entryIntoForce : Date) (nationalityRecognised : Option Date) : Date :=
  match nationalityRecognised with
  | some r => addMonths r 3
  | none => addMonths entryIntoForce 3

/-- Source: DL 319/1984 [corpo] art. 2 n.º 5 (vigor 1984-12-31). Revision window of a request made after `months` full months since the pension was fixed: semesters in the first two years, years afterwards; `none` past ten years. -/
def revisionWindow (months : Nat) : Option Nat :=
  if months < 24 then some (months / 6)
  else if months < 120 then some (4 + (months - 24) / 12)
  else none

/-- Source: DL 319/1984 [corpo] art. 2 n.º 5 (vigor 1984-12-31). A revision request is admissible if the worsening of earning capacity was not self-inflicted nor due to unjustified disobedience/safety breaches, it is within ten years, and no earlier request fell in the same window. -/
def revisionAdmissible (worsened selfCaused unjustifiedBreach : Bool) (months : Nat) (earlier : List Nat) : Bool :=
  worsened && !selfCaused && !unjustifiedBreach &&
  match revisionWindow months with
  | none => false
  | some w => earlier.all (fun e => revisionWindow e != some w)

theorem revision_windows_lt_12 (m w : Nat) (h : revisionWindow m = some w) : w < 12 := by
  unfold revisionWindow at h
  split at h
  · cases h; omega
  · split at h
    · cases h; omega
    · cases h

theorem no_revision_after_ten_years (a b c : Bool) (m : Nat) (l : List Nat) (h : 120 ≤ m) :
    revisionAdmissible a b c m l = false := by
  have hw : revisionWindow m = none := by
    unfold revisionWindow
    rw [if_neg (by omega), if_neg (by omega)]
  simp [revisionAdmissible, hw]

/-! ## DL 473/1985 — meal allowance -/

/-- Source: DL 473/1985 [corpo] art. 1 (vigor 2026-11-03). Meal charge, exact in 10⁻⁵ cent: 25 % of the daily ajuda de custo when (displaced on service without ajudas de custo, over the meal hour, unable to eat at the usual place) or (on duty after 20h, at a weekend or holiday, unable to eat at home); otherwise 0. -/
def mealAllowance (dailyAjuda : Cents) (displacedNoAjuda coversMealHour unableUsualPlace : Bool)
    (after20hOrWeekendHoliday unableAtResidence : Bool) : Int :=
  if (displacedNoAjuda && coversMealHour && unableUsualPlace) || (after20hOrWeekendHoliday && unableAtResidence)
  then scaled dailyAjuda 25000 else 0

theorem meal_le_quarter (a : Cents) (h : 0 ≤ a) (b1 b2 b3 b4 b5 : Bool) :
    mealAllowance a b1 b2 b3 b4 b5 ≤ scaled a 25000 := by
  unfold mealAllowance scaled; simp only [Cents] at *; split <;> omega

/-! ## DL 357/1989 and DL 214/1995 — economic offences -/

/-- Classes of economic offences under the RJCE. -/
inductive EconOffence | leve | grave | muitoGrave
  deriving DecidableEq, Repr

/-- Source: DL 357/1989 [corpo] art. 4 (vigor 2021-07-28). Breach of art. 2 n.º 1 is a light economic offence; attempt and negligence are punishable; the ASAE inspector-general applies the coimas. -/
def dl357Offence (breachArt2n1 : Bool) : Option EconOffence := if breachArt2n1 then some .leve else none

/-- Source: DL 357/1989 [corpo] art. 6 (vigor 1900-01-01). Entry into force 90 days after publication (1989-10-17). -/
def dl357EntryIntoForce : Date := Date.addDays ⟨1989, 10, 17⟩ 90

example : dl357EntryIntoForce = ⟨1990, 1, 15⟩ := by decide

/-- Source: DL 214/1995 [corpo] art. 7 (vigor 2021-07-28). Breach of art. 3 is a serious economic offence; the machine may also be seized when its normal use is dangerous enough to justify it (judgment input). -/
def dl214Sanction (breachArt3 dangerJustifies : Bool) : Option (EconOffence × Bool) :=
  if breachArt3 then some (.grave, dangerJustifies) else none

/-- Source: DL 214/1995 [corpo] art. 8 (vigor 1900-01-01). Entry into force 30 days after publication (1995-08-18). -/
def dl214EntryIntoForce : Date := Date.addDays ⟨1995, 8, 18⟩ 30

example : dl214EntryIntoForce = ⟨1995, 9, 17⟩ := by decide

theorem seizure_only_with_offence (b d : Bool) (o : EconOffence) (s : Bool)
    (h : dl214Sanction b d = some (o, s)) : b = true ∧ o = .grave ∧ s = d := by
  unfold dl214Sanction at h; cases b <;> simp_all

/-! ## DL 231/1991 — tobacco revenue -/

/-- Source: DL 231/1991 [corpo] art. 3 n.º 1 (vigor 1900-01-01). Amount earmarked to the Ministry of Health for cancer screening/treatment: 1 % of the tobacco tax revenue (exact, 10⁻⁵ cent). -/
def cancerEarmark (tobaccoRevenue : Cents) : Int := scaled tobaccoRevenue 1000

/-! ## DL 281/1993 — PDM opinion procedure (until 1993-12-31) -/

/-- Source: DL 281/1993 [corpo] art. 7 (vigor 1900-01-01). Arts. 1–5 apply (and DL 69/90 art. 13 n.ºs 3, 5 are suspended for PDMs) only until 31 December 1993. -/
def regimeInForce (t : Date) : Bool := decide (t ≤ ⟨1993, 12, 31⟩)

/-- Source: DL 281/1993 [corpo] art. 3 (vigor 1900-01-01). The meeting is lawful if held within 15 business days after the entities receive the plan and convened at least 5 business days ahead; a missing opinion counts as favourable. -/
def meetingLawful (t : Date) (businessDaysAfterReceipt noticeBusinessDays : Nat) : Bool :=
  regimeInForce t && decide (businessDaysAfterReceipt ≤ 15) && decide (5 ≤ noticeBusinessDays)

/-- Source: DL 281/1993 [corpo] art. 3 n.º 3 (vigor 1900-01-01). Effective opinion of a consulted entity: no opinion received = favourable (`true`). -/
def effectiveOpinion (received : Option Bool) : Bool := received.getD true

/-- Source: DL 281/1993 [corpo] art. 4 (vigor 1900-01-01). Representation by the top manager, or (if impossible) by someone able to bind the service; final opinion of the technical commission within 10 business days of receiving the syntheses. -/
def representationValid (topManager topManagerPossible substituteCanBind : Bool) : Bool :=
  topManager || (!topManagerPossible && substituteCanBind)

/-- Source: DL 281/1993 [corpo] art. 4 n.º 4 (vigor 1900-01-01). The final opinion is timely if issued within 10 business days of receiving the syntheses (while the regime is in force). -/
def finalOpinionTimely (t : Date) (businessDaysAfterSyntheses : Nat) : Bool :=
  regimeInForce t && decide (businessDaysAfterSyntheses ≤ 10)

theorem procedure_spent (t : Date) (h : (⟨1994, 1, 1⟩ : Date) ≤ t) (a b : Nat) :
    meetingLawful t a b = false ∧ finalOpinionTimely t a = false := by
  have : regimeInForce t = false := by
    have h' : (⟨1994, 1, 1⟩ : Date).key ≤ t.key := h
    have h2 : ¬ t.key ≤ (⟨1993, 12, 31⟩ : Date).key := by simp only [Date.key] at h' ⊢; omega
    unfold regimeInForce; exact decide_eq_false h2
  simp [meetingLawful, finalOpinionTimely, this]

/-! ## DL 170/1994 — pension floor -/

/-- Source: DL 170/1994 [corpo] art. 1 n.º 3 (vigor 2006-01-01). Until age 70, the pension of staff moved from reserve/pre-retirement to retirement is at least the net remuneration or pension of the previous situation. -/
def guaranteedPension (age : Nat) (pension previousNet : Cents) : Cents :=
  if age < 70 then max pension previousNet else pension

theorem pension_floor_cliff :
    guaranteedPension 69 100000 150000 = 150000 ∧ guaranteedPension 70 100000 150000 = 100000 := by decide

/-! ## DL 238/1995 — moratorium -/

/-- Covered measures. -/
inductive Measure238
  | seca92BCD          -- a) POSeca 92 measures B, C, D
  | seca92Relancamento -- b) relaunch and debt relief under POSeca 92
  | pomoideas          -- c) pome-fruit relaunch
  | other
  deriving DecidableEq, Repr

/-- Source: DL 238/1995 [corpo] art. 1 (vigor 1900-01-01). The repayment plan of an operation under a listed measure is extended by one year (final maturity moved 12 months). -/
def extendedFinalMaturity (m : Measure238) (finalMaturity : Date) : Date :=
  if m = .other then finalMaturity else addMonths finalMaturity 12

/-- Publication date of DL 238/1995 (DR n.º 212/1995, 1995-09-13), as shown in the DB header. -/
def dl238Publication : Date := ⟨1995, 9, 13⟩

/-- Source: DL 238/1995 [corpo] art. 3 (vigor 1995-09-30). The moratorium starts at the first interest maturity of the plan falling on or after 30 days before publication. -/
def moratoriumStart (interestMaturities : List Date) : Option Date :=
  interestMaturities.find? (fun d => decide (subDays dl238Publication 30 ≤ d))

example : subDays dl238Publication 30 = ⟨1995, 8, 14⟩ := by decide +kernel
example : moratoriumStart [⟨1995, 6, 30⟩, ⟨1995, 8, 14⟩, ⟨1995, 12, 31⟩] = some ⟨1995, 8, 14⟩ := by decide +kernel

end Law.Acts.Varios.P2019
