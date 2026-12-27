import Law.Common
import Law.Prazos.Counting
import Law.Prazos.Suspensos

/-!
# Lei n.º 55-A/2010 (Orçamento do Estado para 2011), batch 012

## Articles formalized
Art. 86 (ceiling on net proceeds of debt issues, 50-year maximum maturity), 87 (10 % foreign-exchange exposure cap),
88 (floating debt cap EUR 25 000 M), 90 (n.º 4 netting rules, n.º 5 EUR 1 500 M increase offset against art. 92),
92 (EUR 12 000 M extra net borrowing), 93 (transfers to the autonomous regions), 98 (IAS/RMMG indexation floor,
90 % of the income of disabled taxpayers in 2011 with the EUR 2 500 cap), 112 (ISP additional, EUR 30 M cap, 2 %-3 %
retention), 122 (EBF indexation floor, 12/1000 donation limit in 2011), 134 (RFAI 2009 until 31 Dec 2011),
136 (conventional remuneration of share capital, 3 %), 137 (Schuldscheindarlehen interest exemption and 60-day check),
141 (bank levy regime: taxpayers, base, rates, deadline), 142, 146, 148 (legislative authorisations: duration, scope),
158 n.º 3 (moderator fee surcharge), 162 (extraordinary solidarity contribution), 167 (50 % to the Justice Fund),
168 (30-day transfer notice), 169 (five-year prescription), 183 (supplier payments), 185-A (5 % IRS participation).
No article is triaged.

## Modelling choices and readings
* Money is `Cents` (EUR 25 000 000 000 = 2 500 000 000 000 cents); percentages are `Rate` in milli-percent and
  `scaled x r` is exact in units of 10^-5 cent. Nothing is rounded.
* Periods for an act and dates fixed for one (arts. 137 n.º 2, 141, 158 n.º 3, 168 n.º 2 and 183 n.º
  7) follow the Código Civil, art. 279: consecutive days on `calendario`, and an end on a Sunday or
  holiday passes to the next working day.
  - Art. 141: the regime applies the lei geral tributária and the Código de Procedimento e de
    Processo Tributário (art. 7), and DL 398/98 [anexo] art. 57 n.º 3 sends to that article. Since
    27 February 2021, DL 433/99 [anexo] art. 20 n.º 1 also passes an end on any day on which the
    services are closed, such as a Saturday. That rule is not modelled.
  - Art. 158 n.º 3: the days are consecutive, as DL 113/2011 [corpo] art. 8.º-A n.º 1 now says ("10
    dias seguidos após notificação").
  - Art. 168 n.º 2: an order of transfer to a bank is not an act of an administrative procedure, so
    the days are consecutive.
* Art. 86: the ceiling is the sum of a) the art. 84 and 92 limits (input), b) amortisations (contractual value at maturity,
  expected market cost if anticipated; those made by the FRDP out of privatisation revenue are excluded by n.º 2) and
  c) other debt-reducing operations at market cost. "Não exceda" is non-strict; the 50-year term is non-strict.
* Art. 87: exposure is the sum of non-euro liabilities not hedged; the 10 % cap is non-strict.
* Art. 90 n.º 1-3 are authorisations of operations without a figure and are not modelled.
* Art. 98 n.º 1 / art. 122 n.º 1: the old RMMG value applies "until IAS reaches it", i.e. while IAS is below it.
  Art. 98 n.º 2-3: the excluded part is 10 % of the gross income of the category, capped at EUR 2 500 per category.
* Art. 112: unit rates in ten-thousandths of a euro per litre (EUR 0,005 = 50); the cap of EUR 30 M a year is applied to the
  total additional. n.º 2 (integration in the unit rates of the CIEC) is not modelled.
* Art. 136: deduction in the period of the entry and the two following; n.º 3 is a condition on the other benefits, the
  total amount (3 years) being an input; "ultrapassem" is strict, so exactly EUR 200 000 is allowed.
* Art. 141: art. 2 n.º 2 (definitions by reference to the RGICSF), art. 7 and 8 (subsidiary law, regulation) are not
  modelled. Rates are in parts per million (0,01 % = 100). The base of art. 3 a) may be negative; the text does not
  clamp it and neither do we.
* Art. 141, later law: the regime was kept every year and changed after 2010: the base in Lei
  64-B/2011, the rates in Leis 83-C/2013 and 82-B/2014, and the taxpayers, the base and the rates in
  Lei 7-A/2016. `bankLevyTaxpayer`, `baseA`, `rateAValid` and `rateBValid` follow the text of 2010.
* Art. 162, later law: Lei 64-B/2011 art. 20 n.º 1 kept n.os 2 and 3 in force in 2012.
* Art. 142 / 148: "duração de 90 (180) dias" is read as valid on the start date and the following 90
  (180) days (last valid day is start + duration). Art. 158 n.º 3: with "decorridos 10 dias", a
  payment on the last day is in time.
* Art. 169: prescribed once the date is strictly after the last day of the five years, the fifth
  anniversary of the notification, passed from a Sunday or holiday to the next working day (Código
  Civil, arts. 279 e) and 296, `passaFim`). Notified on 6 March 2011, the last day is Monday, 7
  March 2016. The other reading: a prescription is a duration, and its end does not pass.
