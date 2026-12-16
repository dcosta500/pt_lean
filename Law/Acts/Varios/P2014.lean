import Law.Common

/-!
# Miscellaneous acts, batch Varios_2014

Articles from seven Portarias: Portaria 8-A/2014 (2014 mutual-agreement rescission programme for senior
technicians of the State administration), Portaria 182-B/2014 (professional licences for non-conventional
therapies), Portaria 150/2015 (ERS registration fee, regulatory contribution and inspection fee), Portaria
302-B/2016 (accounts excluded from the CRS reporting), Portaria 215/2016 (support for the storage of fishery
products), Portaria 306/2016 (CAGER) and Portaria 342-A/2017 (support levels after the 2017 fires).

## Articles formalized
* Portaria 8-A/2014 [decreto] art. 2 (eligibility: age < 60, open-ended contract, listed careers; exclusions
  for pending retirement and unpaid leave ≥ 12 months at entry into force; voluntary adhesion), art. 3
  (compensation 1,25 / 1 month per year of service by age at the request), art. 4 (reference pay: base pay plus
  permanent supplements received continuously for two years, net of the Lei 66-B/2012 reductions), art. 9
  (procedure: 10 working days for the minister, INA opinion only after a favourable pronouncement, final
  decision), art. 10 (10 working days to accept in writing, silence = refusal), art. 11 (bar on new public
  engagement: 4 × ⌈compensation / 30 days of base pay⌉ months), art. 13 (request window 2014-01-20 to
  2014-04-30, INA opinion by 2014-06-30, cessation effective 2014-07-31).
* Portaria 182-B/2014 [decreto] art. 2 and art. 6 (contents of the request for a licence / provisional licence,
  criminal record issued less than 3 months before, 30 working days to report changes, insurance before
  practice and proof within 30 working days).
* Portaria 150/2015 [anexo] art. 1 (TR = 900 € + 25 € × NPS within [1 000 €, 50 000 €]; 200 € reduced fee;
  part-time definition; pharmacy exemption), art. 2 (CR = 450 € + 12,50 € × NMPS within [500 €, 25 000 €],
  NMPS = mean of the month-end counts, one contribution per holder, 25 € reduced, due 12 months after the
  obligation arises, enforcement 60 days after notice, pharmacy exemption), art. 5 (inspection fee 350 € /
  500 €, due 10 days after issue, no licence if unpaid, exemption for external entities), art. 6 (60 days
  after the ERS notice for newly recognised activities).
* Portaria 302-B/2016 [corpo] art. 3 (excluded dormant accounts ≤ 1 000 USD; dormancy tests 3 / 6 years;
  loss of dormancy).
* Portaria 215/2016 [corpo] art. 5 (eligible operations, 2020 exception), art. 9 (100 % support rate),
  art. 10 (non-repayable grant; caps: technical costs, 15 % of quantities, 2 % of the 2009-2011 average
  production value; proof deadline 30 April of the following year for 2016-2018), art. 10-A (2020 regime:
  25 % / 20 % of the 2017-2019 average), art. 13 (40 / 60 / 5 / 5 working-day deadlines, rejection for missing
  documents), art. 14 (30 working days to accept, lapse unless justified), art. 16 (annual proof by 30 April,
  stock accounts, upkeep of conditions).
* Portaria 306/2016 [corpo] art. 2 (president's term ≤ 4 years; which representatives are designated by the
  supervising ministers), art. 5 (CAGER running within one month, internal rules within two months).
* Portaria 342-A/2017 [corpo] art. 3 (support slices 100 % / 85 % / 50 % up to 800 000 €, n.º 2 slicing).

## Modelling choices and readings
* Money in cents; percentages kept exact with `Law.scaled` (units of 10⁻⁵ cent); no rounding is stated
  anywhere in the batch, so none is applied.
* "Meses" / "anos" are calendar months / years (`addMonths`, `addYears`, day not normalised); working days are
  Monday–Friday minus a holiday predicate given as input. Where a deadline is "no prazo de N dias" the act is
  timely on the last day.
