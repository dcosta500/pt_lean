import Law.Common

/-!
# Varios batch 2005 — DL 154/1999, DL 159/1999, DL 523/1999, DL 4/1999, DL 152/2000, DL 7/2002,
# DL 134/2003

## Articles formalized (text read from `data/dre.sqlite3`)
* `DL 154/1999 art. 12`: accessory suspension of the right to use the "certificado de marca", up to
  two years from the final conviction, only when gravity and guilt justify it (`suspensionLawful`).
* `DL 159/1999` (work-accident insurance of self-employed workers):
  art. 3 territorial validity (`covered`); art. 4 n.º 1 minimum validity of the proof document
  (`proofDocValid`); art. 8 n.º 2 insurer's report to the court (`courtReportDeadline`);
  art. 9 insured annual remuneration floor, proof of income and indemnity base (`remunerationOk`,
  `indemnityBase`); art. 11 n.º 1 coima frame in escudos (`coimaFrame`).
* `DL 523/1999` (commerce cooperatives): art. 7 membership requirements and loss (`admissible`,
  `losesMembership`); art. 8 minimum capital entry (`minEntry`); art. 10 n.º 1 statutory audit
  (`auditRequired`); art. 16 entry into force (`dl523InForce`).
* `DL 4/1999` (pig sector): art. 2 moratorium (one-year extension, bonus levels); art. 3 credit line
  (maturity ≤ one year, bonus levels); art. 7 consequences of default (`defaultEffects`).
* `DL 152/2000 art. 8`: 40 % / 60 % split of coima proceeds (`splitInac`, `splitState`).
* `DL 7/2002` (State guarantee, war/terrorism risks in aviation): art. 2 beneficiaries
  (`beneficiary`); art. 3 duration (`guaranteeValid`); art. 5 n.º 4–5 lapse and late application
  (`coverageStart`); art. 7 caps on the fee (`airlinePerPassengerCapUsdCents`, `feeCapRate`) and
  the pro rata rule (`proRata`).
* `DL 134/2003` (register of religious legal persons): art. 7 deadlines (60 days to supply, 90 days
  to notify); art. 9 exhaustive refusal grounds, 30-day hearing, binding opinion; art. 10 ex officio
  inscription after one year (+ suspension); art. 11 90-day duty to communicate changes and 30-day
  hearing; art. 20 three-year conversion window from entry into force (2003-12-01, art. 22).

## Triaged
* `DL 154/1999 art. 13`: competence (ASAE) and distribution of proceeds by reference to the RJCE.

## Modelling choices
* Money in cents (`Cents`); escudo amounts of DL 159/1999 art. 11 kept in escudos (no conversion
  is stated in the article). USD amounts of DL 7/2002 in US cents.
* Periods of years/months on calendar dates use `addYears` (corresponding day; if missing, last day
  of the month). "Até dois anos" / "não superior a 15 dias" / "nunca inferior a um ano" are inclusive.
* DL 523/1999 art. 10 "ultrapassem" is strict (`>`); exactly reaching a limit does not count.
* DL 523/1999 art. 16 "30 dias após a sua publicação" (publication 1999-12-10, DB header): the date
  30 days after publication is 2000-01-09 (`dl523Day30`). Whether the act is in force on that day or
  the next is a counting convention not settled by the article; both are kept (`dl523InForce`
  takes the convention as a `Bool`).
* DL 4/1999 art. 2 n.º 3 "após 1 de Outubro" names no year; the cut-off is a parameter.
* DL 7/2002 has no entry-into-force article in the DB; its entry date is a parameter of art. 5 n.º 4.
* Judgment terms (gravity/guilt, "devidamente localizado", conformity of documents) are `Bool` inputs.

## Theorems
* `suspension_le_two_years`, `suspension_needs_justification`.
* `covered_15_inclusive`, `covered_16_needs_extension`.
* `courtReport_none_for_temporary`.
* `remuneration_floor_readings_differ`: art. 9 n.º 1 read literally ("ou a qualquer outro valor")
  admits a value below the floor; read with n.º 2 it does not (see Notes).
* `indemnity_without_proof_demand`: if no proof was demanded, the insured value is the base.
* `audit_two_of_three`, `audit_needs_consecutive`, `audit_limits_strict`.
* `dl523Day30_value`.
* `bonus_same_moratorium_line`, `bonus_cliff_20_21`: arts. 2 n.º 6 and 3 n.º 4 give identical
  levels; closed-cycle units drop from 100 % to 70 % between 20 and 21 sows.
