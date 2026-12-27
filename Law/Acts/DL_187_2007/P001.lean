import Law.Prazos.Auxiliares

/-!
# Regime jurídico das pensões de invalidez e velhice (DL 187/2007) — batch 001

## Formalized
Articles 6, 12, 14, 16, 18, 21-A, 23, 24, 27, 28, 29, 30, 31, 32, 33, 34, 35, 37, 43, 45, 49-A, 59, 61, 62 of the
`decreto` context.

## Modelling choices
* Pension amounts are `Micro := Int`, in units of 10⁻⁶ cent. A reference pay `RR` in cents times an annual rate in
  milli-percent is in units of 10⁻⁵ cent, so it is multiplied by 10. The statute never says how a pension is rounded;
  the exact value is kept, and a division (artigos 28, 33, 43) is a floor division, stated where it occurs.
* The brackets of artigo 32 are written in tenths of a cent (`10 * RR`), so that `1,1 IAS` is `11 * IAS` and no
  division is needed. The IAS is a parameter.
* Facts of judgment or of medical evidence (the prognosis of artigo 14, who exercises which activity) are inputs.
* Tables and formulas that the DB text gives only as "(ver documento original)" (annexes I, II and III, the
  sustainability factor of artigo 35 n.º 3) are parameters: `annexI` is the list of brackets, `monthlyBonusRate`,
  `annexIII` and the factor `fsNum / fsDen` are inputs. Nothing is filled in from memory.
* Calendar years of contributions are given as a list of years (`YearRecord`), months as absolute month numbers
  (`12 * year + month`).

## Readings
* 12 / 29: the days of the years below 120 days are added in the order of the years; when the sum
  reaches 120 one year is counted and the sum starts again from zero, because the days above 120 of
  a year or of a group of years are lost for any other year (n.º 3). The exemption for years before
  1994 (artigo 96 n.º 2) is a flag (`inFormation`) for a guarantee period still in formation at the
  entry into force; it applies only to the guarantee period (artigo 12), not to the rate of
  formation (artigo 29 n.º 4 refers to n.os 2 to 4 only).
* 14 n.º 4: with several simultaneous professions the invalidity is recognised only if the highest paid profession
  meets the one-third condition. Ties are read as "some profession of maximal pay".
* 27 n.º 2: the 75 % / 25 % weighting applies only when the evolution of earnings exceeds the IPC; otherwise the IPC.
  The resulting index is kept as 4 times a milli-percent rate (`revalRateX4`) so that 75 % / 25 % stay integers.
  n.os 6 and 7 are read additively: a negative update is replaced by zero and carried as a debt that is taken off
  the following positive updates.
* 27 n.º 2: the weighting is for the calculation "com base em toda a carreira contributiva". The
  reference pay of `P1` uses the ten best of the last 15 years, so it keeps the IPC of n.º 1
  (`wholeCareer := false`). The other reading takes the mention of artigo 33 to cover `P1` too.
* 27: the DB notes that DL 323/2009, artigo 1, suspended n.os 1 and 2 and set the update for 2010.
  That year is not modelled.
* 28 n.º 3: the "últimos 15 anos da carreira contributiva […] com registo de remunerações" are the
  15 latest years with a record up to the year of the start, and the "inferior a 10" of n.º 4 counts
  all the years with a record. The other reading takes the 15 calendar years that end with the
  start, with or without a record; a career that ended long before then has no reference pay.
* 30 n.º 2 / 32 n.º 1: artigo 30 sets a minimum global rate of 30 %, and artigo 32 n.º 1 writes `P =
  RR x 2 % x N` with no minimum. The minimum is applied in `statutoryP2`: artigo 30 is a general
  rule and `P1` has its own minimum (artigo 34 n.º 3), so otherwise it would have no effect. The
  literal reading of artigo 32 has no minimum; `statutoryP2_above_literal_art32` shows that the two
  differ for fewer than 15 relevant years.
  A consequence: artigos 31 and 32 n.º 2 have no minimum rate, so with 5 relevant years 20 years
  with a record give 30 % of the reference pay and 21 give at most 11,5 %. The minimum pension
  (artigos 44 to 46) narrows the gap, and closes it only when 30 % of the reference pay is not
  above that minimum. Artigo 33 n.º 5 does not close it: it guarantees the result of artigo 32.
* 28: the annual pays handed to the functions are already revalued (artigo 27 is `revalRateX4`,
  `revalStep`, `revalue`), each pay for the calculation where it is used.
* 31: applies only from 21 calendar years with record; `statutoryP2_long_eq_brackets` shows artigo 32 n.º 2 is that
  computation with its own table.
* 33 n.º 5: the guarantee gives the artigo 32 pension (`P2`) when it is higher than the blended pension and higher
  than the minimum pension.
* 37 n.º 3: the months to bonify run from the month of the personal/normal age to the month of the start, both
  included, and not beyond the month of the 70th birthday; only months with effective work count
  (n.º 5). So a start in the month after the age has two months to bonify. The other reading of
  "compreendidos entre" counts only one of the two ends, and gives one.
* 43 n.º 1: the increment is a floor of `total x 2 % / 14`.
* 49-A: the 10 years end on the anniversary of the grant (strictly after is "após o decurso").
* 59: the limit is read as a ceiling on pension (without additional amounts and complements) plus work income.
* 49-A n.º 3: false declarations, and any act or omission that led to the undue grant, are always a
  reason for the revision, also after the 10 years, with effect for the future only
  (`ChangeReason.undulyObtained`, `undulyObtainedRevision`).
* 61 n.º 2 b): the act sets no rule for counting its periods. The assessment is an act of an
  administrative procedure, so its 30 days are working days (Código do Procedimento Administrativo,
  artigo 87). The other reading counts consecutive days.
* 62 n.º 3: the three years include the day of the third anniversary (Código Civil, artigo 279 c)).
  The other reading ends them the day before. The exception of artigo 79 n.º 1 is a flag.

## Findings
* `gap_on_first_of_january_2017` (depends on the reading): artigo 33 n.º 1 covers pensions that
  start "até 31 de Dezembro de 2016" and n.º 2 those that start "após 1 de Janeiro de 2017". If
  "após" excludes the day itself, no rule covers a pension that starts on 2017-01-01. If it means "a
  partir de", there is no gap (`no_gap_if_day_included`). No other paragraph of the article decides.

## Left out
* 28 n.º 5 (conventional values of another act), 35 n.º 3 (formula not in the text), the annexes, 45's gradual
  schedule ("em termos graduais, definidos no presente decreto-lei"), the foreign-regime rules.
-/

namespace Law.Acts.DL_187_2007.P001

open Law
open Law.Prazos (addMonths fimDiasUteis)

/-- Insertion of `a` in a list sorted by `le`. -/
def insertBy {A : Type} (le : A → A → Bool) (a : A) : List A → List A
  | [] => [a]
  | b :: bs => if le a b then a :: b :: bs else b :: insertBy le a bs

