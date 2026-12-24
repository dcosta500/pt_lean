import Law.Common
import Law.Prazos.Auxiliares

/-!
# Lei 7-A/2016 (Orçamento do Estado para 2016), arts. 99–213 (batch 027)

## Articles formalized
* 99: debt-management operations (which are authorized and through whom, which are delegable) and
  the 1 000 000 000 € cap on the extra net direct borrowing of n.º 3 (n.º 4).
* 100: extraordinary State guarantees up to 24 670 000 000 €, on top of the art. 87 n.º 1 ceiling.
* 102: reinstated free public transport; negotiation to start within 90 days; 2012 conditions until inclusion.
* 106: who bears the cost of SNS care to ADSE/SAD/ADM beneficiaries (n.º 1); 2015 balances consigned to debts
  contracted until 31 Dec 2015 (n.º 3).
* 110: payment of local authorities to the ACSS: capitation (workers × 31,22 % × SNS per-capita cost), optional
  effective-cost method, fallback to capitation, transitional 2015 method, retention capped by Lei 73/2013 art. 39.
* 112: reduction of taxas moderadoras by at most 25 %.
* 113: retired doctors: pension + 75 % of pay, pro rata of contracted hours, monthly average of
  uneven weeks, coverage, start date.
* 117: ISP earmark capped at 10 000 000 €.
* 118: compulsory deposits: immediate transfer, 30-day deadline after notification.
* 121: social energy discount: no decrease, update within 60 days.
* 136: IRC group transitional rule: one quarter of pending internal results, autonomous payment on account,
  inclusion of the whole on cessation, and the application dates of n.os 5–8.
* 139: parents' associations: no coima if the declaration is filed by 31 Dec 2016.
* 140: IRC authorization: grandfathering dates (n.º 2 a)–b)), 30 % increase of the cap (d)), per-company PEC (n.º 4).
* 141: revaluation authorization: eligibility (≥ 5 years remaining life), revalued value capped by market value,
  14 % autonomous tax in three equal parts 2016–2018.
* 165: utility lists to municipalities by 1 October of each year.
* 169: IUC authorization: CO2 ≤ 180 g/km for category B, exemption capped at 200 €, abandoned ships.
* 172: EBF art. 70 authorization: fuel expenses increased "até 120 %" (two readings), outside the CIRC 92 limit.
* 177: CPPT 199-A transitional: reinforcement only below 80 %.
* 178: guarantee dispensation in up to 12 instalments: conditions, double default interest,
  revocation and 15 days, lifting of the suspension, acceleration, requests until 31 Dec 2016.
* 182: RCPT authorization: 3-day spontaneous payment with equal surcharge, exclusion, restitution, 4/8 UC table.
* 183: film incentive authorization: eligible expenditure of at least 500 000 €.
* 196: confirmation of municipal benefits for 2014–2015 until 31 Dec 2016.
* 212: evaluation of the capacity-guarantee incentives within three months.
* 213: extension of effects during 2016 and to 1 Jan 2017.

## Modelling choices and readings
* Entry into force: published 2016-03-30 (DB header), in force "no dia seguinte" (art. 218): 2016-03-31.
* Periods in days use the Código Civil count (`Law.Prazos.ccEnd`, national calendar `pt`); "dez dias úteis"
  (110 n.º 5 a)) uses business days of `pt`; months use `Law.Prazos.addMonths`. The exceptions are
  the periods of 178 n.º 3 and 182 n.º 2 d) i), below.
* A period or fixed date for an act that ends on a Sunday or holiday passes to the next working day
  (Código Civil, art. 279 e); `passaFim` in 165 and 212).
* Money in integer cents; rates in milli-percent. Where the statute does not round, divisions floor.
* Judgment facts ("quando as condições dos mercados financeiros assim o aconselharem", "impostas pela eficiente
  gestão") are `Bool` inputs.
* 99 n.º 1 is silent on delegation while n.º 2 grants "a faculdade de delegação": read as n.º 1 not delegable.
* 99 n.º 1, n.º 2: the operations are authorized "através do membro responsável pela área das
  finanças"; a delegate acts only in those of n.º 2.
* 100: the art. 87 n.º 1 ceiling (3 000 000 000 € in the DB text, not in this batch) is a constant here only for
  the comparison theorem; the art. 100 ceiling is additive and independent of how much of it is used.
* 113 n.º 3: the hours of the weeks of the reference month are compared with those of the regime in
  as many weeks, so the average is not rounded (`pay113Uneven`).
* 113 n.º 4: "produz efeitos a partir do dia 1 do mês seguinte ao da entrada em vigor" dates the
  regime; a contract that begins later takes effect from its own start.
* 113 n.º 1 vs n.º 5: n.º 1 excludes early retirees; n.º 5 covers those already early-retired at entry into force.
  `early_retiree_cliff`: an early retirement one day after entry into force is outside the regime.
* 136 n.º 2: the CIRC art. 87 n.º 1 rate in force in 2016 is not in this batch's text: parameter.
* 140 n.º 2 c): the cap formula is "(ver documento original)": the cap is an input; only the 30 % increase is coded.
* 140 n.º 2 a)–b): "registados a partir de 30 de junho de 2016" (abolition) and "adquirido até à data da abolição"
  (maintenance) both include 30 June 2016 under the inclusive reading: `abolition_overlap_day`. This is an
  authorization; the decree-law that used it is not checked here, so it is not claimed as a finding.
