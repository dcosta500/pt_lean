import Law.Common
import Law.Prazos.Auxiliares
import Law.Prazos.Suspensos

/-!
# DL 152-D/2017 (RJGFEFR, gestão de fluxos específicos de resíduos), arts. 11-16 and 18: entidades gestoras

## Articles formalized
* art. 11: n.º 1 legal nature, n.º 2 composition (70 %), n.º 3 180-day term to dispose of holdings, n.º 4 reserve limit set by
  the licence, n.º 5 what the reserves are, n.º 6 reserve band 10 %-40 % (and 10 % in the first year), n.ºs 7-8 old surpluses,
  n.ºs 9-11 ban on distributing results and the order in which positive results are used, n.º 17 b) 10 working days to
  publish tender results.
* art. 12: n.º 1 h) awareness spending (7,5 % / 1,5 %), i) R&D 2 % and reuse 0,5 %, j) k) l) o) reporting dates, r) 10
  working days to report termination of contracts; n.º 3 30 % concerted share.
* art. 13: n.º 1 adequacy of the collection network, n.º 2 two-or-more components, n.º 4 a) b)
  f) one-for-one take-back, small WEEE in shops of at least 400 m2, three-year register, n.º 5 exemption, n.ºs 8, 10, 11
  batteries, n.ºs 15-17 distance sales.
* art. 14: n.º 4 specific conditions may not cost more than the standard fee, n.ºs 5-6 120-day export declaration,
  n.ºs 8, 10 invoice itemisation (tyres / portable batteries).
* art. 15: n.º 2 structure of the financial-contribution formula, n.º 3 content of the model, n.ºs 6, 8 DGAE deadlines,
  n.º 9 variation above 10 %, n.º 11 publication and 30-day notice, n.º 15 no extra charges, n.º 16 revocation ground.
* art. 16: n.º 1 licence term (10 years + 1), n.ºs 3-4, 18 conditions for a candidate, n.º 5-6 and 10 application contents,
  n.ºs 7, 9 decision deadlines (150 / 190 days), n.º 11 caution = 0,05 of first-year revenue, n.º 12 30 days to post it,
  n.º 13 revision above 10 %, n.º 15 revocation ground.
* art. 18: n.º 1 when the allocation/compensation mechanism applies, n.º 2 who defines it, n.º 3 cap of 1 % on the annual
  contribution, n.ºs 5, 6 collection dates, n.ºs 7, 10 15-day payment terms, n.ºs 11, 12 execution and replenishment of the
  caution.

## Modelling choices and readings
* Money is `Cents`, percentages are milli-percent (70 % = `70000`, 0,05 = 5 % = `5000`). Exact arithmetic: a percentage of
  an amount is kept as `amount * rate` (units of 10⁻⁵ cent), compared with `amount * 100000`; the statute gives no rounding.
* Periods: the day of the event is not counted. The rule of the act is in the header of `P001`. They
  run in working days where the article says so (arts. 11 n.º 17 b) and 12 n.º 1 r), with the
  calendar as a parameter) and where DGAE decides without «consecutivos» (art. 15 n.ºs 6 and 8, DL
  4/2015 [anexo] art. 87 c)). A term of working days ends on its last working day, and not on the
  weekend or holiday that follows it.
* The opinion of art. 16 n.º 7 («150 dias consecutivos») and the decision of n.º 9 (190 days, more
  than six months: art. 87 d) of the same act) run in consecutive days, and their end passes to the
  next day on which the service is open (art. 87 f)).
* The others are not periods of a procedure: consecutive days or fixed dates, whose end passes from
  a Sunday or holiday (Código Civil, arts. 279 e) and 296). The notice of 30 days of art. 15 n.º 11
  is counted back and does not pass.
* Art. 16 n.º 12: the 30 days for the caution are consecutive, because the licence has been given
  and the caution is a condition of it. Other reading: a period of the procedure, in working days.
* Art. 18 n.ºs 7 and 10: «15 dias» are 15 days, to the letter, and not the two weeks of
  `Law.Prazos.fimDoPrazo`. Other reading, of the Código Civil, art. 279 d): 14 days.
* Arts. 12 n.º 1 r) and 16 n.º 12: who acts before the event is in time. The contracts end on 1
  January (art. 10 n.º 4), so the end is known before it.
* Judgments (conflict of interest, "motivo", adequacy, "deficiências significativas") are `Bool` inputs.
* Art. 11 n.º 5: "o saldo entre capitais próprios ... e o capital social ou subscrito, as reservas legais e as reservas
  estatutárias" is read as equity minus all three (`reservesBase`); the narrower reading subtracts only the capital
  (`reservesBaseCapitalOnly`); `reserves_readings_differ`.
* Art. 11 n.º 10: the three uses are read as a priority order: first reinforce the reserves up to the n.º 6 maximum; the
  remainder goes to b) if the licence targets are not assured, to c) if they are (`allocateResult`).
  The article does not write «first»; the reading comes from «até perfazer o limite máximo». Art.
  30-Q n.º 8 has the same text, and `P004` only lists the uses that apply (`usosAplicaveis`), which
  is true in both readings.
* Art. 12 n.º 3 and n.º 4 refer to "alínea i)" and "alínea j)" of n.º 1 for the awareness and R&D budgets, but in the text
  those budgets are al. h) and al. i) (al. i) is R&D/reuse, al. j) the annual report). Read as the obviously intended
  al. h) and al. i); the literal reading would apply "30 %" to the R&D/reuse budget. Not a finding: the intent is clear.
* Art. 12 n.º 1 h): the reduction to 1,5 % is a faculty ("podendo") available when all targets are met; the floor is
  therefore 7,5 % or, if all targets are met, 1,5 % (`awarenessFloor`).
* Art. 13 n.ºs 10-11: n.º 10 ties the take-back of vehicle batteries to supplying a new one; n.º 11 says that for private
  non-commercial vehicles the return is free and does not depend on buying a new one. Read n.º 11 as the special rule that
  prevails (`batteryTakeBack`); `battery_readings_differ` gives the case where the two paragraphs read alone disagree.
* Art. 15 n.º 9 and art. 16 n.º 13: a variation is measured relative to the previous value; "superior a 10 %" is strict
  (`exceedsTenPercent`). With a previous value of 0 any change exceeds it.
* Art. 11 n.º 3: the entry-into-force date is a parameter (the term is spent for existing entities).

## Findings
None.

