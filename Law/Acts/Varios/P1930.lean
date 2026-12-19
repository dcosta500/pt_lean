import Law.Common

/-!
# Varios batch 1930: DL 229/1998 (Fundo de Contragarantia Mútuo), DL 360/1999 (DGAIEC), DL 162/1999 (unit prices),
# DL 362/1999 (investment gold VAT regime), DL 204-A/2001, DL 230/2003 (accessory sanctions), DL 308/2003
# (Comissão), DL 229/2005 (special retirement regimes), DL 12/2008 (child-protection measures), DL 247/2009 (nursing
# career), DL 77/2012 (CPL, I. P.)

## Articles formalized
* DL 229/1998 art. 19 (31 March report; 30 days to send after approval; 30 days for the ministers' approval;
  return of resources proportional to the contributions).
* DL 360/1999 arts. 10 (n.º 3 level of the support units; n.º 4 coordinator's category and pay; n.º 5 one-year term
  renewed unless notice ≥ 30 days before its end), 22 (n.º 2 +30 index points capped at the chefe de divisão
  statute; n.º 3 lapse of despachos after 60 days).
* DL 162/1999 [decreto] art. 2 (n.º 2: three-year exemption of street vending from unit-price display).
* DL 362/1999 [anexo] arts. 2 (investment gold: bars and coins), 10 (reverse charge; «IVA - autoliquidação»
  mention), 12 (client register at ≥ 3 000 €; five-year retention).
* DL 204-A/2001 [decreto] art. 70 (15 % subsidy in the Autonomous Regions).
* DL 230/2003 art. 7 (accessory sanctions, ≤ 2 years from the final decision for b)-f)).
* DL 308/2003 arts. 8 (attendance fee: 20 % of index 100 per meeting, non-civil-servants only), 12 (quorum, plurality,
  casting vote).
* DL 229/2005 arts. 3 (retirement at 65 / 60 + guarantee period from 2015-01-01; minimum service for c) and e);
  +15 % service time), 4 (disponibilidade at 60 / 55 + 36 years; no chefia; same pay), 6 (safeguard of conditions met
  by 2005-12-31).
* DL 12/2008 arts. 13 (caps of the economic support as 50 % of the DL 139/2019 art. 30 amount; +15 % additional),
  16 (n.º 5 f)/g) and n.º 6: age 18-65 of the carer with the best-interest override), 21 and 34 (follow-up of in
  rule ≥ 6 months, conditioned on consent).
* DL 247/2009 arts. 7 (specialists ≤ 25 %; manager posts need ≥ 10 nurses; accumulation), 11 (admission),
  12-A (direction functions: 3 years as manager, 3-year commission, renewal file ≥ 60 days before, 30-day appraisal,
  reasoned cessation), 12-B (10 working days of publicity, three-year programme, three-member jury).
* DL 77/2012 art. 8 (≤ 3 personalities, three-year term renewable once, half-yearly meetings, unpaid).

Triaged: DL 305/2009 art. 19 (spent deadline of 2010-12-31).

## Modelling choices and readings
* "No prazo de N dias a contar de X": last day = X + N calendar days (`withinDays`); "até N dias antes de Y":
  at least N calendar days before Y (`atLeastDaysBefore`). Years are added with 29 February clamped (`addYears`).
* Percentages are compared exactly on integers. DL 12/2008 art. 13 amounts are in thousandths of a cent
  (1.2 × IAS = `ias * 1200`), so that every cap is an exact integer.
* DL 139/2019 art. 30 (read from the DB): base support = 1.2 × IAS (n.º 2), +15 % for children «até 6 anos» or with
  disability / chronic illness (n.º 3). «nos n.os 2 e 3» in DL 12/2008 art. 13 n.º 3 is read as the increased amount
  1.2 × 1.15 = 1.38 × IAS. «Até aos 6 anos» is left as a `Bool` input (the text does not settle whether a child of
  6 years and some months is covered).
* DL 360/1999 art. 22 n.º 2: when the base index already exceeds the chefe de divisão ceiling, the head keeps the base
  (no reduction is stated). The ceiling is a parameter (index points).
* DL 362/1999 art. 2: «cunhadas depois do ano de 1800» = mint year > 1800; «não exceda em mais de 80 %» =
  price ≤ 180 % of the gold value; «peso igual ou inferior a 1 g» excluded = weight > 1 g (weights in mg). Whether a
  weight is among the n.º 5 accepted weights is a `Bool` input (the table is missing from the DB).
* DL 229/2005 art. 3: the c) and e) minimum service conditions apply to both mandatory and voluntary retirement;
  the guarantee period of the general regime is a `Bool` input. The +15 % is kept exact (hundredths of a day).