* `split_total`: 40 % + 60 % distributes the whole coima.
* `airline_cap_two_layers`.
* `exofficio_after_supply`: art. 10 n.º 2 suspension applies only to churches/communities.
* `conversion_deadline_value`: art. 20 n.º 2 window ends 2006-12-01.

## Notes (not findings)
* DL 159/1999 art. 9 n.º 1 "no mínimo, a 14 vezes … ou a qualquer outro valor, à escolha do
  trabalhador": literally the alternative has no floor, but "no mínimo" and n.º 2 ("qualquer valor
  superior à remuneração mínima") show the choice is of a higher value; `remunerationOk` encodes
  that reading, the literal one is shown in `remuneration_floor_readings_differ`.
* DL 7/2002 art. 5 n.º 4 cites "Resolução do Conselho de Ministros n.º 153/2000, de 27 de
  Setembro" although the events are of September 2001; art. 7 n.º 3 refers to "taxas referidas no
  número anterior" (the taxes are in n.º 1). Drafting slips with no effect on the rules encoded.
* DL 134/2003 art. 9 n.º 3 "fundada na aplicação do número anterior": every intention of refusal is
  communicated under n.º 2, so the binding-opinion step applies to all refusals.
* DL 7/2002 is spent (guarantee until 2002-01-31 unless extended by despacho); formalized as written.

## Findings
None.
-/

namespace Law.Acts.Varios.P2005

open Law

/-- Calendar addition of whole years: corresponding day, else last day of that month. -/
def addYears (t : Date) (n : Nat) : Date :=
  ⟨t.y + n, t.m, min t.d (Date.daysInMonth (t.y + n) t.m)⟩

/-! ## DL 154/1999 art. 12 -/

/-- Source: DL 154/1999 [corpo] art. 12 (vigor 2021-07-28). Accessory suspension of the use of the
certificado de marca: only when gravity and guilt justify it (`justified`), simultaneously with a
coima, and ending no later than two years after the final conviction (`decision`). -/
def suspensionLawful (justified withCoima : Bool) (decision suspEnd : Date) : Prop :=
  justified = true ∧ withCoima = true ∧ decision ≤ suspEnd ∧ suspEnd ≤ addYears decision 2

theorem suspension_le_two_years (j c : Bool) (d e : Date) (h : suspensionLawful j c d e) :
    e ≤ addYears d 2 := h.2.2.2

theorem suspension_needs_justification (c : Bool) (d e : Date) :
    ¬ suspensionLawful false c d e := by
  intro h; exact absurd h.1 (by decide)

/-! ## DL 159/1999 -/

inductive Territory | national | euMember | nonEu
  deriving DecidableEq, Repr

/-- Source: DL 159/1999 [corpo] art. 3 (vigor 1900-01-01). Territorial validity: national territory
always; an EU member state where the worker works for a period not over 15 days; longer EU periods
or non-EU states only if the extension was contracted. -/
def covered (t : Territory) (days : Nat) (extensionContracted : Bool) : Bool :=
  match t with
  | .national => true
  | .euMember => days ≤ 15 || extensionContracted
  | .nonEu => extensionContracted

theorem covered_15_inclusive : covered .euMember 15 false = true := by decide
theorem covered_16_needs_extension (d : Nat) (h : 15 < d) :
    covered .euMember d false = false := by
  simp [covered]; omega

/-- Source: DL 159/1999 [corpo] art. 4 n.º 1 (vigor 1900-01-01). The insurer's proof document must
identify the worker and state a validity period never shorter than one year. -/
def proofDocValid (identifiesWorker : Bool) (validFrom validTo : Date) : Prop :=
  identifiesWorker = true ∧ addYears validFrom 1 ≤ validTo

inductive AccidentOutcome | noPermanent | permanentIncapacity | death
  deriving DecidableEq, Repr

/-- How the insurer must report to the court. -/
inductive CourtReport | none | writtenBy (deadline : Date) | immediateElectronic
  deriving DecidableEq, Repr

/-- Source: DL 159/1999 [corpo] art. 8 n.º 2 (vigor 2024-11-10). Insurer's report to the court:
permanent incapacity — in writing within eight days of the discharge ("alta"); death — immediately,
by e-mail or another channel with message registration; other accidents — no duty under n.º 2. -/
def courtReportDeadline (o : AccidentOutcome) (alta : Date) : CourtReport :=
  match o with
  | .noPermanent => .none
  | .permanentIncapacity => .writtenBy (alta.addDays 8)
  | .death => .immediateElectronic

