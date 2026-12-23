import Law.Common
import Law.Prazos.Counting

/-!
# Decreto-Lei n.º 56/2018 (amendment of the RGOIC, Lei 16/2015) — batch 001

Contexts: `decreto` art. 10 (transitional) and `anexo2` (the RGOIC as republished) arts. 2, 3, 16, 18, 21, 23, 24, 25,
26, 27, 28, 29, 30, 31, 33, 34.

## Formalized
* decreto art. 10: three months from entry into force to notify the CMVM of management-regulation changes.
* anexo2 art. 2: the definitions that carry a decidable test: cash component of a merger (≤ 10 %), feeder UCIs (≥ 85 %),
  close links (≥ 20 %), control (voting majority with the deductions of d) ii) and iii), plus the other limbs),
  subsidiary (transitive), Member State of origin (first authorisation), cross-border merger, OICVM / OIA split and OIA
  sub-types, single Portuguese branch (n.º 2).
* anexo2 art. 3: medium of disclosure and the 3-day copy to the CMVM.
* anexo2 art. 16: minimum net asset value (EUR 5 000 000 / 1 250 000), exemptions, compartments, six-month regularisation
  and duty to liquidate.
* anexo2 art. 18: terms of open real-estate funds (redemption interval, notice, payment, cancellation, 12-month lock-in,
  n.º 6 relaxation), periodicity of open OICVM/OIAVM, forward pricing, suspension by manager and by the CMVM.
* anexo2 art. 21: the authorisation timeline (15 / 10 / 20 or 40 days, tacit grant).
* anexo2 art. 23: lapse of the authorisation (12 / 6 months, six months of inactivity), extension, renunciation.
* anexo2 art. 24: grounds for revocation.
* anexo2 art. 25: classification of changes to constitutive documents, opposition period (15 days), 40-day delay,
  publication date, liability for non-publication.
* anexo2 art. 26: information to participants (10 business days), fee-free redemption window, redemption-fee changes.
* anexo2 art. 27: procedure for mergers / splits / transformations, competent authority, prohibitions.
* anexo2 art. 28: revaluation of property (six months), right of dissenting participants (five business days).
* anexo2 art. 29: content of the merger application, 10-day request for missing elements, languages.
* anexo2 art. 30: authorisation conditions, 20-day decision, suspension, tacit approval, six-month exemption.
* anexo2 art. 31: CMVM deadlines when it is not the competent authority (15 / 20 days).
* anexo2 art. 33: auditor validation and the five-day report to the CMVM.
* anexo2 art. 34: information to participants of merging OICVM (after authorisation, 30 days before the redemption
  deadline, languages, delivery to new participants).

## Modelling choices
* Day counts are plain naturals ("calendar days" unless stated); the statute does not say whether its day periods are
  working days, and we do not assume the CPA rules. Where the statute says "dias úteis" (arts. 26, 28) the caller supplies
  business-day indices. Month periods use `addMonths` (day clamped to the end of the month).
* Money in cents (`Law.Common`): EUR 5 000 000 = `500_000_000`.
* Facts the statute leaves to judgment (grave or systematic violation, interest of participants, exceptional
  circumstances, "de imediato") are `Bool` inputs.
* Art. 21: periods are counted from numeric day indices; a deficiency notice sent after the 15 days is treated as not sent.
* A notice due some months or years before an act is counted back from the act
  (`Law.Prazos.mesesAntes`): the last day is the corresponding one, or the end of that month.

## Readings
* Art. 16 n.º 1: "a partir dos primeiros 12 / seis meses" is read as: the minimum applies once at least 12 / six months
  of activity have elapsed.
* Art. 16 n.º 5: stated as a sufficient condition ("são considerados cumpridos sempre que ... ultrapasse"); a
  compartmentalised fund is therefore compliant if the sum is strictly above the minimum or one compartment reaches it.
* Art. 21 n.º 4: the 20 / 40 days run from the end of the 15-day period when the CMVM sent no deficiency notice (even if the
  file was complete), otherwise from the receipt of the missing elements (`complete_file_deadline`).
* Art. 25 n.º 2: "40 dias após o decurso daquele prazo ou após a data de notificação" is read two ways: A, the 40 days run
  after whichever event comes first; B, the 40 days run only after the opposition period and an express non-opposition makes
  the change effective at once (`readings_differ`).
* Art. 25 n.º 6 / art. 27 n.º 1: a OIA could be both "de subscrição particular" and "exclusivamente dirigido a investidores
  profissionais"; both limbs then apply and we require all of them (`applicableProcedures`).
* Art. 30 n.º 5: the suspension lasts from the notification until the elements arrive, at most the 10 days of n.º 4.
* Art. 30 n.º 2: the cross-border conditions are exactly a) and b) (n.º 1 is stated for national mergers).
* A window of some months before a date is counted back from that date (`Law.Prazos.mesesAntes`): it
  starts on the corresponding day, or at the end of a shorter month.

## Findings
None.

## Left out
Definitions of institutions (art. 2 alíneas that only name entities or Member States), n.º 5 of art. 27 (any management
entity), n.º 8 and 9 of art. 30 (content and cooperation), n.º 7 of art. 34 (responsibility for translation), art. 25 n.º 5
and 8 (duty to update / instruct with documents; no deadline), art. 28 n.º 4 (CMVM regulation).
-/

namespace Law.Acts.DL_56_2018.P001

open Law
open Law.Prazos (mesesAntes)

/-- Date `n` months later; the day of month is clamped to the length of the target month. -/
def addMonths (t : Date) (n : Nat) : Date :=
  let k := t.y * 12 + (t.m - 1) + n
  let y := k / 12
  let m := k % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

example : addMonths ⟨2018, 11, 30⟩ 3 = ⟨2019, 2, 28⟩ := by decide

/-! ## Decreto art. 10 -/

/-- Source: DL 56/2018 [decreto] art. 10 (vigor 1900-01-01). Last day for the managing entities to notify the CMVM of the
changes to the management regulation: three months from the entry into force of the decree-law. -/
def transitionalNoticeDeadline (entryIntoForce : Date) : Date := addMonths entryIntoForce 3

/-- Source: DL 56/2018 [decreto] art. 10 (vigor 1900-01-01). The notification of the management-regulation changes is on time
if sent no later than the deadline. -/
def transitionalNoticeOnTime (entryIntoForce sent : Date) : Bool :=
  decide (sent ≤ transitionalNoticeDeadline entryIntoForce)

/-! ## Anexo II art. 2 -/

/-- Source: DL 56/2018 [anexo2] art. 2 n.º 1 w) i) (vigor 1900-01-01). A merger may include a cash payment only up to 10 %
of the net asset value of the units attributed to participants (`cash * 100 ≤ 10 * nav`). -/
def cashComponentAllowed (cash nav : Cents) : Bool := decide (0 ≤ cash ∧ cash * 100 ≤ 10 * nav)

/-- Source: DL 56/2018 [anexo2] art. 2 n.º 1 dd) (vigor 1900-01-01). Feeder UCI: at least 85 % of the assets invested in
one master UCI, or in several masters with identical strategies, or otherwise exposed to a master by that proportion. -/
def isFeeder (assets inOneMaster inSeveralMasters otherExposure : Cents) : Bool :=
  decide (0 < assets ∧ (85 * assets ≤ 100 * inOneMaster ∨ 85 * assets ≤ 100 * inSeveralMasters ∨
    85 * assets ≤ 100 * otherExposure))

