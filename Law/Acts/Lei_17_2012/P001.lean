import Law.Common
import Law.Prazos.Counting
import Law.Prazos.Auxiliares

/-!
# Lei 17/2012 (Lei Postal) — batch 001

## Articles formalized
9 (public consultations), 12 (scope of the universal service), 13 (quality), 14 (prices),
16 (cost allocation), 18 (compensation of the net cost), 19 (net cost calculation), 20 (financing), 26 (register),
28 (licensing procedure), 30 (licence term), 31 (alteration), 35 (registration), 37 (obligations), 38 (network
access), 44 and 44-A (fees and financial contribution), 45 (information), 48 (non-compliance), 49 (coimas),
50 (accessory sanctions).

## Modelling choices and readings
* Art. 60: the periods of this law are counted by art. 87 of the Código do Procedimento
  Administrativo («À contagem de prazos previstos na presente lei aplicam-se as regras constantes
  do artigo 87.º»). A period in days runs in working days (`prazoUteis`). A period of more than six
  months (art. 16 n.º 4 a), 200 days), or in «dias seguidos» (art. 35 n.º 1), and a fixed date
  (arts. 14 n.º 6, 18 n.os 3 and 5, 44 n.º 6 and 44-A) run in calendar days (`prazoSeguido`). In
  both, an end on a Saturday, Sunday or holiday passes to the next working day, and a deadline met
  means the act is done on or before the last day.
* The 180 days of art. 18 n.º 2 are not «mais de seis meses» and run in working days. The other
  reading: calendar days, as a period of about six months.
* The notices of arts. 14 n.º 8 and 37 n.º 1 d) and e) (antecedências) and the time elapsed of
  art. 26 n.º 2 are calendar days and do not pass. The other reading: art. 60 counts them in
  working days too. Where the number of days is an input (arts. 9, 14 n.º 10, 31 n.º 2, 45 and 48
  n.º 1), it is a number of working days.
* Facts left to judgment ("razões de urgência devidamente fundamentadas", "encargo financeiro não razoável",
  "interesse público", "lucro razoável", "gravidade e culpa") are `Bool` inputs.
* Art. 12 n.º 1: the "até 2 kg" is read as attaching to catalogues, books, newspapers and periodicals (the
  list it follows), while correspondence has no weight cap in the text. The alternative reading, where 2 kg caps
  correspondence as well, is `inScopeWide`; `scope_readings_differ` gives the exact difference.
* Art. 14: the periods are read as running from the trigger named in each number; the suspension of n.º 11 is
  read as lasting until the providers answer (the text says when it starts, not when it ends),
  and it adds the working days of that wait (`suspensionDays`).
  `revision_round_can_outlast_notice` shows a case where the chain of n.º 9 to 14, with a revision
  round, ends after the 70 days of n.º 8, and without it before. Not an inconsistency: n.º 16 lets
  providers practise the prices if the Government stays silent.
* Art. 28 n.º 2: the grounds for refusal are the three alternatives a), b), c).
* Art. 38 n.º 4: requirements a) and b) are read as cumulative.
* Art. 44/44-A: the tiers (anexo I) and the formula for t2 (anexo II) are not in the DB text, so the contributive
  percentage is an input. The calendar year is taken as the financial year for the advance payment and refund.
* Art. 49: the 32 alíneas of n.º 1 are encoded as labels; `classification_complete` checks each belongs to exactly one
  of the leve/grave/muito grave lists of n.º 3 to 5.
* A notice due some months or years before an act is counted back from the act
  (`Law.Prazos.mesesAntes`): the last day is the corresponding one, or the end of that month.
* Art. 14 n.º 7 runs from the passed date of n.º 6.

## Findings
* `only_37_1_k_not_cited_in_49`: art. 49 n.º 1 o), p) and q) punish the breach of the obligations
  of art. 37 n.º 1 by citing their alíneas, and k), «Proceder ao pagamento das taxas e da
  contribuição financeira», is the only one they do not cite. The omission is there in any
  reading; its effect depends on the reading of b), «Cumprir as normas legais e regulamentares
  aplicáveis à atividade», which p) does punish. If b) does not cover the duties that have an
  alínea of their own, not paying is no contra-ordenação under this article. If it covers arts. 44
  and 44-A, which impose the payment, not paying falls under p) through b) and there is no gap.
  The wording of art. 37 is that of DL 4/2026, which is not in the DB, so it was not checked what
  it changed in k).

## Left out
Art. 13 n.º 2 (content of the portaria); art. 14 n.º 2 (revoked), n.º 4 and 5 (Convénio
negotiation coordination), n.º 15 (adapted application of n.º 9 to 14); art. 19 n.º 2 (methodology
to be set by ANACOM); art. 44 n.º 1 to 3, 9 to 11 (amounts fixed by portaria / revenue
destination) beyond what is encoded; the amounts of the fees and the tiers of anexo I/II.
-/

namespace Law.Acts.Lei_17_2012.P001

open Law
open Law.Prazos (mesesAntes calendario cpaEnd uteisEntre)

/-- Source: Lei 17/2012 [decreto] art. 60 (vigor 2022-02-08). Last day of a period of `dias` days
of this law: working days (CPA art. 87 c), f)). -/
def prazoUteis (inicio : Date) (dias : Nat) : Date :=
  Date.ofDays (cpaEnd calendario false inicio.toDays dias)

/-- Source: Lei 17/2012 [decreto] art. 60 (vigor 2022-02-08). Last day of a period in calendar
days, passed from a Saturday, Sunday or holiday (CPA art. 87 d), f)); with `dias = 0`, of a date. -/
def prazoSeguido (inicio : Date) (dias : Nat) : Date :=
  Date.ofDays (cpaEnd calendario true inicio.toDays dias)

/-! ## Art. 9 -/

/-- Inputs for a measure with significant market impact adopted by ANACOM. -/
structure Consultation where
  significantImpact : Bool
  draftPublished : Bool
  openToAnyEntity : Bool
  held : Bool
  days : Nat
  urgentJustified : Bool

/-- Source: Lei 17/2012 [decreto] art. 9 n.º 1 e 2 (vigor 1900-01-01). A measure with significant market impact needs a published draft and a consultation open to any entity of at least 20 days, unless duly justified urgency lets ANACOM skip it or shorten it. -/
def consultationCompliant (c : Consultation) : Prop :=
  c.significantImpact = true →
    if c.urgentJustified then
      c.held = false ∨ (c.draftPublished = true ∧ c.openToAnyEntity = true)
    else
      c.held = true ∧ c.draftPublished = true ∧ c.openToAnyEntity = true ∧ 20 ≤ c.days

instance (c : Consultation) : Decidable (consultationCompliant c) := by
  unfold consultationCompliant; infer_instance

/-- Without justified urgency a 19-day consultation is not enough. -/
theorem nineteen_days_not_enough (c : Consultation) (h1 : c.significantImpact = true)
    (h2 : c.urgentJustified = false) (h3 : c.days = 19) : ¬ consultationCompliant c := by
  intro h
  have := h h1
  simp [h2] at this
  omega

/-- With justified urgency the consultation may be omitted altogether. -/
theorem urgency_allows_skip (c : Consultation) (h : c.urgentJustified = true) (h2 : c.held = false) :
    consultationCompliant c := by
  intro _; simp [h, h2]

/-! ## Art. 12 -/

inductive ItemKind
  | correspondence | addressedAdvertising | catalogue | book | periodical | parcel
  deriving DecidableEq, Repr

/-- A postal item. `express` marks a value-added express service (n.º 2); `inboundEuParcel` a parcel received
from another Member State to be delivered in Portugal (n.º 3). -/
structure Item where
  kind : ItemKind
  weightGrams : Nat
  express : Bool
  inboundEuParcel : Bool

