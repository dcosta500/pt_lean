import Law.Common
import Law.Prazos.Counting

/-!
# DLR 23/2009/A (decreto), batch 007: Programa Famílias com Futuro (Azores housing support)

## Articles formalized
* art. 3 (destinatários) with art. 18 n.º 6 (reduction of the three-year residence period).
* art. 6 (conceitos): n.º 1 d), e), f), h); n.ºs 2 and 3 (category B gross income); n.º 4 b) iii), c);
  n.º 5 a), b), e) (taxa de esforço).
* art. 10, 13, 15 (lease and sublease contracts: term, renewal, transitory exception, mandatory clauses,
  rehousing duty of art. 15 n.º 6).
* art. 18 (access to the chapter II support, false declarations, three-year ban, supervening loss).
* art. 20, 21, 22 (instruction deadlines, period for documents, priority by score, document update).
* art. 25 (exclusion, arrears with legal interest, two-year bans).
* art. 27 (subvenção: one year plus at most four renewals, further candidaturas, decreasing schedule).
* art. 28 (access to the chapter III subvenção, RMC formula, 60 % effort rate, typology, three-year ban).
* art. 32, 33, 38 (chapter III instruction and hearing deadlines; renewal procedure).
* art. 36 (caducity by death, 15-day communication by the transmissário).
* art. 41 (suspension, 20 working days for proof, cessation, repayment, three-year ban).
* art. 46 (30-day deadline for the regulations, counted from publication on 2009-12-16).

## Modelling choices and readings
* Art. 6 n.º 4 b) iii) and n.º 5 a): «há mais de dois anos» is read from date to date
  (DL 47344/1966 [anexo] art. 279 c)): from the day after the one on which the two years end.
* Money is `Cents`. RMB is a twelfth of the annual income (art. 6 n.º 1 h)); to stay exact the RMC is kept as
  `120 × RMC` in cents (`rmc120`), so the deductions of three and one tenths of the IAS become `36·IAS`, `12·IAS`.
* Tables I, II and III of the annex are "(ver documento original)" in the DB: they are parameters
  (`TypologyTable`, `withinTable`). The rest of arts. 18 and 28 carries real rules, so they are formalized.
* Working-day periods are counts given as inputs (no holiday calendar); "no prazo de N dias úteis" means the count
  from the stated trigger is at most N. Calendar-day periods (art. 36 n.º 2, art. 46 n.º 2) use `Date.addDays`, the
  trigger day not counted.
* Bans ("durante o período de três / dois anos") run from the decision date; an application on the anniversary is
  allowed. 29 February maps to 28 February in a non-leap year.
* Art. 3: "há pelo menos três anos" is 36 completed months. Art. 18 n.º 6 lets the member of Government reduce that
  period; it sits in chapter II but names art. 3, so it is read as applying to the whole programme. Any reduced
  figure above 36 months is not a reduction and is capped at 36.
* Art. 6 n.º 5 e): the taxa de esforço compares the monthly rent with "a soma dos rendimentos brutos" without a
  period. The module reads it as monthly income (RMB, art. 6 n.º 1 h)); the annual reading makes the 60 % ceiling of
  art. 28 n.º 1 f) twelve times looser (`effort_annual_reading_looser`).
* Art. 18 n.º 2 defines the chapter II RMC by reference to DL 166/93 art. 3 n.º 1 d), whose deductions are tenths of
  the "salário mínimo nacional", while art. 28 n.º 2 (chapter III) uses tenths of the IAS. Both are encoded; the
  chapter II RMC is never above the chapter III RMC when the minimum wage is at least the IAS
  (`rmc_ch2_le_ch3`). The RMB fed into either is the art. 6 n.º 1 h) RMB. The DB marks DL 166/93 as revoked.
* Art. 6 n.º 4 c) dependants: the student test is read literally ("não auferindo anualmente rendimentos superiores à
  retribuição mínima mensal garantida": annual income compared with one monthly RMMG).
* Art. 27 n.ºs 2 and 3: reading A (used): after the initial candidatura (one year plus four renewals) at most two
  further candidaturas follow, each again with up to four renewals; reading B adds the n.º 2 candidatura to the two
  of n.º 3. `maxSupportYears` gives 15 and 20 years (`art27_readings_differ`). The percentages are fixed by decreto
  regulamentar regional; `validSchedule` only checks the shape required by n.ºs 6 and 7 (strictly decreasing up to
  the penultimate candidatura, the last equal to the one before).
* Art. 25 n.º 3: legal interest is simple interest at an annual rate (parameter) over the days in arrears, kept
  exact in units of 1/(100000·365) cent.

## Findings
* `ch3_false_declaration_ban_gap`: depends on the reading. A false declaration made in a chapter III
  candidatura bars the candidate for three years from «qualquer programa de apoio à habitação
  promovido pela Região Autónoma dos Açores» if it is caught before the decision (exclusion, art. 28
  n.ºs 4-5), but only from the «presente programa de incentivo ao arrendamento» if it is caught
  after the award (cessation, art. 41 n.ºs 4 a) and 6).
  - The same fraud should have the same consequence, as in chapter II, where art. 18 n.ºs 3-4 gives
    both cases the wide ban: in chapter III the later detection yields the narrower ban.
  - The two articles govern different moments, and after the award art. 41 n.º 5 adds the repayment
    with interest, «sem prejuízo de outras sanções legalmente aplicáveis ao caso»: the narrower ban
    is an option of the law. No defect. No theorem encodes this reading.