/-- Source: DL 56/2018 [anexo2] art. 2 n.º 1 hh) (vigor 1900-01-01). Close link: direct or indirect holding of at least
20 % (20 000 milli-percent) of the capital or of the votes, or control, or both durably linked by control to the same third. -/
def closeLink (capitalShare votesShare : Rate) (control commonController : Bool) : Bool :=
  decide (20000 ≤ capitalShare ∨ 20000 ≤ votesShare) || control || commonController

/-- Voting facts for the majority tests of the definition of control. -/
structure VotingFacts where
  /-- all the votes attached to the share capital of the company -/
  totalVotes : Nat
  /-- the participant's votes, already including those equated by d) ii) 1.º (dependent companies, group, persons
  acting on its account) -/
  heldVotes : Nat
  /-- votes of shares held on behalf of others or as security under the conditions of d) ii) 2.º, to be deducted -/
  deductedHeldVotes : Nat
  /-- votes of the stake held by the company itself, a subsidiary or a person acting on their account (d) iii)) -/
  ownVotesOfCompany : Nat
  /-- votes controlled by agreement with other partners (d) i) 4.º) -/
  agreementVotes : Nat

/-- Source: DL 56/2018 [anexo2] art. 2 n.º 1 d) i) 1.º, ii) and iii) (vigor 1900-01-01). Majority of the voting rights:
after deducting what d) ii) 2.º and iii) require, the participant holds more than half of what remains. -/
def votingMajority (v : VotingFacts) : Bool :=
  decide (2 * (v.heldVotes - v.deductedHeldVotes) > v.totalVotes - v.ownVotesOfCompany)

/-- Source: DL 56/2018 [anexo2] art. 2 n.º 1 d) i) 4.º and iii) (vigor 1900-01-01). A partner that by agreement with other
partners alone controls the majority of the votes (same deductions). -/
def agreementMajority (isPartner : Bool) (v : VotingFacts) : Bool :=
  isPartner &&
    decide (2 * (v.heldVotes - v.deductedHeldVotes + v.agreementVotes) > v.totalVotes - v.ownVotesOfCompany)

/-- Source: DL 56/2018 [anexo2] art. 2 n.º 1 d) i) 2.º (vigor 1900-01-01). A partner entitled to appoint or dismiss more than
half of the members of the management or supervisory body. -/
def appointsMajorityOfBodies (isPartner : Bool) (appointable bodyMembers : Nat) : Bool :=
  isPartner && decide (2 * appointable > bodyMembers)

/-- Source: DL 56/2018 [anexo2] art. 2 n.º 1 d) i) (vigor 1900-01-01). Control or domination of a company: any one of the six
limbs (voting majority, power over the bodies, dominant influence by contract or statutes, majority by agreement,
dominant influence in fact, management as a single entity in the case of a legal person). -/
def hasControl (v : VotingFacts) (isPartner : Bool) (appointable bodyMembers : Nat)
    (dominantByContractOrStatutes dominantInfluence managesAsOneEntity : Bool) : Bool :=
  votingMajority v || appointsMajorityOfBodies isPartner appointable bodyMembers || dominantByContractOrStatutes ||
    agreementMajority isPartner v || dominantInfluence || managesAsOneEntity

/-- Source: DL 56/2018 [anexo2] art. 2 n.º 1 t) (vigor 1900-01-01). Subsidiary: `Subsidiary ctrl p s` holds when `s` is
controlled by `p`, or is a subsidiary of a subsidiary of `p`. -/
inductive Subsidiary {α : Type} (ctrl : α → α → Prop) : α → α → Prop
  | direct {p s : α} : ctrl p s → Subsidiary ctrl p s
  | step {p s t : α} : ctrl p s → Subsidiary ctrl s t → Subsidiary ctrl p t

/-- Being a subsidiary is transitive, as the definition of filial states. -/
theorem Subsidiary.trans {α : Type} {ctrl : α → α → Prop} {p s t : α}
    (h₁ : Subsidiary ctrl p s) (h₂ : Subsidiary ctrl s t) : Subsidiary ctrl p t := by
  induction h₁ with
  | direct h => exact .step h h₂
  | step h _ ih => exact .step h (ih h₂)

/-- Source: DL 56/2018 [anexo2] art. 2 n.º 1 r) (vigor 1900-01-01). The earliest authorisation or registration, as a pair
(Member State identifier, date); the first listed wins a tie on the date. -/
def earliestAuthorisation : List (Nat × Date) → Option (Nat × Date)
  | [] => none
  | a :: rest =>
    match earliestAuthorisation rest with
    | none => some a
    | some b => if a.2 ≤ b.2 then some a else some b

/-- Source: DL 56/2018 [anexo2] art. 2 n.º 1 r) (vigor 1900-01-01). Member State of origin of a UCI: the State of the first
authorisation or registration; without any, the State of the registered office or central administration. -/
def originMemberState (authorisations : List (Nat × Date)) (seatOrCentralAdministration : Nat) : Nat :=
  match earliestAuthorisation authorisations with
  | some (s, _) => s
  | none => seatOrCentralAdministration

/-- Source: DL 56/2018 [anexo2] art. 2 n.º 1 y) (vigor 1900-01-01). Cross-border merger of UCITS. `incorporated` are the
States where the incorporated UCITS are authorised, `incorporating` the State of the receiving UCITS and `newVehicle` says
whether it is set up for the merger. i): two of the existing UCITS are in different States; ii): at least two
incorporated UCITS in the same State merge into a new one authorised in another State. -/
def isCrossBorderMerger (incorporated : List Nat) (incorporating : Nat) (newVehicle : Bool) : Bool :=
  let involved := if newVehicle then incorporated else incorporating :: incorporated
  let i := involved.any (fun x => involved.any (fun y => x != y))
  let ii := newVehicle && decide (2 ≤ incorporated.length) &&
    incorporated.all (fun x => x == incorporated.headD incorporating) &&
    (incorporated.headD incorporating != incorporating)
  i || ii

/-- Characteristics deciding between OICVM and OIA. -/
structure UciTraits where
  isOpen : Bool
  /-- exclusive object: collective investment of non-exclusively-professional investors' capital in the securities and
  liquid financial assets allowed, within the limits -/
  exclusiveObjectAndLimits : Bool
  /-- units redeemed or repurchased on request at the UCI's charge (or market price kept close to net asset value) -/
  redeemableOnRequest : Bool

/-- Source: DL 56/2018 [anexo2] art. 2 n.º 1 aa) i) (vigor 1900-01-01). OICVM: an open UCI with the exclusive object and
limits, whose units are redeemed on request. -/
def isOICVM (t : UciTraits) : Bool := t.isOpen && t.exclusiveObjectAndLimits && t.redeemableOnRequest

/-- Source: DL 56/2018 [anexo2] art. 2 n.º 1 aa) ii) (vigor 1900-01-01). OIA: every UCI that is not an OICVM. -/
def isOIA (t : UciTraits) : Bool := !isOICVM t

/-- Object of an OIA. -/
inductive OiaObject | securities | realEstate | durableNonFinancial
  deriving DecidableEq, Repr

