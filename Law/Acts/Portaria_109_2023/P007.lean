import Law.Common

/-!
# Portaria 109/2023 [anexo] (hiring support measure of the IEFP), batch 007

## Articles formalized
3 (employer: private nature, recovery processes, requisites a)-h), when they are required),
6 (eligible unemployed: three consecutive months of registration, waivers a)-r), equiparação of n.º 5,
counting of n.º 6), 7 (open-ended contracts, exclusion of the former employer and its group),
8 (net job creation), 9 (24-month maintenance, level of employment, excused departures, restoration in the
following month, 5 working-day notices), 10 (training: 12 months with tutor or 50 hours certified),
11 (12 IAS, increases capped at three, +30 %, part-time pro rata over 40 hours, proportional settlement on
suspension), 12 (half the employer's contribution over 14 months, cap 7 IAS, proportional settlement),
14 (application deadlines and their consequences), 15 (instalments 60/20/20 and their conditions),
16 (restitution: proportional / total / none, replacement, multiple contracts, 60 days, two-year ban,
first month), 19 (deadlines for the notice and for the evaluation).

## Modelling choices and readings
* Money in cents, rates in milli-percent (`Law.Common`). The IAS and the employer's social-security
  contribution rate are parameters (neither is stated in this Portaria). Exact amounts are kept as
  integers scaled by the statutory denominators; the final division floors (the text does not say how to round).
* Periods in working days are kept symbolic (`Period`); calendar days use `Date.addDays`; months use
  `plusMonths` (same day number, month shifted).
* 11 n.ºs 2-3: "pode ser majorado" is read as an entitlement once the condition holds; "cumuláveis entre si até
  ao limite de três" is read as the three most favourable increases (only b) differs, 35 %). The +30 % of n.º 4
  is outside that cap. All increases apply to the 12 IAS of n.º 1, and the part-time reduction of n.º 5 applies
  to the increased amount ("o apoio financeiro referido nos números anteriores").
* 11 n.º 6 / 12 n.º 4: "proporcional ao trabalho prestado e remunerado" is read as complete months worked
  over 24 (art. 11) or 12 (art. 12).
* 6 n.º 6: months spent in another active measure count towards (and do not break) the registration period;
  months in direct-hiring or own-job measures break it.
* 9 n.º 3: "não são contabilizados" is read as: those departures do not lower the counted headcount (they are
  added back). The average of 12 months is kept exact as the sum of 12 monthly counts (`sum12`).
* 16: the "nomeadamente" lists are encoded as listed; cases not listed (e.g. other just-cause resignations
  outside art. 394.º n.º 2 and n.º 3 c) of the Labour Code) are not decided. Total restitution (n.º 5) takes
  precedence over proportional (n.º 2) when a dismissal for worker fault is declared unlawful.
* 14 n.ºs 7-8 and 16 n.º 1 "pode determinar": the IEFP's choice is not decided; we encode when it may act.

## Findings
* 9 n.º 2 against 8 and 9 n.º 1 (`maintenance_weaker_than_creation`, `readings_differ`; depends on
  the reading): net creation (art. 8) requires a headcount «superior à média dos trabalhadores
  registados nos 12 meses», and 9 n.º 1 obliges the employer to keep «o nível de emprego alcançado
  por via do apoio financeiro». But n.º 2 deems the level maintained when the headcount is «igual ou
  superior à média dos trabalhadores registados nos 12 meses que precedem o mês de registo da
  oferta, incluindo o trabalhador apoiado».
  - If the last words only say that the supported worker counts in the headcount
    (`levelMaintained`), then with a 12-month average that is a whole number A net creation needs
    A + 1 workers and maintenance is met with A: the employer can shed one worker right after hiring
    and still comply for the 24 months.
  - If they add the supported worker to the average (`levelMaintainedAlt`), the level to keep is the
    one reached and the defect disappears.

## Notes (not findings)
* 9 n.º 3 also excuses expiry of fixed-term contracts under CT art. 140.º n.º 2 a)-d); supported contracts are
  open-ended (7 n.º 1), so this concerns only the other workers of the headcount.
* 9 n.º 6 a) "nos casos previstos no n.º 3" read as n.º 3 of art. 9 (excused departures), which overlap with
  16 n.º 2 a)-d) and 16 n.º 3 replacement; no rule changes either way.
