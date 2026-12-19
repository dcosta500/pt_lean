import Law.Common

/-!
# Varios batch 1992: DL 292/95 (urban plan teams: entry into force), DL 204/95 (PPA / FPA equity savings plans),
# DL 106/96 (works in common parts of old condominiums), DL 280/2000 (INOFOR provisional contracts),
# DL 238/2000 (aguardente de medronho), DL 38-B/2001 (credit lines after exceptional weather),
# DL 40/2003 (tinted films on glazing), DL 125/2005 (early retirement transitional rule),
# DL 198/2006 (Berlengas traffic scheme: coimas), DL 331/2007 (sets of items sold in instalments)

## Articles formalized
* DL 292/95 [corpo] art. 6 (entry into force 1996-01-01; until 1996-07-01 the art. 4 n.º 4 route remains available for
  loteamento projects outside urbanização / pormenor plans).
* DL 204/95 [corpo] art. 6 (opening = first entry; 6-year minimum, extended by 3-year periods), art. 8 n.ºs 2–3
  (permitted assets, ≥ 75 % in a)+b), a) ≥ two thirds), art. 9 n.ºs 3 and 5 (15-day information duty, maturity of
  the transferred plan unchanged).
* DL 106/96 [corpo] art. 2 (eligible buildings and condominiums), art. 4 n.ºs 3–5 (60/40 split, financing up to the
  non-subsidised part, ≤ 10 years, conditions for fraction loans), art. 5 n.ºs 1–3 (20 %, per fraction by
  permilagem, may be increased), art. 6 n.ºs 1 f) and 2 (start within 90 days, one equal extension), art. 10
  (15-day notice of start / conclusion).
* DL 280/2000 [corpo] art. 1 (90-day window), art. 2 (one-year contracts tacitly renewed up to six years).
* DL 238/2000 [decreto] art. 3 n.º 2 (copper ≤ 15 mg/l).
* DL 38-B/2001 [corpo] art. 3 n.º 1 (€500 000 per operation), art. 4 (30 days, 3 months, 15 days),
  art. 5 n.ºs 1–2 and 4 (≤ 2 years deferment, ≤ 6 years repayment, use within 6 months, quarterly instalments).
* DL 40/2003 [anexo] art. 2 n.º 1 (vehicle definition), art. 20 n.ºs 2–3 (5-year validity, other Member States'
  approvals), art. 24 (transmission ≥ 75 % windscreen, ≥ 70 % other glazing ahead of the B pillar).
* DL 125/2005 [corpo] art. 4 (pending requests under the law at filing; unemployed keep early pension at 58).
* DL 198/2006 [corpo] art. 7 n.º 1 (coima frames), art. 14 (60/20/20 split).
* DL 331/2007 [corpo] art. 2 n.ºs 1, 4 and 5 (mandatory information, prices tax-inclusive, refund within 30 days).

## Modelling choices and readings
* Money in cents (`Cents`), percentages in milli-percent (100 % = 100 000). Calendar-day periods use
  `Date.addDays` (trigger day not counted); months/years use a local `addMonths` (day clamped to month end).
* Dates that are not in the batch text are parameters: entry into force of DL 280/2000 and DL 125/2005, the date the
  RGEU (DL 38382/51) entered into force, the despacho conjunto of DL 38-B/2001, the permilagem of CC art. 1418.
* DL 204/95 art. 8 n.º 3 «pelo menos dois terços daquele valor»: reading A (`fpaCompliantA`) takes «daquele valor»
  as the global value of the fund; reading B (`fpaCompliantB`) as the a)+b) amount. A implies B
  (`readingA_implies_B`); they differ e.g. with 60 % in a) and 20 % in b) (`fpa_readings_differ`). Under reading A
  the 75 % floor stays operative (`fpa_floor_not_implied`).
* DL 106/96 art. 2 n.º 2 a): «podendo uma das fracções» read as at most one fraction in commerce / small hotel use;
  all others must be own permanent housing or let for housing.
* DL 106/96 art. 4 n.º 3 applied to the art. 5 n.º 1 subsidy: IGAPHE 12 %, município 8 % of the works
  (`split_of_base_subsidy`). The art. 5 n.º 3 increase is an input amount (no ceiling in the text).
