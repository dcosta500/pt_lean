import Law.Common
import Law.Prazos.Auxiliares

/-!
# DL 248/86 (EIRL — estabelecimento individual de responsabilidade limitada), batch 007:
# capital formation, intangibility of capital, legal reserve, capital increase and reduction,
# death of the holder, administrative liquidation, closure of liquidation, entry into force

## Articles formalized (all in the body)
Art. 3 (n.ºs 1 to 8), 14, 15, 18, 19, 23, 25, 33, 36.

## Modelling choices and readings
* Money is `Cents`. Art. 3 n.º 3 "não ... inferior a dois terços do capital mínimo" is compared exactly
  (`3 * cash ≥ 2 * minimum`), so with the 5 000 € minimum the cash part must be at least 3 333,34 € in whole cents
  (`art3_cash_floor`). The cash floor is two thirds of the *minimum*, not of the capital actually subscribed.
* Art. 3 n.º 4: "deduzidas as quantias referidas na alínea e) do n.º 2 do artigo 2.º" — art. 2 n.º 2 e) (read from
  the DB) is "o montante aproximado dos impostos ou taxas" due on constitution; it is an input (`approxTaxes`).
  "há menos de três meses" is read as: the registration request date is strictly before deposit + 3 months.
  N.º 6 "no prazo de três meses a contar do depósito" is read as: on or before deposit + 3 months. On the day that is
  exactly three months after the deposit a request is "within the period" (no free disposal under n.º 6) but the
  deposit is no longer "há menos de três meses" (n.º 4 fails): `art3_boundary_day`. This one-day gap turns on how the
  two month periods are counted (the text gives no counting rule) and is recorded as a note, not a finding.
* Months are added with `addMonths` (same day of month, or the last day of the target month).
* Art. 14: the withdrawal ceiling under n.º 1 is the net profit shown by the annual balance; n.º 2 advances on the
  current year's profit are allowed, and the excess over that year's net profit must be returned within six months
  after the closing of the accounts (deadline inclusive). Read with art. 15 n.º 1, at most 80 % of a year's profit can
  be withdrawn while the reserve is below half the capital (`art14_15_withdrawal_cap`); this is a combined limit, not
  a conflict.
* Art. 15 n.º 1: an allocation `a` of a positive annual profit `p` is lawful iff the fund already holds half the
  capital, or `a ≥ 20 % p`, or `a` brings the fund up to half the capital ("até que esse fundo represente metade do
  capital"). "reintegrado sempre que se encontre reduzido" is covered by applying the same test whenever the fund is
  below half the capital. N.º 2: uses a) and b) are limited to the part not coverable by other reserves (and, for b),
  by the year's profit); c) incorporation in capital has no limit in the text.
* Art. 18 n.º 2 "mais de seis meses" = strictly after accounts date + 6 months. The ROC opinion of n.º 3 is a `Bool`.
  "reservas disponíveis" is an input amount; the increase cannot exceed it.
* Art. 19 n.º 1 "exceder o novo capital em, pelo menos, 20%" is `5 * net ≥ 6 * newCapital`. N.º 2: a reduction below
  the art. 3 minimum has no effect until an increase brings the capital back to the minimum. N.º 3, 4: the creditor's
  petition is timely iff filed within one month of publication of the registration (inclusive) and the creditor asked
  the holder at least 15 days earlier without being satisfied. N.º 5: the prohibition on withdrawals holds before the
  creditors' period ends, and from the moment the holder knows a creditor applied (the court's period is an input).
  N.º 5 says "credores sociais" in an act on individual establishments: a drafting slip, harmless.
* Art. 19 n.º 1 and art. 25 n.º 1 b): a reduction satisfying art. 19 n.º 1 never leaves the net assets below two
  thirds of the new capital (`art19_excludes_art25b`): consistent.
* Art. 19 n.ºs 3 and 5: the end of the period to sue passes from a Sunday, a holiday or the judicial
  holidays (Código Civil, arts. 279 e) and 296). Until that end the holder may not withdraw. The
  other reading: the application may be filed during the judicial holidays, so they are not equated
  to Sundays.