theorem courtReport_none_for_temporary (a : Date) :
    courtReportDeadline .noPermanent a = .none := rfl

/-- Source: DL 159/1999 [corpo] art. 9 n.º 1 (vigor 1900-01-01). Floor of the annual remuneration:
14 times the highest minimum monthly wage (`rmmHighest`, a parameter). -/
def remunerationFloor (rmmHighest : Cents) : Cents := 14 * rmmHighest

/-- Source: DL 159/1999 [corpo] art. 9 n.º 1 (vigor 1900-01-01). Reading adopted: the worker
chooses any annual value not below the floor. -/
def remunerationOk (rmmHighest chosen : Cents) : Prop := remunerationFloor rmmHighest ≤ chosen

/-- Literal reading of art. 9 n.º 1: the floor, "ou a qualquer outro valor" (no lower bound). -/
def remunerationOkLiteral (_rmmHighest chosen : Cents) : Prop := 0 ≤ chosen

theorem remuneration_floor_readings_differ (r : Cents) (hr : 0 < r) :
    remunerationOkLiteral r (14 * r - 1) ∧ ¬ remunerationOk r (14 * r - 1) := by
  unfold remunerationOkLiteral remunerationOk remunerationFloor; unfold Cents at *; omega

/-- Source: DL 159/1999 [corpo] art. 9 n.º 2 (vigor 1900-01-01). The insurer may demand proof of
income only for values above the floor. -/
def mayDemandProof (rmmHighest chosen : Cents) : Bool := decide (remunerationFloor rmmHighest < chosen)

/-- Source: DL 159/1999 [corpo] art. 9 n.º 3 (vigor 1900-01-01). Base for the indemnity: if no
proof was demanded at subscription or amendment, always the insured value; otherwise the insured
value as proved (`provedValue`, outside the article). -/
def indemnityBase (proofDemanded : Bool) (insured provedValue : Cents) : Cents :=
  if proofDemanded then provedValue else insured

theorem indemnity_without_proof_demand (i p : Cents) : indemnityBase false i p = i := rfl

/-- Source: DL 159/1999 [corpo] art. 11 n.º 1 (vigor 1900-01-01). Coima frame, in escudos, for a
self-employed worker who fails the art. 1 n.º 1 insurance duty, unless exempt under art. 1 n.º 2. -/
def coimaFrame (insured exempt : Bool) : Option (Nat × Nat) :=
  if insured || exempt then none else some (10000, 100000)

/-! ## DL 523/1999 -/

/-- Source: DL 523/1999 [corpo] art. 7 n.º 1 (vigor 1900-01-01). Admission as a member of a
commerce cooperative: legal person engaged in commerce or industry, holding the legal-person
identification card, with its own establishment in activity and duly located. -/
def admissible (legalPerson commerceOrIndustry hasCard ownEstablishmentActive dulyLocated : Bool) :
    Bool :=
  legalPerson && commerceOrIndustry && hasCard && ownEstablishmentActive && dulyLocated

/-- Source: DL 523/1999 [corpo] art. 7 n.º 2 (vigor 1900-01-01). Membership is lost when the
requirements stop being met and the activity is not resumed within two years. -/
def losesMembership (requirementsLostOn : Date) (resumedOn : Option Date) (today : Date) : Prop :=
  addYears requirementsLostOn 2 < today ∧
    match resumedOn with
    | none => True
    | some r => addYears requirementsLostOn 2 < r

/-- Source: DL 523/1999 [corpo] art. 8 (vigor 1900-01-01). Minimum capital entry per member:
100 €, or a higher amount fixed by the statutes. -/
def minEntry (statutory : Option Cents) : Cents :=
  match statutory with
  | none => 10000
  | some s => max 10000 s

/-- One year's figures for art. 10. -/
structure YearFigures where
  balance : Cents
  sales : Cents
  workers : Nat

/-- Source: DL 523/1999 [corpo] art. 10 n.º 1 (vigor 1900-01-01). At least two of the three limits
exceeded in a year: balance 1 500 000 €, net sales and other income 3 000 000 €, 50 workers. -/
def exceedsTwo (f : YearFigures) : Bool :=
  let a := decide (f.balance > 150000000)
  let b := decide (f.sales > 300000000)
  let c := decide (f.workers > 50)
  (a && b) || (a && c) || (b && c)

