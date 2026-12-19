import Law.Common

/-!
# Varios batch 2053: Azores COVID-19 entry tests, Solenerge photovoltaic incentive, Madeira DRPPIL,
# CRAECE, and small national laws (authorisations, deadlines, transitional rules)

## Articles formalized
* DRR 26-A/2020/A art. 2 (negative RT-PCR test within 72 hours before departure, required content of the lab
  document, new test on the sixth day for stays of seven days or more) and art. 3 (exceptions a)-h), with the
  arrival test and isolation duties of e), f), h), the 5 working days of c), the 90-day validity of d), the
  no-SMS rule of n.º 2).
* DRR 7/2021/A art. 2 (CRAECE composition; eligibility of the substitute of the Presidency representative).
* DRR 11/2022/M [anexo5] art. 4 (director: direção superior 1.º grau; delegation and substitution only to
  intermediate posts) and art. 6 (posts: map of its Anexo I, 1 superior 1.º grau and 2 intermediate 1.º grau).
* DRR 17/2022/A art. 5 (100 % of eligible investment up to 1 500 € per kW; limits of DLR 12/2022/A art. 4 n.º 4),
  art. 6 (eligible expenses: new, bought after admissibility, submitted by 2025-08-31 or until the budget runs out,
  net of VAT, market cost adjustment), art. 9 (mandatory documents and rejection, ordering by submission time,
  30-day opinion, 10 working days for the acceptance term, prior hearing), art. 10 (second-phase documents,
  four-month deadline and its extension), art. 11 (30 days to send the receipt; consignment proof), art. 16
  (suspension, repayment grounds, 30 working days to repay, interest, up to 36 monthly instalments, acceleration,
  imputation to interest first).
* Lei 7/1991 art. 2 n.º 1 p) (authorised coima frame 500 000$00 .. 25 000 000$00) and art. 3 (180-day authorisation).
* Lei 12-B/2000 art. único (prohibition of bullfights with killing, exception, coima ceilings 50 000 000$00 /
  80 000 000$00).
* Lei 7/2002 art. 11 (five-member installing committee; 60, 30 and 120-day deadlines).
* Lei 21/2004 art. 2 (120 days after the portaria) and art. 3 (60 days after entry into force).
* Lei 28/2018 art. 3 (30 days after entry into force).
* Lei 48/2019 art. 3 (donor confidentiality: embryos 10 years, gametes 8 years, donations used by 2018-05-07;
  destruction at the end of the periods).
* Lei 48/2020 art. 4 (retroactivity limited to four years), art. 5 (60 days after publication, then 30 days),
  art. 7 (entry into force 30 days after publication).
* Lei 4-C/2021 art. 3 (in force from the day after publication until 2022-12-31).

## Triaged
DRR 13/2015/M art. 6 (map of posts is «ver documento original» in the DB: data-gap).

## Modelling choices and readings
* "N dias após / a contar de" a date: the trigger day is not counted (`Date.addDays t N` is the last day).
  Working days ("dias úteis") skip Saturdays, Sundays and a list of holidays given as a parameter (`addBusinessDays`).
  "N meses" = same day N months later, clamped to the month's last day (`addMonths`).
* Times in DRR 26-A/2020/A are whole hours on a common clock (`Hour := Nat`). The 72 hours are counted back from
  the departure of the trip; a test taken exactly 72 h before still counts.
* DRR 26-A/2020/A art. 2 n.º 4: «ao sexto dia, a contar a data de realização do primeiro teste» is read with the trigger
  day not counted (test date + 6); the other reading (test day = day 1, so + 5) is `sixthDayAlt`, and the two always
  differ by one day.
* Publication dates are taken from the DR header shown in the DB (Lei 48/2019: 2019-07-08; Lei 48/2020: 2020-08-24;
  Lei 4-C/2021: 2021-02-17; Lei 7/1991: 1991-03-15). Lei 7/1991, Lei 21/2004, Lei 28/2018 and Lei 7/2002 give no
  entry-into-force date in the batch text: the trigger is a parameter.
* Lei 48/2019 art. 3 n.º 1: «utilizados até 10 [oito] anos após a entrada em vigor» is inclusive of the anniversary
  day; entry into force is the first day of the month after publication (art. 4, read from the DB): 2019-08-01.
* Lei 48/2020 art. 4: «anos anteriores, até um limite de quatro anos» is read as reference years at most four years
  before the year in which the pension was paid.
* DRR 17/2022/A art. 9 n.º 9 says «30 dias»: calendar days as written (no counting rule of another act is applied).
* DRR 17/2022/A art. 16 n.º 5: interest accrues from the day after the end of the voluntary period until payment; the
  legal rate is a parameter; the day-count convention is not given, so `lateInterestNumerator` is exact money × rate
  × days (to be divided by 100000 × 365 if an actual/365 convention is used).
* Escudo amounts are whole escudos (`Escudos := Nat`).

## Findings
None.