/-- Source: Lei 17/2012 [decreto] art. 12 n.º 1 a 3 (vigor 1900-01-01). Universal service scope: correspondence (not addressed advertising), catalogues, books, periodicals up to 2 kg, parcels up to 10 kg (20 kg for inbound EU parcels), never express services. -/
def inScope (i : Item) : Prop :=
  i.express = false ∧
  match i.kind with
  | .correspondence => True
  | .addressedAdvertising => False
  | .catalogue | .book | .periodical => i.weightGrams ≤ 2000
  | .parcel => i.weightGrams ≤ 10000 ∨ (i.inboundEuParcel = true ∧ i.weightGrams ≤ 20000)

instance (i : Item) : Decidable (inScope i) := by
  unfold inScope
  cases h : i.kind <;> simp <;> infer_instance

/-- Source: Lei 17/2012 [decreto] art. 12 n.º 1 (vigor 1900-01-01). Alternative reading: the 2 kg cap also applies to correspondence. -/
def inScopeWide (i : Item) : Prop :=
  inScope i ∧ (i.kind = .correspondence → i.weightGrams ≤ 2000)

/-- The two readings differ exactly for non-express correspondence heavier than 2 kg. -/
theorem scope_readings_differ (i : Item) :
    (inScope i ∧ ¬ inScopeWide i) ↔
      (i.express = false ∧ i.kind = .correspondence ∧ 2000 < i.weightGrams) := by
  constructor
  · rintro ⟨h, h2⟩
    by_cases hc : i.kind = .correspondence
    · have hw : 2000 < i.weightGrams :=
        Nat.lt_of_not_le (fun hw => h2 ⟨h, fun _ => hw⟩)
      exact ⟨h.1, hc, hw⟩
    · exact absurd ⟨h, fun x => absurd x hc⟩ h2
  · rintro ⟨he, hc, hw⟩
    refine ⟨⟨he, by simp [hc]⟩, fun h => ?_⟩
    have := h.2 hc
    omega

/-- Express services are never in the universal service. -/
theorem express_never_in_scope (i : Item) (h : i.express = true) : ¬ inScope i := by
  intro ⟨h1, _⟩; simp [h] at h1

/-- Addressed advertising is never in the universal service. -/
theorem advertising_never_in_scope (i : Item) (h : i.kind = .addressedAdvertising) : ¬ inScope i := by
  intro ⟨_, h2⟩; simp [h] at h2

/-- A day of service by a universal service provider. -/
structure ServiceDay where
  workingDay : Bool
  collections : Nat
  deliveries : Nat
  exceptionDefinedByAnacom : Bool

/-- Source: Lei 17/2012 [decreto] art. 12 n.º 4 (vigor 1900-01-01). On every working day at least one collection and one delivery, except in exceptional circumstances previously defined by ANACOM. -/
def dayCompliant (d : ServiceDay) : Prop :=
  d.workingDay = true → d.exceptionDefinedByAnacom = true ∨ (1 ≤ d.collections ∧ 1 ≤ d.deliveries)

instance (d : ServiceDay) : Decidable (dayCompliant d) := by unfold dayCompliant; infer_instance

/-- Source: Lei 17/2012 [decreto] art. 12 n.º 5 (vigor 1900-01-01). Delivery at the addressee's home, or at suitable premises in cases and conditions previously defined by ANACOM. -/
def deliveryPlaceOk (atHome premisesPermittedByAnacom : Bool) : Prop :=
  atHome = true ∨ premisesPermittedByAnacom = true

/-! ## Art. 13 -/

/-- One calendar year of quality measurement and reporting by a universal service provider. -/
structure QualityYear where
  measurementSystemMeetsStandards : Bool
  externalIndependentMeasurements : Nat
  providerReportsPublished : Nat
  anacomReportsPublished : Nat

/-- Source: Lei 17/2012 [decreto] art. 13 n.º 3 e 4 (vigor 2022-02-08). The provider has a compliant measurement system, measures quality at least once a year through an independent external entity, and the results are published in a report at least once a year by the provider and by ANACOM. -/
def qualityYearCompliant (q : QualityYear) : Prop :=
  q.measurementSystemMeetsStandards = true ∧ 1 ≤ q.externalIndependentMeasurements ∧
  1 ≤ q.providerReportsPublished ∧ 1 ≤ q.anacomReportsPublished

instance (q : QualityYear) : Decidable (qualityYearCompliant q) := by unfold qualityYearCompliant; infer_instance

/-- Source: Lei 17/2012 [decreto] art. 13 n.º 1 (vigor 2022-02-08). Quality parameters are fixed by portaria for a period of at least three years. -/
def qualityPeriodOk (years : Nat) : Prop := 3 ≤ years

/-- Source: Lei 17/2012 [decreto] art. 13 n.º 5 e 6 (vigor 2022-02-08). ANACOM ensures independent audits of the quality data and publishes a report on their results on its website. -/
def auditDuty (auditDone reportPublishedOnAnacomSite : Bool) : Prop :=
  auditDone = true ∧ reportPublishedOnAnacomSite = true

/-! ## Art. 14 -/

/-- Source: Lei 17/2012 [decreto] art. 14 n.º 1 e 3 (vigor 2022-02-08). Prices must be accessible, cost-oriented and transparent and non-discriminatory (the three principles), and their formation must account for sustainability, traffic, real cost variation, quality and efficiency incentives. -/
def pricePrinciplesMet (accessible costOriented transparentNonDiscriminatory sustainabilityConsidered : Bool) : Prop :=
  accessible = true ∧ costOriented = true ∧ transparentNonDiscriminatory = true ∧ sustainabilityConsidered = true

/-- Source: Lei 17/2012 [decreto] art. 14 n.º 6 (vigor 2022-02-08). The Convénio is concluded, signed and notified by 30 July of the year before the one to which the criteria apply. -/
def convenioDeadline (applyYear : Nat) : Date := prazoSeguido ⟨applyYear - 1, 7, 30⟩ 0

/-- 30 July 2023 is a Sunday. -/
example : convenioDeadline 2024 = ⟨2023, 7, 31⟩ := by decide +kernel

/-- Source: Lei 17/2012 [decreto] art. 14 n.º 6 (vigor 2022-02-08). The Convénio is on time if notified on or before its deadline. -/
def convenioOnTime (notified : Date) (applyYear : Nat) : Prop := notified ≤ convenioDeadline applyYear

instance (n : Date) (y : Nat) : Decidable (convenioOnTime n y) := inferInstanceAs (Decidable (_ ≤ _))

/-- Source: Lei 17/2012 [decreto] art. 14 n.º 7 (vigor 2022-02-08). If no agreement is reached by the Convénio deadline, the member of the Government has at most 20 days (counted from that deadline) to set the criteria for three years. -/
def ministerCriteriaDeadline (applyYear : Nat) : Date :=
  prazoUteis (convenioDeadline applyYear) 20

/-- Twenty days from 31 July 2023 would end on Sunday, 20 August. -/
example : ministerCriteriaDeadline 2024 = ⟨2023, 8, 29⟩ := by decide +kernel

/-- Source: Lei 17/2012 [decreto] art. 14 n.º 8 (vigor 2022-02-08). Providers notify ANACOM of prices, and changes, at least 70 days before they take effect. -/
def priceNoticeOk (notified effective : Date) : Prop := notified.addDays 70 ≤ effective

instance (n e : Date) : Decidable (priceNoticeOk n e) := inferInstanceAs (Decidable (_ ≤ _))

/-- Source: Lei 17/2012 [decreto] art. 14 n.º 9 a) (vigor 2022-02-08). ANACOM sends its conformity report within 20 days of the notification, plus any suspension under n.º 11. -/
def anacomReportDeadline (notified : Date) (suspendedDays : Nat) : Date :=
  prazoUteis notified (20 + suspendedDays)