* 16 n.º 10: cessation by agreement (n.º 2 c)) gives only proportional restitution but is not excepted from the
  two-year ban, unlike a), b), d). A policy choice, encoded as written (`agreement_banned`).
* 6 n.º 4: ages 36 to 44 have no age waiver (a) ≤ 35, b) ≥ 45); 11 n.º 2 a) uses the same 35 inclusive.
* 6 n.º 3 is revoked. The third instalment (month 25, art. 15) falls after the 24-month obligation (art. 9).

## Left out
Document contents and forms (14 n.ºs 1-3, 9; 15 n.º 3 beyond a `Bool`), the selection matrix (art. 5, outside
the batch), the definitions of "desempregado de longa duração", "território do interior" (Portaria 208/2017)
and "sexo sub-representado" (Portaria 84/2015) — all `Bool` inputs — and the interest at the legal rate.
Art. 19 n.º 1 (IEFP articulation with other institutes) is organisational; only its deadlines are encoded.
-/

namespace Law.Acts.Portaria_109_2023.P007

open Law

/-- A period as the statute states it (working days are not counted here). -/
inductive Period where
  | workingDays (n : Nat)
  | days (n : Nat)
  | months (n : Nat)
  | years (n : Nat)
  deriving DecidableEq, Repr

/-- Same day and month, `k` years later. -/
def plusYears (t : Date) (k : Nat) : Date := ⟨t.y + k, t.m, t.d⟩

/-- Same day number, `k` months later. -/
def plusMonths (t : Date) (k : Nat) : Date :=
  let tot := (t.m - 1) + k
  ⟨t.y + tot / 12, tot % 12 + 1, t.d⟩

/-! ## Art. 3 — employer -/

inductive LegalNature where
  | privateNatural
  | privateLegal
  | publicEntity
  deriving DecidableEq, Repr

/-- The requisites of art. 3 n.º 3 a) to h). -/
inductive Req where
  | a | b | c | d | e | f | g | h
  deriving DecidableEq, Repr

def allReqs : List Req := [.a, .b, .c, .d, .e, .f, .g, .h]

structure Employer where
  nature : LegalNature
  forProfit : Bool                 -- irrelevant: "com ou sem fins lucrativos"
  -- n.º 2: recovery processes, with the proof each requires
  perStarted : Bool
  perDecisionProof : Bool          -- decision of CIRE art. 17.º-C n.º 5
  rereStarted : Bool
  rereDepositCertificate : Bool    -- deposit of the protocol, RERE art. 6.º n.º 1
  sireveStarted : Bool
  sireveDispatchProof : Bool       -- DL 178/2012 art. 6.º n.º 1 c)
  -- n.º 3
  constitutedRegistered : Bool     -- a)
  licensedOrProcessStarted : Bool  -- b)
  taxAndSSRegular : Bool           -- c)
  defaultOnIEFPSupport : Bool      -- d)
  euFundsRestitutionsRegular : Bool -- e)
  organisedAccounts : Bool         -- f)
  wageArrears : Bool               -- g)
  laborConviction : Option Date    -- h) date of a serious / very serious labour conviction
  sanctionEnd : Option Date        -- h) end of a longer period resulting from the sanction
  deriving Repr

/-- Source: Portaria 109/2023 [anexo] art. 3 n.º 2 (vigor 1900-01-01). Entity in PER, RERE or SIREVE, with the proof required for each. -/
def inRecovery (e : Employer) : Bool :=
  (e.perStarted && e.perDecisionProof) || (e.rereStarted && e.rereDepositCertificate)
    || (e.sireveStarted && e.sireveDispatchProof)

/-- Source: Portaria 109/2023 [anexo] art. 3 n.º 1 (vigor 1900-01-01). Private natural or legal persons, with or without profit aim. -/
def natureOk (e : Employer) : Bool := e.nature != .publicEntity

/-- Source: Portaria 109/2023 [anexo] art. 3 n.º 3 h) (vigor 1900-01-01). Barred during three years from the conviction, or until the end of a longer period resulting from the sanction. -/
def convictionBars (e : Employer) (t : Date) : Bool :=
  (match e.laborConviction with
   | some c => decide (t < plusYears c 3)
   | none => false)
  || (match e.sanctionEnd with
   | some s => decide (t < s)
   | none => false)