* Art. 23 n.º 3 "Decorridos 90 dias" = request date ≥ event + 90 days.
* Art. 25 n.º 1 b) "reduzido a menos de dois terços" = `3 * net < 2 * capital`. N.º 2 (conservador may fix a period,
  "prazo razoável") is a judgment input.
* Art. 33 n.º 3 d): "prazo mínimo de cinco anos" counted from the closure of the liquidation (the text gives no start;
  this is a reading). N.º 4: extinction is by registration of the closure.
* Art. 36: in force "60 dias após a sua publicação"; publication 1986-08-25 (DR n.º 194/1986, from the DB header),
  so the act is in force from 1986-10-24 (`art36_in_force_date`). It applies to EIRL constituted from that date with
  principal and effective seat in Portugal.

## Findings
None.

## Left out
Art. 3 n.º 1 (currency) as a type choice only; n.ºs 5, 7, 8 as `Bool` requirements (special account, ROC report,
timing of the report). Art. 23 n.º 2 (court fixing the value) and n.º 5 (publicity under CSC art. 167, not read) are
encoded only as obligations of the new holder (`Bool`). Art. 33 n.ºs 1, 2 (procedure).
-/

namespace Law.Acts.DL_248_1986.P007

open Law
open Law.Prazos (ateFimEmJuizo)

/-- `d` plus `n` months: same day-of-month, or the last day of the target month if it does not exist. -/
def addMonths (d : Date) (n : Nat) : Date :=
  let t := d.y * 12 + (d.m - 1) + n
  let y := t / 12
  let m := t % 12 + 1
  ⟨y, m, min d.d (Date.daysInMonth y m)⟩

/-! ## Art. 3 — capital -/

/-- Source: DL 248/1986 [corpo] art. 3 n.º 2 (vigor 2006-06-30). Minimum capital of the EIRL: 5 000 €. -/
def minCapital : Cents := 500000

/-- Data on the formation of the capital. -/
structure CapitalFormation where
  capital : Cents
  /-- part contributed in cash -/
  cash : Cents
  /-- part contributed in things or rights susceptible of attachment (penhora) -/
  inKind : Cents
  /-- amount already paid up when registration is requested -/
  paidUp : Cents
  /-- amount deposited in a credit institution in the holder's name -/
  deposited : Cents
  /-- approximate taxes due on constitution (art. 2 n.º 2 e)) -/
  approxTaxes : Cents
  depositDate : Date
  registrationRequest : Date
  /-- deposit made into a special account (n.º 5) -/
  specialAccount : Bool
  /-- ROC report on contributions in kind is attached (n.º 7) -/
  rocReport : Bool
  /-- the report was presented at the constitutive act (needed when the goods require a more solemn form, n.º 8) -/
  rocReportAtConstitution : Bool
  /-- the goods in kind require a more solemn form of constitution -/
  solemnFormRequired : Bool

/-- Source: DL 248/1986 [corpo] art. 3 n.º 3 (vigor 2006-06-30). Cash part not below two thirds of the minimum
capital, and capital made up of cash and attachable things or rights. -/
def compositionOk (c : CapitalFormation) : Bool :=
  c.cash ≥ 0 && c.inKind ≥ 0 && c.cash + c.inKind = c.capital && 3 * c.cash ≥ 2 * minCapital

/-- Source: DL 248/1986 [corpo] art. 3 n.º 4 (vigor 2006-06-30). Deposit is less than three months old at the
registration request. -/
def depositFresh (depositDate registrationRequest : Date) : Bool :=
  depositDate ≤ registrationRequest && registrationRequest < addMonths depositDate 3

/-- Source: DL 248/1986 [corpo] art. 3 n.º 4 (vigor 2006-06-30). At the registration request the capital is fully
paid up and the cash part, less the taxes of art. 2 n.º 2 e), is deposited less than three months before. -/
def registrationCapitalOk (c : CapitalFormation) : Bool :=
  c.paidUp ≥ c.capital && c.deposited ≥ c.cash - c.approxTaxes && depositFresh c.depositDate c.registrationRequest