## Left out
Competences and procedure (art. 11 n.ºs 12-16, 18; art. 12 n.ºs 2, 4-5, 11-12 and the descriptive alíneas a)-g), m), n), p), q);
art. 13 n.ºs 6, 7, 9, 12-14; art. 14 n.ºs 1-3, revoked paragraphs; art. 15 n.ºs 1, 4, 5, 7, 10, 14; art. 16 n.ºs 2, 8, 14, 16, 17;
art. 18 n.ºs 4, 8, 9), and the content of the n.º 4 differentiation criteria of art. 15, which turns on judgment.
Rules that are a single fact: no contract with an operator may block the access of others (art. 11
n.º 20); delivery is free for the holder, except for packaging waste of professional or industrial
use (art. 13 n.º 3); producers of oils entirely consumed in the process may be exempted by order
(art. 14 n.º 11).
-/

namespace Law.Acts.DL_152_D_2017.P002

open Law
open Law.Prazos (calendario cpaEnd dentroDeDiasUteis emFalta fimDiasUteis fimDoPrazo passaFim)

/-! ## Helpers -/

/-- `t` plus `k` years, day clamped to the end of the month. -/
def addYears (t : Date) (k : Nat) : Date := ⟨t.y + k, t.m, min t.d (Date.daysInMonth (t.y + k) t.m)⟩

/-- `t` is not before `start` nor after the last of `n` consecutive days, passed from a Sunday or
holiday. -/
def withinDays (start t : Date) (n : Nat) : Bool := decide (start ≤ t ∧ t ≤ fimDoPrazo start n)

/-- Last of `n` consecutive days of a period of the administrative procedure. If the service is
closed on it, it passes to the next working day.
Source: DL 4/2015 [anexo] art. 87 b), f) (vigor 1900-01-01). -/
def fimConsecutivos (inicio : Date) (n : Nat) : Date :=
  Date.ofDays (cpaEnd calendario true inicio.toDays n)

/-- `t` is not before `start` nor after the last of the `n` working days that follow it. -/
def withinWorkingDays (cal : Nat → Bool) (start t : Date) (n : Nat) : Bool :=
  decide (start ≤ t) && dentroDeDiasUteis cal start n t

/-- Ten working days from Friday, 30 October 2026, end on Friday, 13 November. Neither Saturday
the 14th nor Sunday the 15th is still within them. -/
example : [13, 14, 15].map (fun d =>
    withinWorkingDays calendario.biz ⟨2026, 10, 30⟩ ⟨2026, 11, d⟩ 10) = [true, false, false] := by
  decide +kernel

/-- `x` is at least `r` milli-percent of `base`. -/
def atLeastRate (x base : Cents) (r : Rate) : Bool := decide (x * 100000 ≥ base * r)

/-- `x` is at most `r` milli-percent of `base`. -/
def atMostRate (x base : Cents) (r : Rate) : Bool := decide (x * 100000 ≤ base * r)

/-- The change from `old` to `new` is strictly more than 10 % of `old`. -/
def exceedsTenPercent (old new : Cents) : Bool :=
  decide ((new - old).natAbs * 100 > old.natAbs * 10)

/-! ## Article 11 -/

/-- Facts about the make-up of an entidade gestora (art. 11 n.º 2). -/
structure Composition where
  /-- share of the capital held by producers / embaladores, milli-percent -/
  capitalShare : Rate
  /-- share of the voting rights held by producers / embaladores, milli-percent -/
  votingShare : Rate
  /-- constituted by entities that the producers/embaladores constituted -/
  throughConstituted : Bool
  /-- representativity of producers/embaladores in those entities, milli-percent -/
  representativity : Rate
  /-- integrates entities whose activity may generate conflicts of interest (e.g. waste operators) -/
  conflictingEntity : Bool

/-- Source: DL 152-D/2017 [decreto] art. 11 n.º 1 (vigor 2024-05-18). Private-law legal person of associative or corporate nature. -/
def legalNatureOk (privateLawEntity association company : Bool) : Bool :=
  privateLawEntity && (association || company)

/-- Source: DL 152-D/2017 [decreto] art. 11 n.º 2 (vigor 2024-05-18). Producers/embaladores hold 70 % of capital and voting rights,
or constituted entities in which their representativity is at least 70 %; no entity with conflicting activity. -/
def compositionOk (c : Composition) : Bool :=
  ((decide (c.capitalShare ≥ 70000) && decide (c.votingShare ≥ 70000)) ||
    (c.throughConstituted && decide (c.representativity ≥ 70000))) && !c.conflictingEntity

/-- Source: DL 152-D/2017 [decreto] art. 11 n.º 3 (vigor 2024-05-18). A financial holding in other entities is tolerated only until 180
days after the entry into force of the decree-law. -/
def holdingsOk (hasHoldings : Bool) (entryIntoForce today : Date) : Bool :=
  !hasHoldings || decide (today ≤ fimDoPrazo entryIntoForce 180)

/-- Source: DL 152-D/2017 [decreto] art. 11 n.º 4 (vigor 2024-05-18). Reserves are held up to the limit set in the licence. -/
def reserveWithinLicenceLimit (reserve licenceLimit : Cents) : Bool := decide (reserve ≤ licenceLimit)

/-- Source: DL 152-D/2017 [decreto] art. 11 n.º 5 (vigor 2024-05-18). Reserves = equity minus share capital, legal reserves and
statutory reserves. -/
def reservesBase (equity capital legalReserves statutoryReserves : Cents) : Cents :=
  equity - capital - legalReserves - statutoryReserves

/-- Source: DL 152-D/2017 [decreto] art. 11 n.º 5 (vigor 2024-05-18). Narrower reading: only the share capital is deducted. -/
def reservesBaseCapitalOnly (equity capital : Cents) : Cents := equity - capital

/-- Source: DL 152-D/2017 [decreto] art. 11 n.º 6 (vigor 2024-05-18). Reserves between 10 % and 40 % of the previous year's
expenses; in the first year of the licence exactly 10 % of the budgeted expenses of that year. -/
def reserveInBand (firstYear : Bool) (prevYearExpenses budgetedExpenses reserve : Cents) : Bool :=
  if firstYear then decide (reserve * 100000 = budgetedExpenses * 10000)
  else atLeastRate reserve prevYearExpenses 10000 && atMostRate reserve prevYearExpenses 40000

