import Law.Common

/-!
# Varios batch 2074: Portaria 324/2017 (medical-board fees), Portaria 153/2017 art. 4 (TMRG information duties),
# Portaria 268/2018 (medical "Formação Geral"), Portaria 14/2019 (collector coin «25 de Abril - 45 anos»),
# Portarias 141/2019 and 136/2020 (bathing season for beach concessions), Portaria 200/2019 art. 2 (RCBE initial
# declaration), Portaria 241-A/2019 (polycarbonate registration certificate pilot), Portaria 284/2019 art. 3,
# Portaria 336/2019 art. 3, Portaria 321/2019 arts. 7 and 9 (legal metrology), Portaria 62/2020 art. 1 (extension of
# the Aveiro commerce collective agreement), Portaria 233/2020 art. 2, Portaria 294-A/2020 art. 3

## Articles formalized
* Portaria 324/2017 art. 1 (four fees, by kind of act and legal regime).
* Portaria 153/2017 art. 4 (who is bound; when the d) duty arises; 24-hour registration deadline; 31 March report).
* Portaria 268/2018 anexo arts. 2 (block durations, 12 months, 2-week public-health strand), 13 (approval condition,
  duration-weighted mean rounded to tenths, 5-business-day communication), 14 (one holiday period per block of at most
  5 business days per month of block), 15 (two further attempts within three years, then a 2-year bar), 18 (revision
  within three years of entry into force).
* Portaria 14/2019 arts. 2 (face value, finishes, proof packaging), 3 (finish-dependent alloy, mass, diameter, edge
  with tolerances), 4 (issue limit and silver-proof cap), 5-A (50 % of the face-value/cost differential).
* Portaria 141/2019 art. 4 and Portaria 136/2020 art. 5 (fallback national bathing season 1 May - 15 October; 2020
  season as the hull of the annex periods).
* Portaria 200/2019 art. 2; Portaria 241-A/2019 arts. 3, 4; Portaria 284/2019 art. 3; Portaria 336/2019 art. 3 n.º 3;
  Portaria 321/2019 anexo arts. 7, 9; Portaria 62/2020 art. 1; Portaria 233/2020 art. 2; Portaria 294-A/2020 art. 3.

Triaged: Portaria 14/2019 art. 1 (organisational authorisation to mint).

## Modelling choices and readings
* Dates: "no prazo de N dias a contar de X" ends on X + N calendar days; months and years are added on the calendar
  with the day clamped (`addMonths`). "Até <data>" is inclusive.
* Dates read from the DB in this session: Portaria 268/2018 published 2018-09-21, art. 4 «entra em vigor no dia útil
  seguinte ao da respetiva publicação» (business-day calendar is an input; with no holiday on Monday 2018-09-24 that
  is the date, `p268_entry_if_monday_free`); Portaria 241-A/2019 art. 7 effects 2019-07-31; Portaria 336/2019
  published 2019-09-26, art. 5 in force the day after; Portaria 284/2019 published 2019-09-02; Portaria 294-A/2020
  published 2020-12-18.
* Portaria 268/2018 art. 13: grades are in hundredths of a valor; the weighted mean uses the art. 2 durations
  (3, 3, 4, 2 months) and is rounded half-up to tenths (the text says only «arredondada às décimas»).
* Art. 15: the three years run from the failure/withdrawal date; the 2-year bar runs from the end of that period.
* Portaria 14/2019 art. 3: mass tolerances are relative (± % of 14 g); the alloy-content
  tolerances («teor de níquel de 25 % com uma tolerância de mais ou menos 1,5 %») are read as
  percentage points. Art. 5-A: a negative differential (cost above face value) gives nothing to
  the Associação.
* Portaria 153/2017 art. 4 d): the two «sempre que» conditions are read cumulatively; "capacidade ... adequada" is an
  input.
* Portaria 233/2020 art. 2 n.º 3 «Sem prejuízo do disposto no n.º 1» is read literally: n.º 1 still decides whether
  an incentive is due, n.º 3 only sets the payment deadline («até 2021» = by 2021-12-31).
