import Law.Common

/-!
# Varios batch 1850: Lei 28/2006 (entry into force), Portaria 426/2012 (wine levies: certifying-entity revenue,
# self-assessment), DL 192/95 (travel allowances abroad), DL 222/96 (Ministry of Economy: organic diplomas),
# DL 176/98 (Ordem dos Arquitectos: transition), DL 272/98 (RDS system: authorisation, programme name, coimas),
# DL 106/2005 (vegetable fats and oils), DL 282/2009 (Cooperativa António Sérgio)

## Validity
Lei 113/2015 art. 5 revoked art. 2 of DL 176/1998 [decreto], from 2015-09-27 (art. 7). The DB
still prints it as in force. For that article this module formalizes the text before the
revocation.

## Articles formalized
* Lei 28/2006 [corpo] art. 16: entry into force 120 days after publication (2006-07-04), art. 13 the next day.
* Portaria 426/2012 [decreto] art. 5 (EG revenue: 10 % of the yearly levy split equally + 20 % of each EG's own
  levy), art. 8 (self-assessment: products covered, five cumulative conditions, exclusions, one-year recognition
  renewed unless notice 60 days ahead, label symbol, EU certified exemption), art. 11 (seals returned within five
  working days of the start of self-assessment), art. 12 (breach of arts. 8-11: suspension of at least one year
  or revocation).
* DL 192/1995 [corpo] art. 2 (daily allowance or hotel + 70 %; 30 % deduction per meal, floor 20 %), art. 3
  (courses with board: 50 %; top-up of a grant up to the allowance; exceptional no-deduction), art. 5
  (representation: expenses against receipts, allowance floor 20 %, joint order), art. 9 (advance; undetermined
  duration: up to 30 days per authorisation, accounts within 10 days of return).
* DL 222/1996 [decreto] art. 49 n.º 4 (organic diplomas within 120 days of entry into force; n.º 3 interim regime).
* DL 176/1998 [decreto] art. 2 (six months from entry into force for the outgoing council's tasks).
* DL 272/1998 [corpo] art. 3 (authorisation only for radio operators; ERC consulted iff radiotext; binding opinion
  in 10 working days), art. 4 (programme name: ERC always consulted, 10 working days, fixed non-sequential
  message), art. 10 (offences a) to g), classification, coima frames by company size, suspension up to two years),
  art. 11 (ANACOM / ERC competence; 60 % State, 40 % regulator).
* DL 106/2005 [decreto] art. 2 (fat vs oil at 20 ºC; rapeseed oil with erucic acid above 2 % banned), art. 6 (oils
  for fish canning: freezing point at most 5 ºC, no reversion), art. 12 (mandatory sales-name mentions), art. 17
  (accessory sanctions b) onward at most two years from res judicata), art. 20 (12-month transition).
* DL 282/2009 [corpo] art. 6 (option for an individual contract within one year of notification), art. 7 (minimum
  initial capital 200 000 € = 200 × 1 000 €), art. 9 (State share never below 60 %).

## Modelling choices and readings
* Money in cents, rates in milli-percent (`Law.Common`). Allowance amounts are kept exact as `Cents × Rate`
  (units of 10⁻⁵ cent): the statute does not say how to round.
* Dates: "N dias" are calendar days added to the trigger (trigger day not counted); "seis meses" / "12 meses" /
  "um ano" are calendar months (`addMonths`, day clamped). "dias úteis" skip Saturdays, Sundays and a holiday
  predicate supplied by the caller. Entry-into-force dates of DL 222/96, DL 176/98 and DL 106/2005 are not in the
  batch and are parameters; Lei 28/2006 publication date is the DB header date 2006-07-04.
* Portaria 426/2012 art. 5 a): the equal split of 10 % among the EGs is integer division (cents, rounded down).
* Portaria 426/2012 art. 8 n.º 4: "salvo comunicação em contrário, efetuada com uma antecedência de 60 dias" -- a
  notice by either side received at least 60 days before the end of the current year stops renewal; a later notice
  does not.
* Portaria 426/2012 art. 12: a) and b) are modelled as alternative consequences of a breach (a suspension of at
  least 12 months, or revocation); the text does not say which, nor whether both may be cumulated.
