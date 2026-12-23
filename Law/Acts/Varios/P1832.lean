import Law.Common

/-!
# Varios batch 1832: Lei 102/2015 (crowdfunding: information, supervision, sanctions), Portaria 278/2012 (onerous
# use of State buildings), DL 376-A/89 (RJIFA: entry into force, distribution of fines and sale proceeds),
# DL 158/2002 (PPR/E: reimbursement, transfer, transitional rules) and DL 372/2007 (SME certification)

## Articles formalized
* Lei 102/2015 art. 17 (languages of the KID, sending at least two business days before availability, mandatory
  identification in commercial communications, liability with presumed fault), art. 21-A n.º 6 (CMVM measures:
  the suspensions of c) and d) capped at 10 business days each time), art. 22-B (accessory sanctions; interdiction
  up to two years), art. 22-E (coima frames, raised maximum, breach on expiry of the deadline, information not
  delivered in due form counts as not delivered, intertemporal rule), art. 22-I (accessory sanctions; b) and c) at
  most two years from the final decision).
* Portaria 278/2012 art. 3 (who owes the contrapartida, start January 2013, areas recorded by 2012-08-31, list in the
  last quarter of 2012), art. 4 (monthly unit values; Armed Forces schedule), art. 6 (semestral liquidation, 10
  business days for the UGP check, payment by day 10 of the last month of the semester), art. 7 (allocation
  50/5/45; Armed Forces revenue wholly to the State), art. 8 (50 % surcharge; floor 2003-01-01), art. 9 (evaluation
  on request, except a value homologated less than one year ago).
* DL 376-A/89 art. 4 (entry into force 15 days after publication 1989-10-25), art. 61 (25/25/50 split of the fine
  not resulting from substitution of prison), art. 62 (sale proceeds to the Fazenda; distributed up to the unpaid
  fine after charges).
* DL 158/2002 art. 4 (grounds for reimbursement by plan type, five-year maturity per delivery, the 35 % first-half
  rule, b) to d) only when the situation already existed at the delivery, spouse rule, death), art. 6 (transfer: 10
  + 5 business days, fee 0 or at most 0,5 %, five-year rule after transfer), art. 9 (six months to adapt
  portfolios; pre-entry deliveries free of n.º 2 for a) and e)).
* DL 372/2007 [decreto] art. 6 (estimates for new/restarted/merged firms, 30 business days to confirm, consolidated
  data, anticipated status and its retroactive loss), art. 7 (effects from submission, 30 business days to correct,
  refusal grounds, annual renewal), art. 8-A (expiry, nullity, 8 business days to notify, 30 business days for a new
  request, suspension), art. 13 (changes communicated within 30 business days, retroactive); [anexo] art. 3
  (autonomous / partner / associated, exempt investors, 1 250 000 EUR, local authorities, 25 % public control),
  art. 6 (aggregation of data: proportional for partners, 100 % for associates).

## Modelling choices and readings
* Business days ("dias úteis"): Monday to Friday that are not holidays; holidays are a parameter `hol`. The day of
  the trigger is not counted.
* Money in cents, rates in milli-percent. Where the statute does not round, percentages are kept exact (scaled by
  100000) or floored with integer division, as stated on each definition.
* Lei 102/2015 art. 17 n.º 2: "até, pelo menos, dois dias úteis antes" is counted back from the
  availability date: there are at least two business days from the day of the sending, which
  counts, to the eve.
* Lei 102/2015 art. 22-E n.º 2 "O limite máximo ... é elevado ao maior dos seguintes valores": read as a raise, i.e.
  the maximum is the greatest of the base maximum and the applicable values a) to c). The literal "replacement"
  reading (maximum := greatest of a) to c) only) is also given; it can drop below the minimum
  (`replace_reading_below_minimum`), which "elevado" excludes, so the raise reading is used.
* Lei 102/2015 art. 22-E n.º 5: when the same fact is punishable under both laws, the concretely more favourable
  regime applies (a `Bool` input says which is more favourable); otherwise the law in force at the fact.
* Portaria 278/2012 art. 4: n.º 1 (0,50 EUR/m2) is the value of 2013; n.º 2 the schedule up to 2016. From 2017 the
  text gives no general value: n.º 3 required a revision. Two readings are given: literal n.º 1 (0,50 again) and
  "value to be fixed by the revision" (`none`). The Armed Forces schedule (n.º 4) is complete.
* Portaria 278/2012 art. 8 n.º 2: deviation "superior a 20%" is strict and measured against the gross area used.
* Portaria 278/2012 art. 9 n.º 4 "há menos de um ano": less than 12 calendar months before the request.
* DL 158/2002 art. 4: "cinco anos" = 60 calendar months; "primeira metade da vigência do contrato" is measured from
  the contract start to the date of the request (midpoint in days). The 35 % rule (n.º 3) and the per-delivery rule
  (n.º 2) apply to a), e), f), g), and to b) to d) for deliveries made while the situation already existed (n.º 4).
  The entry into force of DL 158/2002 (art. 9 n.º 2) is a parameter.
* DL 372/2007 anexo art. 3: shares are in milli-percent; the stake is the higher of capital and voting rights.

## Findings
None.

## Notes (not findings)
* Lei 102/2015 art. 22-B: "Cumulativamente com as coimas previstas no artigo anterior": art. 22-A (read from the DB)
  only qualifies the offences and refers to the RJCE for the coimas; harmless.
* Lei 102/2015 art. 21-A n.º 6 d) "ou quando haja motivos razoáveis": the "ou" reads oddly (it seems to make the
  suspicion ground optional); the 10-business-day cap is the same either way.
* Lei 102/2015 art. 21-A n.º 6 a) (suspension on investor-protection grounds) has no time cap, while c) (suspicion
  of infringement) has one: different grounds, not a conflict (`suspension_a_uncapped`).
* Portaria 278/2012 art. 4 n.º 4 c) i) "7.00" uses a dot for the decimal separator (DB typography).
* Portaria 278/2012 art. 8 n.º 3: the floor 2003-01-01 lies ten years before the start of the contrapartida (January
  2013, art. 3 n.º 1), so it never bites (`surcharge_floor_dead`).
* Portaria 278/2012 art. 4: under the literal reading the general unit value falls from 4 to 0,50 EUR/m2 in 2017
  (`general_cliff_2017_literal`); under the other reading there is no value until the n.º 3 revision.