* Portaria 336/2019 art. 3 n.º 3 «no prazo de 90 dias» names no start; read from entry into force (2019-09-27).
* Portaria 321/2019 art. 9 n.º 4 «a partir da data da entrada em vigor deste diploma» sits in text amended by
  Portaria 98/2025; the start date is a parameter. Art. 7 quadro 1 is "ver documento original": the special
  periodicities are an input.
* Portaria 241-A/2019 art. 3 n.º 3 (old paper format continues) is read as covering the cases n.º 1 does not.

## Findings
None.

## Notes (not findings)
* Portaria 268/2018 art. 13 n.º 1 «igual ao superior a dez valores» ("ao" for "ou"): slip, read as "≥ 10".
* Portaria 268/2018 art. 18 ends with a stray number «111654372» in the DB text: artefact.
* Portaria 153/2017 art. 4 d) ends with «~»: artefact.
* Portaria 294-A/2020 produces effects from 2020-12-09, nine days before its publication (`p294A_retroactive`).
* Portaria 268/2018 art. 15: a doctor who exhausts both retries early is neither eligible to retry nor yet barred
  until the three-year period ends (`p268_art15_limbo`); the text ties the bar to the end of «o período».
* Portaria 233/2020 art. 2 n.º 3 under the literal reading reaches only contractually assured incentives
  (`p233_n3_only_contractual`).
* Portaria 141/2019 art. 4 and Portaria 136/2020 art. 5 n.º 2 give the same fallback season (`seasons_agree`).

## Left out
Portaria 336/2019 art. 3 n.os 1-2 (competences only); Portaria 268/2018 art. 14 n.º 1 (pointer to the internship
regime); Portaria 14/2019 art. 2 n.º 1 (design description); the content of Portaria 321/2019 quadros 1-3 and
Portaria 136/2020 Anexo I (not in the DB text).
-/

namespace Law.Acts.Varios.P2074
open Law

/-- Calendar month addition, day clamped to the target month. -/
def addMonths (t : Date) (k : Nat) : Date :=
  let total := t.m - 1 + k
  let y := t.y + total / 12
  let m := total % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

def addYears (t : Date) (k : Nat) : Date := addMonths t (12 * k)

/-- Inclusive date window. -/
def within (lo hi d : Date) : Bool := decide (lo ≤ d) && decide (d ≤ hi)

/-! ## Portaria 324/2017 art. 1 -/

inductive IncapacityAct
  | boardNaturalDisease | boardWorkAccident | boardOccupationalDisease | homeCheck
  deriving DecidableEq, Repr

/-- Legal regime under which the incapacity is verified. -/
inductive IncapacityRegime | ltfp | dl503_99
  deriving DecidableEq, Repr

/-- Source: Portaria 324/2017 [corpo] art. 1 (vigor 2025-01-21). Natural disease is verified under the LTFP, work
accidents and occupational diseases under DL 503/99 (home checks are verification of disease, LTFP). -/
def regimeOf : IncapacityAct → IncapacityRegime
  | .boardNaturalDisease => .ltfp
  | .homeCheck => .ltfp
  | .boardWorkAccident => .dl503_99
  | .boardOccupationalDisease => .dl503_99

/-- Source: Portaria 324/2017 [corpo] art. 1 a)-d) (vigor 2025-01-21). Charge borne by the employer, in cents. -/
def incapacityFee : IncapacityAct → Cents
  | .boardNaturalDisease => 4500
  | .boardWorkAccident => 5500
  | .boardOccupationalDisease => 5500
  | .homeCheck => 4500

/-- Source: Portaria 324/2017 [corpo] art. 1 (vigor 2025-01-21). Total charge for a list of acts. -/
def incapacityCharges (acts : List IncapacityAct) : Cents := (acts.map incapacityFee).foldl (· + ·) 0

/-- DL 503/99 boards cost 10 € more than any LTFP act. -/
theorem p324_regime_gap (a b : IncapacityAct) (ha : regimeOf a = .dl503_99) (hb : regimeOf b = .ltfp) :
    incapacityFee a = incapacityFee b + 1000 := by
  cases a <;> cases b <;> simp_all [regimeOf, incapacityFee]

