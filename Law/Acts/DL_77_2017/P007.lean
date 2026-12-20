import Law.Common
import Law.Societario.CSC

/-!
# DL 77/2017 (SIMFE — sociedades de investimento mobiliário para fomento da economia), batch 007

## Articles formalized
* [corpo] 2: form requirements (SA, nominative shares, capital ≥ 125 000 €, seat and effective administration in
  Portugal, "SIMFE" in the firm), the admission-to-trading deadline (1 year after constitution, + 6 months if the
  CMVM extends on a reasoned request), and the n.ºs 8–9 openness of shareholding (public/private, municipalities).
* [corpo] 3: the ≥ 50 % eligible-investment floor and the two eligibility criteria a) / b).
* [corpo] 4: the closed list of assets (n.º 1 a)–d), n.º 2 a)), with the 50 % look-through of n.º 1 c).
* [corpo] 5: 30 % single-company/group cap (not in the first year), 30 % borrowing cap, 20 % equity floor at all
  times, and the real-estate prohibition with its three exceptions.
* [corpo] 6: the modes of constitution, the public-subscription adaptations (incomplete subscription conditions
  f) i)–iv), no deferred entries), conversion of an existing SA (CSC amendment majority + conforming amendment),
  the start of effects (first tax period starting after registration) and the n.º 5 carve-out of pre-conversion
  reserves.
* [corpo] 7: prior CMVM registration, the 15-day decision period and tacit refusal, the mandatory refusal grounds,
  the ≤ 10-day prior hearing, cancellation grounds (24 months without starting, ≥ 6 months' cessation, ...), their
  extension, lapse on extinction, 15-day notice of changes.
* [corpo] 10: distribution of at least 30 % of the annual result.
* [corpo] 11: minimum duration of 10 years, extendable by "idêntico período".

## Modelling choices and readings
* Money in cents, rates in milli-percent (`Law.Common`). Percent caps are checked by exact cross-multiplication.
* Judgment facts (reasoned request, "necessários", idoneidade, gravity of a violation, CMVM grant of an extension)
  are `Bool` inputs.
* Day periods (art. 7 n.ºs 4, 7, 11) are counted as calendar days with `Date.addDays`; the act does not say how to
  count them (the general administrative counting rules were not read and are not applied). Month/year periods
  (art. 2 n.º 4, art. 7 n.º 8 c)) use `addMonths`, which clamps to the last day of a shorter month (a modelling
  choice, not in the text).
* Art. 3 n.º 2: the SME / Mid Cap / Small Mid Cap qualifications are inputs (they come from other instruments).
* Art. 5 n.º 1 vs art. 3 n.º 1: art. 3 measures "investimento", art. 5 "ativos". `single_group_cannot_carry_floor`
  assumes both are measured on the same base.
* Art. 6 n.º 3: "maioria exigida para a alteração do contrato de sociedade" is the SA qualified majority of CSC
  arts. 383 n.º 2 / 386 n.ºs 3–4 (read in this session), reused from `Law.Societario.CSC.saQualified`.
* Art. 6 n.º 4: the tax-period start dates are an input list; "período de tributação que se inicie após a data do
  registo" is read strictly (a period starting on the registration day does not count).
* Art. 10 n.º 1: for a loss (result ≤ 0) the required distribution is 0.
* Art. 11: "prorrogável ... por idêntico período" is read either as an extension equal to the initial duration
  (reading A) or equal to 10 years (reading B); they differ exactly when the initial duration exceeds 10 years
  (`duration_extension_readings_differ`).

## Findings
* Art. 4 n.º 2 vs art. 5 n.º 6 (real estate acquired by enforcing a guarantee or by dação em
  cumprimento; depends on the reading): art. 4 n.º 2 says that, besides the n.º 1 assets, the SIMFE
  «só pode adquirir» the fixed assets «necessários à prossecução da sua atividade», which does not
  cover foreclosed property; art. 5 n.º 6 expressly allows it («salvo ... os adquiridos em resultado
  da execução de garantias ... ou quando sejam objeto de dação em cumprimento»).
  `real_estate_articles_conflict`, `real_estate_readings_differ`: read cumulatively, the two art. 5
  n.º 6 exceptions have no effect; with art. 5 n.º 6 as the special rule for real estate, the more
  natural reading, there is no conflict, and what is left is that art. 4 n.º 2 does not except it.