/-- Source: DL 56/2018 [anexo2] art. 2 n.º 1 aa) ii) 1.º to 3.º (vigor 1900-01-01). Sub-type name of an OIA: OIAVM (securities,
open or closed), OII (real estate, open or closed), OIAnF (durable non-financial assets, only closed). `none` means the
combination is not one of the three named (durable non-financial and open). -/
def oiaSubtype (obj : OiaObject) (isOpen : Bool) : Option String :=
  match obj with
  | .securities => some "OIAVM"
  | .realEstate => some "OII"
  | .durableNonFinancial => if isOpen then none else some "OIAnF"

/-- Source: DL 56/2018 [anexo2] art. 2 n.º 2 (vigor 1900-01-01). All establishments in Portugal of a Union management entity
count as one single branch. -/
def branchesInPortugal (establishments : Nat) : Nat := if 0 < establishments then 1 else 0

/-! ## Anexo II art. 3 -/

/-- Source: DL 56/2018 [anexo2] art. 3 n.º 1 (vigor 1900-01-01). The information is validly disclosed if the medium is
widely distributed in Portugal, unless another provision fixes otherwise (then that provision, respected, suffices). -/
def disclosureMediumOk (widelyDistributedInPortugal otherProvisionFixesMediumAndRespected : Bool) : Bool :=
  widelyDistributedInPortugal || otherProvisionFixesMediumAndRespected

/-- Source: DL 56/2018 [anexo2] art. 3 n.º 2 (vigor 1900-01-01). If the medium is not the CMVM's disclosure system, a copy is
due to the CMVM within three days after publication, or the shorter period fixed by a specific provision. -/
def copyDeadline (publicationDay : Nat) (stricterPeriod : Option Nat) : Nat :=
  publicationDay + (match stricterPeriod with | none => 3 | some p => min 3 p)

/-- Source: DL 56/2018 [anexo2] art. 3 n.º 2 (vigor 1900-01-01). The copy duty is met: nothing is due if the CMVM system was
used, otherwise the copy must be sent by the deadline. -/
def copyDutyMet (usedCmvmSystem : Bool) (publicationDay : Nat) (stricterPeriod : Option Nat) (sentDay : Option Nat) : Bool :=
  usedCmvmSystem ||
    (match sentDay with
     | none => false
     | some d => decide (d ≤ copyDeadline publicationDay stricterPeriod))

/-! ## Anexo II art. 16 -/

/-- Kinds of UCI relevant to the minimum net asset value. -/
inductive MinKind | oii | oicvm | oiavm | oianf
  deriving DecidableEq, Repr

/-- Source: DL 56/2018 [anexo2] art. 16 n.º 1 (vigor 1900-01-01). Minimum net asset value in cents: EUR 5 000 000 for OII,
EUR 1 250 000 for OICVM, OIAVM and OIAnF. -/
def minNav : MinKind → Cents
  | .oii => 500_000_000
  | _ => 125_000_000

/-- Source: DL 56/2018 [anexo2] art. 16 n.º 1 (vigor 1900-01-01). Months of activity after which the minimum applies: 12 for
OII, six for the others. -/
def minNavFromMonths : MinKind → Nat
  | .oii => 12
  | _ => 6

/-- Source: DL 56/2018 [anexo2] art. 16 n.º 4 (vigor 1900-01-01). The minimum does not apply to OIA of private subscription
or exclusively for professional investors (an OICVM is never exempt). -/
def exemptFromMinNav (k : MinKind) (privateSubscription professionalOnly : Bool) : Bool :=
  decide (k ≠ .oicvm) && (privateSubscription || professionalOnly)

/-- Source: DL 56/2018 [anexo2] art. 16 n.º 1 and 4 (vigor 1900-01-01). The minimum is required once the months of activity
reach the threshold and no exemption applies. -/
def minNavRequired (k : MinKind) (monthsActive : Nat) (exempt : Bool) : Bool :=
  !exempt && decide (minNavFromMonths k ≤ monthsActive)

/-- Source: DL 56/2018 [anexo2] art. 16 n.º 1 and 5 (vigor 1900-01-01). Compliance: an undivided UCI needs its net asset value
at least at the minimum; a UCI divided into compartments is deemed compliant when the sum of the compartments' values
exceeds the minimum (or one compartment reaches it). -/
def navCompliant (k : MinKind) (divided : Bool) (compartmentNavs : List Cents) : Bool :=
  if divided then
    decide (minNav k < compartmentNavs.foldl (· + ·) 0) || compartmentNavs.any (fun c => decide (minNav k ≤ c))
  else decide (minNav k ≤ compartmentNavs.foldl (· + ·) 0)

/-- Source: DL 56/2018 [anexo2] art. 16 n.º 2 (vigor 1900-01-01). The managing entity must tell the CMVM at once when the
required minimum is not met. -/
def mustReportShortfall (k : MinKind) (monthsActive : Nat) (exempt divided : Bool) (navs : List Cents) : Bool :=
  minNavRequired k monthsActive exempt && !navCompliant k divided navs

/-- Source: DL 56/2018 [anexo2] art. 16 n.º 2 (vigor 1900-01-01). End of the regularisation period: six months from the
shortfall, or the later date authorised by the CMVM. -/
def regularisationDeadline (shortfallSince : Date) (cmvmAuthorisedUntil : Option Date) : Date :=
  match cmvmAuthorisedUntil with
  | none => addMonths shortfallSince 6
  | some e => if addMonths shortfallSince 6 ≤ e then e else addMonths shortfallSince 6

/-- Source: DL 56/2018 [anexo2] art. 16 n.º 3 (vigor 1900-01-01). The managing entity must promote the liquidation if the
shortfall persists after the regularisation deadline. -/
def mustLiquidate (shortfallSince : Date) (cmvmAuthorisedUntil : Option Date) (today : Date) (stillShort : Bool) : Bool :=
  stillShort && decide (regularisationDeadline shortfallSince cmvmAuthorisedUntil < today)

/-- The CMVM extension can only lengthen the regularisation period. -/
theorem regularisationDeadline_ge (s : Date) (e : Option Date) :
    addMonths s 6 ≤ regularisationDeadline s e := by
  unfold regularisationDeadline
  cases e with
  | none => exact Nat.le_refl _
  | some e =>
    simp only []
    split
    · assumption
    · exact Nat.le_refl _

/-- Cliff at the OII minimum: exactly EUR 5 000 000 complies, one cent less does not. -/
theorem oii_cliff :
    navCompliant .oii false [500_000_000] = true ∧ navCompliant .oii false [499_999_999] = false := by decide

/-- Exactly at the minimum a divided fund is still compliant through a single compartment, but not when the same total is
split in two compartments: the sum is not strictly above the minimum and neither compartment reaches it (the text of n.º 5
is a sufficient condition and is silent here; n.º 1 for the whole fund would accept it). -/
theorem divided_exact_minimum_two_compartments :
    navCompliant .oii true [250_000_000, 250_000_000] = false ∧ navCompliant .oii false [250_000_000, 250_000_000] = true := by
  decide

/-! ## Anexo II art. 18 -/