/-! ## Portaria 153/2017 art. 4 -/

/-- Source: Portaria 153/2017 [decreto] art. 4 (vigor 2026-04-02). Bound: SNS establishments, and establishments
contracted by the SNS under agreements/conventions for the same type of care. -/
def p153Bound (snsEstablishment contractedSameCare : Bool) : Bool := snsEstablishment || contractedSameCare

/-- Source: Portaria 153/2017 [decreto] art. 4 d) (vigor 2026-04-02). Duty to inform when SNS capacity is not
adequate and referral elsewhere is possible (cumulative reading). -/
def p153DutyD (capacityAdequate referralPossible : Bool) : Bool := !capacityAdequate && referralPossible

/-- Source: Portaria 153/2017 [decreto] art. 4 e) (vigor 2026-04-02). The acts of a)-d) must be registered within
24 hours of being performed (times in hours). -/
def p153RegisteredInTime (performedAt registeredAt : Nat) : Bool :=
  performedAt ≤ registeredAt && registeredAt ≤ performedAt + 24

/-- Source: Portaria 153/2017 [decreto] art. 4 f) (vigor 2026-04-02). The yearly access report is due by 31 March. -/
def p153ReportDeadline (year : Nat) : Date := ⟨year, 3, 31⟩

def p153ReportOnTime (year : Nat) (published : Date) : Bool := decide (published ≤ p153ReportDeadline year)

/-! ## Portaria 268/2018 (Formação Geral) -/

inductive Block | surgery | primaryCare | internalMedicine | paediatrics
  deriving DecidableEq, Repr

def allBlocks : List Block := [.surgery, .primaryCare, .internalMedicine, .paediatrics]

/-- Source: Portaria 268/2018 [anexo] art. 2 n.º 1 (vigor 2018-12-31). Duration of each training block, in months. -/
def blockMonths : Block → Nat
  | .surgery => 3
  | .primaryCare => 3
  | .internalMedicine => 4
  | .paediatrics => 2

/-- Source: Portaria 268/2018 [anexo] art. 2 n.º 1 (vigor 2018-12-31). Total duration: twelve months. -/
def generalTrainingMonths : Nat := 12

/-- Source: Portaria 268/2018 [anexo] art. 2 n.º 2 (vigor 2018-12-31). Public-health strand of primary care, in weeks. -/
def publicHealthWeeks : Nat := 2

/-- The four blocks add up to the twelve months of n.º 1. -/
theorem p268_blocks_sum : (allBlocks.map blockMonths).foldl (· + ·) 0 = generalTrainingMonths := by decide

/-- Grades per block, in hundredths of a valor (0..2000). -/
structure Grades where
  surgery : Nat
  primaryCare : Nat
  internalMedicine : Nat
  paediatrics : Nat

/-- Source: Portaria 268/2018 [anexo] art. 13 n.º 1 (vigor 1900-01-01). Approved iff ≥ 10 valores in every block and
pass in every mandatory training action. -/
def p268Approved (g : Grades) (allMandatoryActionsPassed : Bool) : Bool :=
  decide (1000 ≤ g.surgery) && decide (1000 ≤ g.primaryCare) && decide (1000 ≤ g.internalMedicine) &&
  decide (1000 ≤ g.paediatrics) && allMandatoryActionsPassed

/-- Source: Portaria 268/2018 [anexo] art. 13 n.º 2 (vigor 1900-01-01). Final grade in tenths of a valor: mean
weighted by block duration, rounded half-up to tenths. Weighted sum is in hundredths×months; /12 gives hundredths. -/
def p268FinalTenths (g : Grades) : Nat :=
  (3 * g.surgery + 3 * g.primaryCare + 4 * g.internalMedicine + 2 * g.paediatrics + 60) / 120

/-- Source: Portaria 268/2018 [anexo] art. 13 n.º 3 (vigor 1900-01-01). The internship direction informs the CRIM
within five business days of completing the last block or mandatory action (business-day calendar is an input). -/
def p268NotifyDeadline (isBD : Date → Bool) (completion : Date) : Date :=
  -- the fifth business day after completion (searching a bounded horizon of 60 days)
  let rec go (d : Date) (left fuel : Nat) : Date :=
    match fuel with
    | 0 => d
    | fuel + 1 =>
      let n := d.addDays 1
      if isBD n then (if left ≤ 1 then n else go n (left - 1) fuel) else go n left fuel
  go completion 5 60