## Notes (not findings)
* Art. 3 n.º 2: an SME whose only admitted securities are bonds is eligible under neither a) (it is an issuer of
  admitted securities) nor b) (no shares admitted): `bond_listed_sme_ineligible`. Possibly intended.
* Art. 6 n.º 5 excludes pre-conversion reserves from art. 10 n.º 1, which already applies only to the annual
  result; the carve-out is a clarification (`min_distribution_ignores_reserves`).
* Art. 7: tacit refusal (n.º 5) runs on the 15-day clock regardless of grounds and of the n.º 7 hearing; a hearing
  notified late in the 15 days can be overtaken by tacit refusal unless the hearing is read as a request for
  complementary information that restarts the clock (`hearing_overtaken_by_tacit_refusal`).
* Art. 2 n.º 7, art. 3 n.º 2 c), art. 4 n.º 2 b), art. 5 n.ºs 4–5 are revoked in the DB text.

## Left out
* Art. 6 n.º 2 a)–e), h) (no inalienability, no promoter advantages, no constituent assembly, registration steps,
  no annulment for lack of approval): procedural, no decidable quantity beyond what is modelled. Art. 7 n.ºs 2, 3,
  12 (list of documents; no guarantee; no duplicate documents): kept as the `complete` input of the refusal rule.
-/

namespace Law.Acts.DL_77_2017.P007

open Law

/-! ## Art. 2 — form -/

/-- Source: DL 77/2017 [corpo] art. 2 n.º 3 (vigor 2021-09-01). Minimum share capital, 125 000 € in cents. -/
def minCapital : Cents := 12500000

structure Form where
  isSA : Bool
  allSharesNominative : Bool
  capital : Cents
  seatInPortugal : Bool
  effectiveAdminInPortugal : Bool
  firmHasSIMFE : Bool

/-- Source: DL 77/2017 [corpo] art. 2 n.ºs 2, 3, 5, 6 (vigor 2021-09-01). The SIMFE form requirements: SA with
capital wholly in nominative shares, capital ≥ 125 000 €, seat and effective administration in Portugal, "SIMFE"
in the firm. -/
def formOk (f : Form) : Prop :=
  f.isSA = true ∧ f.allSharesNominative = true ∧ minCapital ≤ f.capital ∧
  f.seatInPortugal = true ∧ f.effectiveAdminInPortugal = true ∧ f.firmHasSIMFE = true

/-- Add calendar months, clamping the day to the target month's length (modelling choice). -/
def addMonths (t : Date) (k : Nat) : Date :=
  let mm := t.m - 1 + k
  let y := t.y + mm / 12
  let m := mm % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-- Source: DL 77/2017 [corpo] art. 2 n.º 4 (vigor 2021-09-01). Deadline for admission of the shares to trading:
one year after constitution, plus six months if the CMVM extends it on a reasoned request. -/
def admissionDeadline (constitution : Date) (cmvmExtended : Bool) : Date :=
  addMonths constitution (if cmvmExtended then 12 + 6 else 12)

/-- Source: DL 77/2017 [corpo] art. 2 n.º 4 (vigor 2021-09-01). Admission is compliant when it is on a regulated
market or MTF located or operating in Portugal and happens by the (possibly extended) deadline; the extension
needs a reasoned request and a CMVM grant. -/
def admissionOk (constitution admission : Date) (venueInPortugal reasonedRequest cmvmGrants : Bool) : Prop :=
  venueInPortugal = true ∧ admission ≤ admissionDeadline constitution (reasonedRequest && cmvmGrants)

inductive Holder | publicEntity | privateEntity | municipality
  deriving DecidableEq

/-- Source: DL 77/2017 [corpo] art. 2 n.ºs 8–9 (vigor 2021-09-01). Any public or private entity (alone or in
co-ownership) may hold SIMFE shares; a municipality may do so even if the SIMFE does not invest only in companies
seated in that municipality. -/
def holderAllowed (_h : Holder) (_coOwned : Bool) (_investsOnlyLocally : Bool) : Bool := true

/-- The n.º 3 floor is two and a half times the CSC art. 276 n.º 5 SA minimum (read as euros, `saMinCapitalE`). -/
theorem minCapital_vs_csc : 2 * minCapital = 5 * Law.Societario.CSC.saMinCapitalE := by decide

example : admissionDeadline ⟨2024, 2, 29⟩ false = ⟨2025, 2, 28⟩ := by decide
example : admissionDeadline ⟨2024, 3, 15⟩ true = ⟨2025, 9, 15⟩ := by decide