* DL 376-A/89 art. 62 n.º 2 refers to the charges of art. 68 and n.º 3 to n.º 5 of art. 61; both are revoked (art.
  68 read from the DB as revoked; art. 61 n.º 5 "(Revogado.)"). Charges are kept as an input defaulting to the
  amount given; n.º 3 has no remaining content. Art. 62 n.º 2 also speaks of "coima" while art. 61 now only splits
  the multa: the split is applied to the unpaid amount as written.
* DL 158/2002 art. 4 n.º 10 excludes n.º 9 for the PPE; n.º 9 concerns only the PPR, so the exclusion is idle.
  Art. 6 n.º 5 (a), e), f)) adds nothing beyond art. 4 n.º 2, which already covers g).
* Lei 68/2021 art. 10 is triaged (monitoring by the CADA until December 2024); its DB text is truncated in n.º 2 g).

## Left out
Content of the KID and of the CMVM powers (art. 21-A n.ºs 1-5, 6 e)-g), 7), proof rules of the PPR/E portaria (art.
4 n.º 8), the certification form fields, the EU-law details of the investor categories beyond the stated
thresholds, Portaria 278/2012 art. 9 n.º 3 (refers to DL 280/2007).
-/

namespace Law.Acts.Varios.P1832

open Law

/-! ## Calendar helpers -/

/-- Add `k` calendar months, clamping the day to the last day of the target month. -/
def addMonths (t : Date) (k : Nat) : Date :=
  let idx := t.m - 1 + k
  let y := t.y + idx / 12
  let m := idx % 12 + 1
  ⟨y, m, Nat.min t.d (Date.daysInMonth y m)⟩

/-- A business day: Monday to Friday and not a holiday (`hol` is the holiday calendar). -/
def isWorkday (hol : Date → Bool) (t : Date) : Bool := decide (t.weekday < 5) && !hol t

/-- The first business day strictly after `t` (searches at most `fuel` days). -/
def nextWorkday (hol : Date → Bool) (t : Date) : Nat → Date
  | 0 => t.addDays 1
  | fuel + 1 =>
    let u := t.addDays 1
    if isWorkday hol u then u else nextWorkday hol u fuel

/-- The `k`-th business day after `t` (the day `t` not counted). -/
def addWorkdays (hol : Date → Bool) (t : Date) : Nat → Date
  | 0 => t
  | k + 1 => nextWorkday hol (addWorkdays hol t k) 30

/-- No holidays (weekends only), for examples. -/
def noHolidays : Date → Bool := fun _ => false

/-- Last day of a period of `k` business days triggered on `t`. -/
def workdayDeadline (hol : Date → Bool) (t : Date) (k : Nat) : Date := addWorkdays hol t k

/-- An act on `act` is timely for a period of `k` business days from `t`. -/
def withinWorkdays (hol : Date → Bool) (t : Date) (k : Nat) (act : Date) : Bool :=
  decide (act ≤ workdayDeadline hol t k)

/-- Five years (60 months) have elapsed from `start` to `today`. -/
def fiveYearsElapsed (start today : Date) : Bool := decide (addMonths start 60 ≤ today)

example : workdayDeadline noHolidays ⟨2026, 12, 11⟩ 10 = ⟨2026, 12, 25⟩ := by decide +kernel

/-! ## Lei 102/2015 art. 17 -/

/-- Languages of the KID and commercial communications. -/
inductive Language
  | portuguese | english | other
  deriving Repr, DecidableEq

/-- Source: Lei 102/2015 [corpo] art. 17 n.º 1 (vigor 2027-01-01). Allowed language: Portuguese always; English unless
the CMVM opposes it; another language only if accepted by the CMVM. -/
def languageAllowed (cmvmOpposesEnglish cmvmAcceptsOther : Bool) : Language → Bool
  | .portuguese => true
  | .english => !cmvmOpposesEnglish
  | .other => cmvmAcceptsOther

/-- Source: Lei 102/2015 [corpo] art. 17 n.º 1 (vigor 2027-01-01). A KID or communication complies when in an allowed
language and, if there are equity-financing protocols (art. 3 n.º 2), it states their terms. -/
def kidCompliant (lang : Language) (cmvmOpposesEnglish cmvmAcceptsOther : Bool)
    (protocolsExist statesProtocolTerms : Bool) : Bool :=
  languageAllowed cmvmOpposesEnglish cmvmAcceptsOther lang && (!protocolsExist || statesProtocolTerms)

/-- When the CMVM requests it, the document must be sent so that it reaches the CMVM at least two
business days before it is made available to investors, counted back from that day.

Source: Lei 102/2015 [corpo] art. 17 n.º 2 (vigor 2027-01-01); DL 4/2015 [anexo] art. 87 b), c)
(vigor 1900-01-01), counted back. -/
def kidSentInTime (hol : Date → Bool) (cmvmRequested : Bool) (sent available : Date) : Bool :=
  !cmvmRequested || decide (addWorkdays hol (Date.ofDays (sent.toDays - 1)) 2 < available)

/-- For a document available on Tuesday 16 March 2027, Sunday the 14th is too late and Friday the
12th is in time. -/
example :
    let sentOn := fun sent : Date => kidSentInTime noHolidays true sent ⟨2027, 3, 16⟩
    sentOn ⟨2027, 3, 14⟩ = false ∧ sentOn ⟨2027, 3, 12⟩ = true := by decide +kernel

/-- Source: Lei 102/2015 [corpo] art. 17 n.º 4 (vigor 2027-01-01). Commercial communications must carry the
provider's corporate name and the identification of the CMVM. -/
def communicationIdentified (hasCorporateName hasCmvmId : Bool) : Bool := hasCorporateName && hasCmvmId

/-- Source: Lei 102/2015 [corpo] art. 17 n.º 5 (vigor 2027-01-01). Liability of a responsible person (provider,
portfolio manager, promoter, their officers, those responsible for the information or its translation) for damage
caused by breach of information duties; fault is presumed, so only proof of no fault excludes liability. -/
def liableForInformation (responsiblePerson breachOfInfoDuty damageCaused provedNoFault : Bool) : Bool :=
  responsiblePerson && breachOfInfoDuty && damageCaused && !provedNoFault

/-- With the presumption of fault, the investor need not prove fault: without rebuttal, breach plus damage suffices. -/
theorem presumed_fault (r b d : Bool) : liableForInformation r b d false = (r && b && d) := by
  cases r <;> cases b <;> cases d <;> rfl

/-- English needs no acceptance, only the absence of opposition; another language needs positive acceptance. -/
theorem english_vs_other : languageAllowed false false .english = true ∧ languageAllowed false false .other = false :=
  ⟨rfl, rfl⟩

/-! ## Lei 102/2015 art. 21-A -/