/-- An approved intern always ends with at least 10,0 valores. -/
theorem p268_approved_final_ge_10 (g : Grades) (b : Bool) (h : p268Approved g b = true) :
    100 ≤ p268FinalTenths g := by
  simp [p268Approved] at h
  unfold p268FinalTenths
  omega

/-- With grades at most 20 valores, the final grade is at most 20,0. -/
theorem p268_final_le_20 (g : Grades) (h1 : g.surgery ≤ 2000) (h2 : g.primaryCare ≤ 2000)
    (h3 : g.internalMedicine ≤ 2000) (h4 : g.paediatrics ≤ 2000) : p268FinalTenths g ≤ 200 := by
  unfold p268FinalTenths; omega

/-- Source: Portaria 268/2018 [anexo] art. 14 n.º 2 (vigor 1900-01-01). Holiday cap per block: 5 business days per
month of the block. -/
def p268HolidayCap (b : Block) : Nat := 5 * blockMonths b

/-- Source: Portaria 268/2018 [anexo] art. 14 n.º 2 (vigor 1900-01-01). At most one holiday period per block, within
the cap. `periods` lists the business-day length of each holiday period taken in block `b`. -/
def p268HolidaysOk (b : Block) (periods : List Nat) : Bool :=
  match periods with
  | [] => true
  | [d] => decide (d ≤ p268HolidayCap b)
  | _ => false

/-- Across the whole Formação Geral at most 60 business days of holidays are possible. -/
theorem p268_total_holiday_cap : (allBlocks.map p268HolidayCap).foldl (· + ·) 0 = 60 := by decide

/-- Source: Portaria 268/2018 [anexo] art. 15 n.º 1 (vigor 1900-01-01). After failing or withdrawing, the intern
may retry at most twice more within the three subsequent years. -/
def p268MayRetry (failedOn today : Date) (retriesUsed : Nat) : Bool :=
  decide (retriesUsed < 2) && decide (failedOn < today) && decide (today ≤ addYears failedOn 3)

/-- Source: Portaria 268/2018 [anexo] art. 15 n.º 2 (vigor 1900-01-01). Not concluded within that period: barred from
the Formação Geral for 2 years (counted from the end of the three-year period). -/
def p268Barred (failedOn today : Date) (concluded : Bool) : Bool :=
  !concluded && decide (addYears failedOn 3 < today) && decide (today ≤ addYears failedOn 5)

theorem p268_retry_and_bar_disjoint (f t : Date) (r : Nat) (c : Bool) :
    ¬ (p268MayRetry f t r = true ∧ p268Barred f t c = true) := by
  intro ⟨h1, h2⟩
  simp only [p268MayRetry, p268Barred, Bool.and_eq_true, decide_eq_true_eq] at h1 h2
  have ha : t.key ≤ (addYears f 3).key := h1.2
  have hb : (addYears f 3).key < t.key := h2.1.2
  exact Nat.lt_irrefl _ (Nat.lt_of_lt_of_le hb ha)

/-- Both retries spent early: no retry and no bar until the period ends. -/
theorem p268_art15_limbo :
    p268MayRetry ⟨2020, 1, 10⟩ ⟨2021, 6, 1⟩ 2 = false ∧ p268Barred ⟨2020, 1, 10⟩ ⟨2021, 6, 1⟩ false = false := by
  decide

/-- Source: Portaria 268/2018 [decreto] art. 4 (vigor 1900-01-01). Entry into force: the business day after
publication (2018-09-21); the business-day calendar is an input. -/
def p268EntryIntoForce (isBD : Date → Bool) : Date :=
  let pub : Date := ⟨2018, 9, 21⟩
  if isBD (pub.addDays 1) then pub.addDays 1
  else if isBD (pub.addDays 2) then pub.addDays 2
  else if isBD (pub.addDays 3) then pub.addDays 3
  else if isBD (pub.addDays 4) then pub.addDays 4
  else pub.addDays 5