* Portaria 8-A/2014 art. 2 does not say at which date the age < 60 is measured; it is an input
  (`ageAtCheck`). Art. 3 uses the age at the request (art. 3 n.º 2). Years of service are completed years.
  The entry-into-force date of the Portaria is a parameter (not read here).
* Art. 11: "o quádruplo do número resultante da divisão ... calculado com aproximação por excesso" is read as
  4 × ⌈C / V⌉ (rounding the quotient). The alternative ⌈4C / V⌉ gives fewer months in general
  (`art11_readings_differ`); note, not a finding. The value of 30 days of base pay is an input.
* Portaria 150/2015 art. 2: the NMPS may be fractional; `crTimesK` returns k × CR for k month-end counts so the
  result stays exact. "Profissionais de saúde" (art. 1 n.º 2) is a non-exhaustive list: the count is an input.
* Portaria 150/2015 art. 1 n.º 3 / art. 2 n.º 6: the reduced amounts are fixed amounts, not subject to the
  floor (`reduced_fee_below_floor`).
* Portaria 342-A/2017 art. 3: slices are [0, 5 000], ]5 000, 50 000], ]50 000, 800 000] (n.º 2 fractioning);
  the 1 € gap in "entre (euro) 50 001" is ignored. Alínea b)'s condition "tipologias de intervenção
  específicas" is an input; when it fails the text states no rate for that slice and 0 % is used.
* Portaria 306/2016 art. 2 n.º 3: alíneas d) to g), l), p) and t) to y) are not designated by the supervising
  ministers; encoded as a predicate on the letter index.

## Theorems
* `comp_cliff_at_50`: one day of age past 50 cuts the compensation by 20 % for the same service;
  `comp_younger_fewer_years`: a 49-year-old with 8 years gets more than a 50-year-old with 9.
* `eligible_has_rate`: every worker who meets art. 2 a) at the request date falls in an art. 3 band.
* `art11_readings_differ`, `art11_readingA_ge_B`.
* `cr_half_tr`: CR(n) = TR(n) / 2 for whole-number counts; `cr_subadditive`: grouping establishments under
  one holder never costs more than separate holders; `tr_floor_region`, `tr_cap_region`.
* `reduced_fee_below_floor`.
* `grant10A_ge_grant10`: on the same inputs the 2020 regime (Portaria 215/2016 art. 10-A) never grants less.
* `designated_count`: 13 of the 25 representatives are designated by the supervising ministers.
* `support342_max`, `support342_mono`: the 342-A/2017 support is capped at 418 250 € (qualified) and is
  monotone in the expense.

## Notes (not findings)
* Portaria 8-A/2014 art. 9 n.º 5 and art. 11 cite RCTFP (Lei 59/2008) art. 255 n.º 3 and n.º 5; not read here.
* Portaria 215/2016 art. 10 n.º 2 a) and art. 13 n.º 1 refer to 2014 / 2015 — retained as inputs.
* Portaria 302-B/2016 art. 3 n.º 1 a) is "(Revogado.)".

## Left out
The annex of careers of Portaria 8-A/2014; the Lei 66-B/2012 reductions (an input); the ERS execution procedure;
the despachos of Portaria 199/2015 fixing the minimum eligible expense (342-A/2017 art. 3 n.º 3).
-/

namespace Law.Acts.Varios.P2014

open Law

/-! ### Shared helpers -/

/-- Same day and month, `k` years later. -/
def addYears (t : Date) (k : Nat) : Date := ⟨t.y + k, t.m, t.d⟩

/-- Same day, `k` months later (day not normalised). -/
def addMonths (t : Date) (k : Nat) : Date :=
  let i := t.y * 12 + (t.m - 1) + k
  ⟨i / 12, i % 12 + 1, t.d⟩

/-- Monday–Friday and not a holiday (`weekday` 0 = Monday). -/
def isBusinessDay (hol : Date → Bool) (t : Date) : Bool := t.weekday < 5 && !hol t

/-- The `n`-th working day after `t` (searching at most `fuel` calendar days). -/
def addBusinessDays (hol : Date → Bool) : Nat → Date → Nat → Date
  | 0, t, _ => t
  | fuel + 1, t, n =>
    if n = 0 then t else
    let u := t.addDays 1
    if isBusinessDay hol u then addBusinessDays hol fuel u (n - 1) else addBusinessDays hol fuel u n