/-- Source: Portaria 109/2023 [anexo] art. 3 n.º 3 (vigor 1900-01-01). Whether requisite `r` is met at date `t`; g) is waived for the entities of n.º 2. -/
def meets (e : Employer) (t : Date) : Req → Bool
  | .a => e.constitutedRegistered
  | .b => e.licensedOrProcessStarted
  | .c => e.taxAndSSRegular
  | .d => !e.defaultOnIEFPSupport
  | .e => e.euFundsRestitutionsRegular
  | .f => e.organisedAccounts
  | .g => !e.wageArrears || inRecovery e
  | .h => !convictionBars e t

/-- Requisites that n.º 4 brings forward to the date of the contract. -/
def earlyReq : Req → Bool
  | .a | .b | .f | .g | .h => true
  | _ => false

/-- Source: Portaria 109/2023 [anexo] art. 3 n.º 4 (vigor 1900-01-01). Requisite `r` is required from approval, or from the contract date for a), b), f)-h) when the contract precedes approval, until the end of the obligations. -/
def requiredAt (r : Req) (approval contract obligationsEnd t : Date) : Bool :=
  let start := if earlyReq r && decide (contract < approval) then contract else approval
  decide (start ≤ t) && decide (t ≤ obligationsEnd)

/-- Source: Portaria 109/2023 [anexo] art. 3 n.ºs 1, 3 e 4 (vigor 1900-01-01). The employer is compliant at `t`. -/
def employerCompliantAt (e : Employer) (approval contract obligationsEnd t : Date) : Bool :=
  natureOk e && allReqs.all (fun r => !requiredAt r approval contract obligationsEnd t || meets e t r)

/-- Tax and social-security regularity (c)) is not required between an early contract and approval,
    while wage arrears (g)) already are. -/
theorem tax_not_required_before_approval (approval contract obligationsEnd t : Date)
    (h : t < approval) :
    requiredAt .c approval contract obligationsEnd t = false := by
  simp only [requiredAt, earlyReq, Bool.false_and, Bool.false_eq_true, if_false]
  have : ¬ approval ≤ t := by
    show ¬ approval.key ≤ t.key
    have : t.key < approval.key := h
    omega
  simp [this]

/-! ## Art. 6 — eligible unemployed -/

/-- The non-age waivers of n.º 4 c) to r). -/
inductive Waiver where
  | unemploymentBenefit | rsi | disability | singleParent | spouseUnemployedRegistered
  | residentialCare | domesticViolence | refugeeOrTemporaryProtection | exOffender
  | recoveringAddict | noSSRecords12Months | exMilitary | homeless | informalCarer
  | recentIEFPInternship | empregoInteriorMais
  deriving DecidableEq, Repr

/-- Status of a month in the registration history (n.º 6). -/
inductive MonthStatus where
  | registeredUnemployed
  | otherActiveMeasure   -- internship, training or other active measure
  | directHiringMeasure
  | ownJobMeasure
  | notRegistered
  deriving DecidableEq, Repr

/-- Source: Portaria 109/2023 [anexo] art. 6 n.º 6 (vigor 1900-01-01). Consecutive months of registration (most recent first); other active measures do not break it, direct-hiring and own-job measures do. -/
def countedMonths : List MonthStatus → Nat
  | [] => 0
  | .registeredUnemployed :: r => countedMonths r + 1
  | .otherActiveMeasure :: r => countedMonths r + 1
  | _ :: _ => 0

structure Candidate where
  age : Nat
  registeredUnemployed : Bool
  suspendedForUnpaidWages : Bool   -- n.º 5
  history : List MonthStatus       -- most recent month first
  waivers : List Waiver
  deriving Repr

/-- Source: Portaria 109/2023 [anexo] art. 6 n.º 4 (vigor 1900-01-01). The minimum registration is waived for age ≤ 35 or ≥ 45, or any ground c) to r). -/
def waived (c : Candidate) : Bool :=
  decide (c.age ≤ 35) || decide (45 ≤ c.age) || !c.waivers.isEmpty

/-- Source: Portaria 109/2023 [anexo] art. 6 n.ºs 1, 2 e 5 (vigor 1900-01-01). Registered unemployed (or equiparado) for at least three consecutive months, unless waived. -/
def candidateEligible (c : Candidate) : Bool :=
  (c.registeredUnemployed || c.suspendedForUnpaidWages)
    && (decide (3 ≤ countedMonths c.history) || waived c)