/-- Source: DL 152-D/2017 [decreto] art. 11 n.º 7 (vigor 2024-05-18). Old-licence surpluses go first to the reserves of the
new licence; n.º 8: what exceeds the maximum reserve goes into the art. 15 formula. Returns (to reserves, to the formula). -/
def surplusSplit (surplus maxReserve : Cents) : Cents × Cents :=
  let toReserves := max 0 (min surplus maxReserve)
  (toReserves, surplus - toReserves)

/-- Source: DL 152-D/2017 [decreto] art. 11 n.ºs 9 and 11 (vigor 2024-05-18). Distribution of results, dividends or profits is
forbidden, except on liquidation for loss of object (cassação or end of the licence). -/
def distributionPermitted (liquidationForLossOfObject : Bool) : Bool := liquidationForLossOfObject

/-- How a positive net result is used (art. 11 n.º 10). -/
structure ResultsUse where
  toReserves : Cents
  toTargetActions : Cents
  toLowerContribution : Cents
  deriving DecidableEq

/-- Source: DL 152-D/2017 [decreto] art. 11 n.º 10 (vigor 2024-05-18). Positive result: a) top up the reserves to the n.º 6 maximum;
the rest to b) actions for the licence targets if not assured, or c) a lower financial contribution if assured. -/
def allocateResult (result reserve maxReserve : Cents) (targetsAssured : Bool) : ResultsUse :=
  let toRes := max 0 (min result (maxReserve - reserve))
  let rest := result - toRes
  if targetsAssured then ⟨toRes, 0, rest⟩ else ⟨toRes, rest, 0⟩

/-- Source: DL 152-D/2017 [decreto] art. 11 n.º 17 b) (vigor 2024-05-18). Tender results are published within 10 working days
after the tender closes. -/
def tenderResultsOnTime (cal : Nat → Bool) (closing published : Date) : Bool :=
  withinWorkingDays cal closing published 10

/-! ## Article 12 -/

/-- Source: DL 152-D/2017 [decreto] art. 12 n.º 1 h) (vigor 2024-05-18). Minimum yearly awareness spend: 7,5 % of the budgeted annual
income, reducible to 1,5 % when all targets are met. -/
def awarenessFloor (allTargetsMet : Bool) : Rate := if allTargetsMet then 1500 else 7500

/-- Source: DL 152-D/2017 [decreto] art. 12 n.º 1 h) (vigor 2024-05-18). The awareness spend reaches the floor. -/
def awarenessSpendOk (spend budgetedIncome : Cents) (allTargetsMet : Bool) : Bool :=
  atLeastRate spend budgetedIncome (awarenessFloor allTargetsMet)

/-- Source: DL 152-D/2017 [decreto] art. 12 n.º 1 i) (vigor 2024-05-18). Yearly R&D spend at least 2 % and reuse / preparation
for reuse (when applicable) at least 0,5 % of the budgeted annual income. -/
def rdAndReuseSpendOk (rd reuse budgetedIncome : Cents) (reuseApplicable : Bool) : Bool :=
  atLeastRate rd budgetedIncome 2000 && (!reuseApplicable || atLeastRate reuse budgetedIncome 500)

/-- Source: DL 152-D/2017 [decreto] art. 12 n.º 3 (vigor 2024-05-18). At least 30 % of the awareness budget goes to actions
concerted among managing entities of the same flow (read as the al. h) budget). -/
def concertedShareOk (concerted awarenessBudget : Cents) : Bool :=
  atLeastRate concerted awarenessBudget 30000

/-- Source: DL 152-D/2017 [decreto] art. 12 n.º 1 j), k), l) (vigor 2024-05-18). Annual activity report, audited accounts and
summary report: by 15 April of the year following the one reported. -/
def annualReportDeadline (reportedYear : Nat) : Date := passaFim ⟨reportedYear + 1, 4, 15⟩

/-- Source: DL 152-D/2017 [decreto] art. 12 n.º 1 o) (vigor 2024-05-18). SIRER: interim report on the first semester by 31 July. -/
def sirerInterimDeadline (year : Nat) : Date := passaFim ⟨year, 7, 31⟩

/-- Source: DL 152-D/2017 [decreto] art. 12 n.º 1 o) (vigor 2024-05-18). SIRER annual report by 15 April of the next year. -/
def sirerAnnualDeadline (reportedYear : Nat) : Date := passaFim ⟨reportedYear + 1, 4, 15⟩

/-- Source: DL 152-D/2017 [decreto] art. 12 n.º 1 j), k), l), o) (vigor 2024-05-18). A report is on time when filed no later than its deadline. -/
def filedOnTime (filed deadline : Date) : Bool := decide (filed ≤ deadline)

/-- Source: DL 152-D/2017 [decreto] art. 12 n.º 1 r) (vigor 2024-05-18). APA and DGAE are told of
the end of a contract with a producer, embalador or supplier within 10 working days, or earlier. -/
def contractEndNotifiedOnTime (cal : Nat → Bool) (ended notified : Date) : Bool :=
  dentroDeDiasUteis cal ended 10 notified

/-- A contract that ends on 1 January 2026: told on 18 December, on 16 January (the tenth working
day, as the 1st is a holiday) and on the 19th. -/
example : [⟨2025, 12, 18⟩, ⟨2026, 1, 15⟩, ⟨2026, 1, 16⟩].map
    (contractEndNotifiedOnTime calendario.biz ⟨2026, 1, 1⟩) = [true, true, false] := by
  decide +kernel

/-! ## Article 13 -/

/-- Source: DL 152-D/2017 [decreto] art. 13 n.º 1 (vigor 2024-05-18). The network is adequate when it meets all five minimum
requirements a) to e). -/
def networkAdequate (territorialCoverage easyAccess correctSorting promotesReuseRecovery preventsRisks : Bool) : Bool :=
  territorialCoverage && easyAccess && correctSorting && promotesReuseRecovery && preventsRisks

/-- Components that may make up the network (art. 13 n.º 2). -/
structure NetworkComponents where
  municipalities : Bool
  distributors : Bool
  ownCollectionPoints : Bool
  collectionCentres : Bool
  treatmentOperators : Bool

/-- Source: DL 152-D/2017 [decreto] art. 13 n.º 2 (vigor 2024-05-18). The network combines two or more of the five listed components. -/
def networkStructureOk (c : NetworkComponents) : Bool :=
  decide ([c.municipalities, c.distributors, c.ownCollectionPoints, c.collectionCentres, c.treatmentOperators].countP id ≥ 2)