/-- Working-day deadline with a generous search bound. -/
def wd (hol : Date → Bool) (t : Date) (n : Nat) : Date := addBusinessDays hol (7 * n + 60) t n

/-- Clamp `x` to `[lo, hi]`. -/
def clamp (lo hi x : Int) : Int := if x < lo then lo else if hi < x then hi else x

/-! ## Portaria 8-A/2014 — rescission programme -/

structure Worker where
  ageAtCheck : Nat            -- age at the date art. 2 is assessed (not stated)
  openEndedContract : Bool    -- contrato de trabalho em funções públicas por tempo indeterminado
  listedCareer : Bool         -- técnico superior or a career/category of the annex
  directOrIndirectState : Bool
  pendingRetirementAtEntry : Bool
  unpaidLeaveMonthsAtEntry : Nat
  expressWill : Bool

/-- Source: Portaria 8-A/2014 [decreto] art. 2 (vigor 1900-01-01). Eligibility for the Programme: the three
cumulative conditions of n.º 1, the exclusions of n.º 2 and n.º 3 (at entry into force), express will (n.º 4). -/
def art2Eligible (w : Worker) : Bool :=
  w.directOrIndirectState && decide (w.ageAtCheck < 60) && w.openEndedContract && w.listedCareer
  && !w.pendingRetirementAtEntry && decide (w.unpaidLeaveMonthsAtEntry < 12) && w.expressWill

/-- Source: Portaria 8-A/2014 [decreto] art. 3 (vigor 1900-01-01). Months of pay per year of service, in
milli-percent of a month, by the age at the request (n.º 2): < 50 → 125 %, 50–59 → 100 %, otherwise none. -/
def art3MonthsPerYear (ageAtRequest : Nat) : Option Rate :=
  if ageAtRequest < 50 then some 125000 else if ageAtRequest ≤ 59 then some 100000 else none

/-- Source: Portaria 8-A/2014 [decreto] art. 4 (vigor 1900-01-01). Monthly reference pay: base pay plus the
permanent supplements received continuously in the last two years (`(amount, permanent, months received)`),
in the month before the agreement takes effect, after deducting the Lei 66-B/2012 reduction (input). -/
def art4ReferencePay (base : Cents) (supplements : List (Cents × Bool × Nat)) (reduction : Cents) : Cents :=
  base + (supplements.filter (fun s => s.2.1 && decide (24 ≤ s.2.2))).foldr (fun s acc => s.1 + acc) 0
    - reduction

/-- Source: Portaria 8-A/2014 [decreto] art. 3 (vigor 1900-01-01). Compensation = band × monthly reference pay
× completed years of service, exact in units of 10⁻⁵ cent; `none` outside the bands. -/
def art3Compensation (ageAtRequest : Nat) (monthly : Cents) (years : Nat) : Option Int :=
  (art3MonthsPerYear ageAtRequest).map (fun r => scaled (monthly * years) r)

theorem eligible_has_rate (a : Nat) (h : a < 60) : (art3MonthsPerYear a).isSome = true := by
  unfold art3MonthsPerYear; split <;> (try split) <;> simp_all <;> omega

/-- The 50th birthday cuts the compensation by a fifth for the same pay and service. -/
theorem comp_cliff_at_50 (m : Cents) (y : Nat) :
    art3Compensation 49 m y = some (m * y * 125000) ∧ art3Compensation 50 m y = some (m * y * 100000) := by
  simp [art3Compensation, art3MonthsPerYear, scaled]

theorem comp_younger_fewer_years (m : Cents) (hm : 0 < m) :
    ∃ a b, art3Compensation 49 m 8 = some a ∧ art3Compensation 50 m 9 = some b ∧ b < a := by
  refine ⟨_, _, rfl, rfl, ?_⟩
  unfold Cents at *; simp only [scaled]; omega

/-- Source: Portaria 8-A/2014 [decreto] art. 9 (vigor 1900-01-01). Deadline for the minister's pronouncement:
10 working days from receipt of the request with the employer's declaration (n.º 4). -/
def art9MinisterDeadline (hol : Date → Bool) (received : Date) : Date := wd hol received 10