/-! ## Art. 3 — eligible companies -/

/-- 100 000 000 € in cents. -/
def capThreshold : Cents := 10000000000

structure Company where
  isSME : Bool
  isMidOrSmallMidCap : Bool
  hasSecuritiesAdmitted : Bool
  sharesAdmitted : Bool
  avgMarketCapLastYear : Cents

/-- Shares admitted implies securities admitted. -/
def Company.WF (c : Company) : Prop := c.sharesAdmitted = true → c.hasSecuritiesAdmitted = true

/-- Source: DL 77/2017 [corpo] art. 3 n.º 2 a) (vigor 2021-09-01). SME (Rec. 2003/361/CE) or Mid Cap / Small Mid
Cap (DL 81/2017) that is not an issuer of securities admitted to trading. -/
def eligibleA (c : Company) : Bool := (c.isSME || c.isMidOrSmallMidCap) && !c.hasSecuritiesAdmitted

/-- Source: DL 77/2017 [corpo] art. 3 n.º 2 b) (vigor 2021-09-01). Issuer of shares admitted to trading with an
average market capitalisation in the last calendar year below 100 000 000 €. -/
def eligibleB (c : Company) : Bool := c.sharesAdmitted && decide (c.avgMarketCapLastYear < capThreshold)

/-- Source: DL 77/2017 [corpo] art. 3 n.º 2 (vigor 2021-09-01). Eligible if one of the criteria holds. -/
def eligible (c : Company) : Bool := eligibleA c || eligibleB c

/-- Source: DL 77/2017 [corpo] art. 3 n.º 1 (vigor 2021-09-01). At least 50 % of the investment in eligible
companies. -/
def eligibleFloorOk (eligibleInvestment totalInvestment : Cents) : Prop :=
  totalInvestment ≤ 2 * eligibleInvestment

/-- The two criteria never overlap (a) needs no admitted securities, b) needs admitted shares). -/
theorem eligible_criteria_disjoint (c : Company) (w : c.WF) : ¬ (eligibleA c = true ∧ eligibleB c = true) := by
  cases c with
  | mk s m h sa cap =>
    unfold Company.WF at w; unfold eligibleA eligibleB
    cases h <;> cases sa <;> simp_all

/-- Gap: an SME whose only admitted securities are not shares (e.g. bonds) is not eligible. -/
theorem bond_listed_sme_ineligible (c : Company) (hs : c.hasSecuritiesAdmitted = true)
    (hn : c.sharesAdmitted = false) : eligible c = false := by
  unfold eligible eligibleA eligibleB; simp [hs, hn]

/-- Criterion b) does not require SME status: any listed company under the cap qualifies. -/
example : eligible ⟨false, false, true, true, 9999999999⟩ = true := by decide

/-! ## Art. 4 and art. 5 n.º 6 — admissible assets -/

inductive RealEstatePurpose | ownInstallation | guaranteeEnforcement | dationInPayment | investment
  deriving DecidableEq

inductive Asset
  | equityEligible
  | debtEligible
  /-- units of an OIC / venture-capital fund whose constitutive documents commit this share (milli-%) to
  eligible companies -/
  | fundUnits (committedEligible : Rate)
  /-- credit to a company in which the SIMFE participates or proposes to participate (flag) -/
  | credit (participatesOrProposes : Bool)
  /-- tangible or intangible fixed asset, flag = necessary to the SIMFE's activity -/
  | fixedAsset (necessary : Bool)
  | realEstate (p : RealEstatePurpose)
  | other
  deriving DecidableEq

/-- Source: DL 77/2017 [corpo] art. 4 n.ºs 1–2 (vigor 2021-09-01). Closed list of what a SIMFE may hold/acquire:
equity and debt of eligible companies, fund units committing ≥ 50 % to eligible companies, credits to companies
it participates (or proposes to participate) in, and fixed assets necessary to its activity. Real estate counts
only as a necessary fixed asset (own installation). -/
def art4Permitted : Asset → Bool
  | .equityEligible => true
  | .debtEligible => true
  | .fundUnits r => decide (50000 ≤ r)
  | .credit p => p
  | .fixedAsset nec => nec
  | .realEstate .ownInstallation => true
  | .realEstate _ => false
  | .other => false

