import Law.Common

/-!
# Varios batch 2037: DL 190/2012 (phased release of public-works cauções), DL 167-E/2013 (old-age pension
# transitional rules), DL 7/2013 (extraordinary teacher recruitment), DL 170-A/2014 (seat belts), DL 19/2014
# (medicine prices), DL 76/2014 (SIEV dissolution), DL 141/2015 (IICT merged into UL), DL 46/2016 (aquaculture
# titles), DL 15/2016 (APL/APSS), DL 157/2017 (rice), DL 46/2018 (Funds' budget regime), DL 65/2019 (art. 2)

## Articles formalized
* DL 190/2012 art. 3 (one year before any release; 30/30/15/15/10 % schedule over five years; catch-up for
  contracts already in guarantee; no-defects condition with owner's waiver), art. 4 (request, 30-day vistoria,
  5-day notice, 30-day decision, tacit authorization), art. 4-A (scope: subempreitadas under DL 59/99, or under
  the CCP concluded until 2016-07-01).
* DL 167-E/2013 art. 7 n.º 1 (rights safeguarded if conditions met by 2013-12-31), art. 11 (30 days for the
  portaria), art. 13 (scope of art. 5).
* DL 7/2013 art. 2 (cumulative admission requirements: 365 days in three school years, ECD art. 22, «Bom»),
  art. 6 (five working days to accept; vacancies extinguished).
* DL 170-A/2014 art. 3 (categories M1-M3, N1-N3), art. 5 (seat-belt obligation table), art. 11-A (coima frames).
* DL 19/2014 art. 6 (15 days for INFARMED; no placing at other prices; 90/120-day sell-off).
* DL 76/2014 art. 2 n.º 2 (15 days to register the dissolution), art. 7 (180 days to adapt the portarias).
* DL 141/2015 art. 9 (120 days), art. 12 (60 and 90 days; grant contracts pass only if not ceased and agreed).
* DL 46/2016 art. 2 (titles valid until 2023-12-31).
* DL 15/2016 art. 6 (180 days).
* DL 157/2017 art. 2 (grain-size classes; white-rice stripes ≤ 10 %), art. 3 (whole/despontado/broken grains and
  fragment classes; surface thresholds of defects), art. 4 n.º 1 (packaged moisture ≤ 14 %), art. 16 (one-year
  sell-off of rice meeting DL 62/2000).
* DL 46/2018 art. 7 (10-day analysis; exemptions of n.º 2; cumulative requirements of n.º 3).
* DL 65/2019 art. 2 (70 % of the module, credited in thirds on 1 June 2019/2020/2021, overflow to next escalão).

## Modelling choices and readings
* "No prazo de N dias a contar de X" / "N dias após X": calendar days, X not counted, last day = X + N. "Um ano"
  ends on the same day number one year later.
* Entry dates read from the DB: DL 167-E/2013 art. 14 (2014-01-01); DL 141/2015 art. 14 (day after publication,
  2015-07-31); DL 76/2014 art. 10 (day after publication, 2014-05-14); DL 157/2017 art. 18 n.º 1 (day after
  publication, 2017-12-28); DL 19/2014 art. 8 (1st day of the month after publication 2014-02-05; new prices on
  the 1st day of the month after entry). DL 190/2012 and DL 15/2016 entry dates are parameters.
* DL 190/2012 art. 3 n.º 2: tranche k (k = 1..5) becomes releasable once k full years have passed since provisional
  reception (n.º 1 forbids anything earlier). Amounts: `total * cumulative% / 100 %`, floor in cents.
  n.º 3/4: the releasable amount is the cumulative percentage for the completed years minus what was already
  released; the text gives no claw-back, so an excess gives 0.
* DL 190/2012 art. 4: events are day numbers (`Date.toDays`). The vistoria must take place within 30 days of
  receipt (n.º 2); n.º 5 speaks of "não ordenar a realização da vistoria no prazo", read as the vistoria not taking
  place in that period. A decision communicated after 30 days is ignored (tacit authorization prevails).
* DL 7/2013 art. 6: working days = Monday-Friday not in a holiday predicate (parameter).
* DL 170-A/2014 art. 5: obligations from any applicable alínea are cumulative (an exposed rear-facing seat of a
  light M2 is covered by n.º 4 b) from 1998 even though d) only starts in 2001). M2/M3 with standing places are
  outside n.º 4.
* DL 157/2017 art. 2 b): lengths and widths in µm; ratios compared by cross-multiplication. Art. 3 c): a fragment
  that passes the 1,4 mm sieve is a «migalha» first (iv is defined by the sieve alone).
* DL 19/2014 art. 6 n.º 3: "dessa data" = the date the new prices take effect.
* DL 65/2019 art. 2: credited days = floor(module × 70 / 100); thirds credited as floor(credit × k / 3).