/-- CMVM measures of art. 21-A n.º 6. -/
inductive CmvmMeasure
  | suspendForInvestorInterest   -- a)
  | prohibitOnInfringement       -- b)
  | suspendOnSuspicion           -- c)
  | suspendOfferOrCommunication  -- d) (suspension branch)
  deriving Repr, DecidableEq

/-- Source: Lei 102/2015 [corpo] art. 21-A n.º 6 a)-d) (vigor 1900-01-01). Maximum duration in business days of each
measure, each time it is imposed (`none` = no cap in the text). -/
def measureCapWorkdays : CmvmMeasure → Option Nat
  | .suspendForInvestorInterest => none
  | .prohibitOnInfringement => none
  | .suspendOnSuspicion => some 10
  | .suspendOfferOrCommunication => some 10

/-- Source: Lei 102/2015 [corpo] art. 21-A n.º 6 a)-d) (vigor 1900-01-01). A measure is lawful when its ground holds
and its duration (consecutive business days) respects the cap. Grounds: a) provision would harm investors; b)
founded finding of infringement; c), d) reasonable grounds to suspect infringement. -/
def measureLawful (m : CmvmMeasure) (harmful infringementFound reasonableSuspicion : Bool) (days : Nat) : Bool :=
  let ground := match m with
    | .suspendForInvestorInterest => harmful
    | .prohibitOnInfringement => infringementFound
    | .suspendOnSuspicion => reasonableSuspicion
    | .suspendOfferOrCommunication => reasonableSuspicion
  ground && match measureCapWorkdays m with
    | none => true
    | some c => decide (days ≤ c)

/-- A suspension under a) has no time cap, unlike c): any duration is lawful if the ground holds. -/
theorem suspension_a_uncapped (n : Nat) :
    measureLawful .suspendForInvestorInterest true false false n = true ∧
    measureLawful .suspendOnSuspicion false false true (n + 11) = false := by
  constructor
  · rfl
  · simp [measureLawful, measureCapWorkdays]

/-! ## Lei 102/2015 arts. 22-B and 22-I (accessory sanctions) -/

/-- Accessory sanctions. -/
inductive Accessory
  | forfeiture            -- 22-B a) / 22-I a)
  | interdiction          -- 22-B b) / 22-I b)
  | managementBan         -- 22-I c)
  | publication           -- 22-I d)
  | revocation            -- 22-I e)
  deriving Repr, DecidableEq

/-- Source: Lei 102/2015 [corpo] art. 22-B (vigor 1900-01-01). Accessory sanctions available for the offences of
section II (forfeiture; interdiction up to two years from the final decision): maximum months, `none` if timeless;
the sanctions of section III only are not available. -/
def sectionIICapMonths : Accessory → Option (Option Nat)
  | .forfeiture => some none
  | .interdiction => some (some 24)
  | _ => none

/-- Source: Lei 102/2015 [corpo] art. 22-I n.º 1-2 (vigor 1900-01-01). Accessory sanctions for section III: b) and c)
at most two years from the final decision; the others have no duration. -/
def sectionIIICapMonths : Accessory → Option (Option Nat)
  | .interdiction => some (some 24)
  | .managementBan => some (some 24)
  | _ => some none

/-- Source: Lei 102/2015 [corpo] art. 22-I n.º 1-2 (vigor 1900-01-01). An accessory sanction of `months` (counted from
the final decision) is lawful under the given cap table. -/
def accessoryLawful (table : Accessory → Option (Option Nat)) (a : Accessory) (months : Nat) : Bool :=
  match table a with
  | none => false
  | some none => true
  | some (some c) => decide (months ≤ c)

/-- The two sections give the same two-year interdiction; only section III adds the ban, publication and
revocation. -/
theorem interdiction_same_cap (n : Nat) :
    accessoryLawful sectionIICapMonths .interdiction n = accessoryLawful sectionIIICapMonths .interdiction n ∧
    accessoryLawful sectionIICapMonths .revocation 0 = false ∧
    accessoryLawful sectionIIICapMonths .revocation 0 = true := ⟨rfl, rfl, rfl⟩

/-! ## Lei 102/2015 art. 22-E -/

/-- Seriousness of the offence. -/
inductive Gravity
  | veryGrave | grave | lessGrave
  deriving Repr, DecidableEq

/-- Source: Lei 102/2015 [corpo] art. 22-E n.º 1 (vigor 1900-01-01). Coima frame (cents). -/
def baseFrame : Gravity → Cents × Cents
  | .veryGrave => (500000, 75000000)
  | .grave => (250000, 50000000)
  | .lessGrave => (150000, 15000000)

/-- Source: Lei 102/2015 [corpo] art. 22-E n.º 2 b)-c) (vigor 1900-01-01). Turnover percentage applicable (milli-percent):
10 % for very grave, 5 % for grave, none for less grave. -/
def turnoverRate : Gravity → Rate
  | .veryGrave => 10000
  | .grave => 5000
  | .lessGrave => 0

/-- Source: Lei 102/2015 [corpo] art. 22-E n.º 2 (vigor 1900-01-01). Candidate values of n.º 2: triple of the economic
benefit (a) and the turnover percentage (b, c), floored to the cent. -/
def raiseCandidate (g : Gravity) (benefit turnover : Cents) : Cents :=
  max (3 * benefit) (turnover * turnoverRate g / 100000)

/-- Source: Lei 102/2015 [corpo] art. 22-E n.º 1-2 (vigor 1900-01-01). Maximum coima (raise reading): the greatest of
the base maximum and the n.º 2 values. -/
def maxCoima (g : Gravity) (benefit turnover : Cents) : Cents :=
  max (baseFrame g).2 (raiseCandidate g benefit turnover)

/-- Literal "replacement" reading of n.º 2 (rejected): the maximum is just the greatest of the n.º 2 values. -/
def maxCoimaReplace (g : Gravity) (benefit turnover : Cents) : Cents := raiseCandidate g benefit turnover

/-- Source: Lei 102/2015 [corpo] art. 22-E n.º 1-2 (vigor 1900-01-01). A coima is within the frame. -/
def coimaWithinFrame (g : Gravity) (benefit turnover amount : Cents) : Bool :=
  decide ((baseFrame g).1 ≤ amount) && decide (amount ≤ maxCoima g benefit turnover)

/-- Under the raise reading the frame is never empty and the maximum is never below the base maximum. -/
theorem frame_nonempty (g : Gravity) (b t : Cents) :
    (baseFrame g).1 ≤ maxCoima g b t ∧ (baseFrame g).2 ≤ maxCoima g b t := by
  cases g <;> exact ⟨Int.le_trans (by decide) (Int.le_max_left _ _), Int.le_max_left _ _⟩