/-- Terms of an open real-estate fund (OII) fixed by the constitutive documents. -/
structure OiiOpenTerms where
  /-- date from which the redemption period is counted -/
  anchor : Date
  subscriptionIntervalDays : Nat
  redemptionIntervalMonths : Nat
  redemptionNoticeMonths : Nat
  paymentMonths : Nat
  /-- the documents use the relaxation of n.º 6 for units held by non-professional investors -/
  usesNonProfessionalRelaxation : Bool

/-- Days in `m` months counted from `anchor`. -/
def monthsInDays (anchor : Date) (m : Nat) : Nat := (addMonths anchor m).toDays - anchor.toDays

/-- Source: DL 56/2018 [anexo2] art. 18 n.º 2 and 6 (vigor 1900-01-01). Lower bound, in months, for the redemption interval and
the notice: six, or two for units of non-professional investors when the documents so provide. -/
def lowerMonths (t : OiiOpenTerms) (nonProfessionalUnits : Bool) : Nat :=
  if t.usesNonProfessionalRelaxation && nonProfessionalUnits then 2 else 6

/-- Source: DL 56/2018 [anexo2] art. 18 n.º 2 a) to c) and e), n.º 3 and 6 (vigor 1900-01-01). Terms of an open OII: subscription
interval from one day up to the redemption period; redemption interval and notice between the lower bound and 12 months;
payment within three months unless the CMVM, in exceptional and justified cases, extends it. -/
def oiiTermsOk (t : OiiOpenTerms) (nonProfessionalUnits : Bool) (cmvmExtendsPayment : Bool) : Bool :=
  decide (1 ≤ t.subscriptionIntervalDays) &&
  decide (t.subscriptionIntervalDays ≤ monthsInDays t.anchor t.redemptionIntervalMonths) &&
  decide (lowerMonths t nonProfessionalUnits ≤ t.redemptionIntervalMonths ∧ t.redemptionIntervalMonths ≤ 12) &&
  decide (lowerMonths t nonProfessionalUnits ≤ t.redemptionNoticeMonths ∧ t.redemptionNoticeMonths ≤ 12) &&
  (decide (t.paymentMonths ≤ 3) || cmvmExtendsPayment)

/-- Source: DL 56/2018 [anexo2] art. 18 n.º 2 d) (vigor 1900-01-01); DL 47344/1966 [anexo] art. 279
c) (vigor 1900-01-01), counted back. The investor may cancel a redemption request within 30 days
after the request, provided the cancellation precedes the redemption by the notice period. -/
def cancellationAllowed (request cancellation redemption : Date) (noticeMonths : Nat) : Bool :=
  decide (cancellation ≤ request.addDays 30) &&
  decide (cancellation ≤ mesesAntes redemption noticeMonths)

/-- Six months before a redemption on 28 February, the last day to cancel is 28 August. -/
example : cancellationAllowed ⟨2025, 8, 20⟩ ⟨2025, 8, 31⟩ ⟨2026, 2, 28⟩ 6 = false := by decide

/-- Source: DL 56/2018 [anexo2] art. 18 n.º 4 (vigor 1900-01-01). Units of an open OII may be redeemed only after 12 months from
subscription. -/
def oiiRedemptionAllowed (subscribed redemption : Date) : Bool := decide (addMonths subscribed 12 ≤ redemption)

/-- Kinds of open UCI of n.º 5. -/
inductive OpenKind | oicvm | oiavm
  deriving DecidableEq, Repr

/-- Source: DL 56/2018 [anexo2] art. 18 n.º 5 (vigor 1900-01-01). In open OICVM and OIAVM, subscription and redemption follow the
periodicity of the unit-value disclosure; an OIAVM may instead set intervals of up to six months. -/
def openIntervalOk (k : OpenKind) (anchor : Date) (intervalDays valuationPeriodDays : Nat) : Bool :=
  decide (intervalDays = valuationPeriodDays) ||
    (decide (k = .oiavm) && decide (intervalDays ≤ monthsInDays anchor 6))

/-- Source: DL 56/2018 [anexo2] art. 18 n.º 7 (vigor 1900-01-01). Unit value used for a subscription or redemption: the first
value disclosed strictly after the request (forward pricing); `none` if none yet. -/
def pricingDay (requestDay : Nat) (disclosureDays : List Nat) : Option Nat :=
  (disclosureDays.filter (fun d => requestDay < d)).min?

/-- Source: DL 56/2018 [anexo2] art. 18 n.º 8 and 9 (vigor 1900-01-01). The managing entity may suspend subscriptions or
redemptions only in exceptional circumstances, if participants' interest justifies it, and in accordance with the CMVM
regulation and the documents; the CMVM must be told at once. -/
def managerMaySuspend (exceptional participantsInterest permittedByRegulationAndDocuments : Bool) : Bool :=
  exceptional && participantsInterest && permittedByRegulationAndDocuments

/-- Source: DL 56/2018 [anexo2] art. 18 n.º 10 (vigor 1900-01-01). The CMVM may suspend operations of a UCI established in
Portugal, in the interest of participants or the public interest, in accordance with its regulation. -/
def cmvmMaySuspend (establishedInPortugal participantsInterest publicInterest regulationAllows : Bool) : Bool :=
  establishedInPortugal && (participantsInterest || publicInterest) && regulationAllows

/-! ## Anexo II art. 21 -/

/-- Facts of an authorisation application, with days as indices. -/
structure Application where
  received : Nat
  /-- day on which the CMVM notified the applicants of missing documents, if it did -/
  deficiencyNoticeAt : Option Nat
  /-- longer period (in days) granted by the CMVM to supply the elements, if any -/
  longerSupplyDays : Option Nat
  /-- day on which the applicants supplied the elements -/
  elementsAt : Option Nat
  /-- self-managed corporate UCI (40 days instead of 20) -/
  selfManagedCorporate : Bool
  /-- day on which the CMVM notified its decision -/
  decisionAt : Option Nat

/-- Source: DL 56/2018 [anexo2] art. 21 n.º 1 (vigor 1900-01-01). The CMVM has 15 days from receipt to notify missing documents. -/
def Application.noticeDeadline (a : Application) : Nat := a.received + 15

/-- A deficiency notice counts only if sent within the 15 days. -/
def Application.validNotice (a : Application) : Option Nat :=
  a.deficiencyNoticeAt.filter (fun n => n ≤ a.noticeDeadline)

/-- Source: DL 56/2018 [anexo2] art. 21 n.º 2 (vigor 1900-01-01). Applicants have 10 days from the notice to supply the elements,
or the longer period the CMVM grants. -/
def Application.supplyDeadline (a : Application) (notice : Nat) : Nat :=
  notice + (match a.longerSupplyDays with | none => 10 | some d => max 10 d)

/-- Source: DL 56/2018 [anexo2] art. 21 n.º 3 (vigor 1900-01-01). The application is rejected outright if the requested elements
are not delivered by the deadline (late delivery, or none by `today`). -/
def Application.rejectedOutright (a : Application) (today : Nat) : Bool :=
  match a.validNotice with
  | none => false
  | some n =>
    match a.elementsAt with
    | none => decide (a.supplyDeadline n < today)
    | some e => decide (a.supplyDeadline n < e)

/-- Source: DL 56/2018 [anexo2] art. 21 n.º 4 (vigor 1900-01-01). Day from which the decision period runs: the end of the 15 days
if there was no valid notice, otherwise the day the elements were received (`none` while they are missing). -/
def Application.decisionStart (a : Application) : Option Nat :=
  match a.validNotice with
  | none => some a.noticeDeadline
  | some _ => a.elementsAt

