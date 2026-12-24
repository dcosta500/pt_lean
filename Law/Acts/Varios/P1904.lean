import Law.Common
import Law.Prazos.Auxiliares

/-!
# Varios batch 1904: DL 74/2010, DL 25/2011, DL 127/2011, DL 65/2012, DL 30/2012, DL 42/2013, DL 54/2013,
DL 140/2013

## Validity
DL 129/2019 art. 20 revoked DL 25/2011, from 2019-08-30 (art. 21). The DB still prints its
articles as in force. Appliances and equipment that comply with DL 25/2011 and were placed on the
market or put into service before 2018-04-21 may still be made available or put into service (art.
19). For DL 25/2011 this module formalizes the text before the revocation.

## Articles formalized
* DL 74/2010 [corpo] 5: labelling of foods for special diets (no disease claims, mandatory particulars, the
  < 50 kJ substitute mention, «dietético»/«de regime» qualifiers).
* DL 25/2011 [decreto] 2, 14, 17, 19: scope (gas appliances, gas equipment, gaseous fuel, industrial exclusion),
  coima frames, negligence halving, accessory loss, revenue split; 24-month accreditation deadline; entry into force.
* DL 127/2011 [decreto] 6: transfer of bank pension-fund assets to the State (4 % discount rate, 0,5 % deviation
  trigger, ≤ 50 % public debt, 55 % / remainder / 95 % fallback tranches, 30-day final settlement).
* DL 65/2012 [corpo] 8, 10, 10-A, 11, 12, 19: unemployment protection of economically dependent self-employed
  (360-day guarantee period, daily amount (RR × 0,65) × P, 10 % majoration, 90-day request, 5-business-day
  contractor statement, 5-year retention of evidence, two-year evaluation).
* DL 30/2012 [corpo] 5, 16, 18: COMRSIN (3 unpaid members, 5-year renewable term; peer reviews at most 10 years
  apart, national review at least every 6 years, accident review; 90-day proposal).
* DL 42/2013 [corpo] 9: auto de notícia sent to ASAE within 10 days; ASAE instructs, Inspector-General decides.
* DL 54/2013 [decreto] 5, 6, 7, 9, 11, 17: new psychoactive substances (closure ≤ 12 h, health-authority closure or
  suspension ≤ 3 months, 30-day precautionary suspension, RJCE special measure switch, accessory sanctions
  ≤ 2 years, 15-day voluntary surrender amnesty).
* DL 140/2013 [corpo] 8, 15: Agência, I. P. advisory council (≤ 6 personalities, 3-year term, unpaid) and pay of
  intermediate managers (78 % / 67 % / 60 % of a board member's base pay; project heads as coordenadores de núcleo).

## Triaged
None.

## Modelling choices and readings
* Day counts on `Date.toDays`; "no prazo de N dias" after `e` means `t ≤ e + N`. Business days (DL 65/2012
  art. 12 n.º 2) skip Saturdays, Sundays and a list of holidays given as input.
* "N dias após a publicação" = DR publication date (header shown by the DB) + N calendar days; "no dia seguinte ao
  da sua publicação" = + 1. Years/months are added keeping the day of month.
* DL 127/2011 art. 6 n.º 3: "diferença superior a 0,5 %" is read relative to the provisional value.
* DL 65/2012 art. 10: the statute does not round; `dailyAmountNum` is the exact amount × 360·100·100000 and
  `dailyAmount` truncates to cents.
* DL 65/2012 art. 8: the count of qualifying days in the 24-month window is an input; n.º 2 periods are added only
  "quando necessário", which changes nothing in the outcome (`guaranteeMet` uses the sum).
* DL 30/2012 art. 16: "no máximo de 10 em 10 anos" and "pelo menos de seis em seis anos" both read as a maximum gap
  between consecutive reviews. DL 30/2012 has no entry-into-force article in the DB, so art. 18 takes it as input.
* DL 140/2013 art. 15 n.º 7: "renovável por igual período" is modelled under both readings (one renewal / any number).

## Findings
* DL 65/2012 art. 10-A (depends on the reading): the partner's situations that give the 10 %
  majoration are holder of subsídio de desemprego / SCA / SCAP (n.º 1), «situação de desemprego não
  subsidiado» (n.º 2), or «subsídio social de desemprego subsequente» (n.º 5). If «não subsidiado»
  means without any unemployment benefit, a partner receiving an *initial* subsídio social de
  desemprego fits none of them, so the household gets nothing while the same household with a
  partner on no benefit at all, or on the subsequent social subsidy, does
  (`initial_social_subsidy_gap`). If «não subsidiado» means only without the subsídio de desemprego,
  the initial social subsidy falls under n.º 2 and the defect disappears; so it does if the law
  chose to leave that subsidy out. `majorationDue` encodes the first reading; no definition encodes
  the second.

## Notes (not findings)
* DL 140/2013 art. 8 n.º 6 gives the 3-year term to members of "alínea d) do n.º 2"; n.º 2 has no alíneas, the
  personalities are n.º 3 d). Modelled as n.º 3 d).