## Notes (not findings)
* DRR 26-A/2020/A art. 3 f) applies exactly when the transit/postponement makes the origin test older than the
  72 hours of art. 2 n.º 2 (`exceptionF_iff_origin_test_stale`): it repairs the expired test instead of overlapping
  the general rule. Health professionals of b) and out-and-back passengers of h) share the 48-hour window, but b)
  carries no arrival test (`b_vs_h_arrival_test`): a distinction the text makes on purpose.
* DRR 17/2022/A art. 5 n.º 1 repeats the 1 500 €/kW cap of DLR 12/2022/A art. 4 n.º 2 (same value, read from the DB).
  N.º 5 lets the managing entity set a collective applicant's power limit; DLR 12/2022/A art. 4 n.º 4 b) caps it at
  60 % of contracted power, which is applied on top (`collectivePowerOk`).
* DRR 17/2022/A art. 9 n.º 5 refers to «o caso previsto no n.º 2», which is itself the rejection rule: harmless.
* Lei 12-B/2000 art. único n.º 3 ceilings are met exactly by the maxima of DL 196/2000 art. 2 n.º 1 (read from the DB,
  defined locally): `dl196_within_ceiling`. DL 196/2000 cites «n.º 1 do artigo 1.º» of a law that has a single
  article: a citation slip in DL 196/2000, outside this batch.
* Lei 7/1991 art. 2 n.º 1 a)-o) and n.os 2-3 allocate competences, define the sense of the authorised decree, refer to
  DL 24/84 and repeal DL 77/84 provisions: no computable content beyond p).
* Lei 4-C/2021 art. 3 has vigor 2022-06-28 in the DB, i.e. the end date 2022-12-31 is a later wording; encoded as in
  the DB.

## Left out
Lists of competences (DRR 11/2022/M anexo5 art. 4 n.os 2-4), the content of declarations (DRR 17/2022/A art. 10
n.º 2 j)), document formats (art. 9 n.º 7), and judgments left to the managing entity (technical revision of power,
market cost adequacy) which are `Bool`/value inputs.
-/

namespace Law.Acts.Varios.P2053
open Law

/-! ## Calendar helpers -/

/-- Same day `k` months later, clamped to the last day of the target month. -/
def addMonths (t : Date) (k : Nat) : Date :=
  let idx := t.m - 1 + k
  let y := t.y + idx / 12
  let m := idx % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-- Same day and month `k` years later (clamped for 29 February). -/
def addYears (t : Date) (k : Nat) : Date :=
  ⟨t.y + k, t.m, min t.d (Date.daysInMonth (t.y + k) t.m)⟩

/-- Monday-Friday and not a listed holiday. -/
def isBusinessDay (hol : List Date) (t : Date) : Bool := t.weekday < 5 && !decide (t ∈ hol)

/-- First business day on or after `t` (searched with fuel; 15 days is far more than any gap). -/
def nextBusinessDay (hol : List Date) (t : Date) : Nat → Date
  | 0 => t
  | f + 1 => if isBusinessDay hol t then t else nextBusinessDay hol (t.addDays 1) f

/-- The `n`-th business day after `t` (`t` itself not counted). -/
def addBusinessDays (hol : List Date) (t : Date) : Nat → Date
  | 0 => t
  | n + 1 => addBusinessDays hol (nextBusinessDay hol (t.addDays 1) 15) n

/-! ## DRR 26-A/2020/A: SARS-CoV-2 tests for travel to the Azores -/

/-- Hours on a common clock. -/
abbrev Hour := Nat

inductive TestMethod | rtPcr | antigen | serological | other
  deriving DecidableEq, Repr

/-- The laboratory document presented before boarding (art. 2 n.os 1-3). -/
structure LabDoc where
  negative : Bool
  method : TestMethod
  testedAt : Hour
  namesPerson : Bool
  namesLab : Bool
  showsDate : Bool
  showsResult : Bool
  mentionsRtPcr : Bool
  deriving Repr

/-- Source: DRR 26-A/2020/A [corpo] art. 2 n.os 2-3 (vigor 1900-01-01). The document is a valid proof: negative
RT-PCR test taken within the 72 hours before departure, stating person, laboratory, date, result and RT-PCR. -/
def labDocValid (doc : LabDoc) (departure : Hour) : Bool :=
  doc.negative && doc.method == .rtPcr && decide (doc.testedAt ≤ departure) &&
  decide (departure - doc.testedAt ≤ 72) &&
  doc.namesPerson && doc.namesLab && doc.showsDate && doc.showsResult && doc.mentionsRtPcr

/-- Source: DRR 26-A/2020/A [corpo] art. 2 n.º 1 (vigor 1900-01-01). The obligation applies to passengers travelling to
the Azores by air or sea coming from zones classified by the WHO as of active community transmission or with active
transmission chains (a classification, given as input). -/
def testObligationApplies (fromTransmissionZone : Bool) : Bool := fromTransmissionZone

/-- Source: DRR 26-A/2020/A [corpo] art. 2 n.º 4 (vigor 1900-01-01). A stay of seven days or more requires a new test,
promoted by the local health authority, on the sixth day counted from the first test (trigger day not counted). `none`
for shorter stays. -/
def sixthDayRetest (firstTest : Date) (stayDays : Nat) : Option Date :=
  if stayDays ≥ 7 then some (firstTest.addDays 6) else none