/-- Weekday-only calendar with an extra holiday set. -/
def weekdayBD (holiday : Date → Bool) (d : Date) : Bool := decide (d.weekday < 5) && !holiday d

theorem p268_entry_if_monday_free (holiday : Date → Bool) (h : holiday ⟨2018, 9, 24⟩ = false) :
    p268EntryIntoForce (weekdayBD holiday) = ⟨2018, 9, 24⟩ := by
  have e1 : (⟨2018, 9, 21⟩ : Date).addDays 1 = ⟨2018, 9, 22⟩ := by decide
  have e2 : (⟨2018, 9, 21⟩ : Date).addDays 2 = ⟨2018, 9, 23⟩ := by decide
  have e3 : (⟨2018, 9, 21⟩ : Date).addDays 3 = ⟨2018, 9, 24⟩ := by decide
  have w1 : Date.weekday ⟨2018, 9, 22⟩ = 5 := by decide
  have w2 : Date.weekday ⟨2018, 9, 23⟩ = 6 := by decide
  have w3 : Date.weekday ⟨2018, 9, 24⟩ = 0 := by decide
  simp [p268EntryIntoForce, weekdayBD, e1, e2, e3, w1, w2, w3, h]

/-- Source: Portaria 268/2018 [anexo] art. 18 (vigor 1900-01-01). The programme must be revised within three years
of entry into force. -/
def p268RevisionDeadline (entry : Date) : Date := addYears entry 3

/-! ## Portaria 14/2019 (collector coin «25 de Abril - 45 anos») -/

inductive Finish | normal | proof
  deriving DecidableEq, Repr

/-- Source: Portaria 14/2019 [corpo] art. 2 n.º 2 (vigor 1900-01-01). Face value: 5 €. -/
def coinFaceValue : Cents := 500

/-- Source: Portaria 14/2019 [corpo] art. 2 n.º 4 (vigor 1900-01-01). Special-finish (proof) coins must be protected
and in their own packaging; normal-finish coins have no such requirement. -/
def packagingOk (f : Finish) (packaged : Bool) : Bool :=
  match f with
  | .proof => packaged
  | .normal => true

/-- Measured characteristics. Content in milli-percent, mass in mg, diameter in mm. -/
structure CoinSample where
  finish : Finish
  silverAlloy : Bool      -- `false`: cupronickel
  content : Nat           -- nickel (normal) / silver (proof) content, milli-percent
  massMg : Nat
  diameterMm : Nat
  milledEdge : Bool

/-- Source: Portaria 14/2019 [corpo] art. 3 a)-b) (vigor 1900-01-01). Normal: cupronickel, Ni 25 % ± 1,5 points,
14 g ± 3 %; proof: silver 92,5 % ± 1 point, 14 g ± 1,5 %; both 30 mm, milled edge. -/
def coinConforms (c : CoinSample) : Bool :=
  decide (c.diameterMm = 30) && c.milledEdge &&
  match c.finish with
  | .normal => !c.silverAlloy && decide (23500 ≤ c.content ∧ c.content ≤ 26500) &&
               decide (13580 ≤ c.massMg ∧ c.massMg ≤ 14420)
  | .proof => c.silverAlloy && decide (91500 ≤ c.content ∧ c.content ≤ 93500) &&
              decide (13790 ≤ c.massMg ∧ c.massMg ≤ 14210)

/-- Source: Portaria 14/2019 [corpo] art. 4 (vigor 1900-01-01). Issue limit in face value. -/
def issueLimit : Cents := 21250000

/-- Source: Portaria 14/2019 [corpo] art. 4 (vigor 1900-01-01). Within the limit, up to 2500 silver proof coins. -/
def issueOk (normalCoins proofCoins : Nat) : Bool :=
  decide ((normalCoins + proofCoins : Int) * coinFaceValue ≤ issueLimit) && decide (proofCoins ≤ 2500)

/-- At most 42 500 coins in total can be struck. -/
theorem issue_max_coins (n p : Nat) (h : issueOk n p = true) : n + p ≤ 42500 := by
  simp [issueOk, coinFaceValue, issueLimit] at h
  omega