## Findings
None.

## Notes (not findings)
* DL 190/2012 art. 4-A repeats the scope already given by art. 2 (which covers subempreitadas under DL 59/99 and the
  CCP until 2016-07-01), and "números anteriores" in an article without numbers means the preceding articles.
* DL 167-E/2013 art. 13: "requeridas após a data da entrada em vigor" read strictly leaves a request made on
  2014-01-01 outside both limbs (`jan1_2014_outside_art13`); read as "a partir de", there is no gap.
* DL 157/2017 art. 2 b) leaves grains in no size class (round length with ratio ≥ 2, medium length with ratio ≥ 3,
  long with ratio ≤ 2: `size_class_gaps`), and art. 3 leaves a grain of 3/4 to 9/10 of the average length whose tip
  is not wholly removed in no class (`partial_tip_gap`). These are definitional gaps; quality limits are in the
  annexes, not in the DB text.
* DL 157/2017 art. 16: the one-year period from entry (2017-12-29) ends 2018-12-29, but the act only produces
  effects from 2018-01-01 (art. 18 n.º 2). Spent.
* DL 46/2016 art. 2 is spent: the extension ended 2023-12-31 (`titles_expired_at_snapshot`).

## Left out
DL 190/2012 art. 4 n.º 3, 6 (witnesses; evidence before the issuer); DL 7/2013 art. 6 n.º 3 consequence (refers
to DL 132/2012, not read); DL 157/2017 art. 2 a) i-iii, c), d), e) and art. 3 d)-g), i), l), m), o), p) (purely
descriptive), art. 4 n.º 2-3 (annex tables not in the article); DL 46/2018 art. 7 n.º 4; DL 141/2015 art. 12
n.º 1 content of accounts.
-/

namespace Law.Acts.Varios.P2037

open Law