/-- Under the literal replacement reading a less grave offence with no benefit would have maximum 0, below the
minimum of 1 500 EUR: so "elevado" must mean a raise. -/
theorem replace_reading_below_minimum (t : Cents) :
    maxCoimaReplace .lessGrave 0 t < (baseFrame .lessGrave).1 := by
  simp [maxCoimaReplace, raiseCandidate, turnoverRate, baseFrame]

/-- For less grave offences the turnover never matters: only the triple of the benefit can raise the maximum. -/
theorem lessGrave_turnover_irrelevant (b t t' : Cents) : maxCoima .lessGrave b t = maxCoima .lessGrave b t' := by
  simp [maxCoima, raiseCandidate, turnoverRate]

/-- Source: Lei 102/2015 [corpo] art. 22-E n.º 3 (vigor 1900-01-01). With a legal deadline, the breach exists as soon as
the deadline is passed without compliance; late compliance does not erase it. -/
def breachExists (deadline : Date) (compliedOn : Option Date) (now : Date) : Bool :=
  decide (deadline < now) &&
    match compliedOn with
    | none => true
    | some c => decide (deadline < c)

/-- Compliance one day late is still a breach. -/
theorem late_compliance_is_breach (dl c now : Date) (h1 : dl < c) (h2 : dl < now) :
    breachExists dl (some c) now = true := by
  simp [breachExists, h1, h2]

/-- Source: Lei 102/2015 [corpo] art. 22-E n.º 4 (vigor 1900-01-01). Information counts as communicated or disclosed
only if every required form, format, moment, means, support and extent was observed. -/
def infoCommunicated (form format moment means support extent : Bool) : Bool :=
  form && format && moment && means && support && extent

/-- Which law applies to a fact. -/
inductive LawApplied
  | old | new
  deriving Repr, DecidableEq

/-- Source: Lei 102/2015 [corpo] art. 22-E n.º 5 (vigor 1900-01-01). Old law for facts before the change, new law for
later facts, unless the same fact is punishable under both, in which case the concretely more favourable regime. -/
def lawForFact (change fact : Date) (sameFactUnderBoth newMoreFavourable : Bool) : LawApplied :=
  if sameFactUnderBoth then (if newMoreFavourable then .new else .old)
  else if fact < change then .old else .new

/-! ## Portaria 278/2012 -/

/-- Source: Portaria 278/2012 [corpo] art. 3 n.º 1 (vigor 1900-01-01). First month of the contrapartida: January 2013. -/
def contrapartidaStart : Date := ⟨2013, 1, 1⟩

/-- Source: Portaria 278/2012 [corpo] art. 3 n.º 1 (vigor 1900-01-01). Cut-off for areas recorded in the SIIE. -/
def areaCutoff : Date := ⟨2012, 8, 31⟩

/-- Source: Portaria 278/2012 [corpo] art. 3 n.º 1, 3 (vigor 1900-01-01). The contrapartida is due for month `month`
by an entity of art. 2 n.º 1 registered as occupant in the SIIE, from January 2013. -/
def contrapartidaDue (art2Entity registeredOccupant : Bool) (month : Date) : Bool :=
  art2Entity && registeredOccupant && decide (contrapartidaStart ≤ month)

/-- Source: Portaria 278/2012 [corpo] art. 3 n.º 1 (vigor 1900-01-01). An area recorded by 2012-08-31 is the reference
area for the start of the regime. -/
def areaIsReference (recordedOn : Date) : Bool := decide (recordedOn ≤ areaCutoff)

/-- Source: Portaria 278/2012 [corpo] art. 3 n.º 2 (vigor 1900-01-01). The DGTF list is published after UGP validation
in the last quarter of 2012. -/
def listPublicationTimely (validatedByUgp : Bool) (published : Date) : Bool :=
  validatedByUgp && decide (⟨2012, 10, 1⟩ ≤ published) && decide (published ≤ (⟨2012, 12, 31⟩ : Date))

/-- Location of an Armed Forces building (art. 4 n.º 4). -/
inductive Region
  | lisboa | porto | rest
  deriving Repr, DecidableEq

/-- Source: Portaria 278/2012 [corpo] art. 4 n.º 4 (vigor 2019-11-22). Monthly unit value (cents per m2) for buildings
of the operational activities of the Armed Forces: 2019, 2020, and from 2021. -/
def unitValueFA (year : Nat) : Region → Option Cents
  | .lisboa => if year < 2019 then none else if year = 2019 then some 210 else if year = 2020 then some 420 else some 700
  | .porto => if year < 2019 then none else if year = 2019 then some 150 else if year = 2020 then some 300 else some 500
  | .rest => if year < 2019 then none else if year = 2019 then some 120 else if year = 2020 then some 240 else some 400

/-- Source: Portaria 278/2012 [corpo] art. 4 n.º 1-2 (vigor 2019-11-22). General monthly unit value (cents per m2) when no
market rent was determined: 0,50 (n.º 1, 2013), 1 in 2014, 2 in 2015, 4 in 2016. From 2017 the value was to be
revised (n.º 3): `none`. -/
def unitValueGeneral (year : Nat) : Option Cents :=
  if year < 2013 then none
  else if year = 2013 then some 50
  else if year = 2014 then some 100
  else if year = 2015 then some 200
  else if year = 2016 then some 400
  else none

/-- Source: Portaria 278/2012 [corpo] art. 4 n.º 1 (vigor 2019-11-22). Literal reading: n.º 1 (0,50) applies whenever the
n.º 2 schedule gives no value. -/
def unitValueGeneralLiteral (year : Nat) : Option Cents :=
  if year < 2013 then none else some ((unitValueGeneral year).getD 50)

/-- Source: Portaria 278/2012 [corpo] art. 4 n.º 1, 4 (vigor 2019-11-22). Monthly contrapartida (cents) for `area` m2:
market rent if determined; otherwise the Armed Forces or the general unit value. -/
def monthlyContrapartida (marketRent : Option Cents) (armedForces : Bool) (region : Region) (year area : Nat) :
    Option Cents :=
  match marketRent with
  | some r => some r
  | none =>
    let u := if armedForces then unitValueFA year region else unitValueGeneral year
    u.map (fun v => v * area)

/-- The Armed Forces schedule never decreases from year to year, and is ordered Lisboa ≥ Porto ≥ rest. -/
theorem fa_monotone :
    (∀ r, ∀ y ∈ [2019, 2020, 2021], (unitValueFA y r).getD 0 ≤ (unitValueFA (y + 1) r).getD 0) ∧
    (∀ y ∈ [2019, 2020, 2021], (unitValueFA y .porto).getD 0 ≤ (unitValueFA y .lisboa).getD 0 ∧
      (unitValueFA y .rest).getD 0 ≤ (unitValueFA y .porto).getD 0) := by
  refine ⟨?_, ?_⟩
  · intro r y hy; cases r <;> simp at hy <;> rcases hy with rfl | rfl | rfl <;> decide
  · intro y hy; simp at hy; rcases hy with rfl | rfl | rfl <;> decide

/-- Under the literal reading the general value drops from 4 EUR to 0,50 EUR per m2 in 2017. -/
theorem general_cliff_2017_literal :
    unitValueGeneralLiteral 2016 = some 400 ∧ unitValueGeneralLiteral 2017 = some 50 ∧ unitValueGeneral 2017 = none :=
  by decide +kernel

/-- Source: Portaria 278/2012 [corpo] art. 6 n.º 2 (vigor 2016-08-13). The UGP checks the communicated occupations
within 10 business days of receiving the list. -/
def ugpCheckTimely (hol : Date → Bool) (received checked : Date) : Bool := withinWorkdays hol received 10 checked

/-- Source: Portaria 278/2012 [corpo] art. 6 n.º 1, 3 (vigor 2016-08-13). Payment deadline for semester `s` (1 or 2)
of `year`: day 10 of the last month of the semester (June or December). -/
def paymentDeadline (year : Nat) (s : Fin 2) : Date :=
  if s = 0 then ⟨year, 6, 10⟩ else ⟨year, 12, 10⟩

/-- Source: Portaria 278/2012 [corpo] art. 7 n.º 1-2 (vigor 2021-01-01). Allocation shares (milli-percent) to the Fundo
de Reabilitação e Conservação Patrimonial, the DGTF and the State general revenue; Armed Forces revenue wholly to
the general revenue. -/
def allocationShares (armedForces : Bool) : Rate × Rate × Rate :=
  if armedForces then (0, 0, 100000) else (50000, 5000, 45000)

/-- The allocation always distributes exactly 100 %. -/
theorem allocation_complete (fa : Bool) :
    (allocationShares fa).1 + (allocationShares fa).2.1 + (allocationShares fa).2.2 = 100000 := by
  cases fa <;> decide

/-- Source: Portaria 278/2012 [corpo] art. 8 n.º 1-2 (vigor 1900-01-01). The 50 % surcharge applies on missing or
defective SIIE data, or when the recorded area deviates from the gross area used by more than 20 %. -/
def surchargeApplies (notLoaded defective : Bool) (recordedArea grossArea : Nat) : Bool :=
  notLoaded || defective ||
    decide (100 * (if recordedArea ≥ grossArea then recordedArea - grossArea else grossArea - recordedArea)
      > 20 * grossArea)

/-- Source: Portaria 278/2012 [corpo] art. 8 n.º 1-2 (vigor 1900-01-01). Monthly amount with the surcharge (cents),
exact up to the half cent: 150 % of the monthly contrapartida. -/
def monthlyWithSurcharge (monthly : Cents) (surcharge : Bool) : Cents :=
  if surcharge then monthly + monthly / 2 else monthly

/-- Source: Portaria 278/2012 [corpo] art. 8 n.º 3 (vigor 1900-01-01). Surcharges never reach back before 2003-01-01. -/
def surchargeFrom (claimedStart : Date) : Date :=
  if claimedStart < ⟨2003, 1, 1⟩ then ⟨2003, 1, 1⟩ else claimedStart

/-- The 2003 floor never bites for a month in which the contrapartida is due (from January 2013). -/
theorem surcharge_floor_dead (m : Date) (h : contrapartidaStart ≤ m) : surchargeFrom m = m := by
  unfold surchargeFrom
  have h' : (⟨2013, 1, 1⟩ : Date).key ≤ m.key := h
  have : ¬ (m < ⟨2003, 1, 1⟩) := by
    show ¬ (m.key < (⟨2003, 1, 1⟩ : Date).key)
    unfold Date.key at *; dsimp only at *; omega
  simp [this]

/-- A 20 % deviation exactly is not "superior a 20%"; 21 % is. -/
theorem deviation_threshold : surchargeApplies false false 120 100 = false ∧
    surchargeApplies false false 121 100 = true := by decide

/-- Source: Portaria 278/2012 [corpo] art. 9 n.º 2, 4 (vigor 1900-01-01). An entity may request the evaluation at any
time, except for a building whose value was homologated less than one year before the request. -/
def mayRequestEvaluation (lastHomologation : Option Date) (request : Date) : Bool :=
  match lastHomologation with
  | none => true
  | some h => decide (addMonths h 12 ≤ request)

/-! ## DL 376-A/89 (RJIFA) -/

/-- Source: DL 376-A/1989 [corpo] art. 4 (vigor 1900-01-01). Publication (DR n.º 246/1989, 1.º supl., 1989-10-25). -/
def rjifaPublication : Date := ⟨1989, 10, 25⟩

/-- Source: DL 376-A/1989 [corpo] art. 4 (vigor 1900-01-01). Entry into force 15 days after publication. -/
def rjifaEntryIntoForce : Date := rjifaPublication.addDays 15

theorem rjifa_entry_date : rjifaEntryIntoForce = ⟨1989, 11, 9⟩ := by decide +kernel

/-- Destination of fine money. -/
structure FineSplit where
  fazenda : Int
  cofreTribunais : Int
  alfandegas : Int
  generalLaw : Int
  deriving Repr, DecidableEq

/-- Source: DL 376-A/1989 [corpo] art. 61 n.º 1-2 (vigor 2021-02-27). Split of a fine (cents) of which `fromSubstitution`
results from substitution of prison: that part follows the general law; the rest 25 % Fazenda, 25 % Cofre Geral dos
Tribunais, 50 % Alfândegas / Guarda Fiscal (floored; the remainder goes to the 50 % share). -/
def splitFine (fine fromSubstitution : Cents) : FineSplit :=
  let rest := fine - fromSubstitution
  let q := rest / 4
  { fazenda := q, cofreTribunais := q, alfandegas := rest - 2 * q, generalLaw := fromSubstitution }

/-- The split never loses or creates money. -/
theorem splitFine_total (f s : Int) :
    let r := splitFine f s
    r.fazenda + r.cofreTribunais + r.alfandegas + r.generalLaw = f := by
  show (f - s) / 4 + (f - s) / 4 + ((f - s) - 2 * ((f - s) / 4)) + s = f
  omega

/-- Source: DL 376-A/1989 [corpo] art. 62 n.º 1-2 (vigor 1900-01-01). Sale proceeds (cents): to the Fazenda; but when the
fine or coima is unpaid, the proceeds net of the charges are split as in art. 61 up to the unpaid amount, the rest
to the Fazenda. Returns (split of the distributed part, Fazenda residue). -/
def saleProceeds (proceeds charges unpaidFine : Cents) : FineSplit × Cents :=
  if unpaidFine ≤ 0 then (splitFine 0 0, proceeds)
  else
    let net := max 0 (proceeds - charges)
    let dist := min net unpaidFine
    (splitFine dist 0, proceeds - charges - dist)

/-- What is distributed out of the sale never exceeds the unpaid fine. -/
theorem sale_distributed_le_fine (p c u : Int) (hu : 0 < u) :
    let r := (saleProceeds p c u).1
    r.fazenda + r.cofreTribunais + r.alfandegas ≤ u := by
  have h : ¬ u ≤ 0 := by omega
  simp only [saleProceeds, h, if_false, splitFine]
  omega

/-! ## DL 158/2002 (PPR/E) -/

/-- Plan type. -/
inductive Plan
  | ppre | ppr | ppe
  deriving Repr, DecidableEq

/-- Grounds of art. 4 n.º 1. -/
inductive Ground
  | a_retirement | b_longUnemployment | c_incapacity | d_illness | e_age60 | f_education | g_mortgage
  deriving Repr, DecidableEq

/-- Source: DL 158/2002 [corpo] art. 4 n.º 1, 9, 10 (vigor 2013-07-04). Grounds available: all for the PPR/E; PPR without
f); PPE without a) and e). -/
def groundAvailable : Plan → Ground → Bool
  | .ppr, .f_education => false
  | .ppe, .a_retirement => false
  | .ppe, .e_age60 => false
  | _, _ => true