* DL 308/2003 art. 12: «pluralidade de votos» = more votes for than against among those present; the presiding
  member breaks a tie. Index 100 value is a parameter; the fee is exact (10⁻⁵ cent units, as `scaled`).
* DL 247/2009 art. 12-B n.º 1: «durante 10 dias úteis» read as at least 10 working days; working days are counted
  by the caller (holidays are not in this file).
* DL 77/2012 art. 8 n.º 4: «renovável por igual período» = one renewal (two terms at most).
* DL 162/1999: no entry-into-force article in the DB (arts. 1-4 read); the entry date is a parameter.

## Findings
None.

## Notes (not findings)
* DL 360/1999 art. 10 n.º 2 lists «Auditoria interna» twice (a) and i)); n.º 3 lets a) be a direcção de serviços
  and makes i) a núcleo (`dl360Art10_audit_twice`). A drafting slip with no operative conflict for other units.
* DL 360/1999 art. 22 n.º 3: «caducam no prazo de 60 dias, a contar daquela data» has no antecedent date; the trigger
  is a parameter (most likely the entry into force).
* DL 362/1999 art. 10: the acquirer is liable in both cases of n.º 1, but n.º 2 demands the «autoliquidação» mention
  only for raw / semi-finished gold (`dl362Art10_mention_implies_liable`); the renunciation case falls to the general
  CIVA invoicing rules (not read here).
* DL 12/2008 art. 16 n.º 5: f) and g) are «elementos» to be considered «entre outros», not strict requirements, yet
  n.º 6 calls f) a «limite de idade». With completed years, «superior a 18» excludes a carer aged exactly 18.
  Maximum economic support (art. 13 n.os 3-4) stays below the foster-family amount (`dl12Art13_total_below_foster`).
* DL 247/2009 art. 7 n.os 5-6: read literally, accumulation is only allowed among units none of which reaches the
  10-nurse minimum that n.º 5 requires for a manager post (`dl247Art7_accumulation_units_below_minimum`); the sensible
  reading is that n.º 6 lets the units be aggregated.

## Left out
DL 360/1999 art. 10 n.º 1 and art. 22 n.º 1 (organisational lists / creation by despacho); DL 162/1999 art. 2 n.º 1
(revocations); DL 362/1999 art. 2 n.º 2 (numismatic presumption, no computation); DL 12/2008 art. 13 n.os 5-6 and
art. 16 n.os 1-4 (judgment-based orientation); DL 247/2009 art. 7 n.os 1-2 and 4; DL 77/2012 art. 8 n.os 1-2, 5.
-/

namespace Law.Acts.Varios.P1930

open Law

/-! ## Shared helpers -/

/-- `act` is on or before the last day of a period of `n` days counted from `event` (day of `event` not counted). -/
def withinDays (event act : Date) (n : Nat) : Bool := decide (act.toDays ≤ event.toDays + n)

/-- `act` is at least `n` calendar days before `event`. -/
def atLeastDaysBefore (act event : Date) (n : Nat) : Bool := decide (act.toDays + n ≤ event.toDays)

/-- Add `k` calendar years, clamping 29 February. -/
def addYears (t : Date) (k : Nat) : Date := ⟨t.y + k, t.m, min t.d (Date.daysInMonth (t.y + k) t.m)⟩

/-- More votes for than against, the presiding member breaking a tie. -/
def majorityWithCasting (votesFor votesAgainst : Nat) (chairVotesFor : Bool) : Bool :=
  decide (votesFor > votesAgainst) || (decide (votesFor = votesAgainst) && chairVotesFor)

/-! ## DL 229/1998 -/

namespace DL229_1998

/-- Source: DL 229/1998 [corpo] art. 19 n.º 1 (vigor 1900-01-01). Report and accounts of year `year`'s activity are drawn up by 31 March of `year + 1`. -/
def art19ReportTimely (activityYear : Nat) (drawnUp : Date) : Bool :=
  decide (drawnUp ≤ (⟨activityYear + 1, 3, 31⟩ : Date))

/-- Source: DL 229/1998 [corpo] art. 19 n.º 2 (vigor 1900-01-01). Sent to the ministers (with a results proposal, after hearing the conselho geral) within 30 days of their approval. -/
def art19SentTimely (approved sent : Date) (councilHeard withResultsProposal : Bool) : Bool :=
  councilHeard && withResultsProposal && withinDays approved sent 30

/-- Source: DL 229/1998 [corpo] art. 19 n.º 4 (vigor 1900-01-01). Ministerial approval within 30 days of the sending. -/
def art19ApprovalTimely (sent approvedByMinisters : Date) : Bool := withinDays sent approvedByMinisters 30