* 172 b): "majorados até 120 %" is read either as deduction of up to 120 % of the cost (A) or as an increase of up
  to 120 % (B, up to 220 %): `fuel_readings_differ`.
* 178 n.º 1 c): the 90 days are a CC period to pay other debts; a debt is in breach only after the
  last day. The default-interest base rate of n.º 2 is a parameter.
* 178 n.º 3: the guarantee is an act in the tax enforcement, a process of judicial nature (LGT art.
  103 n.º 1), so the 15 days are counted by the CPC (CPPT art. 20 n.º 2): suspended in judicial
  holidays, the end passing from any day the courts are closed (`guaranteeDeadline178`). The other
  reading: it is handed in to the enforcement service, so the Código Civil count applies and the
  holidays do not suspend it (`guaranteeDeadline178CC`). CPC art. 139 n.º 5 is not modelled.
* 182 n.º 2 d) i): "nos três dias seguintes" is counted the same way, as a procedure in court
  (`spontaneousEnd182`); the other reading, the Código Civil count, does not move a Saturday. A
  payment within the art. 17 n.º 1 period owes no surcharge.
* 182 h): "até 30 000 €" includes 30 000 €.

## Findings
None.

## Left out
The purposes and reporting duties of 99 n.º 3 and 106 n.os 2 and 4, confidentiality (110 n.º 5 b)), complaints
(110 n.º 5 e)), the documentation duty of 136 n.º 4, the procedural content of 140 n.º 2 e), 141 d)–e), 169 a), e),
f) and 182 a)–c), f)–g), and the substance of the norms whose effects art. 213 extends.
-/

namespace Law.Acts.Lei_7_A_2016.P027

open Law Law.Prazos

/-- Day number of entry into force: published 2016-03-30, in force the following day (art. 218). -/
def entryDate : Date := ⟨2016, 3, 31⟩
def entry : Nat := entryDate.toDays

/-- One million euros in cents (helper). -/
def M : Cents := 100000000

/-! ## Article 99 -/

/-- Debt-management operations of art. 99. -/
inductive Op99
  | substitution          -- n.º 1 a)
  | reinforceAmortization -- n.º 1 b)
  | earlyRepayment        -- n.º 1 c)
  | conversion (byTermsOrAgreement marketsAdvise : Bool) -- n.º 1 d)
  | repo (toBoostPrimaryMarket : Bool)                    -- n.º 2 a)
  | cashCollateral (imposedByEfficientMgmt : Bool)        -- n.º 2 b)

/-- Source: Lei 7-A/2016 [corpo] art. 99 n.º 2 (vigor 1900-01-01). Only n.º 2 operations may be
delegated. -/
def delegable99 : Op99 → Bool
  | .repo _ | .cashCollateral _ => true
  | _ => false

/-- Through whom an operation of art. 99 is carried out. -/
inductive Actor99 | financeMember | delegate | other
  deriving DecidableEq

/-- Source: Lei 7-A/2016 [corpo] art. 99 n.º 1, n.º 2 (vigor 1900-01-01). Whether an operation is
authorized: through the finance member, or a delegate for n.º 2, and on the operation's terms. -/
def authorized99 (actor : Actor99) (op : Op99) : Bool :=
  (actor == .financeMember || (actor == .delegate && delegable99 op)) &&
    match op with
    | .substitution | .reinforceAmortization | .earlyRepayment => true
    | .conversion t m => t && m
    | .repo p => p
    | .cashCollateral e => e

/-- Source: Lei 7-A/2016 [corpo] art. 99 n.º 4 (vigor 1900-01-01). Cap on the extra net direct borrowing. -/
def borrowCap99 : Cents := 1000 * M

/-- Source: Lei 7-A/2016 [corpo] art. 99 n.º 3, n.º 4 (vigor 1900-01-01). Extra borrowing for n.º 3 within cap. -/
def borrowOk99 (increase : Cents) : Bool := increase ≤ borrowCap99

/-! ## Article 100 -/

/-- Value of the art. 87 n.º 1 ceiling as stated in the DB (not in this batch; comparison only). -/
def art87n1 : Cents := 3000 * M

/-- Source: Lei 7-A/2016 [corpo] art. 100 (vigor 1900-01-01). Extraordinary guarantee ceiling. -/
def extraCap100 : Cents := 24670 * M

/-- Source: Lei 7-A/2016 [corpo] art. 100 (vigor 1900-01-01). Additive ceiling: ordinary use within the art. 87
ceiling `base`, extraordinary use within its own ceiling. -/
def guaranteesOk (base ordinary extraordinary : Cents) : Bool :=
  ordinary ≤ base && extraordinary ≤ extraCap100