/-- Source: DL 152-D/2017 [decreto] art. 13 n.º 4 a) (vigor 2024-05-18). Traders of EEE must take back WEEE free from private users,
one for one, when supplying a new EEE, if equivalent and with the same functions. -/
def weeeOneForOneRequired (privateUser suppliesNewEEE equivalentSameFunctions : Bool) : Bool :=
  privateUser && suppliesNewEEE && equivalentSameFunctions

/-- Source: DL 152-D/2017 [decreto] art. 13 n.º 5 (vigor 2024-05-18). A trader is exempt from the small-WEEE duty only if an
assessment shows the alternative systems are equally effective and APA approves. -/
def smallWEEEExempt (assessmentShowsEquallyEffective approvedByAPA : Bool) : Bool :=
  assessmentShowsEquallyEffective && approvedByAPA

/-- Source: DL 152-D/2017 [decreto] art. 13 n.º 4 b) (vigor 2024-05-18). Shops with at least 400 m2 of EEE sales area must
receive free, with no purchase, WEEE with no external dimension above 25 cm (250 mm), unless exempt under n.º 5. -/
def smallWEEEDuty (salesAreaM2 largestExternalDimensionMm : Nat) (exempt : Bool) : Bool :=
  decide (salesAreaM2 ≥ 400) && decide (largestExternalDimensionMm ≤ 250) && !exempt

/-- Source: DL 152-D/2017 [decreto] art. 13 n.º 4 f) (vigor 2024-05-18). The register of take-back requests is kept at least
three years. -/
def takeBackRecordKeptLongEnough (recorded keptUntil : Date) : Bool := decide (addYears recorded 3 ≤ keptUntil)

/-- Kinds of battery (art. 13 n.ºs 8, 10, 11). -/
inductive BatteryKind where
  | portable
  | industrial
  | vehicle
  deriving DecidableEq

/-- What the trader owes when a battery is returned. -/
structure TakeBackTerms where
  mustAccept : Bool
  /-- the statute guarantees the return is free of charge -/
  guaranteedFree : Bool
  /-- acceptance may be tied to supplying a new battery (one for one) -/
  mayRequireNewPurchase : Bool
  deriving DecidableEq

/-- Source: DL 152-D/2017 [decreto] art. 13 n.ºs 8, 10, 11 (vigor 2024-05-18). Portable: always accepted, free, no purchase;
industrial and vehicle batteries from private end users: accepted one for one on supplying a new one; vehicle batteries of
private non-commercial vehicles: free and independent of buying a new one (n.º 11 prevails over n.º 10). -/
def batteryTakeBack (k : BatteryKind) (privateEndUser privateNonCommercialVehicle : Bool) : TakeBackTerms :=
  match k with
  | .portable => ⟨true, true, false⟩
  | .industrial => ⟨privateEndUser, false, true⟩
  | .vehicle =>
    if privateNonCommercialVehicle then ⟨true, true, false⟩ else ⟨privateEndUser, false, true⟩

/-- Source: DL 152-D/2017 [decreto] art. 13 n.º 10 (vigor 2024-05-18). Industrial and vehicle batteries read on n.º 10 alone. -/
def batteryTakeBackN10Only (privateEndUser : Bool) : TakeBackTerms := ⟨privateEndUser, false, true⟩

/-- Source: DL 152-D/2017 [decreto] art. 13 n.ºs 15, 17 (vigor 2024-05-18). Distance sellers of EEE, tyres and portable batteries
must clearly inform the consumer at purchase of the free one-for-one take-back and assure it on request. -/
def distanceSellerCompliant (sellsEEETyresOrPortableBatteries informedClearlyAtPurchase assuresTakeBack : Bool) : Bool :=
  !sellsEEETyresOrPortableBatteries || (informedClearlyAtPurchase && assuresTakeBack)

/-! ## Article 14 -/

/-- Flows that art. 14 treats differently. -/
inductive Flow where
  | packaging
  | eee
  | portableBatteries
  | otherBatteries
  | tyres
  | oils
  | other
  deriving DecidableEq

/-- Source: DL 152-D/2017 [decreto] art. 14 n.º 4 (vigor 2024-05-18). Specific conditions agreed with a producer may not make it pay
more than the n.º 2 standard financial contribution. -/
def specificConditionOk (agreed standard : Cents) : Bool := decide (agreed ≤ standard)

/-- Source: DL 152-D/2017 [decreto] art. 14 n.ºs 5, 6 (vigor 2024-05-18). The contribution is not charged / is refunded if the
declaration of transfer out of the country is presented within 120 days of the commercial transaction; otherwise (n.º 6) it
must be paid. -/
def exportDeclarationInTime (transaction : Date) (declaration : Option Date) : Bool :=
  match declaration with
  | some d => withinDays transaction d 120
  | none => false

/-- Source: DL 152-D/2017 [decreto] art. 14 n.º 6 (vigor 2024-05-18). Without a timely declaration the contribution is payable. -/
def contributionPayable (transaction : Date) (declaration : Option Date) : Bool :=
  !exportDeclarationInTime transaction declaration

/-- Whether the invoice must, may or must not show the contribution. -/
inductive InvoiceRule where
  | mustShow
  | mustNotShow
  | notRegulated
  deriving DecidableEq

/-- Source: DL 152-D/2017 [decreto] art. 14 n.ºs 8, 10 (vigor 2024-05-18). Tyres: the contribution is a separate invoice item along
the chain and to consumers; portable batteries: it must not be itemised. -/
def invoiceRule : Flow → InvoiceRule
  | .tyres => .mustShow
  | .portableBatteries => .mustNotShow
  | _ => .notRegulated

/-! ## Article 15 -/

/-- Source: DL 152-D/2017 [decreto] art. 15 n.º 2 (vigor 2024-03-27). Financial contribution = operating costs + non-operating costs
+ reserves - other income. -/
def financialContribution (operating nonOperating reserves otherIncome : Cents) : Cents :=
  operating + nonOperating + reserves - otherIncome

/-- Source: DL 152-D/2017 [decreto] art. 15 n.º 3 (vigor 2024-03-27). The model must contain the principles (a), the breakdown of costs
and income (b), the outlook of the flow (c) and the forecast results and equity (d). -/
def modelContentComplete (principles breakdown outlook forecast : Bool) : Bool :=
  principles && breakdown && outlook && forecast

/-- Source: DL 152-D/2017 [decreto] art. 15 n.º 6 (vigor 2024-03-27). DGAE gives its view on the model within 45 days. -/
def modelOpinionDeadline (submitted : Date) : Date := fimDiasUteis submitted 45