* DL 74/2010 art. 5: n.º 4 allows the qualifiers for categories a) and b) of art. 2 n.º 2 and n.º 5 forbids them on
  ordinary foods; for category c) (infants) the article neither allows nor forbids them (`qualifierStatus`).
* DL 25/2011 art. 2 n.º 5 excludes industrial *aparelhos*; read literally it does not reach *equipamentos*.
  Art. 14 n.º 1 only refers to DL 23/2011 (not encoded).
* DL 127/2011 art. 6 n.º 2 a): the provisional value reported to 31-12-2011 must be communicated by 15-12-2011,
  i.e. before its reference date (an estimate; no effect on the rules encoded).
* DL 54/2013 art. 9 n.º 2-3 and art. 11 n.º 1 send the measure of the coima to the RJCE (not encoded here).

## Left out
Competence and procedure clauses without a decidable condition: DL 54/2013 art. 5 n.º 2, 5-8, art. 6
n.º 4-6; DL 140/2013 art. 8 n.º 1-2, 4-5; DL 65/2012 art. 11 n.º 2, art. 12 n.º 3.
-/

namespace Law.Acts.Varios.P1904

open Law
open Law.Prazos (dentroDeUteis)

/-! ## Helpers -/

/-- Add `k` months to a date, keeping the day of month. -/
def addMonths (t : Date) (k : Nat) : Date :=
  let i := t.y * 12 + (t.m - 1) + k
  ⟨i / 12, i % 12 + 1, t.d⟩

/-- Add `k` years, keeping month and day. -/
def addYears (t : Date) (k : Nat) : Date := ⟨t.y + k, t.m, t.d⟩

/-- Business day (day number): not Saturday/Sunday and not in `holidays`. -/
def isBusinessDay (holidays : List Nat) (d : Nat) : Bool := (d + 2) % 7 < 5 && !holidays.contains d

/-! ## DL 74/2010 art. 5 — labelling of foods for special diets -/

/-- Source: DL 74/2010 [corpo] art. 5 n.º 4 e 5 (vigor 1900-01-01). Kinds of food: the three special-diet
categories of art. 2 n.º 2 a)–c), or ordinary food. -/
inductive FoodKind
  | metabolicDisorder   -- art. 2 n.º 2 a)
  | physiological       -- art. 2 n.º 2 b)
  | infants             -- art. 2 n.º 2 c)
  | ordinary
  deriving DecidableEq, Repr

/-- Source: DL 74/2010 [corpo] art. 5 n.º 4 e 5 (vigor 1900-01-01). Status of «dietético»/«de regime». -/
inductive QualifierStatus | allowed | forbidden | unregulated
  deriving DecidableEq, Repr

/-- Source: DL 74/2010 [corpo] art. 5 n.º 4 e 5 (vigor 1900-01-01). The qualifiers may be used for categories a)
and b); on ordinary foods they are forbidden "salvo disposição em contrário". -/
def qualifierStatus (k : FoodKind) (contraryProvision : Bool) : QualifierStatus :=
  match k with
  | .metabolicDisorder | .physiological => .allowed
  | .ordinary => if contraryProvision then .unregulated else .forbidden
  | .infants => .unregulated

/-- The infant category gets no permission from n.º 4 and no ban from n.º 5. -/
theorem infants_unregulated (b : Bool) : qualifierStatus .infants b = .unregulated := rfl