## Notes (not findings)
* Art. 6 n.º 5 b): a single person is "jovem" only below 35, while a couple counts if each is at most 35
  (`young_threshold_mismatch`); the term is not used anywhere else in the act, so nothing turns on it.
* Art. 6 n.º 4 d) defines "agregado carenciado" by the limits of art. 18 n.º 1, and art. 18 n.º 1 c) then requires
  it on top of a): c) is redundant with a) (`carenciado_redundant`).
* Art. 28 n.º 3 refers to "alínea i) do número anterior"; the alínea is in n.º 1 (the previous number is n.º 2). The
  intent is clear. Art. 31 (outside this batch) cites "n.º 3 do artigo 28.º" for false declarations, which are in n.º 4.
* Art. 15 n.º 2: the sublease renews "nos termos da lei aplicável", without the three-year minimum renewal of arts.
  10 n.º 2 and 13 n.º 3; the module leaves the renewal period to the applicable law.
* Art. 22 n.º 2 b) cites arts. 110 and 112 of the (old) CPA; only the suspension and the notification duty are encoded.

## Left out
Art. 6 n.º 1 a)-c), g), i), n.º 4 a), b) i)-ii), iv), e) and n.º 5 c)-d) are classificatory definitions used as
`Bool` inputs. Arts. 10 n.º 1, 13 n.º 1, 15 n.º 1, 25 n.º 2 only send to the NRAU / Civil Code. Art. 20 n.ºs 1-2,
33 n.ºs 1-2 and 4, 38 n.ºs 2, 4, 5, 7, 8 are competences and publication duties with no decidable condition.
-/

namespace Law.Acts.DLR_23_2009_A.P007

open Law

/-! ## Dates and bans -/

/-- Same day `n` years later; 29 February becomes 28 February in a non-leap year. -/
def addYears (t : Date) (n : Nat) : Date :=
  if t.m = 2 ∧ t.d = 29 ∧ Date.isLeap (t.y + n) = false then ⟨t.y + n, 2, 28⟩ else ⟨t.y + n, t.m, t.d⟩

/-- Whether an application made on `app` falls inside a ban of `years` years decided on `decision`. -/
def withinBan (decision app : Date) (years : Nat) : Bool :=
  decide (decision ≤ app) && decide (app < addYears decision years)

/-! ## Art. 3 and art. 18 n.º 6: residence -/

/-- Source: DLR 23/2009/A [decreto] art. 18 n.º 6 (vigor 1900-01-01). The residence period of art. 3 (36 months)
may be reduced by reasoned despacho; `reducedTo` is the reduced period in months, capped at 36. -/
def requiredResidenceMonths (reducedTo : Option Nat) : Nat :=
  match reducedTo with
  | some r => min r 36
  | none => 36

/-- Source: DLR 23/2009/A [decreto] art. 3 (vigor 1900-01-01). The programme is only for citizens with permanent
residence in the Azores for at least three years (36 months), unless reduced under art. 18 n.º 6. -/
def isDestinatario (permanentResidentAzores : Bool) (monthsResident : Nat) (reducedTo : Option Nat) : Bool :=
  permanentResidentAzores && decide (requiredResidenceMonths reducedTo ≤ monthsResident)

theorem residence_reduction_only_widens (b : Bool) (m : Nat) (r : Option Nat) :
    isDestinatario b m none = true → isDestinatario b m r = true := by
  intro h
  cases r with
  | none => exact h
  | some r =>
    simp only [isDestinatario, requiredResidenceMonths, Bool.and_eq_true, decide_eq_true_eq] at *
    exact ⟨h.1, Nat.le_trans (Nat.min_le_right r 36) h.2⟩

/-! ## Art. 6: definitions -/

/-- Source: DLR 23/2009/A [decreto] art. 6 n.º 1 d) (vigor 1900-01-01). An unoccupied dwelling is "devoluta" if
completed by 1990-11-18 or, for controlled-cost housing, completed or under construction by 2003-12-31. Whether it
is unoccupied (indícios: no utility contracts or no consumption in the last 12 months) is an input. -/
def isDevoluta (unoccupied : Bool) (completion : Option Date) (controlledCost : Bool)
    (underConstructionBy2003 : Bool) : Bool :=
  let completedInTime : Bool :=
    match completion with
    | some c => decide (c ≤ ⟨1990, 11, 18⟩) || (controlledCost && decide (c ≤ ⟨2003, 12, 31⟩))
    | none => false
  unoccupied && (completedInTime || (controlledCost && underConstructionBy2003))