/-- The other reading of «ao sexto dia» (the test day counts as day 1). -/
def sixthDayAlt (firstTest : Date) (stayDays : Nat) : Option Date :=
  if stayDays ≥ 7 then some (firstTest.addDays 5) else none

theorem sixthDay_readings_differ :
    sixthDayRetest ⟨2020, 11, 28⟩ 7 = some ⟨2020, 12, 4⟩ ∧ sixthDayAlt ⟨2020, 11, 28⟩ 7 = some ⟨2020, 12, 3⟩ := by
  decide

/-- Facts about a passenger relevant to the exceptions of art. 3. -/
structure Passenger where
  age : Nat
  /-- b): health professional on duty for patient transfer or evacuation, with up-to-date periodic screening. -/
  healthProfOnDutyScreened : Bool
  /-- Hours spent outside the Azores (b), h)). -/
  hoursOutside : Nat
  /-- c): medical declaration of anatomical/clinical incompatibility with nasopharyngeal sampling. -/
  medicalIncompatibility : Bool
  /-- c): working days between submission of the declaration to the Regional Health Authority and the trip. -/
  medicalDeclWorkingDaysBefore : Nat
  /-- c): validated by the Regional Health Authority. -/
  medicalDeclValidated : Bool
  /-- d): days since the clinical discharge declaration (none = no declaration). -/
  dischargeDeclAgeDays : Option Nat
  /-- e): declaration of an Azores funeral agency proving the death of a relative. -/
  funeralDecl : Bool
  /-- f): departure abroad or flight cancellation. -/
  abroadOrCancelled : Bool
  /-- f): hours between the origin test and the actual departure to the Azores. -/
  originTestAgeAtDeparture : Option Nat
  /-- g): airline crew not crossing from airside to landside, or leaving on duty without leaving the aircraft. -/
  crewAirside : Bool
  /-- h): resident leaving and returning to the Azores. -/
  outAndBack : Bool
  /-- n.º 2: medium of the exception declaration. -/
  declViaSms : Bool
  deriving Repr

/-- Outcome of the exception check. -/
inductive Exemption
  | none
  /-- Exempt from the pre-boarding test, nothing else. -/
  | exempt
  /-- Exempt, but subject to RT-PCR on arrival and prophylactic isolation until the negative result (max. 24 h). -/
  | exemptArrivalTest
  /-- Exempt (c)), without prejudice to a serological test on arrival. -/
  | exemptSerologicalPossible
  deriving DecidableEq, Repr

/-- Source: DRR 26-A/2020/A [corpo] art. 3 n.os 1-2 (vigor 2020-11-28). Exceptions to the pre-boarding test of art. 2,
in the order of the alíneas; declarations sent by SMS are not accepted (n.º 2) for c), d), e). -/
def exemption (p : Passenger) : Exemption :=
  let declOk := !p.declViaSms
  if p.age ≤ 12 then .exempt                                                         -- a)
  else if p.healthProfOnDutyScreened && p.hoursOutside ≤ 48 then .exempt               -- b)
  else if p.crewAirside then .exempt                                                   -- g)
  else if declOk && p.medicalIncompatibility && p.medicalDeclWorkingDaysBefore ≥ 5 && p.medicalDeclValidated then
    .exemptSerologicalPossible                                                         -- c)
  else if declOk && (match p.dischargeDeclAgeDays with | some d => d ≤ 90 | none => false) then .exempt  -- d)
  else if declOk && p.funeralDecl then .exemptArrivalTest                              -- e)
  else if p.abroadOrCancelled &&
      (match p.originTestAgeAtDeparture with | some h => h > 72 | none => false) then .exemptArrivalTest  -- f)
  else if p.outAndBack && p.hoursOutside ≤ 48 then .exemptArrivalTest                  -- h)
  else .none

/-- Maximum hours of prophylactic isolation awaiting the arrival test result (e), f), h)). -/
def arrivalResultMaxHours : Nat := 24

/-- Source: DRR 26-A/2020/A [corpo] art. 2 n.º 2 (vigor 1900-01-01). Whether a test of the given age (hours before
departure) still satisfies the 72-hour window. -/
def withinWindow (ageHours : Nat) : Bool := ageHours ≤ 72

/-- f) bites exactly when the origin test is no longer within the 72-hour window of art. 2. -/
theorem exceptionF_iff_origin_test_stale (h : Nat) : (h > 72) = (withinWindow h = false) := by
  unfold withinWindow; apply propext; simp

/-- A 40-year-old resident, 30 hours outside, out-and-back, with no other circumstance. -/
def samplePassenger : Passenger :=
  { age := 40, healthProfOnDutyScreened := false, hoursOutside := 30,
    medicalIncompatibility := false, medicalDeclWorkingDaysBefore := 0, medicalDeclValidated := false,
    dischargeDeclAgeDays := none, funeralDecl := false, abroadOrCancelled := false,
    originTestAgeAtDeparture := none, crewAirside := false, outAndBack := true, declViaSms := false }