* DL 192/95 art. 2 n.º 5: the 30 % per meal is 30 % of the table allowance and is deducted from what is paid under
  the option chosen (100 % in a), 70 % in b)); the floor is 20 % of the table.
* DL 192/95 art. 3 n.º 2: "correspondente ajuda de custo" is read as the allowance that would be paid after n.º 1
  (the reduced 50 % when the school provides board, unless n.º 4 waives the deduction).
* DL 106/2005 art. 2 n.º 5 / art. 12 d): "superior a 2 %" is strict; contents in milli-percent. Temperatures in
  tenths of ºC.
* DL 282/2009 art. 9 n.º 2: "inferior a 60 % do capital social" compared exactly as `100 * state ≥ 60 * total`.

## Findings
None.

## Notes (not findings)
* DL 192/95 art. 2 n.º 5: under option a) the 20 % floor never binds (two meals leave 40 %:
  `floor_never_binds_daily_allowance`); it binds only under option b) with both meals (70 − 60 = 10 % < 20 %:
  `floor_binds_hotel_two_meals`). Under the other reading (30 % deducted from the 70 %), the floor would never bind.
* Portaria 426/2012 art. 11 speaks of the system "previsto no artigo 9.º" but its b) points to the symbol of art.
  8 n.º 5; art. 9 (read from the DB) is a second self-assessment system for other packaging. Both are covered by
  the same duties; nothing changes.
* Portaria 426/2012 art. 5: whatever the distribution of levies among EGs, the EGs together keep at most 30 % of
  the yearly coordination-and-control levy (`eg_total_le_30pct`).
* DL 272/98 art. 10: the coima frames rise with company size and with severity at both ends (`frames_monotone`).
* DL 222/96 art. 49, DL 176/98 art. 2, DL 106/2005 art. 20 and DL 282/2009 art. 6 are transitional and spent in
  practice; formalized as stated.

## Left out
* DL 282/2009 art. 4 (attributions: organisational, triaged). The levy amounts themselves (DL 94/2012), the
  allowance table (DL 192/95 "tabela em vigor": a parameter) and the content of the RDS authorisation title.
-/

namespace Law.Acts.Varios.P1850

open Law

/-! ## Calendar helpers -/

/-- Add `k` calendar months, clamping the day to the last day of the target month. -/
def addMonths (t : Date) (k : Nat) : Date :=
  let idx := t.m - 1 + k
  let y := t.y + idx / 12
  let m := idx % 12 + 1
  ⟨y, m, Nat.min t.d (Date.daysInMonth y m)⟩

/-- A working day: Monday to Friday and not a holiday (holidays supplied by the caller). -/
def isWorkingDay (holiday : Date → Bool) (d : Date) : Bool := d.weekday < 5 && !holiday d

/-- The first working day strictly after `t` (searching at most a year ahead). -/
def nextWorkingDay (holiday : Date → Bool) (t : Date) : Date := go 366 (t.addDays 1)
where
  go : Nat → Date → Date
  | 0, d => d
  | n + 1, d => if isWorkingDay holiday d then d else go n (d.addDays 1)

/-- The `k`-th working day after `t` (the day of `t` not counted). -/
def addWorkingDays (holiday : Date → Bool) (t : Date) : Nat → Date
  | 0 => t
  | k + 1 => nextWorkingDay holiday (addWorkingDays holiday t k)

/-! ## Lei 28/2006 -/

/-- Publication of Lei 28/2006 (DB header: Diário da República n.º 127/2006, 2006-07-04). -/
def lei28_2006Publication : Date := ⟨2006, 7, 4⟩

/-- Source: Lei 28/2006 [corpo] art. 16 (vigor 1900-01-01). Entry into force of article `art`: 120 days after publication, except art. 13 which enters into force the day after publication. -/
def lei28EntryIntoForce (art : Nat) : Date :=
  if art = 13 then lei28_2006Publication.addDays 1 else lei28_2006Publication.addDays 120

example : lei28EntryIntoForce 1 = ⟨2006, 11, 1⟩ := by decide +kernel
example : lei28EntryIntoForce 13 = ⟨2006, 7, 5⟩ := by decide +kernel

/-! ## Portaria 426/2012 -/