* DL 280/2000 art. 2 «até ao limite de seis anos»: the total duration including renewals is ≤ 6 years, i.e. at most
  five renewals (`at_most_five_renewals`).
* DL 38-B/2001 art. 5 n.º 1: the 6 years run from the beneficiary's knowledge of the approval; deferment ≤ 24 months.

## Findings
None.

## Notes (not findings)
* DL 280/2000 art. 2 says «Os contratos referidos no número anterior», but art. 1 has a single paragraph: it means the
  previous article (art. 1). Drafting slip, no effect.
* DL 204/95 art. 8 n.º 4 leaves the verification method to a portaria; n.º 5 keeps the prudential ceilings of the
  investment-fund / pension-fund rules (not in the batch, not encoded). n.º 1 is a judgement standard.
* DL 38-B/2001 art. 4 n.º 1 cites «n.º 2 do artigo 2.º» for the despacho conjunto; art. 2 n.º 2 (read from the DB)
  is the despacho defining the affected regions, whereas art. 3 n.º 2 has the despacho fixing the line amount; the
  same joint despacho may do both. No rule changes.
* DL 198/2006 art. 7 n.º 1 frame for collective persons is written «de 10000 e 44000» (for «a»): read as 10 000–44 000.

## Left out
* DL 238/2000 art. 3 n.º 1 (annex characteristics, not in the batch) and n.º 3 (EU regulation reference).
* DL 331/2007 art. 2 n.ºs 2–3 (legibility, placement on cover/packaging): qualitative, kept as a `Bool`.
-/

namespace Law.Acts.Varios.P1992
open Law

/-- Add `k` months, clamping the day to the last day of the target month. -/
def addMonths (t : Date) (k : Nat) : Date :=
  let idx := (t.m - 1) + k
  let y := t.y + idx / 12
  let m := idx % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-- 100 % in milli-percent. -/
def full : Rate := 100000

/-! ## DL 292/95 art. 6 -/

/-- Source: DL 292/1995 [corpo] art. 6 n.º 1 (vigor 1900-01-01). Entry into force on 1 January 1996. -/
def dl292EntryIntoForce : Date := ⟨1996, 1, 1⟩

/-- Source: DL 292/1995 [corpo] art. 6 n.º 2 (vigor 1900-01-01). Until 1 July 1996 a loteamento project outside an
urbanização / pormenor plan may still be prepared under art. 4 n.º 4. -/
def mayUseArt4n4 (outsideUrbanOrDetailPlan : Bool) (projectDate : Date) : Bool :=
  outsideUrbanOrDetailPlan && decide (projectDate ≤ ⟨1996, 7, 1⟩)

/-! ## DL 204/95 (PPA) -/

/-- Source: DL 204/1995 [corpo] art. 6 n.º 1 (vigor 2001-08-09). Opening date of a PPA: date of the first entry. -/
def ppaOpening (firstEntry : Date) : Date := firstEntry

/-- Source: DL 204/1995 [corpo] art. 6 n.º 2 (vigor 2001-08-09). Maturity: 6 years from opening, plus 3 years per
extension requested by the subscriber. -/
def ppaMaturity (firstEntry : Date) (extensions : Nat) : Date :=
  addMonths (ppaOpening firstEntry) (72 + 36 * extensions)

/-- Assets of an FPA, in cents, by class of art. 8 n.º 2. -/
structure FpaAssets where
  /-- a) shares and participation titles listed on a national stock exchange -/
  listedShares : Cents
  /-- b) units of investment funds with ≥ 50 % in nationally listed shares -/
  fundUnits : Cents
  /-- c) cash, deposits, interbank money market -/
  cash : Cents
  /-- anything else -/
  other : Cents

def FpaAssets.total (f : FpaAssets) : Int := f.listedShares + f.fundUnits + f.cash + f.other

/-- Source: DL 204/1995 [corpo] art. 8 n.º 2 b) (vigor 1900-01-01). A fund's units qualify if listed national shares
are ≥ 50 % of its assets. -/
def fundUnitQualifies (listedPart fundTotal : Cents) : Bool := decide (2 * listedPart ≥ fundTotal)