/-- b) and h) share the 48-hour window but only h) carries the arrival test. -/
theorem b_vs_h_arrival_test :
    exemption samplePassenger = .exemptArrivalTest ∧
    exemption { samplePassenger with healthProfOnDutyScreened := true } = .exempt := by
  decide

/-- The sample passenger, not out-and-back, with a validated medical declaration lodged `wd` working days ahead. -/
def medPassenger (wd : Nat) : Passenger :=
  { samplePassenger with outAndBack := false, medicalIncompatibility := true,
                         medicalDeclWorkingDaysBefore := wd, medicalDeclValidated := true }

/-- A medical declaration lodged only 4 working days ahead does not exempt; 5 does. -/
theorem c_five_working_days :
    exemption (medPassenger 4) = .none ∧ exemption (medPassenger 5) = .exemptSerologicalPossible := by
  decide

/-- Children of 12 or less are always exempt, without arrival test. -/
theorem child_always_exempt (p : Passenger) (h : p.age ≤ 12) : exemption p = .exempt := by
  simp [exemption, h]

/-! ## DRR 7/2021/A art. 2: CRAECE -/

/-- Source: DRR 7/2021/A [corpo] art. 2 n.º 1 (vigor 1900-01-01). Members: one representative of the President's Office,
one per Government department, and the Regional Director for European Affairs and External Cooperation. -/
def craeceMembers (departments : Nat) : Nat := 1 + departments + 1

/-- Who may be designated as substitute of the representative of the President's Office. -/
structure SubstituteProfile where
  directionSuperior1 : Bool
  inMembersCabinet : Bool
  deriving Repr

/-- Source: DRR 7/2021/A [corpo] art. 2 n.º 2 (vigor 1900-01-01). Substitutes are designated together with the
representatives of a) and b); for a), the substitute must hold a direção superior 1.º grau post or belong to the
cabinet of a member of the Regional Government. -/
def substituteOk (forAlineaA designatedTogether : Bool) (s : SubstituteProfile) : Bool :=
  designatedTogether && (!forAlineaA || s.directionSuperior1 || s.inMembersCabinet)

/-! ## DRR 11/2022/M Anexo V (DRPPIL) -/

inductive Post | superior1 | intermediate1 | intermediate2 | other
  deriving DecidableEq, Repr

/-- Source: DRR 11/2022/M [anexo5] art. 6 (vigor 2024-10-22). Number of posts by grade per the annexed map
(DRR 11/2022/M [anexo5] Anexo I: 1 direção superior 1.º grau, 2 direção intermédia 1.º grau). -/
def drppilPosts : Post → Nat
  | .superior1 => 1
  | .intermediate1 => 2
  | _ => 0

/-- Source: DRR 11/2022/M [anexo5] art. 4 n.os 1, 5, 6 (vigor 2024-10-22). The director (superior 1.º grau) may delegate
only to holders of intermediate posts (n.º 5) and is replaced in absences by a designated holder of an intermediate
1.º grau post (n.º 6). -/
def mayDelegateTo (p : Post) : Bool := p == .intermediate1 || p == .intermediate2
def maySubstitute (p : Post) (designated : Bool) : Bool := designated && p == .intermediate1

/-- The map provides intermediate 1.º grau posts, so a substitute under n.º 6 can exist. -/
theorem substitute_post_exists : drppilPosts .intermediate1 > 0 ∧ maySubstitute .intermediate1 true = true := by
  decide

/-! ## DRR 17/2022/A: Solenerge photovoltaic incentive -/

/-- Source: DRR 17/2022/A [decreto] art. 5 n.º 1 (vigor 1900-01-01). Non-refundable subsidy: 100 % of the eligible
investment, up to 1 500 € per kW installed (= 150 cents per W). -/
def incentive (eligibleInvestment : Cents) (installedWatts : Nat) : Cents :=
  min eligibleInvestment (150 * (installedWatts : Int))

theorem incentive_le_cap (i : Cents) (w : Nat) : incentive i w ≤ 150 * (w : Int) := by
  unfold incentive; exact Int.min_le_right _ _

theorem incentive_le_investment (i : Cents) (w : Nat) : incentive i w ≤ i := by
  unfold incentive; exact Int.min_le_left _ _

theorem incentive_mono_power (i : Cents) (w w' : Nat) (h : w ≤ w') : incentive i w ≤ incentive i w' := by
  unfold Cents at *; simp only [incentive, Int.min_def]; split <;> split <;> omega

/-- Source: DLR 12/2022/A [corpo] art. 4 n.º 4 b) (vigor 2025-07-08). Collective persons: power to install not above
60 % of contracted power (applied through DRR 17/2022/A art. 5 n.º 2). -/
def collectiveCapOk (installedW contractedW : Nat) : Bool := 100 * installedW ≤ 60 * contractedW

/-- Source: DLR 12/2022/A [corpo] art. 4 n.º 4 c) (vigor 2025-07-08). Natural persons: at most two delivery points per
tax number per year. -/
def naturalPersonCpeOk (cpesThisYear : Nat) : Bool := cpesThisYear ≤ 2