/-- Source: DL 74/2010 [corpo] art. 5 n.º 2, 3 e 5 (vigor 1900-01-01). Label facts. -/
structure Label where
  kind : FoodKind
  diseaseClaim : Bool            -- n.º 2: prevention/treatment/cure of human disease
  specialCompositionShown : Bool -- n.º 3 a)
  energyNumeric : Bool           -- n.º 3 b): kJ, kcal, carbohydrate, protein, fat per 100 g/ml
  energyMention : Bool           -- n.º 3 c): «valor energético inferior a 50 kJ (12 kcal) …»
  energyKJper100 : Nat           -- actual energy per 100 g or 100 ml
  usesQualifier : Bool           -- n.º 4/5 a)
  suggestsSpecialDiet : Bool     -- n.º 5 b)

/-- Source: DL 74/2010 [corpo] art. 5 n.º 2, 3 e 5 (vigor 1900-01-01). Compliance of a label: no disease claims;
for special-diet foods, unless a specific provision says otherwise, a) and b) are shown, b) replaceable by the
c) mention when energy < 50 kJ; for ordinary foods (unless contrary provision) no qualifier and no suggestion of
special diet. -/
def labelCompliant (l : Label) (specificProvision contraryProvision : Bool) : Bool :=
  !l.diseaseClaim &&
  (match l.kind with
   | .ordinary => contraryProvision || (!l.usesQualifier && !l.suggestsSpecialDiet)
   | _ => specificProvision ||
          (l.specialCompositionShown &&
           (l.energyNumeric || (l.energyMention && decide (l.energyKJper100 < 50)))))

/-- The substitute mention never saves a label whose energy is 50 kJ or more. -/
theorem mention_needs_low_energy (l : Label) (h : l.kind = .physiological) (hn : l.energyNumeric = false)
    (he : 50 ≤ l.energyKJper100) : labelCompliant l false false = false := by
  unfold labelCompliant; rw [h, hn]; simp; omega

/-! ## DL 25/2011 — gas appliances -/

/-- Source: DL 25/2011 [decreto] art. 2 n.º 2 a 5 (vigor 1900-01-01). Facts about a product. -/
structure GasProduct where
  burnsFuel : Bool              -- burns a fuel
  fuelGaseousAt15C1bar : Bool   -- n.º 4
  listedUse : Bool              -- cooking, heating, hot water, refrigeration, lighting or washing
  waterTempC : Option Nat       -- normal water temperature, when applicable
  fanBurnerOrGenerator : Bool   -- forced-draught burner or heat generator equipped with one
  safetyControlDevice : Bool    -- n.º 3: safety/control/regulation device or sub-assembly
  soldSeparatelyForIncorporation : Bool -- n.º 3: placed separately for professionals, to be incorporated
  industrialProcessOnly : Bool  -- n.º 5

/-- Source: DL 25/2011 [decreto] art. 2 n.º 2 e 4 (vigor 1900-01-01). Gas appliance. -/
def isGasAppliance (p : GasProduct) : Bool :=
  (p.burnsFuel && p.fuelGaseousAt15C1bar && p.listedUse &&
    (match p.waterTempC with | none => true | some t => decide (t ≤ 105))) || p.fanBurnerOrGenerator

/-- Source: DL 25/2011 [decreto] art. 2 n.º 3 (vigor 1900-01-01). Gas equipment (fan burners excluded). -/
def isGasEquipment (p : GasProduct) : Bool :=
  p.safetyControlDevice && p.soldSeparatelyForIncorporation && !p.fanBurnerOrGenerator

/-- Source: DL 25/2011 [decreto] art. 2 n.º 1 e 5 (vigor 1900-01-01). In scope: appliances not exclusively for
industrial processes, and equipment (n.º 5 names appliances only). -/
def inScope (p : GasProduct) : Bool :=
  (isGasAppliance p && !p.industrialProcessOnly) || isGasEquipment p

/-- Source: DL 25/2011 [decreto] art. 14 n.º 2 e 4 (vigor 1900-01-01). Offender type. -/
inductive Offender | natural | legal
  deriving DecidableEq, Repr