/-- Source: DL 152-D/2017 [decreto] art. 15 n.º 8 (vigor 2024-03-27). DGAE gives its view on an update proposal within 15 days. -/
def updateOpinionDeadline (submitted : Date) : Date := fimDiasUteis submitted 15

/-- Both submitted on 2 March 2026. -/
example : modelOpinionDeadline ⟨2026, 3, 2⟩ = ⟨2026, 5, 6⟩ ∧
    updateOpinionDeadline ⟨2026, 3, 2⟩ = ⟨2026, 3, 23⟩ := by
  decide +kernel

/-- Source: DL 152-D/2017 [decreto] art. 15 n.º 9 (vigor 2024-03-27). If an update raises or lowers a value by more than 10 % per
material, category or chemical system, the entity must show the economic balance (grounds, forecast results for n and n+1,
forecast equity for n and n+1). -/
def updateDossierOk (oldValue newValue : Cents) (grounds forecastResults forecastEquity : Bool) : Bool :=
  !exceedsTenPercent oldValue newValue || (grounds && forecastResults && forecastEquity)

/-- Source: DL 152-D/2017 [decreto] art. 15 n.º 11 (vigor 2024-03-27). New values are published within 3 days of DGAE approval and
communicated to members at least 30 days before they apply. -/
def updateNoticeOk (approval published communicated applies : Date) : Bool :=
  withinDays approval published 3 && decide (communicated.addDays 30 ≤ applies)

/-- Source: DL 152-D/2017 [decreto] art. 15 n.º 15 (vigor 2024-03-27). Nothing may be charged beyond the financial contribution,
except the art. 30.º-E deposit. -/
def totalChargeOk (charged contribution deposit : Cents) : Bool := decide (charged ≤ contribution + deposit)

/-- Source: DL 152-D/2017 [decreto] art. 15 n.º 16 (vigor 2024-03-27). Not submitting, or not
getting approved, the model is a ground for revoking the licence. The article sets no day for
submitting it, and `approved` is false only once approval was refused: until then nothing has
failed. -/
def modelGroundForRevocation (submitted approved : Bool) : Bool := !submitted || !approved
/-! ## Article 16 -/

/-- Source: DL 152-D/2017 [decreto] art. 16 n.º 1 (vigor 2024-05-18). Licences last at most 10 years, exceptionally extended by one
year by reasoned decision. -/
def licenceTermOk (years : Nat) (extendedByDecision : Bool) : Bool :=
  decide (years ≤ if extendedByDecision then 11 else 10)

/-- Source: DL 152-D/2017 [decreto] art. 16 n.ºs 3, 18 (vigor 2024-05-18). A candidate must show technical and financial capacity,
and may not be one that showed significant or persistent failings under a previous licence (repeated target failure
attributable to it, or technical bankruptcy in the last two years). -/
def candidateEligible (technicalCapacity financialCapacity significantOrPersistentFailings : Bool) : Bool :=
  technicalCapacity && financialCapacity && !significantOrPersistentFailings

/-- Source: DL 152-D/2017 [decreto] art. 16 n.º 4 (vigor 2024-05-18). For several flows the art. 11 n.º 2 composition requirement
holds for each flow individually. -/
def compositionPerFlowOk (flows : List Composition) : Bool := flows.all compositionOk

/-- The items the caderno de encargos must contain (art. 16 n.º 6 a) to o)). -/
inductive CadernoItem where
  | registryCertificateAndStatutes
  | staffAndTechnicalSkills
  | temporalAndTerritorialScope
  | rulesForMembers
  | rulesForDisclosureToMembers
  | productTypesAndTechnicalFeatures
  | forecastQuantitiesPlacedOnMarket
  | forecastQuantitiesCollected
  | yearlyTargets
  | collectionNetworkDefinition
  | correctTreatmentAndTechnicalFollowUp
  | coordinationWithOtherParties
  | coordinationWithOtherManagingEntities
  | forecastResultsForLicencePeriod
  | forecastEquityForLicencePeriod
  deriving DecidableEq

/-- Source: DL 152-D/2017 [decreto] art. 16 n.º 6 (vigor 2024-05-18). All fifteen items a) to o). -/
def requiredCadernoItems : List CadernoItem :=
  [.registryCertificateAndStatutes, .staffAndTechnicalSkills, .temporalAndTerritorialScope, .rulesForMembers,
   .rulesForDisclosureToMembers, .productTypesAndTechnicalFeatures, .forecastQuantitiesPlacedOnMarket,
   .forecastQuantitiesCollected, .yearlyTargets, .collectionNetworkDefinition, .correctTreatmentAndTechnicalFollowUp,
   .coordinationWithOtherParties, .coordinationWithOtherManagingEntities, .forecastResultsForLicencePeriod,
   .forecastEquityForLicencePeriod]

/-- Source: DL 152-D/2017 [decreto] art. 16 n.ºs 5, 6, 10 (vigor 2024-05-18). The application is filed electronically, with a caderno
de encargos containing every item, and shows that the stakeholders were consulted. -/
def applicationComplete (electronic : Bool) (provided : CadernoItem → Bool) (stakeholdersConsulted : Bool) : Bool :=
  electronic && requiredCadernoItems.all provided && stakeholdersConsulted

/-- Source: DL 152-D/2017 [decreto] art. 16 n.º 7 (vigor 2024-05-18). APA and DGAE give their view within 150 consecutive days. -/
def opinionDeadline (submitted : Date) : Date := fimConsecutivos submitted 150

/-- Source: DL 152-D/2017 [decreto] art. 16 n.º 9 (vigor 2024-05-18). The licence decision is issued within 190 days of submission. -/
def licenceDecisionDeadline (submitted : Date) : Date := fimConsecutivos submitted 190

/-- Both periods end on Saturday, 14 March 2026, and pass to Monday the 16th. -/
example : opinionDeadline ⟨2025, 10, 15⟩ = ⟨2026, 3, 16⟩ ∧
    licenceDecisionDeadline ⟨2025, 9, 5⟩ = ⟨2026, 3, 16⟩ := by
  decide +kernel

/-- Source: DL 152-D/2017 [decreto] art. 16 n.º 11 (vigor 2024-05-18). The caution amount corresponds to 0,05 (5 %) of the estimated
total financial-contribution revenue of the first year of the licence. -/
def cautionCorrect (caution firstYearRevenue : Cents) : Bool :=
  decide (caution * 100000 = firstYearRevenue * 5000)