/-- Grounds subject to the five-year rule of n.º 2 in every case. -/
def maturityGround : Ground → Bool
  | .a_retirement | .e_age60 | .f_education | .g_mortgage => true
  | _ => false

/-- A delivery into the plan. -/
structure Delivery where
  date : Date
  amount : Cents
  /-- For b) to d): the person on whom the request is based was already in that situation at the delivery date. -/
  situationAlready : Bool
  deriving Repr

/-- Source: DL 158/2002 [corpo] art. 4 n.º 2, 4 (vigor 2013-07-04); art. 9 n.º 2 (vigor 1900-01-01). A delivery is
reimbursable on `g` when five years have elapsed since its application, if the rule applies: always for a), e), f),
g), and for b) to d) only when the situation already existed at the delivery. Deliveries before `entry` (the entry
into force of DL 158/2002) are free of n.º 2 for a) and e). -/
def deliveryMature (entry today : Date) (g : Ground) (d : Delivery) : Bool :=
  let ruleApplies := maturityGround g || d.situationAlready
  let exemptOld := (g == .a_retirement || g == .e_age60) && decide (d.date < entry)
  !ruleApplies || exemptOld || fiveYearsElapsed d.date today

/-- Source: DL 158/2002 [corpo] art. 4 n.º 3 (vigor 2013-07-04). After five years from the first delivery the whole value
is reimbursable if the deliveries in the first half of the contract's life are at least 35 % of all deliveries. -/
def firstHalfRule (contractStart today : Date) (ds : List Delivery) : Bool :=
  let mid := (contractStart.toDays + today.toDays) / 2
  let total : Int := (ds.map (·.amount)).sum
  let first : Int := ((ds.filter (fun d => decide (d.date.toDays ≤ mid))).map (·.amount)).sum
  let firstDelivery := (ds.map (·.date.toDays)).foldl min today.toDays
  decide (addMonths (Date.ofDays firstDelivery) 60 ≤ today) && !ds.isEmpty && decide (100 * first ≥ 35 * total)