/-- Source: DLR 23/2009/A [decreto] art. 6 n.º 1 e) (vigor 1900-01-01). Person with a disability: certified
permanent incapacity of at least 60 %. -/
def isPessoaComDeficiencia (incapacityPct : Nat) (certified : Bool) : Bool :=
  certified && decide (60 ≤ incapacityPct)

/-- The minimum and maximum typology (number of bedrooms, T0 = 0) of table I for a household composition. Table I
is "(ver documento original)" in the DB, so it is a parameter. -/
structure TypologyTable where
  minT : Nat → Nat
  maxT : Nat → Nat

/-- Source: DLR 23/2009/A [decreto] art. 6 n.º 1 f) (vigor 1900-01-01). Adequate typology: between the minimum and
maximum of table I for the household composition. -/
def tipologiaAdequada (tab : TypologyTable) (household t : Nat) : Bool :=
  decide (tab.minT household ≤ t) && decide (t ≤ tab.maxT household)

/-- Source: DLR 23/2009/A [decreto] art. 6 n.º 2 (vigor 1900-01-01). Category B income under the simplified
regime: 0,20 of sales, hotel/restaurant services and price-compensating subsidies, 0,75 of the rest. Result in
hundredths of a cent. -/
def catBSimplifiedGross100 (salesHotelSubsidies other : Cents) : Int :=
  20 * salesHotelSubsidies + 75 * other

/-- Source: DLR 23/2009/A [decreto] art. 6 n.º 3 (vigor 1900-01-01). Category B income under organised accounts:
the net result of the year. -/
def catBOrganisedGross (netResult : Cents) : Cents := netResult

/-- Source: DLR 23/2009/A [decreto] art. 6 n.º 1 h) (vigor 1900-01-01). RMB is the household's gross income of the
previous calendar year divided by 12; kept as 120 × RMB to stay exact. -/
def rmb120 (annualIncome : Cents) : Int := 10 * annualIncome

/-- Source: DLR 23/2009/A [decreto] art. 6 n.º 4 b) iii) (vigor 1900-01-01). A unmarried partner belongs to the
chapter II household only after more than two years of união de facto (same test in n.º 5 a)). -/
def uniaoDeFactoCounts (unionSince today : Date) : Bool :=
  decide (Law.Prazos.addMonths unionSince 24 < today)

/-- A union since 10 January 2024 counts from 11 January 2026 on. -/
example : [10, 11].map (fun d => uniaoDeFactoCounts ⟨2024, 1, 10⟩ ⟨2026, 1, d⟩) =
    [false, true] := by
  decide

/-- Kinds of dependant in art. 6 n.º 4 c). -/
inductive DepKind
  | minorChild        -- filho, adoptado, enteado menor não emancipado, or minor under tutela
  | adultStudent      -- adult child (or former ward) attending school
  | adultUnfit        -- adult child or ward unfit for work
  | ascendant
  deriving DecidableEq, Repr

/-- Source: DLR 23/2009/A [decreto] art. 6 n.º 4 c) (vigor 1900-01-01). Dependant test for chapter II: students up
to 25 with annual income not above one monthly RMMG; unfit adults with income not above the RMMG; ascendants whose
monthly income is below the RMMG. -/
def isDependente (k : DepKind) (age : Nat) (studying : Bool) (annualIncome monthlyIncome rmmg : Cents) : Bool :=
  match k with
  | .minorChild => decide (age < 18)
  | .adultStudent => studying && decide (age ≤ 25) && decide (annualIncome ≤ rmmg)
  | .adultUnfit => decide (monthlyIncome ≤ rmmg)
  | .ascendant => decide (monthlyIncome < rmmg)

/-- Source: DLR 23/2009/A [decreto] art. 6 n.º 5 b) (vigor 1900-01-01). "Jovens": under 35 for a single person;
for a couple, each individual age not above 35. -/
def isJovem (ages : List Nat) : Bool :=
  match ages with
  | [a] => decide (a < 35)
  | [a, b] => decide (a ≤ 35) && decide (b ≤ 35)
  | _ => false

theorem young_threshold_mismatch : isJovem [35] = false ∧ isJovem [35, 35] = true := by decide

/-- 60 % in milli-percent. -/
def effortRateMax : Rate := 60000

/-- Source: DLR 23/2009/A [decreto] art. 6 n.º 5 e) (vigor 1900-01-01). Effort rate check against the monthly
gross income (RMB = annual / 12): rent / RMB ≤ `maxRate`. Exact: 12·rent·100000 ≤ maxRate·annual. -/
def effortOkMonthly (maxRate : Rate) (rent annualIncome : Cents) : Bool :=
  decide (rent * 12 * 100000 ≤ maxRate * annualIncome)

/-- Source: DLR 23/2009/A [decreto] art. 6 n.º 5 e) (vigor 1900-01-01). Alternative reading: the monthly rent
against the annual gross income. -/
def effortOkAnnual (maxRate : Rate) (rent annualIncome : Cents) : Bool :=
  decide (rent * 100000 ≤ maxRate * annualIncome)