example : anacomReportDeadline ⟨2026, 1, 5⟩ 0 = ⟨2026, 2, 2⟩ := by decide +kernel

/-- Source: Lei 17/2012 [decreto] art. 14 n.º 10 (vigor 2022-02-08). The period fixed by ANACOM to answer a request for clarification is reasonable: not less than 5 nor more than 10 days. -/
def clarificationPeriodOk (days : Nat) : Prop := 5 ≤ days ∧ days ≤ 10

/-- Source: Lei 17/2012 [decreto] art. 14 n.º 11 (vigor 2022-02-08). A request for clarification suspends the counting of the periods from the date the providers receive it, until they answer (reading). -/
def suspensionDays (requestReceived answered : Date) : Nat :=
  uteisEntre calendario.biz requestReceived.toDays answered.toDays

/-- Ten days, five of them working days: 5 October 2026 is a holiday. -/
example : suspensionDays ⟨2026, 10, 2⟩ ⟨2026, 10, 12⟩ = 5 := by decide +kernel

/-- Source: Lei 17/2012 [decreto] art. 14 n.º 12 (vigor 2022-02-08). The member of the Government decides on the price proposal within 10 days. -/
def ministerDecisionDeadline (proposalReceived : Date) (suspendedDays : Nat) : Date :=
  prazoUteis proposalReceived (10 + suspendedDays)

example : ministerDecisionDeadline ⟨2026, 10, 2⟩ 0 = ⟨2026, 10, 19⟩ := by decide +kernel

/-- Source: Lei 17/2012 [decreto] art. 14 n.º 13 (vigor 2022-02-08). Providers submit a new proposal with revised prices within 10 days of being notified that prices do not comply. -/
def revisedProposalDeadline (notifiedNonCompliance : Date) : Date :=
  prazoUteis notifiedNonCompliance 10

example : revisedProposalDeadline ⟨2026, 10, 2⟩ = ⟨2026, 10, 19⟩ := by decide +kernel

/-- Source: Lei 17/2012 [decreto] art. 14 n.º 14 (vigor 2022-02-08). On a new proposal ANACOM has 10 days for a new report and proposal, then the member of the Government 10 days to decide. -/
def secondRoundDays : Nat := 10 + 10

/-- Source: Lei 17/2012 [decreto] art. 14 n.º 9, 12 a 14 (vigor 2022-02-08). Longest period, in
working days from the notification, until the Government decision, without (30) or with (60) a
revision round, plus suspension days. -/
def maxDecisionDays (revision : Bool) (suspended : Nat) : Nat :=
  20 + 10 + (if revision then 10 + secondRoundDays else 0) + suspended

/-- Source: Lei 17/2012 [decreto] art. 14 n.º 9, 12 a 14 (vigor 2022-02-08). Last day of the
chain, when each step takes its whole period. -/
def lastDecisionDay (revision : Bool) (suspended : Nat) (notified : Date) : Date :=
  prazoUteis notified (maxDecisionDays revision suspended)

/-- Prices notified on 5 January 2026, to apply 70 days later (16 March): without a revision round
the chain ends before that day, with one it ends on 30 March. -/
theorem revision_round_can_outlast_notice :
    lastDecisionDay false 0 ⟨2026, 1, 5⟩ < (⟨2026, 1, 5⟩ : Date).addDays 70 ∧
    (⟨2026, 1, 5⟩ : Date).addDays 70 < lastDecisionDay true 0 ⟨2026, 1, 5⟩ := by
  decide +kernel

/-- Source: Lei 17/2012 [decreto] art. 14 n.º 16 (vigor 2022-02-08). If the member of the Government has not pronounced by the end of the deadline of n.º 12 or 14, providers may practise the notified prices. -/
def mayPractiseNotifiedPrices (deadline today : Date) (governmentPronounced : Bool) : Prop :=
  governmentPronounced = false ∧ deadline < today

instance (d t : Date) (b : Bool) : Decidable (mayPractiseNotifiedPrices d t b) := by
  unfold mayPractiseNotifiedPrices; infer_instance

/-- Source: Lei 17/2012 [decreto] art. 14 n.º 17 a) (vigor 2022-02-08). If the Government determines uniform tariff for correspondence under 50 g (after ANACOM proposal and hearing of the Convénio entities, for duly grounded public interest), a single price applies nationwide to those items. -/
def uniformTariffRequired (determined : Bool) (weightGrams : Nat) : Prop :=
  determined = true ∧ weightGrams < 50

instance (d : Bool) (w : Nat) : Decidable (uniformTariffRequired d w) := by
  unfold uniformTariffRequired; infer_instance

inductive Power17 | uniformTariff | priceControl | freeForBlind | priceChange
  deriving DecidableEq, Repr

/-- Source: Lei 17/2012 [decreto] art. 14 n.º 17 (vigor 2022-02-08). The member of the Government acts under a) to d) only on ANACOM's proposal and after hearing the other Convénio entities; a) also needs duly grounded public interest; b) and d) only as far as necessary to promote competition or defend users' rights and interests. -/
def governmentMayImpose (p : Power17) (anacomProposal conventionEntitiesHeard publicInterestGrounded necessaryForCompetitionOrUsers : Bool) : Prop :=
  anacomProposal = true ∧ conventionEntitiesHeard = true ∧
  match p with
  | .uniformTariff => publicInterestGrounded = true
  | .priceControl | .priceChange => necessaryForCompetitionOrUsers = true
  | .freeForBlind => True

/-! ## Art. 16 -/

inductive AllocationMethod
  | direct | indirectLink | generalKey
  deriving DecidableEq, Repr

/-- Source: Lei 17/2012 [decreto] art. 16 n.º 2 a) a d) (vigor 1900-01-01). Common costs: direct analysis of origin when possible; else an indirect link (comparable cost structures); else the general allocation key. -/
def requiredMethod (directAnalysisPossible indirectLinkPossible : Bool) : AllocationMethod :=
  if directAnalysisPossible then .direct else if indirectLinkPossible then .indirectLink else .generalKey

/-- Source: Lei 17/2012 [decreto] art. 16 n.º 2 d) (vigor 1900-01-01). General key: common cost `c` is split in proportion to the expenses already assigned to the universal services (`u`) and to the other services (`o`); numerators over the common denominator `u + o` (the text sets no rounding). -/
def keyUniversalNumerator (c u : Int) : Int := c * u

/-- Source: Lei 17/2012 [decreto] art. 16 n.º 2 d) (vigor 1900-01-01). Other services' numerator of the general key (denominator `u + o`). -/
def keyOtherNumerator (c o : Int) : Int := c * o

/-- The two shares of the general key add up to the whole common cost (over the denominator u + o). -/
theorem key_conserves (c u o : Int) : keyUniversalNumerator c u + keyOtherNumerator c o = c * (u + o) := by
  unfold keyUniversalNumerator keyOtherNumerator; rw [Int.mul_add]

/-- A higher-priority method is always used when available. -/
theorem direct_first (i : Bool) : requiredMethod true i = .direct := by simp [requiredMethod]

/-- Source: Lei 17/2012 [decreto] art. 16 n.º 1 (vigor 1900-01-01). Directly attributable costs are charged to the service or product they belong to. -/
def directCostCharged (attributableCost chargedToOwnService : Int) : Prop := chargedToOwnService = attributableCost

/-- Source: Lei 17/2012 [decreto] art. 16 n.º 2 c) e e) (vigor 1900-01-01). Indirect links rest on comparable cost structures, and common costs are attributed correctly with the same cost factors for universal and other services. -/
def commonCostRulesMet (linkOnComparableStructures sameCostFactorsBothServices : Bool) : Prop :=
  linkOnComparableStructures = true ∧ sameCostFactorsBothServices = true