theorem extra_independent (b o o' e : Cents) (h : o ≤ b) (h' : o' ≤ b) :
    guaranteesOk b o e = guaranteesOk b o' e := by
  simp [guaranteesOk, h, h']

theorem extra_exceeds_eight_times : extraCap100 > 8 * art87n1 := by decide

/-! ## Article 102 -/

inductive Terms102 | irct | conditions2012
  deriving DecidableEq

/-- Source: Lei 7-A/2016 [corpo] art. 102 n.º 1, n.º 2 (vigor 1900-01-01). Terms of the reinstated free-transport
right: those of the IRCT once included, otherwise the conditions in force until 31 Dec 2012. -/
def terms102 (includedInIRCT : Bool) : Terms102 :=
  if includedInIRCT then .irct else .conditions2012

/-- Source: Lei 7-A/2016 [corpo] art. 102 n.º 2 (vigor 1900-01-01). Last day to start collective negotiation
(90 days, CC count from entry into force). -/
def negotiationDeadline102 : Nat := ccEnd pt entry 90

theorem negotiation_deadline : negotiationDeadline102 = D 2016 6 29 := by decide

/-! ## Article 106 -/

inductive Subsystem | adse | sad | adm | other
  deriving DecidableEq

/-- Source: Lei 7-A/2016 [corpo] art. 106 n.º 1 (vigor 1900-01-01). The SNS budget bears the cost of care given
by SNS establishments to ADSE, SAD (GNR/PSP) and ADM beneficiaries. -/
def snsBears (s : Subsystem) (providerIsSNS : Bool) : Bool :=
  providerIsSNS && s != .other

/-- Source: Lei 7-A/2016 [corpo] art. 106 n.º 3 (vigor 1900-01-01). Hospital 2015 balances may pay only debts
contracted until 31 Dec 2015. -/
def balanceUsable106 (debtContracted : Date) : Bool := decide (debtContracted ≤ ⟨2015, 12, 31⟩)

/-! ## Article 110 -/

/-- Source: Lei 7-A/2016 [corpo] art. 110 n.º 2 (vigor 1900-01-01). 31,22 % in milli-percent. -/
def capRate110 : Rate := 31220

/-- Source: Lei 7-A/2016 [corpo] art. 110 n.º 2 (vigor 1900-01-01). Capitation amount, exact, in 10⁻⁵ cent:
workers registered in SIIAL on 1 Jan 2016 × 31,22 % of the SNS per-capita cost (INE). -/
def capitation (workers : Nat) (perCapita : Cents) : Int := scaled (workers * perCapita) capRate110

inductive Method110 | capitation | effectiveCost
  deriving DecidableEq

/-- Source: Lei 7-A/2016 [corpo] art. 110 n.º 5 a) (vigor 1900-01-01). Reporting deadline: ten business days after
entry into force. -/
def reportDeadline110 : Nat := addC pt.biz entry 10

theorem report_deadline : reportDeadline110 = D 2016 4 14 := by decide

/-- Source: Lei 7-A/2016 [corpo] art. 110 n.º 1, n.º 3, n.º 6, n.º 7 (vigor 1900-01-01). Applicable method: until
the data are updated the 2015 method stays (n.º 7); otherwise effective cost only if opted, reported on time and
reported at least as many SNS numbers as workers in SIIAL on 1 Jan 2016 (n.º 6). -/
def method110 (dataUpdated opted : Bool) (reportDay reported workers : Nat) (m2015 : Method110) : Method110 :=
  if !dataUpdated then m2015
  else if opted && decide (reportDay ≤ reportDeadline110) && decide (workers ≤ reported) then .effectiveCost
  else .capitation

/-- Source: Lei 7-A/2016 [corpo] art. 110 n.º 4 (vigor 1900-01-01). Amount due under the chosen method. -/
def due110 (m : Method110) (workers : Nat) (perCapita effective : Cents) : Int :=
  match m with
  | .capitation => capitation workers perCapita
  | .effectiveCost => scaled effective 100000

/-- Source: Lei 7-A/2016 [corpo] art. 110 n.º 8 (vigor 1900-01-01). Retention by the DGAL capped by the Lei 73/2013
art. 39 limit; the rest carries to later retentions. Returns (retained, carried). -/
def retention110 (due limit : Int) : Int × Int := (min due limit, due - min due limit)

theorem underreport_forces_capitation (opted : Bool) (d r w : Nat) (m : Method110) (h : r < w) :
    method110 true opted d r w m = .capitation := by
  simp [method110]; intro _ _; omega

theorem retention_conserves (d l : Int) : (retention110 d l).1 + (retention110 d l).2 = d := by
  simp only [retention110]; omega

theorem capitation_mono (w w' : Nat) (p : Cents) (hp : 0 ≤ p) (h : w ≤ w') :
    capitation w p ≤ capitation w' p := by
  unfold capitation scaled capRate110
  have : (w : Int) * p ≤ (w' : Int) * p := Int.mul_le_mul_of_nonneg_right (by omega) hp
  omega

/-! ## Article 112 -/

/-- Source: Lei 7-A/2016 [corpo] art. 112 (vigor 1900-01-01). A 2016 reduction of a taxa moderadora from `old` to
`new` respects the 25 % limit. -/
def reductionOk112 (old new : Cents) : Bool := new ≤ old && 4 * (old - new) ≤ old

/-! ## Article 113 -/

/-- Source: Lei 7-A/2016 [corpo] art. 113 n.º 1, n.º 2 (vigor 1900-01-01). Monthly pay of a retired doctor:
pension + 75 % of the pay at retirement, pro rata of contracted hours when below the regime hours. -/
def pay113 (pension pay : Cents) (contracted regime : Nat) : Int :=
  pension + pay * 75 * (min contracted regime : Nat) / (100 * regime)

/-- Source: Lei 7-A/2016 [corpo] art. 113 n.º 2, n.º 3 (vigor 1900-01-01). Pay when the weeks
differ: `weeks` are the hours of each week of the one-month reference period, and their average is
compared with the regime without rounding. -/
def pay113Uneven (pension pay : Cents) (weeks : List Nat) (regime : Nat) : Int :=
  pay113 pension pay weeks.sum (regime * weeks.length)

/-- Weeks of 35, 36, 36 and 36 hours in a regime of 40 are 35,75 hours a week, not 35. -/
example : pay113Uneven 0 300000 [35, 36, 36, 36] 40 = 201093 ∧ pay113 0 300000 35 40 = 196875 := by
  decide

/-- Source: Lei 7-A/2016 [corpo] art. 113 n.º 1, n.º 5, n.º 7 (vigor 1900-01-01). Coverage in 2016: non-early
retirees, or early retirees already retired at entry into force; a vacancy must be occupied. -/
def covered113 (year : Nat) (early : Bool) (retiredOn : Date) (vacancy : Bool) : Bool :=
  year == 2016 && vacancy && (!early || decide (retiredOn ≤ entryDate))

/-- Source: Lei 7-A/2016 [corpo] art. 113 n.º 4 (vigor 1900-01-01). Start of effects: 1 April 2016,
or the start of a later contract. `none`: an ongoing case without the declaration. -/
def effects113 (ongoing declared : Bool) (contractStart : Date) : Option Date :=
  if ongoing && !declared then none
  else some (if contractStart ≤ ⟨2016, 4, 1⟩ then ⟨2016, 4, 1⟩ else contractStart)

/-- A doctor hired in August starts in August; an ongoing case declared starts on 1 April. -/
example : effects113 false false ⟨2016, 8, 1⟩ = some ⟨2016, 8, 1⟩ ∧
    effects113 true true ⟨2015, 3, 1⟩ = some ⟨2016, 4, 1⟩ := by decide

theorem early_retiree_cliff :
    covered113 2016 true ⟨2016, 3, 31⟩ true = true ∧ covered113 2016 true ⟨2016, 4, 1⟩ true = false := by decide

theorem pay113_le_full (p w : Cents) (c r : Nat) (hw : 0 ≤ w) (hr : 0 < r) :
    pay113 p w c r ≤ pay113 p w r r := by
  unfold pay113
  have hm : (min c r : Nat) ≤ r := Nat.min_le_right c r
  simp only [Nat.min_self]
  have : w * 75 * ((min c r : Nat) : Int) ≤ w * 75 * (r : Int) :=
    Int.mul_le_mul_of_nonneg_left (Int.ofNat_le.mpr hm) (Int.mul_nonneg hw (by decide))
  have := Int.ediv_le_ediv (show (0:Int) < 100 * r by omega) this
  omega

/-! ## Article 117 -/

/-- Source: Lei 7-A/2016 [corpo] art. 117 (vigor 1900-01-01). 2016 ISP revenue on coloured diesel earmarked to the
PDR 2020 / MAR 2020 national counterpart, up to 10 000 000 €. -/
def earmark117 (revenue : Cents) : Cents := min revenue (10 * M)

/-! ## Article 118 -/

/-- Source: Lei 7-A/2016 [corpo] art. 118 n.º 1 (vigor 1900-01-01). Deposits existing on 1 Jan 2004 and not yet
transferred go to the IGFEJ immediately, without a court order. -/
def mustTransfer118 (existedOn2004 alreadyTransferred : Bool) : Bool := existedOn2004 && !alreadyTransferred

/-- Source: Lei 7-A/2016 [corpo] art. 118 n.º 2 (vigor 1900-01-01). CGD deadline: 30 days after notification. -/
def deadline118 (notified : Nat) : Nat := ccEnd pt notified 30

/-! ## Article 121 -/

/-- Source: Lei 7-A/2016 [corpo] art. 121 n.º 1, n.º 2 (vigor 1900-01-01). A redesigned discount is lawful if it
does not lower the discount, and the update order is due within 60 days of entry into force. -/
def discountOk121 (oldDiscount newDiscount : Cents) : Bool := oldDiscount ≤ newDiscount
def updateDeadline121 : Nat := ccEnd pt entry 60

theorem update_deadline : updateDeadline121 = D 2016 5 30 := by decide

/-! ## Article 136 -/

/-- Source: Lei 7-A/2016 [corpo] art. 136 n.º 1, n.º 3 (vigor 1900-01-01). Internal results included in the group
taxable profit of the first period from 1 Jan 2016: one quarter of those pending, or all on cessation/renunciation.
Returns (included, still under the old transitional regime). -/
def included136 (pending : Cents) (ceased : Bool) : Cents × Cents :=
  if ceased then (pending, 0) else (pending / 4, pending - pending / 4)

/-- Source: Lei 7-A/2016 [corpo] art. 136 n.º 2 (vigor 1900-01-01). Autonomous payment on account (exact, 10⁻⁵ cent)
at the CIRC art. 87 n.º 1 rate (parameter), deductible from the IRC due. -/
def autonomousPPC (included : Cents) (irRate : Rate) : Int := scaled included irRate

/-- Source: Lei 7-A/2016 [corpo] art. 136 n.º 2 (vigor 1900-01-01). Month (as a date on day 1) in which it is due:
July 2016, or the seventh month of the first period under CIRC art. 8 n.os 2–3. -/
def ppcMonth (nonCalendar : Bool) (periodStart : Date) : Date :=
  if nonCalendar then addMonths ⟨periodStart.y, periodStart.m, 1⟩ 6 else ⟨2016, 7, 1⟩

/-- Source: Lei 7-A/2016 [corpo] art. 136 n.º 5, n.º 6, n.º 7 (vigor 1900-01-01). New CIRC wordings (52, 53, 54-A,
123, 130) apply to periods starting on or after 1 Jan 2017. -/
def newWording136 (periodStart : Date) : Bool := decide ((⟨2017, 1, 1⟩ : Date) ≤ periodStart)

/-- Source: Lei 7-A/2016 [corpo] art. 136 n.º 8 (vigor 1900-01-01). The new holding period runs from the acquisition
of the 10 % stake, for holdings existing at entry into force. Returns the days held at `asOf`. -/
def heldDays136 (acquired10pct asOf : Date) : Nat := asOf.toDays - acquired10pct.toDays

theorem ppc_calendar_consistent : ppcMonth true ⟨2016, 1, 1⟩ = ppcMonth false ⟨2016, 1, 1⟩ := by decide

theorem included_le (p : Int) (c : Bool) (h : 0 ≤ p) :
    (included136 p c).1 + (included136 p c).2 = p ∧ (included136 p false).1 ≤ (included136 p true).1 := by
  unfold included136
  cases c <;> simp only [Bool.false_eq_true, if_false, if_true] <;> (show ((_ : Int) = _) ∧ ((_ : Int) ≤ _); omega)

/-! ## Article 139 -/

/-- Source: Lei 7-A/2016 [corpo] art. 139 (vigor 1900-01-01). Parents' associations filing the missing CIRC
declarations by 31 Dec 2016 incur no RGIT art. 117 coima. -/
def coimaWaived139 (parentsAssoc : Bool) (filed : Date) : Bool :=
  parentsAssoc && decide (filed ≤ ⟨2016, 12, 31⟩)

/-! ## Article 140 -/

/-- Source: Lei 7-A/2016 [corpo] art. 140 n.º 2 a), b) (vigor 1900-01-01). Old CIRC 50-A regime applies to income
at `incomeDate` of a right registered on `registered`: abolished for registrations from 30 Jun 2016, kept for rights
acquired until the abolition, up to 30 Jun 2021. -/
def abolished140 (registered : Date) : Bool := decide ((⟨2016, 6, 30⟩ : Date) ≤ registered)
def maintained140 (acquired incomeDate : Date) : Bool :=
  decide (acquired ≤ ⟨2016, 6, 30⟩) && decide (incomeDate ≤ ⟨2021, 6, 30⟩)