theorem effort_annual_reading_looser (rent annual : Cents) (h0 : 0 ≤ rent) :
    effortOkMonthly effortRateMax rent annual = true → effortOkAnnual effortRateMax rent annual = true := by
  intro h
  simp only [effortOkMonthly, effortOkAnnual, effortRateMax, decide_eq_true_eq] at *
  unfold Cents Rate at *
  omega

/-- With 12 000 € a year, a 700 € rent passes the annual reading but not the monthly one (limit 600 €). -/
theorem effort_readings_differ :
    effortOkAnnual effortRateMax 70000 1200000 = true ∧ effortOkMonthly effortRateMax 70000 1200000 = false := by
  decide

/-! ## Arts. 10, 13, 15: contracts -/

/-- Source: DLR 23/2009/A [decreto] art. 10 n.º 2 (vigor 1900-01-01). Renewal period of a lease of chapter II
(also art. 13 n.º 3): the contractual period if one is stipulated, otherwise three years (36 months). -/
def renewalMonths (contractual : Option Nat) : Nat := contractual.getD 36

/-- Source: DLR 23/2009/A [decreto] art. 10 n.º 2 (vigor 1900-01-01). The lease renews automatically unless a party
opposes renewal. -/
def renews (opposedByAParty : Bool) : Bool := !opposedByAParty

/-- Source: DLR 23/2009/A [decreto] art. 10 n.º 3 (vigor 1900-01-01). The initial term is three years (36 months);
a shorter term only for special transitory purposes. Art. 10 n.º 4: written form required. -/
def validLeaseTerm (months : Nat) (transitoryPurpose written : Bool) : Bool :=
  written && (decide (months = 36) || (transitoryPurpose && decide (months < 36)))

/-- Contract duration under art. 13. -/
inductive Duration
  | certain (months : Nat)
  | indeterminate
  deriving DecidableEq, Repr

/-- Source: DLR 23/2009/A [decreto] art. 13 n.º 2 (vigor 1900-01-01). Leases taken by the Region for sublease: fixed
term of three years (n.º 3) or indeterminate; in writing (n.º 4); the landlord's authorisation to sublease to
selected households must be in the contract (n.º 5). -/
def validRegionLease (d : Duration) (written subleaseAuthorised : Bool) : Bool :=
  written && subleaseAuthorised &&
    (match d with
     | .certain m => decide (m = 36)
     | .indeterminate => true)

/-- Source: DLR 23/2009/A [decreto] art. 15 n.º 2 (vigor 1900-01-01). Sublease: three years (36 months), shorter only
for transitory purposes (n.º 3); written (n.º 4); must contain the subtenant's consent to be transferred to another
dwelling provided by the Region (n.º 5). -/
def validSublease (months : Nat) (transitoryPurpose written transferConsent : Bool) : Bool :=
  written && transferConsent && (decide (months = 36) || (transitoryPurpose && decide (months < 36)))

/-- Source: DLR 23/2009/A [decreto] art. 15 n.º 6 (vigor 1900-01-01). If the sublease lapses early because the
head lease ends, the Region must provide a new dwelling (new lease or sublease, n.º 7) unless the cause is
attributable to the subtenant. -/
def regionMustRehouse (lapsedEarly causedByHeadLeaseEnd imputableToSubtenant : Bool) : Bool :=
  lapsedEarly && causedByHeadLeaseEnd && !imputableToSubtenant

/-! ## RMC (arts. 18 and 28) -/

/-- Deductions in tenths: 3 for the first dependant, 1 for each further one, plus 1 per dependant with permanent
incapacity. -/
def deductionTenths (deps incapDeps : Nat) : Nat :=
  (if deps = 0 then 0 else 3 + (deps - 1)) + incapDeps

/-- Source: DL 166/1993 [decreto] art. 3 n.º 1 d) (vigor 1993-05-07). RMC: RMB less three tenths of the minimum
wage for the first dependant and one tenth for each other, plus one tenth per dependant with permanent incapacity.
Applied to chapter II by DLR 23/2009/A art. 18 n.º 2. Result is 120 × RMC. -/
def rmc120Ch2 (annualIncome minWage : Cents) (deps incapDeps : Nat) : Int :=
  rmb120 annualIncome - 12 * minWage * (deductionTenths deps incapDeps : Int)

/-- Source: DLR 23/2009/A [decreto] art. 28 n.º 2 (vigor 1900-01-01). Chapter III RMC: RMB less three tenths of the
IAS for the first dependant and one tenth for each other, plus one tenth per dependant with permanent incapacity.
Result is 120 × RMC. -/
def rmc120Ch3 (annualIncome ias : Cents) (deps incapDeps : Nat) : Int :=
  rmb120 annualIncome - 12 * ias * (deductionTenths deps incapDeps : Int)