/-- Source: DL 77/2017 [corpo] art. 5 n.º 6 (vigor 2021-09-01). Real estate may not be acquired on own account
except for its own installation, by enforcing guarantees of its credits, or by dação em cumprimento. -/
def art5RealEstateAllowed : RealEstatePurpose → Bool
  | .investment => false
  | _ => true

/-- Reading A: both articles apply cumulatively. -/
def acquisitionOkA : Asset → Bool
  | .realEstate p => art4Permitted (.realEstate p) && art5RealEstateAllowed p
  | a => art4Permitted a

/-- Reading B: art. 5 n.º 6 governs real estate as the special rule. -/
def acquisitionOkB : Asset → Bool
  | .realEstate p => art5RealEstateAllowed p
  | a => art4Permitted a

/-- Finding (depends on the reading): art. 5 n.º 6 allows foreclosed real estate, art. 4 n.º 2,
taken alone, does not. With art. 5 n.º 6 as the special rule there is no conflict. -/
theorem real_estate_articles_conflict (p : RealEstatePurpose)
    (hp : p = .guaranteeEnforcement ∨ p = .dationInPayment) :
    art5RealEstateAllowed p = true ∧ art4Permitted (.realEstate p) = false := by
  rcases hp with rfl | rfl <;> decide

/-- The two readings differ exactly on the two art. 5 n.º 6 exceptions after the first. -/
theorem real_estate_readings_differ (a : Asset) :
    acquisitionOkA a ≠ acquisitionOkB a ↔
      (a = .realEstate .guaranteeEnforcement ∨ a = .realEstate .dationInPayment) := by
  cases a with
  | realEstate p => cases p <;> decide
  | _ => simp [acquisitionOkA, acquisitionOkB]

/-! ## Art. 5 — limits -/

structure Portfolio where
  totalAssets : Cents
  /-- largest exposure (assets + credits) to a single eligible company or eligible group -/
  maxGroupExposure : Cents
  borrowings : Cents
  equityEligible : Cents
  /-- first year of selection of eligible-company assets -/
  firstYear : Bool

/-- Source: DL 77/2017 [corpo] art. 5 n.ºs 1–3 (vigor 2021-09-01). Outside the first year, ≤ 30 % of assets in one
eligible company/group; borrowings ≤ 30 % of assets; equity of eligible companies ≥ 20 % of assets at all times. -/
def limitsOk (p : Portfolio) : Prop :=
  (p.firstYear = true ∨ 10 * p.maxGroupExposure ≤ 3 * p.totalAssets) ∧
  10 * p.borrowings ≤ 3 * p.totalAssets ∧
  p.totalAssets ≤ 5 * p.equityEligible

/-- Outside the first year, the art. 3 n.º 1 floor cannot be met through a single company or group (same base). -/
theorem single_group_cannot_carry_floor (T E : Cents) (hT : 0 < T) (hcap : 10 * E ≤ 3 * T) :
    ¬ eligibleFloorOk E T := by
  unfold eligibleFloorOk; unfold Cents at *; omega

/-- The 20 % equity floor applies in the first year too: concentration alone is exempted. -/
theorem first_year_still_needs_equity (p : Portfolio) (h : limitsOk p) : p.totalAssets ≤ 5 * p.equityEligible :=
  h.2.2

/-! ## Art. 6 — constitution -/

inductive Mode | originalPrivate | originalPublic | supervening
  deriving DecidableEq

structure Subscription where
  publicOffered : Nat
  publicSubscribed : Nat
  promoterOffered : Nat
  promoterSubscribed : Nat
  subscribedCapital : Cents
  mentionedInOfferDocs : Bool

/-- Source: DL 77/2017 [corpo] art. 6 n.º 2 f) (vigor 2017-07-01). Incomplete public subscription does not prevent
constitution if ≥ 3/4 of the public shares, all promoter shares and the minimum capital (art. 2 n.º 3) are
subscribed and the offer documents mention these facts. -/
def incompleteSubscriptionOk (s : Subscription) : Prop :=
  3 * s.publicOffered ≤ 4 * s.publicSubscribed ∧
  s.promoterOffered ≤ s.promoterSubscribed ∧
  minCapital ≤ s.subscribedCapital ∧
  s.mentionedInOfferDocs = true

/-- Source: DL 77/2017 [corpo] art. 6 n.º 2 g) (vigor 2017-07-01). No deferral of contributions. -/
def entriesOk (deferred : Cents) : Prop := deferred = 0