/-- Source: DL 523/1999 [corpo] art. 10 n.º 1 (vigor 1900-01-01). Statutory audit required when
two of the three limits are exceeded in two consecutive years. -/
def auditRequired (prev cur : YearFigures) : Bool := exceedsTwo prev && exceedsTwo cur

theorem audit_two_of_three :
    auditRequired ⟨150000001, 300000001, 0⟩ ⟨150000001, 0, 51⟩ = true := by decide

theorem audit_needs_consecutive (big : YearFigures) :
    auditRequired ⟨0, 0, 0⟩ big = false := by
  simp [auditRequired, exceedsTwo]

theorem audit_limits_strict :
    auditRequired ⟨150000000, 300000000, 50⟩ ⟨150000000, 300000000, 50⟩ = false := by decide

/-- Source: DL 523/1999 [corpo] art. 16 (vigor 1900-01-01). "30 dias após a sua publicação"
(publication 1999-12-10): the 30th day after publication. -/
def dl523Day30 : Date := Date.addDays ⟨1999, 12, 10⟩ 30

theorem dl523Day30_value : dl523Day30 = ⟨2000, 1, 9⟩ := by decide

/-- Source: DL 523/1999 [corpo] art. 16 (vigor 1900-01-01). In force on `d`; `onDay30` selects
whether the 30th day itself is included (counting convention). -/
def dl523InForce (onDay30 : Bool) (d : Date) : Prop :=
  if onDay30 then dl523Day30 ≤ d else dl523Day30 < d

/-! ## DL 4/1999 -/

inductive PigActivity | piglets | rearing | closedCycle
  deriving DecidableEq, Repr

/-- Source: DL 4/1999 [corpo] art. 2 n.º 6 (vigor 1900-01-01). Bonus level of the moratorium
instalment, in milli-percent of the reference rate: piglet production or rearing 70 %; closed cycle
100 % with at most 20 sows, 70 % otherwise. -/
def moratoriumBonus (a : PigActivity) (sows : Nat) : Rate :=
  match a with
  | .piglets | .rearing => 70000
  | .closedCycle => if sows ≤ 20 then 100000 else 70000

/-- Source: DL 4/1999 [corpo] art. 3 n.º 4 (vigor 1900-01-01). Bonus level of the new short-term
credit line, same scale as art. 2 n.º 6. -/
def creditLineBonus (a : PigActivity) (sows : Nat) : Rate :=
  match a with
  | .piglets | .rearing => 70000
  | .closedCycle => if sows ≤ 20 then 100000 else 70000

theorem bonus_same_moratorium_line (a : PigActivity) (s : Nat) :
    moratoriumBonus a s = creditLineBonus a s := by
  cases a <;> rfl

theorem bonus_cliff_20_21 :
    moratoriumBonus .closedCycle 20 = 100000 ∧ moratoriumBonus .closedCycle 21 = 70000 := by
  decide

/-- Source: DL 4/1999 [corpo] art. 2 n.º 2 (vigor 1900-01-01). The moratorium extends the
repayment plan (capital and interest) by one year; per n.º 5 repayment is in a single instalment. -/
def moratoriumRepayment (originalMaturity : Date) : Date := addYears originalMaturity 1

/-- Source: DL 4/1999 [corpo] art. 2 n.º 3 (vigor 1900-01-01). The moratorium starts on the first
maturity, among the eligible operations, falling after 1 October (`cutoff`; year not stated). -/
def moratoriumStart (cutoff : Date) (maturities : List Date) : Option Date :=
  (maturities.filter (fun m => decide (cutoff < m))).foldl
    (fun acc m => match acc with
      | none => some m
      | some a => if m < a then some m else some a) none

/-- Source: DL 4/1999 [corpo] art. 3 n.º 3 (vigor 1900-01-01). Credit-line operations mature no
later than one year after the first (or only) drawdown. -/
def creditMaturityOk (firstUse maturity : Date) : Prop := maturity ≤ addYears firstUse 1

/-- Consequences of default under art. 7. -/
structure DefaultEffects where
  stopBonus : Bool
  refundPaidBonus : Bool
  suspensionEnds : Date
  contractualInterestSince : Option Date