* Art. 183 n.º 7: the deadline is the last day of the month after the semester end, or the next
  working day.

## Findings
None.

## Left out
Art. 90 n.º 1-3; art. 93 n.º 4 (settlement of accounts); art. 112 n.º 2; art. 141 art. 2 n.º 2, 7,
8; art. 146 n.º 3 a), c)-l) (content of the authorised decree without a figure); art. 158 n.º 1-2;
art. 162 n.º 4 (information duty); art. 183 n.º 1, 3, 5, 6, 11, 13 (organisational). -/

namespace Law.Acts.Lei_55_A_2010.P012

open Law
open Law.Prazos (calendario ccEnd passaFim)

/-- Euros to cents. -/
@[simp] def eur (n : Int) : Int := n * 100

/-- The last of `days` days after `start`, or the next working day.
Source: DL 47344/1966 [anexo] art. 279 b) e e) (vigor 1900-01-01). -/
def lastDay (start : Date) (days : Nat) : Date :=
  Date.ofDays (ccEnd calendario start.toDays days)

/-! ## Art. 86 -/

/-- An amortisation of public debt during the year. -/
structure Amortisation where
  atMaturity : Bool
  contractualValue : Int
  expectedMarketCost : Int
  byFRDPPrivatisation : Bool

/-- Source: Lei 55-A/2010 [decreto] art. 86 n.º 1 b) (vigor 1900-01-01). Value counted for an amortisation: contractual value at maturity, expected market cost if anticipated; none if made by the FRDP with privatisation revenue (n.º 2). -/
def amortisationValue (a : Amortisation) : Int :=
  if a.byFRDPPrivatisation then 0 else if a.atMaturity then a.contractualValue else a.expectedMarketCost

/-- Source: Lei 55-A/2010 [decreto] art. 86 n.º 2 (vigor 1900-01-01). FRDP amortisations out of privatisation revenue are not counted; the sum of the countable amortisations. -/
def amortisationsTotal (l : List Amortisation) : Int :=
  l.foldl (fun acc a => acc + amortisationValue a) 0

/-- Source: Lei 55-A/2010 [decreto] art. 86 n.º 1 (vigor 1900-01-01). Ceiling on net proceeds: art. 84/92 increase limits + amortisations + market cost of other debt-reducing operations. -/
def art86Ceiling (increaseLimits : Int) (amorts : List Amortisation) (otherReductionCost : Int) : Int :=
  increaseLimits + amortisationsTotal amorts + otherReductionCost

/-- Source: Lei 55-A/2010 [decreto] art. 86 n.º 1 (vigor 1900-01-01). Net proceeds of issues must not exceed the ceiling. -/
def art86Ok (netProceeds increaseLimits : Int) (amorts : List Amortisation) (otherReductionCost : Int) : Prop :=
  netProceeds ≤ art86Ceiling increaseLimits amorts otherReductionCost

/-- Source: Lei 55-A/2010 [decreto] art. 86 n.º 3 (vigor 1900-01-01). Maturity of the loans and operations may not exceed 50 years. -/
def art86TermOk (years : Nat) : Prop := years ≤ 50

theorem amortisationsTotal_cons (a : Amortisation) (l : List Amortisation) (h : a.byFRDPPrivatisation = true) :
    amortisationsTotal (a :: l) = amortisationsTotal l := by
  simp [amortisationsTotal, List.foldl, amortisationValue, h]

/-! ## Art. 87 -/

/-- A liability of the direct State debt. -/
structure Liability where
  amount : Int
  nonEuro : Bool
  hedged : Bool

/-- Source: Lei 55-A/2010 [decreto] art. 87 n.º 2 (vigor 1900-01-01). Foreign-exchange exposure: non-euro liabilities (incl. derivatives linked to loans) whose exchange risk is not covered. -/
def exposure (l : List Liability) : Int :=
  l.foldl (fun acc x => if x.nonEuro && !x.hedged then acc + x.amount else acc) 0

/-- Source: Lei 55-A/2010 [decreto] art. 87 n.º 1 (vigor 1900-01-01). Exposure may not exceed, at any moment, 10 % of the total direct State debt. -/
def art87Ok (exposureAmount totalDebt : Int) : Prop :=
  scaled exposureAmount 100000 ≤ scaled totalDebt 10000

theorem art87_iff (e t : Int) : art87Ok e t ↔ e * 10 ≤ t := by
  simp only [art87Ok, scaled]; constructor <;> intro h <;> omega

/-! ## Art. 88 -/

/-- Source: Lei 55-A/2010 [decreto] art. 88 (vigor 1900-01-01). Accumulated outstanding floating debt may not exceed EUR 25 000 000 000 at any moment. -/
def art88Ok (outstanding : Int) : Prop := outstanding ≤ eur 25000000000

/-! ## Art. 90 and 92 -/