/-- Source: Portaria 14/2019 [corpo] art. 5-A (vigor 2019-05-07). Amount for the Associação 25 de Abril, in units of
1/2 cent: 50 % of (face value − production cost) per normal-finish coin actually sold to the public at face value;
nothing when the cost exceeds the face value. -/
def associationShareHalfCents (soldNormalAtFace : Nat) (costPerCoin : Cents) : Int :=
  soldNormalAtFace * max 0 (coinFaceValue - costPerCoin)

/-! ## Bathing season (Portaria 141/2019 art. 4, Portaria 136/2020 art. 5) -/

/-- Source: Portaria 141/2019 [decreto] art. 4 (vigor 1900-01-01). Until the 2020 bathing-waters portaria is
published, for DL 135/2009 art. 5 n.º 9 purposes the national season is 1 May to 15 October. -/
def season2019Fallback (y : Nat) (d : Date) : Bool := within ⟨y, 5, 1⟩ ⟨y, 10, 15⟩ d

/-- Source: Portaria 136/2020 [decreto] art. 5 n.º 2 (vigor 1900-01-01). Until the 2021 portaria: 1 May to 15
October (subject to COVID-19 determinations, an input). -/
def season2020Fallback (overriddenByCovidMeasure : Bool) (y : Nat) (d : Date) : Bool :=
  !overriddenByCovidMeasure && within ⟨y, 5, 1⟩ ⟨y, 10, 15⟩ d

theorem seasons_agree (y : Nat) (d : Date) : season2020Fallback false y d = season2019Fallback y d := by
  simp [season2020Fallback, season2019Fallback]

def minDate (a b : Date) : Date := if a ≤ b then a else b
def maxDate (a b : Date) : Date := if a ≤ b then b else a

/-- Source: Portaria 136/2020 [decreto] art. 5 n.º 1 (vigor 1900-01-01). 2020 national season: from the earliest
start to the latest end of all annex periods (the annex itself is not in the DB text, so the periods are an input). -/
def season2020Hull : List (Date × Date) → Option (Date × Date)
  | [] => none
  | p :: ps => some (ps.foldl (fun acc q => (minDate acc.1 q.1, maxDate acc.2 q.2)) p)

/-! ## Portaria 200/2019 art. 2 (RCBE) -/

/-- Source: Portaria 200/2019 [corpo] art. 2 (vigor 1900-01-01). Deadline of the initial RCBE declaration for entities
existing at entry into force: 31 Oct 2019 if subject to commercial registration, otherwise 30 Nov 2019; `none` for
entities constituted later (outside this article). -/
def rcbeInitialDeadline (existedAtEntry subjectToCommercialRegistry : Bool) : Option Date :=
  if !existedAtEntry then none
  else if subjectToCommercialRegistry then some ⟨2019, 10, 31⟩ else some ⟨2019, 11, 30⟩

/-! ## Portaria 241-A/2019 (registration certificate on polycarbonate card) -/

/-- Source: Portaria 241-A/2019 [decreto] art. 7 (vigor 1900-01-01). Effects from 31 July 2019. -/
def p241AEffects : Date := ⟨2019, 7, 31⟩

inductive CertFormat | card | paper2010
  deriving DecidableEq, Repr

/-- Source: Portaria 241-A/2019 [decreto] art. 3 n.os 1, 3 (vigor 1900-01-01). During the pilot (until 2019-12-31)
the card is issued only for vehicles first registered from 2019-08-01, on any act requiring a certificate; otherwise
the Portaria 165-A/2010 format continues. After the pilot, extension depends on a despacho (input). -/
def certFormat (issuedOn firstRegistration : Date) (extendedByDespacho : Bool) : CertFormat :=
  if issuedOn ≤ ⟨2019, 12, 31⟩ then
    (if decide (p241AEffects ≤ issuedOn) && decide ((⟨2019, 8, 1⟩ : Date) ≤ firstRegistration) then .card
     else .paper2010)
  else if extendedByDespacho then .card else .paper2010