/-- Add `k` years, same day number (clamped to the month's last day). -/
def addYears (t : Date) (k : Nat) : Date := ⟨t.y + k, t.m, min t.d (Date.daysInMonth (t.y + k) t.m)⟩

/-- Full years elapsed from `a` to `b`. -/
def fullYears (a b : Date) : Nat :=
  if b.m * 100 + b.d ≥ a.m * 100 + a.d then b.y - a.y else b.y - a.y - 1

/-! ## DL 190/2012 -/

/-- Source: DL 190/2012 [corpo] art. 3 n.º 2 (vigor 1900-01-01). Tranche of year `k` (milli-percent of the total caução). -/
def trancheRate : Nat → Rate
  | 1 => 30000 | 2 => 30000 | 3 => 15000 | 4 => 15000 | 5 => 10000 | _ => 0

/-- Source: DL 190/2012 [corpo] art. 3 n.º 1 (vigor 1900-01-01). Cumulative releasable percentage after `years`
full years since provisional reception: nothing before one year, then the n.º 2 tranches. -/
def cumulativeRate : Nat → Rate
  | 0 => 0
  | n + 1 => cumulativeRate n + trancheRate (n + 1)

/-- Source: DL 190/2012 [corpo] art. 3 n.º 5 (vigor 1900-01-01). Release condition: no defects attributable to the
contractor, unless the owner deems the reported uncorrected defects of little relevance. -/
def releaseConditionMet (noContractorDefects ownerDeemsMinor : Bool) : Bool :=
  noContractorDefects || ownerDeemsMinor

/-- Source: DL 190/2012 [corpo] art. 3 n.º 4 (vigor 1900-01-01). Amount to release now: cumulative percentage for the
completed years (n.º 2; n.º 3 counts years already elapsed) minus what was already released, if n.º 5 holds. -/
def releasableNow (total : Cents) (reception today : Date) (alreadyReleased : Cents)
    (noContractorDefects ownerDeemsMinor : Bool) : Cents :=
  if releaseConditionMet noContractorDefects ownerDeemsMinor then
    max 0 (total * cumulativeRate (fullYears reception today) / 100000 - alreadyReleased)
  else 0

/-- The five tranches add up to the whole caução. -/
theorem schedule_exhausts : cumulativeRate 5 = 100000 := by decide

theorem cumulative_monotone (n : Nat) : cumulativeRate n ≤ cumulativeRate (n + 1) := by
  show cumulativeRate n ≤ cumulativeRate n + trancheRate (n + 1)
  have : 0 ≤ trancheRate (n + 1) := by
    unfold trancheRate; split <;> decide
  exact Int.le_add_of_nonneg_right this

theorem cumulative_stable (n : Nat) : cumulativeRate (n + 5) = 100000 := by
  induction n with
  | zero => decide
  | succ k ih =>
    show cumulativeRate (k + 5) + trancheRate (k + 5 + 1) = 100000
    rw [ih]; simp [trancheRate]

/-- Nothing is released before one full year (art. 3 n.º 1 and n.º 2 agree). -/
theorem nothing_in_first_year (total : Cents) (r t : Date) (a : Cents) (b c : Bool)
    (h : fullYears r t = 0) (ha : 0 ≤ a) : releasableNow total r t a b c = 0 := by
  unfold releasableNow; rw [h]; split
  · unfold Cents at *
    simp only [cumulativeRate, Int.mul_zero, Int.zero_ediv, Int.zero_sub]
    exact Int.max_eq_left (by omega)
  · rfl

/-- Source: DL 190/2012 [corpo] art. 4 n.º 1 (vigor 1900-01-01). The contractor may request release once the one-year period of art. 3 n.º 1 has passed. -/
def mayRequestRelease (reception request : Date) : Bool := decide (addYears reception 1 ≤ request)

/-- Source: DL 190/2012 [corpo] art. 4 n.º 2 (vigor 1900-01-01). The convocation must precede the vistoria by at least 5 days (day numbers). -/
def convocationValid (convocation vistoria : Nat) : Bool := decide (convocation + 5 ≤ vistoria)

inductive ReleaseOutcome | pending | authorized | refused
  deriving DecidableEq, Repr

/-- Source: DL 190/2012 [corpo] art. 4 n.º 5 (vigor 1900-01-01). Status on day `today` (day numbers): vistoria within
30 days of receipt (n.º 2), decision communicated within 30 days of the vistoria (n.º 4); otherwise tacit authorization. -/
def releaseOutcome (received : Nat) (vistoria : Option Nat) (communicated : Option (Nat × Bool)) (today : Nat) :
    ReleaseOutcome :=
  match vistoria with
  | some v =>
    if v ≤ received + 30 then
      match communicated with
      | some (c, granted) =>
        if c ≤ v + 30 ∧ c ≤ today then (if granted then .authorized else .refused)
        else if v + 30 < today then .authorized else .pending
      | none => if v + 30 < today then .authorized else .pending
    else if received + 30 < today then .authorized else .pending
  | none => if received + 30 < today then .authorized else .pending

/-- The owner cannot keep the request open more than 60 days after receipt. -/
theorem decided_after_60 (r : Nat) (v : Option Nat) (c : Option (Nat × Bool)) (t : Nat) (h : r + 60 < t) :
    releaseOutcome r v c t ≠ .pending := by
  unfold releaseOutcome
  rcases v with _ | v
  · simp; omega
  · simp only
    by_cases hv : v ≤ r + 30
    · rw [if_pos hv]
      rcases c with _ | ⟨c, g⟩
      · simp; omega
      · simp only
        split
        · split <;> simp
        · rw [if_pos (by omega)]; simp
    · rw [if_neg hv, if_pos (by omega)]; simp

/-- Silence after a timely vistoria authorizes the release. -/
theorem silence_authorizes (r v : Nat) (hv : v ≤ r + 30) : releaseOutcome r (some v) none (v + 31) = .authorized := by
  simp [releaseOutcome, hv]

inductive WorksBasis | dl59_99 | ccp | other
  deriving DecidableEq, Repr

/-- Source: DL 190/2012 [corpo] art. 4-A (vigor 2013-01-01). The regime applies to subempreitadas under DL 59/99, and
to public-works subempreitadas under the CCP concluded until 2016-07-01 (inclusive). -/
def appliesToSubcontract (basis : WorksBasis) (concluded : Date) : Bool :=
  match basis with
  | .dl59_99 => true
  | .ccp => decide (concluded ≤ ⟨2016, 7, 1⟩)
  | .other => false

/-! ## DL 167-E/2013 -/

/-- Source: DL 167-E/2013 [decreto] art. 14 (vigor 1900-01-01). Entry into force. -/
def entry167E : Date := ⟨2014, 1, 1⟩

/-- Source: DL 167-E/2013 [decreto] art. 7 n.º 1 (vigor 2017-10-07). The pre-2014 regime applies if the conditions for
the old-age pension were met by 2013-12-31, whatever the date of the request. -/
def keepsPre2014Regime (conditionsMetOn : Option Date) : Bool :=
  match conditionsMetOn with
  | some d => decide (d ≤ ⟨2013, 12, 31⟩)
  | none => false

/-- Source: DL 167-E/2013 [decreto] art. 11 (vigor 1900-01-01). Deadline for the portaria fixing the 2014-2015 normal pension age. -/
def portariaDeadline : Date := entry167E.addDays 30

/-- Source: DL 167-E/2013 [decreto] art. 13 (vigor 1900-01-01). Art. 5 applies to pensions requested after entry into
force, and to 2013 requests under DL 187/2007 art. 76 n.º 4 where the applicant does not reach 65 by the end of 2013. -/
def art5Applies (request : Date) (underArt76n4 reaches65By2013End : Bool) : Bool :=
  decide (entry167E < request) || (decide (request.y = 2013) && underArt76n4 && !reaches65By2013End)

theorem portaria_deadline : portariaDeadline = ⟨2014, 1, 31⟩ := by decide +kernel

/-- Read strictly, a request on the entry date itself falls under neither limb. -/
theorem jan1_2014_outside_art13 (a b : Bool) : art5Applies ⟨2014, 1, 1⟩ a b = false := by
  cases a <;> cases b <;> decide

/-! ## DL 7/2013 -/

inductive Rating | insuficiente | regular | bom | muitoBom | excelente
  deriving DecidableEq, Repr

def Rating.rank : Rating → Nat
  | .insuficiente => 0 | .regular => 1 | .bom => 2 | .muitoBom => 3 | .excelente => 4

/-- Source: DL 7/2013 [corpo] art. 2 n.º 1 (vigor 1900-01-01). Cumulative admission requirements: at least 365 days of
qualified teaching in the three previous school years under the fixed-term regime (a); ECD art. 22, without its n.º 7
(b, n.º 2); no rating below «Bom» for years whose service had to be evaluated (c). `ratings`: (mandatory, rating). -/
def admissible (qualifiedDaysUnderFixedTerm : Nat) (meetsECD22 : Bool) (ratings : List (Bool × Rating)) : Bool :=
  decide (365 ≤ qualifiedDaysUnderFixedTerm) && meetsECD22 &&
    ratings.all (fun p => !p.1 || decide (2 ≤ p.2.rank))

/-- Working day: Monday-Friday and not a holiday. -/
def isWorkingDay (holiday : Date → Bool) (k : Nat) : Bool :=
  let t := Date.ofDays k
  decide (t.weekday < 5) && !holiday t

/-- The `n`-th working day after day `k` (fuel-bounded). -/
def nthWorkingDay (holiday : Date → Bool) : (fuel k n : Nat) → Nat
  | 0, k, _ => k
  | _, k, 0 => k
  | f + 1, k, n + 1 =>
    if isWorkingDay holiday (k + 1) then nthWorkingDay holiday f (k + 1) n
    else nthWorkingDay holiday f (k + 1) (n + 1)

/-- Source: DL 7/2013 [corpo] art. 6 n.º 1 (vigor 1900-01-01). Last day to accept: five working days counted from the day after publication of the final lists. -/
def acceptanceDeadline (holiday : Date → Bool) (published : Date) : Date :=
  Date.ofDays (nthWorkingDay holiday 60 published.toDays 5)

/-- Source: DL 7/2013 [corpo] art. 6 n.º 4 (vigor 1900-01-01). Acceptance is valid only on the DGAE application (n.º 2)
within the deadline; otherwise the vacancy is extinguished once the deadline has passed. -/
def vacancyExtinct (holiday : Date → Bool) (published : Date) (accepted : Option Date) (viaDGAE : Bool)
    (today : Date) : Bool :=
  let dl := acceptanceDeadline holiday published
  let ok := match accepted with
    | some a => viaDGAE && decide (a ≤ dl)
    | none => false
  !ok && decide (dl < today)

/-- Lists published on Friday 2026-12-11, no holidays: deadline Friday 2026-12-18. -/
example : acceptanceDeadline (fun _ => false) ⟨2026, 12, 11⟩ = ⟨2026, 12, 18⟩ := by decide +kernel

/-! ## DL 170-A/2014 -/

inductive VehCat | M1 | M2 | M3 | N1 | N2 | N3
  deriving DecidableEq, Repr

/-- Source: DL 170-A/2014 [decreto] art. 3 (vigor 1900-01-01). Category from use, seats besides the driver and
maximum mass (kg). -/
def vehCategory (passengers : Bool) (seats massKg : Nat) : VehCat :=
  if passengers then
    if seats ≤ 8 then .M1 else if massKg ≤ 5000 then .M2 else .M3
  else if massKg ≤ 3500 then .N1 else if massKg ≤ 12000 then .N2 else .N3

inductive SeatKind | front | rear | rearFacing
  deriving DecidableEq, Repr

/-- Source: DL 170-A/2014 [decreto] art. 5 (vigor 1900-01-01). Whether a seat must have a belt or approved restraint.
n.º 1-2 (M1, N1 with registration cut-offs), n.º 3 (N2, N3), n.º 4 (M2, M3 without standing places; exposed seats from
1998), n.º 5 (folding, stationary-only and side-facing seats exempt), n.º 6 (agricultural vehicles and industrial
machines exempt). `grossKg`: gross weight used in n.º 4. -/
def beltRequired (cat : VehCat) (seat : SeatKind) (registered : Date) (grossKg : Nat) (standingPlaces exposed
    exemptSeat agriculturalOrIndustrial : Bool) : Bool :=
  if agriculturalOrIndustrial || exemptSeat then false else
  let from_ (d : Date) := decide (d ≤ registered)
  match cat, seat with
  | .M1, .front => from_ ⟨1966, 1, 1⟩
  | .M1, _ => from_ ⟨1990, 5, 27⟩
  | .N1, _ => from_ ⟨1990, 5, 27⟩
  | .N2, .front | .N3, .front => from_ ⟨1998, 1, 1⟩ || from_ ⟨2007, 10, 20⟩
  | .N2, _ | .N3, _ => from_ ⟨2007, 10, 20⟩
  | .M2, s | .M3, s =>
    if standingPlaces then false else
    let light := cat == .M2 && decide (grossKg ≤ 3500)
    let rearDate : Date := if light then ⟨2001, 10, 1⟩ else ⟨1999, 10, 1⟩
    match s with
    | .front => from_ ⟨1998, 1, 1⟩
    | .rear => from_ rearDate || (exposed && from_ ⟨1998, 1, 1⟩)
    | .rearFacing => from_ rearDate || (exposed && from_ ⟨1998, 1, 1⟩)

/-- Every non-exempt seat of a vehicle registered from 2007-10-20 needs a belt, except M2/M3 with standing places. -/
theorem all_recent_seats_covered (cat : VehCat) (s : SeatKind) (r : Date) (g : Nat) (e : Bool)
    (h : (⟨2007, 10, 20⟩ : Date) ≤ r) :
    beltRequired cat s r g false e false false = true := by
  have h1 : (⟨1966, 1, 1⟩ : Date) ≤ r := Nat.le_trans (by decide) h
  have h2 : (⟨1990, 5, 27⟩ : Date) ≤ r := Nat.le_trans (by decide) h
  have h3 : (⟨1998, 1, 1⟩ : Date) ≤ r := Nat.le_trans (by decide) h
  have h4 : (⟨1999, 10, 1⟩ : Date) ≤ r := Nat.le_trans (by decide) h
  have h5 : (⟨2001, 10, 1⟩ : Date) ≤ r := Nat.le_trans (by decide) h
  cases cat <;> cases s <;> simp [beltRequired, h, h1, h2, h3, h4] <;> split <;> simp [h4, h5]

/-- M2/M3 with standing places are outside the obligation of n.º 4. -/
theorem standing_buses_outside (c : VehCat) (hc : c = .M2 ∨ c = .M3) (s : SeatKind) (r : Date) (g : Nat)
    (e x : Bool) : beltRequired c s r g true e x false = false := by
  rcases hc with rfl | rfl <;> cases x <;> cases s <;> simp [beltRequired]

/-- Source: DL 170-A/2014 [decreto] art. 11-A (vigor 2015-01-16). Coima frame (cents) for violating art. 8: natural
persons 750-3 740 €, legal persons 1 500-7 500 €. -/
def coimaFrame (legalPerson : Bool) : Cents × Cents :=
  if legalPerson then (150000, 750000) else (75000, 374000)

/-! ## DL 19/2014 -/

/-- Source: DL 19/2014 [decreto] art. 8 n.º 1 (vigor 1900-01-01). Entry into force: 1st day of the month after publication (2014-02-05). -/
def entry19_2014 : Date := ⟨2014, 3, 1⟩

/-- Source: DL 19/2014 [decreto] art. 8 n.º 2 (vigor 1900-01-01). New prices take effect on the 1st day of the month after entry. -/
def newPricesDate : Date := ⟨2014, 4, 1⟩

/-- Source: DL 19/2014 [decreto] art. 6 n.º 1 (vigor 2014-05-31). INFARMED communicates the new prices within 15 days of entry into force. -/
def infarmedDeadline (entry : Date) : Date := entry.addDays 15

/-- Source: DL 19/2014 [decreto] art. 6 n.º 3 (vigor 2014-05-31). Old-price stock may still be sold on `d`: from the
new-price date, 90 days for wholesalers, 120 for pharmacies (n.º 2 forbids holders to place other prices). -/
def oldPriceSaleAllowed (newPrices : Date) (pharmacy : Bool) (markedBeforeNewPrices : Bool) (d : Date) : Bool :=
  markedBeforeNewPrices && (decide (d < newPrices) || decide (d ≤ newPrices.addDays (if pharmacy then 120 else 90)))

/-- Source: DL 19/2014 [decreto] art. 6 n.º 2 (vigor 2014-05-31). From the new-price date, holders may not place
medicines in wholesalers or pharmacies at a price other than the new one. -/
def holderMayPlace (newPrices d : Date) (atNewPrice : Bool) : Bool := atNewPrice || decide (d < newPrices)

example : infarmedDeadline entry19_2014 = ⟨2014, 3, 16⟩ ∧ newPricesDate.addDays 90 = ⟨2014, 6, 30⟩ ∧
    newPricesDate.addDays 120 = ⟨2014, 7, 30⟩ := by decide +kernel

/-! ## DL 76/2014, DL 141/2015, DL 15/2016, DL 46/2016 -/

/-- Source: DL 76/2014 [corpo] art. 10 (vigor 1900-01-01). Entry into force: day after publication (2014-05-14). -/
def entry76_2014 : Date := ⟨2014, 5, 15⟩

/-- Source: DL 76/2014 [corpo] art. 2 n.º 2 (vigor 1900-01-01). Registration of SIEV's dissolution must be requested within 15 days of entry. -/
def dissolutionRegistrationDeadline : Date := entry76_2014.addDays 15

/-- Source: DL 76/2014 [corpo] art. 7 (vigor 1900-01-01). Portarias 314-A/2010 and 314-B/2010 must be adapted within 180 days of entry. -/
def portariasAdaptationDeadline : Date := entry76_2014.addDays 180

example : dissolutionRegistrationDeadline = ⟨2014, 5, 30⟩ ∧ portariasAdaptationDeadline = ⟨2014, 11, 11⟩ := by
  decide +kernel

/-- Source: DL 141/2015 [decreto] art. 14 (vigor 1900-01-01). Entry into force: day after publication (2015-07-31). -/
def entry141_2015 : Date := ⟨2015, 8, 1⟩

/-- Source: DL 141/2015 [decreto] art. 9 (vigor 1900-01-01). UL revises its statutes within 120 days of entry. -/
def ulStatutesDeadline : Date := entry141_2015.addDays 120

/-- Source: DL 141/2015 [decreto] art. 12 n.º 1 (vigor 1900-01-01). IICT accounts approved by the outgoing board within 60 days. -/
def iictAccountsDeadline : Date := entry141_2015.addDays 60

/-- Source: DL 141/2015 [decreto] art. 12 n.º 2 (vigor 1900-01-01). Grant contracts reassessed within 90 days; they pass
to UL only if they do not cease and MNE and UL agree. -/
def grantReassessmentDeadline : Date := entry141_2015.addDays 90

/-- Source: DL 141/2015 [decreto] art. 12 n.º 2 (vigor 1900-01-01). Whether a grant contract's rights and duties pass to UL. -/
def grantPassesToUL (linkedToTransferredActivity contractCeases mneUlAgree : Bool) : Bool :=
  linkedToTransferredActivity && !contractCeases && mneUlAgree

example : ulStatutesDeadline = ⟨2015, 11, 29⟩ ∧ iictAccountsDeadline = ⟨2015, 9, 30⟩ ∧
    grantReassessmentDeadline = ⟨2015, 10, 30⟩ := by decide +kernel

/-- Source: DL 15/2016 [corpo] art. 6 (vigor 1900-01-01). APL and APSS reorganize within 180 days of entry into force (parameter). -/
def reorganizationDeadline (entry : Date) : Date := entry.addDays 180

/-- Source: DL 46/2016 [corpo] art. 2 (vigor 1900-01-01). Aquaculture titles in transitional waters in force when DL
38/2015 entered into force remain valid until 2023-12-31. -/
def aquacultureTitleValid (aquacultureTransitionalWaters inForceAtDL38Entry : Bool) (d : Date) : Bool :=
  aquacultureTransitionalWaters && inForceAtDL38Entry && decide (d ≤ ⟨2023, 12, 31⟩)

theorem titles_expired_at_snapshot (a b : Bool) : aquacultureTitleValid a b snapshot = false := by
  cases a <;> cases b <;> decide

/-! ## DL 157/2017 -/

inductive GrainSize | round | medium | longA | longB
  deriving DecidableEq, Repr

/-- Source: DL 157/2017 [decreto] art. 2 b) (vigor 1900-01-01). Size class from grain length and width (µm);
`none` when the text gives no class. -/
def grainSize (len wid : Nat) : Option GrainSize :=
  if len ≤ 5200 ∧ len < 2 * wid then some .round
  else if 5200 < len ∧ len ≤ 6000 ∧ len < 3 * wid then some .medium
  else if 6000 < len ∧ 2 * wid < len ∧ len < 3 * wid then some .longA
  else if 6000 < len ∧ 3 * wid ≤ len then some .longB
  else none