theorem abolition_overlap_day :
    abolished140 ⟨2016, 6, 30⟩ = true ∧ maintained140 ⟨2016, 6, 30⟩ ⟨2016, 7, 1⟩ = true := by decide

/-- Source: Lei 7-A/2016 [corpo] art. 140 n.º 2 d) (vigor 1900-01-01). 30 % increase of the cap of c) (the formula
itself is "ver documento original"; the cap is an input). -/
def increasedCap140 (cap : Cents) (contractedOrAcquired : Bool) : Cents :=
  if contractedOrAcquired then cap * 130 / 100 else cap

/-- Source: Lei 7-A/2016 [corpo] art. 140 n.º 4 a), b) (vigor 1900-01-01). Group PEC: one per company, dominant
included; the dominant computes and delivers the total. -/
def groupPEC (perCompany : List Cents) : Cents := perCompany.foldl (· + ·) 0

/-! ## Article 141 -/

/-- Source: Lei 7-A/2016 [corpo] art. 141 a) (vigor 1900-01-01). Eligibility for the 2016 optional revaluation. -/
def eligible141 (ircOrIrs organisedAccounts activityOrInvestmentProperty inUse : Bool) (remainingLifeYears : Nat) :
    Bool :=
  ircOrIrs && organisedAccounts && activityOrInvestmentProperty && inUse && decide (5 ≤ remainingLifeYears)