/-- Source: DL 56/2018 [anexo2] art. 21 n.º 4 (vigor 1900-01-01). Length of the decision period: 20 days, or 40 for self-managed
corporate UCIs. -/
def Application.decisionDays (a : Application) : Nat := if a.selfManagedCorporate then 40 else 20

/-- Source: DL 56/2018 [anexo2] art. 21 n.º 4 and 5 (vigor 1900-01-01). Deadline for the CMVM decision; requests for
clarification do not suspend it. -/
def Application.decisionDeadline (a : Application) : Option Nat := a.decisionStart.map (· + a.decisionDays)

/-- Source: DL 56/2018 [anexo2] art. 21 n.º 3 and 6 (vigor 1900-01-01). Authorisation deemed granted: not rejected outright, the
decision deadline has passed by `today`, and no decision was notified within it. -/
def Application.tacitlyGranted (a : Application) (today : Nat) : Bool :=
  !a.rejectedOutright today &&
    (match a.decisionDeadline with
     | none => false
     | some dl =>
       decide (dl < today) &&
         (match a.decisionAt with
          | none => true
          | some d => decide (dl < d)))

/-- Source: DL 56/2018 [anexo2] art. 21 n.º 7 (vigor 1900-01-01). The CMVM may limit the scope of the authorisation (for
instance investment strategies) only for self-managed corporate OIA. -/
def mayLimitScope (selfManagedCorporate isOIA : Bool) : Bool := selfManagedCorporate && isOIA

/-- A file with no deficiency notice gets its decision deadline 15 + 20 (or 40) days after receipt, not 20 after receipt: the
decision clock starts only when the 15-day period has run, even for a complete file. -/
theorem complete_file_deadline (a : Application) (h : a.validNotice = none) :
    a.decisionDeadline = some (a.received + 15 + a.decisionDays) := by
  simp [Application.decisionDeadline, Application.decisionStart, h, Application.noticeDeadline]

/-- With a valid notice and elements supplied within the period granted (no longer period), the decision falls at the latest
15 + 10 + the decision period after receipt. -/
theorem supplied_deadline_bound (a : Application) (n e : Nat) (hn : a.validNotice = some n)
    (he : a.elementsAt = some e) (hlong : a.longerSupplyDays = none) (hin : e ≤ a.supplyDeadline n) :
    ∃ dl, a.decisionDeadline = some dl ∧ dl ≤ a.received + 15 + 10 + a.decisionDays := by
  have hn' : n ≤ a.received + 15 := by
    unfold Application.validNotice at hn
    cases h : a.deficiencyNoticeAt with
    | none => simp [h] at hn
    | some m =>
      simp [h, Option.filter] at hn
      obtain ⟨h2, h1⟩ := hn
      subst h1
      exact h2
  refine ⟨e + a.decisionDays, ?_, ?_⟩
  · simp [Application.decisionDeadline, Application.decisionStart, hn, he]
  · simp [Application.supplyDeadline, hlong] at hin
    omega

/-! ## Anexo II art. 23 -/

/-- Source: DL 56/2018 [anexo2] art. 23 n.º 1 a) and n.º 3 (vigor 1900-01-01). Deadline to start subscription after the
notification of the authorisation: 12 months for open UCIs, six for closed ones, or the later date the CMVM allows. -/
def subscriptionStartDeadline (notified : Date) (isOpen : Bool) (cmvmExtendedTo : Option Date) : Date :=
  let base := addMonths notified (if isOpen then 12 else 6)
  match cmvmExtendedTo with
  | none => base
  | some e => if base ≤ e then e else base

/-- Source: DL 56/2018 [anexo2] art. 23 n.º 1 a) (vigor 1900-01-01). The authorisation lapses if subscription did not start by
the deadline (still not started on `today`, or started after it). -/
def lapsesForNoSubscription (notified : Date) (isOpen : Bool) (cmvmExtendedTo : Option Date)
    (subscriptionStart : Option Date) (today : Date) : Bool :=
  match subscriptionStart with
  | none => decide (subscriptionStartDeadline notified isOpen cmvmExtendedTo < today)
  | some s => decide (subscriptionStartDeadline notified isOpen cmvmExtendedTo < s)

/-- Source: DL 56/2018 [anexo2] art. 23 n.º 1 b) and n.º 3 (vigor 1900-01-01). A self-managed corporate UCI that has ceased
activity for at least six months loses its authorisation (counted from the cessation, plus any CMVM extension). -/
def lapsesForInactivity (selfManagedCorporate : Bool) (ceasedSince : Option Date) (cmvmExtendedTo : Option Date)
    (today : Date) : Bool :=
  selfManagedCorporate &&
    (match ceasedSince with
     | none => false
     | some c =>
       let base := addMonths c 6
       let limit := match cmvmExtendedTo with | none => base | some e => if base ≤ e then e else base
       decide (limit ≤ today))

/-- Source: DL 56/2018 [anexo2] art. 23 n.º 2 (vigor 1900-01-01). The authorisation ends by lapse or by the managing entity's
express renunciation. -/
def authorisationEnded (lapsedSubscription lapsedInactivity expressRenunciation : Bool) : Bool :=
  lapsedSubscription || lapsedInactivity || expressRenunciation

/-- A CMVM extension never shortens the subscription deadline. -/
theorem subscriptionStartDeadline_ge (n : Date) (o : Bool) (e : Option Date) :
    addMonths n (if o then 12 else 6) ≤ subscriptionStartDeadline n o e := by
  unfold subscriptionStartDeadline
  generalize addMonths n (if o then 12 else 6) = b
  cases e with
  | none => exact Nat.le_refl _
  | some e =>
    simp only []
    split
    · assumption
    · exact Nat.le_refl _

/-! ## Anexo II art. 24 -/

/-- Facts for revocation of an authorisation. -/
structure RevocationFacts where
  graveOrSystematicViolation : Bool
  participantsInterestOrMarketDefenceJustifies : Bool
  failsMinimumRequirements : Bool
  obtainedByFalseStatementsOrIrregularMeans : Bool
  conditionsNoLongerMet : Bool
  closedEndedIndefiniteDuration : Bool
  noAdmissionRequestInTime : Bool
  admissionRequestRefused : Bool
  notAdmittedOrSelectedWithin12Months : Bool

/-- Source: DL 56/2018 [anexo2] art. 24 n.º 1 (vigor 1900-01-01). Ground a): grave or systematic violation and the interest of
participants or the defence of the market justifies revocation. -/
def groundA (f : RevocationFacts) : Bool := f.graveOrSystematicViolation && f.participantsInterestOrMarketDefenceJustifies

/-- Source: DL 56/2018 [anexo2] art. 24 n.º 2 (vigor 1900-01-01). Further ground for a closed-ended UCI of indefinite duration:
no admission request in time, refusal of it, or no admission or selection within 12 months. -/
def groundClosedEnded (f : RevocationFacts) : Bool :=
  f.closedEndedIndefiniteDuration &&
    (f.noAdmissionRequestInTime || f.admissionRequestRefused || f.notAdmittedOrSelectedWithin12Months)