/-- Source: DL 204/1995 [corpo] art. 8 n.ºs 2–3 (vigor 1900-01-01). Reading A: only classes a)-c); a)+b) ≥ 75 % of the
global value; a) ≥ two thirds of the global value. -/
def fpaCompliantA (f : FpaAssets) : Bool :=
  f.other == 0 && decide (4 * (f.listedShares + f.fundUnits) ≥ 3 * f.total) &&
    decide (3 * f.listedShares ≥ 2 * f.total)

/-- Source: DL 204/1995 [corpo] art. 8 n.ºs 2–3 (vigor 1900-01-01). Reading B: as A, but a) ≥ two thirds of the
a)+b) amount. -/
def fpaCompliantB (f : FpaAssets) : Bool :=
  f.other == 0 && decide (4 * (f.listedShares + f.fundUnits) ≥ 3 * f.total) &&
    decide (3 * f.listedShares ≥ 2 * (f.listedShares + f.fundUnits))

theorem readingA_implies_B (f : FpaAssets) (hb : 0 ≤ f.fundUnits) (hc : 0 ≤ f.cash) :
    fpaCompliantA f = true → fpaCompliantB f = true := by
  unfold fpaCompliantA fpaCompliantB FpaAssets.total
  cases f with
  | mk a b c o =>
    simp only [Bool.and_eq_true, beq_iff_eq, decide_eq_true_eq] at *
    unfold Cents at *
    intro ⟨⟨ho, h1⟩, h2⟩
    subst ho
    exact ⟨⟨rfl, h1⟩, by omega⟩

/-- 60 % in a), 20 % in b), 20 % cash: compliant under B, not under A. -/
theorem fpa_readings_differ :
    fpaCompliantB ⟨60, 20, 20, 0⟩ = true ∧ fpaCompliantA ⟨60, 20, 20, 0⟩ = false := by decide

/-- Under reading A the two-thirds rule does not already imply the 75 % floor. -/
theorem fpa_floor_not_implied :
    3 * (70 : Int) ≥ 2 * 100 ∧ fpaCompliantA ⟨70, 0, 30, 0⟩ = false := by decide

/-- Source: DL 204/1995 [corpo] art. 9 n.º 3 (vigor 1900-01-01). Deadline for the receiving manager to inform the
subscriber of the capitalised value, net of any transfer fee, and of the dates: 15 days. -/
def transferInfoDeadline (requestReceived : Date) : Date := requestReceived.addDays 15

/-- Source: DL 204/1995 [corpo] art. 9 n.ºs 3–4 (vigor 1900-01-01). Amount transferred: capitalised value minus the
transfer fee (if any). -/
def transferAmount (capitalised fee : Cents) : Cents := capitalised - fee

/-- Source: DL 204/1995 [corpo] art. 9 n.º 5 (vigor 1900-01-01). The transferred plan keeps the maturity of the
initial plan. -/
def transferredMaturity (initialMaturity : Date) : Date := initialMaturity

theorem transfer_keeps_maturity (first : Date) (ext : Nat) :
    transferredMaturity (ppaMaturity first ext) = ppaMaturity first ext := rfl

/-! ## DL 106/96 -/

inductive FractionUse | ownPermanentHousing | letForHousing | commerceOrSmallHotel | other
  deriving DecidableEq, Repr

structure Building where
  constructedBeforeRGEU : Bool
  /-- date of issue of the licença de utilização, if any -/
  utilisationLicence : Option Date
  fractions : List FractionUse

/-- Source: DL 106/1996 [corpo] art. 2 n.º 1 (vigor 1900-01-01). Building built before the RGEU came into force, or
later with a utilisation licence issued by 1 January 1970. -/
def buildingAgeEligible (b : Building) : Bool :=
  b.constructedBeforeRGEU ||
    match b.utilisationLicence with
    | some d => decide (d ≤ ⟨1970, 1, 1⟩)
    | none => false

/-- Source: DL 106/1996 [corpo] art. 2 n.º 2 (vigor 1900-01-01). a) all fractions housing (own permanent or let),
at most one in commerce / small hotel; b) at least four fractions. -/
def buildingUseEligible (b : Building) : Bool :=
  b.fractions.all (· != .other) &&
    decide ((b.fractions.filter (· == .commerceOrSmallHotel)).length ≤ 1) &&
    decide (b.fractions.length ≥ 4)