/-- Source: Lei 17/2012 [decreto] art. 16 n.º 3 (vigor 1900-01-01). Another cost accounting system may be used if compatible with art. 15 n.º 1 to 3 and previously approved by ANACOM. -/
def otherSystemAllowed (compatible previouslyApproved : Bool) : Prop :=
  compatible = true ∧ previouslyApproved = true

/-- Source: Lei 17/2012 [decreto] art. 16 n.º 4 a) (vigor 1900-01-01). ANACOM approves a cost accounting system within 200 days of its submission. -/
def approvalDeadline (submitted : Date) : Date := prazoSeguido submitted 200

/-- Two hundred days from 6 January 2026 would end on Saturday, 25 July. -/
example : approvalDeadline ⟨2026, 1, 6⟩ = ⟨2026, 7, 27⟩ := by decide +kernel

/-- Source: Lei 17/2012 [decreto] art. 16 n.º 4 b) e c) (vigor 1900-01-01). ANACOM ensures an independent entity supervises correct application and publishes, each year, a conformity declaration and the results. -/
def anacomAccountingDuties (independentSupervision declarationsPublishedThisYear : Bool) : Prop :=
  independentSupervision = true ∧ declarationsPublishedThisYear = true

/-! ## Art. 18, 19, 20 -/

/-- Source: Lei 17/2012 [decreto] art. 18 n.º 1 (vigor 1900-01-01). Providers have the right to compensation of the net cost when it is an unreasonable financial burden. -/
def entitledToCompensation (unreasonableBurden : Bool) : Prop := unreasonableBurden = true

/-- Source: Lei 17/2012 [decreto] art. 18 n.º 2 (vigor 1900-01-01). ANACOM defines "encargo financeiro não razoável" within 180 days of the law's entry into force. -/
def burdenDefinitionDeadline (entryIntoForce : Date) : Date := prazoUteis entryIntoForce 180

example : burdenDefinitionDeadline ⟨2026, 1, 5⟩ = ⟨2026, 9, 18⟩ := by decide +kernel

/-- Source: Lei 17/2012 [decreto] art. 18 n.º 3 (vigor 1900-01-01). The compensation request for a calendar year is due six months after the year ends (30 June of the next year). -/
def requestDeadline (year : Nat) : Date := prazoSeguido ⟨year + 1, 6, 30⟩ 0

/-- 30 June 2024 is a Sunday, and 30 June 2029 a Saturday. -/
example : [2023, 2028].map requestDeadline = [⟨2024, 7, 1⟩, ⟨2029, 7, 2⟩] := by decide +kernel

/-- Source: Lei 17/2012 [decreto] art. 18 n.º 3 (vigor 1900-01-01). Request on time. -/
def requestOnTime (year : Nat) (submitted : Date) : Prop := submitted ≤ requestDeadline year

instance (y : Nat) (d : Date) : Decidable (requestOnTime y d) := inferInstanceAs (Decidable (_ ≤ _))

/-- Source: Lei 17/2012 [decreto] art. 18 n.º 5 (vigor 1900-01-01); DL 47344/1966 [anexo] art. 279
c) (vigor 1900-01-01), counted back. Providers expecting net costs in year `year` inform ANACOM by
the end of that year and at least four months before submitting the request. -/
def estimateNoticeOk (year : Nat) (notified requestSubmitted : Date) : Prop :=
  notified ≤ prazoSeguido ⟨year, 12, 31⟩ 0 ∧ notified ≤ mesesAntes requestSubmitted 4

instance (y : Nat) (n r : Date) : Decidable (estimateNoticeOk y n r) := by
  unfold estimateNoticeOk; infer_instance

/-- Notice on 31 October for a request on 28 February: the last day was 28 October. -/
example : ¬ estimateNoticeOk 2025 ⟨2025, 10, 31⟩ ⟨2026, 2, 28⟩ := by decide +kernel

/-- 31 December 2023 is a Sunday. -/
example : estimateNoticeOk 2023 ⟨2024, 1, 2⟩ ⟨2024, 6, 28⟩ ∧
    ¬ estimateNoticeOk 2023 ⟨2024, 1, 3⟩ ⟨2024, 6, 28⟩ := by decide +kernel

/-- Source: Lei 17/2012 [decreto] art. 18 n.º 6 (vigor 1900-01-01). ANACOM pronounces on the existence of a net cost and on whether it is an unreasonable burden within 120 days of submission. -/
def anacomDecisionDeadline (submitted : Date) : Date := prazoUteis submitted 120

example : anacomDecisionDeadline ⟨2026, 7, 1⟩ = ⟨2026, 12, 21⟩ := by decide +kernel

/-- Source: Lei 17/2012 [decreto] art. 18 n.º 4 e 7 (vigor 1900-01-01). The accounts are audited by ANACOM or an independent entity and then approved by ANACOM, and ANACOM's decision is communicated to the Government member and to the providers. -/
def compensationProcessOk (audited approvedByAnacom decisionCommunicated : Bool) : Prop :=
  audited = true ∧ approvedByAnacom = true ∧ decisionCommunicated = true

/-- A specific component of the universal service obligations (art. 19 n.º 3 and 6). -/
structure NetCostComponent where
  costWithObligations : Cents
  costWithoutObligations : Cents
  benefits : Cents          -- material and non-material benefits accruing to the provider
  reasonableProfit : Cents  -- cost of capital for the investments needed, reflecting risk

/-- Source: Lei 17/2012 [decreto] art. 19 n.º 1 (vigor 1900-01-01). Net cost is the difference between the provider's net cost operating with the universal service obligations and without them. -/
def basicNetCost (withObl withoutObl : Cents) : Cents := withObl - withoutObl

/-- Source: Lei 17/2012 [decreto] art. 19 n.º 1 e 3 (vigor 1900-01-01). Net cost of one component: the difference of n.º 1, less the benefits (a), plus the reasonable profit (b). The incentive element (c) is a judgment, not a number. -/
def componentNetCost (c : NetCostComponent) : Cents :=
  basicNetCost c.costWithObligations c.costWithoutObligations - c.benefits + c.reasonableProfit

/-- Source: Lei 17/2012 [decreto] art. 19 n.º 6 e 7 (vigor 1900-01-01). The overall net cost is the sum of the net costs of the specific components, each computed separately (no double counting). -/
def overallNetCost (cs : List NetCostComponent) : Cents := (cs.map componentNetCost).foldl (· + ·) 0

/-- With no benefits or profit adjustments a single component gives exactly the n.º 1 difference. -/
theorem single_component_is_difference (w o : Cents) :
    overallNetCost [⟨w, o, 0, 0⟩] = basicNetCost w o := by
  simp [overallNetCost, componentNetCost, basicNetCost]

/-- Source: Lei 17/2012 [decreto] art. 19 n.º 4 e 5 (vigor 1900-01-01). Attributable costs concern elements offered at a loss or outside normal commercial practice (a), and users or groups only servable that way (b), which include users a company without the obligation would not serve (n.º 5). -/
def costAttributable (offeredAtLossOrAbnormal servableOnlyAtLoss notServedByUnobligedCompany : Bool) : Prop :=
  offeredAtLossOrAbnormal = true ∨ servableOnlyAtLoss = true ∨ notServedByUnobligedCompany = true

/-- Source: Lei 17/2012 [decreto] art. 20 n.º 1 (vigor 1900-01-01). The net cost is compensated through the sharing fund only when it is an unreasonable burden. -/
def fundCompensates (unreasonableBurden : Bool) : Prop := unreasonableBurden = true