/-- Source: DL 152-D/2017 [decreto] art. 16 n.º 12 (vigor 2024-05-18). Last day for the guarantee or
caution insurance of the first year: 30 days after the approval of the contribution model. -/
def cautionDeadline (modelApproval : Date) : Date := fimDoPrazo modelApproval 30

/-- Source: DL 152-D/2017 [decreto] art. 16 n.º 12 (vigor 2024-05-18). The caution was posted by the
last day; one posted before the approval is in time. -/
def cautionPostedOnTime (modelApproval posted : Date) : Bool :=
  decide (posted ≤ cautionDeadline modelApproval)

/-- Approval on 6 February 2026: the 30th day is Sunday, 8 March. -/
example : [⟨2026, 2, 5⟩, ⟨2026, 3, 9⟩, ⟨2026, 3, 10⟩].map
    (cautionPostedOnTime ⟨2026, 2, 6⟩) = [true, true, false] := by
  decide +kernel

/-- Source: DL 152-D/2017 [decreto] art. 16 n.º 13 (vigor 2024-05-18). The caution is revised when the reference value changes by
more than 10 %. -/
def cautionRevisionRequired (oldReference newReference : Cents) : Bool := exceedsTenPercent oldReference newReference

/-- Source: DL 152-D/2017 [decreto] art. 16 n.º 15 (vigor 2024-05-18). Not presenting the caution,
once the last day has passed, or not maintaining it leads to revocation. -/
def cautionGroundForRevocation (modelApproval today : Date) (posted : Option Date)
    (maintained : Bool) : Bool :=
  emFalta (cautionDeadline modelApproval) today posted || !maintained

/-- Approval on 6 February 2026 and no caution: nothing on the last day, 9 March; revocation from
the 10th. -/
example : [9, 10].map (fun d =>
    cautionGroundForRevocation ⟨2026, 2, 6⟩ ⟨2026, 3, d⟩ none true) = [false, true] := by
  decide +kernel

/-! ## Article 18 -/

/-- Source: DL 152-D/2017 [decreto] art. 18 n.º 1 (vigor 2024-03-27). Allocation and compensation mechanisms apply whenever more
than one managing entity acts in a flow. -/
def mechanismApplies (managingEntitiesInFlow : Nat) : Bool := decide (managingEntitiesInFlow > 1)

/-- Who defines the mechanism. -/
inductive Definer where
  | cager
  | ersar
  deriving DecidableEq

/-- Source: DL 152-D/2017 [decreto] art. 18 n.ºs 1, 2 (vigor 2024-03-27). CAGER defines the mechanism; for packaging collected by the
SGRU it is ERSAR. -/
def mechanismDefiner (f : Flow) (collectedBySGRU : Bool) : Definer :=
  if f = .packaging && collectedBySGRU then .ersar else .cager

/-- Source: DL 152-D/2017 [decreto] art. 18 n.º 3 (vigor 2024-03-27). The annual contribution is at most 1 % of the previous year's
financial-contribution revenue, per flow. -/
def contributionWithinCap (contribution previousYearRevenue : Cents) : Bool := atMostRate contribution previousYearRevenue 1000

/-- Source: DL 152-D/2017 [decreto] art. 18 n.º 5 (vigor 2024-03-27). The CAGER contribution is collected (DUC) by the end of the
first semester of the year it refers to. -/
def cagerCollectionDeadline (year : Nat) : Date := passaFim ⟨year, 6, 30⟩

/-- Source: DL 152-D/2017 [decreto] art. 18 n.º 6 (vigor 2024-03-27). The ERSAR contribution (packaging) is invoiced and paid by the end of
the first quarter of the year it refers to. -/
def ersarCollectionDeadline (year : Nat) : Date := passaFim ⟨year, 3, 31⟩

/-- Source: DL 152-D/2017 [decreto] art. 18 n.ºs 7, 10 (vigor 2024-03-27). The contribution is due 15 days after electronic notification;
compensation payments 15 days after the communication of the amounts. -/
def paymentDeadline (notified : Date) : Date := passaFim (notified.addDays 15)

/-- Source: DL 152-D/2017 [decreto] art. 18 n.º 11 (vigor 2024-03-27). If compensation is not paid within 15 days of the communication,
APA may, at the creditor's request, execute the caution up to the amount owed: while, on `today`,
the last day has passed and the payment has not been made. -/
def cautionExecutable (communicated paidOn : Option Date) (today : Date)
    (creditorRequested : Bool) : Bool :=
  creditorRequested && !(paidOn.any fun p => decide (p ≤ today)) &&
    communicated.any fun c => decide (paymentDeadline c < today)

/-- Source: DL 152-D/2017 [decreto] art. 18 n.º 11 (vigor 2024-03-27). The amount that can be executed: at most the debt, and at most the caution. -/
def executableAmount (debt caution : Cents) : Cents := max 0 (min debt caution)

/-- Source: DL 152-D/2017 [decreto] art. 18 n.º 12 (vigor 2024-03-27). The executed caution is replenished within 30 days of execution. -/
def cautionReplenishDeadline (executed : Date) : Date := fimDoPrazo executed 30

/-- Ends on a Sunday or holiday: 30 June and 31 March 2024, 10 June 2026, 8 March 2026 and, in the
next example, 15 April 2029 and 31 July 2033. -/
example : cagerCollectionDeadline 2024 = ⟨2024, 7, 1⟩ ∧
    ersarCollectionDeadline 2024 = ⟨2024, 4, 1⟩ ∧
    paymentDeadline ⟨2026, 5, 26⟩ = ⟨2026, 6, 11⟩ ∧
    cautionReplenishDeadline ⟨2026, 2, 6⟩ = ⟨2026, 3, 9⟩ := by
  decide +kernel

example : annualReportDeadline 2028 = ⟨2029, 4, 16⟩ ∧ sirerAnnualDeadline 2028 = ⟨2029, 4, 16⟩ ∧
    sirerInterimDeadline 2033 = ⟨2033, 8, 1⟩ := by
  decide +kernel

/-! ## Theorems -/

/-- The art. 11 n.º 5 readings differ as soon as there are legal or statutory reserves. -/
theorem reserves_readings_differ :
    reservesBase 1000 400 100 0 ≠ reservesBaseCapitalOnly 1000 400 := by decide

/-- A reserve in the art. 11 n.º 6 band (not the first year) is between 10 % and 40 % of the previous year's expenses `e`. -/
theorem reserve_band_bounds (e r : Int) (h : reserveInBand false e 0 r = true) :
    e * 10000 ≤ r * 100000 ∧ r * 100000 ≤ e * 40000 := by
  simp only [reserveInBand, atLeastRate, atMostRate, Bool.and_eq_true, decide_eq_true_eq] at h
  simp at h
  (dsimp only [Cents, Rate] at *; omega)