/-- Source: Portaria 8-A/2014 [decreto] art. 9 (vigor 1900-01-01). The INA opinion is requested only after a
favourable pronouncement of the minister (n.º 5); the final decision needs that pronouncement and, when
requested, the INA opinion (n.º 6); a positive decision is communicated to the employer (n.º 7). -/
def art9ReadyForDecision (admissible ministerFavourable inaOpinionGiven : Bool) : Bool :=
  admissible && ministerFavourable && inaOpinionGiven

/-- Source: Portaria 8-A/2014 [decreto] art. 10 (vigor 1900-01-01). Acceptance: written acceptance
communicated within 10 working days of notification; otherwise the proposal is deemed refused (n.º 3). -/
def art10Accepted (hol : Date → Bool) (notified : Date) (writtenAcceptance : Option Date) : Bool :=
  match writtenAcceptance with
  | some d => notified ≤ d && d ≤ wd hol notified 10
  | none => false

/-- Source: Portaria 8-A/2014 [decreto] art. 11 (vigor 1900-01-01). Months barred from new public engagement:
four times the compensation divided by 30 days of base pay, rounded up (reading A: round the quotient). -/
def art11BarMonths (compensation value30Days : Nat) : Nat :=
  4 * ((compensation + value30Days - 1) / value30Days)

/-- Reading B of art. 11: round up after multiplying by four. -/
def art11BarMonthsB (compensation value30Days : Nat) : Nat :=
  (4 * compensation + value30Days - 1) / value30Days

theorem art11_readings_differ : art11BarMonths 100 400 = 4 ∧ art11BarMonthsB 100 400 = 1 := by decide

theorem art11_readingA_ge_B (c v : Nat) (hv : 0 < v) : art11BarMonthsB c v ≤ art11BarMonths c v := by
  unfold art11BarMonths art11BarMonthsB
  have h1 := Nat.div_add_mod (c + v - 1) v
  have h2 := Nat.mod_lt (c + v - 1) hv
  generalize (c + v - 1) / v = q at *
  generalize (c + v - 1) % v = r at *
  have hc : c ≤ v * q := by omega
  have he : (4 * q + 1) * v = 4 * (v * q) + v := by
    rw [Nat.add_mul, Nat.one_mul, Nat.mul_assoc, Nat.mul_comm q v]
  apply Nat.le_of_lt_succ
  rw [Nat.div_lt_iff_lt_mul hv, he]
  omega

/-- Source: Portaria 8-A/2014 [decreto] art. 13 (vigor 1900-01-01). Requests are admissible from 2014-01-20
to 2014-04-30 (n.º 1). -/
def art13RequestTimely (d : Date) : Bool := (⟨2014, 1, 20⟩ : Date) ≤ d && d ≤ ⟨2014, 4, 30⟩

/-- Source: Portaria 8-A/2014 [decreto] art. 13 (vigor 1900-01-01). INA opinion due by 2014-06-30 (n.º 2). -/
def art13InaTimely (d : Date) : Bool := d ≤ ⟨2014, 6, 30⟩

/-- Source: Portaria 8-A/2014 [decreto] art. 13 (vigor 1900-01-01). Cessation takes effect on 2014-07-31
(n.º 3). -/
def art13CessationDate : Date := ⟨2014, 7, 31⟩

/-! ## Portaria 182-B/2014 — licences for non-conventional therapies -/

structure LicenceRequest where
  identification : Bool
  criminalRecordIssued : Date
  qualifications : Bool                -- art. 2 n.º 1 c)
  alreadyPractising : Bool             -- art. 6 n.º 1 b) condition
  practiceEvidence : Bool              -- art. 6 n.º 1 b) documents
  cvWithEvidence : Bool                -- art. 6 n.º 1 d)
  submittedViaPlatform : Bool
  submitted : Date

/-- Source: Portaria 182-B/2014 [decreto] art. 2 (vigor 2026-11-02). Complete request for a licence:
identification, criminal record issued less than 3 months before submission, qualifications, via the
ACSS platform (n.º 1–2). -/
def art2Complete (r : LicenceRequest) : Bool :=
  r.identification && decide (r.submitted < addMonths r.criminalRecordIssued 3) && r.qualifications
  && r.submittedViaPlatform