/-- Gaps: a short grain with ratio 2, a medium-length grain with ratio > 3, a long grain with ratio exactly 2. -/
theorem size_class_gaps :
    grainSize 5000 2500 = none ∧ grainSize 5600 1800 = none ∧ grainSize 6400 3200 = none := by decide

/-- For long grains (> 6,0 mm) the class is missing exactly when length/width ≤ 2. -/
theorem long_gap_iff (len wid : Nat) (h : 6000 < len) : grainSize len wid = none ↔ len ≤ 2 * wid := by
  unfold grainSize
  constructor
  · intro hn
    by_cases hc : len ≤ 2 * wid
    · exact hc
    · exfalso
      by_cases h3 : 3 * wid ≤ len
      · rw [if_neg (by omega), if_neg (by omega), if_neg (by omega), if_pos ⟨h, h3⟩] at hn; cases hn
      · rw [if_neg (by omega), if_neg (by omega), if_pos ⟨h, by omega, by omega⟩] at hn; cases hn
  · intro hc
    rw [if_neg (by omega), if_neg (by omega), if_neg (by omega), if_neg (by omega)]

/-- Source: DL 157/2017 [decreto] art. 2 a) iv) (vigor 1900-01-01). White rice may keep longitudinal white stripes in at most 10 % of the grains. -/
def whiteRiceStripesOk (stripedGrains totalGrains : Nat) : Bool := decide (10 * stripedGrains ≤ totalGrains)