/-- Source: DL 158/2002 [corpo] art. 4 n.º 1-4, 9, 10 (vigor 2013-07-04). Amount of deliveries (cents) reimbursable on
ground `g` (the plan's income follows the deliveries; not modelled). `groundMet` says the situation of `g` holds for
the participant (or a household member for b), c), d), f)). -/
def reimbursable (p : Plan) (g : Ground) (groundMet : Bool) (entry contractStart today : Date)
    (ds : List Delivery) : Cents :=
  if !(groundAvailable p g && groundMet) then 0
  else if firstHalfRule contractStart today ds then (ds.map (·.amount)).sum
  else ((ds.filter (deliveryMature entry today g)).map (·.amount)).sum

/-- Source: DL 158/2002 [corpo] art. 4 n.º 6, 10 (vigor 2013-07-04). For a) and e), when the plan is common property of
the couple, retirement or age 60 of either spouse meets the ground (not for the PPE). -/
def ageOrRetirementMet (p : Plan) (participantMeets spouseMeets commonProperty : Bool) : Bool :=
  participantMeets || (p != .ppe && commonProperty && spouseMeets)

/-- Source: DL 158/2002 [corpo] art. 4 n.º 7 (vigor 2013-07-04). On death: of the participant, the surviving spouse or
heirs may claim the whole value (unless a will or beneficiary clause says otherwise); of the participant's spouse,
when the plan is common property, the deceased's share. Returns the claimable share in milli-percent. -/
def deathShare (participantDied willOrClauseOtherwise spouseDiedCommonProperty : Bool) : Rate :=
  if participantDied then (if willOrClauseOtherwise then 0 else 100000)
  else if spouseDiedCommonProperty then 50000 else 0

/-- The PPE can never be reimbursed on retirement or on reaching 60. -/
theorem ppe_no_age_grounds (gm : Bool) (e s t : Date) (ds : List Delivery) :
    reimbursable .ppe .a_retirement gm e s t ds = 0 ∧ reimbursable .ppe .e_age60 gm e s t ds = 0 := by
  simp [reimbursable, groundAvailable]

/-- For b) to d), a delivery made before the situation arose is reimbursable at once. -/
theorem new_situation_immediate (e t : Date) (d : Delivery) (h : d.situationAlready = false) :
    deliveryMature e t .b_longUnemployment d = true ∧ deliveryMature e t .d_illness d = true := by
  simp [deliveryMature, maturityGround, h]