/-- Source: DL 106/1996 [corpo] art. 2 (vigor 1900-01-01). Access to the regime: condominium administration for
common parts, or a natural-person condómino for its fraction, in an eligible building. -/
def hasAccess (isAdministration isNaturalPersonCondomino : Bool) (worksOnCommonParts : Bool) (b : Building) : Bool :=
  ((isAdministration && worksOnCommonParts) || (isNaturalPersonCondomino && !worksOnCommonParts)) &&
    buildingAgeEligible b && buildingUseEligible b

/-- Source: DL 106/1996 [corpo] art. 5 n.ºs 1 and 3 (vigor 1900-01-01). Subsidy: 20 % of the total works, plus an
increase (fire-safety adaptation under DL 426/89 only). -/
def subsidy (works : Cents) (fireSafetyWorks : Bool) (increase : Cents) : Int :=
  works * 20000 / full + (if fireSafetyWorks then increase else 0)

/-- Source: DL 106/1996 [corpo] art. 5 n.º 2 (vigor 1900-01-01). Share of a fraction, by its permilagem (CC 1418). -/
def fractionShare (totalSubsidy : Cents) (permilagem : Nat) : Int := totalSubsidy * permilagem / 1000

/-- Source: DL 106/1996 [corpo] art. 4 n.º 3 (vigor 1900-01-01). IGAPHE bears 60 %, the município 40 %. -/
def splitSubsidy (s : Cents) : Int × Int := (s * 60 / 100, s - s * 60 / 100)

theorem split_of_base_subsidy (w : Int) :
    splitSubsidy (subsidy (100 * w) false 0) = (12 * w, 8 * w) := by
  simp only [splitSubsidy, subsidy, full, if_neg Bool.false_ne_true]
  simp only [Prod.mk.injEq]
  constructor <;> omega

/-- Source: DL 106/1996 [corpo] art. 4 n.º 4 (vigor 1900-01-01). A loan for common-part works is admissible if it does
not exceed the non-subsidised value and its repayment term is ≤ 10 years. -/
def commonLoanAdmissible (works subsidyAmt loan : Cents) (termYears : Nat) : Bool :=
  decide (loan ≤ works - subsidyAmt) && decide (termYears ≤ 10)

/-- Source: DL 106/1996 [corpo] art. 4 n.ºs 5–6 (vigor 1900-01-01). Loan for works in the fraction: needs the common
parts already done (council declaration) or an assembly deliberation (certified minutes); term ≤ 10 years. -/
def fractionLoanAdmissible (commonWorksDone assemblyDeliberated : Bool) (termYears : Nat) : Bool :=
  (commonWorksDone || assemblyDeliberated) && decide (termYears ≤ 10)

theorem common_loan_never_exceeds_works (w s l : Cents) (t : Nat) :
    commonLoanAdmissible w s l t = true → l + s ≤ w := by
  unfold commonLoanAdmissible; unfold Cents at *
  simp only [Bool.and_eq_true, decide_eq_true_eq]; omega

/-- Source: DL 106/1996 [corpo] art. 6 n.ºs 1 f) and 2 (vigor 1900-01-01). Last day to start works: 90 days from the
notification of approval, once extended by 90 days on a reasoned request to IGAPHE. -/
def worksStartDeadline (notified : Date) (extended : Bool) : Date :=
  notified.addDays (if extended then 180 else 90)

/-- Source: DL 106/1996 [corpo] art. 10 (vigor 1900-01-01). Notice to IGAPHE within 15 days of the start or the
conclusion of the works. -/
def worksNoticeDeadline (event : Date) : Date := event.addDays 15

/-! ## DL 280/2000 -/

/-- Source: DL 280/2000 [corpo] art. 1 (vigor 1900-01-01). INOFOR may sign provisional contracts within 90 days of
the act's entry into force. -/
def mayContract (entryIntoForce signed : Date) : Bool :=
  decide (entryIntoForce ≤ signed) && decide (signed ≤ entryIntoForce.addDays 90)

/-- Source: DL 280/2000 [corpo] art. 2 (vigor 2005-09-27). Contract still running after `renewals` tacit yearly
renewals: one year each, total capped at six years. -/
def renewalAllowed (renewals : Nat) : Bool := decide (renewals + 1 ≤ 6)