theorem rmc_ch2_le_ch3 (a ias mw : Cents) (d i : Nat) (h : ias ≤ mw) :
    rmc120Ch2 a mw d i ≤ rmc120Ch3 a ias d i := by
  unfold rmc120Ch2 rmc120Ch3
  have hx : (0 : Int) ≤ (deductionTenths d i : Int) := Int.natCast_nonneg _
  have h12 : 12 * ias ≤ 12 * mw := by unfold Cents at *; omega
  have := Int.mul_le_mul_of_nonneg_right h12 hx
  unfold Cents at *
  omega

/-- One more dependant always lowers the RMC by at least one tenth of the reference wage. -/
theorem deduction_monotone (d i : Nat) : deductionTenths d i + 1 ≤ deductionTenths (d + 1) i := by
  unfold deductionTenths; split <;> split <;> omega

/-! ## Art. 18: access to chapter II -/

/-- Inputs for art. 18 n.º 1. Table II is not in the DB: `withinTableII` is the result of applying it. -/
structure Ch2Applicant where
  withinTableII : Bool          -- a) RMC within table II for the household composition
  graveCarencia : Bool          -- b) art. 6 n.º 4 a)
  otherSuitableDwelling : Bool  -- d)
  housingSupport : Bool         -- e)
  newHousehold : Bool           -- e) exception
  provisionalUrgent : Bool      -- e) exception

/-- Source: DLR 23/2009/A [decreto] art. 6 n.º 4 d) (vigor 1900-01-01). "Agregado carenciado": RMC within the limits
of art. 18 n.º 1 (table II). -/
def carenciado (a : Ch2Applicant) : Bool := a.withinTableII

/-- Source: DLR 23/2009/A [decreto] art. 18 n.º 1 (vigor 1900-01-01). Cumulative access conditions to the chapter II
support (arrendamento / subarrendamento social). -/
def ch2Access (a : Ch2Applicant) : Bool :=
  a.withinTableII && a.graveCarencia && carenciado a && !a.otherSuitableDwelling &&
    (!a.housingSupport || a.newHousehold || a.provisionalUrgent)

theorem carenciado_redundant (a : Ch2Applicant) :
    ch2Access a = (a.withinTableII && a.graveCarencia && !a.otherSuitableDwelling &&
      (!a.housingSupport || a.newHousehold || a.provisionalUrgent)) := by
  obtain ⟨w, g, o, hs, n, u⟩ := a
  cases w <;> cases g <;> cases o <;> cases hs <;> cases n <;> cases u <;> rfl

/-- Outcome of a false declaration or forged document. -/
inductive FraudOutcome
  | exclusion
  | resolution
  deriving DecidableEq, Repr

/-- Source: DLR 23/2009/A [decreto] art. 18 n.º 3 (vigor 1900-01-01). False declarations or forgery exclude the
candidatura, or resolve the contract if already signed. -/
def ch2FraudOutcome (contractSigned : Bool) : FraudOutcome :=
  if contractSigned then .resolution else .exclusion

/-- Source: DLR 23/2009/A [decreto] art. 18 n.º 5 (vigor 1900-01-01). Supervening loss of the access conditions ends
the lease or sublease with the Region at once. -/
def ch2ContractCeases (conditionsStillMet : Bool) : Bool := !conditionsStillMet

/-! ## Housing programmes and bans (arts. 18, 25, 28, 41) -/

/-- Regional housing programmes, for the scope of a ban. -/
inductive Programme
  | ch2Social     -- art. 2 a): arrendamento / subarrendamento (chapter II)
  | ch3Incentive  -- art. 2 b): subvenção ao arrendamento (chapter III)
  | otherRegional -- any other regional housing programme
  deriving DecidableEq, Repr

/-- Source: DLR 23/2009/A [decreto] art. 18 n.º 4 (vigor 1900-01-01). After exclusion or resolution for fraud, the
candidate is barred from every regional housing programme for three years. -/
def ch2FraudBan (decision app : Date) (_p : Programme) : Bool := withinBan decision app 3

/-- Grounds for exclusion of an admitted chapter II candidate. -/
structure RefusalFacts where
  refusedDwelling : Bool
  refusalJustified : Bool
  absentFromSigning : Bool
  justImpediment : Bool

/-- Source: DLR 23/2009/A [decreto] art. 25 n.º 1 (vigor 1900-01-01). An admitted candidate is excluded if refusing
the dwelling without acceptable justification, or missing the signing without just impediment. -/
def art25Excluded (f : RefusalFacts) : Bool :=
  (f.refusedDwelling && !f.refusalJustified) || (f.absentFromSigning && !f.justImpediment)

/-- Source: DLR 23/2009/A [decreto] art. 25 n.º 3 (vigor 1900-01-01). On resolution for unpaid rent, the arrears are
due with legal interest (annual `rate`, simple, over `days`). Exact, in units of 1/(100000·365) cent. -/
def arrearsOwedScaled (missing : Cents) (rate : Rate) (days : Nat) : Int :=
  missing * 100000 * 365 + missing * rate * days