/-- Source: Lei 55-A/2010 [decreto] art. 90 n.º 4 a) (vigor 1900-01-01). Derivative expenses net of receipts; the balance is always entered as expenditure (a negative entry if receipts exceed expenses). -/
def art90n4aExpenditureEntry (derivExpenses derivReceipts : Int) : Int := derivExpenses - derivReceipts

/-- Source: Lei 55-A/2010 [decreto] art. 90 n.º 4 b) e c) (vigor 1900-01-01). Interest receipts (debt management, treasury surpluses and advances) are deducted from interest expenses. -/
def art90n4bcInterestEntry (interestExpenses interestReceipts : Int) : Int := interestExpenses - interestReceipts

/-- Source: Lei 55-A/2010 [decreto] art. 92 (vigor 2011-08-27). Exceptional extra net borrowing authorised: up to EUR 12 000 000 000, on top of the art. 84 maximum. -/
def art92Limit : Int := eur 12000000000

/-- Source: Lei 55-A/2010 [decreto] art. 90 n.º 5 (vigor 1900-01-01). Increase of net borrowing for art. 90 n.º 3 is allowed up to EUR 1 500 000 000 and reduces the art. 92 limit by the same amount. -/
def art90n5Reduced (increase : Int) : Option Int :=
  if 0 ≤ increase ∧ increase ≤ eur 1500000000 then some (art92Limit - increase) else none

/-- Source: Lei 55-A/2010 [decreto] art. 92 (vigor 2011-08-27). Borrowing increase under art. 92 (with the art. 90 n.º 5 reduction) is within the limit; art. 84 maximum is an input. -/
def art92Ok (art90n5Increase art92Increase : Int) : Prop :=
  match art90n5Reduced art90n5Increase with
  | none => False
  | some lim => art92Increase ≤ lim

/-- The art. 90 n.º 5 transfer conserves the total: what moves out of the art. 92 limit is exactly the increase. -/
theorem art90n5_conserves (inc lim : Int) (h : art90n5Reduced inc = some lim) : lim + inc = art92Limit := by
  unfold art90n5Reduced at h
  split at h
  · simp at h; simp only [art92Limit, eur] at *; omega
  · simp at h

/-! ## Art. 93 -/

inductive Region | acores | madeira
  deriving DecidableEq

/-- Source: Lei 55-A/2010 [decreto] art. 93 n.º 1 (vigor 1900-01-01). Transfers under art. 37 of LO 1/2007: Açores EUR 291 771 812, Madeira EUR 191 523 183. -/
def art93n1 : Region → Int
  | .acores => eur 291771812
  | .madeira => eur 191523183

/-- Source: Lei 55-A/2010 [decreto] art. 93 n.º 2 (vigor 1900-01-01). Transfers under art. 38 of LO 1/2007: Açores EUR 58 354 362, Madeira EUR 8 379 139. -/
def art93n2 : Region → Int
  | .acores => eur 58354362
  | .madeira => eur 8379139

/-- Source: Lei 55-A/2010 [decreto] art. 93 n.º 3 (vigor 1900-01-01). Further EUR 50 000 000 to Madeira under LO 2/2010. -/
def art93n3 : Region → Int
  | .acores => 0
  | .madeira => eur 50000000

/-- Source: Lei 55-A/2010 [decreto] art. 93 n.º 1 a 3 (vigor 1900-01-01). Total transferred to a region. -/
def art93Total (r : Region) : Int := art93n1 r + art93n2 r + art93n3 r

theorem art93_acores_exceeds_madeira : art93Total .madeira < art93Total .acores := by decide

/-! ## Art. 98 -/

/-- Source: Lei 55-A/2010 [decreto] art. 98 n.º 1 (vigor 1900-01-01). Value used for the IRS indexations: the 2010 RMMG while the IAS has not reached it, the IAS afterwards. -/
def art98n1Indexante (ias rmmg2010 : Int) : Int := if ias < rmmg2010 then rmmg2010 else ias

theorem art98n1_ge_both (ias r : Int) : ias ≤ art98n1Indexante ias r ∧ r ≤ art98n1Indexante ias r := by
  unfold art98n1Indexante; constructor <;> split <;> omega

/-- IRS categories. -/
inductive IrsCategory | A | B | E | F | G | H
  deriving DecidableEq

/-- Source: Lei 55-A/2010 [decreto] art. 98 n.º 2 e 3 (vigor 1900-01-01). In 2011, for a taxpayer with disability, gross income of category A, B or H counts for 90 %; the excluded part (10 %) is at most EUR 2 500 per category. Returns the excluded part in units of 10^-5 cent. -/
def art98ExcludedScaled (year : Nat) (disabled : Bool) (c : IrsCategory) (gross : Int) : Int :=
  if year = 2011 && disabled && (c == .A || c == .B || c == .H) then
    min (scaled gross 10000) (scaled (eur 2500) 100000)
  else 0

theorem art98_excluded_le_cap (y : Nat) (d : Bool) (c : IrsCategory) (g : Int) :
    art98ExcludedScaled y d c g ≤ eur 2500 * 100000 := by
  simp only [art98ExcludedScaled, scaled, eur]; split <;> omega