/-- Source: DL 248/1986 [corpo] art. 3 n.º 7 (vigor 2006-06-30). With contributions in kind the registration
request needs a ROC report; under n.º 8 it must have been presented at the constitutive act when the goods require
a more solemn form. -/
def rocRequirementOk (c : CapitalFormation) : Bool :=
  c.inKind = 0 || (c.rocReport && (!c.solemnFormRequired || c.rocReportAtConstitution))

/-- Source: DL 248/1986 [corpo] art. 3 n.º 2 (vigor 2006-06-30). All capital requirements for registering an EIRL
(n.ºs 2 to 5, 7, 8). -/
def capitalOk (c : CapitalFormation) : Bool :=
  c.capital ≥ minCapital && compositionOk c && registrationCapitalOk c && c.specialAccount && rocRequirementOk c

/-- Source: DL 248/1986 [corpo] art. 3 n.º 6 (vigor 2006-06-30). The depositor may freely dispose of the deposit
if registration was not requested within three months of the deposit (`request = none`: not requested). -/
def freeDisposal (depositDate today : Date) (request : Option Date) : Bool :=
  match request with
  | none => addMonths depositDate 3 < today
  | some r => addMonths depositDate 3 < r && addMonths depositDate 3 < today

/-- Source: DL 248/1986 [corpo] art. 3 n.º 5 (vigor 2006-06-30). The special account can be moved only after
definitive registration of the constitutive act, or under n.º 6. -/
def accountMovable (registeredDefinitively : Bool) (depositDate today : Date) (request : Option Date) : Bool :=
  registeredDefinitively || freeDisposal depositDate today request

/-- With the 5 000 € minimum, the smallest lawful cash part in whole cents is 3 333,34 €. -/
theorem art3_cash_floor (x : Cents) : 3 * x ≥ 2 * minCapital ↔ x ≥ 333334 := by
  unfold minCapital Cents at *; omega

/-- The cash floor does not grow with the capital: a capital of 100 000 € can be 96 666,66 € in kind. -/
example : compositionOk ⟨10000000, 333334, 9666666, 0, 0, 0, ⟨2024,1,1⟩, ⟨2024,1,1⟩, true, true, true, false⟩ = true := by
  decide

/-- Boundary day: a registration requested exactly three months after the deposit is "within the period" of
n.º 6 (no free disposal), yet the deposit is not "há menos de três meses" under n.º 4. -/
theorem art3_boundary_day (dep today : Date) :
    depositFresh dep (addMonths dep 3) = false ∧ freeDisposal dep today (some (addMonths dep 3)) = false := by
  have h : ¬ (addMonths dep 3 < addMonths dep 3) := Nat.lt_irrefl _
  constructor
  · unfold depositFresh; rw [decide_eq_false h]; simp
  · show (decide (addMonths dep 3 < addMonths dep 3) && _) = false
    rw [decide_eq_false h]; simp

/-! ## Art. 14 — intangibility of capital -/

/-- Source: DL 248/1986 [corpo] art. 14 n.º 1 (vigor 1900-01-01). Amounts withdrawn for purposes unrelated to the
business must not exceed the net profits shown by the annual balance (`advanceOnCurrentYear`: n.º 2 advance). -/
def withdrawalAllowed (amount netProfitBalance : Cents) (forBusiness advanceOnCurrentYear : Bool) : Bool :=
  forBusiness || advanceOnCurrentYear || amount ≤ max netProfitBalance 0

/-- Source: DL 248/1986 [corpo] art. 14 n.º 2 (vigor 1900-01-01). Excess of advances over the year's net profit,
to be returned to the establishment's assets. -/
def excessToReturn (advances yearNetProfit : Cents) : Cents :=
  max 0 (advances - max yearNetProfit 0)