/-- Source: Lei 17/2012 [decreto] art. 20 n.º 2 (vigor 1900-01-01). The fund is set up within 120 days of the closing date of the first complete financial year after approval of the cost accounting system (financial year read as the calendar year). -/
def fundDeadline (approval : Date) : Date :=
  let firstComplete := if approval.m = 1 ∧ approval.d = 1 then approval.y else approval.y + 1
  prazoUteis ⟨firstComplete, 12, 31⟩ 120

/-- Approval on 1 January makes that same year the first complete one. -/
theorem fund_deadline_jan1 (y : Nat) :
    fundDeadline ⟨y, 1, 1⟩ = prazoUteis ⟨y, 12, 31⟩ 120 := by
  simp [fundDeadline]

example : fundDeadline ⟨2025, 6, 1⟩ = ⟨2027, 6, 23⟩ := by decide +kernel

/-! ## Art. 26 -/

/-- A register entry (art. 26 n.º 1). -/
structure RegisterEntry where
  fullIdentification : Bool
  networkSupport : Bool
  servicesInNationalTerritory : Bool
  geographicArea : Bool
  activityStartDate : Bool
  freeProvisionFlag : Bool
  freeProvision : Bool   -- provides under free provision of services

/-- Source: Lei 17/2012 [decreto] art. 26 n.º 1 (vigor 2026-01-15). The register contains identification, network, services, area and start date, and the indication of free provision of services when applicable. -/
def entryComplete (e : RegisterEntry) : Prop :=
  e.fullIdentification = true ∧ e.networkSupport = true ∧ e.servicesInNationalTerritory = true ∧
  e.geographicArea = true ∧ e.activityStartDate = true ∧ (e.freeProvision = true → e.freeProvisionFlag = true)

/-- Source: Lei 17/2012 [decreto] art. 26 n.º 2 (vigor 2026-01-15). ANACOM may suspend the registration when the provider cannot be notified for more than 90 days for a reason attributable to it. -/
def maySuspendRegistration (daysUnnotifiable : Nat) (attributableToProvider : Bool) : Prop :=
  90 < daysUnnotifiable ∧ attributableToProvider = true

instance (d : Nat) (b : Bool) : Decidable (maySuspendRegistration d b) := by
  unfold maySuspendRegistration; infer_instance

/-- Exactly 90 days is not enough. -/
theorem ninety_days_not_enough (b : Bool) : ¬ maySuspendRegistration 90 b := by
  simp [maySuspendRegistration]

/-! ## Art. 28, 30, 31, 35 -/

/-- Source: Lei 17/2012 [decreto] art. 28 n.º 2 (vigor 1900-01-01). The application must be refused if it does not meet arts. 24 and 27, if the applicant is suspended or barred under art. 48, or if the applicant is linked by participation or control to such a person. -/
def mustRefuse (meetsRequirements applicantSuspendedOrBarred linkedToSuspendedOrBarred : Bool) : Prop :=
  meetsRequirements = false ∨ applicantSuspendedOrBarred = true ∨ linkedToSuspendedOrBarred = true

instance (a b c : Bool) : Decidable (mustRefuse a b c) := by unfold mustRefuse; infer_instance

/-- Source: Lei 17/2012 [decreto] art. 28 n.º 3 e 5 (vigor 1900-01-01). The licence is decided within 40 days; the period is suspended while requested documents (n.º 1 b) or clarifications (n.º 1 c) are outstanding. -/
def licenceDecisionDeadline (filed : Date) (suspendedDays : Nat) : Date :=
  prazoUteis filed (40 + suspendedDays)

example : licenceDecisionDeadline ⟨2026, 10, 2⟩ 0 = ⟨2026, 11, 30⟩ := by decide +kernel

/-- Source: Lei 17/2012 [decreto] art. 28 n.º 4 (vigor 1900-01-01). When the deadline passes without a decision, a proof of tacit approval is issued automatically. -/
def tacitApproval (deadline today : Date) (decided : Bool) : Prop := decided = false ∧ deadline < today

instance (d t : Date) (b : Bool) : Decidable (tacitApproval d t b) := by unfold tacitApproval; infer_instance

/-- Source: Lei 17/2012 [decreto] art. 30 (vigor 1900-01-01). Licences last 10 years and renew automatically for equal periods; the end of the `n`-th period (from 0) is the same day 10 years × (n+1) later. -/
def licencePeriodEnd (granted : Date) (n : Nat) : Date := ⟨granted.y + 10 * (n + 1), granted.m, granted.d⟩

/-- Source: Lei 17/2012 [decreto] art. 30 (vigor 1900-01-01). A licence remains in force from grant on, with no act of renewal, unless altered, revoked or lapsed. -/
def licenceInForce (granted today : Date) (alteredRevokedOrLapsed : Bool) : Prop :=
  granted ≤ today ∧ alteredRevokedOrLapsed = false

/-- Source: Lei 17/2012 [decreto] art. 31 n.º 1 (vigor 1900-01-01). Alteration: by ANACOM following new norms setting requirements absent at grant, in the public interest and proportionately; or at the licensee's reasoned request authorised by ANACOM. -/
def alterationAllowed (byAnacom newNormsRequireIt publicInterest proportionate licenseeRequestReasoned anacomAuthorised : Bool) : Prop :=
  (byAnacom = true ∧ newNormsRequireIt = true ∧ publicInterest = true ∧ proportionate = true) ∨
  (byAnacom = false ∧ licenseeRequestReasoned = true ∧ anacomAuthorised = true)

/-- Source: Lei 17/2012 [decreto] art. 31 n.º 2 (vigor 1900-01-01). For an alteration on ANACOM's initiative the licensee has at least 10 days to comment. -/
def alterationCommentPeriodOk (days : Nat) : Prop := 10 ≤ days

/-- Source: Lei 17/2012 [decreto] art. 35 n.º 1 (vigor 1900-01-01). ANACOM issues the declaration of registration within 10 consecutive days of receiving the communication. -/
def registrationDeadline (communicationReceived : Date) : Date :=
  prazoSeguido communicationReceived 10

/-- Ten days from 1 October 2026 would end on Sunday the 11th. -/
example : registrationDeadline ⟨2026, 10, 1⟩ = ⟨2026, 10, 12⟩ := by decide +kernel

/-- Source: Lei 17/2012 [decreto] art. 35 n.º 2 (vigor 1900-01-01). Registration is cancelled whenever the provider ceases its activity. -/
def mustCancelRegistration (ceasedActivity : Bool) : Prop := ceasedActivity = true

/-! ## Art. 37 -/

/-- Source: Lei 17/2012 [decreto] art. 37 n.º 1 d) (vigor 2026-01-15). Total or partial discontinuance of services is announced at least 30 days in advance. -/
def discontinuanceNoticeOk (announced effective : Date) : Prop := announced.addDays 30 ≤ effective

instance (a e : Date) : Decidable (discontinuanceNoticeOk a e) := inferInstanceAs (Decidable (_ ≤ _))

/-- Source: Lei 17/2012 [decreto] art. 37 n.º 1 e) (vigor 2026-01-15). A suspension of services is announced at least 10 days in advance, except for fortuitous event or force majeure. -/
def suspensionNoticeOk (announced effective : Date) (fortuitousOrForceMajeure : Bool) : Prop :=
  fortuitousOrForceMajeure = true ∨ announced.addDays 10 ≤ effective

instance (a e : Date) (b : Bool) : Decidable (suspensionNoticeOk a e b) := by unfold suspensionNoticeOk; infer_instance

/-- Source: Lei 17/2012 [decreto] art. 37 n.º 1 h) (vigor 2026-01-15). Changes to the registered data are communicated to ANACOM within 30 days of occurring. -/
def registerChangeReportedOk (changeOccurred reported : Date) : Prop :=
  reported ≤ prazoUteis changeOccurred 30