/-- Source: DL 25/2011 [decreto] art. 14 n.º 2 e 4 (vigor 1900-01-01). Coima frame (cents) for breach of
art. 4 n.º 1, art. 10 n.º 2 or art. 11 n.º 4; halved when negligent. -/
def coimaFrame (o : Offender) (negligent : Bool) : Cents × Cents :=
  let f : Cents × Cents := match o with
    | .natural => (49800, 249300)
    | .legal => (374000, 4489000)
  if negligent then (f.1 / 2, f.2 / 2) else f

/-- Source: DL 25/2011 [decreto] art. 14 n.º 3 (vigor 1900-01-01). Accessory loss of the product only together
with the coima and when its normal use is dangerous enough to justify it. -/
def productLossPossible (coimaApplied dangerJustifies : Bool) : Bool := coimaApplied && dangerJustifies

/-- Source: DL 25/2011 [decreto] art. 14 n.º 6 (vigor 1900-01-01). Revenue split in milli-percent: State, auto
issuer, ASAE, CACMEP, IPQ. -/
def revenueSplit : List Rate := [60000, 10000, 10000, 10000, 10000]

theorem revenue_split_total : revenueSplit.foldl (· + ·) 0 = 100000 := by decide

theorem coima_frames_ordered (o : Offender) (n : Bool) : (coimaFrame o n).1 ≤ (coimaFrame o n).2 := by
  cases o <;> cases n <;> decide

/-- Source: DL 25/2011 [decreto] art. 19 (vigor 1900-01-01). Entry into force: 30 days after publication
(DR of 2011-02-14). -/
def entryIntoForce25_2011 : Date := Date.addDays ⟨2011, 2, 14⟩ 30

/-- Source: DL 25/2011 [decreto] art. 17 (vigor 1900-01-01). Accreditation of notified bodies (mandatory) within
24 months after entry into force. -/
def accreditationTimely (accredited : Date) : Bool :=
  accredited.key ≤ (addMonths entryIntoForce25_2011 24).key

theorem gas_dates : entryIntoForce25_2011 = ⟨2011, 3, 16⟩ ∧
    accreditationTimely ⟨2013, 3, 16⟩ = true ∧ accreditationTimely ⟨2013, 3, 17⟩ = false := by decide

/-! ## DL 127/2011 art. 6 — transfer of pension-fund assets -/

/-- Source: DL 127/2011 [decreto] art. 6 n.º 1 a) (vigor 1900-01-01). Discount rate, milli-percent. -/
def discountRate : Rate := 4000

/-- Source: DL 127/2011 [decreto] art. 6 n.º 3 (vigor 1900-01-01). A difference above 0,5 % between the
provisional value and the independent valuation sends the fixing to a jointly chosen entity. -/
def jointEntityNeeded (provisional valuation : Cents) : Bool :=
  decide (1000 * (provisional - valuation).natAbs > 5 * provisional.natAbs)

/-- Source: DL 127/2011 [decreto] art. 6 n.º 3 (vigor 1900-01-01). Each side's share of the joint entity's fee. -/
def feeShare (fee : Cents) : Cents := fee / 2

/-- Source: DL 127/2011 [decreto] art. 6 n.º 4 (vigor 1900-01-01). Assets: cash plus Portuguese public debt (at
market value) up to 50 % of the assets to transfer. -/
def assetMixOk (cash debt : Cents) : Bool := decide (0 ≤ cash ∧ 0 ≤ debt ∧ 2 * debt ≤ cash + debt)

/-- Source: DL 127/2011 [decreto] art. 6 n.º 5 a) (vigor 1900-01-01). First tranche by 2011-12-31: at least 55 %
of the provisional value. -/
def firstTrancheOk (paidBy20111231 provisional : Cents) : Bool := decide (100 * paidBy20111231 ≥ 55 * provisional)

/-- Source: DL 127/2011 [decreto] art. 6 n.º 5 b) e 6 (vigor 1900-01-01). Amount due by 2012-06-30: the remainder
up to the definitive value, or, if that is not yet fixed, up to 95 % of the provisional value (scaled ×100). -/
def secondTrancheX100 (paid provisional : Cents) (definitive : Option Cents) : Int :=
  match definitive with
  | some d => max 0 (100 * (d - paid))
  | none => max 0 (95 * provisional - 100 * paid)