/-- Source: DL 229/1998 [corpo] art. 19 n.º 3 (vigor 1900-01-01). A return of resources to the participating SGM is in proportion to their contributions: each `(contribution, return)` has `return * Σcontributions = total * contribution`. -/
def art19ReturnProportional (total : Cents) (shares : List (Cents × Cents)) : Bool :=
  let s := (shares.map Prod.fst).foldl (· + ·) 0
  shares.all fun p => p.2 * s == total * p.1

/-- From the management company's approval to the ministers' approval at most 60 days elapse when both deadlines are met. -/
theorem art19_chain_le_60 (a s g : Date) (h1 : withinDays a s 30 = true) (h2 : art19ApprovalTimely s g = true) :
    g.toDays ≤ a.toDays + 60 := by
  simp [art19ApprovalTimely, withinDays] at h1 h2; omega

end DL229_1998

/-! ## DL 360/1999 -/

namespace DL360_1999

/-- Source: DL 360/1999 [corpo] art. 22 n.º 2 (vigor 1900-01-01). Project-team head: +30 index points, up to the chefe de divisão ceiling (never below the base index). -/
def art22n2HeadIndex (baseIndex chefeDivisaoCeiling : Nat) : Nat :=
  max baseIndex (min (baseIndex + 30) chefeDivisaoCeiling)

theorem art22n2_increment_le_30 (b c : Nat) : art22n2HeadIndex b c ≤ b + 30 := by
  simp [art22n2HeadIndex]; omega

theorem art22n2_capped (b c : Nat) (h : b ≤ c) : art22n2HeadIndex b c ≤ c := by
  simp [art22n2HeadIndex]; omega

/-- Source: DL 360/1999 [corpo] art. 22 n.º 3 (vigor 1900-01-01). Despachos creating work/project teams or informal units lapse 60 days after the (unstated) reference date. -/
def art22n3StillInForce (referenceDate today : Date) : Bool := withinDays referenceDate today 60

inductive SupportUnit
  | internalAuditA | humanResources | finance | legal | planning | international | documentation | laboratory
  | internalAuditI | customsStudies
  deriving DecidableEq, Repr

/-- Source: DL 360/1999 [corpo] art. 10 n.º 3 (vigor 2007-04-24). Units a)-h) of n.º 2 may have the level of direcção de serviços. -/
def art10n3MayBeDirectorate : SupportUnit → Bool
  | .internalAuditI | .customsStudies => false
  | _ => true

/-- Source: DL 360/1999 [corpo] art. 10 n.º 3 (vigor 2007-04-24). Unit i) of n.º 2 is a núcleo. -/
def art10n3IsNucleus : SupportUnit → Bool
  | .internalAuditI => true
  | _ => false

/-- Both «Auditoria interna» entries: one may be a direcção de serviços, the other is a núcleo. -/
theorem dl360Art10_audit_twice :
    art10n3MayBeDirectorate .internalAuditA = true ∧ art10n3IsNucleus .internalAuditI = true := by decide

/-- Source: DL 360/1999 [corpo] art. 10 n.º 4 (vigor 2007-04-24). Núcleo coordinator: técnico superior aduaneiro of at least reverificador assessor, paid as an art. 22 n.º 2 head. -/
def art10n4CoordinatorEligible (tecnicoSuperiorAduaneiro atLeastReverificadorAssessor : Bool) : Bool :=
  tecnicoSuperiorAduaneiro && atLeastReverificadorAssessor

/-- Source: DL 360/1999 [corpo] art. 10 n.º 4 (vigor 2007-04-24). Coordinator's index under art. 22 n.º 2. -/
def art10n4CoordinatorIndex (baseIndex chefeDivisaoCeiling : Nat) : Nat :=
  art22n2HeadIndex baseIndex chefeDivisaoCeiling

/-- Source: DL 360/1999 [corpo] art. 10 n.º 5 (vigor 2007-04-24). One-year term renewed automatically unless the coordinator or the director-general expressly refuses ≥ 30 days before its end. -/
def art10n5Renews (termEnd : Date) (nonRenewalNotice : Option Date) : Bool :=
  match nonRenewalNotice with
  | none => true
  | some n => !(atLeastDaysBefore n termEnd 30)

/-- Source: DL 360/1999 [corpo] art. 10 n.º 5 (vigor 2007-04-24). End of a one-year term. -/
def art10n5TermEnd (start : Date) : Date := addYears start 1

/-- A refusal given 29 days before the end comes too late: the term renews. -/
theorem art10n5_late_notice_renews (e n : Date) (h : n.toDays + 29 = e.toDays) :
    art10n5Renews e (some n) = true := by
  simp [art10n5Renews, atLeastDaysBefore]; omega

end DL360_1999

/-! ## DL 162/1999 -/