/-- Source: Portaria 182-B/2014 [decreto] art. 6 (vigor 2026-11-02). Complete request for a provisional
licence: identification, practice evidence if already practising, recent criminal record, CV with evidence,
via the platform (n.º 1–2). -/
def art6Complete (r : LicenceRequest) : Bool :=
  r.identification && (!r.alreadyPractising || r.practiceEvidence)
  && decide (r.submitted < addMonths r.criminalRecordIssued 3) && r.cvWithEvidence && r.submittedViaPlatform

/-- Source: Portaria 182-B/2014 [decreto] art. 2 (vigor 2026-11-02). Changes are reported to the ACSS within
30 working days of their occurrence (n.º 3); same rule in art. 6 n.º 3. -/
def art2ChangeReportTimely (hol : Date → Bool) (changed reported : Date) : Bool :=
  changed ≤ reported && reported ≤ wd hol changed 30

/-- Source: Portaria 182-B/2014 [decreto] art. 6 (vigor 2026-11-02). Insurance contracted after the licence
and before practice; proof sent within the following 30 working days (n.º 4; same in art. 2 n.º 4). -/
def art6InsuranceCompliant (hol : Date → Bool) (licence insured practiceStart proofSent : Date) : Bool :=
  licence ≤ insured && insured ≤ practiceStart && insured ≤ proofSent && proofSent ≤ wd hol insured 30

/-! ## Portaria 150/2015 — ERS fees -/

/-- Source: Portaria 150/2015 [anexo] art. 1 (vigor 2023-02-16). TR = 900 € + 25 € × NPS, floor 1 000 €,
cap 50 000 € (n.º 1), in cents. -/
def trFormula (nps : Nat) : Cents := clamp 100000 5000000 (90000 + 2500 * (nps : Int))

/-- Source: Portaria 150/2015 [anexo] art. 1 (vigor 2023-02-16). Part-time: self-employed under 28 hours a
week and either accumulating with other institutions or receiving a pension (n.º 4). -/
def partTime (weeklyHours : Nat) (accumulates pensioner : Bool) : Bool :=
  decide (weeklyHours < 28) && (accumulates || pensioner)

structure Registrant where
  officePharmacy : Bool
  patientAssociation : Bool
  liberalNoCollaborators : Bool
  ownPremises : Bool
  weeklyHours : Nat
  accumulates : Bool
  pensioner : Bool

/-- The reduced-amount condition shared by art. 1 n.º 3 and art. 2 n.º 6. -/
def reducedCase (r : Registrant) : Bool :=
  r.patientAssociation ||
  (r.liberalNoCollaborators && r.ownPremises && partTime r.weeklyHours r.accumulates r.pensioner)

/-- Source: Portaria 150/2015 [anexo] art. 1 (vigor 2023-02-16). Registration fee: office pharmacies exempt
(n.º 7), 200 € for the reduced case (n.º 3), otherwise the formula. -/
def registrationFee (r : Registrant) (nps : Nat) : Cents :=
  if r.officePharmacy then 0 else if reducedCase r then 20000 else trFormula nps

/-- Source: Portaria 150/2015 [anexo] art. 2 (vigor 2023-02-16). CR for a whole-number count:
450 € + 12,50 € × n, floor 500 €, cap 25 000 € (n.º 3). -/
def crFormula (n : Nat) : Cents := clamp 50000 2500000 (45000 + 1250 * (n : Int))

/-- Source: Portaria 150/2015 [anexo] art. 2 (vigor 2023-02-16). k × CR where NMPS is the mean of the k
month-end counts (`counts`, all establishments of the holder added, n.º 5), exact. -/
def crTimesK (counts : List Nat) : Int :=
  let k : Int := counts.length
  let s : Int := (counts.foldr (· + ·) 0 : Nat)
  clamp (50000 * k) (2500000 * k) (45000 * k + 1250 * s)