/-- Three quarters subscribed is not enough if the subscribed capital is below 125 000 €. -/
example : ¬ incompleteSubscriptionOk ⟨100, 75, 10, 10, 12499999, true⟩ := by
  unfold incompleteSubscriptionOk minCapital; decide

/-- Source: DL 77/2017 [corpo] art. 6 n.º 3 (vigor 2017-07-01). An existing SA becomes a SIMFE only with a general
meeting resolution passed by the majority for amending the articles (CSC 383 n.º 2 / 386 n.ºs 3–4) and the
subsequent conforming amendment. -/
def conversionOk (secondCall : Bool) (capital present yes no : Int) (conformingAmendment : Bool) : Prop :=
  Law.Societario.CSC.saQualified secondCall capital present yes no ∧ conformingAmendment = true

/-- Source: DL 77/2017 [corpo] art. 6 n.º 4 (vigor 2017-07-01). The conversion takes effect on the first day of the
first tax period that starts after the registration date (strictly). -/
def conversionEffect (periodStarts : List Date) (registration : Date) : Option Date :=
  periodStarts.find? (fun s => decide (registration < s))

/-- Cliff: with calendar-year tax periods, registering on 31 Dec takes effect the next day; registering on 1 Jan
waits a full year. -/
theorem conversion_effect_cliff :
    conversionEffect [⟨2025, 1, 1⟩, ⟨2026, 1, 1⟩] ⟨2024, 12, 31⟩ = some ⟨2025, 1, 1⟩ ∧
    conversionEffect [⟨2025, 1, 1⟩, ⟨2026, 1, 1⟩] ⟨2025, 1, 1⟩ = some ⟨2026, 1, 1⟩ := by decide

/-! ## Art. 10 — distribution, with art. 6 n.º 5 -/

/-- Source: DL 77/2017 [corpo] art. 10 n.º 1 (vigor 1900-01-01). Minimum distribution: 30 % of the annual result
(0 for a loss), in units of 10⁻⁵ cent. -/
def minDistribution (annualResult : Cents) : Int :=
  if annualResult ≤ 0 then 0 else scaled annualResult 30000

/-- Source: DL 77/2017 [corpo] art. 10 n.º 1 (vigor 1900-01-01). Compliance of the amount distributed (cents). -/
def distributionOk (annualResult distributed : Cents) : Prop :=
  minDistribution annualResult ≤ distributed * 100000

/-- Source: DL 77/2017 [corpo] art. 6 n.º 5 (vigor 2017-07-01). For a converted SA, pre-conversion reserves and
retained earnings are outside the distribution duty: the base is the annual result only. -/
def minDistributionConverted (annualResult _preConversionReserves : Cents) : Int :=
  minDistribution annualResult

theorem min_distribution_ignores_reserves (r a b : Cents) :
    minDistributionConverted r a = minDistributionConverted r b := rfl

theorem minDistribution_mono (r s : Cents) (h : r ≤ s) : minDistribution r ≤ minDistribution s := by
  unfold minDistribution scaled; unfold Cents at *
  split <;> split <;> omega

/-! ## Art. 7 — CMVM registration -/

/-- Source: DL 77/2017 [corpo] art. 7 n.º 4 (vigor 1900-01-01). Decision deadline: 15 days from receipt of the
request or, if CMVM asked for complementary information, from receipt of that information. -/
def decisionDeadline (receipt : Date) (complementaryInfo : Option Date) : Date :=
  Date.addDays (complementaryInfo.getD receipt) 15

/-- Source: DL 77/2017 [corpo] art. 7 n.º 5 (vigor 1900-01-01). Tacit refusal: no notification by the deadline. -/
def tacitRefusal (receipt : Date) (complementaryInfo notified : Option Date) (today : Date) : Prop :=
  decisionDeadline receipt complementaryInfo < today ∧
  notified.all (fun n => decide (decisionDeadline receipt complementaryInfo < n)) = true

/-- Source: DL 77/2017 [corpo] art. 7 n.º 6 (vigor 1900-01-01). Mandatory refusal grounds. -/
def refusalGround (complete falseDeclarations idoneous : Bool) : Bool :=
  !complete || falseDeclarations || !idoneous

/-- Source: DL 77/2017 [corpo] art. 7 n.ºs 6–7 (vigor 1900-01-01). An express refusal requires a ground and a prior
notice giving the applicants at most 10 days to remedy / comment, after that period has run. -/
def expressRefusalOk (complete falseDeclarations idoneous : Bool) (notice : Option (Date × Nat))
    (today : Date) : Prop :=
  refusalGround complete falseDeclarations idoneous = true ∧
  match notice with
  | none => False
  | some (d, k) => k ≤ 10 ∧ Date.addDays d k ≤ today