namespace DL162_1999

/-- Source: DL 162/1999 [decreto] art. 2 n.º 2 (vigor 1900-01-01). Street vending is exempt from unit-price display during the three years from the act's entry into force (parameter). -/
def art2n2Exempt (entryIntoForce today : Date) (streetVending : Bool) : Bool :=
  streetVending && decide (entryIntoForce ≤ today) && decide (today < addYears entryIntoForce 3)

end DL162_1999

/-! ## DL 362/1999 -/

namespace DL362_1999

structure GoldBar where
  fineness : Nat          -- thousandths
  weightMg : Nat
  acceptedWeight : Bool   -- among the n.º 5 weights (table missing from the DB)
  deriving Repr

/-- Source: DL 362/1999 [anexo] art. 2 n.º 1 a) (vigor 1900-01-01). Investment gold bar or plate: accepted weight, fineness ≥ 995 ‰, more than 1 g. -/
def art2BarIsInvestment (b : GoldBar) : Bool :=
  b.acceptedWeight && decide (b.fineness ≥ 995) && decide (b.weightMg > 1000)

structure GoldCoin where
  fineness : Nat
  mintYear : Nat
  legalTenderNowOrPast : Bool
  usualPrice : Cents
  goldValue : Cents       -- free-market value of the gold contained
  deriving Repr

/-- Source: DL 362/1999 [anexo] art. 2 n.º 1 b) (vigor 1900-01-01). Coin requirements i)-iv), cumulative. -/
def art2CoinMeetsB (c : GoldCoin) : Bool :=
  decide (c.fineness ≥ 900) && decide (c.mintYear > 1800) && c.legalTenderNowOrPast &&
    decide (c.usualPrice * 100 ≤ 180 * c.goldValue)

/-- Source: DL 362/1999 [anexo] art. 2 n.º 3 (vigor 1900-01-01). Coins on the Commission's annual list are deemed to meet b) for that year; n.º 4: unlisted coins meeting b) qualify too. -/
def art2CoinIsInvestment (c : GoldCoin) (onCommissionListThisYear : Bool) : Bool :=
  onCommissionListThisYear || art2CoinMeetsB c

/-- A bar of exactly 1 g is never investment gold, whatever its fineness. -/
theorem art2_one_gram_bar_excluded (f : Nat) (a : Bool) :
    art2BarIsInvestment ⟨f, 1000, a⟩ = false := by
  simp [art2BarIsInvestment]

/-- Source: DL 362/1999 [anexo] art. 10 n.º 1 (vigor 2013-01-01). The acquirer pays the VAT (reverse charge) for investment gold with waived exemption or raw / semi-finished gold ≥ 325 ‰, when it is an art. 2 n.º 1 a) CIVA taxable person with (partial) deduction right. -/
def art10AcquirerLiable (investmentGoldWaived rawOrSemiFinished : Bool) (fineness : Nat)
    (acquirerTaxablePerson deductionRight : Bool) : Bool :=
  (investmentGoldWaived || (rawOrSemiFinished && decide (fineness ≥ 325))) && acquirerTaxablePerson && deductionRight

/-- Source: DL 362/1999 [anexo] art. 10 n.º 2 (vigor 2013-01-01). Invoices for raw / semi-finished gold ≥ 325 ‰ to such an acquirer carry «IVA - autoliquidação». -/
def art10n2MentionRequired (rawOrSemiFinished : Bool) (fineness : Nat) (acquirerTaxablePerson deductionRight : Bool) :
    Bool :=
  rawOrSemiFinished && decide (fineness ≥ 325) && acquirerTaxablePerson && deductionRight

theorem dl362Art10_mention_implies_liable (w r : Bool) (f : Nat) (t d : Bool)
    (h : art10n2MentionRequired r f t d = true) : art10AcquirerLiable w r f t d = true := by
  cases w <;> cases r <;> cases t <;> cases d <;> simp_all [art10n2MentionRequired, art10AcquirerLiable]

/-- Source: DL 362/1999 [anexo] art. 12 n.º 1 (vigor 2013-01-01). The client must be identified in the register when the operation reaches 3 000 € (n.º 2: as soon as the amount, unknown at the start, reaches it), whether or not art. 10 applies. -/
def art12MustIdentify (amountSoFar : Cents) : Bool := decide (amountSoFar ≥ 300000)

/-- Source: DL 362/1999 [anexo] art. 12 n.º 4 (vigor 2013-01-01). Identification evidence is kept for five years after the end of the operations. -/
def art12RetainUntil (operationsEnd : Date) : Date := addYears operationsEnd 5

theorem art12_threshold_inclusive : art12MustIdentify 300000 = true ∧ art12MustIdentify 299999 = false := by decide