/-- Source: Portaria 426/2012 [decreto] art. 5 a) (vigor 2023-01-04). Fixed share of each EG: 10 % of the whole yearly coordination-and-control levy delivered to the IVV, split equally among the `n` EGs (cents, rounded down). -/
def egFixedShare (totalLevy : Int) (n : Nat) : Int :=
  totalLevy * 10 / 100 / (n : Int)

/-- Source: Portaria 426/2012 [decreto] art. 5 b) (vigor 2023-01-04). Variable share: 20 % of the levy the EG itself delivers yearly to the IVV (cents, rounded down). -/
def egVariableShare (ownLevy : Int) : Int := ownLevy * 20 / 100

/-- Source: Portaria 426/2012 [decreto] art. 5 (vigor 2023-01-04). Yearly revenue of one EG: fixed equal share plus its variable share. -/
def egRevenue (totalLevy ownLevy : Int) (n : Nat) : Int :=
  egFixedShare totalLevy n + egVariableShare ownLevy

/-- Total levy delivered by all EGs (one entry per EG). -/
def totalLevy (levies : List Int) : Int := levies.foldr (· + ·) 0

/-- Sum of the art. 5 revenues of all EGs. -/
def egTotalRevenue (levies : List Int) : Int :=
  (levies.map (fun x => egRevenue (totalLevy levies) x levies.length)).foldr (· + ·) 0

theorem variable_sum_le (l : List Int) :
    (l.map egVariableShare).foldr (· + ·) 0 ≤ totalLevy l * 20 / 100 := by
  induction l with
  | nil => simp [totalLevy]
  | cons x xs ih =>
    simp only [List.map, List.foldr, totalLevy, egVariableShare] at *
    omega

theorem foldr_add_split (l : List Int) (c : Int) (f : Int → Int) :
    (l.map (fun x => c + f x)).foldr (· + ·) 0 = l.length * c + (l.map f).foldr (· + ·) 0 := by
  induction l with
  | nil => simp
  | cons x xs ih =>
    simp only [List.map, List.foldr, List.length_cons, ih]
    push_cast
    rw [Int.add_mul, Int.one_mul]
    generalize (xs.length : Int) * c = m
    omega

/-- Whatever the split of levies among the EGs (all non-negative), the EGs together keep at most 30 % of the
yearly coordination-and-control levy. -/
theorem eg_total_le_30pct (l : List Int) (hpos : 0 ≤ totalLevy l) :
    egTotalRevenue l ≤ totalLevy l * 10 / 100 + totalLevy l * 20 / 100 := by
  unfold egTotalRevenue egRevenue
  rw [foldr_add_split]
  have hv := variable_sum_le l
  have hf : (l.length : Int) * egFixedShare (totalLevy l) l.length ≤ totalLevy l * 10 / 100 := by
    unfold egFixedShare
    rcases Nat.eq_zero_or_pos l.length with h | h
    · rw [h]; simp; omega
    · have hn : (l.length : Int) ≠ 0 := by omega
      exact Int.mul_ediv_self_le hn
  omega

/-- Products for the Portaria 426/2012 art. 8 self-assessment. -/
inductive WineProduct
  /-- products of art. 2 n.º 1 a), b) or d), not certified, pre-packaged -/
  | nonCertifiedPrepacked
  /-- certified wines and wine products (DL 94/2012 art. 6 n.º 1) -/
  | certified
  /-- spirits from wine distillates without DO/IG, subject to verification -/
  | spiritsNoDO
  /-- anything else -/
  | other
  deriving DecidableEq, Repr

/-- Source: Portaria 426/2012 [decreto] art. 8 n.º 1 e 3 (vigor 1900-01-01). The product may be paid through self-assessment: non-certified pre-packaged products of art. 2 n.º 1 a), b), d); certified wines and spirits without DO/IG excluded. -/
def selfAssessmentProduct : WineProduct → Bool
  | .nonCertifiedPrepacked => true
  | _ => false

/-- The five cumulative conditions of Portaria 426/2012 art. 8 n.º 2. -/
structure SelfAssessmentApplicant where
  requestedAdhesion : Bool
  organisedAccountsUpToDate : Bool
  wineRegistersUpToDate : Bool
  registeredWithIVV : Bool
  owesIVVLevies : Bool