/-- The 35 % cliff: two deliveries of 34 and 66 give only the matured one; 35 and 65 give everything. -/
theorem first_half_cliff :
    let s : Date := ⟨2010, 1, 1⟩
    let t : Date := ⟨2020, 1, 1⟩
    let early (x : Cents) : Delivery := ⟨⟨2010, 1, 1⟩, x, false⟩
    let late (x : Cents) : Delivery := ⟨⟨2019, 1, 1⟩, x, false⟩
    reimbursable .ppr .e_age60 true ⟨2002, 7, 7⟩ s t [early 34, late 66] = 34 ∧
    reimbursable .ppr .e_age60 true ⟨2002, 7, 7⟩ s t [early 35, late 65] = 100 := by
  decide +kernel

/-- Source: DL 158/2002 [corpo] art. 6 n.º 3 (vigor 2009-07-21). The receiving manager executes the transfer within
10 business days of the request and informs the participant within the 5 following business days. -/
def transferTimely (hol : Date → Bool) (request executed informed : Date) : Bool :=
  withinWorkdays hol request 10 executed && withinWorkdays hol executed 5 informed

/-- Source: DL 158/2002 [corpo] art. 6 n.º 6-7 (vigor 2009-07-21). Transfer fee: forbidden without a capital or return
guarantee; with one, at most 0,5 % of the amount transferred. -/
def transferFeeAllowed (guaranteed : Bool) (fee value : Cents) : Bool :=
  if guaranteed then decide (0 ≤ fee) && decide (fee * 100000 ≤ value * 500) else decide (fee = 0)

/-- Source: DL 158/2002 [corpo] art. 6 n.º 5 (vigor 2009-07-21). After a transfer, money from pre-transfer deliveries is
reimbursable on a), e), f) only if five years have elapsed since the original application dates, whatever the
grounds of the origin plan. -/
def transferredMature (today : Date) (g : Ground) (d : Delivery) : Bool :=
  !(g == .a_retirement || g == .e_age60 || g == .f_education) || fiveYearsElapsed d.date today

/-- Art. 6 n.º 5 is implied by art. 4 n.º 2 for deliveries after the entry into force. -/
theorem transfer_rule_implied (e t : Date) (g : Ground) (d : Delivery) (he : ¬ d.date < e)
    (h : deliveryMature e t g d = true) : transferredMature t g d = true := by
  cases g <;> simp_all [deliveryMature, transferredMature, maturityGround]

/-- Source: DL 158/2002 [corpo] art. 9 n.º 1 (vigor 1900-01-01). Managers adapt their portfolios to the portaria of art.
3 n.º 4 within six months (from its entry into force, a parameter). -/
def portfolioAdaptationDeadline (portariaInForce : Date) : Date := addMonths portariaInForce 6

/-! ## DL 372/2007 [decreto] (SME certification) -/

/-- Source: DL 372/2007 [decreto] art. 6 n.º 4 (vigor 2020-07-01). Values are a good-faith estimate when the firm
started, restarted, merged or split in the current or the previous financial year. -/
def usesEstimate (eventYear : Option Nat) (currentYear : Nat) : Bool :=
  match eventYear with
  | none => false
  | some y => y == currentYear || y + 1 == currentYear

/-- Source: DL 372/2007 [decreto] art. 6 n.º 5, 9 (vigor 2020-07-01). Definitive values are submitted within 30 business
days of the legal deadline for the annual accounting and tax declaration. -/
def definitiveDataTimely (hol : Date → Bool) (declarationDeadline submitted : Date) : Bool :=
  withinWorkdays hol declarationDeadline 30 submitted

/-- Source: DL 372/2007 [decreto] art. 6 n.º 6-7 (vigor 2020-07-01). Consolidated data are used when the firm must
consolidate or be fully consolidated, except for estimate cases of n.º 4. -/
def useConsolidated (mustConsolidate estimateCase : Bool) : Bool := mustConsolidate && !estimateCase

/-- Source: DL 372/2007 [decreto] art. 6 n.º 8 (vigor 2020-07-01). Anticipated status of the new category: thresholds
crossed for the first time on an annual basis, good-faith forecast that the next year is the same, and an unchanged
structure of associated/partner firms (anexo art. 3 n.ºs 2-3). -/
def anticipatedStatusAvailable (firstTimeCrossed forecastSameNextYear structureUnchanged : Bool) : Bool :=
  firstTimeCrossed && forecastSameNextYear && structureUnchanged

/-- Source: DL 372/2007 [decreto] art. 6 n.º 9-10 (vigor 2020-07-01). The anticipated status is kept only if the
definitive data are submitted in time and confirm the declaration; otherwise it is lost retroactively to the date
it was obtained. Returns the date from which the status is void, if lost. -/
def anticipatedStatusLostFrom (hol : Date → Bool) (obtained declarationDeadline : Date) (submitted : Option Date)
    (confirms : Bool) : Option Date :=
  match submitted with
  | some s => if definitiveDataTimely hol declarationDeadline s && confirms then none else some obtained
  | none => some obtained

/-- Source: DL 372/2007 [decreto] art. 7 n.º 1, 5 (vigor 2020-07-01). Outcome of a submitted form: refused at once if
incomplete or not an SME; otherwise certified with effect from the submission date. -/
def certificationEffect (complete isSme : Bool) (submitted : Date) : Option Date :=
  if complete && isSme then some submitted else none

/-- Source: DL 372/2007 [decreto] art. 7 n.º 3-4 (vigor 2020-07-01). A certification resulting from an error may be
corrected within 30 business days of the request; the correction is retroactive. -/
def correctionTimely (hol : Date → Bool) (request correction : Date) : Bool := withinWorkdays hol request 30 correction

/-- Source: DL 372/2007 [decreto] art. 7 n.º 7, 9 (vigor 2020-07-01). Annual renewal is required, except for firms of
art. 6 n.º 4. -/
def renewalRequired (estimateCase : Bool) : Bool := !estimateCase

/-- Source: DL 372/2007 [decreto] art. 8-A n.º 1 (vigor 2020-07-01). The certification expires: a) 30 business days after
the declaration deadline without definitive data; b) on cessation; c) when no longer an SME; d) when estimates are
not confirmed in time. -/
def certificationExpired (hol : Date → Bool) (declarationDeadline today : Date) (dataSubmitted : Bool)
    (ceased noLongerSme estimateNotConfirmed : Bool) : Bool :=
  (!dataSubmitted && decide (workdayDeadline hol declarationDeadline 30 < today)) ||
    ceased || noLongerSme || estimateNotConfirmed

/-- Source: DL 372/2007 [decreto] art. 8-A n.º 2 (vigor 2020-07-01). The certification is void for untrue data that led
to an undue status, or when the status cannot be confirmed for lack of answer. -/
def certificationVoid (untrueDataUndueStatus noAnswerUnconfirmable : Bool) : Bool :=
  untrueDataUndueStatus || noAnswerUnconfirmable