/-- Source: Lei 7-A/2016 [corpo] art. 141 b) (vigor 1900-01-01). Revalued value: cost × coefficient (in thousandths),
capped by market value. -/
def revalued141 (cost : Cents) (coefMilli : Nat) (market : Cents) : Cents := min (cost * coefMilli / 1000) market

/-- Source: Lei 7-A/2016 [corpo] art. 141 c) (vigor 1900-01-01). 14 % special autonomous tax on the revaluation
reserve (exact, 10⁻⁵ cent), paid in equal thirds in 2016, 2017 and 2018. -/
def tax141 (reserve : Cents) : Int := scaled reserve 14000
def instalment141 (reserve : Cents) (year : Nat) : Int :=
  if year = 2016 ∨ year = 2017 ∨ year = 2018 then tax141 reserve / 3 else 0

theorem revalued_le_market (c : Cents) (k : Nat) (m : Cents) : revalued141 c k m ≤ m := Int.min_le_right _ _

theorem instalments_sum (r : Cents) (h : 3 ∣ tax141 r) :
    instalment141 r 2016 + instalment141 r 2017 + instalment141 r 2018 = tax141 r := by
  simp only [instalment141]
  rw [if_pos (by decide), if_pos (by decide), if_pos (by decide)]; omega

/-! ## Article 165 -/