instance (c r : Date) : Decidable (registerChangeReportedOk c r) := inferInstanceAs (Decidable (_ ≤ _))

example : registerChangeReportedOk ⟨2026, 10, 2⟩ ⟨2026, 11, 16⟩ := by decide +kernel

/-- The thirteen obligations of art. 37 n.º 1, each as "complied with". -/
structure Obligations where
  essentialRequirements : Bool   -- a
  lawAndAnacomDecisions : Bool   -- b
  informUsers : Bool             -- c
  discontinuanceNotice : Bool    -- d
  suspensionNotice : Bool        -- e
  complaints : Bool              -- f
  networkAccess : Bool           -- g
  registerChanges : Bool         -- h
  informationToAnacom : Bool     -- i
  inspectionAccess : Bool        -- j
  feesAndContribution : Bool     -- k
  actingWithinLicence : Bool     -- l
  identifyOnItems : Bool         -- m

/-- Source: Lei 17/2012 [decreto] art. 37 n.º 1 a) a m) (vigor 2026-01-15). All the general obligations of postal service providers are met. -/
def generalObligationsMet (o : Obligations) : Prop :=
  o.essentialRequirements = true ∧ o.lawAndAnacomDecisions = true ∧ o.informUsers = true ∧
  o.discontinuanceNotice = true ∧ o.suspensionNotice = true ∧ o.complaints = true ∧ o.networkAccess = true ∧
  o.registerChanges = true ∧ o.informationToAnacom = true ∧ o.inspectionAccess = true ∧
  o.feesAndContribution = true ∧ o.actingWithinLicence = true ∧ o.identifyOnItems = true

/-- Source: Lei 17/2012 [decreto] art. 37 n.º 2 (vigor 2026-01-15). Licensed providers also contribute to the compensation fund (a), keep separate accounts when they contribute to it (b), and measure and publish service quality when ANACOM so imposes (c). -/
def licensedObligationsMet (contributesToFund fundContributionPaid separateAccounts qualityImposedByAnacom qualityMeasuredAndPublished : Bool) : Prop :=
  (contributesToFund = true → fundContributionPaid = true ∧ separateAccounts = true) ∧
  (qualityImposedByAnacom = true → qualityMeasuredAndPublished = true)

/-- Source: Lei 17/2012 [decreto] art. 37 n.º 3 (vigor 2026-01-15). A quality obligation imposed by ANACOM under n.º 2 c) must be transparent, accessible, non-discriminatory, proportional, precise and clear, announced in advance, objective and justified. -/
def qualityImpositionValid (transparent accessible nonDiscriminatory proportional preciseAndClear announcedInAdvance objective justified : Bool) : Prop :=
  transparent = true ∧ accessible = true ∧ nonDiscriminatory = true ∧ proportional = true ∧
  preciseAndClear = true ∧ announcedInAdvance = true ∧ objective = true ∧ justified = true

inductive Performer | provider | subcontractedEntity
  deriving DecidableEq, Repr

/-- Source: Lei 17/2012 [decreto] art. 37 n.º 4 (vigor 2026-01-15). The provider answers for full and timely compliance with the law's obligations whoever performs the service: it is the liable party in both cases. -/
def liableParty (_performer : Performer) : Performer := .provider

/-! ## Art. 38 -/

/-- Source: Lei 17/2012 [decreto] art. 38 n.º 1 (vigor 1900-01-01). Universal service providers give access to their network, on transparent non-discriminatory terms, under agreements with any requesting provider. -/
def accessGranted (transparentNonDiscriminatory agreementOffered : Bool) : Prop :=
  transparentNonDiscriminatory = true ∧ agreementOffered = true

/-- Source: Lei 17/2012 [decreto] art. 38 n.º 2 (vigor 1900-01-01). Access agreements are sent to ANACOM within 10 days of being concluded. -/
def agreementSentOk (concluded sent : Date) : Prop := sent ≤ prazoUteis concluded 10

instance (c s : Date) : Decidable (agreementSentOk c s) := inferInstanceAs (Decidable (_ ≤ _))

example : agreementSentOk ⟨2026, 10, 2⟩ ⟨2026, 10, 19⟩ := by decide +kernel

/-- Source: Lei 17/2012 [decreto] art. 38 n.º 3 e 4 (vigor 1900-01-01). Where no agreement is reached and a party appeals to ANACOM, ANACOM may set the terms, including prices, when needed for effective competition or users' interests and both: the elements are ones without which entry is difficult, and access does not harm network security, efficiency and integrity or the universal service. -/
def anacomMayDetermineAccess (noAgreement partyAppealed necessary entryDifficultWithoutIt noHarmToNetworkOrUniversalService : Bool) : Prop :=
  noAgreement = true ∧ partyAppealed = true ∧ necessary = true ∧ entryDifficultWithoutIt = true ∧
  noHarmToNetworkOrUniversalService = true

/-- Source: Lei 17/2012 [decreto] art. 38 n.º 5 (vigor 1900-01-01). The ANACOM decision is reasoned and the imposed terms and prices respect transparency and non-discrimination. -/
def determinationValid (reasoned transparentNonDiscriminatory : Bool) : Prop :=
  reasoned = true ∧ transparentNonDiscriminatory = true

/-- Source: Lei 17/2012 [decreto] art. 38 n.º 6 (vigor 1900-01-01). When needed for effective competition or users' interests ANACOM must make universal service providers publish access terms and prices, define them, and may change them at any time, with retroactive effect if necessary. -/
def anacomMustRegulatePublication (neededForCompetitionOrUsers : Bool) : Prop := neededForCompetitionOrUsers = true

/-- Source: Lei 17/2012 [decreto] art. 38 n.º 7 (vigor 1900-01-01). Providers without universal service obligations may agree access terms; ANACOM may intervene (n.º 3 to 5) when needed for competition, user protection or the universal service. -/
def anacomMayIntervene (neededForCompetition neededForUsers neededForUniversalService : Bool) : Prop :=
  neededForCompetition = true ∨ neededForUsers = true ∨ neededForUniversalService = true

/-- Source: Lei 17/2012 [decreto] art. 38 n.º 8 e 9 (vigor 1900-01-01). To secure the universal service in all or part of the territory ANACOM may impose publication of, define, and change access to network elements of other providers, but only after an analysis of necessity and market impact, and proportionately. -/
def universalServiceAccessMeasureValid (necessaryForUniversalService analysisDone proportionate : Bool) : Prop :=
  necessaryForUniversalService = true ∧ analysisDone = true ∧ proportionate = true

/-! ## Art. 44, 44-A -/

/-- Source: Lei 17/2012 [decreto] art. 44 n.º 8 (vigor 2026-01-15). Relevant revenue is computed before VAT and excludes revenue from other activities and transactions between entities of the same group. -/
def relevantRevenue (postalRevenueBeforeVat : Cents) (intraGroupPostalRevenue : Cents) : Cents :=
  postalRevenueBeforeVat - intraGroupPostalRevenue

/-- Source: Lei 17/2012 [decreto] art. 44 n.º 4, 5 e 12 (vigor 2026-01-15). The annual contribution is the relevant revenue times the contributive percentage (milli-percent, an input since anexo I/II are not in the text), the percentage being capped by a portaria when one is set. -/
def contribution (revenue : Cents) (pct : Rate) (cap : Option Rate) : Int :=
  revenue * (match cap with | some c => min pct c | none => pct)

/-- Source: Lei 17/2012 [decreto] art. 44 n.º 7 (vigor 2026-01-15). An entity that ceases postal activity pays on the percentage matching the previous year's relevant revenue. -/
def contributionOnCessation (previousYearRevenue : Cents) (pctForPreviousYearRevenue : Rate) : Int :=
  contribution previousYearRevenue pctForPreviousYearRevenue none