/-- Source: DL 248/1986 [corpo] art. 14 n.º 2 (vigor 1900-01-01). The excess must be returned within six months
after the closing of the accounts; the holder answers with all his assets. -/
def restitutionOnTime (accountsClosed restitution : Date) : Bool :=
  restitution ≤ addMonths accountsClosed 6

/-! ## Art. 15 — legal reserve -/

/-- Source: DL 248/1986 [corpo] art. 15 n.º 1 (vigor 1900-01-01). Allocation `a` of the annual profit `p` to the
reserve fund `f`, capital `c`: at least 20 % of the profit until the fund represents half the capital. -/
def reserveAllocationOk (p a f c : Cents) : Bool :=
  0 ≤ a && a ≤ max p 0 && (p ≤ 0 || 2 * f ≥ c || 5 * a ≥ p || 2 * (f + a) ≥ c)

/-- Uses of the reserve fund. -/
inductive ReserveUse where
  /-- a) loss shown in the annual balance -/
  | currentLoss (amount loss otherReserves : Cents)
  /-- b) losses carried over from the previous year -/
  | carriedLoss (amount carried yearProfit otherReserves : Cents)
  /-- c) incorporation in capital -/
  | incorporation (amount : Cents)
  /-- any other purpose -/
  | other

/-- Source: DL 248/1986 [corpo] art. 15 n.º 2 (vigor 1900-01-01). The reserve fund may only cover the part of the
loss not coverable by other reserves (a), the part of carried-over losses not coverable by the year's profit or
other reserves (b), or be incorporated in capital (c). -/
def reserveUseAllowed : ReserveUse → Bool
  | .currentLoss a l o => 0 ≤ a && a ≤ max 0 (l - max o 0)
  | .carriedLoss a l y o => 0 ≤ a && a ≤ max 0 (l - max y 0 - max o 0)
  | .incorporation a => 0 ≤ a
  | .other => false

/-- While the reserve is below half the capital, allocating 20 % of the profit is always lawful. -/
theorem reserve_twenty_percent_ok (p f c : Cents) (hp : 0 < p) (hp5 : p % 5 = 0) :
    reserveAllocationOk p (p / 5) f c = true := by
  unfold reserveAllocationOk; simp only [Bool.and_eq_true, Bool.or_eq_true, decide_eq_true_eq]; unfold Cents at *; omega

/-- Combined with art. 14 n.º 1, a year's profit `p > 0` cannot be fully withdrawn while the reserve is below half
the capital and an allocation of 20 % does not fill it: at most 80 % of `p` remains. -/
theorem art14_15_withdrawal_cap (p a f c : Cents) (hp : 0 < p) (hf : 2 * (f + a) < c)
    (h : reserveAllocationOk p a f c = true) : 5 * (p - a) ≤ 4 * p := by
  unfold reserveAllocationOk at h; simp only [Bool.and_eq_true, Bool.or_eq_true, decide_eq_true_eq] at h; unfold Cents at *; omega

/-! ## Art. 18 — capital increase by incorporation of reserves -/

/-- Source: DL 248/1986 [corpo] art. 18 n.º 2 (vigor 2006-06-30). Increase by incorporation of available reserves:
only after the last year's accounts; if more than six months have passed since, a special balance is needed; the
balance with a ROC opinion is deposited at the registry (n.º 3); the increase cannot exceed available reserves (n.º 1). -/
def reserveIncreaseOk (increase availableReserves : Cents) (accountsDate : Option Date) (increaseDate : Date)
    (specialBalance rocOpinionDeposited : Bool) : Bool :=
  match accountsDate with
  | none => false
  | some a =>
    0 < increase && increase ≤ availableReserves && a ≤ increaseDate && rocOpinionDeposited &&
      (increaseDate ≤ addMonths a 6 || specialBalance)

/-! ## Art. 19 — capital reduction -/

/-- Source: DL 248/1986 [corpo] art. 19 n.º 1 (vigor 2007-01-18). After the reduction the net position must exceed
the new capital by at least 20 %. -/
def reductionNetOk (net newCapital : Cents) : Bool := 5 * net ≥ 6 * newCapital