/-- Source: Portaria 426/2012 [decreto] art. 8 n.º 2 (vigor 1900-01-01). Eligibility for recognition: request, organised and up-to-date accounts and wine registers, IVV registration, and no levy debts to the IVV (all cumulative). -/
def selfAssessmentEligible (a : SelfAssessmentApplicant) : Bool :=
  a.requestedAdhesion && a.organisedAccountsUpToDate && a.wineRegistersUpToDate && a.registeredWithIVV &&
    !a.owesIVVLevies

/-- Source: Portaria 426/2012 [decreto] art. 8 n.º 4 (vigor 1900-01-01). The one-year recognition is renewed automatically for another year unless a contrary notice was given at least 60 days before the end of the current year. -/
def recognitionRenewed (yearEnd : Date) (contraryNotice : Option Date) : Bool :=
  match contraryNotice with
  | none => true
  | some c => !decide (c.addDays 60 ≤ yearEnd)

/-- Source: Portaria 426/2012 [decreto] art. 8 n.º 5 e 6 (vigor 1900-01-01). The IVV graphic symbol must be on the label of the agent's products while recognised, except on packages of certified wine products from the European Union. -/
def symbolRequired (recognised certifiedFromEU : Bool) : Bool := recognised && !certifiedFromEU

/-- Source: Portaria 426/2012 [decreto] art. 11 a) (vigor 1900-01-01). Last day to hand in existing IVV seals: the fifth working day after the start of self-assessment. -/
def sealsReturnDeadline (holiday : Date → Bool) (systemStart : Date) : Date :=
  addWorkingDays holiday systemStart 5

/-- Source: Portaria 426/2012 [decreto] art. 11 b) (vigor 1900-01-01). A recognised agent complies with b) when every covered product uses the self-assessment system with the art. 8 n.º 5 symbol. -/
def article11bComplied (usesSystemOnCoveredProducts symbolOnLabels : Bool) : Bool :=
  usesSystemOnCoveredProducts && symbolOnLabels

/-- Consequences of a breach under Portaria 426/2012 art. 12. -/
inductive RecognitionSanction
  | suspension (months : Nat)
  | revocation
  deriving DecidableEq, Repr

/-- Source: Portaria 426/2012 [decreto] art. 12 (vigor 1900-01-01). A sanction is lawful only after a breach of arts. 8 to 11; a suspension must last at least one year; the alternative is revocation by the IVV. -/
def sanctionLawful (breachOfArts8to11 : Bool) : RecognitionSanction → Bool
  | .suspension m => breachOfArts8to11 && decide (12 ≤ m)
  | .revocation => breachOfArts8to11

/-! ## DL 192/1995 -/

/-- Option chosen under DL 192/95 art. 2 n.º 1. -/
inductive AllowanceOption
  /-- a) daily allowance -/
  | dailyAllowance
  /-- b) three-star hotel (or better under n.º 2) plus 70 % of the daily allowance -/
  | hotelPlus70
  deriving DecidableEq, Repr

/-- Source: DL 192/1995 [corpo] art. 2 n.º 1 e 5 (vigor 1900-01-01). Rate of the table allowance paid per day (milli-percent): 100 % in a), 70 % in b), minus 30 % per meal supplied (at most two), never below 20 %. -/
def allowanceRate (opt : AllowanceOption) (mealsSupplied : Nat) : Rate :=
  let base : Int := match opt with | .dailyAllowance => 100000 | .hotelPlus70 => 70000
  max (base - 30000 * (Nat.min mealsSupplied 2 : Nat)) 20000

/-- Source: DL 192/1995 [corpo] art. 2 n.º 1 e 5 (vigor 1900-01-01). Daily amount paid, exact in `Cents × Rate` units, for table allowance `table`. -/
def allowanceDaily (table : Cents) (opt : AllowanceOption) (mealsSupplied : Nat) : Int :=
  scaled table (allowanceRate opt mealsSupplied)

theorem floor_never_binds_daily_allowance (k : Nat) :
    allowanceRate .dailyAllowance k = 100000 - 30000 * (Nat.min k 2 : Nat) := by
  have : Nat.min k 2 ≤ 2 := Nat.min_le_right _ _
  simp only [allowanceRate]
  rw [Int.max_eq_left]
  omega