/-- Source: Lei 7-A/2016 [corpo] art. 165 (vigor 1900-01-01). Utility companies' list for year `y`
is on time if sent by 1 October of that year, passed from a Sunday or holiday to the next working
day. -/
def onTime165 (y : Nat) (sent : Date) : Bool := decide (sent ≤ passaFim ⟨y, 10, 1⟩)

/-- 1 October is a Sunday in 2017 and 2023, so the 2nd is in time; in 2016 it is a Saturday, which
does not move. -/
example : onTime165 2017 ⟨2017, 10, 2⟩ = true ∧ onTime165 2017 ⟨2017, 10, 3⟩ = false ∧
    onTime165 2023 ⟨2023, 10, 2⟩ = true ∧ onTime165 2016 ⟨2016, 10, 2⟩ = false := by
  decide +kernel

/-! ## Article 169 -/

/-- Source: Lei 7-A/2016 [corpo] art. 169 b), c), d) (vigor 1900-01-01). IUC exemption under the authorized
wording: category B vehicles benefit only up to 180 g/km CO2; the n.º 2 exemption is capped at 200 €; abandoned
ships in the State's patrimony are exempt. Returns the exempt amount. -/
def iucExemption169 (abandonedStateShip catB : Bool) (co2 : Nat) (art5n2Eligible : Bool) (iuc : Cents) : Cents :=
  if abandonedStateShip then iuc
  else if art5n2Eligible && (!catB || decide (co2 ≤ 180)) then min iuc 20000
  else 0

theorem iuc_cap (s b : Bool) (c : Nat) (e : Bool) (i : Cents) (hs : s = false) :
    iucExemption169 s b c e i ≤ 20000 := by
  subst hs; unfold iucExemption169
  simp only [Bool.false_eq_true, if_false]
  split
  · exact Int.min_le_right _ _
  · decide

/-! ## Article 172 -/

/-- Source: Lei 7-A/2016 [corpo] art. 172 n.º 2 b), c) (vigor 1900-01-01). Deductible fuel expense for goods transport,
public passenger transport and taxis with organised accounts. Reading A: up to 120 % of cost; reading B: increase up
to 120 % (220 %). Not limited by CIRC art. 92 n.º 1. -/
def fuelDeductionMax (readingB eligible : Bool) (cost : Cents) : Cents :=
  if !eligible then cost else if readingB then cost * 220 / 100 else cost * 120 / 100

theorem fuel_readings_differ (c : Int) (h : 0 < c) :
    fuelDeductionMax false true c < fuelDeductionMax true true c := by
  simp only [fuelDeductionMax, Bool.not_true, Bool.false_eq_true, if_false, if_true]
  show (c : Int) * 120 / 100 < (c : Int) * 220 / 100; omega

/-! ## Article 177 -/

/-- Source: Lei 7-A/2016 [corpo] art. 177 n.º 1 (vigor 1900-01-01). For guarantees accepted before entry into force,
reinforcement or replacement only if the appraised value is below 80 % of the CPPT 199-A n.º 6 value. -/
def mustReinforce177 (appraised reference : Cents) : Bool := 100 * appraised < 80 * reference