/-- Source: DL 56/2018 [anexo2] art. 24 n.º 1 and 2 (vigor 1900-01-01). The CMVM may revoke the authorisation if any ground
exists: a) grave or systematic violation justified by the interest of participants or market defence; b) minimum requirements
not met; c) false statements; d) conditions of authorisation no longer met; or the closed-ended ground of n.º 2. -/
def mayRevoke (f : RevocationFacts) : Bool :=
  groundA f || f.failsMinimumRequirements || f.obtainedByFalseStatementsOrIrregularMeans || f.conditionsNoLongerMet ||
    groundClosedEnded f

/-- A grave violation alone, without the justification of participants' interest or market defence, is no ground. -/
theorem violation_alone_not_ground :
    mayRevoke ⟨true, false, false, false, false, false, false, false, false⟩ = false := by decide

/-! ## Anexo II art. 25 -/

/-- Procedure applicable to a change of the constitutive documents. -/
inductive ChangeRegime
  /-- n.º 2: relevant change: prior communication, opposition, 40 days -/
  | relevantPrior
  /-- n.º 3: mere communication, effective on receipt -/
  | mereCommunication
  /-- n.º 4: prior communication, 15-day opposition, effective after it -/
  | priorNoOpposition
  /-- n.º 6 a): only subsequent communication -/
  | subsequentOnly
  /-- n.º 6 b): communicated, effective on receipt -/
  | effectiveOnReceipt
  deriving DecidableEq, Repr

/-- Source: DL 56/2018 [anexo2] art. 25 n.º 1, 3, 4 and 6 (vigor 1900-01-01). Regime of a change: for UCIs other than self-managed
corporate ones, OIA exclusively for professionals have subsequent communication only and OIA of private subscription
have effect on receipt (n.º 6); otherwise a relevant change (n.º 1) follows n.º 2, a change on the n.º 3 list follows
n.º 3, any other (n.º 4) the prior-communication regime. -/
def changeRegimes (relevant listedInN3 selfManagedCorporate professionalOnlyOIA privateSubscriptionOIA : Bool) :
    List ChangeRegime :=
  let special :=
    (if !selfManagedCorporate && professionalOnlyOIA then [ChangeRegime.subsequentOnly] else []) ++
    (if !selfManagedCorporate && privateSubscriptionOIA then [ChangeRegime.effectiveOnReceipt] else [])
  if special.isEmpty then
    [if relevant then ChangeRegime.relevantPrior else if listedInN3 then ChangeRegime.mereCommunication
      else ChangeRegime.priorNoOpposition]
  else special

/-- Day on which the CMVM opposition period ends or an express non-opposition is notified, whichever is first. -/
def clearanceDay (communication : Nat) (nonOppositionAt : Option Nat) : Nat :=
  match nonOppositionAt with
  | none => communication + 15
  | some x => min x (communication + 15)

/-- Outcome for the effectiveness of a change. -/
inductive Effect
  | onDay (d : Nat)
  | independentOfCommunication
  | blocked
  deriving DecidableEq, Repr

/-- Source: DL 56/2018 [anexo2] art. 25 n.º 2, 3, 4 and 6 (vigor 1900-01-01). Effectiveness of a change (reading A of n.º 2: the 40
days run after whichever of the end of the opposition period or the express non-opposition comes first). Opposition
blocks the prior-communication regimes. -/
def effectiveA (r : ChangeRegime) (communication : Nat) (nonOppositionAt : Option Nat) (opposed : Bool) : Effect :=
  match r with
  | .relevantPrior => if opposed then .blocked else .onDay (clearanceDay communication nonOppositionAt + 40)
  | .mereCommunication => .onDay communication
  | .priorNoOpposition => if opposed then .blocked else .onDay (clearanceDay communication nonOppositionAt)
  | .subsequentOnly => .independentOfCommunication
  | .effectiveOnReceipt => .onDay communication

/-- Source: DL 56/2018 [anexo2] art. 25 n.º 2 (vigor 1900-01-01). Reading B of n.º 2: the 40 days run only after the end of
the opposition period; an express non-opposition makes the change effective on the day it is notified. -/
def effectiveRelevantB (communication : Nat) (nonOppositionAt : Option Nat) (opposed : Bool) : Effect :=
  if opposed then .blocked
  else match nonOppositionAt with
    | none => .onDay (communication + 15 + 40)
    | some x => .onDay (min x (communication + 15 + 40))

/-- Reading A and reading B of n.º 2 differ when the CMVM notifies a non-opposition on day 5: A gives day 45, B day 5. -/
theorem readings_differ :
    effectiveA .relevantPrior 0 (some 5) false = .onDay 45 ∧ effectiveRelevantB 0 (some 5) false = .onDay 5 := by decide

/-- The two readings agree when the CMVM stays silent. -/
theorem readings_agree_when_silent (c : Nat) :
    effectiveA .relevantPrior c none false = effectiveRelevantB c none false := by
  simp [effectiveA, effectiveRelevantB, clearanceDay]

/-- Source: DL 56/2018 [anexo2] art. 25 n.º 7 (vigor 1900-01-01). Day on which the updated version of the documents must be
published: the communication day for communications with immediate or subsequent effect, the end of the opposition period
or the notification of non-opposition for the prior-communication regimes. -/
def publicationDay (r : ChangeRegime) (communication : Nat) (nonOppositionAt : Option Nat) : Nat :=
  match r with
  | .relevantPrior | .priorNoOpposition => clearanceDay communication nonOppositionAt
  | _ => communication

/-- Source: DL 56/2018 [anexo2] art. 25 n.º 7 (vigor 1900-01-01). The managing entity answers for losses of participants or
investors if it did not publish the updated version on the required day or before. -/
def liableForNonPublication (r : ChangeRegime) (communication : Nat) (nonOppositionAt : Option Nat)
    (publishedAt : Option Nat) : Bool :=
  match publishedAt with
  | none => true
  | some p => decide (publicationDay r communication nonOppositionAt < p)

/-- A relevant change is never effective before the plain n.º 4 regime would be, and under reading A is exactly 40 days
later (with the same inputs). -/
theorem relevant_is_40_later (c : Nat) (n : Option Nat) :
    effectiveA .relevantPrior c n false = .onDay (clearanceDay c n + 40) := by
  simp [effectiveA]

/-! ## Anexo II art. 26 -/

/-- Source: DL 56/2018 [anexo2] art. 26 n.º 1 and 4 (vigor 1900-01-01). The managing entity must individually inform participants
within 10 business days after the triggering event (the day index of the event is given in business days); there is no such
duty towards participants of OIA of private subscription or exclusively for professionals. -/
def participantInfoDeadline (eventBusinessDay : Nat) : Nat := eventBusinessDay + 10

/-- Source: DL 56/2018 [anexo2] art. 26 n.º 1 and 4 (vigor 1900-01-01). The duty to inform participants individually exists unless
the UCI is private-subscription or exclusively for professionals. -/
def mustInformParticipants (privateSubscription professionalOnly : Bool) : Bool :=
  !(privateSubscription || professionalOnly)