theorem art98_excluded_le_tenth (y : Nat) (d : Bool) (c : IrsCategory) (g : Int) (hg : 0 ≤ g) :
    art98ExcludedScaled y d c g ≤ g * 10000 := by
  simp only [art98ExcludedScaled, scaled, eur]; split <;> omega

/-! ## Art. 112 -/

/-- Fuel types of the additional. -/
inductive Fuel | gasoline | roadDiesel | colouredDiesel | other
  deriving DecidableEq

/-- Source: Lei 55-A/2010 [decreto] art. 112 n.º 1 (vigor 1900-01-01). Additional per litre in ten-thousandths of a euro: gasoline EUR 0,005 (50), road and coloured/marked diesel EUR 0,0025 (25). -/
def art112Rate : Fuel → Nat
  | .gasoline => 50
  | .roadDiesel => 25
  | .colouredDiesel => 25
  | .other => 0

/-- Source: Lei 55-A/2010 [decreto] art. 112 n.º 1 (vigor 1900-01-01). Yearly proceeds of the additional (ten-thousandths of a euro) that are own revenue of the permanent fund: capped at EUR 30 000 000 (3 × 10^11); only in 2011. -/
def art112FundRevenue (year : Nat) (rawProceeds : Nat) : Nat :=
  if year = 2011 then min rawProceeds 300000000000 else 0

/-- Source: Lei 55-A/2010 [decreto] art. 112 n.º 3 (vigor 1900-01-01). Retention rate for collection costs must be between 2 % and 3 % (inclusive), fixed by despacho. -/
def art112n3RetentionValid (r : Int) : Prop := 2000 ≤ r ∧ r ≤ 3000

/-- Source: Lei 55-A/2010 [decreto] art. 112 n.º 3 (vigor 1900-01-01). Amount retained by the DGAIEC out of the proceeds, in units of 10^-5 of the proceeds' unit. -/
def art112n3Retention (proceeds : Int) (r : Int) : Int := scaled proceeds r

theorem art112n3_retention_bounds (p : Int) (r : Int) (hp : 0 ≤ p) (h : art112n3RetentionValid r) :
    p * 2000 ≤ art112n3Retention p r ∧ art112n3Retention p r ≤ p * 3000 := by
  obtain ⟨h1, h2⟩ := h
  unfold art112n3Retention scaled
  exact ⟨Int.mul_le_mul_of_nonneg_left h1 hp, Int.mul_le_mul_of_nonneg_left h2 hp⟩

/-! ## Art. 122 -/

/-- Source: Lei 55-A/2010 [decreto] art. 122 n.º 1 (vigor 1900-01-01). Indexante for art. 48 EBF: the 2010 RMMG while the IAS is below it. -/
def art122n1Indexante (ias rmmg2010 : Int) : Int := if ias < rmmg2010 then rmmg2010 else ias

/-- Source: Lei 55-A/2010 [decreto] art. 122 n.º 2 (vigor 1900-01-01). In 2011 the limits of art. 62 n.º 3 and 12 EBF are 12/1000 of sales/services when donations go to anti-poverty initiatives and the recipient was previously recognised by the Finance Minister; none otherwise (the ordinary limit is outside this text). Result in units of 10^-5 cent. -/
def art122n2Limit (year : Nat) (antiPoverty recognised : Bool) (salesAndServices : Int) : Option Int :=
  if year = 2011 && antiPoverty && recognised then some (scaled salesAndServices 1200) else none

/-! ## Art. 134 -/

/-- Source: Lei 55-A/2010 [decreto] art. 134 (vigor 1900-01-01). The RFAI 2009 stays in force until 31 December 2011 (inclusive). -/
def art134InForce (d : Date) : Prop := d ≤ ⟨2011, 12, 31⟩

/-! ## Art. 136 -/

/-- Conditions of art. 136 n.º 1. -/
structure Art136Conditions where
  /-- a) beneficiary is a small or medium enterprise (DL 372/2007 annex). -/
  sme : Bool
  /-- b) partners are exclusively individuals, venture-capital companies or investors. -/
  eligiblePartners : Bool
  /-- c) taxable profit is not determined by indirect methods. -/
  notIndirectMethods : Bool

/-- Source: Lei 55-A/2010 [decreto] art. 136 n.º 1 e 2 (vigor 1900-01-01). Deduction of 3 % of cash contributions at incorporation or capital increase made in 2011-2013, taken in the period of the entry and the two following; in units of 10^-5 cent. -/
def art136Deduction (c : Art136Conditions) (entryYear periodYear : Nat) (cashEntries : Int) : Int :=
  if c.sme && c.eligiblePartners && c.notIndirectMethods && 2011 ≤ entryYear && entryYear ≤ 2013
      && entryYear ≤ periodYear && periodYear ≤ entryYear + 2 then
    scaled cashEntries 3000
  else 0

/-- Source: Lei 55-A/2010 [decreto] art. 136 n.º 3 (vigor 1900-01-01). Cumulation allowed only with interioridade benefits and if the total over three years does not exceed EUR 200 000 per beneficiary (de minimis). -/
def art136n3Cumulation (onlyInterioridade : Bool) (totalThreeYears : Int) : Prop :=
  onlyInterioridade = true ∧ totalThreeYears ≤ eur 200000