theorem no_express_refusal_without_hearing (c f i : Bool) (t : Date) : ¬ expressRefusalOk c f i none t := by
  simp [expressRefusalOk]

/-- A hearing notified on day 10 with the full 10 days ends after the 15-day deadline: if it does not restart the
clock, tacit refusal comes first. -/
theorem hearing_overtaken_by_tacit_refusal :
    decisionDeadline ⟨2025, 3, 3⟩ none < Date.addDays (Date.addDays ⟨2025, 3, 3⟩ 10) 10 ∧
    tacitRefusal ⟨2025, 3, 3⟩ none none (Date.addDays ⟨2025, 3, 3⟩ 16) := by
  unfold tacitRefusal; decide

structure CancellationFacts where
  unremediedObstacle : Bool
  irregularlyObtained : Bool
  /-- date the SIMFE received the communication granting registration -/
  grantReceived : Date
  /-- start of activity, if any -/
  started : Option Date
  /-- months of extension granted by CMVM on a reasoned request (n.º 9 a)) -/
  extensionMonths : Nat
  /-- consecutive months of cessation of activity -/
  cessationMonths : Nat
  objectMismatch : Bool
  /-- serious or systematic violation, justified by shareholders' interest or market protection -/
  seriousViolation : Bool

/-- Source: DL 77/2017 [corpo] art. 7 n.ºs 8–9 (vigor 1900-01-01). Grounds for cancellation of the registration:
unremedied obstacles, irregular obtention, no start of activity within 24 months of the grant (as extended),
cessation for at least 6 months (as extended), object/activity mismatch, serious or systematic violation; or a
reasoned request of the SIMFE. -/
def cancellationGround (c : CancellationFacts) (today : Date) (simfeRequests : Bool) : Prop :=
  c.unremediedObstacle = true ∨ c.irregularlyObtained = true ∨
  (match c.started with
   | none => addMonths c.grantReceived (24 + c.extensionMonths) < today
   | some s => addMonths c.grantReceived (24 + c.extensionMonths) < s) ∨
  6 + c.extensionMonths ≤ c.cessationMonths ∨ c.objectMismatch = true ∨ c.seriousViolation = true ∨
  simfeRequests = true

/-- Source: DL 77/2017 [corpo] art. 7 n.º 10 (vigor 1900-01-01). The registration lapses on the SIMFE's
extinction. -/
def registrationLapsed (extinct : Bool) : Bool := extinct

/-- Source: DL 77/2017 [corpo] art. 7 n.ºs 1, 11 (vigor 1900-01-01). Activity needs prior registration; changes to
the registered elements must be notified within 15 days. -/
def changeNoticeTimely (change notice : Date) : Prop := notice ≤ Date.addDays change 15

/-- Source: DL 77/2017 [corpo] art. 7 n.º 1 (vigor 1900-01-01). Start of activity requires prior registration. -/
def mayStartActivity (registered : Bool) : Bool := registered

/-! ## Art. 11 — duration -/

/-- Source: DL 77/2017 [corpo] art. 11 (vigor 1900-01-01). Minimum duration 10 years. -/
def durationOk (years : Nat) : Prop := 10 ≤ years

/-- Source: DL 77/2017 [corpo] art. 11 (vigor 1900-01-01). Duration after `k` extensions, reading A (each equal to
the initial duration). -/
def durationAfterA (initial k : Nat) : Nat := initial * (k + 1)

/-- Source: DL 77/2017 [corpo] art. 11 (vigor 1900-01-01). Reading B (each extension is 10 years). -/
def durationAfterB (initial k : Nat) : Nat := initial + 10 * k

theorem duration_extension_readings_differ (initial k : Nat) (hk : 0 < k) (h : durationOk initial) :
    durationAfterA initial k ≠ durationAfterB initial k ↔ 10 < initial := by
  unfold durationAfterA durationAfterB durationOk at *
  constructor
  · intro hne; apply Nat.lt_of_le_of_ne h; intro he; subst he; apply hne; omega
  · intro hlt heq
    rw [Nat.mul_succ] at heq
    have : initial * k = 10 * k := by omega
    have := Nat.eq_of_mul_eq_mul_right hk this
    omega

end Law.Acts.DL_77_2017.P007