/-- Source: DL 127/2011 [decreto] art. 6 n.º 6 (vigor 1900-01-01). Final settlement within 30 days after the
definitive value is fixed (day numbers). -/
def settlementTimely (definitiveFixed settlement : Nat) : Bool := settlement ≤ definitiveFixed + 30

/-- With the minimum first tranche paid, the fallback second tranche is at most 40 % of the provisional value. -/
theorem fallback_at_most_40 (paid prov : Cents) (h : firstTrancheOk paid prov = true) :
    secondTrancheX100 paid prov none ≤ max 0 (40 * prov) := by
  unfold firstTrancheOk at h; simp only [decide_eq_true_eq] at h
  simp only [secondTrancheX100]; unfold Cents at *; omega

/-! ## DL 65/2012 — subsídio por cessação de atividade -/

/-- Source: DL 65/2012 [corpo] art. 8 n.º 1 e 2 (vigor 2018-07-01). Guarantee period: 360 days of economically
dependent self-employment with contributions paid in the 24 months before the involuntary end of the contract;
when needed, days registered under the employee or self-employed schemes in the window are added. -/
def guaranteeMet (ownDays otherSchemeDays : Nat) : Bool := 360 ≤ ownDays + otherSchemeDays

/-- Source: DL 65/2012 [corpo] art. 10 n.º 1 e 2 (vigor 2018-07-01). Exact daily amount (RR × 0,65) × P with
RR = R/360, scaled by 360·100·100000 (`P` in milli-percent). -/
def dailyAmountNum (R : Cents) (P : Rate) : Int := R * 65 * P

/-- Source: DL 65/2012 [corpo] art. 10 n.º 1 e 2 (vigor 2018-07-01). Daily amount in cents (truncated). -/
def dailyAmount (R : Cents) (P : Rate) : Cents := dailyAmountNum R P / (360 * 100 * 100000)

/-- Source: DL 65/2012 [corpo] art. 10 n.º 1 (vigor 2018-07-01). Monthly amount on the 30-day basis. -/
def monthlyAmount (R : Cents) (P : Rate) : Cents := 30 * dailyAmount R P

theorem daily_monotone_R (R R' : Cents) (P : Rate) (hP : 0 ≤ P) (h : R ≤ R') :
    dailyAmountNum R P ≤ dailyAmountNum R' P := by
  unfold dailyAmountNum; have := Int.mul_le_mul_of_nonneg_right (Int.mul_le_mul_of_nonneg_right h (by decide : (0:Int) ≤ 65)) hP; exact this

/-- Source: DL 65/2012 [corpo] art. 10-A n.º 1 a 5 (vigor 2021-12-17). Situation of the partner. -/
inductive PartnerSit
  | unemploymentBenefit        -- n.º 1 a)
  | sca                        -- n.º 1 b)
  | scap                       -- n.º 1 c)
  | registeredUnsubsidised     -- n.º 2–3, also n.º 5 after SCA/SCAP
  | socialSubsidySubsequent    -- n.º 5
  | socialSubsidyInitial
  | other                      -- employed, not registered, …
  deriving DecidableEq, Repr

/-- Source: DL 65/2012 [corpo] art. 10-A n.º 1, 2, 5 e 7 (vigor 2021-12-17). The SCA holder gets the 10 %
majoration iff there are children in charge, it is requested and proven, and either he is the single parent or
the partner is in one of the qualifying situations. -/
def majorationDue (childrenInCharge requestedAndProven singleParent : Bool) (p : PartnerSit) : Bool :=
  childrenInCharge && requestedAndProven &&
  (singleParent ||
    match p with
    | .unemploymentBenefit | .sca | .scap | .registeredUnsubsidised | .socialSubsidySubsequent => true
    | .socialSubsidyInitial | .other => false)

/-- Source: DL 65/2012 [corpo] art. 10-A n.º 1 e 4 (vigor 2021-12-17). Daily amount with the majoration (+10 %,
for each spouse when both are beneficiaries). -/
def majoredDaily (daily : Cents) (due : Bool) : Cents := if due then daily + daily / 10 else daily