end DL362_1999

/-! ## DL 204-A/2001 -/

namespace DL204A_2001

/-- Source: DL 204-A/2001 [decreto] art. 70 (vigor 1900-01-01). Monthly subsidy of 15 % of the salary for staff serving in the Azores or Madeira (exact, 10⁻⁵ cent units). -/
def art70Subsidy (servesInAutonomousRegion : Bool) (salary : Cents) : Int :=
  if servesInAutonomousRegion then scaled salary 15000 else 0

end DL204A_2001

/-! ## DL 230/2003 -/

namespace DL230_2003

inductive AccessorySanction
  | lossOfObjects | professionBan | benefitPrivation | fairBan | closure | licenceSuspension
  deriving DecidableEq, Repr

/-- Source: DL 230/2003 [decreto] art. 7 n.º 1 (vigor 1900-01-01). Accessory sanctions only together with a coima, where gravity and culpability justify it. -/
def art7Applicable (coimaImposed gravityAndCulpabilityJustify : Bool) : Bool :=
  coimaImposed && gravityAndCulpabilityJustify

/-- Source: DL 230/2003 [decreto] art. 7 n.º 2 (vigor 1900-01-01). Sanctions b)-f) last at most two years from the final decision. -/
def art7DurationOk (s : AccessorySanction) (durationMonths : Nat) : Bool :=
  s == .lossOfObjects || decide (durationMonths ≤ 24)

/-- Source: DL 230/2003 [decreto] art. 7 n.º 2 (vigor 1900-01-01). Latest end of a b)-f) sanction (none for loss of objects). -/
def art7LatestEnd (s : AccessorySanction) (finalDecision : Date) : Option Date :=
  if s == .lossOfObjects then none else some (addYears finalDecision 2)

end DL230_2003

/-! ## DL 308/2003 -/

namespace DL308_2003

/-- Source: DL 308/2003 [corpo] art. 8 n.º 1 (vigor 2007-05-29). Attendance fees: 20 % of index 100 per meeting actually attended, only for members who are not civil servants (10⁻⁵ cent units). -/
def art8Fees (civilServant : Bool) (meetingsAttended : Nat) (index100 : Cents) : Int :=
  if civilServant then 0 else meetingsAttended * scaled index100 20000

/-- Source: DL 308/2003 [corpo] art. 12 n.º 1 (vigor 1900-01-01). Quorum: a majority of members in office present, including the president or the vice-president. -/
def art12Quorum (inOffice present : Nat) (presidentOrVicePresent : Bool) : Bool :=
  decide (2 * present > inOffice) && presidentOrVicePresent

/-- Source: DL 308/2003 [corpo] art. 12 n.os 2-3 (vigor 1900-01-01). Plurality of the votes of those present; one vote each; casting vote of the presiding member. -/
def art12Passes (inOffice present votesFor votesAgainst : Nat) (presidentOrVicePresent chairFor : Bool) : Bool :=
  art12Quorum inOffice present presidentOrVicePresent && decide (votesFor + votesAgainst ≤ present) &&
    majorityWithCasting votesFor votesAgainst chairFor

/-- Without the president and the vice-president nothing can be decided, however many members attend. -/
theorem art12_needs_president (n p f a : Nat) (c : Bool) : art12Passes n p f a false c = false := by
  simp [art12Passes, art12Quorum]

end DL308_2003

/-! ## DL 229/2005 -/

namespace DL229_2005

inductive Career
  | sefInvestigation | forestGuard | sirp | prisonGuard | igaeInspection
  deriving DecidableEq, Repr

/-- Source: DL 229/2005 [decreto] art. 3 n.º 1 (vigor 1900-01-01). Minimum years of service in the body: 8 for SIRP (c), 5 effective years in inspection careers for IGAE (e), none otherwise. -/
def art3MinService : Career → Nat
  | .sirp => 8
  | .igaeInspection => 5
  | _ => 0

/-- Source: DL 229/2005 [decreto] art. 3 n.º 1 (vigor 1900-01-01). From 2015-01-01: mandatory retirement at 65. -/
def art3MandatoryRetirement (today : Date) (c : Career) (yearsInBody age : Nat) : Bool :=
  decide ((⟨2015, 1, 1⟩ : Date) ≤ today) && decide (yearsInBody ≥ art3MinService c) && decide (age ≥ 65)

/-- Source: DL 229/2005 [decreto] art. 3 n.º 1 (vigor 1900-01-01). From 2015-01-01: voluntary retirement at 60 with the general-regime guarantee period. -/
def art3VoluntaryRetirement (today : Date) (c : Career) (yearsInBody age : Nat) (guaranteePeriod : Bool) : Bool :=
  decide ((⟨2015, 1, 1⟩ : Date) ≤ today) && decide (yearsInBody ≥ art3MinService c) && decide (age ≥ 60) &&
    guaranteePeriod