/-- Capping never increases the contribution when revenue is not negative. -/
theorem cap_never_increases (r : Cents) (p c : Rate) (h : 0 ≤ r) :
    contribution r p (some c) ≤ contribution r p none := by
  unfold contribution
  exact Int.mul_le_mul_of_nonneg_left (Int.min_le_left p c) h

/-- Source: Lei 17/2012 [decreto] art. 44 n.º 6 (vigor 2026-01-15). The declaration of relevant revenue of the previous calendar year is sent by 30 June each year. -/
def declarationDeadline (year : Nat) : Date := prazoSeguido ⟨year, 6, 30⟩ 0

/-- 30 June 2030 is a Sunday. -/
example : declarationDeadline 2030 = ⟨2030, 7, 1⟩ := by decide +kernel

/-- Source: Lei 17/2012 [decreto] art. 44 n.º 5 (vigor 2026-01-15). The contribution for year n is assessed (liquidada) in November of year n+1. -/
def assessmentMonth (yearN : Nat) : Nat × Nat := (yearN + 1, 11)

/-- Source: Lei 17/2012 [decreto] art. 44-A n.º 1 a) (vigor 2026-01-15). The payment on account is made by the end of December of the year the contribution relates to. -/
def advancePaymentDeadline (year : Nat) : Date := prazoSeguido ⟨year, 12, 31⟩ 0

/-- 31 December 2028 is a Sunday. -/
example : advancePaymentDeadline 2028 = ⟨2029, 1, 2⟩ := by decide +kernel

/-- Source: Lei 17/2012 [decreto] art. 44-A n.º 1 b) (vigor 2026-01-15). The balance is due by 30 November of the following year. -/
def balanceDeadline (year : Nat) : Date := prazoSeguido ⟨year + 1, 11, 30⟩ 0

/-- 30 November 2031 is a Sunday, and 1 December a holiday. -/
example : balanceDeadline 2030 = ⟨2031, 12, 2⟩ := by decide +kernel

/-- Source: Lei 17/2012 [decreto] art. 44-A n.º 1 b) e 2 (vigor 2026-01-15). Balance = assessed contribution − payment on account; if negative, it is refunded by the end of November. -/
def balance (assessed advance : Cents) : Cents := assessed - advance

/-- Source: Lei 17/2012 [decreto] art. 44-A n.º 2 (vigor 2026-01-15). A refund is due exactly when the payment on account exceeds the assessed contribution. -/
def refundDue (assessed advance : Cents) : Prop := assessed < advance

instance (a b : Cents) : Decidable (refundDue a b) := inferInstanceAs (Decidable (_ < _))

/-- A refund is due exactly when the balance is negative. -/
theorem refund_iff_negative_balance (a b : Cents) : refundDue a b ↔ balance a b < 0 := by
  unfold refundDue balance
  exact ⟨fun h => Int.sub_neg_of_lt h, fun h => Int.lt_of_sub_neg h⟩

/-- Source: Lei 17/2012 [decreto] art. 44-A n.º 2 (vigor 2026-01-15). The refund is made by the end of November (of the year after the payment on account). -/
def refundDeadline (year : Nat) : Date := prazoSeguido ⟨year + 1, 11, 30⟩ 0

/-- Fixed dates that fall on a Saturday: 30 July 2022, 30 June 2029, 31 December 2022 and
30 November 2024. -/
example : convenioDeadline 2023 = ⟨2022, 8, 1⟩ ∧ declarationDeadline 2029 = ⟨2029, 7, 2⟩ ∧
    advancePaymentDeadline 2022 = ⟨2023, 1, 2⟩ ∧ balanceDeadline 2023 = ⟨2024, 12, 2⟩ ∧
    refundDeadline 2023 = ⟨2024, 12, 2⟩ ∧ estimateNoticeOk 2022 ⟨2023, 1, 2⟩ ⟨2023, 6, 28⟩ := by
  decide +kernel

/-- Source: Lei 17/2012 [decreto] art. 44-A n.º 3 (vigor 2026-01-15). The payment on account is self-assessed from the estimated administrative costs of year n and the previous year's total relevant revenue of tier 2; the percentage `t2Estimate` is milli-percent (the formula is in the omitted anexo). -/
def advancePayment (previousYearRevenue : Cents) (t2Estimate : Rate) : Int := previousYearRevenue * t2Estimate

/-! ## Art. 45 -/

inductive InfoPurpose | compliance | statistics | commissionRequest
  deriving DecidableEq, Repr

/-- Source: Lei 17/2012 [decreto] art. 45 n.º 3 a 5 (vigor 1900-01-01). A request for information serves one of the listed purposes, is proportionate and reasoned, and allows at least 10 days to answer except in reasoned urgency. -/
def infoRequestValid (purposeClearlyDefined proportionate reasoned : Bool) (daysGiven : Nat) (urgentReasoned : Bool) : Prop :=
  purposeClearlyDefined = true ∧ proportionate = true ∧ reasoned = true ∧ (urgentReasoned = true ∨ 10 ≤ daysGiven)

instance (a b c : Bool) (d : Nat) (e : Bool) : Decidable (infoRequestValid a b c d e) := by
  unfold infoRequestValid; infer_instance

/-- Source: Lei 17/2012 [decreto] art. 45 n.º 2 (vigor 1900-01-01). Providers must identify and justify what they consider confidential and, when justified, attach a non-confidential copy. -/
def confidentialityClaimOk (identified justified nonConfidentialCopyAttached : Bool) : Prop :=
  identified = true ∧ justified = true ∧ nonConfidentialCopyAttached = true

/-- Source: Lei 17/2012 [decreto] art. 45 n.º 7 (vigor 1900-01-01). If ANACOM treats information passed to the Commission as confidential, it must tell the Commission. -/
def mustTellCommission (treatedAsConfidential : Bool) : Prop := treatedAsConfidential = true

/-! ## Art. 48 -/

/-- Source: Lei 17/2012 [decreto] art. 48 n.º 1 (vigor 1900-01-01). Before acting on a breach, ANACOM notifies the provider and allows at least 10 days to reply. -/
def hearingPeriodOk (days : Nat) : Prop := 10 ≤ days

/-- Source: Lei 17/2012 [decreto] art. 48 n.º 3 (vigor 1900-01-01). Orders to correct a breach must be obeyed within 30 days, or a shorter period fixed by ANACOM in justified cases. -/
def correctionDays (shorterJustifiedDays : Option Nat) : Nat :=
  match shorterJustifiedDays with | some d => min d 30 | none => 30

/-- Source: Lei 17/2012 [decreto] art. 48 n.º 3 (vigor 1900-01-01). Deadline to obey the correction order. -/
def correctionDeadline (orderDate : Date) (shorterJustifiedDays : Option Nat) : Date :=
  prazoUteis orderDate (correctionDays shorterJustifiedDays)

example : correctionDeadline ⟨2026, 10, 2⟩ none = ⟨2026, 11, 16⟩ := by decide +kernel

/-- A shorter justified period never extends the 30 days. -/
theorem correction_never_beyond_30 (s : Option Nat) : correctionDays s ≤ 30 := by
  unfold correctionDays; cases s <;> simp <;> omega

/-- Source: Lei 17/2012 [decreto] art. 48 n.º 4 (vigor 1900-01-01). For serious or repeated breaches that the n.º 2 and 3 measures did not remedy, ANACOM may suspend the activity for up to six months or revoke licences wholly or partly. -/
def mayEscalate (graveOrRepeated measuresFailed : Bool) : Prop :=
  graveOrRepeated = true ∧ measuresFailed = true

/-- Source: Lei 17/2012 [decreto] art. 48 n.º 4 (vigor 1900-01-01). Suspension lasts at most six months. -/
def suspensionDurationOk (months : Nat) : Prop := months ≤ 6