/-- The three yearly deductions add up to 9 % of the entry (3 % in each of three periods). -/
theorem art136_total_three_periods (c : Art136Conditions) (y : Nat) (a : Int)
    (h : c.sme = true) (h2 : c.eligiblePartners = true) (h3 : c.notIndirectMethods = true)
    (hy : 2011 ≤ y ∧ y ≤ 2013) :
    art136Deduction c y y a + art136Deduction c y (y + 1) a + art136Deduction c y (y + 2) a = scaled a 9000 := by
  unfold art136Deduction scaled
  have : (c.sme && c.eligiblePartners && c.notIndirectMethods) = true := by simp [h, h2, h3]
  simp [h, h2, h3, hy.1, hy.2]
  omega

theorem art136_none_outside_window (c : Art136Conditions) (y p : Nat) (a : Int) (h : p > y + 2) :
    art136Deduction c y p a = 0 := by
  unfold art136Deduction
  have : ¬ (p ≤ y + 2) := by omega
  simp [this]

/-! ## Art. 137 -/

/-- Facts for the exemption. -/
structure Art137Facts where
  schuldschein : Bool
  contractedByIGCP : Bool
  foreignSourceInterest : Bool
  nonResidentCreditor : Bool
  noPermanentEstablishment : Bool

/-- Source: Lei 55-A/2010 [decreto] art. 137 n.º 2 (vigor 1900-01-01). Verification of non-residence
must be made by the payment date or, if the beneficial owner is unknown then, within the 60 days
after. -/
def art137n2VerificationOnTime (ownerKnownAtPayment : Bool) (payment verification : Date) : Bool :=
  if ownerKnownAtPayment then decide (verification ≤ payment)
  else decide (verification ≤ lastDay payment 60)

/-- Interest paid on 2 March 2011: the 60 days end on Sunday, 1 May. -/
example : art137n2VerificationOnTime false ⟨2011, 3, 2⟩ ⟨2011, 5, 2⟩ = true ∧
    art137n2VerificationOnTime false ⟨2011, 3, 2⟩ ⟨2011, 5, 3⟩ = false ∧
    art137n2VerificationOnTime true ⟨2011, 3, 2⟩ ⟨2011, 3, 3⟩ = false := by decide +kernel

/-- Source: Lei 55-A/2010 [decreto] art. 137 n.º 1 e 2 (vigor 1900-01-01). Interest on IGCP Schuldscheindarlehen loans is exempt from IRS/IRC when the creditor is a non-resident without a permanent establishment to which the loan is attributed, subject to the timely verification. -/
def art137Exempt (f : Art137Facts) (verifiedOnTime : Bool) : Bool :=
  f.schuldschein && f.contractedByIGCP && f.foreignSourceInterest && f.nonResidentCreditor
    && f.noPermanentEstablishment && verifiedOnTime

/-! ## Art. 141 (bank levy regime) -/

/-- Kinds of entities for art. 2 n.º 1 of the regime. -/
inductive BankEntity
  | creditInstitutionPTSeat
  | subsidiaryInPT
  | branchInPT (seatOutsideEU : Bool)
  | other

/-- Source: Lei 55-A/2010 [decreto] art. 141 (regime art. 2 n.º 1) (vigor 1900-01-01). Taxpayers: credit institutions with head office in Portugal; subsidiaries in Portugal of credit institutions with head office elsewhere; branches in Portugal of credit institutions with head office outside the EU. -/
def bankLevyTaxpayer : BankEntity → Bool
  | .creditInstitutionPTSeat => true
  | .subsidiaryInPT => true
  | .branchInPT outside => outside
  | .other => false

/-- Source: Lei 55-A/2010 [decreto] art. 141 (regime art. 3 a)) (vigor 1900-01-01). Base a): liabilities less Tier 1 and Tier 2 own funds and deposits covered by the Deposit Guarantee Fund. -/
def baseA (liabilities tier1 tier2 guaranteedDeposits : Int) : Int :=
  liabilities - tier1 - tier2 - guaranteedDeposits

/-- Source: Lei 55-A/2010 [decreto] art. 141 (regime art. 4 n.º 1) (vigor 1900-01-01). Rate on base
a) in parts per million: between 0,01 % (100) and 0,05 % (500). -/
def rateAValid (r : Int) : Prop := 100 ≤ r ∧ r ≤ 500

/-- Source: Lei 55-A/2010 [decreto] art. 141 (regime art. 4 n.º 2) (vigor 1900-01-01). Rate on base
b) (notional of off-balance derivatives) in parts per million: between 0,000 10 % (1) and 0,000 20 %
(2). -/
def rateBValid (r : Int) : Prop := 1 ≤ r ∧ r ≤ 2

/-- Source: Lei 55-A/2010 [decreto] art. 141 (regime art. 3 e 4) (vigor 1900-01-01). Contribution, in units of 10^-6 cent, from both bases and their rates in parts per million. -/
def bankLevy (baseA : Int) (rateA : Int) (notionalDerivatives : Int) (rateB : Int) : Int :=
  baseA * rateA + notionalDerivatives * rateB