/-- Source: Portaria 150/2015 [anexo] art. 2 (vigor 2023-02-16). Contribution owed (times k): pharmacies
exempt (n.º 9), 25 € in the reduced case (n.º 6), otherwise the formula. -/
def contributionTimesK (r : Registrant) (counts : List Nat) : Int :=
  if r.officePharmacy then 0 else if reducedCase r then 2500 * counts.length else crTimesK counts

/-- Source: Portaria 150/2015 [anexo] art. 2 (vigor 2023-02-16). Due 12 months after the registration
obligation arises (n.º 7); enforcement possible once 60 days have run from the payment notice (n.º 8). -/
def crDueDate (obligation : Date) : Date := addMonths obligation 12

/-- Source: Portaria 150/2015 [anexo] art. 2 (vigor 2023-02-16). Enforcement (execução fiscal) is open after
the 60 days counted from the notification, if unpaid (n.º 8). -/
def crEnforceable (notified today : Date) (paid : Bool) : Bool := !paid && notified.addDays 60 < today

theorem cr_half_tr (n : Nat) : 2 * crFormula n = trFormula n := by
  unfold crFormula trFormula clamp Cents
  split <;> split <;> (try split) <;> (try split) <;> omega

theorem cr_subadditive (a b : Nat) : crFormula (a + b) ≤ crFormula a + crFormula b := by
  unfold crFormula clamp Cents
  repeat' split
  all_goals omega

theorem tr_floor_region (n : Nat) : trFormula n = 100000 ↔ n ≤ 4 := by
  unfold trFormula clamp Cents; repeat' split
  all_goals omega

theorem tr_cap_region (n : Nat) : trFormula n = 5000000 ↔ 1964 ≤ n := by
  unfold trFormula clamp Cents; repeat' split
  all_goals omega

theorem reduced_fee_below_floor (r : Registrant) (n : Nat) (hp : r.officePharmacy = false)
    (hr : reducedCase r = true) : registrationFee r n < trFormula 0 := by
  simp [registrationFee, hp, hr, trFormula, clamp]

/-- Source: Portaria 150/2015 [anexo] art. 5 (vigor 1900-01-01). Inspection fee: 350 € for the prior
inspection, 500 € for a repeat inspection after serious non-conformities; exempt when external entities are
used (n.º 1, 2, 6). -/
def inspectionFee (repeatAfterSerious externalEntities : Bool) : Cents :=
  if externalEntities then 0 else if repeatAfterSerious then 50000 else 35000

/-- Source: Portaria 150/2015 [anexo] art. 5 (vigor 1900-01-01). Due 10 days after issue (n.º 3); the licence
is not issued if the fee is not paid on time (n.º 5). -/
def inspectionLicenceMayIssue (issued : Date) (paid : Option Date) (exempt : Bool) : Bool :=
  exempt || match paid with
    | some p => p ≤ issued.addDays 10
    | none => false

/-- Source: Portaria 150/2015 [anexo] art. 6 (vigor 1900-01-01). Newly recognised activities: 60 days from
the ERS website notice to comply. -/
def art6Deadline (notice : Date) : Date := notice.addDays 60

/-! ## Portaria 302-B/2016 — excluded dormant accounts -/

structure Account where
  preexisting : Bool
  annuity : Bool
  balanceUsdCents : Nat
  cashValueInsurance : Bool
  yearsSinceHolderOperation : Nat
  yearsSinceHolderContact : Nat
  yearsSinceInstitutionContact : Nat
  dormantUnderSimilarRules : Bool     -- n.º 3
  reactivated : Bool                  -- n.º 4 events

/-- Source: Portaria 302-B/2016 [corpo] art. 3 (vigor 2018-10-20). Dormant account: no holder operation in 3
years, no holder contact in 6 years, or (cash value insurance) no institution contact in 6 years (n.º 2), or
dormant under substantially similar rules (n.º 3); dormancy ends on a reactivation event (n.º 4). -/
def dormant (a : Account) : Bool :=
  !a.reactivated &&
  (decide (3 ≤ a.yearsSinceHolderOperation) || decide (6 ≤ a.yearsSinceHolderContact)
   || (a.cashValueInsurance && decide (6 ≤ a.yearsSinceInstitutionContact)) || a.dormantUnderSimilarRules)