/-- Source: DRR 17/2022/A [decreto] art. 5 n.os 2, 5 (vigor 1900-01-01). For a collective applicant the managing
entity sets the power limit on proposal; the limit of DLR 12/2022/A art. 4 n.º 4 b) still applies. -/
def collectivePowerOk (installedW entityLimitW contractedW : Nat) : Bool :=
  installedW ≤ entityLimitW && collectiveCapOk installedW contractedW

/-- Source: DRR 17/2022/A [decreto] art. 5 n.º 4 (vigor 1900-01-01). Natural person without electricity supply contract:
eligible power is that of the sizing study, unless revised by the managing entity after technical analysis. -/
def eligiblePowerNoContract (studyW : Nat) (revisedW : Option Nat) : Nat := revisedW.getD studyW

theorem collective_never_above_60pct (i e c : Nat) (h : collectivePowerOk i e c = true) : 100 * i ≤ 60 * c := by
  simp [collectivePowerOk, collectiveCapOk] at h; omega

/-- Source: DRR 17/2022/A [decreto] art. 6 n.º 1 (vigor 1900-01-01). Expense eligibility: new systems bought after the
approval of admissibility, submitted by 2025-08-31 and while the global budget is not exhausted. -/
def expenseEligible (isNew : Bool) (admissibility purchase submission : Date) (budgetExhausted : Bool) : Bool :=
  isNew && decide (admissibility < purchase) && decide (submission ≤ (⟨2025, 8, 31⟩ : Date)) && !budgetExhausted

/-- Source: DRR 17/2022/A [decreto] art. 6 n.os 2-3 (vigor 1900-01-01). Eligible amount: at current prices net of VAT;
only values matching average market costs count; otherwise the managing entity may adjust them to the market value
(`adjust`), or they are not considered. -/
def eligibleAmount (grossWithVat vat marketAvg : Cents) (adjust : Bool) : Cents :=
  let net := grossWithVat - vat
  if net ≤ marketAvg then net else if adjust then marketAvg else 0

theorem eligibleAmount_le_market (g v m : Cents) (a : Bool) (hm : 0 ≤ m) : eligibleAmount g v m a ≤ m := by
  unfold Cents at *; unfold eligibleAmount; dsimp only; split <;> (try split) <;> omega

theorem late_submission_ineligible :
    expenseEligible true ⟨2025, 1, 1⟩ ⟨2025, 2, 1⟩ ⟨2025, 9, 1⟩ false = false ∧
    expenseEligible true ⟨2025, 1, 1⟩ ⟨2025, 2, 1⟩ ⟨2025, 8, 31⟩ false = true := by decide

/-- Documents of art. 9 n.º 6 (true = submitted). -/
structure SubmissionDocs where
  idDocs : Bool              -- a) natural person
  commercialRegistry : Bool  -- b) collective person (with representatives' IDs)
  proforma : Bool            -- c)
  sizingStudy : Bool         -- d)
  techSheetCE : Bool         -- e)
  photosBefore : Bool        -- f)
  ownershipProof : Bool      -- g)
  ownersAuthorisation : Bool -- h) when not sole owner
  contractedPowerProof : Bool -- i) when applicable
  iban : Bool                -- j)
  noCofinancingDecl : Bool   -- k)
  deriving Repr

/-- Source: DRR 17/2022/A [decreto] art. 9 n.os 2, 5, 6 (vigor 2025-07-26). The application is admissible only with all
mandatory documents; a)/b) depend on the applicant type, h) applies when the applicant is not the sole owner, i) when
there is a contracted power. Otherwise it is rejected (a new, complete application may be submitted). -/
def submissionComplete (collective soleOwner hasContract : Bool) (d : SubmissionDocs) : Bool :=
  (if collective then d.commercialRegistry else d.idDocs) &&
  d.proforma && d.sizingStudy && d.techSheetCE && d.photosBefore && d.ownershipProof &&
  (soleOwner || d.ownersAuthorisation) && (!hasContract || d.contractedPowerProof) &&
  d.iban && d.noCofinancingDecl

/-- Source: DRR 17/2022/A [decreto] art. 9 n.º 3 (vigor 2025-07-26). Applications are numbered by order of entry, by
date and time of submission: `a` precedes `b` iff it was submitted earlier (timestamps in minutes). -/
def precedes (submittedA submittedB : Nat) : Bool := submittedA < submittedB

/-- Source: DRR 17/2022/A [decreto] art. 9 n.º 9 (vigor 2025-07-26). Opinion on admissibility and incentive amount
within 30 days of submission. -/
def opinionDeadline (submission : Date) : Date := submission.addDays 30

/-- Source: DRR 17/2022/A [decreto] art. 9 n.º 10 (vigor 2025-07-26). Signed acceptance term (Anexo II natural, III
collective person) within 10 working days of the communication of the opinion. -/
def acceptanceDeadline (hol : List Date) (communication : Date) : Date := addBusinessDays hol communication 10