theorem floor_binds_hotel_two_meals :
    allowanceRate .hotelPlus70 2 = 20000 ∧ (70000 : Int) - 30000 * 2 < 20000 := by decide

/-- Source: DL 192/1995 [corpo] art. 3 n.º 1 e 4 (vigor 1900-01-01). Allowance for a course or traineeship abroad: halved when the school provides lodging and meals, unless an exceptional order of the Finance Minister waives the deduction (exact, `Cents × Rate`). -/
def courseAllowance (table : Cents) (schoolProvidesBoard exceptionalNoDeduction : Bool) : Int :=
  if schoolProvidesBoard && !exceptionalNoDeduction then scaled table 50000 else scaled table 100000

/-- Source: DL 192/1995 [corpo] art. 3 n.º 2, 3 e 4 (vigor 1900-01-01). Allowance actually paid when the organiser grants a subsidy or scholarship: the difference up to the allowance if the grant is lower, nothing if equal or higher; no deduction under an exceptional order. -/
def courseAllowanceWithGrant (table grant : Cents) (schoolProvidesBoard exceptionalNoDeduction : Bool) : Int :=
  let a := courseAllowance table schoolProvidesBoard exceptionalNoDeduction
  if exceptionalNoDeduction then a
  else if scaled grant 100000 < a then a - scaled grant 100000 else 0

/-- Grant plus top-up never exceeds the allowance the Government would pay (without an exceptional order), and
equals it when the grant is lower. -/
theorem grant_topup_exact (table grant : Cents) (b : Bool) :
    let a := courseAllowance table b false
    (scaled grant 100000 < a → scaled grant 100000 + courseAllowanceWithGrant table grant b false = a) ∧
    (a ≤ scaled grant 100000 → courseAllowanceWithGrant table grant b false = 0) := by
  simp only [courseAllowanceWithGrant]
  constructor
  · intro h; simp [h]; omega
  · intro h; simp; omega

/-- Source: DL 192/1995 [corpo] art. 5 (vigor 1900-01-01). Representation: lodging and meals reimbursed against receipts, only on a reasoned proposal and joint order; the allowance still paid is at least 20 % of the table (rate in milli-percent). -/
def representationRegimeValid (reasonedProposal jointOrder : Bool) (allowanceRatePaid : Rate) : Bool :=
  reasonedProposal && jointOrder && decide (20000 ≤ allowanceRatePaid)

/-- Source: DL 192/1995 [corpo] art. 9 n.º 1 e 2 (vigor 1900-01-01). An advance covering `days` days is allowed: always for a trip of determined duration; for an undetermined one only if authorised by the head of service and for at most 30 days per (renewable) authorisation. -/
def advanceAllowed (durationDetermined headAuthorised : Bool) (days : Nat) : Bool :=
  durationDetermined || (headAuthorised && decide (days ≤ 30))

/-- Source: DL 192/1995 [corpo] art. 9 n.º 2 (vigor 1900-01-01). Last day to account for the advance: 10 days after return to the residence. -/
def advanceAccountsDeadline (returnDate : Date) : Date := returnDate.addDays 10

/-! ## DL 222/1996 and DL 176/1998 -/

/-- Source: DL 222/1996 [decreto] art. 49 n.º 4 (vigor 1900-01-01). Last day to publish the organic diplomas of the services of arts. 4 to 7: 120 days from the entry into force of the decree-law (a parameter). -/
def organicDiplomasDeadline (entryIntoForce : Date) : Date := entryIntoForce.addDays 120

/-- Source: DL 222/1996 [decreto] art. 49 n.º 3 (vigor 1900-01-01). The GEPE, the Secretaria-Geral and the regional delegations keep the former organic and budgetary form until their own organic regulation is published. -/
def keepsFormerStructure (organicRegulationPublished : Bool) : Bool := !organicRegulationPublished

/-- Source: DL 176/1998 [decreto] art. 2 n.º 1 (vigor 1900-01-01). Last day for the outgoing national council of the Associação dos Arquitectos Portugueses to prepare elections, ensure functioning, install the elected bodies and render accounts: six months from entry into force (a parameter). -/
def architectsTransitionDeadline (entryIntoForce : Date) : Date := addMonths entryIntoForce 6