/-- Finding (depends on the reading): if «não subsidiado» (n.º 2) means without any unemployment
benefit, a partner on the *initial* social subsidy blocks the majoration, while no benefit at all or
the *subsequent* social subsidy gives it. If it means only without the subsídio de desemprego, there
is no gap. -/
theorem initial_social_subsidy_gap :
    majorationDue true true false .socialSubsidyInitial = false ∧
    majorationDue true true false .registeredUnsubsidised = true ∧
    majorationDue true true false .socialSubsidySubsequent = true := by decide

/-- Source: DL 65/2012 [corpo] art. 11 n.º 1 (vigor 1900-01-01). Request within 90 consecutive days of the
unemployment date, preceded by registration at the job centre (day numbers). -/
def requestTimely (unemployment registration request : Nat) : Bool :=
  registration ≤ request && request ≤ unemployment + 90

/-- Source: DL 65/2012 [corpo] art. 12 n.º 1 (vigor 2023-12-01). The domestic-violence declaration is required
only in the art. 6 n.º 2 situation. -/
def requestInstructed (cessationInfo dvSituation dvDeclaration : Bool) : Bool :=
  cessationInfo && (!dvSituation || dvDeclaration)

/-- Source: DL 65/2012 [corpo] art. 12 n.º 2 (vigor 2023-12-01). Contracting entity issues the cessation statement
within 5 business days of the end of the contract. -/
def statementTimely (contractEnd issued : Nat) (holidays : List Nat) : Bool :=
  contractEnd ≤ issued && dentroDeUteis (isBusinessDay holidays) contractEnd 5 issued

/-- Contract ended on Friday, 9 January 2026: the last day is Friday the 16th. -/
example : [16, 17].map (fun d => statementTimely (Date.toDays ⟨2026, 1, 9⟩)
    (Date.toDays ⟨2026, 1, d⟩) []) = [true, false] := by decide +kernel

/-- Source: DL 65/2012 [corpo] art. 12 n.º 4 (vigor 2023-12-01). Originals of evidence kept for 5 years. -/
def retentionEnd (from_ : Date) : Date := addYears from_ 5

/-- Source: DL 65/2012 [corpo] art. 19 (vigor 1900-01-01). Evaluation within two years of entry into force
(2012-07-01, art. 20 read from the DB). -/
def evaluationTimely (done : Date) : Bool := done.key ≤ (addYears ⟨2012, 7, 1⟩ 2).key

/-- A contract ending on Friday 2024-03-01: the statement is timely on Friday 03-08, late on Monday 03-11. -/
theorem statement_example :
    statementTimely (Date.toDays ⟨2024, 3, 1⟩) (Date.toDays ⟨2024, 3, 8⟩) [] = true ∧
    statementTimely (Date.toDays ⟨2024, 3, 1⟩) (Date.toDays ⟨2024, 3, 11⟩) [] = false := by decide

/-! ## DL 30/2012 — COMRSIN -/

/-- Source: DL 30/2012 [corpo] art. 5 n.º 1 (vigor 1900-01-01). Composition: exactly three members. -/
def compositionOk (members : Nat) : Bool := members == 3

/-- Source: DL 30/2012 [corpo] art. 5 n.º 1 (vigor 1900-01-01). End of a member's term after `renewals`
renewals (5 years each, renewable). -/
def termEnd (appointed : Date) (renewals : Nat) : Date := addYears appointed (5 * (renewals + 1))

/-- Source: DL 30/2012 [corpo] art. 5 n.º 3 (vigor 1900-01-01). Members are unpaid: only travel expenses. -/
def memberPayment (travelExpenses : Cents) : Cents := travelExpenses

/-- Source: DL 30/2012 [corpo] art. 16 n.º 1 b) e 2 (vigor 2017-10-21). Consecutive review years respect a
maximum gap (10 for international peer reviews, 6 for national reviews). -/
def gapsOk : Nat → List Nat → Bool
  | _, [] | _, [_] => true
  | g, a :: b :: r => decide (a ≤ b ∧ b ≤ a + g) && gapsOk g (b :: r)

/-- Source: DL 30/2012 [corpo] art. 16 n.º 1 b) (vigor 2017-10-21). International peer reviews at most 10 years apart. -/
def peerReviewsOk (years : List Nat) : Bool := gapsOk 10 years

/-- Source: DL 30/2012 [corpo] art. 16 n.º 2 (vigor 2017-10-21). National reviews at least every 6 years. -/
def nationalReviewsOk (years : List Nat) : Bool := gapsOk 6 years