/-- For previous-year expenses of `10 * k` cents (`k ≥ 0`) the band of art. 11 n.º 6 is non-empty: `k` (10 %) lies in it. -/
theorem reserve_band_nonempty (k : Int) (h : 0 ≤ k) :
    ∃ r, reserveInBand false (10 * k) 0 r = true := by
  refine ⟨k, ?_⟩
  simp only [reserveInBand, atLeastRate, atMostRate, Bool.and_eq_true, decide_eq_true_eq]
  simp
  (dsimp only [Cents, Rate] at *; omega)

/-- A reserve of 10 % of the previous year's expenses is in the band; a reserve of 41 % is not. -/
theorem reserve_band_edges :
    reserveInBand false 10000 0 1000 = true ∧ reserveInBand false 10000 0 4000 = true ∧
    reserveInBand false 10000 0 999 = false ∧ reserveInBand false 10000 0 4001 = false := by decide

/-- Art. 11 n.ºs 7-8: the surplus is fully accounted for. -/
theorem surplusSplit_sum (s m : Int) : (surplusSplit s m).1 + (surplusSplit s m).2 = s := by
  simp only [surplusSplit]
  (dsimp only [Cents, Rate] at *; omega)

/-- Art. 11 n.º 10: a non-negative result is entirely allocated. -/
theorem allocateResult_total (r res m : Int) (a : Bool) (h : 0 ≤ r) :
    (allocateResult r res m a).toReserves + (allocateResult r res m a).toTargetActions +
      (allocateResult r res m a).toLowerContribution = r := by
  cases a <;> simp only [allocateResult] <;> simp <;> (dsimp only [Cents, Rate] at *; omega)

/-- Art. 11 n.º 10: the top-up never takes the reserves above the n.º 6 maximum (if they were not above it already). -/
theorem allocateResult_reserve_le (r res m : Int) (a : Bool) (h : res ≤ m) :
    res + (allocateResult r res m a).toReserves ≤ m := by
  cases a <;> simp only [allocateResult] <;> simp <;> (dsimp only [Cents, Rate] at *; omega)

/-- Art. 11 n.º 10 b) and c) are exclusive: the remainder goes to one of them only. -/
theorem allocateResult_exclusive (r res m : Int) (a : Bool) :
    (allocateResult r res m a).toTargetActions = 0 ∨ (allocateResult r res m a).toLowerContribution = 0 := by
  cases a <;> simp [allocateResult]

/-- Art. 12 n.º 1 h): the reduced floor is below the full floor, so meeting the full floor always meets the reduced one. -/
theorem awareness_full_floor_suffices (spend income : Int) (t : Bool)
    (h : awarenessSpendOk spend income false = true) (hi : 0 ≤ income) :
    awarenessSpendOk spend income t = true := by
  cases t
  · exact h
  · simp only [awarenessSpendOk, atLeastRate, awarenessFloor, decide_eq_true_eq] at h ⊢
    simp at h ⊢
    (dsimp only [Cents, Rate] at *; omega)

/-- Art. 12 n.º 1 h): 7,5 % of 1 000 000 is 75 000; 74 999 is short unless all targets are met, when 15 000 suffices. -/
theorem awareness_examples :
    awarenessSpendOk 7500000 100000000 false = true ∧ awarenessSpendOk 7499999 100000000 false = false ∧
    awarenessSpendOk 1500000 100000000 true = true ∧ awarenessSpendOk 1499999 100000000 true = false := by decide

/-- Art. 12 n.º 1 j): the report on 2024 filed on 15 April 2025 is on time, and on the 16th it is
late. On the one on 2028 the 16th is still in time: 15 April 2029 is a Sunday. -/
theorem report_deadline_cliff :
    filedOnTime ⟨2025, 4, 15⟩ (annualReportDeadline 2024) = true ∧
    filedOnTime ⟨2025, 4, 16⟩ (annualReportDeadline 2024) = false ∧
    filedOnTime ⟨2029, 4, 16⟩ (annualReportDeadline 2028) = true := by
  decide +kernel

/-- Art. 13 n.º 4 b): the 400 m2 and 25 cm limits are inclusive. -/
theorem smallWEEE_edges :
    smallWEEEDuty 400 250 false = true ∧ smallWEEEDuty 399 250 false = false ∧
    smallWEEEDuty 400 251 false = false ∧ smallWEEEDuty 1000 100 true = false := by decide

/-- Art. 13 n.º 4 f): a register recorded on 2024-02-29 must be kept until 2027-02-28 (clamped day). -/
theorem record_leap_day :
    takeBackRecordKeptLongEnough ⟨2024, 2, 29⟩ ⟨2027, 2, 28⟩ = true ∧
    takeBackRecordKeptLongEnough ⟨2024, 2, 29⟩ ⟨2027, 2, 27⟩ = false := by decide

/-- Art. 13 n.ºs 10 and 11: read alone, n.º 10 lets a trader tie the return of a car battery of a private user to buying a new
one; with n.º 11 that is forbidden for private non-commercial vehicles. -/
theorem battery_readings_differ :
    batteryTakeBack .vehicle true true ≠ batteryTakeBackN10Only true := by decide

/-- Portable batteries: the return is always free and never tied to a purchase, whoever returns them. -/
theorem portable_always_free (p q : Bool) :
    (batteryTakeBack .portable p q).mustAccept = true ∧ (batteryTakeBack .portable p q).guaranteedFree = true ∧
    (batteryTakeBack .portable p q).mayRequireNewPurchase = false := by
  simp [batteryTakeBack]

/-- Art. 14 n.º 5: day 120 after the transaction is still in time, day 121 is not, and no declaration means payable. -/
theorem export_window_edges :
    exportDeclarationInTime ⟨2024, 1, 10⟩ (some ⟨2024, 5, 9⟩) = true ∧
    exportDeclarationInTime ⟨2024, 1, 10⟩ (some ⟨2024, 5, 10⟩) = false ∧
    contributionPayable ⟨2024, 1, 10⟩ none = true := by decide +kernel