/-- Source: DLR 23/2009/A [decreto] art. 25 n.º 4 (vigor 1900-01-01). Exclusion under n.º 1 bars access to the
chapter II support for two years (mandatory); n.º 5: after resolution under n.º 2 the same ban only if the member of
Government so decides. Other programmes are not affected. -/
def art25Ban (excludedN1 resolvedN2 governmentDecides : Bool) (decision app : Date) (p : Programme) : Bool :=
  decide (p = .ch2Social) && (excludedN1 || (resolvedN2 && governmentDecides)) && withinBan decision app 2

/-- When fraud is detected in a chapter III candidatura. -/
inductive Detection
  | beforeDecision  -- art. 28 n.º 4: exclusion of the candidatura
  | afterAward      -- art. 41 n.º 4 a): cessation of the support
  deriving DecidableEq, Repr

/-- Source: DLR 23/2009/A [decreto] art. 28 n.º 5 (vigor 1900-01-01). Exclusion for fraud bars the candidate from
any regional housing programme for three years. -/
def art28FraudBan (decision app : Date) (_p : Programme) : Bool := withinBan decision app 3

/-- Source: DLR 23/2009/A [decreto] art. 41 n.º 6 (vigor 1900-01-01). Cessation under n.º 4 a) bars the beneficiary
from the present arrendamento incentive programme for three years. -/
def art41FraudBan (decision app : Date) (p : Programme) : Bool :=
  decide (p = .ch3Incentive) && withinBan decision app 3

/-- Ban that follows a false declaration in a chapter III candidatura, by when it is detected. -/
def ch3FraudBan (d : Detection) (decision app : Date) (p : Programme) : Bool :=
  match d with
  | .beforeDecision => art28FraudBan decision app p
  | .afterAward => art41FraudBan decision app p

/-- Finding that depends on the reading: the same false declaration in a chapter III candidatura,
sanctioned one year later, bars a chapter II application if detected before the decision but not if
detected after the award; in chapter II both cases get the wide ban. It is a defect if the same
fraud should have the same consequence, and an option of the law if the two moments have rules of
their own (after the award there is also the repayment of art. 41 n.º 5). -/
theorem ch3_false_declaration_ban_gap :
    ch3FraudBan .beforeDecision ⟨2024, 1, 10⟩ ⟨2025, 1, 10⟩ .ch2Social = true ∧
    ch3FraudBan .afterAward ⟨2024, 1, 10⟩ ⟨2025, 1, 10⟩ .ch2Social = false ∧
    ch2FraudBan ⟨2024, 1, 10⟩ ⟨2025, 1, 10⟩ .ch3Incentive = true := by decide

theorem ch3_after_award_ban_narrower (dec app : Date) (p : Programme) :
    ch3FraudBan .afterAward dec app p = true → ch3FraudBan .beforeDecision dec app p = true := by
  simp [ch3FraudBan, art41FraudBan, art28FraudBan]

theorem ban_ends_on_anniversary : withinBan ⟨2024, 2, 29⟩ ⟨2027, 2, 28⟩ 3 = false ∧
    withinBan ⟨2024, 2, 29⟩ ⟨2027, 2, 27⟩ 3 = true := by decide

/-! ## Arts. 20, 21, 22: chapter II instruction -/

/-- Source: DLR 23/2009/A [decreto] art. 20 n.º 3 (vigor 1900-01-01). Instruction must end within 60 working days of
the submission of the application form. -/
def ch2InstructionOnTime (workingDaysSinceSubmission : Nat) : Bool := decide (workingDaysSinceSubmission ≤ 60)

/-- Source: DLR 23/2009/A [decreto] art. 21 n.º 2 (vigor 1900-01-01). The period set for the candidate to deliver
requested elements must be at least 10 working days from notification. -/
def validRequestPeriod (workingDays : Nat) : Bool := decide (10 ≤ workingDays)

/-- Source: DLR 23/2009/A [decreto] art. 21 n.º 3 (vigor 1900-01-01). The candidatura is excluded if the elements
are not delivered within a (valid) period fixed under n.º 2. -/
def art21Excluded (fixedPeriod : Nat) (deliveredAfter : Option Nat) : Bool :=
  validRequestPeriod fixedPeriod &&
    (match deliveredAfter with
     | none => true
     | some d => decide (fixedPeriod < d))

/-- A candidatura for priority purposes. -/
structure Candidatura where
  score : Nat
  filedOrder : Nat
  deriving DecidableEq, Repr

/-- Source: DLR 23/2009/A [decreto] art. 22 n.º 2 a) (vigor 1900-01-01). Applications are analysed by severity
(score of n.º 1), not by order of filing: `a` comes before `b` iff its score is higher. -/
def analysedBefore (a b : Candidatura) : Bool := decide (b.score < a.score)

theorem filing_order_irrelevant :
    analysedBefore ⟨80, 2⟩ ⟨50, 1⟩ = true ∧ analysedBefore ⟨50, 1⟩ ⟨80, 2⟩ = false := by decide