/-- Source: DL 30/2012 [corpo] art. 16 n.º 3 (vigor 2017-10-21). An accident requiring off-site emergency or
population-protection measures obliges COMRSIN to convene a peer review without delay. -/
def peerReviewRequired (offsiteEmergency : Bool) : Bool := offsiteEmergency

theorem national_schedule_suffices_for_gap (ys : List Nat) (h : gapsOk 6 ys = true) : gapsOk 10 ys = true := by
  induction ys with
  | nil => rfl
  | cons a r ih =>
    cases r with
    | nil => rfl
    | cons b r' =>
      simp [gapsOk] at h ⊢
      exact ⟨⟨h.1.1, by omega⟩, ih h.2⟩

/-- Source: DL 30/2012 [corpo] art. 18 (vigor 1900-01-01). Draft decree-law on licensees' obligations within 90
days after entry into force (entry date as input; day numbers). -/
def proposalTimely (entry proposal : Nat) : Bool := proposal ≤ entry + 90

/-! ## DL 42/2013 art. 9 -/

/-- Source: DL 42/2013 [corpo] art. 9 n.º 3 (vigor 1900-01-01). An auto de notícia drawn up by an entity other
than ASAE is sent to ASAE within 10 days. -/
def autoSentTimely (byAsae : Bool) (drawn sent : Nat) : Bool := byAsae || sent ≤ drawn + 10

/-- Source: DL 42/2013 [corpo] art. 9 n.º 4 (vigor 1900-01-01). Instruction by ASAE; coimas and accessory sanctions
by its Inspector-General. -/
inductive Stage42 | instruction | decision
  deriving DecidableEq, Repr

/-- Source: DL 42/2013 [corpo] art. 9 n.º 4 (vigor 1900-01-01). Competent body at each stage. -/
def competent42 : Stage42 → String
  | .instruction => "ASAE"
  | .decision => "Inspetor-Geral da ASAE"

/-! ## DL 54/2013 — new psychoactive substances -/

/-- Source: DL 54/2013 [decreto] art. 5 n.º 3 e 4 (vigor 1900-01-01). Provisional closure by the inspecting
authorities: at most 12 hours, when indispensable for evidence, seizure or identification, or on flagrante
delicto with serious danger of continuation. -/
def provisionalClosureOk (hours : Nat) (indispensable flagranteSeriousDanger : Bool) : Bool :=
  decide (hours ≤ 12) && (indispensable || flagranteSeriousDanger)

/-- Source: DL 54/2013 [decreto] art. 6 n.º 1 e 2 (vigor 1900-01-01). Health-authority measure. -/
inductive HealthMeasure | closure | suspension | suspensionPlusClosure (months : Nat)
  deriving DecidableEq, Repr

/-- Source: DL 54/2013 [decreto] art. 6 n.º 1 e 2 (vigor 1900-01-01). Whether a measure is lawful: closure where
only NPS activity takes place; suspension of the activity where other goods/services are also offered, with a
transitional full closure of at most 3 months only if strictly necessary. -/
def measureLawful (mixedPremises strictlyNecessary : Bool) : HealthMeasure → Bool
  | .closure => !mixedPremises
  | .suspension => mixedPremises
  | .suspensionPlusClosure m => mixedPremises && strictlyNecessary && decide (m ≤ 3)

/-- Source: DL 54/2013 [decreto] art. 6 n.º 3 (vigor 1900-01-01). Closure/suspension orders are presumed urgent:
the prior hearing is dispensed with. -/
def hearingRequired (_m : HealthMeasure) : Bool := false

/-- Source: DL 54/2013 [decreto] art. 7 n.º 2 e 4 (vigor 1900-01-01). The precautionary suspension (after SICAD
confirms serious risk) lapses 30 days after the decision unless the product is added to the art. 3 list. -/
def suspensionInForce (decision today : Nat) (listed : Bool) : Bool :=
  decision ≤ today && (listed || today < decision + 30)

/-- Source: DL 54/2013 [decreto] art. 9 n.º 2 (vigor 2021-07-28). RJCE special measure criteria apply iff the
calculable economic benefit exceeds the coima maximum. -/
def specialCriteria (benefit : Option Cents) (maxCoima : Cents) : Bool :=
  match benefit with
  | some b => decide (b > maxCoima)
  | none => false