inductive Piece | whole | despontado | trincaGrada | trincaMedia | trincaMiuda | migalha
  deriving DecidableEq, Repr

/-- Source: DL 157/2017 [decreto] art. 3 a) (vigor 1900-01-01). Piece class from its length `l`, the average whole-grain
length `avg`, whether the whole tip was removed, and whether it passes the 1,4 mm sieve; `none` when no class fits.
a) whole: ≥ 9/10 and at most part of the tip removed; b) despontado: tip wholly removed, ≥ 3/4; c) broken: < 3/4,
then iv) migalha (passes the sieve), i) grada (> 1/2), ii) média (> 1/4), iii) miúda (≤ 1/4, retained). -/
def piece (l avg : Nat) (tipRemoved passesSieve : Bool) : Option Piece :=
  if 9 * avg ≤ 10 * l ∧ !tipRemoved then some .whole
  else if 3 * avg ≤ 4 * l ∧ tipRemoved then some .despontado
  else if 4 * l < 3 * avg then
    some (if passesSieve then .migalha else if avg < 2 * l then .trincaGrada
          else if avg < 4 * l then .trincaMedia else .trincaMiuda)
  else none

/-- An intact or partly-tipped grain of 3/4 to 9/10 of the average length has no class. -/
theorem partial_tip_gap (l avg : Nat) (s : Bool) (h1 : 3 * avg ≤ 4 * l) (h2 : 10 * l < 9 * avg) :
    piece l avg false s = none := by
  unfold piece
  rw [if_neg (by simp; omega), if_neg (by simp), if_neg (by omega)]