/-- Source: DLR 23/2009/A [decreto] art. 22 n.º 4 (vigor 1900-01-01). If the suspension of n.º 2 b) runs past the
relevant calendar year of the documents, they must be updated before the admission decision. -/
def docsMustBeUpdated (relevantYear : Nat) (decision : Date) : Bool := decide (relevantYear < decision.y)

/-! ## Art. 27: duration and shape of the subvenção -/

/-- Source: DLR 23/2009/A [decreto] art. 27 n.º 1 (vigor 2026-01-04). The support lasts one year and may be renewed
for equal periods up to four consecutive renewals: renewal number `k` (1-based) is allowed iff `k ≤ 4`. -/
def renewalAllowed (k : Nat) : Bool := decide (1 ≤ k ∧ k ≤ 4)

/-- Source: DLR 23/2009/A [decreto] art. 27 n.º 3 (vigor 2026-01-04). Number of candidaturas: the initial one plus
two further (reading A) or the n.º 2 one plus two further (reading B). -/
def maxCandidaturas (readingB : Bool) : Nat := if readingB then 4 else 3

/-- Source: DLR 23/2009/A [decreto] art. 27 n.º 1 (vigor 2026-01-04). Maximum years of support: five years per
candidatura (one plus four renewals). -/
def maxSupportYears (readingB : Bool) : Nat := 5 * maxCandidaturas readingB

theorem art27_readings_differ : maxSupportYears false = 15 ∧ maxSupportYears true = 20 := by decide

/-- Source: DLR 23/2009/A [decreto] art. 27 n.º 6 (vigor 2026-01-04). Percentages (milli-percent) of the rent for
each candidatura after the first: strictly decreasing up to the penultimate admissible one; n.º 7: the last equals
the one before. -/
def validSchedule : List Rate → Bool
  | [] => true
  | [_] => true
  | [a, b] => decide (a = b)
  | a :: b :: rest => decide (b < a) && validSchedule (b :: rest)

theorem schedule_example : validSchedule [50000, 40000, 30000, 30000] = true ∧
    validSchedule [50000, 40000, 30000, 25000] = false := by decide

/-! ## Art. 28: access to chapter III -/

/-- Inputs for art. 28 n.º 1, at the date of the application. -/
structure Ch3Applicant where
  allResidentInDwelling : Bool   -- a)
  ownsOrRentsOther : Bool        -- b)
  relatedToLandlord : Bool       -- c)
  housingSupport : Bool          -- d)
  newHousehold : Bool            -- d) exception
  annualIncome : Cents           -- e), f)
  ias : Cents
  deps : Nat
  incapDeps : Nat
  rent : Cents                   -- f), h)
  leaseMonths : Nat              -- g)
  leaseRenewable : Bool          -- g)
  nrauLease : Bool               -- g)
  stampDutyPaid : Bool           -- g)
  rma : Cents                    -- h) RMA of the zone
  household : Nat                -- i)
  typology : Nat                 -- i)
  disabledMember : Bool          -- n.º 3
  justifiedByDespacho : Bool     -- n.º 3
  habitable : Bool               -- i)

/-- Source: DLR 23/2009/A [decreto] art. 28 n.º 3 (vigor 1900-01-01). The typology may be one above the adequate
one if a household member has a disability or for a reason recognised by despacho. -/
def typologyOk (tab : TypologyTable) (a : Ch3Applicant) : Bool :=
  tipologiaAdequada tab a.household a.typology ||
    ((a.disabledMember || a.justifiedByDespacho) && decide (a.typology = tab.maxT a.household + 1))

/-- Source: DLR 23/2009/A [decreto] art. 28 n.º 1 (vigor 1900-01-01). Cumulative conditions for the chapter III
subvenção. `withinTableIII` applies table III (not in the DB) to the household composition and 120 × RMC. -/
def ch3Access (withinTableIII : Nat → Int → Bool) (tab : TypologyTable) (a : Ch3Applicant) : Bool :=
  a.allResidentInDwelling && !a.ownsOrRentsOther && !a.relatedToLandlord &&
    (!a.housingSupport || a.newHousehold) &&
    withinTableIII a.household (rmc120Ch3 a.annualIncome a.ias a.deps a.incapDeps) &&
    effortOkMonthly effortRateMax a.rent a.annualIncome &&
    decide (12 ≤ a.leaseMonths) && a.leaseRenewable && a.nrauLease && a.stampDutyPaid &&
    decide (a.rent ≤ a.rma) &&
    typologyOk tab a && a.habitable

/-- Any applicant who passes art. 28 has a rent of at most a twentieth of the annual income (60 % of the RMB). -/
theorem ch3_rent_bound (w : Nat → Int → Bool) (tab : TypologyTable) (a : Ch3Applicant)
    (h : ch3Access w tab a = true) : 20 * a.rent ≤ a.annualIncome := by
  simp [ch3Access, effortOkMonthly, effortRateMax] at h
  have := h.1.1.1.1.1.1.1.2
  unfold Cents at *
  omega