/-- Source: DRR 17/2022/A [decreto] art. 9 n.º 11 (vigor 2025-07-26). Prior hearing under the CPA when the opinion is
not entirely favourable. -/
def priorHearingDue (entirelyFavourable : Bool) : Bool := !entirelyFavourable

/-- Communication on Monday 2025-07-28: ten working days end on Monday 2025-08-11 (no holidays assumed). -/
example : acceptanceDeadline [] ⟨2025, 7, 28⟩ = ⟨2025, 8, 11⟩ := by decide +kernel

/-- Source: DRR 17/2022/A [decreto] art. 10 n.os 1-4 (vigor 2025-07-26). The second-phase documents (n.º 2) are due within
four months of the request accompanying the admissibility decision; the period may be extended at the applicant's
request on a ground not imputable to him (`extensionMonths`, granted). Missing documents after the deadline make the
application not eligible. -/
def secondPhaseDeadline (request : Date) (extensionMonths : Nat) (notImputable : Bool) : Date :=
  addMonths request (4 + if notImputable then extensionMonths else 0)

def secondPhaseEligible (request delivered : Date) (allDocs : Bool) (ext : Nat) (notImputable : Bool) : Bool :=
  allDocs && decide (delivered ≤ secondPhaseDeadline request ext notImputable)

theorem secondPhase_four_months :
    secondPhaseDeadline ⟨2025, 10, 31⟩ 0 false = ⟨2026, 2, 28⟩ ∧
    secondPhaseEligible ⟨2025, 10, 31⟩ ⟨2026, 3, 1⟩ true 0 false = false ∧
    secondPhaseEligible ⟨2025, 10, 31⟩ ⟨2026, 3, 1⟩ true 1 true = true := by decide

/-- An imputable ground gives no extension, whatever is asked. -/
theorem no_extension_if_imputable (r : Date) (e : Nat) :
    secondPhaseDeadline r e false = secondPhaseDeadline r 0 false := rfl

/-- Source: DRR 17/2022/A [decreto] art. 10 n.os 5-6 (vigor 2025-07-26). Payment follows the communication of
eligibility and the approving order of the Government member; it goes to the beneficiary or, when consigned (DLR
12/2022/A art. 8 n.º 3), to the installer. -/
inductive Payee | beneficiary | installer
  deriving DecidableEq, Repr

def payee (consigned : Bool) : Payee := if consigned then .installer else .beneficiary

def paymentDue (eligibilityCommunicated approvingOrder : Bool) : Bool := eligibilityCommunicated && approvingOrder

/-- Source: DRR 17/2022/A [decreto] art. 11 n.º 1 (vigor 1900-01-01). The beneficiary sends the receipt and proof of
payment within 30 days after receiving the incentive. -/
def receiptDeadline (incentiveReceived : Date) : Date := incentiveReceived.addDays 30

/-- Source: DRR 17/2022/A [decreto] art. 11 n.º 2 (vigor 1900-01-01). With consignment to the installer, proof of bank
transfer of the whole invoiced amount. -/
def consignmentProofOk (invoiced transferred : Cents) : Bool := transferred ≥ invoiced

/-- Grounds for suspension of payment (art. 16 n.º 1). -/
structure SuspensionGrounds where
  taxSocialIrregular : Bool        -- a)
  executionDeficiencies : Bool     -- b)
  lateElements : Bool              -- c)
  lateJustificationAccepted : Bool -- c) proviso
  bankChangeUnannounced : Bool     -- d)
  criminalInvestigation : Bool     -- e)
  deriving Repr

/-- Source: DRR 17/2022/A [decreto] art. 16 n.º 1 (vigor 1900-01-01). Payment may be suspended on any ground a)-e);
for c) unless the beneficiary's justification is accepted. -/
def maySuspend (g : SuspensionGrounds) : Bool :=
  g.taxSocialIrregular || g.executionDeficiencies || (g.lateElements && !g.lateJustificationAccepted) ||
  g.bankChangeUnannounced || g.criminalInvestigation

/-- Source: DRR 17/2022/A [decreto] art. 16 n.º 5 (vigor 1900-01-01). Voluntary repayment within 30 working days of
receipt of the notification. -/
def repaymentDeadline (hol : List Date) (notified : Date) : Date := addBusinessDays hol notified 30

/-- Source: DRR 17/2022/A [decreto] art. 16 n.º 5 (vigor 1900-01-01). Late interest at the legal rate (`legalRate`,
milli-percent per year) from the end of the voluntary period until full repayment; exact numerator
`debt × rate × days of delay`. -/
def lateInterestNumerator (hol : List Date) (debt : Cents) (legalRate : Rate) (notified paid : Date) : Int :=
  debt * legalRate * ((paid.toDays : Int) - (repaymentDeadline hol notified).toDays).toNat

/-- Source: DRR 17/2022/A [decreto] art. 16 n.º 7 a), c) (vigor 1900-01-01). Instalments: on reasoned request, at most 36
monthly instalments; failing one instalment makes all the remaining ones due. -/
def instalmentPlanOk (requested : Bool) (n : Nat) : Bool := requested && 1 ≤ n && n ≤ 36