/-- A 40-year-old with no waiver and two months of registration is not eligible. -/
theorem age40_two_months_ineligible :
    candidateEligible ⟨40, true, false, [.registeredUnemployed, .registeredUnemployed], []⟩ = false := by
  decide

/-- A training month between registration months keeps the three-month count (n.º 6). -/
example : countedMonths [.registeredUnemployed, .otherActiveMeasure, .registeredUnemployed] = 3 := by decide

/-! ## Art. 7 — contracts -/

structure ContractFacts where
  openEnded : Bool
  formerEmployerOrGroup : Bool   -- bound to it immediately before becoming unemployed
  unemploymentStart : Date
  contractDate : Date
  youthHolidayRegime : Bool      -- regime for young people in school holidays (CRC)
  deriving Repr

/-- Source: Portaria 109/2023 [anexo] art. 7 n.ºs 1 e 2 (vigor 1900-01-01). Open-ended; the former employer (or its group) is excluded unless unemployment began more than 12 months before, or the youth holiday regime applied. -/
def contractEligible (k : ContractFacts) : Bool :=
  k.openEnded &&
    (!k.formerEmployerOrGroup || decide (plusMonths k.unemploymentStart 12 < k.contractDate)
      || k.youthHolidayRegime)

/-! ## Arts. 8 and 9 — net creation and maintenance

`sum12` is the sum of the monthly registered headcounts of the 12 months preceding the month of
registration of the offer, so the average is `sum12 / 12` exactly. -/

/-- Source: Portaria 109/2023 [anexo] art. 8 (vigor 1900-01-01). Headcount reached with the supported contract is strictly above the 12-month average. -/
def netCreation (sum12 headcount : Nat) : Bool := decide (sum12 < 12 * headcount)

/-- Source: Portaria 109/2023 [anexo] art. 9 n.º 3 (vigor 1900-01-01). Departures by own initiative, invalidity, death, old-age retirement, dismissal with just cause or expiry under CT art. 140.º n.º 2 a)-d) do not lower the counted headcount. -/
def countedHeadcount (actual excusedLeavers : Nat) : Nat := actual + excusedLeavers

/-- Source: Portaria 109/2023 [anexo] art. 9 n.º 2 (vigor 1900-01-01). Level maintained: counted headcount (supported worker included) at least the 12-month average. -/
def levelMaintained (sum12 actual excusedLeavers : Nat) : Bool :=
  decide (sum12 ≤ 12 * countedHeadcount actual excusedLeavers)

/-- Second reading of 9 n.º 1-2: the level to keep is the one reached (average plus the supported
worker). -/
def levelMaintainedAlt (sum12 actual excusedLeavers : Nat) : Bool :=
  netCreation sum12 (countedHeadcount actual excusedLeavers)

/-- Finding (depends on the reading): with an integer average `A`, creation needs `A + 1` but
maintenance accepts `A`, if «incluindo o trabalhador apoiado» only says who is counted. If it adds
the supported worker to the average, maintenance needs `A + 1` too (`readings_differ`). -/
theorem maintenance_weaker_than_creation (A : Nat) :
    levelMaintained (12 * A) A 0 = true ∧ netCreation (12 * A) A = false ∧
    netCreation (12 * A) (A + 1) = true := by
  simp [levelMaintained, countedHeadcount, netCreation]

/-- The two readings of art. 9 differ exactly at headcount = integer average. -/
theorem readings_differ (A : Nat) :
    levelMaintained (12 * A) A 0 = true ∧ levelMaintainedAlt (12 * A) A 0 = false := by
  simp [levelMaintained, levelMaintainedAlt, countedHeadcount, netCreation]

/-- When the average is not a whole number, the two tests coincide. -/
theorem readings_agree_fractional (sum12 n : Nat) (h : sum12 % 12 ≠ 0) :
    levelMaintained sum12 n 0 = levelMaintainedAlt sum12 n 0 := by
  simp only [levelMaintained, levelMaintainedAlt, countedHeadcount, netCreation, Nat.add_zero]
  by_cases h1 : sum12 < 12 * n
  · have : sum12 ≤ 12 * n := by omega
    simp [h1, this]
  · have : ¬ sum12 ≤ 12 * n := by omega
    simp [h1, this]