/-- Source: Lei 55-A/2010 [decreto] art. 141 (regime art. 5 e 6 n.º 1) (vigor 1900-01-01).
Declaration (annual, electronic) and payment are due by the last day of June of the year, or the
next working day. -/
def bankLevyDeadline (year : Nat) : Date := passaFim ⟨year, 6, 30⟩

/-- 30 June was a Sunday in 2013, 2019 and 2024. -/
example : bankLevyDeadline 2011 = ⟨2011, 6, 30⟩ ∧ bankLevyDeadline 2013 = ⟨2013, 7, 1⟩ ∧
    bankLevyDeadline 2019 = ⟨2019, 7, 1⟩ ∧ bankLevyDeadline 2024 = ⟨2024, 7, 1⟩ := by
  decide +kernel

/-- Source: Lei 55-A/2010 [decreto] art. 141 (regime art. 5 e 6 n.º 1) (vigor 1900-01-01). Declaration or payment on date `d` is on time for `year`. -/
def bankLevyOnTime (year : Nat) (d : Date) : Prop := d ≤ bankLevyDeadline year

/-- With valid rates, the contribution is bounded: at most 0,05 % of base a) plus 0,0002 % of the notional (nonnegative bases). -/
theorem bankLevy_le (a n : Int) (ra rb : Int) (ha : 0 ≤ a) (hn : 0 ≤ n) (hra : rateAValid ra) (hrb : rateBValid rb) :
    bankLevy a ra n rb ≤ a * 500 + n * 2 := by
  unfold rateAValid at hra; unfold rateBValid at hrb; unfold bankLevy
  have h1 : a * ra ≤ a * 500 := Int.mul_le_mul_of_nonneg_left hra.2 ha
  have h2 : n * rb ≤ n * 2 := Int.mul_le_mul_of_nonneg_left hrb.2 hn
  omega

/-! ## Authorisations (art. 142, 146, 148) -/

/-- Generic validity of a legislative authorisation lasting `duration` days from `start` (last valid day is start + duration). -/
def authorisationValid (start : Date) (duration : Nat) (d : Date) : Prop :=
  start ≤ d ∧ d.toDays ≤ start.toDays + duration

/-- Source: Lei 55-A/2010 [decreto] art. 142 n.º 3 (vigor 1900-01-01). The authorisation on DGAIEC electronic notifications lasts 90 days. -/
def art142Valid (start d : Date) : Prop := authorisationValid start 90 d

/-- Source: Lei 55-A/2010 [decreto] art. 148 n.º 3 (vigor 1900-01-01). The authorisation to revise the wine taxes lasts 180 days. -/
def art148Valid (start d : Date) : Prop := authorisationValid start 180 d

/-- Source: Lei 55-A/2010 [decreto] art. 148 n.º 2 b) (vigor 1900-01-01). Coordination tax: all wines produced or marketed in Portugal. -/
def art148CoordinationTaxApplies (producedOrMarketedInPT : Bool) : Bool := producedOrMarketedInPT

/-- Source: Lei 55-A/2010 [decreto] art. 148 n.º 2 b) (vigor 1900-01-01). Promotion tax: only wines produced in national territory. -/
def art148PromotionTaxApplies (producedInPT : Bool) : Bool := producedInPT

/-- Source: Lei 55-A/2010 [decreto] art. 146 n.º 4 (vigor 1900-01-01). The authorisation on professional internships lapses on 31 December 2011 (valid through that day). -/
def art146Valid (d : Date) : Prop := d ≤ ⟨2011, 12, 31⟩

/-- Facts for the scope of art. 146 n.º 2. -/
structure Art146Internship where
  selfEmployedWork : Bool
  curricular : Bool
  extracurricularPubliclyFunded : Bool
  mandatoryForPublicCareer : Bool

/-- Source: Lei 55-A/2010 [decreto] art. 146 n.º 2 (vigor 1900-01-01). Internships within the authorisation: all professional internships except self-employed, curricular, publicly co-funded extracurricular and mandatory for access to a public-employment career. -/
def art146InScope (i : Art146Internship) : Bool :=
  !(i.selfEmployedWork || i.curricular || i.extracurricularPubliclyFunded || i.mandatoryForPublicCareer)

/-- Source: Lei 55-A/2010 [decreto] art. 146 n.º 3 b) (vigor 1900-01-01). Maximum internship length authorised: 12 months, or up to 18 months where it is legally required to obtain a professional qualification. -/
def art146MaxMonths (legallyRequiredForQualification : Bool) : Nat :=
  if legallyRequiredForQualification then 18 else 12

/-- Source: Lei 55-A/2010 [decreto] art. 146 n.º 3 b) (vigor 1900-01-01). A length is within the authorised maximum. -/
def art146DurationOk (legallyRequiredForQualification : Bool) (months : Nat) : Prop :=
  months ≤ art146MaxMonths legallyRequiredForQualification

/-! ## Art. 158 n.º 3 -/