/-- Source: DL 280/2000 [corpo] art. 2 (vigor 2005-09-27). End date of a contract not denounced: one year per period,
never beyond six years from the start. -/
def contractEnd (start : Date) (renewals : Nat) : Date := addMonths start (12 * min (renewals + 1) 6)

theorem at_most_five_renewals (r : Nat) : renewalAllowed r = true ↔ r ≤ 5 := by
  simp [renewalAllowed]

/-! ## DL 238/2000 -/

/-- Source: DL 238/2000 [decreto] art. 3 n.º 2 (vigor 1900-01-01). Maximum copper content: 15 mg/l (input in µg/l). -/
def copperCompliant (copperMicrogramsPerLitre : Nat) : Bool := decide (copperMicrogramsPerLitre ≤ 15000)

/-! ## DL 38-B/2001 -/

/-- Source: DL 38-B/2001 [corpo] art. 3 n.º 1 (vigor 2008-07-26). Loan per operation capped at €500 000. -/
def loanWithinCap (amount : Cents) : Bool := decide (amount ≤ 50000000)

/-- Source: DL 38-B/2001 [corpo] art. 4 n.ºs 1–2 (vigor 1900-01-01). Applications within 30 days, contracts within
3 months, of the entry into force of the joint despacho. -/
def applicationInTime (despacho applied : Date) : Bool := decide (applied ≤ despacho.addDays 30)

def contractInTime (despacho contracted : Date) : Bool := decide (contracted ≤ addMonths despacho 3)

/-- Source: DL 38-B/2001 [corpo] art. 4 n.º 4 (vigor 1900-01-01). IAPMEI decides on the bonus within 15 days of
receiving the bank's communication. -/
def bonusDecisionDeadline (communicationReceived : Date) : Date := communicationReceived.addDays 15

/-- Source: DL 38-B/2001 [corpo] art. 5 n.ºs 1, 2 and 4 (vigor 1900-01-01). Loan terms admissible: deferment ≤ 24
months; repayment ends ≤ 6 years after knowledge of approval; drawn within 6 months of contract; quarterly
equal instalments. -/
def loanTermsAdmissible (deferMonths : Nat) (approvalKnown lastRepayment contract lastDrawdown : Date)
    (instalmentMonths : Nat) : Bool :=
  decide (deferMonths ≤ 24) && decide (lastRepayment ≤ addMonths approvalKnown 72) &&
    decide (lastDrawdown ≤ addMonths contract 6) && instalmentMonths == 3

/-! ## DL 40/2003 -/

inductive VehicleKind | motorRoad | trailer | rail | agriForestTractor | mobileMachine
  deriving DecidableEq, Repr

/-- Source: DL 40/2003 [anexo] art. 2 n.º 1 (vigor 1900-01-01). «Veículo»: road motor vehicle with ≥ 4 wheels and
design speed > 25 km/h, or its trailer; rail vehicles, agricultural/forestry tractors and mobile machines excluded. -/
def isVehicle (k : VehicleKind) (wheels designSpeedKmh : Nat) (trailerOfQualifying : Bool) : Bool :=
  match k with
  | .motorRoad => decide (wheels ≥ 4) && decide (designSpeedKmh > 25)
  | .trailer => trailerOfQualifying
  | _ => false

/-- Source: DL 40/2003 [anexo] art. 20 n.ºs 2–3 (vigor 2007-12-28). A film approval is valid: national ones for 5
years from grant; valid approvals of other Member States count as equivalent. -/
def approvalValid (national : Bool) (granted today : Date) (otherStateValid : Bool) : Bool :=
  if national then decide (today ≤ addMonths granted 60) else otherStateValid

inductive Glazing | windscreen | aheadOfBPillar | behindBPillar
  deriving DecidableEq, Repr

/-- Source: DL 40/2003 [anexo] art. 24 (vigor 2007-12-28). Minimum regular transmission factor with the film (in
milli-percent); no minimum behind the B pillar. -/
def minTransmission : Glazing → Rate
  | .windscreen => 75000
  | .aheadOfBPillar => 70000
  | .behindBPillar => 0

def transmissionOk (g : Glazing) (t : Rate) : Bool := decide (t ≥ minTransmission g)