/-- Source: Portaria 109/2023 [anexo] art. 9 n.ºs 1 e 4 (vigor 1900-01-01). Month `i` (1 = first month of the contract) lies in the 24-month obligation period. -/
def inObligationPeriod (i : Nat) : Bool := decide (1 ≤ i) && decide (i ≤ 24)

/-- Source: Portaria 109/2023 [anexo] art. 9 n.º 5 (vigor 1900-01-01). A drop in month `i` must be restored in month `i + 1`; breach if not. -/
def levelBreach (ok : Nat → Bool) (i : Nat) : Bool :=
  inObligationPeriod i && !ok i && !ok (i + 1)

/-- Source: Portaria 109/2023 [anexo] art. 9 n.º 6 (vigor 1900-01-01). Facts to notify to the IEFP within 5 working days: cessation of the supported contract; a drop not restored in the following month. -/
def notifyDeadline : Period := .workingDays 5

/-! ## Art. 10 — training -/

inductive Training where
  | onTheJob (months : Nat) (tutorDesignated : Bool)  -- a)
  | certified (hours : Nat)                            -- b)
  deriving DecidableEq, Repr

/-- Source: Portaria 109/2023 [anexo] art. 10 n.º 1 (vigor 1900-01-01). On-the-job for at least 12 months with a tutor, or at least 50 hours at a certified provider. -/
def trainingOk : Training → Bool
  | .onTheJob m t => decide (12 ≤ m) && t
  | .certified h => decide (50 ≤ h)

/-- Source: Portaria 109/2023 [anexo] art. 10 n.º 2 (vigor 1900-01-01). Equivalent reduction of working time for certified training held outside normal hours. -/
def workingTimeReduction : Training → Nat → Nat
  | .certified _, hoursOutside => hoursOutside
  | .onTheJob _ _, _ => 0

/-- Source: Portaria 109/2023 [anexo] art. 10 n.º 3 (vigor 1900-01-01). After training, the tutor's report or the certificate is due (a condition of the last instalment, 15 n.º 4). -/
def trainingProofDue (trainingEnded : Bool) : Bool := trainingEnded

/-! ## Art. 11 — hiring support -/

structure Hire where
  age : Nat
  disabled : Bool
  basePay : Cents
  interior : Bool              -- Portaria 208/2017 territory
  employerUnderNegotiatedIRCT : Bool
  longTermUnemployed : Bool
  underRepresentedSex : Bool   -- Portaria 84/2015
  weeklyHours : Nat
  deriving Repr

/-- Source: Portaria 109/2023 [anexo] art. 11 n.º 2 a), c), d), e), f) (vigor 1900-01-01). Number of 25 % increases that apply (youth ≤ 35, base pay ≥ 1330 €, interior, negotiated IRCT, long-term unemployed). -/
def count25 (x : Hire) : Nat :=
  (if x.age ≤ 35 then 1 else 0) + (if 133000 ≤ x.basePay then 1 else 0) + (if x.interior then 1 else 0)
    + (if x.employerUnderNegotiatedIRCT then 1 else 0) + (if x.longTermUnemployed then 1 else 0)

/-- Source: Portaria 109/2023 [anexo] art. 11 n.ºs 2 e 3 (vigor 1900-01-01). Sum of the (at most three, most favourable) increases: b) 35 % for disability, the others 25 %. -/
def capIncrease (x : Hire) : Rate :=
  if x.disabled then 35000 + 25000 * (min (count25 x) 2 : Nat)
  else 25000 * (min (count25 x) 3 : Nat)

/-- Source: Portaria 109/2023 [anexo] art. 11 n.º 4 (vigor 1900-01-01). Further 30 % for the under-represented sex, outside the cap of n.º 3. -/
def totalIncrease (x : Hire) : Rate :=
  capIncrease x + (if x.underRepresentedSex then 30000 else 0)

/-- Source: Portaria 109/2023 [anexo] art. 11 n.ºs 1 e 5 (vigor 1900-01-01). 12 × IAS increased, pro rata over a 40-hour week; exact value scaled by 100000 × 40. -/
def hiringSupportScaled (ias : Cents) (x : Hire) : Int :=
  12 * ias * (100000 + totalIncrease x) * (min x.weeklyHours 40 : Nat)