/-- Source: DL 176/1998 [decreto] art. 2 n.º 2 (vigor 1900-01-01). Current members of the Associação keep their registration under the new Estatuto. -/
def registrationKept (memberOfAssociacao : Bool) : Bool := memberOfAssociacao

/-! ## DL 272/1998 -/

/-- Source: DL 272/1998 [corpo] art. 3 n.º 1 e 2 (vigor 2015-10-29). ANACOM may authorise RDS operation only for a radio operator that applied with the required particulars. -/
def rdsAuthorisable (isRadioOperator applied particularsGiven : Bool) : Bool :=
  isRadioOperator && applied && particularsGiven

/-- Source: DL 272/1998 [corpo] art. 3 n.º 3 (vigor 2015-10-29). Prior ERC consultation is required iff the operation involves radiotext messages. -/
def ercConsultationForAuthorisation (usesRadiotext : Bool) : Bool := usesRadiotext

/-- Source: DL 272/1998 [corpo] art. 3 n.º 5 e art. 4 n.º 6 (vigor 2015-10-29). Last day for the ERC's binding opinion: 10 working days from receipt of ANACOM's consultation. -/
def ercOpinionDeadline (holiday : Date → Bool) (receipt : Date) : Date := addWorkingDays holiday receipt 10

/-- Source: DL 272/1998 [corpo] art. 4 n.º 2, 3, 4 e 5 (vigor 2015-10-29). A programme-channel name is admissible when the ERC was consulted, it matches the programme service designation and is shown as a fixed, non-sequential message with only tuning and identification information. -/
def channelNameAdmissible (ercConsulted matchesDesignation fixedMessage nonSequential onlyTuningInfo : Bool) :
    Bool :=
  ercConsulted && matchesDesignation && fixedMessage && nonSequential && onlyTuningInfo

/-- Offences of DL 272/98 art. 10 n.º 1. -/
inductive RdsOffence
  | a_noAuthorisation | b_nameBreach | c_noName | d_roadSafety | e_titleLimits | f_unlawfulMessages
  | g_art12Duties
  deriving DecidableEq, Repr

inductive Severity | leve | grave | muitoGrave
  deriving DecidableEq, Repr

inductive CompanySize | micro | pequena | media | grande
  deriving DecidableEq, Repr

/-- Source: DL 272/1998 [corpo] art. 10 n.º 2, 3 e 4 (vigor 2015-10-29). Classification: c) light; b), e), g) serious; a), d), f) very serious. -/
def rdsSeverity : RdsOffence → Severity
  | .c_noName => .leve
  | .b_nameBreach | .e_titleLimits | .g_art12Duties => .grave
  | .a_noAuthorisation | .d_roadSafety | .f_unlawfulMessages => .muitoGrave

/-- Source: DL 272/1998 [corpo] art. 10 n.º 5, 6 e 7 (vigor 2015-10-29). Coima frame (min, max) in cents by severity and company size. -/
def rdsCoimaFrame : Severity → CompanySize → Cents × Cents
  | .leve, .micro => (10000, 75000)
  | .leve, .pequena => (25000, 150000)
  | .leve, .media => (50000, 250000)
  | .leve, .grande => (100000, 300000)
  | .grave, .micro => (20000, 150000)
  | .grave, .pequena => (50000, 300000)
  | .grave, .media => (100000, 500000)
  | .grave, .grande => (250000, 1000000)
  | .muitoGrave, .micro => (50000, 500000)
  | .muitoGrave, .pequena => (125000, 750000)
  | .muitoGrave, .media => (250000, 1250000)
  | .muitoGrave, .grande => (500000, 2500000)

/-- Source: DL 272/1998 [corpo] art. 10 n.º 1 a 7 (vigor 2015-10-29). A coima is within the frame of the offence for the company size. -/
def rdsCoimaValid (o : RdsOffence) (s : CompanySize) (amount : Cents) : Bool :=
  let f := rdsCoimaFrame (rdsSeverity o) s
  decide (f.1 ≤ amount) && decide (amount ≤ f.2)

/-- Source: DL 272/1998 [corpo] art. 10 n.º 8 (vigor 2015-10-29). Accessory suspension of the RDS authorisation: at most two years (24 months). -/
def rdsSuspensionValid (months : Nat) : Bool := decide (months ≤ 24)