/-- Source: Portaria 302-B/2016 [corpo] art. 3 (vigor 2018-10-20). Excluded account under n.º 1 b):
preexisting, not an annuity, annual balance ≤ 1 000 USD, dormant. -/
def excludedAccount (a : Account) : Bool :=
  a.preexisting && !a.annuity && decide (a.balanceUsdCents ≤ 100000) && dormant a

/-! ## Portaria 215/2016 — storage of fishery products -/

inductive Stabilisation | freezing | salting | drying | marinating | cookingPasteurising | other
  deriving DecidableEq

structure Operation where
  materiallyConcludedAtApplication : Bool
  storage2020 : Bool          -- storage between 2020-03-18 and 2020-12-31
  meetsStandards : Bool
  noBuyerAtTriggerPrice : Bool
  method : Stabilisation
  storageDays : Nat
  reintroducedForConsumption : Bool

/-- Source: Portaria 215/2016 [corpo] art. 5 (vigor 2021-04-07). Eligible operation: not concluded at the
application (except 2020 storage, n.º 2), standards met, no buyer at the trigger price, a listed
stabilisation method, stored at least 5 days and reintroduced for human consumption (n.º 1). -/
def eligibleOperation (o : Operation) : Bool :=
  (!o.materiallyConcludedAtApplication || o.storage2020) && o.meetsStandards && o.noBuyerAtTriggerPrice
  && decide (o.method ≠ .other) && decide (5 ≤ o.storageDays) && o.reintroducedForConsumption

structure SupportInputs where
  eligibleExpense : Cents
  technicalCosts : Cents      -- DGRM annual cap (n.º 3)
  avgProductionValue : Cents  -- reference-period average value marketed at auction
  eligibleQty : Nat
  annualQtyAtAuction : Nat

/-- Source: Portaria 215/2016 [corpo] art. 9 (vigor 1900-01-01). Support rate: 100 % of the eligible
expense, in milli-percent. -/
def supportRate : Rate := 100000

/-- Source: Portaria 215/2016 [corpo] art. 10 (vigor 1900-01-01). Annual grant (×10⁵, exact) under the
ordinary regime: 100 % of the expense, capped by technical costs and 2 % of the 2009-2011 average
production value; `none` if the quantities exceed 15 % of the annual auction quantities (n.º 3–5). -/
def grant10 (s : SupportInputs) : Option Int :=
  if 100 * s.eligibleQty ≤ 15 * s.annualQtyAtAuction then
    some (min (scaled s.eligibleExpense supportRate) (min (s.technicalCosts * 100000) (scaled s.avgProductionValue 2000)))
  else none

/-- Source: Portaria 215/2016 [corpo] art. 10 (vigor 1900-01-01). Proofs for 2016-2018 are due by 30 April
of the year after the one they concern (n.º 2 b)). -/
def proofDeadline (year : Nat) : Date := ⟨year + 1, 4, 30⟩

/-- Source: Portaria 215/2016 [corpo] art. 10-A (vigor 2021-04-07). 2020 regime: same structure with 25 % of
quantities and 20 % of the 2017-2019 average production value (n.º 3–5). -/
def grant10A (s : SupportInputs) : Option Int :=
  if 100 * s.eligibleQty ≤ 25 * s.annualQtyAtAuction then
    some (min (scaled s.eligibleExpense supportRate) (min (s.technicalCosts * 100000) (scaled s.avgProductionValue 20000)))
  else none

theorem grant10A_ge_grant10 (s : SupportInputs) (h : 0 ≤ s.avgProductionValue) (g : Int)
    (hg : grant10 s = some g) : ∃ g', grant10A s = some g' ∧ g ≤ g' := by
  unfold grant10 at hg; unfold grant10A
  split at hg
  · rw [if_pos (by omega)]
    simp only [Option.some.injEq] at hg; subst hg
    refine ⟨_, rfl, ?_⟩
    have h' : (0 : Int) ≤ s.avgProductionValue := h
    simp only [scaled, supportRate]
    omega
  · simp at hg