/-- Source: Portaria 109/2023 [anexo] art. 11 n.ºs 1 a 5 (vigor 1900-01-01). Hiring support in cents (floored). -/
def hiringSupport (ias : Cents) (x : Hire) : Int := hiringSupportScaled ias x / 4000000

/-- The increases subject to the cap never exceed 85 %; with n.º 4 the total never exceeds 115 %. -/
theorem increase_bounds (x : Hire) : capIncrease x ≤ 85000 ∧ totalIncrease x ≤ 115000 := by
  have h2 := Nat.min_le_right (count25 x) 2
  have h3 := Nat.min_le_right (count25 x) 3
  unfold totalIncrease capIncrease
  unfold Rate at *
  constructor <;> (try split) <;> (try split) <;> omega

theorem increase_nonneg (x : Hire) : 0 ≤ totalIncrease x := by
  unfold totalIncrease capIncrease
  unfold Rate at *
  (try split) <;> (try split) <;> omega

/-- Full time, the support never exceeds 25,8 IAS (12 × 2,15). -/
theorem hiring_support_max (ias : Cents) (hi : 0 ≤ ias) (x : Hire) :
    hiringSupportScaled ias x ≤ 12 * ias * 215000 * 40 := by
  have hb := (increase_bounds x).2
  have h0 := increase_nonneg x
  unfold hiringSupportScaled
  unfold Cents Rate at *
  have hm : ((min x.weeklyHours 40 : Nat) : Int) ≤ 40 := by
    have := Nat.min_le_right x.weeklyHours 40; omega
  have hm0 : (0 : Int) ≤ ((min x.weeklyHours 40 : Nat) : Int) := by omega
  have h1 : 12 * ias * (100000 + totalIncrease x) ≤ 12 * ias * 215000 :=
    Int.mul_le_mul_of_nonneg_left (by omega) (by omega)
  calc 12 * ias * (100000 + totalIncrease x) * ((min x.weeklyHours 40 : Nat) : Int)
      ≤ 12 * ias * 215000 * ((min x.weeklyHours 40 : Nat) : Int) :=
        Int.mul_le_mul_of_nonneg_right h1 hm0
    _ ≤ 12 * ias * 215000 * 40 :=
        Int.mul_le_mul_of_nonneg_left hm (by omega)

/-- Facts of a suspension of the supported contract (11 n.ºs 6-7, 12 n.ºs 4-6). -/
structure Suspension where
  absenceMonthsOverOne : Bool       -- absence longer than one month
  replacedWithin30Days : Bool       -- temporary replacement by an equivalent registered unemployed
  inFirstYear : Bool                -- occurred during the first year of the contract
  monthsWorkedAt36 : Nat            -- complete months of work at the 36th month
  deriving Repr

/-- Source: Portaria 109/2023 [anexo] art. 11 n.ºs 6 e 7 (vigor 1900-01-01). Hiring support after a suspension: proportional to months worked over 24 if fewer than 24 at month 36, unless replaced within 30 days. -/
def hiringSupportAfterSuspension (full : Int) (s : Suspension) : Int :=
  if s.absenceMonthsOverOne && !s.replacedWithin30Days && decide (s.monthsWorkedAt36 < 24)
  then full * s.monthsWorkedAt36 / 24 else full

/-! ## Art. 12 — contribution support -/

/-- Source: Portaria 109/2023 [anexo] art. 12 n.ºs 1 a 3 (vigor 1900-01-01). Half the employer's contribution on the base pay over 14 months, capped at 7 IAS (cents, floored). -/
def contributionSupport (ias basePay : Cents) (employerRate : Rate) : Int :=
  min (basePay * 14 * employerRate / 200000) (7 * ias)

theorem contribution_support_cap (ias basePay : Cents) (r : Rate) :
    contributionSupport ias basePay r ≤ 7 * ias := Int.min_le_right _ _

/-- Source: Portaria 109/2023 [anexo] art. 12 n.ºs 4 a 6 (vigor 1900-01-01). After a suspension: proportional over 12 months only if it occurred in the first year, no replacement within 30 days, and fewer than 12 months worked at month 36; otherwise in full. -/
def contributionSupportAfterSuspension (full : Int) (s : Suspension) : Int :=
  if s.inFirstYear && s.absenceMonthsOverOne && !s.replacedWithin30Days && decide (s.monthsWorkedAt36 < 12)
  then full * s.monthsWorkedAt36 / 12 else full