/-- Source: Portaria 241-A/2019 [decreto] art. 4 (vigor 1900-01-01). Evaluation report due within one year of the
production of effects. -/
def p241AReportDeadline : Date := addYears p241AEffects 1

/-! ## Portaria 284/2019 art. 3 -/

/-- Source: Portaria 284/2019 [decreto] art. 3 (vigor 1900-01-01). In force six months after publication
(2019-09-02). -/
def p284EntryIntoForce : Date := addMonths ⟨2019, 9, 2⟩ 6

/-! ## Portaria 336/2019 art. 3 -/

/-- Source: Portaria 336/2019 [decreto] art. 5 (vigor 1900-01-01). In force the day after publication (2019-09-26). -/
def p336EntryIntoForce : Date := Date.addDays ⟨2019, 9, 26⟩ 1

/-- Source: Portaria 336/2019 [decreto] art. 3 n.º 3 (vigor 1900-01-01). DGT publishes the REN delimitation sources,
tools and guides within 90 days (counted from entry into force). -/
def p336DgtDeadline : Date := p336EntryIntoForce.addDays 90

/-! ## Portaria 321/2019 (legal metrology) -/

/-- Source: Portaria 321/2019 [anexo] art. 7 n.º 1 (vigor 2025-03-13). Periodic verification is annual and valid for
one year; water, gas (and volume converters) and active-energy meters follow quadro 1 (`quadro1Years`, an input). -/
def periodicValidUntil (lastVerification : Date) (quadro1Years : Option Nat) : Date :=
  match quadro1Years with
  | none => addYears lastVerification 1
  | some k => addYears lastVerification k

/-- Source: Portaria 321/2019 [anexo] art. 7 n.º 2 (vigor 2025-03-13). Maximum permissible error in periodic
verification: the DL 45/2017 anexo II value, unless quadro 2 gives one (both inputs). -/
def periodicMPE (annexIIMpe : Nat) (quadro2Mpe : Option Nat) : Nat := quadro2Mpe.getD annexIIMpe

/-- Source: Portaria 321/2019 [anexo] art. 9 n.os 1, 5 (vigor 2025-03-13). Legacy instruments (and exhaust gas
analysers) stay in use while in good condition and with errors ≤ the applicable MPE. -/
def legacyMayStay (goodCondition : Bool) (err mpe : Nat) : Bool := goodCondition && decide (err ≤ mpe)

/-- Source: Portaria 321/2019 [anexo] art. 9 n.º 2 (vigor 2025-03-13). Legacy gas meters: sampled periodic
verification within 10 years and all units within 20 years of first verification; errors ≤ twice the class-1,5 MPE. -/
def legacyGasMayStay (goodCondition : Bool) (firstVerif today : Date) (sampled allVerified : Bool)
    (err mpeClass15 : Nat) : Bool :=
  goodCondition && decide (err ≤ 2 * mpeClass15) &&
  (decide (today ≤ addYears firstVerif 10) || sampled) &&
  (decide (today ≤ addYears firstVerif 20) || allVerified)

/-- Source: Portaria 321/2019 [anexo] art. 9 n.º 3 (vigor 2025-03-13). Legacy active-energy meters: periodic
verification within 20 years of first verification; errors ≤ class-A MPE. -/
def legacyElecMayStay (goodCondition : Bool) (firstVerif today : Date) (verified : Bool) (err mpeClassA : Nat) :
    Bool :=
  goodCondition && decide (err ≤ mpeClassA) && (decide (today ≤ addYears firstVerif 20) || verified)

/-- Source: Portaria 321/2019 [anexo] art. 9 n.º 4 (vigor 2025-03-13). First verification of class 2,5 liquid
measuring systems in use must be requested within 180 days of entry into force (a parameter). -/
def liquidSystemsRequestDeadline (entry : Date) : Date := entry.addDays 180

/-- The gas tolerance is a real relaxation: an error between the MPE and twice it passes for legacy gas meters only. -/
theorem gas_relaxation :
    legacyGasMayStay true ⟨2015, 3, 1⟩ ⟨2024, 3, 1⟩ false false 15 10 = true ∧
      legacyMayStay true 15 10 = false := by
  decide +kernel