/-- Source: Lei 17/2012 [decreto] art. 48 n.º 5 (vigor 1900-01-01). If during the suspension the provider takes the measures needed to regularise, ANACOM lifts it within 10 days. -/
def liftingDeadline (regularised : Date) : Date := prazoUteis regularised 10

example : liftingDeadline ⟨2026, 10, 2⟩ = ⟨2026, 10, 19⟩ := by decide +kernel

/-! ## Art. 49 -/

inductive Severity | leve | grave | muitoGrave
  deriving DecidableEq, Repr

inductive Size | individual | micro | small | medium | large
  deriving DecidableEq, Repr

def allSizes : List Size := [.individual, .micro, .small, .medium, .large]
def allSeverities : List Severity := [.leve, .grave, .muitoGrave]

/-- The alíneas of art. 49 n.º 1. -/
def alineas1 : List String :=
  ["a","b","c","d","e","f","g","h","i","j","k","l","m","n","o","p","q","r","s","t","u","v","w","x","y","z",
   "aa","bb","cc","dd","ee","ff"]

/-- Source: Lei 17/2012 [decreto] art. 49 n.º 3 (vigor 2022-02-08). Alíneas of n.º 1 that are leves. -/
def leves : List String := ["q", "ee"]

/-- Source: Lei 17/2012 [decreto] art. 49 n.º 4 (vigor 2022-02-08). Alíneas of n.º 1 that are graves (those of n.º 2 are all grave too). -/
def graves : List String :=
  ["b","c","d","f","h","j","k","l","m","n","p","r","s","t","w","x","y","z","aa","bb","dd"]

/-- Source: Lei 17/2012 [decreto] art. 49 n.º 5 (vigor 2022-02-08). Alíneas of n.º 1 that are muito graves. -/
def muitoGraves : List String := ["a","e","g","i","o","u","v","cc","ff"]

/-- Source: Lei 17/2012 [decreto] art. 49 n.º 1 a 5 (vigor 2022-02-08). Severity of an offence of n.º 1, by alínea. -/
def severity1 (a : String) : Option Severity :=
  if a ∈ leves then some .leve else if a ∈ graves then some .grave
  else if a ∈ muitoGraves then some .muitoGrave else none

/-- Source: Lei 17/2012 [decreto] art. 49 n.º 2 e 4 (vigor 2022-02-08). Every offence of n.º 2 (EU Regulation 2018/644, alíneas a to e) is grave. -/
def severity2 (_a : String) : Severity := .grave

/-- Every alínea of n.º 1 is classified in exactly one of the three lists: no gaps and no overlaps. -/
theorem classification_complete :
    alineas1.all (fun a => (decide (a ∈ leves)).toNat + (decide (a ∈ graves)).toNat + (decide (a ∈ muitoGraves)).toNat == 1) = true := by
  decide

/-- The lists contain only alíneas of n.º 1 (nothing classified that does not exist). -/
theorem classified_subset_alineas :
    (leves ++ graves ++ muitoGraves).all (fun a => decide (a ∈ alineas1)) = true := by
  decide

/-- Source: Lei 17/2012 [decreto] art. 49 n.º 6 a 8 (vigor 2022-02-08). Coima frame (minimum, maximum) in cents by severity and offender size. -/
def frame : Severity → Size → Cents × Cents
  | .leve, .individual => (10000, 250000)
  | .leve, .micro => (15000, 500000)
  | .leve, .small => (50000, 1000000)
  | .leve, .medium => (100000, 2000000)
  | .leve, .large => (250000, 5000000)
  | .grave, .individual => (25000, 750000)
  | .grave, .micro => (75000, 1000000)
  | .grave, .small => (125000, 2500000)
  | .grave, .medium => (250000, 5000000)
  | .grave, .large => (500000, 50000000)
  | .muitoGrave, .individual => (50000, 2000000)
  | .muitoGrave, .micro => (125000, 5000000)
  | .muitoGrave, .small => (250000, 15000000)
  | .muitoGrave, .medium => (500000, 45000000)
  | .muitoGrave, .large => (1000000, 100000000)

/-- Source: Lei 17/2012 [decreto] art. 49 n.º 6 a 8 (vigor 2022-02-08). A coima amount is lawful when within the frame. -/
def coimaInFrame (s : Severity) (z : Size) (amount : Cents) : Prop :=
  (frame s z).1 ≤ amount ∧ amount ≤ (frame s z).2

instance (s : Severity) (z : Size) (a : Cents) : Decidable (coimaInFrame s z a) := by
  unfold coimaInFrame; infer_instance

/-- Every frame is non-empty (minimum at most maximum). -/
theorem frames_nonempty :
    allSeverities.all (fun s => allSizes.all (fun z => decide ((frame s z).1 ≤ (frame s z).2))) = true := by
  decide

/-- Both bounds are non-decreasing with the size of the offender, in each severity. -/
theorem frames_monotone_in_size :
    allSeverities.all (fun s =>
      allSizes.all (fun z => allSizes.all (fun w =>
        !(decide (allSizes.idxOf z ≤ allSizes.idxOf w)) ||
          (decide ((frame s z).1 ≤ (frame s w).1) && decide ((frame s z).2 ≤ (frame s w).2))))) = true := by
  decide

/-- Both bounds are non-decreasing with the severity, for each offender size. -/
theorem frames_monotone_in_severity :
    allSizes.all (fun z =>
      decide ((frame .leve z).1 ≤ (frame .grave z).1 ∧ (frame .grave z).1 ≤ (frame .muitoGrave z).1 ∧
        (frame .leve z).2 ≤ (frame .grave z).2 ∧ (frame .grave z).2 ≤ (frame .muitoGrave z).2)) = true := by
  decide

/-- Source: Lei 17/2012 [decreto] art. 49 n.º 11 (vigor 2022-02-08). Attempt and negligence are punishable. -/
def punishable (_attempt _negligence : Bool) : Prop := True

/-- Source: Lei 17/2012 [decreto] art. 49 n.º 9 e 10 (vigor 2022-02-08). Paying the sanction does not discharge a duty or order that is still possible to fulfil; ANACOM may enjoin compliance, and non-compliance in the set time may bring a compulsory pecuniary sanction (art. 52). -/
def dutyRemainsAfterSanction (dutyOrOrderOfMinisterOrAnacom stillPossible : Bool) : Prop :=
  dutyOrOrderOfMinisterOrAnacom = true ∧ stillPossible = true

/-- Alíneas of art. 37 n.º 1 cited by art. 49 n.º 1 o), p) or q). -/
def covered37_1 (a : String) : Bool :=
  a ∈ ["a"] || a ∈ ["b","c","d","e","f","g","h","i","j","m"] || a ∈ ["l"]

/-- Alínea k), the payment of taxas and contribuição financeira, is the only one of art. 37 n.º 1
that art. 49 n.º 1 does not cite. Not paying may still be punished by p), through b). -/
theorem only_37_1_k_not_cited_in_49 :
    (["a","b","c","d","e","f","g","h","i","j","k","l","m"].filter (fun a => !covered37_1 a)) = ["k"] := by
  decide

/-! ## Art. 50 -/

/-- Source: Lei 17/2012 [decreto] art. 50 (vigor 1900-01-01). Besides the coimas, ANACOM may suspend or bar the activity for at most two years (24 months), when the gravity of the offence and the offender's guilt justify it. -/
def accessorySanctionOk (justifiedByGravityAndGuilt : Bool) (months : Nat) : Prop :=
  justifiedByGravityAndGuilt = true ∧ months ≤ 24

instance (b : Bool) (m : Nat) : Decidable (accessorySanctionOk b m) := by unfold accessorySanctionOk; infer_instance

end Law.Acts.Lei_17_2012.P001