/-- A suspension may cut the hiring support while leaving the contribution support whole
    (between 12 and 23 months worked). -/
theorem suspension_cuts_only_art11 :
    let s : Suspension := ⟨true, false, true, 18⟩
    hiringSupportAfterSuspension 2400 s = 1800 ∧ contributionSupportAfterSuspension 1200 s = 1200 := by
  decide

/-! ## Art. 14 — application -/

/-- Source: Portaria 109/2023 [anexo] art. 14 n.º 5 (vigor 1900-01-01). IEFP decides within 30 working days of the application. -/
def decisionDeadline : Period := .workingDays 30

/-- Source: Portaria 109/2023 [anexo] art. 14 n.º 6 (vigor 1900-01-01). After notice of approval: acceptance in 10, one contract in 20, the rest in 30 working days. -/
def acceptanceDeadline : Period := .workingDays 10
def firstContractDeadline : Period := .workingDays 20
def otherContractsDeadline : Period := .workingDays 30

structure Submission where
  acceptanceLate : Bool
  firstContractLate : Bool
  otherContractsLate : Bool
  supportedContracts : Nat
  deriving Repr

/-- Source: Portaria 109/2023 [anexo] art. 14 n.º 7 (vigor 1900-01-01). Late acceptance or late first contract may make the approval lapse. -/
def mayLapse (s : Submission) : Bool := s.acceptanceLate || s.firstContractLate

/-- Source: Portaria 109/2023 [anexo] art. 14 n.º 8 (vigor 1900-01-01). With more than one contract, late remaining contracts may reduce the support proportionally. -/
def mayReduce (s : Submission) : Bool := decide (1 < s.supportedContracts) && s.otherContractsLate

/-- Source: Portaria 109/2023 [anexo] art. 14 n.º 4 (vigor 1900-01-01). An employer hiring before the decision bears the effects of a refusal (no support). -/
def supportOnEarlyHire (approved : Bool) (amount : Int) : Int := if approved then amount else 0

/-! ## Art. 15 — payment -/

/-- Source: Portaria 109/2023 [anexo] art. 15 n.º 1 (vigor 1900-01-01). Instalments: 60 % after all contracts start (within 20 working days of their presentation), 20 % in month 13 and 20 % in month 25 of the last contract. -/
def instalments : List (Rate × Nat) := [(60000, 0), (20000, 13), (20000, 25)]

def firstInstalmentDeadline : Period := .workingDays 20

theorem instalments_total : (instalments.map Prod.fst).foldl (· + ·) 0 = 100000 := by decide

/-- The last instalment falls after the 24-month obligation of art. 9. -/
theorem last_after_obligation : ∀ p ∈ instalments, p.2 = 25 → inObligationPeriod p.2 = false := by
  decide

/-- Source: Portaria 109/2023 [anexo] art. 15 n.ºs 3 e 4 (vigor 1900-01-01). An instalment is payable only if the requisites of 3 n.º 3 and net creation / maintenance held for the period elapsed; the last also needs the training proof of 10 n.º 3. -/
def instalmentPayable (isLast requisitesKept employmentKept trainingProofDelivered : Bool) : Bool :=
  requisitesKept && employmentKept && (!isLast || trainingProofDelivered)

/-- Source: Portaria 109/2023 [anexo] art. 15 n.º 2 (vigor 1900-01-01). On suspension, the third instalment is paid in the month after the 24th month of work is completed, or at settlement in the 36th month of the contract. -/
def thirdInstalmentMonthOnSuspension (monthOf24thWorked : Option Nat) : Nat :=
  match monthOf24thWorked with
  | some m => if m < 36 then m + 1 else 36
  | none => 36

/-! ## Art. 16 — breach and restitution -/

inductive Event where
  | workerNotice                     -- n.º 2 a)
  | impossibilityOrRetirement        -- n.º 2 b)
  | mutualAgreement                  -- n.º 2 c)
  | dismissalWorkerFault             -- n.º 2 d)
  | levelBreach                      -- n.º 2 e)
  | supervenientBreach               -- n.º 2 f)
  | collectivePostOrInadaptation     -- n.º 5 a) i)
  | unlawfulDismissalDeclared (reinstated : Bool)  -- n.º 5 a) ii)
  | trialPeriodByEmployer            -- n.º 5 a) iii)
  | justCauseResignation394          -- n.º 5 a) iv): CT art. 394.º n.º 2 and n.º 3 c)
  | payBelowRMMGorIRCT               -- n.º 5 b): art. 4 n.º 1 e)
  | trainingBreach                   -- n.º 5 c)
  deriving DecidableEq, Repr