/-- Source: DLR 23/2009/A [decreto] art. 28 n.º 4 (vigor 1900-01-01). False declarations or forgery exclude the
chapter III candidatura (no resolution branch, unlike art. 18 n.º 3). -/
def ch3FraudExcludes (falseDeclarationOrForgery : Bool) : Bool := falseDeclarationOrForgery

/-! ## Arts. 32, 33, 38: chapter III procedure -/

/-- Source: DLR 23/2009/A [decreto] art. 32 n.º 3 (vigor 1900-01-01). Instruction ends within 60 working days of the
end of the application period. -/
def ch3InstructionOnTime (workingDaysSincePeriodEnd : Nat) : Bool := decide (workingDaysSincePeriodEnd ≤ 60)

/-- Source: DLR 23/2009/A [decreto] art. 32 n.º 4 (vigor 1900-01-01). Candidates have 10 working days from
notification to deliver what is requested (a fixed period, unlike the minimum of art. 21 n.º 2). -/
def ch3ReplyOnTime (workingDaysSinceNotification : Nat) : Bool := decide (workingDaysSinceNotification ≤ 10)

/-- Source: DLR 23/2009/A [decreto] art. 33 n.º 3 (vigor 1900-01-01). Observations on the report and lists are due
within 10 working days counted from the day after publication in the regional newspaper (art. 38 n.º 6 the same for
renewals); `wd` is the working-day index from that day (1 = the day after publication, if a working day). -/
def hearingOnTime (wd : Nat) : Bool := decide (wd ≤ 10)

/-- Source: DLR 23/2009/A [decreto] art. 38 n.º 3 (vigor 1900-01-01). Instruction of a renewal ends within 15
working days of the end of the renewal period, extendable by at most 15 more working days. -/
def renewalInstructionOnTime (workingDays extension : Nat) : Bool :=
  decide (extension ≤ 15) && decide (workingDays ≤ 15 + extension)

theorem renewal_instruction_max (w e : Nat) (h : renewalInstructionOnTime w e = true) : w ≤ 30 := by
  simp [renewalInstructionOnTime] at h; omega

/-! ## Art. 36: caducity -/

/-- Source: DLR 23/2009/A [decreto] art. 36 n.º 2 (vigor 1900-01-01). Last day for the transmissário to inform the
regional directorate: 15 days after the death (day of the event not counted). -/
def transmissionDeadline (death : Date) : Date := death.addDays 15

/-- Source: DLR 23/2009/A [decreto] art. 36 n.º 1 (vigor 1900-01-01). The support lapses on the holder's death unless
the lease passes to someone who meets the conditions and who communicates it in time (n.º 2); if after the n.º 3
procedure the transmissário does not meet them, the amounts are repaid (n.º 4). -/
def supportSurvivesDeath (death : Date) (transmitted transmissarioEligible : Bool) (communicated : Option Date) :
    Bool :=
  transmitted && transmissarioEligible &&
    (match communicated with
     | some c => decide (c ≤ transmissionDeadline death)
     | none => false)

theorem transmission_deadline_example : transmissionDeadline ⟨2025, 12, 20⟩ = ⟨2026, 1, 4⟩ := by decide

/-! ## Art. 41: suspension and cessation -/

/-- Source: DLR 23/2009/A [decreto] art. 41 n.º 3 (vigor 1900-01-01). After suspension, the support ceases at once if
proof of compliance is not given within 20 working days of receipt of the notification; with proof in time, payment
resumes including the suspended period (n.º 2). `proofAfter` is the working-day count, `none` if never given. -/
def ceasesAfterSuspension (proofAfter : Option Nat) : Bool :=
  match proofAfter with
  | none => true
  | some d => decide (20 < d)

/-- Source: DLR 23/2009/A [decreto] art. 41 n.º 4 (vigor 1900-01-01). Grounds on which the department may end the
support: fraud (a) or an act giving the landlord a right to terminate, e.g. rent arrears (b). -/
def mayCease (fraud landlordMayTerminate : Bool) : Bool := fraud || landlordMayTerminate

/-- Source: DLR 23/2009/A [decreto] art. 41 n.º 5 (vigor 1900-01-01). Repayment of the amounts received since the
breach, with legal interest; same scaled units as `arrearsOwedScaled`. -/
def repaymentScaled (receivedSinceBreach : Cents) (rate : Rate) (days : Nat) : Int :=
  arrearsOwedScaled receivedSinceBreach rate days

/-! ## Art. 46: regulations -/

/-- Source: DLR 23/2009/A [decreto] art. 46 n.º 2 (vigor 1900-01-01). The portarias and the despacho of art. 44 are
due within 30 days of publication of the decree (Diário da República of 2009-12-16). -/
def regulationsDeadline : Date := (⟨2009, 12, 16⟩ : Date).addDays 30

theorem regulations_deadline_value : regulationsDeadline = ⟨2010, 1, 15⟩ := by decide

end Law.Acts.DLR_23_2009_A.P007