def remainingDueNow (missedOne : Bool) (remaining : Nat) : Nat := if missedOne then remaining else 0

/-- Source: DRR 17/2022/A [decreto] art. 16 n.º 7 d) (vigor 1900-01-01). A partial recovery is imputed first to legal
and late interest, then to capital. Returns (interest left, capital left). -/
def impute (interest capital paid : Nat) : Nat × Nat :=
  if paid ≤ interest then (interest - paid, capital) else (0, capital - (paid - interest))

theorem impute_interest_first (i c p : Nat) (h : p ≤ i) : (impute i c p).2 = c := by
  simp [impute, h]

theorem impute_conserves (i c p : Nat) (h : p ≤ i + c) :
    (impute i c p).1 + (impute i c p).2 + p = i + c := by
  unfold impute; split <;> simp <;> omega

/-! ## Lei 7/1991: authorisation on land subdivision -/

abbrev Escudos := Nat

/-- Source: Lei 7/1991 [corpo] art. 2 n.º 1 p) (vigor 1991-05-25). The authorised decree must set the coimas for
breaches of the subdivision and urbanisation rules between 500 000$00 and 25 000 000$00. -/
def coimaFrameAuthorised (minE maxE : Escudos) : Bool :=
  500000 ≤ minE && minE ≤ maxE && maxE ≤ 25000000

/-- Source: Lei 7/1991 [corpo] art. 3 (vigor 1900-01-01). The authorisation lasts 180 days (from the law's entry into
force, a parameter): a decree using it must be approved by the last day. -/
def authorisationUsable (entryIntoForce decreeDate : Date) : Bool :=
  decide (entryIntoForce ≤ decreeDate) && decide (decreeDate ≤ entryIntoForce.addDays 180)

/-! ## Lei 12-B/2000: bullfights with killing of the bull -/

/-- Source: Lei 12-B/2000 [corpo] art. único n.os 1-2 (vigor 2002-08-05). Bullfights ending in the death of the bull are
prohibited (also outside the legal arenas), unless covered by an exceptional authorisation under Lei 92/95 art. 3. -/
def bullfightWithKillingProhibited (exceptionalAuthorisation : Bool) : Bool := !exceptionalAuthorisation

/-- Source: Lei 12-B/2000 [corpo] art. único n.º 3 (vigor 2002-08-05). Ceiling of the coimas the Government may set:
50 000 000$00, or 80 000 000$00 for collective entities. -/
def coimaCeiling (collective : Bool) : Escudos := if collective then 80000000 else 50000000

/-- Source: DL 196/2000 [corpo] art. 2 n.º 1 (vigor 1900-01-01). Ordinary coima frame (min, max) for the offences of Lei
12-B/2000: natural persons 20 000 000$00 .. 50 000 000$00, collective 30 000 000$00 .. 80 000 000$00. -/
def dl196Frame (collective : Bool) : Escudos × Escudos :=
  if collective then (30000000, 80000000) else (20000000, 50000000)

/-- The implementing decree uses the full ceiling: its maxima equal the ceilings of n.º 3. -/
theorem dl196_within_ceiling (c : Bool) : (dl196Frame c).2 = coimaCeiling c ∧ (dl196Frame c).1 ≤ coimaCeiling c := by
  cases c <;> decide

/-! ## Lei 7/2002 art. 11: installing committee of the Arraiolos rug centre -/

/-- Source: Lei 7/2002 [corpo] art. 11 n.º 1 (vigor 1900-01-01). Five members, one from each listed entity; the
representative of the Ministry of Labour and Solidarity chairs. -/
def committeeSize : Nat := 5

/-- Source: Lei 7/2002 [corpo] art. 11 n.os 1-3 (vigor 1900-01-01). Deadlines: appointment within 60 days (of the
start, a parameter); communication of the designations of d) and e) within 30 days (of the start of that period,
a parameter); draft statutes within 120 days of the appointment. -/
def appointmentDeadline (start : Date) : Date := start.addDays 60
def designationCommDeadline (start : Date) : Date := start.addDays 30
def statutesDeadline (appointment : Date) : Date := appointment.addDays 120

/-! ## Lei 21/2004, Lei 28/2018: deadlines -/

/-- Source: Lei 21/2004 [corpo] art. 2 n.º 1 (vigor 1900-01-01). Former combatants file within 120 days of the
publication of the portaria approving the forms. -/
def combatantRequestDeadline (portariaPublished : Date) : Date := portariaPublished.addDays 120

def combatantRequestTimely (portariaPublished filed : Date) : Bool :=
  decide (portariaPublished ≤ filed) && decide (filed ≤ combatantRequestDeadline portariaPublished)

/-- Source: Lei 21/2004 [corpo] art. 3 (vigor 1900-01-01). Complementary legislation within 60 days of entry into force. -/
def lei21RegulationDeadline (entryIntoForce : Date) : Date := entryIntoForce.addDays 60