/-- Transaction on 15 November 2025: day 120 is Sunday, 15 March 2026. New values approved on 5
March 2026: the third day is Sunday the 8th. -/
example : exportDeclarationInTime ⟨2025, 11, 15⟩ (some ⟨2026, 3, 16⟩) = true ∧
    updateNoticeOk ⟨2026, 3, 5⟩ ⟨2026, 3, 9⟩ ⟨2026, 3, 9⟩ ⟨2026, 4, 8⟩ = true := by
  decide +kernel

/-- Art. 14 n.ºs 8, 10: tyres must show the item, portable batteries must not; no other flow is regulated. -/
theorem invoice_rule_cases :
    invoiceRule .tyres = .mustShow ∧ invoiceRule .portableBatteries = .mustNotShow ∧
    invoiceRule .packaging = .notRegulated := by decide

/-- Art. 15 n.º 9 / art. 16 n.º 13: exactly 10 % is not "superior a 10 %"; one cent more is; the test is symmetric between
rises and falls. -/
theorem ten_percent_cliff :
    exceedsTenPercent 10000 11000 = false ∧ exceedsTenPercent 10000 11001 = true ∧
    exceedsTenPercent 10000 9000 = false ∧ exceedsTenPercent 10000 8999 = true := by decide

/-- An update that does not exceed 10 % never needs the extra dossier. -/
theorem small_update_needs_nothing (o n : Int) (h : exceedsTenPercent o n = false) :
    updateDossierOk o n false false false = true := by
  simp [updateDossierOk, h]

/-- A large update with an incomplete dossier is not acceptable. -/
theorem large_update_incomplete_dossier :
    updateDossierOk 10000 12000 true true false = false := by decide

/-- Art. 15 n.º 2: the contribution is monotone in operating costs and reserves and antitone in other income. -/
theorem contribution_monotone (o1 o2 n r i : Int) (h : o1 ≤ o2) :
    financialContribution o1 n r i ≤ financialContribution o2 n r i := by
  simp only [financialContribution]; (dsimp only [Cents, Rate] at *; omega)

/-- Art. 16 n.º 11: the caution of 5 % of 2 000 000 EUR (in cents) is 10 000 000 cents; a caution that is not exactly 5 % does not
satisfy the paragraph (neither a shortfall nor an excess). -/
theorem caution_exact :
    cautionCorrect 10000000 200000000 = true ∧ cautionCorrect 9999999 200000000 = false ∧
    cautionCorrect 10000001 200000000 = false := by decide

/-- Art. 16 n.º 1: a ten-year licence is always fine; eleven only with the extension; twelve never. -/
theorem licence_term_cases :
    licenceTermOk 10 false = true ∧ licenceTermOk 11 false = false ∧
    licenceTermOk 11 true = true ∧ licenceTermOk 12 true = false := by decide

/-- Art. 16 n.º 4: with no flow the composition requirement holds vacuously; a single failing flow fails the candidate. -/
theorem composition_per_flow (c : Composition) (cs : List Composition) :
    compositionPerFlowOk (c :: cs) = true ↔ compositionOk c = true ∧ compositionPerFlowOk cs = true := by
  simp [compositionPerFlowOk, List.all_cons]

/-- Art. 11 n.º 2: 69,999 % of the capital is not enough and no conflicting entity is allowed even with 100 %. -/
theorem composition_edges :
    compositionOk ⟨70000, 70000, false, 0, false⟩ = true ∧ compositionOk ⟨69999, 70000, false, 0, false⟩ = false ∧
    compositionOk ⟨100000, 100000, false, 0, true⟩ = false ∧ compositionOk ⟨0, 0, true, 70000, false⟩ = true := by decide

/-- Art. 16 n.ºs 7 and 9: both deadlines run from the submission, so for the same submission the view must come before the
decision (150 < 190) -- checked on the first day of a year and of a leap day. -/
theorem opinion_before_decision_examples :
    opinionDeadline ⟨2024, 2, 29⟩ < licenceDecisionDeadline ⟨2024, 2, 29⟩ ∧
    opinionDeadline ⟨2023, 12, 31⟩ < licenceDecisionDeadline ⟨2023, 12, 31⟩ := by decide +kernel

/-- Art. 18 n.º 11: what can be executed never exceeds the debt or the caution, and is never negative. -/
theorem executable_bounds (d c : Int) :
    executableAmount d c ≤ d ∨ d < 0 ∧ executableAmount d c = 0 := by
  simp only [executableAmount]; (dsimp only [Cents, Rate] at *; omega)

theorem executable_le_caution (d c : Int) : executableAmount d c ≤ max 0 c := by
  simp only [executableAmount]; (dsimp only [Cents, Rate] at *; omega)

/-- Art. 18 n.º 11: communicated on 1 March 2024, the caution can be executed from the 17th. The
fifteenth day, the 16th, is a Saturday, and does not pass. -/
theorem caution_execution_edges :
    [16, 17].map (fun d => cautionExecutable (some ⟨2024, 3, 1⟩) none ⟨2024, 3, d⟩ true) =
      [false, true] ∧
    cautionExecutable (some ⟨2024, 3, 1⟩) none ⟨2024, 3, 17⟩ false = false := by
  decide +kernel

/-- Communicated on 2 March 2026, so the last day is the 17th: nothing on the 10th, even with a
payment entered for the 30th; nothing on 1 April, once paid late, on the 20th. -/
theorem no_execution_before_default_or_after_payment :
    cautionExecutable (some ⟨2026, 3, 2⟩) (some ⟨2026, 3, 30⟩) ⟨2026, 3, 10⟩ true = false ∧
    cautionExecutable (some ⟨2026, 3, 2⟩) (some ⟨2026, 3, 20⟩) ⟨2026, 3, 19⟩ true = true ∧
    cautionExecutable (some ⟨2026, 3, 2⟩) (some ⟨2026, 3, 20⟩) ⟨2026, 4, 1⟩ true = false := by
  decide +kernel

/-- Art. 18 n.º 3: a contribution of exactly 1 % is within the cap and one unit more is not. -/
theorem contribution_cap_edges :
    contributionWithinCap 100000 10000000 = true ∧ contributionWithinCap 100001 10000000 = false := by decide

/-- Art. 18 n.ºs 1-2: with one managing entity there is no mechanism; ERSAR defines it only for packaging collected by the SGRU. -/
theorem mechanism_cases :
    mechanismApplies 1 = false ∧ mechanismApplies 2 = true ∧
    mechanismDefiner .packaging true = .ersar ∧ mechanismDefiner .packaging false = .cager ∧
    mechanismDefiner .eee true = .cager := by decide

end Law.Acts.DL_152_D_2017.P002