/-- Source: DL 229/2005 [decreto] art. 3 n.º 2 (vigor 1900-01-01). Service in those careers counts with a 15 % increase (result in hundredths of a day). -/
def art3CountedServiceHundredths (daysInCareer : Nat) : Nat := daysInCareer * 115

/-- Source: DL 229/2005 [decreto] art. 4 n.º 1 a) (vigor 1900-01-01). SEF / prison guard: mandatory disponibilidade at 60, unless in a director commission (which may then be completed). -/
def art4MandatoryDisponibilidade (age : Nat) (inDirectorCommission : Bool) : Bool :=
  decide (age ≥ 60) && !inDirectorCommission

/-- Source: DL 229/2005 [decreto] art. 4 n.º 1 b) (vigor 1900-01-01). Voluntary disponibilidade with ≥ 55 years of age and ≥ 36 of service. -/
def art4VoluntaryDisponibilidade (age yearsOfService : Nat) : Bool :=
  decide (age ≥ 55) && decide (yearsOfService ≥ 36)

/-- Source: DL 229/2005 [decreto] art. 4 n.os 2 and 4 (vigor 1900-01-01). In disponibilidade: no chefia, same pay as in active service. -/
def art4MayHoldChefia (inDisponibilidade : Bool) : Bool := !inDisponibilidade

/-- Source: DL 229/2005 [decreto] art. 4 n.º 4 (vigor 1900-01-01). Pay in disponibilidade equals the active pay. -/
def art4Pay (activePay : Cents) : Cents := activePay

/-- Source: DL 229/2005 [decreto] art. 6 n.º 1 (vigor 1900-01-01). CGA subscribers who met the old conditions by 2005-12-31 may use the old regime whenever they apply. -/
def art6OldRegimeAvailable (conditionsMetOn : Option Date) : Bool :=
  match conditionsMetOn with
  | none => false
  | some d => decide (d ≤ (⟨2005, 12, 31⟩ : Date))

/-- Source: DL 229/2005 [decreto] art. 6 n.º 2 (vigor 1900-01-01). The revoked time increases still apply to service up to 2005-12-31. -/
def art6OldIncreaseApplies (serviceDay : Date) : Bool := decide (serviceDay ≤ (⟨2005, 12, 31⟩ : Date))

/-- SEF / prison staff reach voluntary disponibilidade (55) five years before voluntary retirement (60). -/
theorem art4_disponibilidade_before_retirement (t : Date) (c : Career) (g : Bool) (n : Nat) :
    art4VoluntaryDisponibilidade 55 36 = true ∧ art3VoluntaryRetirement t c n 55 g = false := by
  simp [art4VoluntaryDisponibilidade, art3VoluntaryRetirement]

end DL229_2005

/-! ## DL 12/2008 -/

namespace DL12_2008

/-- Source: DL 139/2019 [corpo] art. 30 n.º 2 (vigor 1900-01-01). Foster-care support per child = 1.2 × IAS (thousandths of a cent). -/
def dl139Art30Base (ias : Cents) : Int := ias * 1200

/-- Source: DL 139/2019 [corpo] art. 30 n.º 3 (vigor 1900-01-01). +15 % for children up to 6 or with disability / chronic illness: 1.38 × IAS (thousandths of a cent). -/
def dl139Art30Increased (ias : Cents) : Int := ias * 1380

theorem dl139_increase_is_15pct (ias : Cents) : 100 * dl139Art30Increased ias = 115 * dl139Art30Base ias := by
  simp only [dl139Art30Increased, dl139Art30Base]; omega

/-- Source: DL 12/2008 [corpo] art. 13 n.os 2-3 (vigor 2019-12-01). Cap of the economic support: 50 % of the base amount, or of the increased amount for young / disabled / chronically ill children. -/
def art13Cap (upToSixOrSpecialNeeds : Bool) (ias : Cents) : Int :=
  if upToSixOrSpecialNeeds then dl139Art30Increased ias / 2 else dl139Art30Base ias / 2

/-- Source: DL 12/2008 [corpo] art. 13 n.º 4 (vigor 2019-12-01). Additional support of 15 % of the base amount, on request of parents / relative / suitable person in special need. -/
def art13Additional (requestedByEligiblePerson specialNeed : Bool) (ias : Cents) : Int :=
  if requestedByEligiblePerson && specialNeed then dl139Art30Base ias * 15 / 100 else 0