/-- Source: DL 157/2017 [decreto] art. 3 h) (vigor 1900-01-01). Surface thresholds: gessado ≥ 3/4 opaque (h), vermelho
≥ 1/4 red (j), escuro > 1/4 dark on parboiled grain (n), manchado spots ≤ 1/2 of the grain (k). Areas in any unit. -/
def gessado (opaqueArea surface : Nat) : Bool := decide (3 * surface ≤ 4 * opaqueArea)
/-- Source: DL 157/2017 [decreto] art. 3 j) (vigor 1900-01-01). Red grain: a quarter or more of the surface red. -/
def vermelho (red surface : Nat) : Bool := decide (surface ≤ 4 * red)
/-- Source: DL 157/2017 [decreto] art. 3 n) (vigor 1900-01-01). Dark (peck) grain: parboiled, more than a quarter dark. -/
def escuro (parboiled : Bool) (dark surface : Nat) : Bool := parboiled && decide (surface < 4 * dark)
/-- Source: DL 157/2017 [decreto] art. 3 k) (vigor 1900-01-01). Spotted grain: dark spots of size at most half the grain, or deep black stripes. -/
def manchado (spotSize grainSize : Nat) (hasSpots deepBlackStripes : Bool) : Bool :=
  (hasSpots && decide (2 * spotSize ≤ grainSize)) || deepBlackStripes