theorem windscreen_strictest (g : Glazing) (t : Rate) :
    transmissionOk .windscreen t = true → transmissionOk g t = true := by
  simp only [transmissionOk, decide_eq_true_eq]
  intro h
  cases g <;> simp only [minTransmission] at * <;> unfold Rate at * <;> omega

/-! ## DL 125/2005 art. 4 -/

inductive ApplicableLaw | lawAtFiling | newRegime
  deriving DecidableEq, Repr

/-- Source: DL 125/2005 [corpo] art. 4 n.º 1 (vigor 1900-01-01). Flexibilisation requests filed by the entry into force
are assessed under the law in force when filed. -/
def lawForRequest (entryIntoForce filed : Date) : ApplicableLaw :=
  if filed ≤ entryIntoForce then .lawAtFiling else .newRegime

/-- Source: DL 125/2005 [corpo] art. 4 n.º 2 (vigor 1900-01-01). Unemployed meeting DL 84/2003 art. 13 a)-b) who, at
the entry into force, had applied for or were receiving initial (social) unemployment benefit keep early old-age
pension at 58. -/
def keepsEarlyPensionAt58 (meetsArt13ab appliedOrReceivingAtEntry : Bool) (age : Nat) : Bool :=
  meetsArt13ab && appliedOrReceivingAtEntry && decide (age ≥ 58)

/-! ## DL 198/2006 -/

/-- Source: DL 198/2006 [corpo] art. 7 n.º 1 (vigor 1900-01-01). Coima frame (€): 2 200–3 700 for a natural person,
10 000–44 000 for a legal person. -/
def coimaFrame (legalPerson : Bool) : Cents × Cents :=
  if legalPerson then (1000000, 4400000) else (220000, 370000)

def coimaInFrame (legalPerson : Bool) (c : Cents) : Bool :=
  decide ((coimaFrame legalPerson).1 ≤ c) && decide (c ≤ (coimaFrame legalPerson).2)

theorem frames_disjoint (c : Cents) : ¬ (coimaInFrame true c = true ∧ coimaInFrame false c = true) := by
  simp only [coimaInFrame, coimaFrame, Bool.and_eq_true, decide_eq_true_eq, if_true, if_false, Bool.false_eq_true]
  unfold Cents; omega

/-- Source: DL 198/2006 [corpo] art. 14 (vigor 1900-01-01). Destination of coimas: 60 % State, 20 % the entity that
drew up the auto, 20 % the instructing/deciding entity (remainder to the State). -/
def coimaSplit (c : Cents) : Int × Int × Int :=
  let auto := c * 20 / 100
  let instr := c * 20 / 100
  (c - auto - instr, auto, instr)

theorem coimaSplit_sums (c : Cents) :
    (coimaSplit c).1 + (coimaSplit c).2.1 + (coimaSplit c).2.2 = c := by
  simp only [coimaSplit]; omega

/-! ## DL 331/2007 art. 2 -/

structure SeriesInfo where
  unitPrice : Bool
  totalPrice : Bool
  numberOfUnits : Bool
  periodicity : Bool
  distributionDate : Bool
  duration : Bool
  /-- n.ºs 2–3: on cover / jacket / packaging, legible -/
  displayedLegibly : Bool
  /-- n.º 4: prices include taxes payable by the consumer -/
  pricesIncludeTaxes : Bool

/-- Source: DL 331/2007 [corpo] art. 2 n.ºs 1–4 (vigor 1900-01-01). Information duties met. -/
def infoCompliant (s : SeriesInfo) : Bool :=
  s.unitPrice && s.totalPrice && s.numberOfUnits && s.periodicity && s.distributionDate && s.duration &&
    s.displayedLegibly && s.pricesIncludeTaxes

/-- Source: DL 331/2007 [corpo] art. 2 n.º 5 (vigor 1900-01-01). On interruption or cessation, the editor/promoter
refunds the sums paid (on proof of payment) within 30 days of the consumer's notification. -/
def refundDeadline (consumerNotified : Date) : Date := consumerNotified.addDays 30

def refundDue (interruptedOrCeased proofOfPayment : Bool) (paid : Cents) : Cents :=
  if interruptedOrCeased && proofOfPayment then paid else 0

end Law.Acts.Varios.P1992