/-- Source: DL 12/2008 [corpo] art. 13 n.os 2-4 (vigor 2019-12-01). An awarded amount (thousandths of a cent) respects the cap plus any additional support. -/
def art13AmountOk (upToSixOrSpecialNeeds requested specialNeed : Bool) (ias : Cents) (amount : Int) : Bool :=
  decide (amount ≤ art13Cap upToSixOrSpecialNeeds ias + art13Additional requested specialNeed ias)

/-- Even with the higher cap and the additional 15 %, the economic support (0.87 × IAS) stays below the foster-family base (1.2 × IAS). -/
theorem dl12Art13_total_below_foster (y r s : Bool) (ias : Cents) (h : 0 < ias) :
    art13Cap y ias + art13Additional r s ias < dl139Art30Base ias := by
  unfold Cents at *
  simp only [art13Cap, art13Additional, dl139Art30Increased, dl139Art30Base]
  cases y <;> cases r <;> cases s <;> simp <;> omega

/-- Source: DL 12/2008 [corpo] art. 16 n.os 5 f) and 6 (vigor 1900-01-01). Carer aged over 18 and under 65 when the child is entrusted; the 65 limit may be exceeded in the child's best interest. -/
def art16fAgeOk (ageAtPlacement : Nat) (bestInterestOverride : Bool) : Bool :=
  decide (ageAtPlacement > 18) && (decide (ageAtPlacement < 65) || bestInterestOverride)

/-- Source: DL 12/2008 [corpo] art. 16 n.º 5 g) (vigor 1900-01-01). No final conviction for crimes against life, physical integrity, personal freedom or sexual freedom. -/
def art16gOk (convictedOfListedCrime : Bool) : Bool := !convictedOfListedCrime

/-- The override never helps a carer aged 18 or less. -/
theorem art16f_override_only_upper (a : Nat) (h : a ≤ 18) : art16fAgeOk a true = false := by
  simp [art16fAgeOk]; omega

/-- Source: DL 12/2008 [corpo] art. 21 n.º 2 (vigor 1900-01-01). Follow-up after the measure ends: with the parents' and child's consent, in rule ≥ 6 months (a justified deviation is a `Bool`). -/
def art21FollowUpOk (consentObtained : Bool) (months : Nat) (justifiedDeviation : Bool) : Bool :=
  !consentObtained || decide (months ≥ 6) || justifiedDeviation

/-- Source: DL 12/2008 [corpo] art. 34 n.º 2 (vigor 1900-01-01). Same follow-up rule for autonomy-of-life measures, consent being the young person's. -/
def art34FollowUpOk (youngPersonConsents : Bool) (months : Nat) (justifiedDeviation : Bool) : Bool :=
  art21FollowUpOk youngPersonConsents months justifiedDeviation

end DL12_2008

/-! ## DL 247/2009 -/

namespace DL247_2009

/-- Source: DL 247/2009 [corpo] art. 7 n.º 3 (vigor 2019-06-01). Specialist posts ≤ 25 % of the nurses the service needs, save exceptional safety needs. -/
def art7n3SpecialistCapOk (specialistPosts nursesNeeded : Nat) (exceptionalSafetyNeed : Bool) : Bool :=
  exceptionalSafetyNeed || decide (100 * specialistPosts ≤ 25 * nursesNeeded)

/-- Source: DL 247/2009 [corpo] art. 7 n.º 5 (vigor 2019-06-01). A manager post requires a unit or service with at least 10 nurses. -/
def art7n5ManagerPostAllowed (nursesInUnit : Nat) : Bool := decide (nursesInUnit ≥ 10)

/-- Source: DL 247/2009 [corpo] art. 7 n.º 6 (vigor 2019-06-01). A manager may accumulate two or more units that individually do not reach the minimum. -/
def art7n6MayAccumulate (units : List Nat) : Bool :=
  decide (units.length ≥ 2) && units.all (fun n => decide (n < 10))

theorem dl247Art7_accumulation_units_below_minimum (units : List Nat) (h : art7n6MayAccumulate units = true) :
    units.all (fun n => !art7n5ManagerPostAllowed n) = true := by
  simp [art7n6MayAccumulate, art7n5ManagerPostAllowed] at *
  intro n hn; have := h.2 n hn; omega

/-- Source: DL 247/2009 [corpo] art. 11 n.os 1-2 (vigor 2019-06-01). Admission as enfermeiro: definitive professional card from the Ordem. -/
def art11NurseAdmissible (definitiveCard : Bool) : Bool := definitiveCard

/-- Source: DL 247/2009 [corpo] art. 11 n.º 3 (vigor 2019-06-01). Admission as specialist: nurse with ≥ 4 years of practice and the required specialist title. -/
def art11SpecialistAdmissible (isNurse : Bool) (yearsPractice : Nat) (requiredTitle : Bool) : Bool :=
  isNurse && decide (yearsPractice ≥ 4) && requiredTitle