/-- Source: DL 157/2017 [decreto] art. 4 n.º 1 (vigor 1900-01-01). Rice for industry or consumption: whole, sound, dry
(packaged moisture ≤ 14 %, milli-percent), clean, free of parasites and of foreign odours (judgment inputs). -/
def riceFit (whole sound clean freeOfParasites noOdours packaged : Bool) (moisture : Rate) : Bool :=
  whole && sound && clean && freeOfParasites && noOdours && (!packaged || decide (moisture ≤ 14000))

/-- Source: DL 157/2017 [decreto] art. 18 n.º 1 (vigor 1900-01-01). Entry into force: day after publication (2017-12-28). -/
def entry157_2017 : Date := ⟨2017, 12, 29⟩

/-- Source: DL 157/2017 [decreto] art. 16 (vigor 1900-01-01). For one year from entry, rice meeting DL 62/2000 may still be marketed. -/
def oldSpecRiceMarketable (meetsDL62_2000 : Bool) (d : Date) : Bool :=
  meetsDL62_2000 && decide (d ≤ addYears entry157_2017 1)

example : addYears entry157_2017 1 = ⟨2018, 12, 29⟩ := by decide +kernel

/-! ## DL 46/2018 -/

/-- Source: DL 46/2018 [corpo] art. 7 n.º 1 (vigor 2019-06-29). Requests needing the Finance member's appraisal are analysed within 10 days of submission. -/
def analysisDeadline (submitted : Date) : Date := submitted.addDays 10