/-- Source: Portaria 215/2016 [corpo] art. 13 (vigor 1900-01-01). Deadlines from the application: DGRM
opinion to the managing authority within 40 working days, decision within 60 working days; communication to
the applicant and to IFAP within 5 working days of the decision (n.º 3, 7, 8). -/
def art13Deadlines (hol : Date → Bool) (applied decided : Date) : Date × Date × Date :=
  (wd hol applied 40, wd hol applied 60, wd hol decided 5)

/-- Source: Portaria 215/2016 [corpo] art. 13 (vigor 1900-01-01). Missing requested documents or no reply
within the set period is a ground for rejection (n.º 2). -/
def art13RejectionGround (requested answeredInTime : Bool) : Bool := requested && !answeredInTime

/-- Source: Portaria 215/2016 [corpo] art. 14 (vigor 1900-01-01). The approval lapses unless the acceptance
term is submitted within 30 working days of notification, save a justified reason not attributable to the
beneficiary accepted by the managing authority (n.º 2). -/
def art14Lapses (hol : Date → Bool) (notified : Date) (submitted : Option Date) (justifiedAccepted : Bool) :
    Bool :=
  !justifiedAccepted && match submitted with
    | some d => wd hol notified 30 < d
    | none => true

/-- Source: Portaria 215/2016 [corpo] art. 16 (vigor 1900-01-01). Beneficiary obligations: annual proof of
quantities to DGRM by 30 April, stock accounts per product category, upkeep of the grant conditions. -/
def art16Compliant (year : Nat) (proofSent : Option Date) (stockAccounts conditionsKept : Bool) : Bool :=
  (match proofSent with | some d => d ≤ ⟨year, 4, 30⟩ | none => false) && stockAccounts && conditionsKept

/-! ## Portaria 306/2016 — CAGER -/

/-- Source: Portaria 306/2016 [corpo] art. 2 (vigor 1900-01-01). The president's appointment is for at most
four years (n.º 1). -/
def presidentTermLawful (months : Nat) : Bool := decide (months ≤ 48)

/-- Source: Portaria 306/2016 [corpo] art. 2 (vigor 1900-01-01). Representative of alínea `i` (0 = a) …
24 = y) designated by the supervising ministers, except d)–g), l), p), t)–y) (n.º 3). -/
def designatedBySupervisors (i : Fin 25) : Bool :=
  !(3 ≤ i.val && i.val ≤ 6 || i.val = 11 || i.val = 15 || 19 ≤ i.val)

theorem designated_count : (List.finRange 25).countP (fun i => designatedBySupervisors i) = 13 := by decide

/-- Source: Portaria 306/2016 [corpo] art. 5 (vigor 1900-01-01). CAGER running within one month and internal
rules submitted within two months of entry into force (n.º 1–2). -/
def art5Deadlines (entry : Date) : Date × Date := (addMonths entry 1, addMonths entry 2)

/-! ## Portaria 342-A/2017 — support levels -/

/-- Source: Portaria 342-A/2017 [corpo] art. 3 (vigor 2018-02-20). Support (×10⁵ cents) by successive
slices (n.º 2): if a) applies, 100 % up to 5 000 €; 85 % up to 50 000 € (b), when the typology is specific);
50 % from 50 000 € to 800 000 € (c); nothing above 800 000 € (d). -/
def support342 (qualifiesA specificTypology : Bool) (e : Cents) : Int :=
  let e' := max 0 (min e 80000000)
  let s1 := min e' 500000
  let s2 := min e' 5000000 - s1
  let s3 := e' - min e' 5000000
  let r2 : Rate := if specificTypology then 85000 else 0
  (if qualifiesA then scaled s1 100000 else scaled s1 r2) + scaled s2 r2 + scaled s3 50000

theorem support342_max (e : Cents) : support342 true true e ≤ 41825000 * 100000 := by
  unfold support342 scaled; simp only [if_true]
  omega

theorem support342_mono (a t : Bool) (e f : Cents) (h : e ≤ f) : support342 a t e ≤ support342 a t f := by
  unfold Cents at *; unfold support342 scaled
  cases a <;> cases t <;> simp only [if_true, Bool.false_eq_true, if_false] <;> omega

end Law.Acts.Varios.P2014