/-- Source: Lei 7-A/2016 [corpo] art. 177 n.º 2 (vigor 1900-01-01). New CPPT 269 applies to executions pending on
entry into force (and to later ones). -/
def new269Applies (pendingOrLater : Bool) : Bool := pendingOrLater

/-! ## Article 178 -/

structure Plan178 where
  requested : Date
  dispensationWithRequest : Bool
  instalments : Nat
  hasEnforceableDebts : Bool

/-- Source: Lei 7-A/2016 [corpo] art. 178 n.º 1, n.º 6 (vigor 1900-01-01). Dispensation of guarantee granted. -/
def dispensation178 (p : Plan178) : Bool :=
  p.hasEnforceableDebts && p.dispensationWithRequest && decide (p.instalments ≤ 12)
    && decide (p.requested ≤ ⟨2016, 12, 31⟩)

/-- A new debt that tax enforcement can collect: the day it fell due and the day it was paid. -/
structure NovaDivida where
  vencimento : Date
  pagamento : Option Date

/-- Source: Lei 7-A/2016 [corpo] art. 178 n.º 1 c) (vigor 1900-01-01). On the day `hoje`, the 90
days from maturity have passed and the new debt was not paid within them. -/
def dividaEmFalta178 (hoje : Date) (d : NovaDivida) : Bool :=
  emFalta (Date.ofDays (ccEnd pt d.vencimento.toDays 90)) hoje d.pagamento

/-- Source: Lei 7-A/2016 [corpo] art. 178 n.º 1 a)–c) (vigor 1900-01-01). Conditions kept on the day
`hoje`: timely payment, no disposal (except acts indispensable to the activity), and no new debt
left unpaid past its 90 days. -/
def conditionsKept178 (timely noDisposal : Bool) (hoje : Date) (novas : List NovaDivida) : Bool :=
  timely && noDisposal && !novas.any (dividaEmFalta178 hoje)

/-- A debt due on 1 April 2016 and never paid breaches only after 30 June. -/
example : [⟨2016, 6, 30⟩, ⟨2016, 7, 1⟩].map (fun hoje =>
      conditionsKept178 true true hoje [⟨⟨2016, 4, 1⟩, none⟩]) = [true, false] ∧
    conditionsKept178 true true ⟨2016, 7, 1⟩ [] = true := by
  decide +kernel

/-- Source: Lei 7-A/2016 [corpo] art. 178 n.º 2 (vigor 1900-01-01). Default interest during the dispensation: twice
the DL 73/99 art. 3 n.º 1 rate (parameter). -/
def interest178 (baseRate : Rate) (dispensed : Bool) : Rate := if dispensed then 2 * baseRate else baseRate

/-- Source: Lei 7-A/2016 [corpo] art. 178 n.º 3 (vigor 1900-01-01). Last day to give the guarantee:
15 days from the breach, counted as in the judicial process. -/
def guaranteeDeadline178 (breach : Date) : Date := Date.ofDays (cpcEnd pt false breach.toDays 15)

/-- Source: Lei 7-A/2016 [corpo] art. 178 n.º 3 (vigor 1900-01-01). The last day under the other
reading, the Código Civil count. -/
def guaranteeDeadline178CC (breach : Date) : Date := Date.ofDays (ccEnd pt breach.toDays 15)

/-- A breach on 5 July 2016: the judicial holidays carry the end to 5 September; the other reading
ends on 19 July. -/
example : guaranteeDeadline178 ⟨2016, 7, 5⟩ = ⟨2016, 9, 5⟩ ∧
    guaranteeDeadline178CC ⟨2016, 7, 5⟩ = ⟨2016, 7, 19⟩ := by
  decide +kernel

/-- Source: Lei 7-A/2016 [corpo] art. 178 n.º 3 (vigor 1900-01-01). On the day `hoje`, the
suspension of the enforcement is to be lifted: the last day has passed and no guarantee was given by
it. -/
def suspensionLifted178 (breach hoje : Date) (guarantee : Option Date) : Bool :=
  emFalta (guaranteeDeadline178 breach) hoje guarantee

/-- Nothing is lifted on the day of the breach; a guarantee of 6 September is late. -/
example : suspensionLifted178 ⟨2016, 7, 5⟩ ⟨2016, 7, 5⟩ none = false ∧
    suspensionLifted178 ⟨2016, 7, 5⟩ ⟨2016, 9, 6⟩ none = true ∧
    suspensionLifted178 ⟨2016, 7, 5⟩ ⟨2016, 9, 10⟩ (some ⟨2016, 9, 5⟩) = false ∧
    suspensionLifted178 ⟨2016, 7, 5⟩ ⟨2016, 9, 10⟩ (some ⟨2016, 9, 6⟩) = true := by
  decide +kernel