/-- Source: DL 248/1986 [corpo] art. 19 n.º 2 (vigor 2007-01-18). A reduction below the art. 3 minimum has no
effect until an increase raises the capital to that minimum (`laterCapital`: capital after any later increase). -/
def reductionEffective (newCapital : Cents) (laterCapital : Option Cents) : Bool :=
  newCapital ≥ minCapital || (match laterCapital with | some k => k ≥ minCapital | none => false)

/-- Source: DL 248/1986 [corpo] art. 19 n.º 3 (vigor 2007-01-18). A creditor's petition to bar withdrawals is
timely iff filed within one month of the publication of the registration of the reduction, and (n.º 4) the creditor
asked the holder for payment or guarantee at least 15 days before without success. -/
def creditorPetitionOk (publication petition : Date) (requestToHolder : Option Date) (requestMet : Bool) : Bool :=
  publication ≤ petition && ateFimEmJuizo (addMonths publication 1) petition && !requestMet &&
    (match requestToHolder with
     | some r => r.addDays 15 ≤ petition
     | none => false)

/-- Source: DL 248/1986 [corpo] art. 19 n.º 5 (vigor 2007-01-18). The holder may not withdraw reduction proceeds,
available reserves or profits before the creditors' period ends, nor once he knows a creditor applied (while the
court's measure or the application is pending, `applicationPending`). -/
def withdrawalBarred (publication today : Date) (knowsApplication applicationPending : Bool) : Bool :=
  ateFimEmJuizo (addMonths publication 1) today || (knowsApplication && applicationPending)

/-- The month ends on 7 August 2025, in the judicial holidays: the creditors may ask, and the holder
may not withdraw, until 1 September. -/
example : [⟨2025, 9, 1⟩, ⟨2025, 9, 2⟩].map
      (creditorPetitionOk ⟨2025, 7, 7⟩ · (some ⟨2025, 7, 1⟩) false) = [true, false] ∧
    [⟨2025, 9, 1⟩, ⟨2025, 9, 2⟩].map (withdrawalBarred ⟨2025, 7, 7⟩ · false false) =
      [true, false] := by decide +kernel

/-- Source: DL 248/1986 [corpo] art. 25 n.º 1 b) (vigor 2006-06-30). Net assets below two thirds of the capital. -/
def netBelowTwoThirds (net capital : Cents) : Bool := 3 * net < 2 * capital

/-- A reduction that meets art. 19 n.º 1 never opens the art. 25 n.º 1 b) liquidation ground. -/
theorem art19_excludes_art25b (net c : Cents) (hc : 0 ≤ c) (h : reductionNetOk net c = true) :
    netBelowTwoThirds net c = false := by
  unfold reductionNetOk at h; unfold netBelowTwoThirds
  simp only [decide_eq_true_eq, decide_eq_false_iff_not] at *; unfold Cents at *; omega

/-- A creditor who asked the holder only 14 days before petitioning is out of time even inside the month. -/
example : creditorPetitionOk ⟨2024,5,1⟩ ⟨2024,5,20⟩ (some ⟨2024,5,6⟩) false = false := by
  decide +kernel
example : creditorPetitionOk ⟨2024,5,1⟩ ⟨2024,5,21⟩ (some ⟨2024,5,6⟩) false = true := by
  decide +kernel

/-! ## Art. 23 — death of the holder, end of the community of property -/

/-- Source: DL 248/1986 [corpo] art. 23 n.º 3 (vigor 2006-06-30). Judicial liquidation may be requested by any
interested party once 90 days have passed since death or the act of separation, absent agreement on the fate of the
establishment. (n.º 1: the event itself does not put the EIRL into liquidation.) -/
def judicialLiquidationAvailable (event request : Date) (agreement : Bool) : Bool :=
  !agreement && event.addDays 90 ≤ request