/-- Source: DL 372/2007 [decreto] art. 8-A n.º 3-4 (vigor 2020-07-01). The nullity is notified within 8 business days of
its declaration; a new request for a different status may follow within 30 business days of the notification. -/
def nullityNotificationTimely (hol : Date → Bool) (declared notified : Date) : Bool :=
  withinWorkdays hol declared 8 notified

/-- Source: DL 372/2007 [decreto] art. 8-A n.º 4 (vigor 2020-07-01). New request after nullity: different status, within
30 business days, with documentation in the case of n.º 2 b). -/
def newRequestAdmissible (hol : Date → Bool) (notified request : Date) (differentStatus : Bool)
    (caseNoAnswer documented : Bool) : Bool :=
  withinWorkdays hol notified 30 request && differentStatus && (!caseNoAnswer || documented)

/-- Source: DL 372/2007 [decreto] art. 8-A n.º 7 (vigor 2020-07-01). Errors or omissions not causing nullity suspend the
certification until the corrected data are submitted. -/
def certificationSuspended (void errorsOrOmissions corrected : Bool) : Bool :=
  !void && errorsOrOmissions && !corrected

/-- Source: DL 372/2007 [decreto] art. 13 n.º 1, 3-4 (vigor 2020-07-01). Changes to the data of art. 6 n.º 1 a)-c) are
communicated within 30 business days of the occurrence and take effect from the occurrence. -/
def changeCommunicationTimely (hol : Date → Bool) (occurrence communicated : Date) : Bool :=
  withinWorkdays hol occurrence 30 communicated

/-- Source: DL 372/2007 [decreto] art. 13 n.º 4 (vigor 2020-07-01). Effective date of a communicated change. -/
def changeEffectiveFrom (occurrence _communicated : Date) : Date := occurrence

/-- An estimate case never needs the annual renewal, and never uses consolidated data. -/
theorem estimate_case (mc : Bool) : renewalRequired true = false ∧ useConsolidated mc true = false := by
  cases mc <;> decide

/-! ## DL 372/2007 [anexo] art. 3 and art. 6 -/

/-- Categories of exempt investors (anexo art. 3 n.º 2 second paragraph). -/
inductive Investor
  | ordinary
  | businessAngelOrVC (totalInvestedInFirm : Cents)   -- a)
  | universityOrResearch                              -- b)
  | institutional                                     -- c)
  | localAuthority (budget : Cents) (inhabitants : Nat) -- d)
  deriving Repr

/-- Source: DL 372/2007 [anexo] art. 3 n.º 2 a)-d) (vigor 1900-01-01). Whether the investor is exempt from the 25 %
partnership threshold: business angels up to 1 250 000 EUR in the same firm; universities; institutional investors;
local authorities with an annual budget below 10 million EUR and fewer than 5000 inhabitants. -/
def exemptInvestor : Investor → Bool
  | .ordinary => false
  | .businessAngelOrVC x => decide (x ≤ 125000000)
  | .universityOrResearch => true
  | .institutional => true
  | .localAuthority b n => decide (b < 1000000000) && decide (n < 5000)

/-- A holding relation from an upstream holder in the firm. -/
structure Holding where
  investor : Investor
  /-- Higher of capital and voting share (milli-percent). -/
  stake : Rate
  majorityVotes : Bool
  appointsMajorityBoard : Bool
  dominantInfluenceByContract : Bool
  controlsByAgreement : Bool
  deriving Repr

/-- Relation type. -/
inductive Relation
  | none | partner | associated
  deriving Repr, DecidableEq

/-- Source: DL 372/2007 [anexo] art. 3 n.º 1-3 (vigor 1900-01-01). Classification of a relation: associated on any of the
four control links; otherwise partner at 25 % or more, unless the holder is an exempt investor; otherwise none
(the firm is autonomous with respect to this holder). -/
def classify (h : Holding) : Relation :=
  if h.majorityVotes || h.appointsMajorityBoard || h.dominantInfluenceByContract || h.controlsByAgreement then
    .associated
  else if h.stake ≥ 25000 && !exemptInvestor h.investor then .partner
  else .none

/-- Source: DL 372/2007 [anexo] art. 3 n.º 4 (vigor 1900-01-01). Not an SME when 25 % or more of capital or votes is
controlled by public bodies, alone or jointly, except the exempt investors of n.º 2. -/
def publicControlExcludesSme (publicStake : Rate) (allExempt : Bool) : Bool :=
  decide (publicStake ≥ 25000) && !allExempt

/-- An exempt investor with control is still associated: the exemption only removes the partnership link. -/
theorem exempt_but_controlling (h : Holding) (hm : h.majorityVotes = true) : classify h = .associated := by
  simp [classify, hm]

/-- The business-angel ceiling: 1 250 000 EUR still exempt, one cent more not. -/
theorem business_angel_ceiling :
    exemptInvestor (.businessAngelOrVC 125000000) = true ∧
    exemptInvestor (.businessAngelOrVC 125000001) = false := by decide

/-- Data of a linked firm for aggregation. -/
structure Linked where
  relation : Relation
  stake : Rate
  data : Int
  alreadyConsolidated : Bool
  deriving Repr

/-- Source: DL 372/2007 [anexo] art. 6 n.º 1-2 (vigor 1900-01-01). Aggregated data (headcount, turnover or balance),
scaled by 100000 to stay exact: own data, plus partners proportionally to the higher of capital and voting share,
plus 100 % of associates not already consolidated. An autonomous firm uses only its own data. -/
def aggregatedScaled (own : Int) (ls : List Linked) : Int :=
  own * 100000 +
    (ls.map (fun l =>
      match l.relation with
      | .partner => if l.alreadyConsolidated then 0 else l.data * l.stake
      | .associated => if l.alreadyConsolidated then 0 else l.data * 100000
      | .none => 0)).sum

/-- An autonomous firm (no partners or associates) counts only its own data. -/
theorem autonomous_own_data (own : Int) (ls : List Linked) (h : ∀ l ∈ ls, l.relation = .none) :
    aggregatedScaled own ls = own * 100000 := by
  unfold aggregatedScaled
  induction ls with
  | nil => simp
  | cons l t ih =>
    simp only [List.map_cons, List.sum_cons]
    have hl := h l (by simp)
    have ht : ∀ x ∈ t, x.relation = .none := fun x hx => h x (by simp [hx])
    have := ih ht
    rw [hl]
    simp only
    omega

end Law.Acts.Varios.P1832