/-- Source: DL 4/1999 [corpo] art. 7 n.º 1-2 (vigor 1900-01-01). Default by the beneficiary: bonus
payments stop, bonuses already processed are refunded, and access to bonus credit lines is
suspended for one year from the credit's maturity; under the art. 2 moratorium the borrower also
pays contractual interest from the last count before the default. -/
def defaultEffects (creditMaturity : Date) (isMoratorium : Bool) (lastCountBeforeDefault : Date) :
    DefaultEffects :=
  { stopBonus := true
    refundPaidBonus := true
    suspensionEnds := addYears creditMaturity 1
    contractualInterestSince := if isMoratorium then some lastCountBeforeDefault else none }

/-! ## DL 152/2000 art. 8 -/

/-- Source: DL 152/2000 [corpo] art. 8 (vigor 1900-01-01). INAC's share of coima proceeds: 40 %
(exact, in units of 10⁻⁵ cent). -/
def splitInac (c : Cents) : Int := scaled c 40000

/-- Source: DL 152/2000 [corpo] art. 8 (vigor 1900-01-01). State's share: 60 %. -/
def splitState (c : Cents) : Int := scaled c 60000

theorem split_total (c : Cents) : splitInac c + splitState c = scaled c 100000 := by
  unfold splitInac splitState scaled; unfold Cents at *; omega

/-! ## DL 7/2002 -/

inductive AviationEntity | airlinePt | airportManager | otherAirportProvider | atsProvider | other
  deriving DecidableEq, Repr

/-- Source: DL 7/2002 [corpo] art. 2 (vigor 1900-01-01). Beneficiaries: the four listed kinds of
entity whose third-party war/terrorism cover was cancelled unilaterally by the insurers with effect
from 2001-09-24 23:59. -/
def beneficiary (e : AviationEntity) (cancelledUnilaterally cancelledFrom20010924 : Bool) : Bool :=
  e != .other && cancelledUnilaterally && cancelledFrom20010924

/-- Source: DL 7/2002 [corpo] art. 3 (vigor 1900-01-01). The guarantee is valid until 2002-01-31,
or until the date fixed by a joint despacho extending it. -/
def guaranteeValid (extendedTo : Option Date) (d : Date) : Prop :=
  d ≤ (extendedTo.getD ⟨2002, 1, 31⟩)

/-- Source: DL 7/2002 [corpo] art. 5 n.º 4-5 (vigor 1900-01-01). Start of State cover: an
application filed within 15 days of entry into force (`entry`, a parameter) keeps the cover of the
earlier RCM (`priorStart`); otherwise that cover lapses and State cover starts on the filing date. -/
def coverageStart (entry priorStart filed : Date) : Date :=
  if filed ≤ entry.addDays 15 then priorStart else filed

/-- Source: DL 7/2002 [corpo] art. 7 n.º 1 a) (vigor 1900-01-01). Airlines, third-party
non-passenger liability, cumulative cap per passenger in US cents: 0.35 USD for the 50–150 MUSD
layer plus 0.35 USD for the 150–1000 MUSD layer. -/
def airlinePerPassengerCapUsdCents (layer50to150 layer150to1000 : Bool) : Nat :=
  (if layer50to150 then 35 else 0) + (if layer150to1000 then 35 else 0)

theorem airline_cap_two_layers : airlinePerPassengerCapUsdCents true true = 70 := rfl

inductive FeeCase | airlineCargo | airportNoCommercialCover | airportPartialCover
  deriving DecidableEq, Repr

/-- Source: DL 7/2002 [corpo] art. 7 n.º 1 b)-c) (vigor 1900-01-01). Maximum fee as a rate
(milli-percent) of the stated premium: cargo 50 % of the pre-11-September commercial premium;
airports/ATS with no commercial cover 50 % of the premium at 11 September; with partial cover 33 % of
the new market premium (on the difference of limits). -/
def feeCapRate : FeeCase → Rate
  | .airlineCargo => 50000
  | .airportNoCommercialCover => 50000
  | .airportPartialCover => 33000

/-- Source: DL 7/2002 [corpo] art. 7 n.º 2 (vigor 1900-01-01). Pro rata of the annual premium over
the days of effective State protection (exact numerator over 365 · 10⁵ when combined with a rate). -/
def proRata (annualPremium : Cents) (r : Rate) (protectedDays : Nat) : Int :=
  scaled annualPremium r * protectedDays