/-- Source: DL 248/1986 [corpo] art. 23 n.º 4 (vigor 2006-06-30). A holder who inherits another establishment of
the same kind must alienate or liquidate one of them, or transfer its exploitation. -/
def inheritanceDutyMet (inheritedSameKind alienatedOrLiquidated explorationTransferred : Bool) : Bool :=
  !inheritedSameKind || alienatedOrLiquidated || explorationTransferred

/-- Source: DL 248/1986 [corpo] art. 23 n.º 5 (vigor 2006-06-30). An heir or spouse who becomes holder must publish
the change and request its inscription in the commercial register with supporting documents. -/
def newHolderDutiesMet (becameHolder published registrationRequested : Bool) : Bool :=
  !becameHolder || (published && registrationRequested)

/-! ## Art. 25 — administrative liquidation -/

/-- Source: DL 248/1986 [corpo] art. 25 n.º 1 (vigor 2006-06-30). Grounds on which an interested party may request
administrative liquidation: object fully achieved or impossible (a), or net assets below two thirds of capital (b). -/
def adminLiquidationOnRequest (objectDoneOrImpossible : Bool) (net capital : Cents) : Bool :=
  objectDoneOrImpossible || netBelowTwoThirds net capital

/-- Source: DL 248/1986 [corpo] art. 25 n.º 3 (vigor 2006-06-30). Ex officio administrative liquidation: accounts
not deposited for two consecutive years plus tax-authority notice of missing returns for the same period (a); notice
of no effective activity (b); notice of ex officio cessation (c). `yearsNoDeposit` counts consecutive years. -/
def adminLiquidationExOfficio (yearsNoDeposit : Nat) (noReturnsNoticeSamePeriod noActivityNotice
    cessationNotice : Bool) : Bool :=
  (yearsNoDeposit ≥ 2 && noReturnsNoticeSamePeriod) || noActivityNotice || cessationNotice

/-! ## Art. 33 — final report, closure, extinction -/

/-- Mentions in the publication of the closure of the liquidation. -/
structure ClosureNotice where
  firm : Bool
  liquidatorIdentity : Bool
  closureDate : Bool
  placeOfRecords : Bool
  consignedAmounts : Bool

/-- Source: DL 248/1986 [corpo] art. 33 n.º 3 (vigor 2006-06-30). The publication must contain mentions a) to e). -/
def closureNoticeComplete (n : ClosureNotice) : Bool :=
  n.firm && n.liquidatorIdentity && n.closureDate && n.placeOfRecords && n.consignedAmounts

/-- Source: DL 248/1986 [corpo] art. 33 n.º 3 d) (vigor 2006-06-30). Books and documents kept for at least five
years (counted from the closure of the liquidation). -/
def recordsMayBeDestroyed (closure today : Date) : Bool :=
  addMonths closure 60 ≤ today

/-- Source: DL 248/1986 [corpo] art. 33 n.º 4 (vigor 2006-06-30). The EIRL is extinct by the registration of the
closure of the liquidation. -/
def extinct (closureRegistered : Option Date) (today : Date) : Bool :=
  match closureRegistered with
  | some r => r ≤ today
  | none => false

/-! ## Art. 36 — entry into force and scope -/

/-- Publication date of DL 248/86 (DR n.º 194/1986, Série I, 1986-08-25). -/
def publication : Date := ⟨1986, 8, 25⟩

/-- Source: DL 248/1986 [corpo] art. 36 (vigor 1900-01-01). Entry into force 60 days after publication. -/
def inForceFrom : Date := publication.addDays 60

/-- Source: DL 248/1986 [corpo] art. 36 (vigor 1900-01-01). The act applies to EIRL constituted from its entry
into force with principal and effective seat in Portugal. -/
def actApplies (constitution : Date) (seatInPortugal : Bool) : Bool :=
  inForceFrom ≤ constitution && seatInPortugal

theorem art36_in_force_date : inForceFrom = ⟨1986, 10, 24⟩ := by decide +kernel

end Law.Acts.DL_248_1986.P007