def sevRank : Severity → Nat | .leve => 0 | .grave => 1 | .muitoGrave => 2
def sizeRank : CompanySize → Nat | .micro => 0 | .pequena => 1 | .media => 2 | .grande => 3

/-- Every frame is non-empty, and both ends rise (weakly) with severity and with company size. -/
theorem frames_monotone :
    ∀ v w : Severity, ∀ s t : CompanySize,
      (rdsCoimaFrame v s).1 ≤ (rdsCoimaFrame v s).2 ∧
      (sevRank v ≤ sevRank w → sizeRank s ≤ sizeRank t →
        (rdsCoimaFrame v s).1 ≤ (rdsCoimaFrame w t).1 ∧ (rdsCoimaFrame v s).2 ≤ (rdsCoimaFrame w t).2) := by
  intro v w s t
  cases v <;> cases w <;> cases s <;> cases t <;> decide

/-- Authority under DL 272/98 art. 11. -/
inductive RdsAuthority | anacom | erc
  deriving DecidableEq, Repr

/-- Source: DL 272/1998 [corpo] art. 11 n.º 1 e 2 (vigor 2015-10-29). The ERC instructs and fines offence f); ANACOM all others. -/
def rdsCompetentAuthority : RdsOffence → RdsAuthority
  | .f_unlawfulMessages => .erc
  | _ => .anacom

/-- Source: DL 272/1998 [corpo] art. 11 n.º 3 (vigor 2015-10-29). Share of a coima going to the State (60 %), exact in `Cents × Rate` units. -/
def coimaStateShare (amount : Cents) : Int := scaled amount 60000

/-- Source: DL 272/1998 [corpo] art. 11 n.º 3 (vigor 2015-10-29). Share going to the competent authority (ANACOM or ERC) (40 %), exact in `Cents × Rate` units. -/
def coimaAuthorityShare (amount : Cents) : Int := scaled amount 40000

theorem coima_shares_total (amount : Cents) :
    coimaStateShare amount + coimaAuthorityShare amount = scaled amount 100000 := by
  unfold coimaStateShare coimaAuthorityShare scaled; omega

/-! ## DL 106/2005 -/

/-- Source: DL 106/2005 [decreto] art. 2 n.º 1 (vigor 1900-01-01). A vegetable fat is solid at 20 ºC; an oil is the liquid one. Returns `true` for "gordura", `false` for "óleo". -/
def isFatNotOil (solidAt20C : Bool) : Bool := solidAt20C

/-- Source: DL 106/2005 [decreto] art. 2 n.º 5 (vigor 1900-01-01). Rapeseed oil may be used for human food only if its erucic acid content (milli-percent) is not above 2 %. -/
def rapeseedOilAllowed (erucicContent : Rate) : Bool := decide (erucicContent ≤ 2000)

/-- Source: DL 106/2005 [decreto] art. 6 (vigor 1900-01-01). Oil for fish canning: freezing point (tenths of ºC) at most 5 ºC, and no reversion of aroma or flavour even after 120 ºC for two hours in a closed environment. -/
def fishCanningOilAllowed (freezingPointTenthsC : Int) (reversionAfter120C2h : Bool) : Bool :=
  decide (freezingPointTenthsC ≤ 50) && !reversionAfter120C2h

/-- Oil kinds relevant for DL 106/2005 art. 12. -/
inductive OilKind
  | cartamoEstreme | girassolEstreme | oleoAlimentar | palmFraction | otherFatOrOil
  deriving DecidableEq, Repr

/-- Mandatory mentions in the sales name. -/
structure SalesNameMentions where
  methodOfObtaining : Bool      -- "Refinado(a)" / "Virgem" (a))
  highOleic : Bool              -- "alto teor em ácido oleico" (c))
  linolenicAbove2 : Bool        -- "teor em ácido linolénico superior a 2%" (d))
  containsRefinedOils : Bool    -- "contém óleos vegetais refinados" (e))
  deriving DecidableEq, Repr