/-- Source: DL 56/2018 [anexo2] art. 26 n.º 2 and 4 (vigor 1900-01-01). Participants of an open UCI may redeem without the redemption
fee from the day of the communication until the change becomes effective, when the change is a global increase of management
and deposit fees or a significant change of investment or distribution policy (not for private-subscription or
professional-only UCIs). -/
def feeFreeRedemption (openEnded privateSubscription professionalOnly feeIncreaseOrSignificantChange : Bool)
    (communicationDay effectiveDay day : Nat) : Bool :=
  openEnded && mustInformParticipants privateSubscription professionalOnly && feeIncreaseOrSignificantChange &&
    decide (communicationDay ≤ day ∧ day ≤ effectiveDay)

/-- Source: DL 56/2018 [anexo2] art. 26 n.º 3 (vigor 1900-01-01). A higher redemption fee, or worse calculation conditions, applies
only to units subscribed after the changes take effect. -/
def worseRedemptionTermsApply (effectiveDay subscribedDay : Nat) : Bool := decide (effectiveDay < subscribedDay)

/-- A unit subscribed on the very day the change takes effect keeps the old redemption terms. -/
theorem same_day_keeps_old_terms (d : Nat) : worseRedemptionTermsApply d d = false := by
  simp [worseRedemptionTermsApply]

/-! ## Anexo II art. 27 -/

/-- Procedure for a merger, split or transformation. -/
inductive Procedure
  | priorNotice30
  | subsequentNotice15
  | priorAuthorisation
  deriving DecidableEq, Repr

/-- Source: DL 56/2018 [anexo2] art. 27 n.º 1 (vigor 1900-01-01). Procedures required: prior notice 30 days before effect if the
operation involves exclusively OIA of private subscription; subsequent notice within 15 days if exclusively OIA directed
only at professionals; prior CMVM authorisation in the remaining cases. If both limbs apply, both are listed. -/
def applicableProcedures (allPrivateSubscriptionOIA allProfessionalOnlyOIA : Bool) : List Procedure :=
  if allPrivateSubscriptionOIA || allProfessionalOnlyOIA then
    (if allPrivateSubscriptionOIA then [Procedure.priorNotice30] else []) ++
    (if allProfessionalOnlyOIA then [Procedure.subsequentNotice15] else [])
  else [Procedure.priorAuthorisation]

/-- Source: DL 56/2018 [anexo2] art. 27 n.º 1 (vigor 1900-01-01). A procedure is complied with: notice at least 30 days before
the effect; notice at most 15 days after the effect; authorisation obtained before the effect. -/
def procedureComplied (p : Procedure) (noticeDay effectDay : Nat) (authorisedBeforeEffect : Bool) : Bool :=
  match p with
  | .priorNotice30 => decide (noticeDay + 30 ≤ effectDay)
  | .subsequentNotice15 => decide (noticeDay ≤ effectDay + 15)
  | .priorAuthorisation => authorisedBeforeEffect

/-- Source: DL 56/2018 [anexo2] art. 27 n.º 1 (vigor 1900-01-01). All applicable procedures are complied with. -/
def operationRegular (allPrivate allProfessionalOnly : Bool) (noticeDay effectDay : Nat) (authorised : Bool) : Bool :=
  (applicableProcedures allPrivate allProfessionalOnly).all (fun p => procedureComplied p noticeDay effectDay authorised)

/-- When both limbs apply, giving the 30-day prior notice already meets the timing of the subsequent notice, so requiring all
procedures is consistent. -/
theorem prior_notice_meets_subsequent (n e : Nat) (h : procedureComplied .priorNotice30 n e false = true) :
    procedureComplied .subsequentNotice15 n e false = true := by
  simp [procedureComplied] at *
  omega

/-- Source: DL 56/2018 [anexo2] art. 27 n.º 2 (vigor 1900-01-01). The CMVM is the competent authority for national mergers and
for cross-border mergers in which an incorporated UCITS was authorised in Portugal. -/
def cmvmCompetentForMerger (isCrossBorder : Bool) (incorporatedAuthorisedInPortugal : Bool) : Bool :=
  !isCrossBorder || incorporatedAuthorisedInPortugal

/-- Source: DL 56/2018 [anexo2] art. 27 n.º 3 (vigor 1900-01-01). A merger of an OIA authorised in Portugal with a UCI not
authorised in Portugal is not allowed. -/
def oiaMergerPermitted (otherUciAuthorisedInPortugal : Bool) : Bool := otherUciAuthorisedInPortugal

/-- Source: DL 56/2018 [anexo2] art. 27 n.º 4 (vigor 1900-01-01). An OICVM cannot take part in a merger or split that turns it,
in whole or in part, into an OIA, nor transform itself into an OIA. -/
def oicvmOperationPermitted (resultsInOIA : Bool) : Bool := !resultsInOIA

/-! ## Anexo II art. 28 -/

/-- Source: DL 56/2018 [anexo2] art. 28 n.º 2 (vigor 1900-01-01); DL 47344/1966 [anexo] art. 279
c) (vigor 1900-01-01), counted back. Properties of a merging OIA must be revalued before the
merger if the last valuation is more than six months before the date the merger takes effect. -/
def mustRevalueProperty (lastValuation mergerEffect : Date) : Bool :=
  decide (lastValuation < mesesAntes mergerEffect 6)

/-- Effect on 31 August: a valuation of 27 February is too old, and one of the 28th is not. -/
example :
    mustRevalueProperty ⟨2026, 2, 27⟩ ⟨2026, 8, 31⟩ = true ∧
    mustRevalueProperty ⟨2026, 2, 28⟩ ⟨2026, 8, 31⟩ = false := by decide

/-- Source: DL 56/2018 [anexo2] art. 28 n.º 3 (vigor 1900-01-01). A participant of a closed OIA who voted against the merger,
split or transformation may redeem without cost until five business days before the effect (business-day indices). -/
def dissentingRedemptionAllowed (closedOIA votedAgainst : Bool) (requestBusinessDay effectBusinessDay : Nat) : Bool :=
  closedOIA && votedAgainst && decide (requestBusinessDay + 5 ≤ effectBusinessDay)

/-- Source: DL 56/2018 [anexo2] art. 28 n.º 3 (vigor 1900-01-01). The unit value for that redemption is the one of the business
day before the effect. -/
def dissentingRedemptionValueDay (effectBusinessDay : Nat) : Nat := effectBusinessDay - 1

/-! ## Anexo II art. 29 -/

/-- Source: DL 56/2018 [anexo2] art. 29 n.º 1 (vigor 1900-01-01). The application is fully instructed: merger project, updated
prospectus and key information document of the receiving UCITS, depositary declarations, participant information and, for a
merger by constitution of a new UCITS in Portugal, the elements for its constitution. -/
def mergerFileComplete (project prospectusAndKid depositaryDeclarations participantInfo : Bool)
    (newUcitsInPortugal constitutionElements : Bool) : Bool :=
  project && prospectusAndKid && depositaryDeclarations && participantInfo && (!newUcitsInPortugal || constitutionElements)

/-- Source: DL 56/2018 [anexo2] art. 29 n.º 2 (vigor 1900-01-01). If it finds the file badly instructed the CMVM asks for the
missing elements within 10 days from receipt. -/
def missingElementsRequestDeadline (receivedDay : Nat) : Nat := receivedDay + 10

/-- Source: DL 56/2018 [anexo2] art. 29 n.º 4 a) (vigor 1900-01-01). For cross-border mergers the elements are drafted in
Portuguese and, if the other authority does not approve Portuguese, also in English or another language accepted by both. -/
def mergerLanguagesOk (crossBorder otherAuthorityApprovesPortuguese hasPortuguese hasEnglishOrAcceptedLanguage : Bool) : Bool :=
  !crossBorder || (hasPortuguese && (otherAuthorityApprovesPortuguese || hasEnglishOrAcceptedLanguage))