/-- Source: Lei 28/2018 [corpo] art. 3 (vigor 1900-01-01). Implementing decree-law within 30 days of entry into force. -/
def lei28RegulationDeadline (entryIntoForce : Date) : Date := entryIntoForce.addDays 30

/-! ## Lei 48/2019 art. 3: donor confidentiality -/

/-- Lei 48/2019 entry into force: first day of the month after publication (2019-07-08). -/
def lei48_2019InForce : Date := ⟨2019, 8, 1⟩

/-- Source: Lei 48/2019 [corpo] art. 4 (vigor 1900-01-01). «primeiro dia do mês subsequente à data da sua publicação». -/
def firstDayNextMonth (t : Date) : Date := if t.m = 12 then ⟨t.y + 1, 1, 1⟩ else ⟨t.y, t.m + 1, 1⟩

theorem lei48_2019_inForce_ok : firstDayNextMonth ⟨2019, 7, 8⟩ = lei48_2019InForce := by decide

inductive Material | embryo | gamete | usedDonation
  deriving DecidableEq, Repr

/-- Source: Lei 48/2019 [corpo] art. 3 n.º 1 (vigor 2025-04-01). The donor's civil identity is confidential (unless the
donor expressly lifts anonymity) for embryos / gametes from donations before 2018-05-07 used up to 10 / 8 years after
entry into force, and for donations used by 2018-05-07. -/
def confidential (mat : Material) (donated used : Date) (donorLifted : Bool) : Bool :=
  let cut : Date := ⟨2018, 5, 7⟩
  !donorLifted &&
  match mat with
  | .embryo => decide (donated < cut) && decide (used ≤ addYears lei48_2019InForce 10)
  | .gamete => decide (donated < cut) && decide (used ≤ addYears lei48_2019InForce 8)
  | .usedDonation => decide (used ≤ cut)

/-- Source: Lei 48/2019 [corpo] art. 3 n.º 3 (vigor 2025-04-01). At the end of the periods of n.º 1, donated gametes and
embryos are destroyed if the donor has not lifted anonymity during the period. -/
def mustDestroy (mat : Material) (today : Date) (donorLifted : Bool) : Bool :=
  !donorLifted &&
  match mat with
  | .embryo => decide (addYears lei48_2019InForce 10 < today)
  | .gamete => decide (addYears lei48_2019InForce 8 < today)
  | .usedDonation => false

/-- Gametes leave the regime two years before embryos: on 2028-01-01 a pre-2018 embryo is still covered, a gamete is not. -/
theorem gamete_window_shorter :
    confidential .embryo ⟨2017, 1, 1⟩ ⟨2028, 1, 1⟩ false = true ∧
    confidential .gamete ⟨2017, 1, 1⟩ ⟨2028, 1, 1⟩ false = false ∧
    mustDestroy .gamete ⟨2027, 8, 2⟩ false = true ∧ mustDestroy .embryo ⟨2029, 8, 1⟩ false = false := by decide

/-! ## Lei 48/2020 -/

def lei48_2020Published : Date := ⟨2020, 8, 24⟩

/-- Source: Lei 48/2020 [corpo] art. 7 (vigor 1900-01-01). Entry into force 30 days after publication. -/
def lei48_2020InForce : Date := lei48_2020Published.addDays 30

theorem lei48_2020_inForce_date : lei48_2020InForce = ⟨2020, 9, 23⟩ := by decide +kernel

/-- Source: Lei 48/2020 [corpo] art. 4 (vigor 1900-01-01). The amendment to CIRS art. 74 applies retroactively to
pension income of earlier years, up to four years (before the year of payment). -/
def retroactiveApplies (paymentYear referenceYear : Nat) : Bool :=
  referenceYear < paymentYear && paymentYear - referenceYear ≤ 4

/-- Source: Lei 48/2020 [corpo] art. 5 n.os 1-2 (vigor 1900-01-01). The tax authority writes to the pensioners within 60
days of publication; the substitute return is due within the 30 days counted from the end of that period. -/
def letterDeadline : Date := lei48_2020Published.addDays 60
def substituteReturnDeadline : Date := letterDeadline.addDays 30

theorem lei48_2020_deadlines : letterDeadline = ⟨2020, 10, 23⟩ ∧ substituteReturnDeadline = ⟨2020, 11, 22⟩ := by
  decide +kernel

/-! ## Lei 4-C/2021 art. 3 -/

/-- Source: Lei 4-C/2021 [corpo] art. 3 (vigor 2022-06-28). In force from the day after publication (2021-02-17) until
2022-12-31. -/
def lei4C_2021InForce (t : Date) : Bool :=
  decide ((⟨2021, 2, 17⟩ : Date).addDays 1 ≤ t) && decide (t ≤ (⟨2022, 12, 31⟩ : Date))

theorem lei4C_window :
    lei4C_2021InForce ⟨2021, 2, 17⟩ = false ∧ lei4C_2021InForce ⟨2021, 2, 18⟩ = true ∧
    lei4C_2021InForce ⟨2022, 12, 31⟩ = true ∧ lei4C_2021InForce ⟨2023, 1, 1⟩ = false := by decide

end Law.Acts.Varios.P2053