inductive Restitution where
  | none | proportional | total
  deriving DecidableEq, Repr

/-- Source: Portaria 109/2023 [anexo] art. 16 n.ºs 2, 3, 5 e 6 (vigor 1900-01-01). Restitution due for an event within the obligation period; replacement within 30 days (n.ºs 3-4) excuses a)-d) of n.º 2 and n.º 5 a) iii). -/
def restitution (e : Event) (replacedWithin30Days inObligationPeriod : Bool) : Restitution :=
  if !inObligationPeriod then .none else
  match e with
  | .workerNotice | .impossibilityOrRetirement | .mutualAgreement | .dismissalWorkerFault =>
      if replacedWithin30Days then .none else .proportional
  | .levelBreach | .supervenientBreach => .proportional
  | .unlawfulDismissalDeclared reinstated => if reinstated then .none else .total
  | .trialPeriodByEmployer => if replacedWithin30Days then .none else .total
  | .collectivePostOrInadaptation | .justCauseResignation394 | .payBelowRMMGorIRCT
  | .trainingBreach => .total

/-- Source: Portaria 109/2023 [anexo] art. 16 n.º 7 (vigor 1900-01-01). With several contracts, the support for compliant contracts is kept in cases a)-d) of n.º 2; in n.º 5 cases it all ceases (settlement pro rata). -/
def othersKept : Event → Bool
  | .workerNotice | .impossibilityOrRetirement | .mutualAgreement | .dismissalWorkerFault => true
  | _ => false

/-- Source: Portaria 109/2023 [anexo] art. 16 n.º 9 (vigor 1900-01-01). Restitution due within 60 days of notification, then late interest. -/
def restitutionDue (notification : Date) : Date := notification.addDays 60

/-- Source: Portaria 109/2023 [anexo] art. 16 n.º 10 (vigor 1900-01-01). Two-year ban on similar State support from the notification, except for n.º 2 a), b), d). -/
def bannedAt (e : Event) (notification t : Date) : Bool :=
  match e with
  | .workerNotice | .impossibilityOrRetirement | .dismissalWorkerFault => false
  | _ => decide (notification ≤ t) && decide (t < plusYears notification 2)

/-- Source: Portaria 109/2023 [anexo] art. 16 n.º 11 (vigor 1900-01-01). No support at all if the contract ends before one complete month, whatever the cause, unless replaced under n.ºs 3, 4 or 5 a) iii). -/
def supportDueOnEarlyEnd (completeMonths : Nat) (replaced : Bool) (amount : Int) : Int :=
  if completeMonths < 1 && !replaced then 0 else amount

/-- Cessation by agreement: only proportional restitution, yet the two-year ban applies. -/
theorem agreement_banned (n : Date) :
    restitution .mutualAgreement false true = .proportional ∧ bannedAt .mutualAgreement n n = true := by
  refine ⟨rfl, ?_⟩
  simp only [bannedAt, Bool.and_eq_true, decide_eq_true_eq]
  refine ⟨Nat.le_refl _, ?_⟩
  show n.key < (plusYears n 2).key
  simp only [Date.key, plusYears]
  omega

/-- A dismissal for worker fault later declared unlawful moves from proportional to total restitution
    unless the worker is reinstated. -/
theorem unlawful_dismissal_total :
    restitution .dismissalWorkerFault false true = .proportional ∧
    restitution (.unlawfulDismissalDeclared false) false true = .total := by decide

/-! ## Art. 19 — implementation -/

/-- Source: Portaria 109/2023 [anexo] art. 19 n.º 2 (vigor 1900-01-01). IEFP issues the notice of applications within 20 working days of entry into force. -/
def noticeDeadline : Period := .workingDays 20

/-- Source: Portaria 109/2023 [anexo] art. 19 n.º 3 (vigor 1900-01-01). Evaluation in the Standing Committee for Social Concertation within three years of entry into force. -/
def evaluationDeadline (entryIntoForce : Date) : Date := plusYears entryIntoForce 3

end Law.Acts.Portaria_109_2023.P007