/-- Source: DL 247/2009 [corpo] art. 11 n.º 4 (vigor 2019-06-01). Admission as manager: specialist with 3 years in the specialty of the unit (management training only preferential). -/
def art11ManagerAdmissible (isSpecialist : Bool) (yearsInSpecialty : Nat) : Bool :=
  isSpecialist && decide (yearsInSpecialty ≥ 3)

/-- Source: DL 247/2009 [corpo] art. 12-A n.º 1 (vigor 2019-06-01). Direction functions: managers with ≥ 3 years in that category, after a competition. -/
def art12AEligible (isManager : Bool) (yearsAsManager : Nat) : Bool := isManager && decide (yearsAsManager ≥ 3)

/-- Source: DL 247/2009 [corpo] art. 12-A n.º 2 (vigor 2019-06-01). Three-year commission, renewable for equal periods. -/
def art12ATermEnd (start : Date) : Date := addYears start 3

/-- Source: DL 247/2009 [corpo] art. 12-A n.º 3 (vigor 2019-06-01). Renewal requires the action programme and performance report up to 60 days before the end. -/
def art12ARenewalFileTimely (submitted termEnd : Date) : Bool := atLeastDaysBefore submitted termEnd 60

/-- Source: DL 247/2009 [corpo] art. 12-A n.º 3 (vigor 2019-06-01). The top management body appraises them within 30 days. -/
def art12AAppraisalTimely (submitted appraised : Date) : Bool := withinDays submitted appraised 30

/-- Source: DL 247/2009 [corpo] art. 12-A n.º 4 (vigor 2019-06-01). Cessation by the management body: reasoned, on lack of capacity or need for a new orientation. -/
def art12ACessationValid (reasoned lackOfCapacity newOrientationNeeded : Bool) : Bool :=
  reasoned && (lackOfCapacity || newOrientationNeeded)

/-- With timely file and timely appraisal, the appraisal is known at least 30 days before the commission ends. -/
theorem art12A_appraisal_before_end (s a e : Date) (h1 : art12ARenewalFileTimely s e = true)
    (h2 : art12AAppraisalTimely s a = true) : a.toDays + 30 ≤ e.toDays := by
  simp [art12ARenewalFileTimely, art12AAppraisalTimely, atLeastDaysBefore, withinDays] at h1 h2; omega

/-- Source: DL 247/2009 [corpo] art. 12-B n.os 1 and 3 (vigor 2019-06-01). Publicity on the BEP and the service's website for 10 working days, preceded by a notice in a national newspaper and the DR 2nd series. -/
def art12BPublicityOk (onBEP onWebsite priorNotices publicInterviews : Bool) (workingDays : Nat) : Bool :=
  onBEP && onWebsite && priorNotices && publicInterviews && decide (workingDays ≥ 10)

/-- Source: DL 247/2009 [corpo] art. 12-B n.º 2 (vigor 2019-06-01). Applications include a three-year action programme. -/
def art12BApplicationOk (programmeYears : Nat) : Bool := programmeYears == 3

/-- Source: DL 247/2009 [corpo] art. 12-B n.º 4 (vigor 2019-06-01). Jury: the nursing director / clinical board nurse (or designee) presiding, one director from the same staff map and one from another service. -/
def art12BJuryOk (presidentQualified internalDirector externalDirector : Bool) (members : Nat) : Bool :=
  presidentQualified && internalDirector && externalDirector && members == 3

end DL247_2009

/-! ## DL 77/2012 -/

namespace DL77_2012

/-- Source: DL 77/2012 [corpo] art. 8 n.º 3 (vigor 2026-01-26). At most three personalities of recognised merit. -/
def art8PersonalitiesOk (n : Nat) : Bool := decide (n ≤ 3)

/-- Source: DL 77/2012 [corpo] art. 8 n.º 4 (vigor 2026-01-26). Three-year term, renewable once. -/
def art8MayBeReappointed (termsServed : Nat) : Bool := decide (termsServed < 2)

/-- Source: DL 77/2012 [corpo] art. 8 n.º 4 (vigor 2026-01-26). End of a personality's term. -/
def art8TermEnd (appointed : Date) : Date := addYears appointed 3

/-- Source: DL 77/2012 [corpo] art. 8 n.os 6-7 (vigor 2026-01-26). Meets every semester; participation unpaid. -/
def art8SemesterCompliant (meetingsInSemester : Nat) : Bool := decide (meetingsInSemester ≥ 1)

/-- Source: DL 77/2012 [corpo] art. 8 n.º 6 (vigor 2026-01-26). No remuneration for participation. -/
def art8Remuneration : Cents := 0

end DL77_2012

end Law.Acts.Varios.P1930