/-- Source: DL 54/2013 [decreto] art. 11 n.º 1 (vigor 2021-07-28). Accessory sanctions a)–e). -/
inductive Accessory | forfeiture | professionBan | subsidyLoss | tenderBan | licenceSuspension
  deriving DecidableEq, Repr

/-- Source: DL 54/2013 [decreto] art. 11 n.º 2 (vigor 2021-07-28). Duration allowed (months from the final
decision): b)–e) at most 2 years; forfeiture has no duration. -/
def durationOk : Accessory → Nat → Bool
  | .forfeiture, _ => true
  | _, months => decide (months ≤ 24)

/-- Source: DL 54/2013 [decreto] art. 17 n.º 3 (vigor 1900-01-01). Surrender of listed NPS excludes contraordenação
liability if made within 15 days of entry into force (day after publication in the DR of 2013-04-17, art. 19
read from the DB). -/
def surrenderExempts (surrender : Date) : Bool :=
  surrender.toDays ≤ (Date.addDays ⟨2013, 4, 17⟩ 1).toDays + 15

theorem surrender_window : surrenderExempts ⟨2013, 5, 3⟩ = true ∧ surrenderExempts ⟨2013, 5, 4⟩ = false := by
  decide

/-! ## DL 140/2013 — Agência, I. P. -/

/-- Source: DL 140/2013 [corpo] art. 8 n.º 3 d) (vigor 2023-10-05). At most six personalities of recognised merit. -/
def personalitiesOk (n : Nat) : Bool := n ≤ 6

/-- Source: DL 140/2013 [corpo] art. 8 n.º 6 e 7 (vigor 2023-10-05). Term of the personalities: 3 years (n.º 6
points to "alínea d) do n.º 2", read as n.º 3 d)); members are unpaid. -/
def personalityTermEnd (appointed : Date) : Date := addYears appointed 3

/-- Source: DL 140/2013 [corpo] art. 8 n.º 7 (vigor 2023-10-05). Pay of council members. -/
def councilPay : Cents := 0

/-- Source: DL 140/2013 [corpo] art. 15 n.º 1 a 3 e 6 (vigor 2023-10-05). Management posts. -/
inductive Post | unitDirector | nucleusCoordinator | areaCoordinator | projectHead
  deriving DecidableEq, Repr

/-- Source: DL 140/2013 [corpo] art. 15 n.º 4 a 6 (vigor 2023-10-05). Share (milli-percent) of the board member's
base pay and representation expenses; project heads as nucleus coordinators. -/
def payShare : Post → Rate
  | .unitDirector => 78000
  | .nucleusCoordinator => 67000
  | .areaCoordinator => 60000
  | .projectHead => 67000

/-- Source: DL 140/2013 [corpo] art. 15 n.º 4 e 5 (vigor 2023-10-05). Base pay (or representation expenses) of a
post, exact in 10⁻⁵ cent, from the board member's amount. -/
def postPay (boardMember : Cents) (p : Post) : Int := scaled boardMember (payShare p)

/-- Source: DL 140/2013 [corpo] art. 15 n.º 7 (vigor 2023-10-05). Project head appointment: 2 years, renewable
for an equal period (`once` = a single renewal; otherwise any number); may end at any time. -/
def projectRenewalAllowed (once : Bool) (renewalsSoFar : Nat) : Bool := !once || renewalsSoFar == 0

theorem pay_hierarchy (b : Cents) (hb : 0 < b) :
    postPay b .areaCoordinator < postPay b .nucleusCoordinator ∧
    postPay b .nucleusCoordinator < postPay b .unitDirector ∧
    postPay b .projectHead = postPay b .nucleusCoordinator := by
  simp only [postPay, scaled, payShare]; unfold Cents at *
  refine ⟨?_, ?_, ?_⟩ <;> first | trivial | omega

/-- The two readings of "renovável por igual período" differ from the second renewal on. -/
theorem renewal_readings : projectRenewalAllowed true 1 = false ∧ projectRenewalAllowed false 1 = true := by decide

end Law.Acts.Varios.P1904