/-- Source: DL 106/2005 [decreto] art. 12 (vigor 2006-01-25). Mentions required in the sales name: method of obtaining for the fats and oils of art. 2 n.os 2 and 3; "alto teor em ácido oleico" for high-oleic safflower or sunflower oil; for "óleo alimentar", "contém óleos vegetais refinados" and, above 2 % linolenic acid (milli-percent), that mention too. -/
def requiredMentions (k : OilKind) (highOleic : Bool) (linolenic : Rate) : SalesNameMentions :=
  { methodOfObtaining := k != .oleoAlimentar
    highOleic := (k == .cartamoEstreme || k == .girassolEstreme) && highOleic
    linolenicAbove2 := k == .oleoAlimentar && decide (linolenic > 2000)
    containsRefinedOils := k == .oleoAlimentar }

/-- Accessory sanctions of DL 106/2005 art. 17 n.º 1. -/
inductive AccessorySanction
  | a_lossOfObjects | b_professionBan | c_subsidyLoss | d_fairsBan | e_tendersBan | f_closure | g_licenceSuspension
  deriving DecidableEq, Repr

/-- Source: DL 106/2005 [decreto] art. 17 n.º 2 (vigor 1900-01-01). Maximum duration (months from res judicata) of an accessory sanction: 24 for b) to g); none for a) (loss of objects is not timed). -/
def accessoryMaxMonths : AccessorySanction → Option Nat
  | .a_lossOfObjects => none
  | _ => some 24

/-- Source: DL 106/2005 [decreto] art. 17 n.º 1 e 2 (vigor 1900-01-01). An accessory sanction of the given duration is lawful (cumulated with a coima, per gravity and fault) when within the cap. -/
def accessoryValid (s : AccessorySanction) (months : Nat) : Bool :=
  match accessoryMaxMonths s with
  | none => true
  | some m => decide (months ≤ m)

/-- Source: DL 106/2005 [decreto] art. 20 (vigor 1900-01-01). A product may be marketed if it complies with the decree-law, or, during the 12 months after its entry into force (a parameter), with Portaria 928/98. -/
def marketingAllowed (entryIntoForce today : Date) (compliesNewRules compliesPortaria928 : Bool) : Bool :=
  compliesNewRules || (compliesPortaria928 && decide (today < addMonths entryIntoForce 12))

/-! ## DL 282/2009 -/

/-- Source: DL 282/2009 [corpo] art. 6 n.º 4 e 5 (vigor 1900-01-01). The option for an individual employment contract is valid when made by written, individual, irrevocable declaration within one year of the notification (or of the publication of the lists). -/
def optionValid (trigger declaration : Date) (writtenIndividual : Bool) : Bool :=
  writtenIndividual && decide (trigger ≤ declaration) && decide (declaration ≤ addMonths trigger 12)

/-- Source: DL 282/2009 [corpo] art. 7 (vigor 1900-01-01). Minimum initial share capital of the Cooperativa António Sérgio (cents): 200 000 €. -/
def casMinCapital : Cents := 20000000

/-- Source: DL 282/2009 [corpo] art. 7 (vigor 1900-01-01). The minimum capital is represented by 200 titles of 1 000 € each. -/
def casTitles : Nat := 200
def casTitleValue : Cents := 100000

theorem cas_capital_consistent : (casTitles : Int) * casTitleValue = casMinCapital := by decide

/-- Source: DL 282/2009 [corpo] art. 9 n.º 2 (vigor 1900-01-01). The State's participation may never fall below 60 % of the share capital. -/
def stateShareValid (stateCapital totalCapital : Int) : Bool :=
  decide (60 * totalCapital ≤ 100 * stateCapital)

/-- A State subscription of an increase never breaks the 60 % rule (the State may always subscribe). -/
theorem state_increase_keeps_valid (s t d : Int) (hd : 0 ≤ d) (h : stateShareValid s t = true) : stateShareValid (s + d) (t + d) = true := by
  simp only [stateShareValid, decide_eq_true_eq] at *; omega

/-- An alienation of `x` of the State's capital to others is lawful iff the remaining share is at least 60 %. -/
theorem alienation_bound (s t x : Int) :
    stateShareValid (s - x) t = true ↔ 100 * x ≤ 100 * s - 60 * t := by
  simp only [stateShareValid, decide_eq_true_eq]; omega

end Law.Acts.Varios.P1850