/-! ## Anexo II art. 30 -/

/-- Source: DL 56/2018 [anexo2] art. 30 n.º 1 (vigor 1900-01-01). The CMVM authorises a national merger when all the requirements
of the merger provisions are met. -/
def nationalMergerAuthorised (allRequirementsMet : Bool) : Bool := allRequirementsMet

/-- Source: DL 56/2018 [anexo2] art. 30 n.º 2 (vigor 1900-01-01). A cross-border merger is authorised if the receiving UCITS has
been notified for marketing in every State where the incorporated one is authorised or notified, and the participant
information was judged sufficient by the CMVM, with the same view from the receiving UCITS's home authority or no
contrary communication from it. -/
def crossBorderMergerAuthorised (notifiedInAllStates cmvmJudgesInfoSufficient homeAuthoritySameView noContraryCommunication : Bool) :
    Bool :=
  notifiedInAllStates && cmvmJudgesInfoSufficient && (homeAuthoritySameView || noContraryCommunication)

/-- Source: DL 56/2018 [anexo2] art. 30 n.º 3, 4, 5 and 6 (vigor 1900-01-01). Deadline for the CMVM decision: 20 days from the
complete file, suspended while the applicants cure insufficiencies (at most the 10 days of n.º 4). -/
def mergerDecisionDeadline (completeFileDay suspensionDays : Nat) : Nat := completeFileDay + 20 + min suspensionDays 10

/-- Source: DL 56/2018 [anexo2] art. 30 n.º 6 (vigor 1900-01-01). The merger is deemed approved if the CMVM has not decided by the
deadline. -/
def mergerTacitlyApproved (completeFileDay suspensionDays : Nat) (decisionAt : Option Nat) (today : Nat) : Bool :=
  decide (mergerDecisionDeadline completeFileDay suspensionDays < today) &&
    (match decisionAt with
     | none => true
     | some d => decide (mergerDecisionDeadline completeFileDay suspensionDays < d))

/-- Source: DL 56/2018 [anexo2] art. 30 n.º 7 (vigor 1900-01-01). After a merger by constitution of a new UCITS, the receiving
UCITS authorised in Portugal is exempt from the provisions on its initial constitution for six months from the date of the
authorisation. -/
def exemptFromConstitutionRules (authorisedOn day : Date) : Bool :=
  decide (authorisedOn ≤ day ∧ day < addMonths authorisedOn 6)

/-- The CMVM decision deadline is never more than 30 days after the complete file. -/
theorem mergerDecisionDeadline_le (c s : Nat) : mergerDecisionDeadline c s ≤ c + 30 := by
  unfold mergerDecisionDeadline
  omega

/-! ## Anexo II art. 31 -/

/-- Source: DL 56/2018 [anexo2] art. 31 (vigor 1900-01-01). The article applies to cross-border mergers where the receiving UCITS
is or is set up in Portugal and the CMVM is not the authorising authority. -/
def cmvmCollaborationApplies (crossBorder incorporatingInPortugal cmvmIsAuthorising : Bool) : Bool :=
  crossBorder && incorporatingInPortugal && !cmvmIsAuthorising

/-- Source: DL 56/2018 [anexo2] art. 31 b) (vigor 1900-01-01). The CMVM may ask in writing, within 15 days of receiving the
copies of the full merger information, that the receiving UCITS change the participant information. -/
def changeRequestDeadline (copiesReceivedDay : Nat) : Nat := copiesReceivedDay + 15

/-- Source: DL 56/2018 [anexo2] art. 31 c) (vigor 1900-01-01). The CMVM tells the authorities of the incorporated UCITS's States,
within 20 days from receiving the modified information, whether it finds it sufficient. -/
def sufficiencyReplyDeadline (modifiedCopiesReceivedDay : Nat) : Nat := modifiedCopiesReceivedDay + 20

/-! ## Anexo II art. 33 -/

/-- Source: DL 56/2018 [anexo2] art. 33 n.º 1 (vigor 1900-01-01). The independent auditor's report validates the valuation criteria,
the cash payment per unit (if there is one) and the exchange-ratio method and the effective ratio. -/
def auditorReportComplete (cashPaymentApplies validatesCriteria validatesCash validatesExchangeRatio : Bool) : Bool :=
  validatesCriteria && validatesExchangeRatio && (!cashPaymentApplies || validatesCash)

/-- Source: DL 56/2018 [anexo2] art. 33 n.º 2 b) (vigor 1900-01-01). The report is given to the CMVM within five days after the
merger takes effect. -/
def auditorReportToCmvmDeadline (mergerEffectDay : Nat) : Nat := mergerEffectDay + 5

/-- Source: DL 56/2018 [anexo2] art. 33 n.º 2 a) and 3 (vigor 1900-01-01). The report is free for participants of the UCITS
involved on request; the auditor of any of the UCITS involved counts as independent. -/
def reportFreeToParticipant (isParticipantOfInvolvedUcits requested : Bool) : Bool := isParticipantOfInvolvedUcits && requested

/-- Source: DL 56/2018 [anexo2] art. 33 n.º 3 (vigor 1900-01-01). Independence of the auditor: any auditor of a UCITS involved. -/
def auditorIndependent (isAuditorOfInvolvedUcits : Bool) : Bool := isAuditorOfInvolvedUcits

/-! ## Anexo II art. 34 -/

/-- Source: DL 56/2018 [anexo2] art. 34 n.º 4 and 5 (vigor 1900-01-01). The information is given only after the merger is
authorised, and at least 30 days before the last day to ask for redemption or exchange free of extra charges. -/
def mergerInfoTimingOk (authorisedDay infoDay lastRedemptionDay : Nat) : Bool :=
  decide (authorisedDay ≤ infoDay ∧ infoDay + 30 ≤ lastRedemptionDay)

/-- Source: DL 56/2018 [anexo2] art. 34 n.º 6 (vigor 1900-01-01). With cross-border marketing, the information and the
updated key information document must also be in the official language of each host State or another language its
authority allows. -/
def hostLanguageOk (crossBorderMarketing hasHostOfficialOrAuthorisedLanguage : Bool) : Bool :=
  !crossBorderMarketing || hasHostOfficialOrAuthorisedLanguage

/-- Source: DL 56/2018 [anexo2] art. 34 n.º 9 (vigor 1900-01-01). Between the delivery of the information to participants and the
effective date, the information document and the receiving UCITS's updated key information document must be given to
each new participant and to anyone who asks. -/
def mustDeliverToNewcomer (infoDeliveredDay effectiveDay day : Nat) : Bool :=
  decide (infoDeliveredDay ≤ day ∧ day ≤ effectiveDay)

/-- The earliest day the last redemption date may fall is 30 days after the authorisation: authorisation and the 30-day lead
cannot be shortened by providing the information early. -/
theorem info_lead_after_authorisation (a i l : Nat) (h : mergerInfoTimingOk a i l = true) : a + 30 ≤ l := by
  simp [mergerInfoTimingOk] at h
  omega

end Law.Acts.DL_56_2018.P001