/-! ## Portaria 62/2020 art. 1 (extension, Aveiro commerce) -/

inductive RetailKind | foodOrMixed | nonFood | other
  deriving DecidableEq, Repr

structure Employer where
  affiliated : Bool          -- member of a signatory employers' association
  inSector : Bool            -- commerce and services covered by the convention
  kind : RetailKind
  contFoodArea : Nat         -- continuous food-retail sales area, m²
  contArea : Nat             -- continuous sales area, m²
  groupFoodArea : Nat        -- national accumulated food-retail area of firm/group, m²
  groupArea : Nat            -- national accumulated sales area of firm/group, m²

/-- Source: Portaria 62/2020 [corpo] art. 1 n.º 2 (vigor 1900-01-01). Non-affiliated firms excluded by size. -/
def extensionExcluded (e : Employer) : Bool :=
  !e.affiliated &&
  match e.kind with
  | .foodOrMixed => decide (2000 ≤ e.contFoodArea) || decide (15000 ≤ e.groupFoodArea)
  | .nonFood => decide (4000 ≤ e.contArea) || decide (25000 ≤ e.groupArea)
  | .other => false

/-- Source: Portaria 62/2020 [corpo] art. 1 n.º 1 (vigor 1900-01-01). Extension in the Aveiro district: a)
non-affiliated employers and their workers in covered categories; b) affiliated employers and their non-unionised
workers in covered categories; n.º 2 exclusions apply. -/
def extensionApplies (inAveiro : Bool) (e : Employer) (workerCovered workerUnionised : Bool) : Bool :=
  inAveiro && e.inSector && workerCovered && !extensionExcluded e &&
  ((!e.affiliated) || (e.affiliated && !workerUnionised))

theorem exclusion_never_hits_affiliated (e : Employer) (h : e.affiliated = true) : extensionExcluded e = false := by
  simp [extensionExcluded, h]

/-! ## Portaria 233/2020 art. 2 -/

/-- Source: Portaria 233/2020 [corpo] art. 2 n.º 1 (vigor 2020-10-03). Investment incentives for 2020 onward are not
due unless contractually assured (Portaria 251/2012 then still applies). -/
def incentiveDue (year : Nat) (contractuallyAssured : Bool) : Bool := decide (year < 2020) || contractuallyAssured

/-- Source: Portaria 233/2020 [corpo] art. 2 n.os 2, 3 (vigor 2020-10-03). Payment deadline: 2019 incentives by end
2020; plants whose eligibility was recognised in 2020 by 2021 (end of year); `none` if not due or not covered. -/
def incentivePaymentDeadline (year : Nat) (contractuallyAssured eligibilityRecognisedIn2020 : Bool) : Option Date :=
  if !incentiveDue year contractuallyAssured then none
  else if eligibilityRecognisedIn2020 then some ⟨2021, 12, 31⟩
  else if year = 2019 then some ⟨2020, 12, 31⟩
  else none

theorem p233_n3_only_contractual (y : Nat) (hy : 2020 ≤ y) :
    incentivePaymentDeadline y false true = none := by
  simp [incentivePaymentDeadline, incentiveDue]; omega

/-! ## Portaria 294-A/2020 art. 3 -/

/-- Source: Portaria 294-A/2020 [corpo] art. 3 (vigor 1900-01-01). Effects from 2020-12-09 to 2021-06-30. -/
def p294AInEffect (d : Date) : Bool := within ⟨2020, 12, 9⟩ ⟨2021, 6, 30⟩ d

theorem p294A_retroactive : p294AInEffect ⟨2020, 12, 9⟩ = true ∧ (⟨2020, 12, 9⟩ : Date) < ⟨2020, 12, 18⟩ := by
  decide +kernel

/-! ## Concrete dates -/

example : p284EntryIntoForce = ⟨2020, 3, 2⟩ := by decide +kernel
example : p336DgtDeadline = ⟨2019, 12, 26⟩ := by decide +kernel
example : p241AReportDeadline = ⟨2020, 7, 31⟩ := by decide +kernel

end Law.Acts.Varios.P2074