/-- Source: Lei 7-A/2016 [corpo] art. 178 n.º 4, n.º 5 (vigor 1900-01-01). Missing an instalment accelerates the
rest; while the plan runs the execution is suspended and the situation regularised. Returns (accelerated,
suspended). -/
def planState178 (missedInstalment planInForce : Bool) : Bool × Bool :=
  (missedInstalment, planInForce && !missedInstalment)

theorem over12_no_dispensation (p : Plan178) (h : 12 < p.instalments) : dispensation178 p = false := by
  simp [dispensation178]; intro _ _ h'; omega

/-! ## Article 182 -/

/-- Source: Lei 7-A/2016 [corpo] art. 182 n.º 2 h) (vigor 1900-01-01). Aggravated taxa de justiça in UC for credit
claims: 4 UC up to 30 000 €, 8 UC above. -/
def aggravatedUC (claim : Cents) : Nat := if claim ≤ 30000 * 100 then 4 else 8

/-- Source: Lei 7-A/2016 [corpo] art. 182 n.º 2 d) i) (vigor 1900-01-01). Last day of the three days
that follow the end `periodEnd` of the art. 17 n.º 1 period, counted as in the judicial process. -/
def spontaneousEnd182 (periodEnd : Nat) : Nat := cpcEnd pt false periodEnd 3

/-- Source: Lei 7-A/2016 [corpo] art. 182 n.º 2 d) i), ii) (vigor 1900-01-01). Taxa in credit
verification: paid within the period, itself; paid spontaneously in the three days after it, with
an equal surcharge; otherwise `none`, the claim is excluded. -/
def latePayment182 (taxa : Cents) (periodEnd paidOn : Nat) (paidAmount : Cents) : Option Cents :=
  if paidOn ≤ periodEnd && taxa ≤ paidAmount then some taxa
  else if paidOn ≤ spontaneousEnd182 periodEnd && 2 * taxa ≤ paidAmount then some (2 * taxa)
  else none

/-- A period that ends on Wednesday, 1 June 2016: the three days end on Saturday the 4th, so Monday
the 6th is in time and the 7th is not. -/
example : [D 2016 6 6, D 2016 6 7].map (fun paidOn => latePayment182 100 (D 2016 6 1) paidOn 200) =
    [some 200, none] := by
  decide +kernel

/-- Source: Lei 7-A/2016 [corpo] art. 182 n.º 2 e) (vigor 1900-01-01). Restitution: all if paid without a claim,
the excess over the table value if overpaid, else nothing. -/
def restitution182 (claimFiled : Bool) (paid due : Cents) : Cents :=
  if !claimFiled then paid else if due < paid then paid - due else 0

theorem aggravated_cliff : aggravatedUC 3000000 = 4 ∧ aggravatedUC 3000001 = 8 := by decide

/-! ## Article 183 -/

/-- Source: Lei 7-A/2016 [corpo] art. 183 n.º 2 a), c) (vigor 1900-01-01). Film production incentive: IRC deduction
and VAT refund only for productions with eligible expenditure in Portugal of at least 500 000 €. -/
def filmEligible183 (eligibleSpendPT : Cents) : Bool := decide (50 * M / 100 ≤ eligibleSpendPT)

theorem film_threshold : filmEligible183 50000000 = true ∧ filmEligible183 49999999 = false := by decide

/-! ## Article 196 -/

/-- Source: Lei 7-A/2016 [corpo] art. 196 (vigor 1900-01-01). Municipal organs may confirm subjective investment
benefits for 2014 or 2015 until 31 Dec 2016. -/
def confirmable196 (benefitYear : Nat) (confirmedOn : Date) : Bool :=
  (benefitYear == 2014 || benefitYear == 2015) && decide (confirmedOn ≤ ⟨2016, 12, 31⟩)

/-! ## Article 212 -/

/-- Source: Lei 7-A/2016 [corpo] art. 212 (vigor 1900-01-01). Evaluation deadline: three months from
entry into force (CC month count), passed from a Sunday or holiday to the next working day. -/
def evaluationDeadline212 : Date := passaFim (addMonths entryDate 3)

theorem evaluation_deadline : evaluationDeadline212 = ⟨2016, 6, 30⟩ := by decide +kernel

/-! ## Article 213 -/

/-- Source: Lei 7-A/2016 [corpo] art. 213 n.º 1, n.º 2 (vigor 1900-01-01). Extended norms (Lei 33/2013 art. 41,
Lei 67/2013 art. 5 n.º 6; and Lei 11/2013 arts. 7, 9, 10 for workers who did not exercise art. 9 n.º 1) apply on `d`. -/
def extended213 (n2Worker exercisedRight : Bool) (d : Date) : Bool :=
  decide (d.y = 2016) && (!n2Worker || !exercisedRight)

/-- Source: Lei 7-A/2016 [corpo] art. 213 n.º 3 (vigor 1900-01-01). DL 137/2014 art. 86 produces effects from
1 Jan 2017. -/
def dl137art86Effective (d : Date) : Bool := decide ((⟨2017, 1, 1⟩ : Date) ≤ d)

end Law.Acts.Lei_7_A_2016.P027