inductive BudgetRule
  | cabimentacao | alteracoes | transicaoSaldos | encargosPlurianuais
  | fundosManeio | sncAp | prazosPagamento | previsoesMensais | registoFundos
  deriving DecidableEq, Repr

/-- Source: DL 46/2018 [corpo] art. 7 n.º 2 (vigor 2019-06-29). Whether the Funds are exempt from a budget rule.
a) only for financial-asset expenditure financed by EU funds; budget alterations excepted when they reduce the overall
balance, touch financial assets/liabilities or concern descativações/provisional/centralized appropriations; b) always,
except the initial monthly forecast. -/
def exemptFrom (r : BudgetRule) (financialAssetEUFunded alterationExcepted initialForecast : Bool) : Bool :=
  match r with
  | .cabimentacao | .transicaoSaldos | .encargosPlurianuais => financialAssetEUFunded
  | .alteracoes => financialAssetEUFunded && !alterationExcepted
  | .previsoesMensais => !initialForecast
  | .fundosManeio | .sncAp | .prazosPagamento | .registoFundos => true

/-- Source: DL 46/2018 [corpo] art. 7 n.º 3 (vigor 2019-06-29). The managing entity may authorize carrying over own-revenue
balances for the national counterpart only if a), b) and c) all hold. -/
def balanceCarryOverAuthorizable (commitmentAuthorized registeredInDGO appliedAsCounterpart : Bool) : Bool :=
  commitmentAuthorized && registeredInDGO && appliedAsCounterpart

/-! ## DL 65/2019 art. 2 -/

/-- Source: DL 65/2019 [decreto] art. 2 n.º 1 (vigor 1900-01-01). Days counted: 70 % of the standard module (floor). -/
def counted (moduleDays : Nat) : Nat := moduleDays * 70 / 100

/-- Source: DL 65/2019 [decreto] art. 2 n.º 2 (vigor 1900-01-01). Part of the credit reflected at `d`: one third on
1 June 2019, 2020 and 2021. -/
def creditAt (credit : Nat) (d : Date) : Nat :=
  let k := (if decide (Date.mk 2019 6 1 ≤ d) then 1 else 0) + (if decide (Date.mk 2020 6 1 ≤ d) then 1 else 0)
    + (if decide (Date.mk 2021 6 1 ≤ d) then 1 else 0)
  credit * k / 3

/-- Source: DL 65/2019 [decreto] art. 2 n.º 3 (vigor 1900-01-01). Applying `credit` days to a worker with `served` days
in an escalão needing `needed`: (progresses?, days in the resulting escalão); the excess carries to the next escalão. -/
def applyCredit (served needed credit : Nat) : Bool × Nat :=
  if needed ≤ served + credit then (true, served + credit - needed) else (false, served + credit)

/-- No credited day is lost: the carry plus the days used for the progression equal the time held. -/
theorem credit_conserved (s n c : Nat) :
    (applyCredit s n c).2 + (if (applyCredit s n c).1 then n else 0) = s + c := by
  unfold applyCredit; split <;> simp <;> omega

theorem full_credit_by_2021 (c : Nat) (d : Date) (h : (⟨2021, 6, 1⟩ : Date) ≤ d) : creditAt c d = c := by
  have h1 : (⟨2019, 6, 1⟩ : Date) ≤ d := Nat.le_trans (by decide) h
  have h2 : (⟨2020, 6, 1⟩ : Date) ≤ d := Nat.le_trans (by decide) h
  simp [creditAt, h, h1, h2]

end Law.Acts.Varios.P2037