/-- Source: Lei 55-A/2010 [decreto] art. 158 n.º 3 (vigor 1900-01-01). Last day to pay the moderator
fee without the surcharge. -/
def art158n3Deadline (notification : Date) : Date := lastDay notification 10

/-- Source: Lei 55-A/2010 [decreto] art. 158 n.º 3 (vigor 1900-01-01). The fee owed on day
`payment`: after the 10 days from the notification, five times the original one, never below EUR
100. -/
def art158n3Fee (original : Int) (notification payment : Date) : Int :=
  if art158n3Deadline notification < payment then max (original * 5) (eur 100) else original

/-- Notified on Thursday, 10 March 2011: the 10 days end on Sunday, the 20th, and pass to Monday. -/
example : art158n3Fee 500 ⟨2011, 3, 10⟩ ⟨2011, 3, 21⟩ = 500 ∧
    art158n3Fee 500 ⟨2011, 3, 10⟩ ⟨2011, 3, 22⟩ = eur 100 := by decide +kernel

theorem art158n3_min100 (o : Int) (n p : Date) (h : art158n3Deadline n < p) :
    eur 100 ≤ art158n3Fee o n p := by
  simp only [art158n3Fee, eur]
  rw [if_pos h]
  omega

/-- A fee below EUR 20 is raised to exactly EUR 100, so the surcharge is then more than five times. -/
theorem art158n3_floor_binds (o : Int) (n p : Date) (h : art158n3Deadline n < p) (ho : 0 ≤ o)
    (hl : o < eur 20) : art158n3Fee o n p = eur 100 := by
  simp only [art158n3Fee, eur] at *
  rw [if_pos h]
  omega

/-! ## Art. 162 -/

/-- Source: Lei 55-A/2010 [decreto] art. 162 n.º 1 e 2 (vigor 1900-01-01). 10 % on the part of the monthly total of pensions paid to one holder above EUR 5 000; in units of 10^-5 cent. -/
def art162Contribution (monthlyTotal : Int) : Int :=
  if monthlyTotal > eur 5000 then scaled (monthlyTotal - eur 5000) 10000 else 0

/-- Source: Lei 55-A/2010 [decreto] art. 162 n.º 3 (vigor 1900-01-01). The contribution goes to social security for pensions paid by the Centro Nacional de Pensões, to the CGA otherwise. -/
def art162GoesToSocialSecurity (paidByCNP : Bool) : Bool := paidByCNP

/-- Net monthly total after the contribution, in units of 10^-5 cent. -/
def art162NetScaled (monthlyTotal : Int) : Int := scaled monthlyTotal 100000 - art162Contribution monthlyTotal

/-- No cliff: the net amount never falls when the gross pension rises. -/
theorem art162_net_monotone (x y : Int) (h : x ≤ y) : art162NetScaled x ≤ art162NetScaled y := by
  simp only [art162NetScaled, art162Contribution, scaled, eur]; split <;> split <;> omega

theorem art162_zero_up_to_5000 (x : Int) (h : x ≤ eur 5000) : art162Contribution x = 0 := by
  simp only [art162Contribution, eur] at *; simp; omega

/-! ## Art. 167 to 169 -/

/-- Source: Lei 55-A/2010 [decreto] art. 167 (vigor 1900-01-01). 50 % of the proceeds of sale of goods forfeited to the State under CPP art. 186 or DL 15/93 art. 35 n.º 1 and 36 revert to the Fundo para a Modernização da Justiça (units of 10^-5 cent). -/
def art167JusticeFundShare (forfeitedUnderListedProvisions : Bool) (proceeds : Int) : Int :=
  if forfeitedUnderListedProvisions then scaled proceeds 50000 else 0

/-- Source: Lei 55-A/2010 [decreto] art. 168 n.º 1 (vigor 1900-01-01). Compulsory deposits held at CGD on 1 January 2004 and not yet transferred to IGFIJ are transferred immediately, with no formality or court order. -/
def art168n1MustTransfer (existedOn2004Jan1 alreadyTransferred : Bool) : Bool := existedOn2004Jan1 && !alreadyTransferred

/-- Source: Lei 55-A/2010 [decreto] art. 168 n.º 2 (vigor 1900-01-01). IGFIJ may notify CGD to
transfer later-identified deposits within 30 days; last day of the term. -/
def art168n2Deadline (notification : Date) : Date := lastDay notification 30

/-- Notified on 4 March 2011: the 30 days end on Sunday, 3 April. -/
example : art168n2Deadline ⟨2011, 3, 4⟩ = ⟨2011, 4, 4⟩ := by decide +kernel

/-- The right to the return of court deposits prescribes five years after the holder's notification,
unless a special rule says otherwise; the end is passed from a Sunday or holiday.

Source: Lei 55-A/2010 [decreto] art. 169 n.º 1 (vigor 1900-01-01);
DL 47344/1966 [anexo] arts. 279 c), e) and 296 (vigor 1900-01-01). -/
def art169Prescribed (specialRuleOtherwise : Bool) (notified today : Date) : Prop :=
  specialRuleOtherwise = false ∧ passaFim (Law.Prazos.addMonths notified 60) < today