/-- Insertion sort, which `decide` can evaluate (`List.mergeSort` is not reducible). -/
def sortBy {A : Type} (le : A → A → Bool) (l : List A) : List A := l.foldr (insertBy le) []

theorem insertBy_length {A : Type} (le : A → A → Bool) (a : A) (l : List A) :
    (insertBy le a l).length = l.length + 1 := by
  induction l with
  | nil => rfl
  | cons b bs ih =>
    unfold insertBy
    split <;> simp [ih]

theorem sortBy_length {A : Type} (le : A → A → Bool) (l : List A) :
    (sortBy le l).length = l.length := by
  induction l with
  | nil => rfl
  | cons a l ih =>
    show (insertBy le a (sortBy le l)).length = _
    rw [insertBy_length, ih, List.length_cons]

/-- Pension amount in units of 10⁻⁶ cent. -/
abbrev Micro := Int

/-- `omega` after unfolding the unit abbreviations (omega does not see through `Cents`, `Rate`, `Micro`). -/
macro "omega!" : tactic => `(tactic| ((try simp only [Cents, Rate, Micro] at *); omega))

/-! ## Artigo 6.º — third-party liability -/

/-- Source: DL 187/2007 [decreto] art. 6 n.º 2 (vigor 1900-01-01). Indemnity for loss of earning capacity, times 3:
the itemised value, or else two thirds of the total indemnity. -/
def lossIndemnityX3 (itemised : Option Cents) (total : Cents) : Cents :=
  match itemised with
  | some l => 3 * l
  | none => 2 * total

/-- Source: DL 187/2007 [decreto] art. 6 n.º 1 (vigor 1900-01-01). Invalidity benefits are payable unless a third party
is liable and the pensions that would have been due have not yet reached the indemnity. -/
def invalidityPayable (thirdPartyLiable : Bool) (cumulativeDue : Cents) (itemised : Option Cents) (total : Cents) : Bool :=
  !thirdPartyLiable || decide (lossIndemnityX3 itemised total ≤ 3 * cumulativeDue)

theorem presumed_loss_le_total (total : Int) (h : 0 ≤ total) :
    lossIndemnityX3 none total ≤ 3 * total := by
  simp [lossIndemnityX3]; omega!

theorem payable_monotone (t : Bool) (c c' : Int) (i : Option Int) (tot : Int) (h : c ≤ c')
    (hp : invalidityPayable t c i tot = true) : invalidityPayable t c' i tot = true := by
  simp [invalidityPayable] at *
  rcases hp with hp | hp
  · exact Or.inl hp
  · exact Or.inr (by omega!)

/-! ## Artigo 12.º — contributive density -/

structure YearRecord where
  year : Nat
  days : Nat
  deriving Repr

/-- A year before 1994 is exempt from density when the guarantee period was still in formation at
the entry into force.
Source: DL 187/2007 [decreto] art. 96 n.º 2 (vigor 1900-01-01), through art. 12 n.º 1 (vigor
2017-10-07). -/
def densityExempt (inFormation : Bool) (year : Nat) : Bool := inFormation && decide (year < 1994)

/-- Source: DL 187/2007 [decreto] art. 12 n.º 1 (vigor 2017-10-07). A calendar year counts on its own when it has at
least 120 days with registered pay (or is exempt and has some pay). -/
def yearQualifies (inFormation : Bool) (r : YearRecord) : Bool :=
  decide (120 ≤ r.days) || (densityExempt inFormation r.year && decide (0 < r.days))

def fullYears (inFormation : Bool) (rs : List YearRecord) : Nat :=
  (rs.filter (yearQualifies inFormation)).length

/-- Source: DL 187/2007 [decreto] art. 12 n.º 2 and n.º 4 (vigor 2017-10-07). Days of the years that
do not count on their own, in the order of the years. -/
def daysToGroup (inFormation : Bool) (rs : List YearRecord) : List Nat :=
  (sortBy (fun a b => decide (a.year ≤ b.year))
    (rs.filter (fun r => !yearQualifies inFormation r))).map (·.days)

/-- Source: DL 187/2007 [decreto] art. 12 n.º 2 and n.º 3 (vigor 2017-10-07). Years given by the
groups: `sum` holds the days still without a year. On reaching 120 it gives one year and goes back
to zero, so the excess is lost. -/
def groupedYears (sum : Nat) : List Nat → Nat
  | [] => 0
  | d :: ds => if 120 ≤ sum + d then 1 + groupedYears 0 ds else groupedYears (sum + d) ds

/-- Source: DL 187/2007 [decreto] art. 12 n.º 1 to n.º 4 (vigor 2017-10-07). Years counted: those
that count on their own plus those given by the groups of the others. -/
def contributiveYears (inFormation : Bool) (rs : List YearRecord) : Nat :=
  fullYears inFormation rs + groupedYears 0 (daysToGroup inFormation rs)

/-- Four years of 100 days give two years, not three: each group of two loses its 80 days in excess.
The order matters: two years of 100 days and two of 20 give two years or one. -/
example :
    contributiveYears false [⟨2010, 100⟩, ⟨2011, 100⟩, ⟨2012, 100⟩, ⟨2013, 100⟩] = 2 ∧
    contributiveYears false [⟨2010, 20⟩, ⟨2011, 100⟩, ⟨2012, 100⟩, ⟨2013, 20⟩] = 2 ∧
    contributiveYears false [⟨2010, 100⟩, ⟨2011, 100⟩, ⟨2012, 20⟩, ⟨2013, 20⟩] = 1 := by
  decide +kernel

theorem groupedYears_le_length (ds : List Nat) (sum : Nat) : groupedYears sum ds ≤ ds.length := by
  induction ds generalizing sum with
  | nil => simp [groupedYears]
  | cons d ds ih =>
    have h0 := ih 0
    have h1 := ih (sum + d)
    simp only [groupedYears, List.length_cons]
    split <;> omega

theorem filter_len (p : YearRecord → Bool) (rs : List YearRecord) :
    (rs.filter p).length + (rs.filter (fun r => !p r)).length = rs.length := by
  induction rs with
  | nil => simp
  | cons a l ih =>
    by_cases h : p a = true <;> simp [List.filter, h] <;> omega!

/-- Density never creates years out of nothing: the years counted are at most the calendar years with a record. -/
theorem contributiveYears_le_length (inf : Bool) (rs : List YearRecord) :
    contributiveYears inf rs ≤ rs.length := by
  have h1 := groupedYears_le_length (daysToGroup inf rs) 0
  have h2 := filter_len (yearQualifies inf) rs
  simp only [daysToGroup, List.length_map, sortBy_length] at h1
  unfold contributiveYears fullYears daysToGroup
  omega

/-! ## Artigo 14.º — relative invalidity -/

structure Profession where
  normalPay : Cents
  maxEarnNow : Cents
  maxEarnWithin3y : Cents
  deriving Repr

/-- Source: DL 187/2007 [decreto] art. 14 n.º 1 and n.º 2 (vigor 1900-01-01). For one profession: the beneficiary cannot
earn more than a third of the normal pay, and the incapacity is permanent (it is presumed that within three years the
capacity to earn more than 50 % of the pay will not be recovered). -/
def relativeInvalidityIn (p : Profession) : Bool :=
  decide (3 * p.maxEarnNow ≤ p.normalPay) && decide (2 * p.maxEarnWithin3y ≤ p.normalPay)

/-- Source: DL 187/2007 [decreto] art. 14 n.º 3 and n.º 4 (vigor 1900-01-01). The list holds the last profession of the
general regime (one element) or the simultaneous professions at the request; invalidity requires the highest paid
profession to meet the condition. -/
def relativeInvalidity (profs : List Profession) : Bool :=
  profs.any (fun p => profs.all (fun q => decide (q.normalPay ≤ p.normalPay)) && relativeInvalidityIn p)

theorem single_profession (p : Profession) : relativeInvalidity [p] = relativeInvalidityIn p := by
  simp [relativeInvalidity]

/-- A lower paid profession can never give the invalidity when the highest paid one does not meet the condition. -/
theorem lower_paid_irrelevant (p q : Profession) (hlt : q.normalPay < p.normalPay)
    (hp : relativeInvalidityIn p = false) : relativeInvalidity [p, q] = false := by
  simp [relativeInvalidity, hp]
  intro h
  omega!

/-! ## Artigo 16.º — guarantee period -/

inductive Invalidity | relative | absolute
  deriving DecidableEq, Repr

/-- Source: DL 187/2007 [decreto] art. 16 n.º 1 and n.º 2 (vigor 1900-01-01). Calendar years required: 5 for relative
invalidity, 3 for absolute invalidity. -/
def guaranteeYears : Invalidity → Nat
  | .relative => 5
  | .absolute => 3

/-- Source: DL 187/2007 [decreto] art. 16 n.º 3 and n.º 4 (vigor 1900-01-01). The guarantee period is met by the years,
or is not required when the 1095 days of equivalence for sickness are exhausted and permanent incapacity is certified,
or when a revision turns the pension into a relative invalidity pension. -/
def guaranteeMet (k : Invalidity) (years : Nat) (sicknessEquivalenceDays : Nat) (certifiedPermanent : Bool)
    (revisedIntoRelative : Bool) : Bool :=
  decide (guaranteeYears k ≤ years)
    || (decide (1095 ≤ sicknessEquivalenceDays) && certifiedPermanent)
    || (revisedIntoRelative && decide (k = .relative))

/-- Without the revision of n.º 4 (which only helps the relative pension), whoever meets the guarantee period for relative
invalidity meets it for absolute invalidity. -/
theorem relative_implies_absolute (y s : Nat) (c : Bool)
    (h : guaranteeMet .relative y s c false = true) : guaranteeMet .absolute y s c false = true := by
  cases c <;> simp [guaranteeMet, guaranteeYears] at * <;> omega!

/-! ## Artigo 18.º — succession of regimes -/

/-- Source: DL 187/2007 [decreto] art. 18 (vigor 1900-01-01). The pension also depends on recognition of the invalidity
for the other activity when, at the request, there has been no registered pay in the general regime for more than 12
uninterrupted months and the person works under a different regime. `recordEnd` is the last day with
registered pay. -/
def otherRegimeCheckRequired (recordEnd request : Date) (worksUnderOtherRegime : Bool) : Bool :=
  decide (addMonths recordEnd 12 < request) && worksUnderOtherRegime

/-- Source: DL 187/2007 [decreto] art. 18 (vigor 1900-01-01). The pension is grantable when the invalidity is recognised
and, if the check of the other activity is required, also recognised for that activity. -/
def pensionGrantable (invalidityRecognised : Bool) (recordEnd request : Date)
    (worksUnderOtherRegime recognisedForOtherActivity : Bool) : Bool :=
  invalidityRecognised && (!otherRegimeCheckRequired recordEnd request worksUnderOtherRegime ||
    recognisedForOtherActivity)

/-! ## Artigos 21-A, 23, 24 — early old-age pension -/

/-- Source: DL 187/2007 [decreto] art. 21-A n.º 1 and n.º 2 (vigor 2021-02-26). Access at 60 with 48 years of relevant
pay, or 46 years when the career started before 17; years of bonified time do not count. -/
def veryLongCareerAccess (age : Nat) (recordedYears bonifiedYears careerStartAge : Nat) : Bool :=
  let yrs := recordedYears - bonifiedYears
  decide (60 ≤ age) && (decide (48 ≤ yrs) || (decide (46 ≤ yrs) && decide (careerStartAge < 17)))

theorem bonified_time_never_helps (age r b b' s : Nat) (h : b ≤ b')
    (hb' : veryLongCareerAccess age r b' s = true) : veryLongCareerAccess age r b s = true := by
  simp [veryLongCareerAccess] at *
  omega!

/-- Source: DL 187/2007 [decreto] art. 23 (vigor 2019-01-01). The age of anticipation set by law for conjunctural
reasons cannot be below 55. -/
def conjuncturalAgeAllowed (lawAge : Nat) : Bool := decide (55 ≤ lawAge)

/-- Source: DL 187/2007 [decreto] art. 24 (vigor 2019-01-01). The age of anticipation set by law for long-term
involuntary unemployment cannot be below 57. -/
def longTermUnemploymentAgeAllowed (lawAge : Nat) : Bool := decide (57 ≤ lawAge)

theorem unemployment_limit_stricter (a : Nat) (h : longTermUnemploymentAgeAllowed a = true) :
    conjuncturalAgeAllowed a = true := by
  simp [longTermUnemploymentAgeAllowed, conjuncturalAgeAllowed] at *; omega!

/-! ## Artigo 27.º — revaluation -/

/-- Source: DL 187/2007 [decreto] art. 27 n.º 1, n.º 2 and n.º 3 (vigor 2021-02-26). Annual update rate, times 4, in
milli-percent: the IPC; for pay from 2002 on, in the calculation with the whole career
(`wholeCareer`) and when earnings grow faster than the IPC, 75 % IPC + 25 % earnings, at most the
IPC plus 0,5 points. -/
def revalRateX4 (wholeCareer post2002 : Bool) (ipc earnings : Rate) : Int :=
  if wholeCareer && post2002 && decide (ipc < earnings) then
    min (3 * ipc + earnings) (4 * (ipc + 500))
  else 4 * ipc

/-- With an IPC of 2 % and earnings of 4 %, the rate is 2,5 % with the whole career and 2 % in the
reference pay of `P1`. -/
example : revalRateX4 true true 2000 4000 = 4 * 2500 ∧
    revalRateX4 false true 2000 4000 = 4 * 2000 := by decide

/-- Whatever the earnings, the index is the IPC plus a quarter of the excess, with at most 0,5 points. -/
theorem reval_excess (ipc earnings : Int) (h : ipc < earnings) :
    revalRateX4 true true ipc earnings = 4 * ipc + min (earnings - ipc) 2000 := by
  simp [revalRateX4, h]; omega!

theorem reval_bounds (w p : Bool) (ipc earnings : Int) :
    4 * ipc ≤ revalRateX4 w p ipc earnings ∧ revalRateX4 w p ipc earnings ≤ 4 * ipc + 2000 := by
  unfold revalRateX4
  cases w <;> cases p <;> simp <;> (try split) <;> omega!

/-- Source: DL 187/2007 [decreto] art. 27 n.º 6 and n.º 7 (vigor 2021-02-26). One year: a negative update is replaced
by zero and carried as a debt; a later positive update is reduced by the debt until it is compensated. Returns the
update applied and the new debt (a number ≤ 0). -/
def revalStep (debt raw : Int) : Int × Int :=
  if raw < 0 then (0, debt + raw)
  else if 0 < raw + debt then (raw + debt, 0)
  else (0, raw + debt)

theorem revalStep_nonneg (d r : Int) : 0 ≤ (revalStep d r).1 := by
  unfold revalStep; split <;> (try split) <;> simp <;> omega!

theorem revalStep_debt (d r : Int) (h : d ≤ 0) : (revalStep d r).2 ≤ 0 := by
  unfold revalStep; split <;> (try split) <;> simp <;> omega!

/-- Nothing is created or lost: the update applied plus the debt left equals the raw update plus the debt carried. -/
theorem revalStep_conserves (d r : Int) : (revalStep d r).1 + (revalStep d r).2 = r + d := by
  unfold revalStep; split <;> (try split) <;> simp <;> omega!

/-- Source: DL 187/2007 [decreto] art. 27 n.º 5 (vigor 2021-02-26). Revalued pay: the annual pay times the product of
the updates of the following years (each as `400000 + x4`, denominator `400000` per year); floor division. -/
def revalue (pay : Cents) (updatesX4 : List Int) : Cents :=
  pay * updatesX4.foldl (fun acc x => acc * (400000 + x)) 1 / (400000 : Int) ^ updatesX4.length

/-! ## Artigo 28.º — reference pay -/

def topSum (k : Nat) (l : List Cents) : Cents := ((sortBy (fun a b => decide (b ≤ a)) l).take k).sum

/-- Source: DL 187/2007 [decreto] art. 28 n.º 1 and n.º 2 (vigor 1900-01-01). `TR / (n x 14)` with the 40 highest
revalued annual pays and `n` at most 40; floor division; zero without records. -/
def refPayWholeCareer (revalued : List Cents) : Cents :=
  let n := min revalued.length 40
  if n = 0 then 0 else topSum 40 revalued / ((n : Int) * 14)

structure AnnualPay where
  year : Nat
  amount : Cents
  deriving Repr

/-- Source: DL 187/2007 [decreto] art. 28 n.º 3 (vigor 1900-01-01). The 15 latest years with a
record up to the year of the start of the pension. -/
def last15WithRecord (startYear : Nat) (rs : List AnnualPay) : List AnnualPay :=
  (sortBy (fun a b => decide (b.year ≤ a.year))
    (rs.filter (fun r => decide (r.year ≤ startYear)))).take 15

/-- Source: DL 187/2007 [decreto] art. 28 n.º 3 and n.º 4 (vigor 1900-01-01). Reference pay for
`P1`: the ten highest annual pays of the last 15 years with a record, divided by 140; with fewer
than 10 years in the whole career, the total divided by 14 times their number. `rs` has one element
per calendar year with a record. -/
def refPayLast15 (startYear : Nat) (rs : List AnnualPay) : Cents :=
  let career := rs.filter (fun r => decide (r.year ≤ startYear))
  let n := career.length
  if n = 0 then 0
  else if n < 10 then (career.map (·.amount)).sum / (14 * (n : Int))
  else topSum 10 ((last15WithRecord startYear rs).map (·.amount)) / 140

/-- A career from 1980 to 2010 with 14 000 € a year and 1 400 € in the last one: a pension from 2024
has a reference pay of 1 000 €. The years without a record until the start do not matter. -/
example :
    let career := (List.range 31).map fun i => ⟨1980 + i, if i = 30 then 140000 else 1400000⟩
    refPayLast15 2024 career = 100000 ∧ refPayLast15 2010 career = 100000 := by
  decide +kernel

/-- The two formulas meet at exactly ten years: no cliff between n.º 3 and n.º 4. -/
theorem formulas_meet_at_ten (t : Int) : t / (14 * ((10 : Nat) : Int)) = t / 140 := by
  simp

/-! ## Artigos 29, 30, 31 — rate of formation -/

/-- Source: DL 187/2007 [decreto] art. 29 n.º 3 and n.º 4 (vigor 1900-01-01). Years relevant for the rate: the density
rules of the guarantee period, without the pre-1994 exemption. -/
def relevantYears (rs : List YearRecord) : Nat := contributiveYears false rs

/-- Source: DL 187/2007 [decreto] art. 29 n.º 2 (vigor 1900-01-01). Global rate (milli-percent) = annual rate times the
relevant years, at most 40. -/
def globalRate (annual : Rate) (n : Nat) : Rate := annual * (min n 40 : Nat)

/-- Source: DL 187/2007 [decreto] art. 29 n.º 1 (vigor 1900-01-01). The annual rate lies between 2,3 % and 2 %. -/
def annualRateInRange (r : Rate) : Bool := decide (2000 ≤ r) && decide (r ≤ 2300)

/-- Source: DL 187/2007 [decreto] art. 30 n.º 1 and n.º 2 (vigor 1900-01-01). For up to 20 years of record the annual
rate is 2 % and the global rate is 2 % times the relevant years, at least 30 %. -/
def shortCareerGlobalRate (relevant : Nat) : Rate := max (2000 * (relevant : Int)) 30000

def shortCareer (registeredYears : Nat) : Bool := decide (registeredYears ≤ 20)

theorem short_floor_binds (n : Nat) : shortCareerGlobalRate n = if n < 15 then 30000 else 2000 * (n : Int) := by
  unfold shortCareerGlobalRate; split <;> omega!

/-- Bracket of the reference pay: width in tenths of a cent (`none`: unbounded) and annual rate in milli-percent. -/
structure Bracket where
  width10 : Option Int
  rate : Rate

/-- Amount per year of the brackets for a reference pay of `rr10` tenths of a cent; units 10⁻⁶ cent. -/
def parcelsAmount (rr10 : Int) : List Bracket → Int
  | [] => 0
  | b :: bs =>
    match b.width10 with
    | none => rr10 * b.rate
    | some w => min rr10 w * b.rate + parcelsAmount (max 0 (rr10 - w)) bs

/-- Source: DL 187/2007 [decreto] art. 31 n.º 1 and n.º 2 (vigor 1900-01-01). Regressive annual rate by parcel of the
reference pay; `annexI` is the table (not in the DB text) as brackets, and each parcel gets the annual rate times the
relevant years, at most 40. It applies only to beneficiaries with 21 or more calendar years with record (`none`
otherwise). -/
def pensionByBrackets (annexI : List Bracket) (rr : Cents) (registeredYears relevant : Nat) : Option Micro :=
  if 21 ≤ registeredYears then some (parcelsAmount (10 * rr) annexI * (min relevant 40 : Nat)) else none

/-! ## Artigo 32.º — statutory pension for those registered from 2002 -/

/-- Source: DL 187/2007 [decreto] art. 32 n.º 2 (vigor 2007-06-01). Amount per year of record, cases a) to e), for 21 or
more years: `1,1 IAS`, `2 IAS`, `4 IAS`, `8 IAS` are `11 ias`, `20 ias`, `40 ias`, `80 ias` in tenths of a cent. -/
def p2Annual (ias rr : Cents) : Int :=
  let r := 10 * rr
  if r ≤ 11 * ias then r * 2300
  else if r ≤ 20 * ias then 11 * ias * 2300 + (r - 11 * ias) * 2250
  else if r ≤ 40 * ias then 11 * ias * 2300 + 9 * ias * 2250 + (r - 20 * ias) * 2200
  else if r ≤ 80 * ias then 11 * ias * 2300 + 9 * ias * 2250 + 20 * ias * 2200 + (r - 40 * ias) * 2100
  else 11 * ias * 2300 + 9 * ias * 2250 + 20 * ias * 2200 + 40 * ias * 2100 + (r - 80 * ias) * 2000

/-- Monthly statutory pension `P`: `RR x 2 % x N` up to 20 years, with the minimum global rate of
30 % of artigo 30, otherwise the case formulas times `N`; `N` at most 40.
Source: DL 187/2007 [decreto] art. 32 n.º 1, n.º 2 and n.º 3 (vigor 2007-06-01); art. 30 n.º 2
(vigor 1900-01-01). -/
def statutoryP2 (ias rr : Cents) (registeredYears relevant : Nat) : Micro :=
  if registeredYears ≤ 20 then 10 * rr * shortCareerGlobalRate (min relevant 40)
  else p2Annual ias rr * (min relevant 40 : Nat)

/-- With 5 relevant years, one more year with a record lowers the pension: 30 % of the reference pay
with 20 years, 11,5 % with 21 (IAS and reference pay of 500 euros). -/
example : statutoryP2 50000 50000 20 5 = 10 * 50000 * 30000 ∧
    statutoryP2 50000 50000 21 5 = 10 * 50000 * 11500 := by decide

def art32Brackets (ias : Cents) : List Bracket :=
  [⟨some (11 * ias), 2300⟩, ⟨some (9 * ias), 2250⟩, ⟨some (20 * ias), 2200⟩, ⟨some (40 * ias), 2100⟩, ⟨none, 2000⟩]

/-- The case formulas of n.º 2 are exactly the marginal brackets 1,1 / 0,9 / 2 / 4 IAS and the rest. -/
theorem p2Annual_eq_brackets (ias rr : Int) (hr : 0 ≤ rr) :
    p2Annual ias rr = parcelsAmount (10 * rr) (art32Brackets ias) := by
  unfold p2Annual art32Brackets
  simp only [parcelsAmount]
  try dsimp only
  repeat' split
  all_goals omega!

/-- For 21 or more years, artigo 32 n.º 2 is the regressive-parcel computation of artigo 31 with the table written in
artigo 32 itself. -/
theorem statutoryP2_long_eq_brackets (ias rr : Int) (reg rel : Nat) (hr : 0 ≤ rr) (h : 21 ≤ reg) :
    pensionByBrackets (art32Brackets ias) rr reg rel = some (statutoryP2 ias rr reg rel) := by
  have h1 : ¬ reg ≤ 20 := by omega
  simp only [pensionByBrackets, statutoryP2, if_pos h, if_neg h1, p2Annual_eq_brackets ias rr hr]

theorem p2Annual_mono (ias rr rr' : Int) (hi : 0 ≤ ias) (h : rr ≤ rr') : p2Annual ias rr ≤ p2Annual ias rr' := by
  unfold p2Annual
  try dsimp only
  repeat' split
  all_goals omega!

theorem p2Annual_bounds (ias rr : Int) (hi : 0 ≤ ias) (hr : 0 ≤ rr) :
    2000 * (10 * rr) ≤ p2Annual ias rr ∧ p2Annual ias rr ≤ 2300 * (10 * rr) := by
  unfold p2Annual
  try dsimp only
  repeat' split
  all_goals omega!

/-- The annual rates of the table of n.º 2 all lie in the range of artigo 29 n.º 1. -/
theorem art32_rates_in_range : (art32Brackets 0).all (fun b => annualRateInRange b.rate) = true := by decide

/-- A statutory pension never exceeds 92 % of the reference pay (40 years at the top rate). -/
theorem statutoryP2_le_92 (ias rr : Int) (a b : Nat) (hi : 0 ≤ ias) (hr : 0 ≤ rr) :
    statutoryP2 ias rr a b ≤ 10 * rr * 92000 := by
  have hm : ((min b 40 : Nat) : Int) ≤ 40 := by omega!
  have h0 : (0 : Int) ≤ ((min b 40 : Nat) : Int) := by omega!
  unfold statutoryP2
  split
  · have hg : shortCareerGlobalRate (min b 40) ≤ 80000 := by unfold shortCareerGlobalRate; omega!
    have : 10 * rr * shortCareerGlobalRate (min b 40) ≤ 10 * rr * 80000 :=
      Int.mul_le_mul_of_nonneg_left hg (by omega!)
    omega!
  · have hb := (p2Annual_bounds ias rr hi hr).2
    have : p2Annual ias rr * ((min b 40 : Nat) : Int) ≤ 2300 * (10 * rr) * 40 :=
      Int.mul_le_mul hb hm h0 (by omega!)
    omega!

/-- With fewer than 15 relevant years, the minimum of artigo 30 gives more than the formula
`RR x 2 % x N` of artigo 32 n.º 1 read alone. -/
theorem statutoryP2_above_literal_art32 (ias rr : Int) (reg n : Nat) (hr : 0 < rr)
    (hreg : reg ≤ 20) (hn : n < 15) : 10 * rr * 2000 * (n : Int) < statutoryP2 ias rr reg n := by
  have hmin : min n 40 = n := by omega
  rw [statutoryP2, if_pos hreg, hmin, short_floor_binds, if_pos hn]
  have hpos : (0 : Int) < 10 * rr * 2000 := by omega!
  have hlt : (n : Int) < 15 := by omega!
  have := Int.mul_lt_mul_of_pos_left hlt hpos
  omega!

/-- Five relevant years, enough for a relative invalidity pension, give 30 % of the reference pay
and not 10 %. -/
example : statutoryP2 50000 100000 5 5 = 10 * 100000 * 30000 := by decide

/-! ## Artigo 33.º — beneficiaries registered until 2001 -/

/-- Source: DL 187/2007 [decreto] art. 33 n.º 1 (vigor 2009-01-01). Pension starts until 31 December 2016. -/
def regimeUntil2016 (start : Date) : Bool := decide (start ≤ ⟨2016, 12, 31⟩)

/-- Source: DL 187/2007 [decreto] art. 33 n.º 2 (vigor 2009-01-01). Pension starts "após 1 de Janeiro de 2017", read
as strictly later than that day. -/
def regimeFrom2017 (start : Date) : Bool := decide ((⟨2017, 1, 1⟩ : Date) < start)

/-- Blended pension from `P1` and `P2` weighted by the relevant years (`C1`, `C2` up to/after 2006;
`C3`, `C4` up to/after 2001), all years counted without the limit of 40. `none` when no paragraph
covers the start date: that is only 1 January 2017, and only because `regimeFrom2017` reads "após"
strictly (see `regimeFrom2017Inclusive`).
Source: DL 187/2007 [decreto] art. 33 n.º 1, n.º 2, n.º 3 and n.º 4 (vigor 2009-01-01). -/
def blendedPension (start : Date) (p1 p2 : Micro) (relevantCalendarYears : List Nat) : Option Micro :=
  let c : Int := relevantCalendarYears.length
  let c1 : Int := (relevantCalendarYears.filter (· ≤ 2006)).length
  let c2 : Int := (relevantCalendarYears.filter (fun y => 2007 ≤ y)).length
  let c3 : Int := (relevantCalendarYears.filter (· ≤ 2001)).length
  let c4 : Int := (relevantCalendarYears.filter (fun y => 2002 ≤ y)).length
  if regimeUntil2016 start then some ((p1 * c1 + p2 * c2) / c)
  else if regimeFrom2017 start then some ((p1 * c3 + p2 * c4) / c)
  else none

/-- Source: DL 187/2007 [decreto] art. 33 n.º 5 (vigor 2009-01-01). The pension of artigo 32 is guaranteed when it is
higher than the blended pension and than the minimum pension. -/
def guaranteedPension (blended p2 minimumPension : Micro) : Micro :=
  if blended < p2 && minimumPension < p2 then p2 else blended

theorem guarantee_never_lower (b p m : Int) : b ≤ guaranteedPension b p m := by
  unfold guaranteedPension; split <;> simp_all <;> omega!

theorem regimeUntil2016_iff (d : Date) : regimeUntil2016 d = true ↔ d.key ≤ 20161231 := by
  simp only [regimeUntil2016, decide_eq_true_eq]
  exact Iff.rfl

theorem regimeFrom2017_iff (d : Date) : regimeFrom2017 d = true ↔ 20170101 < d.key := by
  simp only [regimeFrom2017, decide_eq_true_eq]
  exact Iff.rfl

/-- Source: DL 187/2007 [decreto] art. 33 n.º 2 (vigor 2009-01-01). The other reading of "após 1 de
Janeiro de 2017": from that day on, the day included. -/
def regimeFrom2017Inclusive (start : Date) : Bool := decide ((⟨2017, 1, 1⟩ : Date) ≤ start)

/-- With the day included, every real date has a rule: the finding below disappears. -/
theorem no_gap_if_day_included (d : Date) (hm1 : 1 ≤ d.m) (hm2 : d.m ≤ 12) (hd1 : 1 ≤ d.d)
    (hd2 : d.d ≤ 31) : regimeUntil2016 d = true ∨ regimeFrom2017Inclusive d = true := by
  by_cases h : d.key ≤ 20161231
  · exact Or.inl ((regimeUntil2016_iff d).mpr h)
  · refine Or.inr ?_
    simp only [regimeFrom2017Inclusive, decide_eq_true_eq]
    show 20170101 ≤ d.key
    simp only [Date.key] at h ⊢
    omega

/-- FINDING (depends on the reading): no rule of n.º 1 or n.º 2 covers a pension that starts exactly
on 2017-01-01 (for real dates), reading "após 1 de Janeiro de 2017" as strictly later than that day.
-/
theorem gap_on_first_of_january_2017 (d : Date) (hm1 : 1 ≤ d.m) (hm2 : d.m ≤ 12) (hd1 : 1 ≤ d.d) (hd2 : d.d ≤ 31) :
    (regimeUntil2016 d = false ∧ regimeFrom2017 d = false) ↔ d = ⟨2017, 1, 1⟩ := by
  constructor
  · intro ⟨h1, h2⟩
    have h1' : ¬ d.key ≤ 20161231 := fun h => by rw [← regimeUntil2016_iff] at h; simp [h1] at h
    have h2' : ¬ 20170101 < d.key := fun h => by rw [← regimeFrom2017_iff] at h; simp [h2] at h
    obtain ⟨y, m, dd⟩ := d
    simp only [Date.key] at h1' h2'
    simp only at hm1 hm2 hd1 hd2
    have : y = 2017 ∧ m = 1 ∧ dd = 1 := by omega
    obtain ⟨rfl, rfl, rfl⟩ := this
    rfl
  · intro h
    subst h
    decide

theorem blended_none_iff (d : Date) (p1 p2 : Int) (ys : List Nat) :
    blendedPension d p1 p2 ys = none ↔ (regimeUntil2016 d = false ∧ regimeFrom2017 d = false) := by
  unfold blendedPension
  by_cases h1 : regimeUntil2016 d = true <;> by_cases h2 : regimeFrom2017 d = true <;> simp [h1, h2]

/-! ## Artigo 34.º — `P1` -/

/-- Source: DL 187/2007 [decreto] art. 34 n.º 2 and n.º 3 (vigor 1900-01-01). Global rate of `P1`: 2 % per year with
record, at least 30 % and at most 80 %. -/
def p1GlobalRate (yearsWithRecord : Nat) : Rate := min (max (2000 * (yearsWithRecord : Int)) 30000) 80000

/-- Source: DL 187/2007 [decreto] art. 34 n.º 1 (vigor 1900-01-01). `P1` is the global rate times the reference pay of
artigo 28 n.º 3 (in micro-cents). -/
def p1Micro (rr1 : Cents) (yearsWithRecord : Nat) : Micro := rr1 * p1GlobalRate yearsWithRecord * 10

theorem p1_rate_bounds (y : Nat) : 30000 ≤ p1GlobalRate y ∧ p1GlobalRate y ≤ 80000 := by
  unfold p1GlobalRate; omega!

theorem p1_flat_from_40 (y : Nat) (h : 40 ≤ y) : p1GlobalRate y = 80000 := by
  unfold p1GlobalRate; omega!

/-! ## Artigo 35.º — sustainability factor -/

structure PensionKind where
  invalidity : Bool
  convertedFromInvalidity : Bool
  atOrAbovePersonalOrNormalAge : Bool
  flexibilisation : Bool
  veryLongCareer : Bool

/-- Source: DL 187/2007 [decreto] art. 35 n.º 5 (vigor 2019-01-01). Pensions safeguarded from the factor. -/
def sustainabilityExempt (k : PensionKind) : Bool :=
  k.invalidity || k.convertedFromInvalidity || k.atOrAbovePersonalOrNormalAge || k.flexibilisation || k.veryLongCareer

/-- Source: DL 187/2007 [decreto] art. 35 n.º 1 and n.º 4 (vigor 2019-01-01). The statutory old-age pension is
multiplied by `FS = fsNum / fsDen` of the year of start unless exempt; the formula of n.º 3 is not in the DB text, so
the factor is an input. -/
def pensionWithFactor (stat : Micro) (fsNum fsDen : Nat) (k : PensionKind) : Micro :=
  if sustainabilityExempt k then stat else stat * fsNum / fsDen

theorem factor_reduces (stat : Int) (n d : Nat) (k : PensionKind) (hs : 0 ≤ stat) (hnd : n ≤ d) :
    pensionWithFactor stat n d k ≤ stat := by
  unfold pensionWithFactor
  split
  · exact Int.le_refl _
  · by_cases hd : d = 0
    · have h0 : n = 0 := by omega
      subst hd; subst h0
      simpa using hs
    · apply Int.ediv_le_of_le_mul (by omega)
      exact Int.mul_le_mul_of_nonneg_left (by omega) hs

/-! ## Artigo 37.º — bonified pension -/

/-- Source: DL 187/2007 [decreto] art. 37 n.º 3 and n.º 5 (vigor 2019-01-01). Months to bonify: months with effective
work between the month of the personal/normal age (`reach`) and the month of the start, not beyond the month of the 70th
birthday (`birth + 840`). -/
def bonusMonths (reach start birth : Nat) (worked : Nat → Bool) : Nat :=
  ((List.range (min start (birth + 70 * 12) + 1)).filter (fun m => decide (reach ≤ m) && worked m)).length

/-- Source: DL 187/2007 [decreto] art. 37 n.º 1, n.º 2, n.º 4 and n.º 6 (vigor 2019-01-01). Bonified pension: if the start
is after the personal/normal age and there are at least 15 relevant years, `stat x (1 + y)` with `y` the monthly rate
(annex II, an input, milli-percent) times the months to bonify, at most 92 % of the best reference pay. -/
def bonifiedPension (stat : Micro) (bestRef : Cents) (monthlyRate : Rate) (months : Nat) (relevantYearsCount : Nat)
    (reach start : Nat) : Micro :=
  if reach < start && decide (15 ≤ relevantYearsCount) then
    min (stat * (100000 + monthlyRate * (months : Int)) / 100000) (bestRef * 92000 * 10)
  else stat

theorem bonified_monotone (stat : Int) (b : Int) (r : Int) (m m' : Nat) (y : Nat) (a s : Nat)
    (hs : 0 ≤ stat) (hr : 0 ≤ r) (h : m ≤ m') :
    bonifiedPension stat b r m y a s ≤ bonifiedPension stat b r m' y a s := by
  unfold bonifiedPension
  split
  · have hrm : r * (m : Int) ≤ r * (m' : Int) := Int.mul_le_mul_of_nonneg_left (by omega!) hr
    have hA : stat * (100000 + r * (m : Int)) / 100000 ≤ stat * (100000 + r * (m' : Int)) / 100000 :=
      Int.ediv_le_ediv (by decide) (Int.mul_le_mul_of_nonneg_left (by omega!) hs)
    exact Int.le_min.mpr ⟨Int.le_trans (Int.min_le_left _ _) hA, Int.min_le_right _ _⟩
  · exact Int.le_refl _

/-- With no month to bonify the bonified pension equals the statutory pension when that one is within the 92 % cap. -/
theorem bonified_not_below (stat : Int) (b : Int) (r : Int) (m y a s : Nat)
    (hs : 0 ≤ stat) (hr : 0 ≤ r) (hcap : stat ≤ b * 92000 * 10) :
    stat ≤ bonifiedPension stat b r m y a s := by
  unfold bonifiedPension
  split
  · apply Int.le_min.mpr
    refine ⟨?_, hcap⟩
    have h0 : 0 ≤ r * (m : Int) := Int.mul_nonneg hr (by omega!)
    have h1 : stat * 100000 ≤ stat * (100000 + r * (m : Int)) :=
      Int.mul_le_mul_of_nonneg_left (by omega!) hs
    exact Int.le_ediv_of_mul_le (by decide) h1
  · exact Int.le_refl _

/-! ## Artigo 43.º — increment for activity -/

/-- Source: DL 187/2007 [decreto] art. 43 n.º 1 (vigor 1900-01-01). Monthly increment of 1/14 of 2 % of the total pay
registered, when the person works while receiving relative invalidity and old-age pensions; floor division. -/
def activityIncrement (accumulating : Bool) (totalRegistered : Cents) : Micro :=
  if accumulating then totalRegistered * 2000 * 10 / 14 else 0

/-- Source: DL 187/2007 [decreto] art. 43 n.º 2 (vigor 1900-01-01). The increment for the pay of `year` takes effect on
1 January of the following year. -/
def incrementEffectiveFrom (payYear : Nat) : Date := ⟨payYear + 1, 1, 1⟩

/-! ## Artigo 45.º — minimum absolute invalidity pension -/

/-- Source: DL 187/2007 [decreto] art. 45 n.º 1 and n.º 3 (vigor 1900-01-01). Minimum pension of absolute invalidity
(also when converted to old age): the minimum pension of a 40-year career (input). -/
def minAbsoluteInvalidity (minPension40 : Cents) : Cents := minPension40

/-- Source: DL 187/2007 [decreto] art. 45 n.º 2 (vigor 1900-01-01). For a proportional pension, the minimum is the
fraction (period in the general regime over the guarantee period) of that minimum; floor division.
The guarantee period is positive: with zero the division gives 0. -/
def minProportional (minPension40 : Cents) (periodInGeneralRegime guaranteePeriod : Nat) : Cents :=
  minPension40 * (periodInGeneralRegime : Int) / (guaranteePeriod : Int)

theorem minProportional_le (m : Int) (a g : Nat) (hm : 0 ≤ m) (h : a ≤ g) :
    minProportional m a g ≤ minAbsoluteInvalidity m := by
  unfold minProportional minAbsoluteInvalidity
  by_cases hg : g = 0
  · have : a = 0 := by omega
    subst hg; subst this
    simpa using hm
  · exact Int.ediv_le_of_le_mul (by omega) (Int.mul_le_mul_of_nonneg_left (by omega) hm)

/-! ## Artigo 49-A — consolidation of the career -/

inductive ChangeReason
  | courtJudgment
  | retroactivePrescribedContributions
  /-- False declarations, or procedures, by act or omission, that led to the undue grant (n.º 3). -/
  | undulyObtained
  | other
  deriving DecidableEq, Repr

/-- Source: DL 187/2007 [decreto] art. 49-A n.º 1 and n.º 2 (vigor 2021-02-26). The record is consolidated once more
than 10 years have passed since the grant (for a survivor pension from an active contributor, since the grant of the
survivor pension). -/
def careerConsolidated (grant today : Date) : Bool := decide (addMonths grant 120 < today)

/-- Source: DL 187/2007 [decreto] art. 49-A n.º 1 and n.º 3 (vigor 2021-02-26). After consolidation
the years or pays may change only by a court judgment, by the retroactive payment of prescribed
contributions, or because the pension was unduly obtained, by false declarations or by procedures,
by act or omission. -/
def careerChangeAllowed (grant today : Date) (r : ChangeReason) : Bool :=
  !careerConsolidated grant today || decide (r ≠ .other)

/-- Source: DL 187/2007 [decreto] art. 49-A n.º 3 (vigor 2021-02-26). A pension unduly obtained by
false declarations or procedures is revisable at any time, with effect for the future only. -/
def undulyObtainedRevision (revisionDate effectDate : Date) : Bool :=
  decide (revisionDate ≤ effectDate)

/-- A pension unduly obtained on 1 January 2010 can still be revised in 2026. -/
example : careerChangeAllowed ⟨2010, 1, 1⟩ ⟨2026, 1, 1⟩ .undulyObtained = true ∧
    careerChangeAllowed ⟨2010, 1, 1⟩ ⟨2026, 1, 1⟩ .other = false := by decide

theorem consolidation_blocks_ordinary_change (g t : Date) (h : careerConsolidated g t = true) :
    careerChangeAllowed g t .other = false := by
  simp [careerChangeAllowed, h]

/-! ## Artigo 59.º — accumulation of relative invalidity pension with income -/

/-- Source: DL 187/2007 [decreto] art. 59 n.º 1, n.º 2 and n.º 4 (vigor 1900-01-01). Ceiling: 100 % of the reference pay
(updated by artigo 27) when the income comes from the profession of the invalidity, else the value of annex III (input)
for that pay. -/
def accumulationLimit (sameProfession : Bool) (updatedRefPay : Cents) (annexIII : Cents → Cents) : Cents :=
  if sameProfession then updatedRefPay else annexIII updatedRefPay

/-- Source: DL 187/2007 [decreto] art. 59 n.º 3 (vigor 1900-01-01). Within the limit when the monthly pension, without
additional amounts, social complement or other supplements, plus the income, does not exceed the ceiling. -/
def accumulationWithinLimit (sameProfession : Bool) (updatedRefPay : Cents) (annexIII : Cents → Cents)
    (basePension income : Cents) : Bool :=
  decide (basePension + income ≤ accumulationLimit sameProfession updatedRefPay annexIII)

/-! ## Artigos 61.º and 62.º — accumulation with work -/

/-- Source: DL 187/2007 [decreto] art. 61 n.º 1 and n.º 2 a) (vigor 2021-02-26). An absolute invalidity pension is not
payable for the period in which the person has work income. -/
def absolutePensionPayable (hasWorkIncome : Bool) : Bool := !hasWorkIncome

/-- Source: DL 187/2007 [decreto] art. 61 n.º 2 b) (vigor 2021-02-26). The incapacity is assessed
within 30 working days of the day on which the managing entity learned of the accumulation. -/
def assessmentDeadline (knownOn : Date) : Date := fimDiasUteis knownOn 30

example : assessmentDeadline ⟨2026, 3, 2⟩ = ⟨2026, 4, 14⟩ := by decide +kernel

inductive OldAgeKind | ordinary | convertedFromAbsolute | flexibilisation | veryLongCareer
  deriving DecidableEq, Repr

/-- Source: DL 187/2007 [decreto] art. 62 n.º 1, n.º 2 and n.º 3 (vigor 2019-06-15). Whether work income may be
accumulated: free for an ordinary pension; never for one converted from absolute invalidity; for early pensions
(flexibilisation, very long career) not with the same company or group during three years from access, unless the
exception of artigo 79 n.º 1 applies. -/
def accumulationAllowed (k : OldAgeKind) (sameEmployerOrGroup : Bool) (access day : Date) (exceptionArt79 : Bool) : Bool :=
  match k with
  | .ordinary => true
  | .convertedFromAbsolute => false
  | .flexibilisation | .veryLongCareer =>
    exceptionArt79 || !sameEmployerOrGroup ||
      !(decide (access ≤ day) && decide (day ≤ addMonths access 36))

/-- Source: DL 187/2007 [decreto] art. 62 n.º 4 (vigor 2019-06-15). A forbidden activity means loss of the pension for
the period. -/
def oldAgePensionPayable (k : OldAgeKind) (works : Bool) (sameEmployerOrGroup : Bool) (access day : Date)
    (exceptionArt79 : Bool) : Bool :=
  !works || accumulationAllowed k sameEmployerOrGroup access day exceptionArt79

/-- Source: DL 187/2007 [decreto] art. 62 n.º 5 (vigor 2019-06-15). The employer or service recipient is jointly liable
for the return of the amounts unduly received when it knew of the situation and the violation was of n.º 3. -/
def employerJointlyLiable (k : OldAgeKind) (violatedN3 employerKnew : Bool) : Bool :=
  violatedN3 && employerKnew && (decide (k = .flexibilisation) || decide (k = .veryLongCareer))

theorem converted_never_accumulates (works sameE : Bool) (a d : Date) (e : Bool) (h : works = true) :
    oldAgePensionPayable .convertedFromAbsolute works sameE a d e = false := by
  simp [oldAgePensionPayable, accumulationAllowed, h]

theorem early_free_after_three_years (k : OldAgeKind) (hk : k = .flexibilisation ∨ k = .veryLongCareer)
    (s : Bool) (a d : Date) (e : Bool) (h : addMonths a 36 < d) :
    accumulationAllowed k s a d e = true := by
  have key : ¬ d ≤ addMonths a 36 := Nat.not_le.mpr h
  rcases hk with rfl | rfl <;> simp [accumulationAllowed, key]

/-- The day of the third anniversary is still forbidden. -/
example : [1, 2].map (fun d =>
    accumulationAllowed .flexibilisation true ⟨2023, 5, 1⟩ ⟨2026, 5, d⟩ false) = [false, true] := by
  decide

end Law.Acts.DL_187_2007.P001