/-! ## DL 134/2003 -/

/-- Source: DL 134/2003 [corpo] art. 7 n.º 1 (vigor 1900-01-01). Deadline to supply missing
documents: 60 days from the notification. -/
def supplyDeadline (notified : Date) : Date := notified.addDays 60

/-- Source: DL 134/2003 [corpo] art. 7 n.º 3 (vigor 1900-01-01). Any notification under n.º 1 or
n.º 2 must be made within 90 days of receipt of the application. -/
def notificationTimely (received notified : Date) : Prop := notified ≤ received.addDays 90

inductive RefusalGround | missingRequirements | forgedDocument | constitutionalLimits
  deriving DecidableEq, Repr

/-- Source: DL 134/2003 [corpo] art. 9 n.º 1-3 (vigor 1900-01-01). A final refusal requires one of
the three exhaustive grounds, the 30-day hearing of the applicant (from the communication of the
intent) to have run or the reply to be in, and the binding opinion of the Comissão da Liberdade
Religiosa to be favourable to refusal. -/
def refusalLawful (ground : Option RefusalGround) (intentCommunicated decision : Date)
    (replied opinionFavoursRefusal : Bool) : Prop :=
  ground.isSome ∧ (replied = true ∨ intentCommunicated.addDays 30 < decision) ∧
    opinionFavoursRefusal = true

/-- Source: DL 134/2003 [corpo] art. 10 n.º 1-2 (vigor 1900-01-01). Date after which inscription is
made ex officio, absent inscription and registered-letter refusal: one year from the application,
plus (for churches/communities or their representative body) the days of suspension for the
art. 7 supply or hearing. -/
def exOfficioDate (applied : Date) (churchOrCommunity : Bool) (suspensionDays : Nat) : Date :=
  (addYears applied 1).addDays (if churchOrCommunity then suspensionDays else 0)

/-- Source: DL 134/2003 [corpo] art. 10 n.º 1 (vigor 1900-01-01). Ex officio inscription is due. -/
def exOfficioDue (applied today : Date) (church : Bool) (susp : Nat)
    (inscribed refusalNotified : Bool) : Prop :=
  inscribed = false ∧ refusalNotified = false ∧ exOfficioDate applied church susp ≤ today

/-- Example: an application of 2004-03-10 with the full 60-day supply period becomes due for ex
officio inscription on 2005-05-09 for a church, but on 2005-03-10 for other religious legal persons
(n.º 2 suspends only for churches/communities and their representative bodies). -/
theorem exofficio_after_supply :
    exOfficioDate ⟨2004, 3, 10⟩ true 60 = ⟨2005, 5, 9⟩ ∧
      exOfficioDate ⟨2004, 3, 10⟩ false 60 = ⟨2005, 3, 10⟩ := by decide +kernel

/-- Source: DL 134/2003 [corpo] art. 11 n.º 1-3 (vigor 1900-01-01). Changes must be communicated
within 90 days of occurring; after that the RNPC may annotate them ex officio, giving the entity 30
days to respond. Returns (communication deadline, response deadline for an ex officio notice). -/
def modificationDeadlines (changed exOfficioNotice : Date) : Date × Date :=
  (changed.addDays 90, exOfficioNotice.addDays 30)

/-- Source: DL 134/2003 [corpo] art. 11 n.º 2 (vigor 1900-01-01). Ex officio annotation available
only for changes not communicated within the 90 days. -/
def mayAnnotateExOfficio (changed today : Date) (communicated : Bool) : Prop :=
  communicated = false ∧ changed.addDays 90 < today

/-- Source: DL 134/2003 [corpo] art. 20 n.º 2 (vigor 2011-12-01). Conversion into a religious legal
person may be requested within three years of the entry into force of the act (2003-12-01, art. 22). -/
def conversionDeadline : Date := addYears ⟨2003, 12, 1⟩ 3

/-- Source: DL 134/2003 [corpo] art. 20 n.º 2-5 (vigor 2011-12-01). After the deadline without a
request, the file is sent to the RNPC for ex officio inscription (n.º 4) and the old register is
extinguished (n.º 5). -/
def transferExOfficio (requested : Bool) (today : Date) : Prop :=
  requested = false ∧ conversionDeadline < today

theorem conversion_deadline_value : conversionDeadline = ⟨2006, 12, 1⟩ := by decide

end Law.Acts.Varios.P2005