/-- Notified on 6 March 2011: the five years end on Sunday, 6 March 2016, so Monday is still in
time. -/
example : ¬ art169Prescribed false ⟨2011, 3, 6⟩ ⟨2016, 3, 7⟩ ∧
    art169Prescribed false ⟨2011, 3, 6⟩ ⟨2016, 3, 8⟩ := by
  unfold art169Prescribed
  decide +kernel

/-- Source: Lei 55-A/2010 [decreto] art. 169 n.º 2 (vigor 1900-01-01). Prescribed sums are lost to the IGFIJ, I. P.; sum lost to IGFIJ. -/
def art169n2LostToIGFIJ (prescribed : Bool) (amount : Int) : Int := if prescribed then amount else 0

/-! ## Art. 183 -/

/-- Source: Lei 55-A/2010 [decreto] art. 183 n.º 2 (vigor 1900-01-01). Management bodies must contact suppliers to renegotiate when agreed or actual payment terms exceed 60 days. -/
def art183n2MustRenegotiate (agreedDays effectiveDays : Nat) : Bool := decide (agreedDays > 60) || decide (effectiveDays > 60)

/-- Debts are in chronological order. -/
def chronological : List Date → Bool
  | a :: b :: t => decide (a ≤ b) && chronological (b :: t)
  | _ => true

/-- Source: Lei 55-A/2010 [decreto] art. 183 n.º 4 (vigor 1900-01-01). Payments to suppliers follow the chronological order of the debts (dates of the debts in payment order). -/
def art183n4Respected (debtDatesInPaymentOrder : List Date) : Bool := chronological debtDatesInPaymentOrder

/-- Last day of the month after the one containing `d`. -/
def lastDayNextMonth (d : Date) : Date :=
  let m' := if d.m = 12 then 1 else d.m + 1
  let y' := if d.m = 12 then d.y + 1 else d.y
  ⟨y', m', Date.daysInMonth y' m'⟩

/-- Source: Lei 55-A/2010 [decreto] art. 183 n.º 7 (vigor 1900-01-01). The IGF publishes its summary
by the end of the month following the end of the semester, or the next working day. -/
def art183n7Deadline (semesterEnd : Date) : Date := passaFim (lastDayNextMonth semesterEnd)

/-- 31 July 2011 is a Sunday. -/
theorem art183n7_deadlines :
    art183n7Deadline ⟨2011, 6, 30⟩ = ⟨2011, 8, 1⟩ ∧
      art183n7Deadline ⟨2011, 12, 31⟩ = ⟨2012, 1, 31⟩ := by decide +kernel

/-- Source: Lei 55-A/2010 [decreto] art. 183 n.º 8 (vigor 1900-01-01). Tables for the situation at 31 December 2010 must be published by the end of March 2011. -/
def art183n8OnTime (d : Date) : Prop := d ≤ ⟨2011, 3, 31⟩

/-- Source: Lei 55-A/2010 [decreto] art. 183 n.º 9 (vigor 1900-01-01). Managers are financially and disciplinarily liable when they had, or could access, funds and did not pay suppliers as agreed or did not create the conditions to do so. -/
def art183n9Liable (hadFunds canAccessFunds paidAsAgreed createdConditions : Bool) : Bool :=
  (hadFunds || canAccessFunds) && (!paidAsAgreed || !createdConditions)

/-- Source: Lei 55-A/2010 [decreto] art. 183 n.º 10 (vigor 1900-01-01). Of the art. 84 borrowing authorisation, up to EUR 1 000 000 000 is for settling supplier debts. -/
def art183n10EarmarkOk (earmarked : Int) : Prop := earmarked ≤ eur 1000000000

/-- Recipients of the financing. -/
inductive Financed | entity | region | municipality

/-- Source: Lei 55-A/2010 [decreto] art. 183 n.º 12 (vigor 1900-01-01). For regional and municipal companies the financing goes to the region or municipality. -/
def art183n12Recipient (regionalCompany municipalCompany : Bool) : Financed :=
  if regionalCompany then .region else if municipalCompany then .municipality else .entity

/-! ## Art. 185-A -/

/-- Source: Lei 55-A/2010 [decreto] art. 185-A (vigor 2011-12-01). The 5 % variable IRS participation of the regions' local authorities is deducted from the IRS collected in the region; units of 10^-5 cent. -/
def art185AParticipation (irsCollectedInRegion : Int) : Int := scaled irsCollectedInRegion 5000

/-- Source: Lei 55-A/2010 [decreto] art. 185-A (vigor 2011-12-01). Regional IRS revenue after deduction of the local authorities' participation; units of 10^-5 cent. -/
def art185ARegionalRevenue (irsCollectedInRegion : Int) : Int :=
  scaled irsCollectedInRegion 100000 - art185AParticipation irsCollectedInRegion

theorem art185A_conserves (x : Int) :
    art185ARegionalRevenue x + art185AParticipation x = scaled x 100000 := by
  unfold art185ARegionalRevenue; omega

end Law.Acts.Lei_55_A_2010.P012
